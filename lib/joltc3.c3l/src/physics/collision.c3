module jolt::physics::collision;

import jolt::math;
import jolt::physics::body;

<*
Alias for `uint` (C: `JPH_ObjectLayer`).
*>
alias ObjectLayer = uint;

<*
Alias for `uint` (C: `JPH_CollisionGroupID`).
*>
alias CollisionGroupID = uint;

<*
Alias for `uint` (C: `JPH_CollisionSubGroupID`).
*>
alias CollisionSubGroupID = uint;

<*
Filter class to test if two objects can collide based on their object layer. Used while finding collision pairs.
*>
typedef ObjectLayerPairFilter = void;

<*
Filter class for object layers
*>
typedef ObjectLayerFilter = void;

<*
Filter class
*>
typedef ShapeFilter = void;

<*
Filter class used during the simulation (PhysicsSystem::Update) to filter out collisions at shape level
*>
typedef SimShapeFilter = void;

<*
This structure describes the surface of (part of) a shape. You should inherit from it to define additional
information that is interesting for the simulation. The 2 materials involved in a contact could be used
to decide which sound or particle effects to play.
If you inherit from this material, don't forget to create a suitable default material in sDefault
*>
typedef PhysicsMaterial = void;

<*
Class that provides an interface for doing precise collision detection against the broad and then the narrow phase.
Unlike a BroadPhaseQuery, the NarrowPhaseQuery will test against shapes and will return collision information against triangles, spheres etc.
*>
typedef NarrowPhaseQuery = void;

<*
A listener class that receives collision contact events. It can be registered through PhysicsSystem::SetContactListener.
Only a single contact listener can be registered. A common pattern is to create a contact listener that casts Body::GetUserData
to a game object and then forwards the call to a handler specific for that game object.
Typically this is done on both objects involved in a collision event.
Note that contact listener callbacks are called from multiple threads at the same time when all bodies are locked, this means you cannot
use PhysicsSystem::GetBodyInterface / PhysicsSystem::GetBodyLockInterface but must use PhysicsSystem::GetBodyInterfaceNoLock / PhysicsSystem::GetBodyLockInterfaceNoLock instead.
If you use a locking interface, the simulation will deadlock. You're only allowed to read from the bodies and you can't change physics state.
While a callback can come from multiple threads, all callbacks relating to a single body pair are serialized.
For EMotionQuality::Discrete bodies, during every 'collision step' in a PhysicsSystem::Update, you will receive at most one OnContactAdded/Persisted/Removed call per body/sub shape pair.
For EMotionQuality::LinearCast bodies, you may get an OnContactAdded followed by an OnContactPersisted for the same body/sub shape pair.
This happens when a body collides both in the discrete and the continuous collision detection stage.
*>
typedef ContactListener = void;

<*
Manifold class, describes the contact surface between two bodies
*>
typedef ContactManifold = void;

<*
Abstract class that checks if two CollisionGroups collide
*>
typedef GroupFilter = void;

<*
Implementation of GroupFilter that stores a bit table with one bit per sub shape ID pair to determine if they collide or not
The collision rules:
- If one of the objects is in the cInvalidGroup the objects will collide.
- If the objects are in different groups they will collide.
- If they're in the same group but their collision filter is different they will not collide.
- If they're in the same group and their collision filters match, we'll use the SubGroupID and the table below.
For N = 6 sub groups the table will look like:
		            sub group 1 --->
		sub group 2 x.....
		     |      ox....
		     |      oox...
		     V      ooox..
		            oooox.
		            ooooox
* 'x' means sub group 1 == sub group 2 and we define this to never collide.
* 'o' is a bit that we have to store that defines if the sub groups collide or not.
* '.' is a bit we don't need to store because the table is symmetric, we take care that group 2 > group 1 by swapping sub group 1 and sub group 2 if needed.
The total number of bits we need to store is (N * (N - 1)) / 2
*>
typedef GroupFilterTable = void;

<*
Class that contains all information of two colliding shapes
*>
struct CollideShapeResult
{
	<*
	Contact point on the surface of shape 1 (in world space or relative to base offset)
	*>
	Vec3 contact_point_on1;
	<*
	Contact point on the surface of shape 2 (in world space or relative to base offset). If the penetration depth is 0, this will be the same as mContactPointOn1.
	*>
	Vec3 contact_point_on2;
	<*
	Direction to move shape 2 out of collision along the shortest path (magnitude is meaningless, in world space). You can use -mPenetrationAxis.Normalized() as contact normal.
	*>
	Vec3 penetration_axis;
	<*
	Penetration depth (move shape 2 by this distance to resolve the collision). If CollideShapeSettings::mMaxSeparationDistance > 0 this number can be negative to indicate that the objects are separated by -mPenetrationDepth. The contact points are the closest points in that case.
	*>
	float penetration_depth;
	<*
	Sub shape ID that identifies the face on shape 1
	*>
	SubShapeID sub_shape_id1;
	<*
	Sub shape ID that identifies the face on shape 2
	*>
	SubShapeID sub_shape_id2;
	<*
	BodyID to which shape 2 belongs to
	*>
	BodyID body_id2;
	<*
	Number of vertices in shape1_faces.
	*>
	uint shape1_face_count;
	Vec3* shape1_faces;
	<*
	Number of vertices in shape2_faces.
	*>
	uint shape2_face_count;
	Vec3* shape2_faces;
}

<*
When a contact point is added or persisted, the callback gets a chance to override certain properties of the contact constraint.
The values are filled in with their defaults by the system so the callback doesn't need to modify anything, but it can if it wants to.
*>
struct ContactSettings
{
	<*
	Combined friction for the body pair (see: PhysicsSystem::SetCombineFriction)
	*>
	float combined_friction;
	<*
	Combined restitution for the body pair (see: PhysicsSystem::SetCombineRestitution)
	*>
	float combined_restitution;
	<*
	Scale factor for the inverse mass of body 1 (0 = infinite mass, 1 = use original mass, 2 = body has half the mass). For the same contact pair, you should strive to keep the value the same over time.
	*>
	float inv_mass_scale1;
	<*
	Scale factor for the inverse inertia of body 1 (usually same as mInvMassScale1)
	*>
	float inv_inertia_scale1;
	<*
	Scale factor for the inverse mass of body 2 (0 = infinite mass, 1 = use original mass, 2 = body has half the mass). For the same contact pair, you should strive to keep the value the same over time.
	*>
	float inv_mass_scale2;
	<*
	Scale factor for the inverse inertia of body 2 (usually same as mInvMassScale2)
	*>
	float inv_inertia_scale2;
	<*
	If the contact should be treated as a sensor vs body contact (no collision response)
	*>
	Bool is_sensor;
	<*
	Relative linear surface velocity between the bodies (world space surface velocity of body 2 - world space surface velocity of body 1), can be used to create a conveyor belt effect
	*>
	Vec3 relative_linear_surface_velocity;
	<*
	Relative angular surface velocity between the bodies (world space angular surface velocity of body 2 - world space angular surface velocity of body 1). Note that this angular velocity is relative to the center of mass of body 1, so if you want it relative to body 2's center of mass you need to add body 2 angular velocity x (body 1 world space center of mass - body 2 world space center of mass) to mRelativeLinearSurfaceVelocity.
	*>
	Vec3 relative_angular_surface_velocity;
}

