import re
from pathlib import Path
from dataclasses import dataclass, field as dc_field


@dataclass
class Member:
    name: str
    docs: str
    param_count: int | None


@dataclass
class JoltClass:
    name: str
    module_path: str
    rel_path: str
    docs: str
    members: dict = dc_field(default_factory=dict)  # lower name -> list[Member]
    fields: dict = dc_field(default_factory=dict)   # lower name -> docs


@dataclass
class JoltEnum:
    name: str
    module_path: str
    rel_path: str
    docs: str
    members: dict = dc_field(default_factory=dict)  # lower name -> docs


def strip_doc_markers(lines):
    out = []
    for l in lines:
        s = l.strip()
        if s.startswith('///'):
            s = s[3:]
            if s.startswith(' '):
                s = s[1:]
        elif s.startswith('//'):
            s = s[2:].lstrip()
        out.append(s)
    return '\n'.join(out).strip()


def doc_from_line_trailing(line):
    m = re.search(r'///<\s*(.*)$', line)
    if m:
        return m.group(1).strip()
    m = re.search(r'/\*\*<\s*(.*?)\s*\*/', line)
    if m:
        return m.group(1).strip()
    return ''


def module_for_rel(rel_path):
    parts = list(Path(rel_path).parent.parts)
    # e.g. Physics/Collision/Shape/BoxShape.h -> jolt::physics::collision::shape
    if parts and parts[0] == 'Jolt':
        parts = parts[1:]
    segs = []
    for p in parts:
        s = re.sub(r'([A-Z]+)([A-Z][a-z])', r'\1_\2', p)
        s = re.sub(r'([a-z0-9])([A-Z])', r'\1_\2', s)
        s = re.sub(r'[^a-z0-9_]', '_', s.lower())
        if s and (not segs or segs[-1] != s):
            segs.append(s)
    return '::'.join(['jolt'] + segs)


def brace_depth_delta(line):
    # rough: ignores comments and strings
    line = re.sub(r'//.*', '', line)
    line = re.sub(r'"(?:\\.|[^"\\])*"', '""', line)
    return line.count('{') - line.count('}')


def find_body_end(lines, start):
    depth = 0
    seen = False
    for i in range(start, len(lines)):
        line = re.sub(r'//.*', '', lines[i])
        line = re.sub(r'"(?:\\.|[^"\\])*"', '""', line)
        for ch in line:
            if ch == '{':
                depth += 1
                seen = True
            elif ch == '}':
                depth -= 1
                if seen and depth == 0:
                    return i
    return len(lines) - 1


def count_params(sig_text, open_idx):
    depth = 0
    commas = 0
    n = 0
    i = open_idx
    content = []
    while i < len(sig_text):
        ch = sig_text[i]
        if ch == '(':
            depth += 1
            if depth == 1:
                i += 1
                continue
        elif ch == ')':
            depth -= 1
            if depth == 0:
                break
        if depth >= 1:
            if ch == ',' and depth == 1:
                commas += 1
            content.append(ch)
        i += 1
    body = ''.join(content).strip()
    if not body or body == 'void':
        return 0
    return commas + 1


CLASS_RE = re.compile(
    r'^\s*(?:template\s*<[^>]*>\s*)?(class|struct)\s+'
    r'(?:(?:JPH_\w+|\[\[[^\]]*\]\]|alignas\([^)]*\))\s+)*'
    r'(\w+)?(?:\s+final)?\s*(?::[^{;]*)?(?:\{|$)')
ENUM_RE = re.compile(r'^\s*enum\s+(?:class\s+)?(\w+)(?:\s*:\s*[\w:]+)?\s*(?:\{|$)')


def find_open_brace(lines, start, limit=8):
    for k in range(start, min(len(lines), start + limit)):
        for ch in lines[k]:
            if ch == ';':
                return None
            if ch == '{':
                return k
    return None


def parse_member_name(stmt):
    stmt = re.sub(r'/\*.*?\*/', '', stmt, flags=re.S)
    # strip macros like JPH_OVERRIDE_NEW_DELETE
    if re.match(r'^\s*(public|private|protected)\s*:', stmt):
        return None, None
    # find first '(' at top level-ish
    depth = 0
    open_idx = None
    for i, ch in enumerate(stmt):
        if ch == '(':
            if depth == 0 and open_idx is None:
                open_idx = i
            depth += 1
        elif ch == ')':
            depth -= 1
    # only treat as method if '(' occurs before ';' or '=' at top level
    semi = stmt.find(';')
    eq = stmt.find('=')
    end = min([x for x in (semi, eq) if x >= 0], default=len(stmt))
    if open_idx is not None and open_idx < end:
        before = stmt[:open_idx].rstrip()
        m = re.search(r'([~A-Za-z_]\w*)\s*$', before)
        if not m:
            return None, None
        name = m.group(1)
        if name in ('return', 'if', 'for', 'while', 'switch', 'sizeof', 'decltype', 'static_cast',
                    'reinterpret_cast', 'const_cast', 'alignas', 'JPH_DECLARE_SERIALIZABLE_VIRTUAL'):
            return None, None
        if before.rstrip().endswith('operator'):
            return None, None
        return name, count_params(stmt, open_idx)
    # field: take before '=' or ';'
    part = stmt[:end].strip()
    part = re.sub(r'\[[^\]]*\]', '', part)
    part = re.sub(r'\{[^{}]*\}', '', part)
    part = re.sub(r'\b(?:override|final|mutable)\b', '', part)
    m = re.search(r'([A-Za-z_]\w*)\s*$', part)
    if not m:
        return None, None
    name = m.group(1)
    if name in ('JPH_OVERRIDE_NEW_DELETE', 'JPH_DECLARE_SERIALIZABLE_VIRTUAL'):
        return None, None
    return name, None


