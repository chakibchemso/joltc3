module jolt;

<*
Callback type (C: `JPH_CastRayResultCallback`).
*>
alias CastRayResultCallback = fn void(void* context, RayCastResult* result);

<*
Callback type (C: `JPH_RayCastBodyResultCallback`).
*>
alias RayCastBodyResultCallback = fn void(void* context, BroadPhaseCastResult* result);

<*
Callback type (C: `JPH_CollideShapeBodyResultCallback`).
*>
alias CollideShapeBodyResultCallback = fn void(void* context, BodyID result);

<*
Callback type (C: `JPH_CollidePointResultCallback`).
*>
alias CollidePointResultCallback = fn void(void* context, CollidePointResult* result);

<*
Callback type (C: `JPH_CollideShapeResultCallback`).
*>
alias CollideShapeResultCallback = fn void(void* context, CollideShapeResult* result);

<*
Callback type (C: `JPH_CastShapeResultCallback`).
*>
alias CastShapeResultCallback = fn void(void* context, ShapeCastResult* result);

<*
Callback type (C: `JPH_CastRayCollectorCallback`).
*>
alias CastRayCollectorCallback = fn float(void* context, RayCastResult* result);

<*
Callback type (C: `JPH_RayCastBodyCollectorCallback`).
*>
alias RayCastBodyCollectorCallback = fn float(void* context, BroadPhaseCastResult* result);

<*
Callback type (C: `JPH_CollideShapeBodyCollectorCallback`).
*>
alias CollideShapeBodyCollectorCallback = fn float(void* context, BodyID result);

<*
Callback type (C: `JPH_CollidePointCollectorCallback`).
*>
alias CollidePointCollectorCallback = fn float(void* context, CollidePointResult* result);

<*
Callback type (C: `JPH_CollideShapeCollectorCallback`).
*>
alias CollideShapeCollectorCallback = fn float(void* context, CollideShapeResult* result);

<*
Callback type (C: `JPH_CastShapeCollectorCallback`).
*>
alias CastShapeCollectorCallback = fn float(void* context, ShapeCastResult* result);

<*
Callback type (C: `JPH_TraceFunc`).
*>
alias TraceFunc = fn void(char* message);

<*
Callback type (C: `JPH_AssertFailureFunc`).
*>
alias AssertFailureFunc = fn bool(char* expression, char* message, char* file, uint line);

<*
Callback type (C: `JPH_JobFunction`).
*>
alias JobFunction = fn void(void* arg);

<*
Callback type (C: `JPH_QueueJobCallback`).
*>
alias QueueJobCallback = fn void(void* context, JobFunction job, void* arg);

<*
Callback type (C: `JPH_QueueJobsCallback`).
*>
alias QueueJobsCallback = fn void(void* context, JobFunction job, void** args, uint count);

<*
Callback type (C: `JPH_TireMaxImpulseCallback`).
*>
alias TireMaxImpulseCallback = fn void(void* user_data, uint wheel_index, float* out_longitudinal_impulse, float* out_lateral_impulse, float suspension_impulse, float longitudinal_friction, float lateral_friction, float longitudinal_slip, float lateral_slip, float delta_time);

<*
Default collision tolerance.
*>
const DEFAULT_COLLISION_TOLERANCE = 1.0e-4f;

<*
Default penetration tolerance.
*>
const DEFAULT_PENETRATION_TOLERANCE = 1.0e-4f;

<*
Default convex radius.
*>
const DEFAULT_CONVEX_RADIUS = 0.05f;

<*
Slop used when projecting capsules.
*>
const CAPSULE_PROJECTION_SLOP = 0.02f;

<*
Maximum number of physics jobs.
*>
const MAX_PHYSICS_JOBS = 2048;

<*
Maximum number of physics barriers.
*>
const MAX_PHYSICS_BARRIERS = 8;

<*
Invalid collision group id.
*>
const INVALID_COLLISION_GROUP_ID = 0xFFFFFFFFu;

<*
Invalid collision subgroup id.
*>
const INVALID_COLLISION_SUBGROUP_ID = 0xFFFFFFFFu;

<*
Pi constant.
*>
const M_PI = 3.14159265358979323846f;

<*
Boolean type used by the joltc C API (32-bit unsigned integer).
*>
alias Bool = uint;

<*
Registers the default memory allocator with Jolt.

C: `JPH_RegisterDefaultAllocator`
*>
extern fn void register_default_allocator() @cname("JPH_RegisterDefaultAllocator");

<*
Creates the Jolt factory. Call before creating any Jolt objects.

C: `JPH_CreateFactory`
*>
extern fn void create_factory() @cname("JPH_CreateFactory");

<*
Destroys the Jolt factory. Call after destroying all Jolt objects.

C: `JPH_DestroyFactory`
*>
extern fn void destroy_factory() @cname("JPH_DestroyFactory");

<*
Registers all Jolt object types for serialization.

C: `JPH_RegisterTypes`
*>
extern fn void register_types() @cname("JPH_RegisterTypes");

<*
Unregisters all Jolt object types.

C: `JPH_UnregisterTypes`
*>
extern fn void unregister_types() @cname("JPH_UnregisterTypes");

<*
Sets the callback that receives trace messages from Jolt.

C: `JPH_SetTraceHandler`
*>
extern fn void set_trace_handler(TraceFunc handler) @cname("JPH_SetTraceHandler");

<*
Sets the callback invoked when a Jolt assertion fails.

C: `JPH_SetAssertFailureHandler`
*>
extern fn void set_assert_failure_handler(AssertFailureFunc handler) @cname("JPH_SetAssertFailureHandler");