<*
Settings to be passed with a collision query
*>
struct CollideSettingsBase
{
	<*
	How active edges (edges that a moving object should bump into) are handled
	*>
	ActiveEdgeMode active_edge_mode;
	<*
	If colliding faces should be collected or only the collision point
	*>
	CollectFacesMode collect_faces_mode;
	<*
	If objects are closer than this distance, they are considered to be colliding (used for GJK) (unit: meter)
	*>
	float collision_tolerance;
	<*
	A factor that determines the accuracy of the penetration depth calculation. If the change of the squared distance is less than tolerance * current_penetration_depth^2 the algorithm will terminate. (unit: dimensionless)
	*>
	float penetration_tolerance;
	<*
	When mActiveEdgeMode is CollideOnlyWithActive a movement direction can be provided. When hitting an inactive edge, the system will select the triangle normal as penetration depth only if it impedes the movement less than with the calculated penetration depth.
	*>
	Vec3 active_edge_movement_direction;
}

<*
Settings to be passed with a collision query
*>
struct CollideShapeSettings
{
	<*
	Base settings shared by collision queries.
	*>
	CollideSettingsBase base;
	<*
	When > 0 contacts in the vicinity of the query shape can be found. All nearest contacts that are not further away than this distance will be found.
	Note that in this case CollideShapeResult::mPenetrationDepth can become negative to indicate that objects are not overlapping. (unit: meter)
	*>
	float max_separation_distance;
	<*
	How backfacing triangles should be treated
	*>
	BackFaceMode back_face_mode;
}

<*
Settings to be passed with a shape cast
*>
struct ShapeCastSettings
{
	<*
	Base settings shared by collision queries.
	*>
	CollideSettingsBase base;
	<*
	How backfacing triangles should be treated (should we report moving from back to front for triangle based shapes, e.g. for MeshShape/HeightFieldShape?)
	*>
	BackFaceMode back_face_mode_triangles;
	<*
	How backfacing convex objects should be treated (should we report starting inside an object and moving out?)
	*>
	BackFaceMode back_face_mode_convex;
	<*
	Indicates if we want to shrink the shape by the convex radius and then expand it again. This speeds up collision detection and gives a more accurate normal at the cost of a more 'rounded' shape.
	*>
	bool use_shrunken_shape_and_convex_radius;
	<*
	When true, and the shape is intersecting at the beginning of the cast (fraction = 0) then this will calculate the deepest penetration point (costing additional CPU time)
	*>
	bool return_deepest_point;
}

<*
Settings to be passed with a ray cast
*>
struct RayCastSettings
{
	<*
	How backfacing triangles should be treated (should we report back facing hits for triangle based shapes, e.g. MeshShape/HeightFieldShape?)
	*>
	BackFaceMode back_face_mode_triangles;
	<*
	How backfacing convex objects should be treated (should we report back facing hits for convex shapes?)
	*>
	BackFaceMode back_face_mode_convex;
	<*
	If convex shapes should be treated as solid. When true, a ray starting inside a convex shape will generate a hit at fraction 0.
	*>
	bool treat_convex_as_solid;
}

<*
Structure that holds a ray cast or other object cast hit
*>
struct BroadPhaseCastResult
{
	<*
	Body that was hit
	*>
	BodyID body_id;
	<*
	Hit fraction of the ray/object [0, 1], HitPoint = Start + mFraction * (End - Start)
	*>
	float fraction;
}

<*
Specialization of cast result against a shape
*>
struct RayCastResult
{
	<*
	Body that was hit.
	*>
	BodyID body_id;
	<*
	Hit fraction of the ray in the range [0, 1].
	*>
	float fraction;
	<*
	Sub shape ID of shape that we collided against
	*>
	SubShapeID sub_shape_id2;
}

<*
Structure that holds the result of colliding a point against a shape
*>
struct CollidePointResult
{
	<*
	Body that was hit
	*>
	BodyID body_id;
	<*
	Sub shape ID of shape that we collided against
	*>
	SubShapeID sub_shape_id2;
}

<*
Result of a shape cast test
*>
struct ShapeCastResult
{
	<*
	Contact point on the surface of shape 1.
	*>
	Vec3 contact_point_on1;
	<*
	Contact point on the surface of shape 2.
	*>
	Vec3 contact_point_on2;
	<*
	Direction to move shape 2 out of collision along the shortest path.
	*>
	Vec3 penetration_axis;
	<*
	Penetration depth needed to resolve the collision.
	*>
	float penetration_depth;
	<*
	Sub shape ID that identifies the face on shape 1.
	*>
	SubShapeID sub_shape_id1;
	<*
	Sub shape ID that identifies the face on shape 2.
	*>
	SubShapeID sub_shape_id2;
	<*
	Body ID to which shape 2 belongs.
	*>
	BodyID body_id2;
	<*
	This is the fraction where the shape hit the other shape: CenterOfMassOnHit = Start + value * (End - Start)
	*>
	float fraction;
	<*
	True if the shape was hit from the back side
	*>
	bool is_back_face_hit;
}

<*
Two objects collide with each other if:
- Both don't have a group filter
- The first group filter says that the objects can collide
- Or if there's no filter for the first object, the second group filter says the objects can collide
*>
struct CollisionGroup
{
	GroupFilter* group_filter;
	<*
	ID of the collision group.
	*>
	CollisionGroupID group_id;
	<*
	ID of the collision sub group.
	*>
	CollisionSubGroupID sub_group_id;
}

<*
A structure that contains the estimated contact and friction impulses and the resulting body velocities
*>
struct CollisionEstimationResult
{
	<*
	The estimated linear velocity of body 1 after collision
	*>
	Vec3 linear_velocity1;
	<*
	The estimated angular velocity of body 1 after collision
	*>
	Vec3 angular_velocity1;
	<*
	The estimated linear velocity of body 2 after collision
	*>
	Vec3 linear_velocity2;
	<*
	The estimated angular velocity of body 2 after collision
	*>
	Vec3 angular_velocity2;
	<*
	Point at which friction was applied (relative to mBaseOffset of the manifold)
	*>
	Vec3 friction_point;
	<*
	Estimated linear friction impulse (kg m / s)
	*>
	Vec3 friction_impulse;
	<*
	Estimated angular friction impulse around the world space normal (kg m^2 / s)
	*>
	float angular_friction_impulse;
	<*
	Number of contact impulses in contact_impulses.
	*>
	uint contact_impulse_count;
	float* contact_impulses;
}

