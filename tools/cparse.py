import re
from dataclasses import dataclass, field as dc_field


TOKEN_RE = re.compile(
    r'"(?:\\.|[^"\\])*"'
    r"|'(?:\\.|[^'\\])*'"
    r"|[A-Za-z_]\w*"
    r"|0[xX][0-9A-Fa-f]+[uUlL]*"
    r"|0[bB][01]+[uUlL]*"
    r"|\d+\.\d*(?:[eE][+-]?\d+)?[fFlL]?"
    r"|\.\d+(?:[eE][+-]?\d+)?[fFlL]?"
    r"|\d+(?:[eE][+-]?\d+)?[uUlLfF]*"
    r"|<<|>>|->|\.\.\.|&&|\|\||<=|>=|==|!=|[{}()\[\];,=*<>+\-/|&~%!?:.]"
)


@dataclass
class Field:
    name: str
    ctype: str
    ctype_tokens: list
    array: str | None = None
    fn_ret: list | None = None
    fn_params: list | None = None


@dataclass
class Struct:
    c_name: str
    name: str
    fields: list = dc_field(default_factory=list)
    opaque: bool = False


@dataclass
class EnumItem:
    name: str
    value: int


@dataclass
class Enum:
    c_name: str
    name: str
    items: list = dc_field(default_factory=list)


@dataclass
class Alias:
    c_name: str
    name: str
    ctype_tokens: list


@dataclass
class Callback:
    c_name: str
    name: str
    ret_tokens: list
    params: list


@dataclass
class Param:
    name: str
    ctype_tokens: list
    array: str | None = None


@dataclass
class Function:
    c_name: str
    name: str
    group: str
    method: str
    ret_tokens: list
    params: list


@dataclass
class Constant:
    c_name: str
    name: str
    value: str
    kind: str


def strip_comments(text):
    text = re.sub(r'/\*.*?\*/', ' ', text, flags=re.S)
    text = re.sub(r'//[^\n]*', '', text)
    return text


def pp_condition(expr, defines):
    expr = expr.strip()

    def repl_defined(m):
        return '1' if m.group(1) in defines else '0'

    expr = re.sub(r'defined\s*\(\s*(\w+)\s*\)', repl_defined, expr)
    expr = re.sub(r'defined\s+(\w+)', repl_defined, expr)

    def repl_ident(m):
        tok = m.group(0)
        if tok in ('and', 'or', 'not'):
            return {'and': ' and ', 'or': ' or ', 'not': ' not '}[tok]
        return '1' if tok in defines else '0'

    expr = re.sub(r'\b[A-Za-z_]\w*\b', repl_ident, expr)
    expr = expr.replace('&&', ' and ').replace('||', ' or ')
    expr = re.sub(r'!(?!=)', ' not ', expr)
    return bool(eval(expr, {'__builtins__': {}}, {}))


def preprocess(text, defines):
    out = []
    stack = []  # [parent_active, any_taken, active]
    for line in text.splitlines():
        s = line.strip()
        if not s.startswith('#'):
            if all(frame[2] for frame in stack):
                out.append(line)
            continue
        body = s[1:].strip()
        m = re.match(r'(\w+)\s*(.*)$', body)
        if not m:
            continue
        directive, rest = m.group(1), m.group(2).strip()
        parent_active = all(frame[2] for frame in stack)
        if directive not in ('if', 'ifdef', 'ifndef', 'elif', 'else', 'endif'):
            if parent_active:
                out.append(line)
            continue
        if directive in ('if', 'ifdef', 'ifndef'):
            if directive == 'ifdef':
                cond = rest.split()[0] in defines
            elif directive == 'ifndef':
                cond = rest.split()[0] not in defines
            else:
                cond = pp_condition(rest, defines) if parent_active else False
            active = parent_active and cond
            stack.append([parent_active, active, active])
        elif directive == 'elif':
            frame = stack[-1]
            if frame[0] and not frame[1]:
                cond = pp_condition(rest, defines)
                frame[2] = cond
                frame[1] = cond
            else:
                frame[2] = False
        elif directive == 'else':
            frame = stack[-1]
            if frame[0] and not frame[1]:
                frame[2] = True
                frame[1] = True
            else:
                frame[2] = False
        elif directive == 'endif':
            stack.pop()
    return '\n'.join(out)


