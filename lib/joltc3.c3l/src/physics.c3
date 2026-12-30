module jolt::physics;

import jolt::core;
import jolt::geometry;
import jolt::math;
import jolt::renderer;

<*
A listener class that receives a callback before every physics simulation step
*>
typedef PhysicsStepListener = void;

<*
The main class for the physics system. It contains all rigid bodies and simulates them.
The main simulation is performed by the Update() call on multiple threads (if the JobSystem is configured to use them). Please refer to the general architecture overview in the Docs folder for more information.
*>
typedef PhysicsSystem = void;

<*
Settings used to construct a PhysicsSystem. Selects the broad phase layer interface, the object-layer pair filter and the object-vs-broadphase-layer filter, all of which must outlive the physics system.
*>
struct PhysicsSystemSettings
{
	<*
	Maximum number of bodies the physics system can hold.
	*>
	uint max_bodies;
	<*
	Number of body mutexes; use 0 to auto-detect.
	*>
	uint num_body_mutexes;
	<*
	Maximum number of body pairs that can be processed.
	*>
	uint max_body_pairs;
	<*
	Maximum number of contact constraints that can be created.
	*>
	uint max_contact_constraints;
	<*
	Reserved padding for alignment. Do not use.
	*>
	uint _padding;
	BroadPhaseLayerInterface* broad_phase_layer_interface;
	ObjectLayerPairFilter* object_layer_pair_filter;
	ObjectVsBroadPhaseLayerFilter* object_vs_broad_phase_layer_filter;
}

<*
Value struct (C: `JPH_PhysicsSettings`).
*>
struct PhysicsSettings
{
	<*
	Size of body pairs array, corresponds to the maximum amount of potential body pairs that can be in flight at any time.
	Setting this to a low value will use less memory but slow down simulation as threads may run out of narrow phase work.
	*>
	int max_in_flight_body_pairs;
	<*
	How many PhysicsStepListeners to notify in 1 batch
	*>
	int step_listeners_batch_size;
	<*
	How many step listener batches are needed before spawning another job (set to INT_MAX if no parallelism is desired)
	*>
	int step_listener_batches_per_job;
	<*
	Baumgarte stabilization factor (how much of the position error to 'fix' in 1 update) (unit: dimensionless, 0 = nothing, 1 = 100%)
	*>
	float baumgarte;
	<*
	Radius around objects inside which speculative contact points will be detected. Note that if this is too big
	you will get ghost collisions as speculative contacts are based on the closest points during the collision detection
	step which may not be the actual closest points by the time the two objects hit (unit: meters)
	*>
	float speculative_contact_distance;
	<*
	How much bodies are allowed to sink into each other (unit: meters)
	*>
	float penetration_slop;
	<*
	Fraction of its inner radius a body must move per step to enable casting for the LinearCast motion quality
	*>
	float linear_cast_threshold;
	<*
	Fraction of its inner radius a body may penetrate another body for the LinearCast motion quality
	*>
	float linear_cast_max_penetration;
	<*
	Max distance to use to determine if two points are on the same plane for determining the contact manifold between two shape faces (unit: meter)
	*>
	float manifold_tolerance;
	<*
	Maximum distance to correct in a single iteration when solving position constraints (unit: meters)
	*>
	float max_penetration_distance;
	<*
	Maximum relative delta position for body pairs to be able to reuse collision results from last frame (units: meter^2)
	1 mm
	*>
	float body_pair_cache_max_delta_position_sq;
	<*
	Maximum relative delta orientation for body pairs to be able to reuse collision results from last frame, stored as cos(max angle / 2)
	cos(2 degrees / 2)
	*>
	float body_pair_cache_cos_max_delta_rotation_div2;
	<*
	Maximum angle between normals that allows manifolds between different sub shapes of the same body pair to be combined
	cos(5 degree)
	*>
	float contact_normal_cos_max_delta_rotation;
	<*
	Maximum allowed distance between old and new contact point to preserve contact forces for warm start (units: meter^2)
	1 cm
	*>
	float contact_point_preserve_lambda_max_dist_sq;
	<*
	Number of solver velocity iterations to run
	Note that this needs to be >= 2 in order for friction to work (friction is applied using the non-penetration impulse from the previous iteration)
	*>
	uint num_velocity_steps;
	<*
	Number of solver position iterations to run
	*>
	uint num_position_steps;
	<*
	Minimal velocity needed before a collision can be elastic. If the relative velocity between colliding objects
	in the direction of the contact normal is lower than this, the restitution will be zero regardless of the configured
	value. This lets an object settle sooner. Must be a positive number. (unit: m)
	*>
	float min_velocity_for_restitution;
	<*
	Time before object is allowed to go to sleep (unit: seconds)
	*>
	float time_before_sleep;
	<*
	To detect if an object is sleeping, we use 3 points:
	- The center of mass.
	- The centers of the faces of the bounding box that are furthest away from the center.
	The movement of these points is tracked and if the velocity of all 3 points is lower than this value,
	the object is allowed to go to sleep. Must be a positive number. (unit: m/s)
	*>
	float point_velocity_sleep_threshold;
	<*
	Whether or not to use warm starting for constraints (initially applying previous frames impulses)
	*>
	bool constraint_warm_start;
	<*
	Whether or not to use the body pair cache, which removes the need for narrow phase collision detection when orientation between two bodies didn't change
	*>
	bool use_body_pair_contact_cache;
	<*
	Whether or not to reduce manifolds with similar contact normals into one contact manifold (see description at Body::SetUseManifoldReduction)
	*>
	bool use_manifold_reduction;
	<*
	If we split up large islands into smaller parallel batches of work (to improve performance)
	*>
	bool use_large_island_splitter;
	<*
	If objects can go to sleep or not
	*>
	bool allow_sleeping;
	<*
	When false, we prevent collision against non-active (shared) edges. Mainly for debugging the algorithm.
	*>
	bool check_active_edges;
}

