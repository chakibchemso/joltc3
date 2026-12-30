# joltc3

C3 language bindings for [Jolt Physics](https://github.com/jrouwe/JoltPhysics), generated from the [`amerkoleci/joltc`](https://github.com/amerkoleci/joltc) C interface.

The generated API follows the shape of Jolt's C++ API and its include tree: modules mirror Jolt headers, methods attach to types, and documentation is harvested from the Jolt C++ headers where available.

## Layout

```
lib/joltc3.c3l/              C3 library
  manifest.json              library manifest (links joltc + Jolt)
  src/                       generated C3 sources (17 modules)
  windows-x64/               prebuilt native static libraries (joltc.lib, Jolt.lib)
examples/hello_world/        falling sphere example
examples/callbacks/          contact listener callback example
third_party/joltc/           joltc submodule (header, wrapper source, native build tree)
tools/gen.py                 C3 generator and curated documentation
tools/cparse.py              joltc.h parser
tools/joltindex.py           Jolt C++ header doc/member indexer
tools/build_native.ps1       rebuilds and copies the native static libraries
tools/verify_abi.py          verifies C vs C3 struct layouts
```

## Modules

The modules mirror Jolt's include directories:

```
jolt
jolt::core
jolt::geometry
jolt::math
jolt::renderer
jolt::skeleton
jolt::physics
jolt::physics::body
jolt::physics::character
jolt::physics::collision
jolt::physics::collision::broad_phase
jolt::physics::collision::shape
jolt::physics::constraints
jolt::physics::constraints::constraint_part
jolt::physics::ragdoll
jolt::physics::soft_body
jolt::physics::vehicle
```

Types are available unqualified after importing their module. Functions must be prefixed with their module.

## Naming

- Types: `PascalCase` with the `JPH_` prefix removed (`PhysicsSystem`, `BodyCreationSettings`, `Vec3`).
- C enums: `constset` named in `PascalCase`; enum members are `UPPER_SNAKE_CASE`.
- Functions with a compatible first parameter are C3 methods:
  `system.get_body_interface()`, `body_interface.create_and_add_body(settings, activation)`.
- Functions without a receiver are module functions, using the `snake_case` C suffix:
  `physics::physics_system_create(&settings)`, `shape::box_shape_create(&half_extents, radius)`.
- Struct fields are `snake_case`; arrays use C3 fixed-array syntax.
- Callback typedefs become `alias Name = fn ...;`.
- Opaque handles are `typedef Name = void;`.

Example:

```c3
import jolt;
import jolt::core;
import jolt::math;
import jolt::physics;
import jolt::physics::body;
import jolt::physics::collision;
import jolt::physics::collision::broad_phase;
import jolt::physics::collision::shape;

PhysicsSystemSettings settings = {};
settings.broad_phase_layer_interface = broad_phase_layer_interface_table;
PhysicsSystem* system = physics::physics_system_create(&settings);
BodyInterface* body_interface = system.get_body_interface();
```

## Documentation

Generated declarations carry `<* ... *>` doc comments. Functions usually contain:

- prose extracted from the matching Jolt C++ header,
- a `Jolt: JPH::Class::Member` reference when a matching C++ member was found,
- the original C symbol, e.g. ``C: `JPH_BodyInterface_CreateAndAddBody` ``.

Documentation comments are visible to `c3c docgen`:

```
c3c docgen --json --emit-stdlib=no lib/joltc3.c3l/src
```

## Regenerating bindings

The generator reads `third_party/joltc/include/joltc.h`, parses `src/joltc.cpp` to map wrapper functions to Jolt members, and indexes the Jolt headers in `third_party/joltc/build/_deps/joltphysics-src/Jolt`.

Requirements: Python 3, an initialized `third_party/joltc` submodule, and the Jolt headers fetched by running the native CMake build at least once.

```
git submodule update --init --recursive
```

```
python tools/gen.py
```

This rewrites all C3 files under `lib/joltc3.c3l/src/`.

## Rebuilding native libraries

Prebuilt Windows x64 libraries are included. To rebuild them (for example after updating joltc/Jolt), first initialize the `third_party/joltc` submodule if the repository was freshly cloned:

```
git submodule update --init --recursive
pwsh -File tools/build_native.ps1
```

The script configures MSVC with CMake and copies `joltc.lib` and `Jolt.lib` into `lib/joltc3.c3l/windows-x64/`.

Important build settings: static Release x64, dynamic MSVC runtime (`/MD`) to match `c3c`'s default `lld-link` runtime, and interprocedural optimization disabled (`/GL` objects are not accepted by `lld-link`).

## Verification

```
$files = Get-ChildItem -Recurse lib/joltc3.c3l/src -Filter *.c3 | ForEach-Object { $_.FullName }
c3c compile-only @files
python tools/verify_abi.py
```

`verify_abi.py` compiles a small C check with MSVC and compares C offsets/sizes against C3 `$reflect` values.

## Examples

Build and run from the example directory:

```
cd examples/hello_world
c3c build
.\build\hello_world.exe
```

The sphere falls onto a static floor, reaches rest, and goes to sleep (48 simulation steps).

```
cd examples/callbacks
c3c build
.\build\callbacks.exe
```

Populates `ContactListener_Procs` with C3 function pointers, registers a `ContactListener`, and prints contact added/removed callbacks while the sphere falls and is removed.

Note on callbacks: `*_set_procs` stores a pointer to the procs struct in joltc, so the `*_Procs` struct must stay alive for as long as the listener may be used. Set the procs before creating the listener.

## Cleanup ownership notes

- `PhysicsSystem.destroy()` destroys only the physics system. The broad phase layer interface, object layer pair filter, and object vs broad phase layer filter are not owned by it and must be destroyed separately after the physics system.
- Listeners and filters are not owned by the physics system unless documented otherwise by their factory APIs.
- Call `jolt::register_default_allocator()`, `jolt::create_factory()`, and `jolt::register_types()` at startup; tear down with `unregister_types()`, `destroy_factory()` after destroying Jolt objects.