def tokenize(text):
    return TOKEN_RE.findall(text)


def clean_tokens(tokens):
    out = []
    for t in tokens:
        if t in ('JPH_API_CALL', 'const'):
            continue
        out.append(t)
    return out


def split_top_level(tokens, sep):
    parts = []
    cur = []
    depth = 0
    for t in tokens:
        if t in ('(', '[', '{'):
            depth += 1
        elif t in (')', ']', '}'):
            depth -= 1
        if t == sep and depth == 0:
            parts.append(cur)
            cur = []
        else:
            cur.append(t)
    if cur:
        parts.append(cur)
    return parts


def find_matching(tokens, start, open_tok, close_tok):
    depth = 0
    for i in range(start, len(tokens)):
        if tokens[i] == open_tok:
            depth += 1
        elif tokens[i] == close_tok:
            depth -= 1
            if depth == 0:
                return i
    raise ValueError('unbalanced')


C_SUFFIX_RE = re.compile(r'^(0[xX][0-9A-Fa-f]+|\d+\.\d*(?:[eE][+-]?\d+)?|\d+(?:[eE][+-]?\d+)?)([uUlLfF]*)$')


def parse_int_expr(expr, env):
    expr = expr.strip()
    expr = re.sub(r'(\d)[uUlL]+\b', r'\1', expr)
    expr = re.sub(r'0[xX]([0-9A-Fa-f]+)[uUlL]*\b', lambda m: str(int(m.group(1), 16)), expr)
    expr = re.sub(r'0[bB]([01]+)[uUlL]*\b', lambda m: str(int(m.group(1), 2)), expr)
    expr = re.sub(r'\b(' + '|'.join(map(re.escape, sorted(env, key=len, reverse=True))) + r')\b',
                  lambda m: str(env[m.group(1)]), expr) if env else expr
    expr = expr.replace('/', '//')
    return int(eval(expr, {'__builtins__': {}}, {}))


def parse_param(tokens):
    tokens = [t for t in tokens if t != 'const']
    if tokens == ['void']:
        return None
    array = None
    if '[' in tokens:
        i = tokens.index('[')
        j = tokens.index(']', i)
        array = ''.join(tokens[i + 1:j])
        tokens = tokens[:i]
    name = tokens[-1]
    ctype = tokens[:-1]
    if name == 'JPH_API_CALL':
        raise ValueError('fn pointer param: ' + ' '.join(tokens))
    return Param(name=name, ctype_tokens=ctype, array=array)


def parse_params(tokens):
    params = []
    for part in split_top_level(tokens, ','):
        if not part:
            continue
        p = parse_param(part)
        if p is not None:
            params.append(p)
    return params


def parse_struct_fields(tokens):
    fields = []
    for part in split_top_level(tokens, ';'):
        if not part:
            continue
        part = [t for t in part if t != 'const']
        if '(' in part and '*' in part:
            # function pointer field: Ret ( JPH_API_CALL * Name ) ( params )
            star = part.index('*')
            name = part[star + 1]
            open_paren = part.index('(')
            close_paren = find_matching(part, open_paren, '(', ')')
            ret = part[:open_paren]
            pstart = close_paren + 1
            assert part[pstart] == '('
            pend = find_matching(part, pstart, '(', ')')
            params = parse_params(part[pstart + 1:pend])
            fields.append(Field(name=name, ctype='fnptr', ctype_tokens=ret, fn_ret=ret, fn_params=params))
        else:
            array = None
            if '[' in part:
                i = part.index('[')
                j = part.index(']', i)
                array = ''.join(part[i + 1:j])
                part = part[:i]
            name = part[-1]
            ctype = part[:-1]
            fields.append(Field(name=name, ctype=' '.join(ctype), ctype_tokens=ctype, array=array))
    return fields