<*
Callback function type for the should_collide procedure of ObjectLayerFilter_Procs (C: `JPH_ObjectLayerFilter_Procs.ShouldCollide`).
*>
alias ObjectLayerFilter_ProcsShouldCollideFn = fn bool(void* user_data, ObjectLayer layer);
<*
Filter class for object layers
*>
struct ObjectLayerFilter_Procs
{
	<*
	Function to filter out object layers when doing collision query test (return true to allow testing against objects with this layer)
	*>
	ObjectLayerFilter_ProcsShouldCollideFn should_collide;
}

<*
Callback function type for the should_collide procedure of ShapeFilter_Procs (C: `JPH_ShapeFilter_Procs.ShouldCollide`).
*>
alias ShapeFilter_ProcsShouldCollideFn = fn bool(void* user_data, Shape* shape2, SubShapeID* sub_shape_id_of_shape2);
<*
Callback function type for the should_collide2 procedure of ShapeFilter_Procs (C: `JPH_ShapeFilter_Procs.ShouldCollide2`).
*>
alias ShapeFilter_ProcsShouldCollide2Fn = fn bool(void* user_data, Shape* shape1, SubShapeID* sub_shape_id_of_shape1, Shape* shape2, SubShapeID* sub_shape_id_of_shape2);
<*
Filter class
*>
struct ShapeFilter_Procs
{
	<*
	Filter function to determine if two shapes should collide. Returns true if the filter passes.
	This overload is called when querying a shape vs a shape (e.g. collide object / cast object).
	It is called at each level of the shape hierarchy, so if you have a compound shape with a box, this function will be called twice.
	It will not be called on triangles that are part of another shape, i.e a mesh shape will not trigger a callback per triangle. You can filter out individual triangles in the CollisionCollector::AddHit function by their sub shape ID.
	Param inShape1: 1st shape that is colliding
	Param inSubShapeIDOfShape1: The sub shape ID that will lead from the root shape to inShape1 (i.e. the shape that is used to collide or cast against shape 2)
	Param inShape2: 2nd shape that is colliding
	Param inSubShapeIDOfShape2: The sub shape ID that will lead from the root shape to inShape2 (i.e. the shape of mBodyID2)
	*>
	ShapeFilter_ProcsShouldCollideFn should_collide;
	<*
	Filter function for shape versus shape queries. Returns true if the filter passes.
	*>
	ShapeFilter_ProcsShouldCollide2Fn should_collide2;
}

<*
Callback function type for the should_collide procedure of SimShapeFilter_Procs (C: `JPH_SimShapeFilter_Procs.ShouldCollide`).
*>
alias SimShapeFilter_ProcsShouldCollideFn = fn bool(void* user_data, Body* body1, Shape* shape1, SubShapeID* sub_shape_id_of_shape1, Body* body2, Shape* shape2, SubShapeID* sub_shape_id_of_shape2);
<*
Filter class used during the simulation (PhysicsSystem::Update) to filter out collisions at shape level
*>
struct SimShapeFilter_Procs
{
	<*
	Filter function to determine if two shapes should collide. Returns true if the filter passes.
	This overload is called during the simulation (PhysicsSystem::Update) and must be registered with PhysicsSystem::SetSimShapeFilter.
	It is called at each level of the shape hierarchy, so if you have a compound shape with a box, this function will be called twice.
	It will not be called on triangles that are part of another shape, i.e a mesh shape will not trigger a callback per triangle.
	Note that this function is called from multiple threads and must be thread safe. All properties are read only.
	Param inBody1: 1st body that is colliding
	Param inShape1: 1st shape that is colliding
	Param inSubShapeIDOfShape1: The sub shape ID that will lead from inBody1.GetShape() to inShape1
	Param inBody2: 2nd body that is colliding
	Param inShape2: 2nd shape that is colliding
	Param inSubShapeIDOfShape2: The sub shape ID that will lead from inBody2.GetShape() to inShape2
	*>
	SimShapeFilter_ProcsShouldCollideFn should_collide;
}

<*
Callback function type for the on_contact_validate procedure of ContactListener_Procs (C: `JPH_ContactListener_Procs.OnContactValidate`).
*>
alias ContactListener_ProcsOnContactValidateFn = fn ValidateResult(void* user_data, Body* body1, Body* body2, RVec3* base_offset, CollideShapeResult* collision_result);
<*
Callback function type for the on_contact_added procedure of ContactListener_Procs (C: `JPH_ContactListener_Procs.OnContactAdded`).
*>
alias ContactListener_ProcsOnContactAddedFn = fn void(void* user_data, Body* body1, Body* body2, ContactManifold* manifold, ContactSettings* settings);
<*
Callback function type for the on_contact_persisted procedure of ContactListener_Procs (C: `JPH_ContactListener_Procs.OnContactPersisted`).
*>
alias ContactListener_ProcsOnContactPersistedFn = fn void(void* user_data, Body* body1, Body* body2, ContactManifold* manifold, ContactSettings* settings);
<*
Callback function type for the on_contact_removed procedure of ContactListener_Procs (C: `JPH_ContactListener_Procs.OnContactRemoved`).
*>
alias ContactListener_ProcsOnContactRemovedFn = fn void(void* user_data, SubShapeIDPair* sub_shape_pair);
<*
A listener class that receives collision contact events. It can be registered through PhysicsSystem::SetContactListener.
Only a single contact listener can be registered. A common pattern is to create a contact listener that casts Body::GetUserData
to a game object and then forwards the call to a handler specific for that game object.
Typically this is done on both objects involved in a collision event.
Note that contact listener callbacks are called from multiple threads at the same time when all bodies are locked, this means you cannot
use PhysicsSystem::GetBodyInterface / PhysicsSystem::GetBodyLockInterface but must use PhysicsSystem::GetBodyInterfaceNoLock / PhysicsSystem::GetBodyLockInterfaceNoLock instead.
If you use a locking interface, the simulation will deadlock. You're only allowed to read from the bodies and you can't change physics state.
While a callback can come from multiple threads, all callbacks relating to a single body pair are serialized.
For EMotionQuality::Discrete bodies, during every 'collision step' in a PhysicsSystem::Update, you will receive at most one OnContactAdded/Persisted/Removed call per body/sub shape pair.
For EMotionQuality::LinearCast bodies, you may get an OnContactAdded followed by an OnContactPersisted for the same body/sub shape pair.
This happens when a body collides both in the discrete and the continuous collision detection stage.
*>
struct ContactListener_Procs
{
	<*
	Called after detecting a collision between a body pair, but before calling OnContactAdded and before adding the contact constraint.
	If the function rejects the contact, the contact will not be processed by the simulation.
	This is a rather expensive time to reject a contact point since a lot of the collision detection has happened already, make sure you
	filter out the majority of undesired body pairs through the ObjectLayerPairFilter that is registered on the PhysicsSystem.