<*
Context information for the step listener
*>
struct PhysicsStepListenerContext
{
	<*
	Delta time of the current step
	*>
	float delta_time;
	<*
	True if this is the first step
	*>
	Bool is_first_step;
	<*
	True if this is the last step
	*>
	Bool is_last_step;
	<*
	The physics system that is being stepped
	*>
	PhysicsSystem* physics_system;
}

<*
Callback function type for the on_step procedure of PhysicsStepListener_Procs (C: `JPH_PhysicsStepListener_Procs.OnStep`).
*>
alias PhysicsStepListener_ProcsOnStepFn = fn void(void* user_data, PhysicsStepListenerContext* context);
<*
A listener class that receives a callback before every physics simulation step
*>
struct PhysicsStepListener_Procs
{
	<*
	Called before every simulation step (received inCollisionSteps times for every PhysicsSystem::Update(...) call)
	This is called while all body and constraint mutexes are locked. You can read/write bodies and constraints but not add/remove them.
	Multiple listeners can be executed in parallel and it is the responsibility of the listener to avoid race conditions.
	The best way to do this is to have each step listener operate on a subset of the bodies and constraints
	and making sure that these bodies and constraints are not touched by any other step listener.
	Note that this function is not called if there aren't any active bodies or when the physics system is updated with 0 delta time.
	*>
	PhysicsStepListener_ProcsOnStepFn on_step;
}

<*
Enum used by PhysicsSystem to report error conditions during the PhysicsSystem::Update call. This is a bit field, multiple errors can trigger in the same update.

Jolt: JPH::EPhysicsUpdateError
*>
constset PhysicsUpdateError : int
{
	// No errors
	NONE = 0,
	// The manifold cache is full, this means that the total number of contacts between bodies is too high. Some contacts were ignored. Increase inMaxContactConstraints in PhysicsSystem::Init.
	MANIFOLD_CACHE_FULL = 1,
	// The body pair cache is full, this means that too many bodies contacted. Some contacts were ignored. Increase inMaxBodyPairs in PhysicsSystem::Init.
	BODY_PAIR_CACHE_FULL = 2,
	// The contact constraints buffer is full. Some contacts were ignored. Increase inMaxContactConstraints in PhysicsSystem::Init.
	CONTACT_CONSTRAINTS_FULL = 4,
	COUNT = 5,
	FORCE32 = 2147483647,
}