def parse_enum_body(lines, start, end):
    members = {}
    pending = []
    for i in range(start + 1, end):
        raw = lines[i]
        s = raw.strip()
        if not s or s.startswith('//') and not s.startswith('///'):
            continue
        if s.startswith('///'):
            pending.append(raw)
            continue
        if s.startswith('{') or s.startswith('#') or s.startswith('JPH_') and '(' in s:
            pending = []
            continue
        trailing = doc_from_line_trailing(raw)
        code = re.sub(r'//.*', '', raw)
        code = re.sub(r'/\*.*?\*/', '', code)
        for m in re.finditer(r'\b([A-Za-z_]\w*)\b', code):
            name = m.group(1)
            if name in ('JPH_EXPORT',):
                continue
            # skip type-like occurrences before ':' etc. crude: take identifier followed by , or = or end
        m = re.match(r'\s*(?:JPH_EXPORT\s+)?(\w+)', code)
        if not m:
            if not s.startswith('}'):
                pending = []
            continue
        name = m.group(1)
        if s.startswith('}'):
            break
        doc = strip_doc_markers(pending) if pending else ''
        if trailing:
            doc = (doc + '\n' + trailing).strip() if doc else trailing
        members[name.lower()] = doc
        pending = []
    return members


def parse_class_body(lines, start, end, cls):
    pending = []
    i = start + 1
    while i < end:
        raw = lines[i]
        s = raw.strip()
        if not s:
            pending = []
            i += 1
            continue
        if s.startswith('///'):
            pending.append(raw)
            i += 1
            continue
        if s.startswith('//') or s.startswith('#'):
            i += 1
            continue
        if s in ('public:', 'private:', 'protected:') or s.startswith('public:') or s.startswith('private:') or s.startswith('protected:'):
            pending = []
            i += 1
            continue
        if s.startswith('}') or s == '{' or re.match(r'^(public|private|protected)\s*:', s):
            pending = []
            i += 1
            continue
        if re.match(r'^JPH_[A-Z_]+\(', s) or s.startswith('JPH_DECLARE_SERIALIZABLE') or s.startswith('JPH_OVERRIDE_NEW_DELETE'):
            pending = []
            i += 1
            continue
        # gather statement across lines until ';' or '{' at paren depth 0
        stmt_lines = []
        depth = 0
        j = i
        while j < end:
            line = lines[j]
            clean = re.sub(r'//.*', '', line)
            clean = re.sub(r'"(?:\\.|[^"\\])*"', '""', clean)
            stmt_lines.append(clean)
            depth += clean.count('(') - clean.count(')')
            if depth <= 0 and (';' in clean or '{' in clean or '}' in clean):
                break
            j += 1
        stmt = ' '.join(x.strip() for x in stmt_lines)
        trailing = doc_from_line_trailing(' '.join(lines[i:j + 1]))
        # skip nested class/struct/enum definitions entirely
        if CLASS_RE.match(stmt_lines[0]) or ENUM_RE.match(stmt_lines[0]):
            # skip until matching brace close
            brace_open = None
            for k in range(i, min(j + 1, end)):
                if '{' in lines[k]:
                    brace_open = k
                    break
            if brace_open is not None:
                depth_b = 0
                seen = False
                k = brace_open
                while k <= end:
                    for ch in re.sub(r'//.*', '', lines[k]):
                        if ch == '{':
                            depth_b += 1
                            seen = True
                        elif ch == '}':
                            depth_b -= 1
                    if seen and depth_b <= 0:
                        break
                    k += 1
                i = k + 1
                pending = []
                continue
        name, param_count = parse_member_name(stmt)
        if name:
            doc = strip_doc_markers(pending) if pending else ''
            if trailing:
                doc = (doc + '\n' + trailing).strip() if doc else trailing
            low = name.lower()
            if param_count is None:
                if doc:
                    cls.fields[name] = doc
            elif doc:
                cls.members.setdefault(low, []).append(Member(name=name, docs=doc, param_count=param_count))
        # advance: if statement opened a body, skip to matching close
        joined = ' '.join(stmt_lines)
        if '{' in joined and '}' not in joined:
            depth_b = 0
            seen = False
            k = i
            while k <= end:
                for ch in re.sub(r'//.*', '', lines[k]):
                    if ch == '{':
                        depth_b += 1
                        seen = True
                    elif ch == '}':
                        depth_b -= 1
                if seen and depth_b <= 0:
                    break
                k += 1
            i = k + 1
        else:
            i = j + 1
        pending = []