def parse_header(path):
    raw = open(path, encoding='utf-8').read()
    defines = {'_WIN32', 'JPH_C_API'}
    raw = preprocess(strip_comments(raw), defines)
    constants = []
    for m in re.finditer(r'^\s*#\s*define\s+(JPH_\w+)\s+(.+?)\s*$', raw, flags=re.M):
        name, value = m.group(1), m.group(2).strip()
        if name in ('JPH_CAPI', 'JPH_API_CALL', 'JOLT_C_H_'):
            continue
        constants.append((name, value))
    text = re.sub(r'^\s*#.*$', '', raw, flags=re.M)
    tokens = tokenize(text)
    decls = split_top_level(tokens, ';')
    structs, enums, aliases, callbacks, functions = {}, {}, {}, {}, []
    for decl in decls:
        if not decl:
            continue
        if decl[0] == 'typedef':
            body = decl[1:]
            if body[0] == 'struct' and '{' in body:
                open_brace = body.index('{')
                close_brace = find_matching(body, open_brace, '{', '}')
                c_name = body[1]
                alias = body[close_brace + 1]
                fields = parse_struct_fields(body[open_brace + 1:close_brace])
                structs[alias] = Struct(c_name=c_name, name=alias, fields=fields)
            elif body[0] == 'struct':
                c_name, alias = body[1], body[2]
                structs[alias] = Struct(c_name=c_name, name=alias, opaque=True)
            elif body[0] == 'enum':
                open_brace = body.index('{')
                close_brace = find_matching(body, open_brace, '{', '}')
                c_name = body[1]
                alias = body[close_brace + 1]
                env = {}
                cur = -1
                items = []
                for item in split_top_level(body[open_brace + 1:close_brace], ','):
                    if not item:
                        continue
                    if '=' in item:
                        eq = item.index('=')
                        iname = item[0]
                        val = parse_int_expr(' '.join(item[eq + 1:]), env)
                    else:
                        iname = item[0]
                        val = cur + 1
                    env[iname] = val
                    cur = val
                    items.append(EnumItem(name=iname, value=val))
                enums[alias] = Enum(c_name=c_name, name=alias, items=items)
            elif '(' in body:
                c_name = None
                # find pattern (* Name) or Name(
                for i, t in enumerate(body):
                    if (t == '*' and i + 3 < len(body) and body[i + 2] == ')'
                            and body[i + 3] == '(' and body[i - 1] in ('(', 'JPH_API_CALL')):
                        c_name = body[i + 1]
                        open_paren = body.index('(', 0, i)
                        ret = body[:open_paren]
                        pstart = i + 3
                        pend = find_matching(body, pstart, '(', ')')
                        params = parse_params(body[pstart + 1:pend])
                        break
                if c_name is None:
                    for i, t in enumerate(body):
                        if t == '(':
                            c_name = body[i - 1]
                            ret = body[:i - 1]
                            pend = find_matching(body, i, '(', ')')
                            params = parse_params(body[i + 1:pend])
                            break
                callbacks[c_name] = Callback(c_name=c_name, name=c_name, ret_tokens=ret, params=params)
            else:
                c_name, alias = body[-1], body[-1]
                ctype = body[:-1]
                aliases[alias] = Alias(c_name=c_name, name=alias, ctype_tokens=ctype)
        else:
            assert decl[0] == 'JPH_CAPI', ' '.join(decl[:8])
            rest = decl[1:]
            open_paren = rest.index('(')
            c_name = rest[open_paren - 1]
            ret = rest[:open_paren - 1]
            close_paren = find_matching(rest, open_paren, '(', ')')
            params = parse_params(rest[open_paren + 1:close_paren])
            c_rest = c_name[len('JPH_'):]
            if '_' in c_rest:
                group, method = c_rest.split('_', 1)
            else:
                group, method = '', c_rest
            functions.append(Function(c_name=c_name, name=c_name, group=group, method=method,
                                      ret_tokens=ret, params=params))
    return {
        'structs': structs, 'enums': enums, 'aliases': aliases, 'callbacks': callbacks,
        'functions': functions, 'raw_constants': constants,
    }


if __name__ == '__main__':
    import sys, json
    m = parse_header(sys.argv[1])
    print('structs', len(m['structs']), 'enums', len(m['enums']), 'aliases', len(m['aliases']),
          'callbacks', len(m['callbacks']), 'functions', len(m['functions']))
    print('opaque', [k for k, v in m['structs'].items() if v.opaque][:10])
    print('aliases', {k: ' '.join(v.ctype_tokens) for k, v in m['aliases'].items()})
    print('callbacks', list(m['callbacks']))
    print('sample fn', m['functions'][0])