<*
Enum used by AddBody to determine if the body needs to be initially active

Jolt: JPH::EActivation
*>
constset Activation : int
{
	// Activate the body, making it part of the simulation
	ACTIVATE = 0,
	// Leave activation state as it is (will not deactivate an active body)
	DONT_ACTIVATE = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Creates and initializes a physics system using the supplied settings.

Jolt: JPH::PhysicsSystem

C: `JPH_PhysicsSystem_Create`
*>
extern fn PhysicsSystem* physics_system_create(PhysicsSystemSettings* settings) @cname("JPH_PhysicsSystem_Create");

<*
Destroys the physics system. The broad phase layer interface and layer filters are not owned by the physics system and must be destroyed separately.

C: `JPH_PhysicsSystem_Destroy`
*>
extern fn void PhysicsSystem.destroy(PhysicsSystem* self) @cname("JPH_PhysicsSystem_Destroy");

<*
Control the main constants of the physics simulation.

Jolt: JPH::PhysicsSystem::SetPhysicsSettings

C: `JPH_PhysicsSystem_SetPhysicsSettings`
*>
extern fn void PhysicsSystem.set_physics_settings(PhysicsSystem* self, PhysicsSettings* settings) @cname("JPH_PhysicsSystem_SetPhysicsSettings");

<*
Simulation settings.

Jolt: JPH::PhysicsSystem::mPhysicsSettings (field)

C: `JPH_PhysicsSystem_GetPhysicsSettings`
*>
extern fn void PhysicsSystem.get_physics_settings(PhysicsSystem* self, PhysicsSettings* result) @cname("JPH_PhysicsSystem_GetPhysicsSettings");

<*
Optimize the broadphase, needed only if you've added many bodies prior to calling Update() for the first time.
Don't call this every frame as PhysicsSystem::Update spreads out the same work over multiple frames.
If you add many bodies through BodyInterface::AddBodiesPrepare/AddBodiesFinalize and if the bodies in a batch are
in a roughly unoccupied space (e.g. a new level section) then a call to OptimizeBroadPhase is also not needed
as batch adding creates an efficient bounding volume hierarchy.
Don't call this function while bodies are being modified from another thread or use the locking BodyInterface to modify bodies.

Jolt: JPH::PhysicsSystem::OptimizeBroadPhase

C: `JPH_PhysicsSystem_OptimizeBroadPhase`
*>
extern fn void PhysicsSystem.optimize_broad_phase(PhysicsSystem* self) @cname("JPH_PhysicsSystem_OptimizeBroadPhase");

<*
Simulate the system.
The world steps for a total of inDeltaTime seconds. This is divided in inCollisionSteps iterations.
Each iteration consists of collision detection followed by an integration step.
This function internally spawns jobs using inJobSystem and waits for them to complete, so no jobs will be running when this function returns.
The temp allocator is used, for example, to store the list of bodies that are in contact, how they form islands together
and data to solve the contacts between bodies. At the end of the Update call, all allocated memory will have been freed.

Jolt: JPH::PhysicsSystem::Update

C: `JPH_PhysicsSystem_Update`
*>
extern fn PhysicsUpdateError PhysicsSystem.update(PhysicsSystem* self, float delta_time, int collision_steps, TempAllocator* temp_allocator, JobSystem* job_system) @cname("JPH_PhysicsSystem_Update");

<*
Access to the body interface. This interface allows to to create / remove bodies and to change their properties.

Jolt: JPH::PhysicsSystem::GetBodyInterface

C: `JPH_PhysicsSystem_GetBodyInterface`
*>
extern fn BodyInterface* PhysicsSystem.get_body_interface(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetBodyInterface");

<*
Version that does not lock the bodies, use with great care!.

Jolt: JPH::PhysicsSystem::GetBodyInterfaceNoLock

C: `JPH_PhysicsSystem_GetBodyInterfaceNoLock`
*>
extern fn BodyInterface* PhysicsSystem.get_body_interface_no_lock(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetBodyInterfaceNoLock");

<*
Returns a locking interface that locks the body so other threads cannot modify it.

Jolt: JPH::PhysicsSystem::GetBodyLockInterface

C: `JPH_PhysicsSystem_GetBodyLockInterface`
*>
extern fn BodyLockInterface* PhysicsSystem.get_body_lock_interface(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetBodyLockInterface");

<*
Returns a locking interface that won't actually lock the body. Use with great care!.

Jolt: JPH::PhysicsSystem::GetBodyLockInterfaceNoLock

C: `JPH_PhysicsSystem_GetBodyLockInterfaceNoLock`
*>
extern fn BodyLockInterface* PhysicsSystem.get_body_lock_interface_no_lock(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetBodyLockInterfaceNoLock");

<*
Return the BroadPhaseLayerInterface that this class has been initialized with.

Jolt: JPH::PhysicsSystem::GetBroadPhaseLayerInterface

C: `JPH_PhysicsSystem_GetBroadPhaseLayerInterface`
*>
extern fn BroadPhaseLayerInterface* PhysicsSystem.get_broad_phase_layer_interface(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetBroadPhaseLayerInterface");

<*
Broadphase layer filter that decides if two objects can collide, this was passed to the Init function.

Jolt: JPH::PhysicsSystem::GetObjectVsBroadPhaseLayerFilter

C: `JPH_PhysicsSystem_GetObjectVsBroadPhaseLayerFilter`
*>
extern fn ObjectVsBroadPhaseLayerFilter* PhysicsSystem.get_object_vs_broad_phase_layer_filter(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetObjectVsBroadPhaseLayerFilter");

<*
Object layer filter that decides if two objects can collide, this was passed to the Init function.

Jolt: JPH::PhysicsSystem::GetObjectLayerPairFilter

C: `JPH_PhysicsSystem_GetObjectLayerPairFilter`
*>
extern fn ObjectLayerPairFilter* PhysicsSystem.get_object_layer_pair_filter(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetObjectLayerPairFilter");

<*
Access to the broadphase interface that allows coarse collision queries.

Jolt: JPH::PhysicsSystem::GetBroadPhaseQuery

C: `JPH_PhysicsSystem_GetBroadPhaseQuery`
*>
extern fn BroadPhaseQuery* PhysicsSystem.get_broad_phase_query(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetBroadPhaseQuery");

<*
Interface that allows fine collision queries against first the broad phase and then the narrow phase.

Jolt: JPH::PhysicsSystem::GetNarrowPhaseQuery

C: `JPH_PhysicsSystem_GetNarrowPhaseQuery`
*>
extern fn NarrowPhaseQuery* PhysicsSystem.get_narrow_phase_query(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetNarrowPhaseQuery");

<*
Version that does not lock the bodies, use with great care!.

Jolt: JPH::PhysicsSystem::GetNarrowPhaseQueryNoLock

C: `JPH_PhysicsSystem_GetNarrowPhaseQueryNoLock`
*>
extern fn NarrowPhaseQuery* PhysicsSystem.get_narrow_phase_query_no_lock(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetNarrowPhaseQueryNoLock");

<*
Listener that is notified whenever a contact point between two bodies is added/updated/removed.
You can't change contact listener during PhysicsSystem::Update but it can be changed at any other time.

Jolt: JPH::PhysicsSystem::SetContactListener

C: `JPH_PhysicsSystem_SetContactListener`
*>
extern fn void PhysicsSystem.set_contact_listener(PhysicsSystem* self, ContactListener* listener) @cname("JPH_PhysicsSystem_SetContactListener");

<*
Listener that is notified whenever a body is activated/deactivated.

Jolt: JPH::PhysicsSystem::SetBodyActivationListener

C: `JPH_PhysicsSystem_SetBodyActivationListener`
*>
extern fn void PhysicsSystem.set_body_activation_listener(PhysicsSystem* self, BodyActivationListener* listener) @cname("JPH_PhysicsSystem_SetBodyActivationListener");

<*
Set/get the shape filter that will be used during simulation. This can be used to exclude shapes within a body from colliding with each other.
E.g. if you have a high detail and a low detail collision model, you can attach them to the same body in a StaticCompoundShape and use the ShapeFilter
to exclude the high detail collision model when simulating and exclude the low detail collision model when casting rays. Note that in this case
you would need to pass the inverse of inShapeFilter to the CastRay function. Pass a nullptr to disable the shape filter.
The PhysicsSystem does not own the ShapeFilter, make sure it stays alive during the lifetime of the PhysicsSystem.

Jolt: JPH::PhysicsSystem::SetSimShapeFilter

C: `JPH_PhysicsSystem_SetSimShapeFilter`
*>
extern fn void PhysicsSystem.set_sim_shape_filter(PhysicsSystem* self, SimShapeFilter* filter) @cname("JPH_PhysicsSystem_SetSimShapeFilter");

<*
Check if 2 bodies were in contact during the last simulation step. Since contacts are only detected between active bodies, so at least one of the bodies must be active in order for this function to work.
It queries the state at the time of the last PhysicsSystem::Update and will return true if the bodies were in contact, even if one of the bodies was moved / removed afterwards.
This function can be called from any thread when the PhysicsSystem::Update is not running. During PhysicsSystem::Update this function is only valid during contact callbacks:
- During the ContactListener::OnContactAdded callback this function can be used to determine if a different contact pair between the bodies was active in the previous simulation step (function returns true) or if this is the first step that the bodies are touching (function returns false).
- During the ContactListener::OnContactRemoved callback this function can be used to determine if this is the last contact pair between the bodies (function returns false) or if there are other contacts still present (function returns true).

Jolt: JPH::PhysicsSystem::WereBodiesInContact

C: `JPH_PhysicsSystem_WereBodiesInContact`
*>
extern fn bool PhysicsSystem.were_bodies_in_contact(PhysicsSystem* self, BodyID body1, BodyID body2) @cname("JPH_PhysicsSystem_WereBodiesInContact");

<*
Gets the current amount of bodies that are in the body manager.

Jolt: JPH::PhysicsSystem::GetNumBodies

C: `JPH_PhysicsSystem_GetNumBodies`
*>
extern fn uint PhysicsSystem.get_num_bodies(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetNumBodies");

<*
Gets the current amount of active bodies that are in the body manager.

Jolt: JPH::PhysicsSystem::GetNumActiveBodies

C: `JPH_PhysicsSystem_GetNumActiveBodies`
*>
extern fn uint PhysicsSystem.get_num_active_bodies(PhysicsSystem* self, BodyType type) @cname("JPH_PhysicsSystem_GetNumActiveBodies");

<*
Get the maximum amount of bodies that this physics system supports.

Jolt: JPH::PhysicsSystem::GetMaxBodies

C: `JPH_PhysicsSystem_GetMaxBodies`
*>
extern fn uint PhysicsSystem.get_max_bodies(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetMaxBodies");

<*
Returns the number of constraints in the physics system.

C: `JPH_PhysicsSystem_GetNumConstraints`
*>
extern fn uint PhysicsSystem.get_num_constraints(PhysicsSystem* self) @cname("JPH_PhysicsSystem_GetNumConstraints");

<*
Set gravity value.

Jolt: JPH::PhysicsSystem::SetGravity

C: `JPH_PhysicsSystem_SetGravity`
*>
extern fn void PhysicsSystem.set_gravity(PhysicsSystem* self, Vec3* value) @cname("JPH_PhysicsSystem_SetGravity");

<*
This is the global gravity vector.

Jolt: JPH::PhysicsSystem::mGravity (field)

C: `JPH_PhysicsSystem_GetGravity`
*>
extern fn void PhysicsSystem.get_gravity(PhysicsSystem* self, Vec3* result) @cname("JPH_PhysicsSystem_GetGravity");

<*
Add constraint to the world.

Jolt: JPH::PhysicsSystem::AddConstraint

C: `JPH_PhysicsSystem_AddConstraint`
*>
extern fn void PhysicsSystem.add_constraint(PhysicsSystem* self, Constraint* constraint) @cname("JPH_PhysicsSystem_AddConstraint");

<*
Remove constraint from the world.

Jolt: JPH::PhysicsSystem::RemoveConstraint

C: `JPH_PhysicsSystem_RemoveConstraint`
*>
extern fn void PhysicsSystem.remove_constraint(PhysicsSystem* self, Constraint* constraint) @cname("JPH_PhysicsSystem_RemoveConstraint");

<*
Batch add constraints.

Jolt: JPH::PhysicsSystem::AddConstraints

C: `JPH_PhysicsSystem_AddConstraints`
*>
extern fn void PhysicsSystem.add_constraints(PhysicsSystem* self, Constraint** constraints, uint count) @cname("JPH_PhysicsSystem_AddConstraints");

<*
Batch remove constraints.

Jolt: JPH::PhysicsSystem::RemoveConstraints

C: `JPH_PhysicsSystem_RemoveConstraints`
*>
extern fn void PhysicsSystem.remove_constraints(PhysicsSystem* self, Constraint** constraints, uint count) @cname("JPH_PhysicsSystem_RemoveConstraints");

<*
Adds a new step listener.

Jolt: JPH::PhysicsSystem::AddStepListener

C: `JPH_PhysicsSystem_AddStepListener`
*>
extern fn void PhysicsSystem.add_step_listener(PhysicsSystem* self, PhysicsStepListener* listener) @cname("JPH_PhysicsSystem_AddStepListener");

<*
Removes a step listener.

Jolt: JPH::PhysicsSystem::RemoveStepListener

C: `JPH_PhysicsSystem_RemoveStepListener`
*>
extern fn void PhysicsSystem.remove_step_listener(PhysicsSystem* self, PhysicsStepListener* listener) @cname("JPH_PhysicsSystem_RemoveStepListener");

<*
Get copy of the list of all bodies under protection of a lock.
Param outBodyIDs: On return, this will contain the list of BodyIDs.

Jolt: JPH::PhysicsSystem::GetBodies

C: `JPH_PhysicsSystem_GetBodies`
*>
extern fn void PhysicsSystem.get_bodies(PhysicsSystem* self, BodyID* ids, uint count) @cname("JPH_PhysicsSystem_GetBodies");

<*
Get copy of the list of active bodies under protection of a lock.
Param inType: The type of bodies to get
Param outBodyIDs: On return, this will contain the list of BodyIDs.

Jolt: JPH::PhysicsSystem::GetActiveBodies

C: `JPH_PhysicsSystem_GetActiveBodies`
*>
extern fn void PhysicsSystem.get_active_bodies(PhysicsSystem* self, BodyType type, BodyID* ids, uint count) @cname("JPH_PhysicsSystem_GetActiveBodies");

<*
Get the list of active bodies, use GetNumActiveBodies() to find out how long the list is.
Note: Not thread safe. The active bodies list can change at any moment when other threads are doing work. Use GetActiveBodies() if you need a thread safe version.

Jolt: JPH::PhysicsSystem::GetActiveBodiesUnsafe

C: `JPH_PhysicsSystem_GetActiveBodiesUnsafe`
*>
extern fn BodyID* PhysicsSystem.get_active_bodies_unsafe(PhysicsSystem* self, BodyType type) @cname("JPH_PhysicsSystem_GetActiveBodiesUnsafe");

<*
Get a list of all constraints.

Jolt: JPH::PhysicsSystem::GetConstraints

C: `JPH_PhysicsSystem_GetConstraints`
*>
extern fn void PhysicsSystem.get_constraints(PhysicsSystem* self, Constraint** constraints, uint count) @cname("JPH_PhysicsSystem_GetConstraints");

<*
Activates all bodies in the given axis-aligned box that match the given object layer.

C: `JPH_PhysicsSystem_ActivateBodiesInAABox`
*>
extern fn void PhysicsSystem.activate_bodies_in_aa_box(PhysicsSystem* self, AABox* box, ObjectLayer layer) @cname("JPH_PhysicsSystem_ActivateBodiesInAABox");

<*
Draw the state of the bodies (debugging purposes).

Jolt: JPH::PhysicsSystem::DrawBodies

C: `JPH_PhysicsSystem_DrawBodies`
*>
extern fn void PhysicsSystem.draw_bodies(PhysicsSystem* self, DrawSettings* settings, DebugRenderer* renderer, BodyDrawFilter* body_filter) @cname("JPH_PhysicsSystem_DrawBodies");

<*
Draw the constraints only (debugging purposes).

Jolt: JPH::PhysicsSystem::DrawConstraints

C: `JPH_PhysicsSystem_DrawConstraints`
*>
extern fn void PhysicsSystem.draw_constraints(PhysicsSystem* self, DebugRenderer* renderer) @cname("JPH_PhysicsSystem_DrawConstraints");

<*
Draw the constraint limits only (debugging purposes).

Jolt: JPH::PhysicsSystem::DrawConstraintLimits

C: `JPH_PhysicsSystem_DrawConstraintLimits`
*>
extern fn void PhysicsSystem.draw_constraint_limits(PhysicsSystem* self, DebugRenderer* renderer) @cname("JPH_PhysicsSystem_DrawConstraintLimits");

<*
Draw the constraint reference frames only (debugging purposes).

Jolt: JPH::PhysicsSystem::DrawConstraintReferenceFrame

C: `JPH_PhysicsSystem_DrawConstraintReferenceFrame`
*>
extern fn void PhysicsSystem.draw_constraint_reference_frame(PhysicsSystem* self, DebugRenderer* renderer) @cname("JPH_PhysicsSystem_DrawConstraintReferenceFrame");

<*
Sets the C callback procedures used by physics step listeners.

C: `JPH_PhysicsStepListener_SetProcs`
*>
extern fn void physics_step_listener_set_procs(PhysicsStepListener_Procs* procs) @cname("JPH_PhysicsStepListener_SetProcs");

<*
A listener class that receives a callback before every physics simulation step.

C: `JPH_PhysicsStepListener_Create`
*>
extern fn PhysicsStepListener* physics_step_listener_create(void* user_data) @cname("JPH_PhysicsStepListener_Create");

<*
Destroys the PhysicsStepListener instance.

C: `JPH_PhysicsStepListener_Destroy`
*>
extern fn void PhysicsStepListener.destroy(PhysicsStepListener* self) @cname("JPH_PhysicsStepListener_Destroy");

<*
Returns the body with the given ID, or null if it does not exist.

C: `JPH_PhysicsSystem_GetBodyPtr`
*>
extern fn Body* PhysicsSystem.get_body_ptr(PhysicsSystem* self, BodyID body_id) @cname("JPH_PhysicsSystem_GetBodyPtr");

<*
Simulate the system.
The world steps for a total of inDeltaTime seconds. This is divided in inCollisionSteps iterations.
Each iteration consists of collision detection followed by an integration step.
This function internally spawns jobs using inJobSystem and waits for them to complete, so no jobs will be running when this function returns.
The temp allocator is used, for example, to store the list of bodies that are in contact, how they form islands together
and data to solve the contacts between bodies. At the end of the Update call, all allocated memory will have been freed.

Jolt: JPH::PhysicsSystem::Update

C: `JPH_PhysicsSystem_Update2`
*>
extern fn PhysicsUpdateError PhysicsSystem.update2(PhysicsSystem* self, float delta_time, int collision_steps, TempAllocator* temp_allocator, JobSystem* job_system) @cname("JPH_PhysicsSystem_Update2");

<*
Listener that is notified whenever a contact point between a soft body and another body.

Jolt: JPH::PhysicsSystem::SetSoftBodyContactListener

C: `JPH_PhysicsSystem_SetSoftBodyContactListener`
*>
extern fn void PhysicsSystem.set_soft_body_contact_listener(PhysicsSystem* self, SoftBodyContactListener* listener) @cname("JPH_PhysicsSystem_SetSoftBodyContactListener");