def build_index(jolt_root):
    root = Path(jolt_root)
    classes = {}
    enums = {}
    for path in sorted(root.rglob('*.h')):
        rel = path.relative_to(root.parent).as_posix() if path.relative_to(root.parent).parts[0] == 'Jolt' else path.relative_to(root).as_posix()
        try:
            lines = path.read_text(encoding='utf-8', errors='replace').splitlines()
        except OSError:
            continue
        module_path = module_for_rel(rel)
        i = 0
        n = len(lines)
        pending = []
        while i < n:
            raw = lines[i]
            s = raw.strip()
            if s.startswith('///') and not s.startswith('///<'):
                if s.lstrip('/').strip():
                    pending.append(raw)
                i += 1
                continue
            cm = CLASS_RE.match(raw)
            em = ENUM_RE.match(raw)
            if re.match(r'^\s*(class|struct)\s*$', raw):
                open_line = find_open_brace(lines, i, 12)
                if open_line is not None:
                    name = None
                    for k in range(i + 1, open_line):
                        line_k = re.sub(r'^\s*#.*$', '', lines[k]).strip()
                        m2 = re.match(r'^(\w+)\s*(?::[^{]*)?$', line_k)
                        if m2 and not line_k.startswith('JPH_'):
                            name = m2.group(1)
                            break
                    if name:
                        end = find_body_end(lines, open_line)
                        doc = strip_doc_markers(pending)
                        cls = JoltClass(name=name, module_path=module_path, rel_path=rel, docs=doc)
                        parse_class_body(lines, open_line, end, cls)
                        if (name not in classes
                                or len(cls.members) + len(cls.fields) > len(classes[name].members) + len(classes[name].fields)
                                or (not classes[name].docs and doc)):
                            classes[name] = cls
                        pending = []
                        i = open_line + 1
                        continue
            if cm:
                decl_line = i
                name = cm.group(2)
                if not name:
                    for k in range(i + 1, min(n, i + 4)):
                        m2 = re.match(r'^\s*(\w+)', lines[k])
                        if m2:
                            name = m2.group(1)
                            decl_line = k
                            break
                open_line = find_open_brace(lines, decl_line)
                if name and open_line is not None:
                    end = find_body_end(lines, open_line)
                    doc = strip_doc_markers(pending)
                    cls = JoltClass(name=name, module_path=module_path, rel_path=rel, docs=doc)
                    parse_class_body(lines, open_line, end, cls)
                    if (name not in classes
                            or len(cls.members) + len(cls.fields) > len(classes[name].members) + len(classes[name].fields)
                            or (not classes[name].docs and doc)):
                        classes[name] = cls
                    pending = []
                    i = open_line + 1
                    continue
            if em:
                open_line = find_open_brace(lines, i)
                if open_line is not None:
                    name = em.group(1)
                    end = find_body_end(lines, open_line)
                    doc = strip_doc_markers(pending)
                    members = parse_enum_body(lines, open_line, end)
                    if name not in enums or (not enums[name].docs and doc):
                        enums[name] = JoltEnum(name=name, module_path=module_path, rel_path=rel, docs=doc, members=members)
                    pending = []
                    i = open_line + 1
                    continue
            if s and not s.startswith('//') and not s.startswith('#'):
                if not (s.startswith('{') or s.startswith('}') or s.startswith('template')):
                    pending = []
            i += 1
    return classes, enums


if __name__ == '__main__':
    import sys
    classes, enums = build_index(sys.argv[1])
    print('classes', len(classes), 'enums', len(enums))
    for name in ('PhysicsSystem', 'BodyInterface', 'BoxShape', 'BoxShapeSettings', 'SphereShape', 'CharacterVirtual', 'Shape', 'BodyCreationSettings'):
        c = classes.get(name)
        if c:
            print('==', name, c.module_path, '::', c.docs[:90].replace('\n', ' '))
            print('   members:', len(c.members), 'fields:', len(c.fields), list(c.members)[:8])
            for mn in ('createandaddbody', 'destroy', 'getbodyinterface', 'create'):
                if mn in c.members:
                    print('   ', mn, [(m.param_count, m.docs[:70].replace('\n', ' ')) for m in c.members[mn]][:3])
    for en in ('EActivation', 'EMotionType', 'EShapeType'):
        e = enums.get(en)
        if e:
            print('enum', en, e.module_path, e.docs[:60], e.members)