	This function may not be called again the next update if a contact persists and no new contact pairs between sub shapes are found.

	Note that this callback is called when all bodies are locked, so don't use any locking functions! See detailed class description of ContactListener.

	Body 1 will have a motion type that is larger or equal than body 2's motion type (order from large to small: dynamic -> kinematic -> static). When motion types are equal, they are ordered by BodyID.

	The collision result (inCollisionResult) is reported relative to inBaseOffset.
	*>
	ContactListener_ProcsOnContactValidateFn on_contact_validate;
	<*
	Called whenever a new contact point is detected.

	Note that this callback is called when all bodies are locked, so don't use any locking functions! See detailed class description of ContactListener.

	Body 1 and 2 will be sorted such that body 1 ID < body 2 ID, so body 1 may not be dynamic.

	Note that only active bodies will report contacts, as soon as a body goes to sleep the contacts between that body and all other
	bodies will receive an OnContactRemoved callback, if this is the case then Body::IsActive() will return false during the callback.

	When contacts are added, the constraint solver has not run yet, so the collision impulse is unknown at that point.
	The velocities of inBody1 and inBody2 are the velocities before the contact has been resolved, so you can use this to
	estimate the collision impulse to e.g. determine the volume of the impact sound to play (see: EstimateCollisionResponse).
	*>
	ContactListener_ProcsOnContactAddedFn on_contact_added;
	<*
	Called whenever a contact is detected that was also detected last update.

	Note that this callback is called when all bodies are locked, so don't use any locking functions! See detailed class description of ContactListener.

	Body 1 and 2 will be sorted such that body 1 ID < body 2 ID, so body 1 may not be dynamic.

	If the structure of the shape of a body changes between simulation steps (e.g. by adding/removing a child shape of a compound shape),
	it is possible that the same sub shape ID used to identify the removed child shape is now reused for a different child shape. The physics
	system cannot detect this, so may send a 'contact persisted' callback even though the contact is now on a different child shape. You can
	detect this by keeping the old shape (before adding/removing a part) around until the next PhysicsSystem::Update (when the OnContactPersisted
	callbacks are triggered) and resolving the sub shape ID against both the old and new shape to see if they still refer to the same child shape.
	*>
	ContactListener_ProcsOnContactPersistedFn on_contact_persisted;
	<*
	Called whenever a contact was detected last update but is not detected anymore.

	Note that this callback is called when all bodies are locked, so don't use any locking functions! See detailed class description of ContactListener.

	Beware when trying to access the bodies at the time of callback:
	- Some properties of the bodies are being modified from another thread at the same time.
	Things that the simulation doesn't modify are safe to read (e.g. user data, if sensor, if added to system etc.).
	Things that the simulation does modify (e.g. position, rotation, velocity, bounding box) are not safe to read.
	Checking Body::IsActive may return that the body is active but another thread can be in the process of making it go to sleep.
	Writing to the bodies is not allowed.
	- The body may have been removed and destroyed (you'll receive an OnContactRemoved callback in the PhysicsSystem::Update after the body has been removed). Check that the body still exists.

	If you need the properties that are being written, cache what you need in the OnContactAdded and OnContactPersisted callbacks and store it in a separate structure to use during this callback.
	Alternatively, you could just record that the contact was removed and process it after PhysicsSystem::Update.

	Body 1 and 2 will be sorted such that body 1 ID < body 2 ID, so body 1 may not be dynamic.

	The sub shape IDs were created in the previous simulation step, so if the structure of a shape changes (e.g. by adding/removing a child shape of a compound shape),
	the sub shape ID may not be valid / may not point to the same sub shape anymore.
	If you want to know if this is the last contact between the two bodies, use PhysicsSystem::WereBodiesInContact.
	*>
	ContactListener_ProcsOnContactRemovedFn on_contact_removed;
}

<*
Return value for the OnContactValidate callback. Determines if the contact is being processed or not.
Results are ordered so that the strongest accept has the lowest number and the strongest reject the highest number (which allows for easy combining of results)

Jolt: JPH::ValidateResult
*>
constset ValidateResult : int
{
	// Accept this and any further contact points for this body pair
	ACCEPT_ALL_CONTACTS_FOR_THIS_BODY_PAIR = 0,
	// Accept this contact only (and continue calling this callback for every contact manifold for the same body pair)
	ACCEPT_CONTACT = 1,
	// Reject this contact only (but process any other contact manifolds for the same body pair)
	REJECT_CONTACT = 2,
	// Rejects this and any further contact points for this body pair
	REJECT_ALL_CONTACTS_FOR_THIS_BODY_PAIR = 3,
	COUNT = 4,
	FORCE32 = 2147483647,
}

<*
How collision detection functions will treat back facing triangles

Jolt: JPH::EBackFaceMode
*>
constset BackFaceMode : int
{
	// Ignore collision with back facing surfaces/triangles
	IGNORE_BACK_FACES = 0,
	// Collide with back facing surfaces/triangles
	COLLIDE_WITH_BACK_FACES = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
How to treat active/inactive edges.
An active edge is an edge that either has no neighbouring edge or if the angle between the two connecting faces is too large, see: ActiveEdges

Jolt: JPH::EActiveEdgeMode
*>
constset ActiveEdgeMode : int
{
	// Do not collide with inactive edges. For physics simulation, this gives less ghost collisions.
	COLLIDE_ONLY_WITH_ACTIVE = 0,
	// Collide with all edges. Use this when you're interested in all collisions.
	COLLIDE_WITH_ALL = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Whether or not to collect faces, used by CastShape and CollideShape

Jolt: JPH::ECollectFacesMode
*>
constset CollectFacesMode : int
{
	// mShape1/2Face is desired
	COLLECT_FACES = 0,
	// mShape1/2Face is not desired
	NO_FACES = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
C enum (C: `JPH_CollisionCollectorType`).
*>
constset CollisionCollectorType : int
{
	ALL_HIT = 0,
	ALL_HIT_SORTED = 1,
	CLOSEST_HIT = 2,
	ANY_HIT = 3,
	COUNT = 4,
	FORCE32 = 2147483647,
}

<*
Frees the face arrays allocated in a collision result.

C: `JPH_CollideShapeResult_FreeMembers`
*>
extern fn void CollideShapeResult.free_members(CollideShapeResult* self) @cname("JPH_CollideShapeResult_FreeMembers");

<*
Frees the memory allocated for the contact impulse array.

C: `JPH_CollisionEstimationResult_FreeMembers`
*>
extern fn void CollisionEstimationResult.free_members(CollisionEstimationResult* self) @cname("JPH_CollisionEstimationResult_FreeMembers");

<*
Destroys the ObjectLayerPairFilter instance.

C: `JPH_ObjectLayerPairFilter_Destroy`
*>
extern fn void ObjectLayerPairFilter.destroy(ObjectLayerPairFilter* self) @cname("JPH_ObjectLayerPairFilter_Destroy");

<*
Filter class to test if two objects can collide based on their object layer. Used while finding collision pairs.
Uses group bits and mask bits. Two layers can collide if Object1.Group & Object2.Mask is non-zero and Object2.Group & Object1.Mask is non-zero.
The behavior is similar to that in e.g. Bullet.
This implementation works together with BroadPhaseLayerInterfaceMask and ObjectVsBroadPhaseLayerFilterMask.

Jolt: JPH::ObjectLayerPairFilterMask::ObjectLayerPairFilterMask (constructor)

C: `JPH_ObjectLayerPairFilterMask_Create`
*>
extern fn ObjectLayerPairFilter* object_layer_pair_filter_mask_create() @cname("JPH_ObjectLayerPairFilterMask_Create");

<*
Construct an ObjectLayer from a group and mask bits.

Jolt: JPH::ObjectLayerPairFilterMask::sGetObjectLayer

C: `JPH_ObjectLayerPairFilterMask_GetObjectLayer`
*>
extern fn ObjectLayer object_layer_pair_filter_mask_get_object_layer(uint group, uint mask) @cname("JPH_ObjectLayerPairFilterMask_GetObjectLayer");

<*
Get the group bits from an ObjectLayer.

Jolt: JPH::ObjectLayerPairFilterMask::sGetGroup

C: `JPH_ObjectLayerPairFilterMask_GetGroup`
*>
extern fn uint object_layer_pair_filter_mask_get_group(ObjectLayer layer) @cname("JPH_ObjectLayerPairFilterMask_GetGroup");

<*
Get the mask bits from an ObjectLayer.

Jolt: JPH::ObjectLayerPairFilterMask::sGetMask

C: `JPH_ObjectLayerPairFilterMask_GetMask`
*>
extern fn uint object_layer_pair_filter_mask_get_mask(ObjectLayer layer) @cname("JPH_ObjectLayerPairFilterMask_GetMask");

<*
Constructs the table with inNumObjectLayers Layers, initially all layer pairs are disabled.

Jolt: JPH::ObjectLayerPairFilterTable::ObjectLayerPairFilterTable (constructor)

C: `JPH_ObjectLayerPairFilterTable_Create`
*>
extern fn ObjectLayerPairFilter* object_layer_pair_filter_table_create(uint num_object_layers) @cname("JPH_ObjectLayerPairFilterTable_Create");

<*
Disable collision between two object layers.

Jolt: JPH::ObjectLayerPairFilterTable::DisableCollision

C: `JPH_ObjectLayerPairFilterTable_DisableCollision`
*>
extern fn void object_layer_pair_filter_table_disable_collision(ObjectLayerPairFilter* object_filter, ObjectLayer layer1, ObjectLayer layer2) @cname("JPH_ObjectLayerPairFilterTable_DisableCollision");

<*
Enable collision between two object layers.

Jolt: JPH::ObjectLayerPairFilterTable::EnableCollision

C: `JPH_ObjectLayerPairFilterTable_EnableCollision`
*>
extern fn void object_layer_pair_filter_table_enable_collision(ObjectLayerPairFilter* object_filter, ObjectLayer layer1, ObjectLayer layer2) @cname("JPH_ObjectLayerPairFilterTable_EnableCollision");

<*
Returns true if two layers can collide.

Jolt: JPH::ObjectLayerPairFilterTable::ShouldCollide

C: `JPH_ObjectLayerPairFilterTable_ShouldCollide`
*>
extern fn bool object_layer_pair_filter_table_should_collide(ObjectLayerPairFilter* object_filter, ObjectLayer layer1, ObjectLayer layer2) @cname("JPH_ObjectLayerPairFilterTable_ShouldCollide");

<*
Don't allow copy constructing this base class, but allow derived classes to copy themselves.

Jolt: JPH::PhysicsMaterial::PhysicsMaterial (constructor)

C: `JPH_PhysicsMaterial_Create`
*>
extern fn PhysicsMaterial* physics_material_create(char* name, uint color) @cname("JPH_PhysicsMaterial_Create");

<*
Destroys the PhysicsMaterial instance.

Jolt: JPH::PhysicsMaterial::Release

C: `JPH_PhysicsMaterial_Destroy`
*>
extern fn void PhysicsMaterial.destroy(PhysicsMaterial* self) @cname("JPH_PhysicsMaterial_Destroy");

<*
Gets the debug name.

Jolt: JPH::PhysicsMaterial::GetDebugName

C: `JPH_PhysicsMaterial_GetDebugName`
*>
extern fn char* PhysicsMaterial.get_debug_name(PhysicsMaterial* self) @cname("JPH_PhysicsMaterial_GetDebugName");

<*
Gets the debug color.

Jolt: JPH::PhysicsMaterial::GetDebugColor

C: `JPH_PhysicsMaterial_GetDebugColor`
*>
extern fn uint PhysicsMaterial.get_debug_color(PhysicsMaterial* self) @cname("JPH_PhysicsMaterial_GetDebugColor");

<*
Destroys the GroupFilter instance.

Jolt: JPH::GroupFilter::Release

C: `JPH_GroupFilter_Destroy`
*>
extern fn void GroupFilter.destroy(GroupFilter* self) @cname("JPH_GroupFilter_Destroy");

<*
Check if two groups collide.

Jolt: JPH::GroupFilter::CanCollide

C: `JPH_GroupFilter_CanCollide`
*>
extern fn bool GroupFilter.can_collide(GroupFilter* self, CollisionGroup* group1, CollisionGroup* group2) @cname("JPH_GroupFilter_CanCollide");

<*
Constructs the table with inNumSubGroups subgroups, initially all collision pairs are enabled except when the sub group ID is the same.

Jolt: JPH::GroupFilterTable::GroupFilterTable (constructor)

C: `JPH_GroupFilterTable_Create`
*>
extern fn GroupFilterTable* group_filter_table_create(uint num_sub_groups) @cname("JPH_GroupFilterTable_Create");

<*
Disable collision between two sub groups.

Jolt: JPH::GroupFilterTable::DisableCollision

C: `JPH_GroupFilterTable_DisableCollision`
*>
extern fn void GroupFilterTable.disable_collision(GroupFilterTable* self, CollisionSubGroupID sub_group1, CollisionSubGroupID sub_group2) @cname("JPH_GroupFilterTable_DisableCollision");

<*
Enable collision between two sub groups.

Jolt: JPH::GroupFilterTable::EnableCollision

C: `JPH_GroupFilterTable_EnableCollision`
*>
extern fn void GroupFilterTable.enable_collision(GroupFilterTable* self, CollisionSubGroupID sub_group1, CollisionSubGroupID sub_group2) @cname("JPH_GroupFilterTable_EnableCollision");

<*
Check if the collision between two subgroups is enabled.

Jolt: JPH::GroupFilterTable::IsCollisionEnabled

C: `JPH_GroupFilterTable_IsCollisionEnabled`
*>
extern fn bool GroupFilterTable.is_collision_enabled(GroupFilterTable* self, CollisionSubGroupID sub_group1, CollisionSubGroupID sub_group2) @cname("JPH_GroupFilterTable_IsCollisionEnabled");

<*
Returns the point at the given distance along the ray.

C: `JPH_RayCast_GetPointOnRay`
*>
extern fn void ray_cast_get_point_on_ray(Vec3* origin, Vec3* direction, float fraction, Vec3* result) @cname("JPH_RayCast_GetPointOnRay");

<*
Returns the point at the given distance along the ray.

C: `JPH_RRayCast_GetPointOnRay`
*>
extern fn void r_ray_cast_get_point_on_ray(RVec3* origin, Vec3* direction, float fraction, RVec3* result) @cname("JPH_RRayCast_GetPointOnRay");

<*
Initializes the CollideShapeSettings with default values.

C: `JPH_CollideShapeSettings_Init`
*>
extern fn void CollideShapeSettings.init(CollideShapeSettings* self) @cname("JPH_CollideShapeSettings_Init");

<*
Initializes the ShapeCastSettings with default values.

C: `JPH_ShapeCastSettings_Init`
*>
extern fn void ShapeCastSettings.init(ShapeCastSettings* self) @cname("JPH_ShapeCastSettings_Init");

<*
Cast a ray, allows collecting multiple hits. Note that this version is more flexible but also slightly slower than the CastRay function that returns only a single hit.
If you want the surface normal of the hit use Body::GetWorldSpaceSurfaceNormal(collected sub shape ID, inRay.GetPointOnRay(collected fraction)) on body with collected body ID.

Jolt: JPH::NarrowPhaseQuery::CastRay

C: `JPH_NarrowPhaseQuery_CastRay`
*>
extern fn bool NarrowPhaseQuery.cast_ray(NarrowPhaseQuery* self, RVec3* origin, Vec3* direction, RayCastResult* hit, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter) @cname("JPH_NarrowPhaseQuery_CastRay");

<*
Cast a ray, allows collecting multiple hits. Note that this version is more flexible but also slightly slower than the CastRay function that returns only a single hit.
If you want the surface normal of the hit use Body::GetWorldSpaceSurfaceNormal(collected sub shape ID, inRay.GetPointOnRay(collected fraction)) on body with collected body ID.

Jolt: JPH::NarrowPhaseQuery::CastRay

C: `JPH_NarrowPhaseQuery_CastRay2`
*>
extern fn bool NarrowPhaseQuery.cast_ray2(NarrowPhaseQuery* self, RVec3* origin, Vec3* direction, RayCastSettings* ray_cast_settings, CastRayCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CastRay2");

<*
Cast a ray, allows collecting multiple hits. Note that this version is more flexible but also slightly slower than the CastRay function that returns only a single hit.
If you want the surface normal of the hit use Body::GetWorldSpaceSurfaceNormal(collected sub shape ID, inRay.GetPointOnRay(collected fraction)) on body with collected body ID.

Jolt: JPH::NarrowPhaseQuery::CastRay

C: `JPH_NarrowPhaseQuery_CastRay3`
*>
extern fn bool NarrowPhaseQuery.cast_ray3(NarrowPhaseQuery* self, RVec3* origin, Vec3* direction, RayCastSettings* ray_cast_settings, CollisionCollectorType collector_type, CastRayResultCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CastRay3");

<*
Check if inPoint is inside any shapes. For this tests all shapes are treated as if they were solid.
For a mesh shape, this test will only provide sensible information if the mesh is a closed manifold.
For each shape that collides, ioCollector will receive a hit.

Jolt: JPH::NarrowPhaseQuery::CollidePoint

C: `JPH_NarrowPhaseQuery_CollidePoint`
*>
extern fn bool NarrowPhaseQuery.collide_point(NarrowPhaseQuery* self, RVec3* point, CollidePointCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CollidePoint");

<*
Check if inPoint is inside any shapes. For this tests all shapes are treated as if they were solid.
For a mesh shape, this test will only provide sensible information if the mesh is a closed manifold.
For each shape that collides, ioCollector will receive a hit.

Jolt: JPH::NarrowPhaseQuery::CollidePoint

C: `JPH_NarrowPhaseQuery_CollidePoint2`
*>
extern fn bool NarrowPhaseQuery.collide_point2(NarrowPhaseQuery* self, RVec3* point, CollisionCollectorType collector_type, CollidePointResultCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CollidePoint2");

<*
Collide a shape with the system
Param inShape: Shape to test
Param inShapeScale: Scale in local space of shape
Param inCenterOfMassTransform: Center of mass transform for the shape
Param inCollideShapeSettings: Settings
Param inBaseOffset: All hit results will be returned relative to this offset, can be zero to get results in world position, but when you're testing far from the origin you get better precision by picking a position that's closer e.g. inCenterOfMassTransform.GetTranslation() since floats are most accurate near the origin
Param ioCollector: Collector that receives the hits
Param inBroadPhaseLayerFilter: Filter that filters at broadphase level
Param inObjectLayerFilter: Filter that filters at layer level
Param inBodyFilter: Filter that filters at body level
Param inShapeFilter: Filter that filters at shape level.

Jolt: JPH::NarrowPhaseQuery::CollideShape

C: `JPH_NarrowPhaseQuery_CollideShape`
*>
extern fn bool NarrowPhaseQuery.collide_shape(NarrowPhaseQuery* self, Shape* shape, Vec3* scale, RMat4* center_of_mass_transform, CollideShapeSettings* settings, RVec3* base_offset, CollideShapeCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CollideShape");

<*
Collide a shape with the system
Param inShape: Shape to test
Param inShapeScale: Scale in local space of shape
Param inCenterOfMassTransform: Center of mass transform for the shape
Param inCollideShapeSettings: Settings
Param inBaseOffset: All hit results will be returned relative to this offset, can be zero to get results in world position, but when you're testing far from the origin you get better precision by picking a position that's closer e.g. inCenterOfMassTransform.GetTranslation() since floats are most accurate near the origin
Param ioCollector: Collector that receives the hits
Param inBroadPhaseLayerFilter: Filter that filters at broadphase level
Param inObjectLayerFilter: Filter that filters at layer level
Param inBodyFilter: Filter that filters at body level
Param inShapeFilter: Filter that filters at shape level.

Jolt: JPH::NarrowPhaseQuery::CollideShape

C: `JPH_NarrowPhaseQuery_CollideShape2`
*>
extern fn bool NarrowPhaseQuery.collide_shape2(NarrowPhaseQuery* self, Shape* shape, Vec3* scale, RMat4* center_of_mass_transform, CollideShapeSettings* settings, RVec3* base_offset, CollisionCollectorType collector_type, CollideShapeResultCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CollideShape2");

<*
Cast a shape and report any hits to ioCollector
Param inShapeCast: The shape cast and its position and direction
Param inShapeCastSettings: Settings for the shape cast
Param inBaseOffset: All hit results will be returned relative to this offset, can be zero to get results in world position, but when you're testing far from the origin you get better precision by picking a position that's closer e.g. inShapeCast.mCenterOfMassStart.GetTranslation() since floats are most accurate near the origin
Param ioCollector: Collector that receives the hits
Param inBroadPhaseLayerFilter: Filter that filters at broadphase level
Param inObjectLayerFilter: Filter that filters at layer level
Param inBodyFilter: Filter that filters at body level
Param inShapeFilter: Filter that filters at shape level.

Jolt: JPH::NarrowPhaseQuery::CastShape

C: `JPH_NarrowPhaseQuery_CastShape`
*>
extern fn bool NarrowPhaseQuery.cast_shape(NarrowPhaseQuery* self, Shape* shape, RMat4* world_transform, Vec3* direction, ShapeCastSettings* settings, RVec3* base_offset, CastShapeCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CastShape");

<*
Cast a shape and report any hits to ioCollector
Param inShapeCast: The shape cast and its position and direction
Param inShapeCastSettings: Settings for the shape cast
Param inBaseOffset: All hit results will be returned relative to this offset, can be zero to get results in world position, but when you're testing far from the origin you get better precision by picking a position that's closer e.g. inShapeCast.mCenterOfMassStart.GetTranslation() since floats are most accurate near the origin
Param ioCollector: Collector that receives the hits
Param inBroadPhaseLayerFilter: Filter that filters at broadphase level
Param inObjectLayerFilter: Filter that filters at layer level
Param inBodyFilter: Filter that filters at body level
Param inShapeFilter: Filter that filters at shape level.

Jolt: JPH::NarrowPhaseQuery::CastShape

C: `JPH_NarrowPhaseQuery_CastShape2`
*>
extern fn bool NarrowPhaseQuery.cast_shape2(NarrowPhaseQuery* self, Shape* shape, RMat4* world_transform, Vec3* direction, ShapeCastSettings* settings, RVec3* base_offset, CollisionCollectorType collector_type, CastShapeResultCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter, BodyFilter* body_filter, ShapeFilter* shape_filter) @cname("JPH_NarrowPhaseQuery_CastShape2");

<*
Sets the C callback procedures used by object layer filters.

C: `JPH_ObjectLayerFilter_SetProcs`
*>
extern fn void object_layer_filter_set_procs(ObjectLayerFilter_Procs* procs) @cname("JPH_ObjectLayerFilter_SetProcs");

<*
Filter class for object layers.

C: `JPH_ObjectLayerFilter_Create`
*>
extern fn ObjectLayerFilter* object_layer_filter_create(void* user_data) @cname("JPH_ObjectLayerFilter_Create");

<*
Destroys the ObjectLayerFilter instance.

C: `JPH_ObjectLayerFilter_Destroy`
*>
extern fn void ObjectLayerFilter.destroy(ObjectLayerFilter* self) @cname("JPH_ObjectLayerFilter_Destroy");

<*
Sets the C callback procedures used by shape filters.

C: `JPH_ShapeFilter_SetProcs`
*>
extern fn void shape_filter_set_procs(ShapeFilter_Procs* procs) @cname("JPH_ShapeFilter_SetProcs");

<*
Filter class.

C: `JPH_ShapeFilter_Create`
*>
extern fn ShapeFilter* shape_filter_create(void* user_data) @cname("JPH_ShapeFilter_Create");

<*
Destroys the ShapeFilter instance.

C: `JPH_ShapeFilter_Destroy`
*>
extern fn void ShapeFilter.destroy(ShapeFilter* self) @cname("JPH_ShapeFilter_Destroy");

<*
Used during NarrowPhase queries and TransformedShape queries. Set to the body ID of inShape2 before calling ShouldCollide.
Provides context to the filter to indicate which body is colliding.

Jolt: JPH::ShapeFilter::mBodyID2 (field)

C: `JPH_ShapeFilter_GetBodyID2`
*>
extern fn BodyID ShapeFilter.get_body_id2(ShapeFilter* self) @cname("JPH_ShapeFilter_GetBodyID2");

<*
Used during NarrowPhase queries and TransformedShape queries. Set to the body ID of inShape2 before calling ShouldCollide.
Provides context to the filter to indicate which body is colliding.

Jolt: JPH::ShapeFilter::mBodyID2 (field)

C: `JPH_ShapeFilter_SetBodyID2`
*>
extern fn void ShapeFilter.set_body_id2(ShapeFilter* self, BodyID id) @cname("JPH_ShapeFilter_SetBodyID2");

<*
Sets the C callback procedures used by simulation shape filters.

C: `JPH_SimShapeFilter_SetProcs`
*>
extern fn void sim_shape_filter_set_procs(SimShapeFilter_Procs* procs) @cname("JPH_SimShapeFilter_SetProcs");

<*
Filter class used during the simulation (PhysicsSystem::Update) to filter out collisions at shape level.

C: `JPH_SimShapeFilter_Create`
*>
extern fn SimShapeFilter* sim_shape_filter_create(void* user_data) @cname("JPH_SimShapeFilter_Create");

<*
Destroys the SimShapeFilter instance.

C: `JPH_SimShapeFilter_Destroy`
*>
extern fn void SimShapeFilter.destroy(SimShapeFilter* self) @cname("JPH_SimShapeFilter_Destroy");

<*
Sets the C callback procedures used by all contact listeners.

C: `JPH_ContactListener_SetProcs`
*>
extern fn void contact_listener_set_procs(ContactListener_Procs* procs) @cname("JPH_ContactListener_SetProcs");

<*
A listener class that receives collision contact events. It can be registered through PhysicsSystem::SetContactListener.
Only a single contact listener can be registered. A common pattern is to create a contact listener that casts Body::GetUserData
to a game object and then forwards the call to a handler specific for that game object.
Typically this is done on both objects involved in a collision event.
Note that contact listener callbacks are called from multiple threads at the same time when all bodies are locked, this means you cannot
use PhysicsSystem::GetBodyInterface / PhysicsSystem::GetBodyLockInterface but must use PhysicsSystem::GetBodyInterfaceNoLock / PhysicsSystem::GetBodyLockInterfaceNoLock instead.
If you use a locking interface, the simulation will deadlock. You're only allowed to read from the bodies and you can't change physics state.
While a callback can come from multiple threads, all callbacks relating to a single body pair are serialized.
For EMotionQuality::Discrete bodies, during every 'collision step' in a PhysicsSystem::Update, you will receive at most one OnContactAdded/Persisted/Removed call per body/sub shape pair.
For EMotionQuality::LinearCast bodies, you may get an OnContactAdded followed by an OnContactPersisted for the same body/sub shape pair.
This happens when a body collides both in the discrete and the continuous collision detection stage.

C: `JPH_ContactListener_Create`
*>
extern fn ContactListener* contact_listener_create(void* user_data) @cname("JPH_ContactListener_Create");

<*
Destroys the ContactListener instance.

C: `JPH_ContactListener_Destroy`
*>
extern fn void ContactListener.destroy(ContactListener* self) @cname("JPH_ContactListener_Destroy");

<*
Normal for this manifold, direction along which to move body 2 out of collision along the shortest path.

Jolt: JPH::ContactManifold::mWorldSpaceNormal (field)

C: `JPH_ContactManifold_GetWorldSpaceNormal`
*>
extern fn void ContactManifold.get_world_space_normal(ContactManifold* self, Vec3* result) @cname("JPH_ContactManifold_GetWorldSpaceNormal");

<*
Penetration depth (move shape 2 by this distance to resolve the collision). If this value is negative, this is a speculative contact point and may not actually result in a velocity change as during solving the bodies may not actually collide.

Jolt: JPH::ContactManifold::mPenetrationDepth (field)

C: `JPH_ContactManifold_GetPenetrationDepth`
*>
extern fn float ContactManifold.get_penetration_depth(ContactManifold* self) @cname("JPH_ContactManifold_GetPenetrationDepth");

<*
Sub shapes that formed this manifold (note that when multiple manifolds are combined because they're coplanar, we lose some information here because we only keep track of one sub shape pair that we encounter, see description at Body::SetUseManifoldReduction).

Jolt: JPH::ContactManifold::mSubShapeID1 (field)

C: `JPH_ContactManifold_GetSubShapeID1`
*>
extern fn SubShapeID ContactManifold.get_sub_shape_id1(ContactManifold* self) @cname("JPH_ContactManifold_GetSubShapeID1");

<*
Returns the sub shape ID of the second shape in the contact manifold.

C: `JPH_ContactManifold_GetSubShapeID2`
*>
extern fn SubShapeID ContactManifold.get_sub_shape_id2(ContactManifold* self) @cname("JPH_ContactManifold_GetSubShapeID2");

<*
Returns the number of contact points in the manifold.

C: `JPH_ContactManifold_GetPointCount`
*>
extern fn uint ContactManifold.get_point_count(ContactManifold* self) @cname("JPH_ContactManifold_GetPointCount");

<*
Access to the world space contact positions.

Jolt: JPH::ContactManifold::GetWorldSpaceContactPointOn1

C: `JPH_ContactManifold_GetWorldSpaceContactPointOn1`
*>
extern fn void ContactManifold.get_world_space_contact_point_on1(ContactManifold* self, uint index, RVec3* result) @cname("JPH_ContactManifold_GetWorldSpaceContactPointOn1");

<*
Gets the world space contact point on.

Jolt: JPH::ContactManifold::GetWorldSpaceContactPointOn2

C: `JPH_ContactManifold_GetWorldSpaceContactPointOn2`
*>
extern fn void ContactManifold.get_world_space_contact_point_on2(ContactManifold* self, uint index, RVec3* result) @cname("JPH_ContactManifold_GetWorldSpaceContactPointOn2");

<*
Collides two shapes and reports the results through the collector.

C: `JPH_CollisionDispatch_CollideShapeVsShape`
*>
extern fn bool collision_dispatch_collide_shape_vs_shape(Shape* shape1, Shape* shape2, Vec3* scale1, Vec3* scale2, Mat4* center_of_mass_transform1, Mat4* center_of_mass_transform2, CollideShapeSettings* collide_shape_settings, CollideShapeCollectorCallback callback, void* user_data, ShapeFilter* shape_filter) @cname("JPH_CollisionDispatch_CollideShapeVsShape");

<*
Casts a shape against another shape in local space and reports the results through the collector.

C: `JPH_CollisionDispatch_CastShapeVsShapeLocalSpace`
*>
extern fn bool collision_dispatch_cast_shape_vs_shape_local_space(Vec3* direction, Shape* shape1, Shape* shape2, Vec3* scale1_in_shape2_local_space, Vec3* scale2, Mat4* center_of_mass_transform1_in_shape2_local_space, Mat4* center_of_mass_world_transform2, ShapeCastSettings* shape_cast_settings, CastShapeCollectorCallback callback, void* user_data, ShapeFilter* shape_filter) @cname("JPH_CollisionDispatch_CastShapeVsShapeLocalSpace");

<*
Casts a shape against another shape in world space and reports the results through the collector.

C: `JPH_CollisionDispatch_CastShapeVsShapeWorldSpace`
*>
extern fn bool collision_dispatch_cast_shape_vs_shape_world_space(Vec3* direction, Shape* shape1, Shape* shape2, Vec3* scale1, Vec3* in_scale2, Mat4* center_of_mass_world_transform1, Mat4* center_of_mass_world_transform2, ShapeCastSettings* shape_cast_settings, CastShapeCollectorCallback callback, void* user_data, ShapeFilter* shape_filter) @cname("JPH_CollisionDispatch_CastShapeVsShapeWorldSpace");

<*
Estimates the contact impulses and resulting body velocity changes for a collision.

C: `JPH_EstimateCollisionResponse`
*>
extern fn void estimate_collision_response(Body* body1, Body* body2, ContactManifold* manifold, ContactSettings* contact_settings, float min_velocity_for_restitution, uint num_iterations, CollisionEstimationResult* result) @cname("JPH_EstimateCollisionResponse");
