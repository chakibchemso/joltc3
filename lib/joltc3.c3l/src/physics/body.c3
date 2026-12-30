module jolt::physics::body;

import jolt::core;
import jolt::geometry;
import jolt::math;
import jolt::physics::collision;
import jolt::physics::collision::broad_phase;
import jolt::physics::collision::shape;
import jolt::physics::soft_body;

<*
Alias for `uint` (C: `JPH_BodyID`).
*>
alias BodyID = uint;

<*
Class function to filter out bodies, returns true if test should collide with body
*>
typedef BodyFilter = void;

<*
Settings for constructing a rigid body
*>
typedef BodyCreationSettings = void;

<*
Class that provides operations on bodies using a body ID. Note that if you need to do multiple operations on a single body, it is more efficient to lock the body once and combine the operations.
All quantities are in world space unless otherwise specified.
*>
typedef BodyInterface = void;

<*
Base class interface for locking a body. Usually you will use BodyLockRead / BodyLockWrite / BodyLockMultiRead / BodyLockMultiWrite instead.
*>
typedef BodyLockInterface = void;

<*
The Body class only keeps track of state for static bodies, the MotionProperties class keeps the additional state needed for a moving Body. It has a 1-on-1 relationship with the body.
*>
typedef MotionProperties = void;

<*
A rigid body that can be simulated using the physics system
Note that internally all properties (position, velocity etc.) are tracked relative to the center of mass of the object to simplify the simulation of the object.
The offset between the position of the body and the center of mass position of the body is GetShape()->GetCenterOfMass().
The functions that get/set the position of the body all indicate if they are relative to the center of mass or to the original position in which the shape was created.
The linear velocity is also velocity of the center of mass, to correct for this: \f$VelocityCOM = Velocity - AngularVelocity \times ShapeCOM\f$.
*>
typedef Body = void;

<*
A listener class that receives events when a body activates or deactivates.
It can be registered with the BodyManager (or PhysicsSystem).
*>
typedef BodyActivationListener = void;

<*
Class function to filter out bodies for debug rendering, returns true if body should be rendered
*>
typedef BodyDrawFilter = void;

<*
A multi body lock takes a number of body IDs and locks the underlying bodies so that other threads cannot access its members
The common usage pattern is:
		BodyLockInterface lock_interface = physics_system.GetBodyLockInterface(); // Or non-locking interface if the lock is already taken
		const BodyID *body_id = ...; // Obtain IDs to bodies
		int num_body_ids = ...;
		// Scoped lock
		{
			BodyLockMultiRead lock(lock_interface, body_ids, num_body_ids);
			for (int i = 0; i < num_body_ids; ++i)
			{
				const Body *body = lock.GetBody(i);
				if (body != nullptr)
				{
					const Body &body = lock.Body();
					// Do something with body
					...
				}
			}
		}
*>
typedef BodyLockMultiRead = void;

<*
Specialization that locks multiple bodies for writing to. See BodyLockMultiRead for usage patterns.
*>
typedef BodyLockMultiWrite = void;

<*
Describes the mass and inertia properties of a body. Used during body construction only.
*>
struct MassProperties
{
	<*
	Mass of the shape (kg)
	*>
	float mass;
	<*
	Inertia tensor of the shape (kg m^2)
	*>
	Mat4 inertia;
}

<*
Draw settings
Note that there are several debug drawing features that are not exposed through this interface since they use information
that is only available deep inside the simulation update and are mostly there to facilitate debugging Jolt. These options
use DebugRenderer::sInstance to draw.
E.g.:
* To draw contact information, use ContactConstraintManager::sDrawContactManifolds.
* To draw when continuous collision detection is used, use PhysicsSystem::sDrawMotionQualityLinearCast.
* To draw what's going on in a CharacterVirtual update, use CharacterVirtual::sDrawConstraints, CharacterVirtual::sDrawWalkStairs and CharacterVirtual::sDrawStickToFloor.
* To draw the volume of water that interacts with a shape, use Shape::sDrawSubmergedVolumes.
*>
struct DrawSettings
{
	<*
	Draw the GetSupport() function, used for convex collision detection
	*>
	bool draw_get_support_function;
	<*
	When drawing the support function, also draw which direction mapped to a specific support point
	*>
	bool draw_support_direction;
	<*
	Draw the faces that were found colliding during collision detection
	*>
	bool draw_get_supporting_face;
	<*
	Draw the shapes of all bodies
	*>
	bool draw_shape;
	<*
	When mDrawShape is true and this is true, the shapes will be drawn in wireframe instead of solid.
	*>
	bool draw_shape_wireframe;
	<*
	Coloring scheme to use for shapes
	*>
	BodyManager_ShapeColor draw_shape_color;
	<*
	Draw a bounding box per body
	*>
	bool draw_bounding_box;
	<*
	Draw the center of mass for each body
	*>
	bool draw_center_of_mass_transform;
	<*
	Draw the world transform (which can be different than the center of mass) for each body
	*>
	bool draw_world_transform;
	<*
	Draw the velocity vector for each body
	*>
	bool draw_velocity;
	<*
	Draw the mass and inertia (as the box equivalent) for each body
	*>
	bool draw_mass_and_inertia;
	<*
	Draw stats regarding the sleeping algorithm of each body
	*>
	bool draw_sleep_stats;
	<*
	Draw the vertices of soft bodies
	*>
	bool draw_soft_body_vertices;
	<*
	Draw the velocities of the vertices of soft bodies
	*>
	bool draw_soft_body_vertex_velocities;
	<*
	Draw the edge constraints of soft bodies
	*>
	bool draw_soft_body_edge_constraints;
	<*
	Draw the bend constraints of soft bodies
	*>
	bool draw_soft_body_bend_constraints;
	<*
	Draw the volume constraints of soft bodies
	*>
	bool draw_soft_body_volume_constraints;
	<*
	Draw the skin constraints of soft bodies
	*>
	bool draw_soft_body_skin_constraints;
	<*
	Draw the LRA constraints of soft bodies
	*>
	bool draw_soft_body_lra_constraints;
	<*
	Draw the predicted bounds of soft bodies
	*>
	bool draw_soft_body_predicted_bounds;
	<*
	Coloring scheme to use for soft body constraints
	*>
	SoftBodyConstraintColor draw_soft_body_constraint_color;
}

<*
A body lock takes a body ID and locks the underlying body so that other threads cannot access its members
The common usage pattern is:
		BodyLockInterface lock_interface = physics_system.GetBodyLockInterface(); // Or non-locking interface if the lock is already taken
		BodyID body_id = ...; // Obtain ID to body
		// Scoped lock
		{
			BodyLockRead lock(lock_interface, body_id);
			if (lock.Succeeded()) // body_id may no longer be valid
			{
				const Body &body = lock.GetBody();
				// Do something with body
				...
			}
		}
*>
struct BodyLockRead
{
	BodyLockInterface* lock_interface;
	SharedMutex* mutex;
	Body* body;
}

<*
Specialization that locks a body for writing to. See BodyLockRead for usage patterns.
*>
struct BodyLockWrite
{
	BodyLockInterface* lock_interface;
	SharedMutex* mutex;
	Body* body;
}

<*
Callback function type for the should_collide procedure of BodyFilter_Procs (C: `JPH_BodyFilter_Procs.ShouldCollide`).
*>
alias BodyFilter_ProcsShouldCollideFn = fn bool(void* user_data, BodyID body_id);
<*
Callback function type for the should_collide_locked procedure of BodyFilter_Procs (C: `JPH_BodyFilter_Procs.ShouldCollideLocked`).
*>
alias BodyFilter_ProcsShouldCollideLockedFn = fn bool(void* user_data, Body* body_id);
<*
Class function to filter out bodies, returns true if test should collide with body
*>
struct BodyFilter_Procs
{
	<*
	Filter function. Returns true if we should collide with inBodyID
	*>
	BodyFilter_ProcsShouldCollideFn should_collide;
	<*
	Filter function. Returns true if we should collide with inBody (this is called after the body is locked and makes it possible to filter based on body members)
	*>
	BodyFilter_ProcsShouldCollideLockedFn should_collide_locked;
}

<*
Callback function type for the on_body_activated procedure of BodyActivationListener_Procs (C: `JPH_BodyActivationListener_Procs.OnBodyActivated`).
*>
alias BodyActivationListener_ProcsOnBodyActivatedFn = fn void(void* user_data, BodyID body_id, ulong body_user_data);
<*
Callback function type for the on_body_deactivated procedure of BodyActivationListener_Procs (C: `JPH_BodyActivationListener_Procs.OnBodyDeactivated`).
*>
alias BodyActivationListener_ProcsOnBodyDeactivatedFn = fn void(void* user_data, BodyID body_id, ulong body_user_data);
<*
A listener class that receives events when a body activates or deactivates.
It can be registered with the BodyManager (or PhysicsSystem).
*>
struct BodyActivationListener_Procs
{
	<*
	Called whenever a body activates, note this can be called from any thread so make sure your code is thread safe.
	At the time of the callback the body inBodyID will be locked and no bodies can be written/activated/deactivated from the callback.
	*>
	BodyActivationListener_ProcsOnBodyActivatedFn on_body_activated;
	<*
	Called whenever a body deactivates, note this can be called from any thread so make sure your code is thread safe.
	At the time of the callback the body inBodyID will be locked and no bodies can be written/activated/deactivated from the callback.
	*>
	BodyActivationListener_ProcsOnBodyDeactivatedFn on_body_deactivated;
}

<*
Callback function type for the should_draw procedure of BodyDrawFilter_Procs (C: `JPH_BodyDrawFilter_Procs.ShouldDraw`).
*>
alias BodyDrawFilter_ProcsShouldDrawFn = fn bool(void* user_data, Body* body);
<*
Class function to filter out bodies for debug rendering, returns true if body should be rendered
*>
struct BodyDrawFilter_Procs
{
	<*
	Filter function. Returns true if inBody should be rendered
	*>
	BodyDrawFilter_ProcsShouldDrawFn should_draw;
}

<*
Type of body

Jolt: JPH::EBodyType
*>
constset BodyType : int
{
	RIGID = 0,
	SOFT = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Motion type of a physics body

Jolt: JPH::EMotionType
*>
constset MotionType : int
{
	// Non movable
	STATIC = 0,
	// Movable using velocities only, does not respond to forces
	KINEMATIC = 1,
	// Responds to forces as a normal physics object
	DYNAMIC = 2,
	COUNT = 3,
	FORCE32 = 2147483647,
}

<*
Motion quality, or how well it detects collisions when it has a high velocity

Jolt: JPH::EMotionQuality
*>
constset MotionQuality : int
{
	// Update the body in discrete steps. Body will tunnel through thin objects if its velocity is high enough.
	// This is the cheapest way of simulating a body.
	DISCRETE = 0,
	// Update the body using linear casting. When stepping the body, its collision shape is cast from
	// start to destination using the starting rotation. The body will not be able to tunnel through thin
	// objects at high velocity, but tunneling is still possible if the body is long and thin and has high
	// angular velocity. Time is stolen from the object (which means it will move up to the first collision
	// and will not bounce off the surface until the next integration step). This will make the body appear
	// to go slower when it collides with high velocity. In order to not get stuck, the body is always
	// allowed to move by a fraction of it's inner radius, which may eventually lead it to pass through geometry.
	// 
	// Note that if you're using a collision listener, you can receive contact added/persisted notifications of contacts
	// that may in the end not happen. This happens between bodies that are using casting: If bodies A and B collide at t1
	// and B and C collide at t2 where t2 < t1 and A and C don't collide. In this case you may receive an incorrect contact
	// point added callback between A and B (which will be removed the next frame).
	LINEAR_CAST = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Enum used in BodyCreationSettings to indicate how mass and inertia should be calculated

Jolt: JPH::EOverrideMassProperties
*>
constset OverrideMassProperties : int
{
	// Tells the system to calculate the mass and inertia based on density
	CALCULATE_MASS_AND_INERTIA = 0,
	// Tells the system to take the mass from mMassPropertiesOverride and to calculate the inertia based on density of the shapes and to scale it to the provided mass
	CALCULATE_INERTIA = 1,
	// Tells the system to take the mass and inertia from mMassPropertiesOverride
	MASS_AND_INERTIA_PROVIDED = 2,
	JPH_OVERRIDE_MASS_PROPERTIES_COUNT = 3,
	JPH_OVERRIDE_MASS_PROPERTIES_FORCE32 = 2147483647,
}

<*
Enum used in BodyCreationSettings and MotionProperties to indicate which degrees of freedom a body has

Jolt: JPH::EAllowedDOFs
*>
constset AllowedDOFs : int
{
	// All degrees of freedom are allowed
	ALL = 63,
	// Body can move in world space X axis
	TRANSLATION_X = 1,
	// Body can move in world space Y axis
	TRANSLATION_Y = 2,
	// Body can move in world space Z axis
	TRANSLATION_Z = 4,
	// Body can rotate around world space X axis
	ROTATION_X = 8,
	// Body can rotate around world space Y axis
	ROTATION_Y = 16,
	// Body can rotate around world space Z axis
	ROTATION_Z = 32,
	// Body can only move in X and Y axis and rotate around Z axis
	PLANE2_D = 35,
	COUNT = 36,
	FORCE32 = 2147483647,
}

<*
C enum (C: `JPH_BodyManager_ShapeColor`).

Jolt: JPH::EShapeColor
*>
constset BodyManager_ShapeColor : int
{
	// Random color per instance
	INSTANCE_COLOR = 0,
	// Convex = green, scaled = yellow, compound = orange, mesh = red
	SHAPE_TYPE_COLOR = 1,
	// Static = grey, keyframed = green, dynamic = random color per instance
	MOTION_TYPE_COLOR = 2,
	// Static = grey, keyframed = green, dynamic = yellow, sleeping = red
	SLEEP_COLOR = 3,
	// Static = grey, active = random color per island, sleeping = light grey
	ISLAND_COLOR = 4,
	// Color as defined by the PhysicsMaterial of the shape
	MATERIAL_COLOR = 5,
	COUNT = 6,
	FORCE32 = 2147483647,
}

<*
Defines how to color soft body constraints

Jolt: JPH::ESoftBodyConstraintColor
*>
constset SoftBodyConstraintColor : int
{
	CONSTRAINT_TYPE = 0,
	CONSTRAINT_GROUP = 1,
	CONSTRAINT_ORDER = 2,
	COUNT = 3,
	FORCE32 = 2147483647,
}

<*
Initializes the draw settings with default values.

C: `JPH_DrawSettings_InitDefault`
*>
extern fn void DrawSettings.init_default(DrawSettings* self) @cname("JPH_DrawSettings_InitDefault");

<*
Constructor.

Jolt: JPH::BodyCreationSettings::BodyCreationSettings (constructor)

C: `JPH_BodyCreationSettings_Create`
*>
extern fn BodyCreationSettings* body_creation_settings_create() @cname("JPH_BodyCreationSettings_Create");

<*
Constructor.

Jolt: JPH::BodyCreationSettings::BodyCreationSettings (constructor)

C: `JPH_BodyCreationSettings_Create2`
*>
extern fn BodyCreationSettings* body_creation_settings_create2(ShapeSettings* settings, RVec3* position, Quat* rotation, MotionType motion_type, ObjectLayer object_layer) @cname("JPH_BodyCreationSettings_Create2");

<*
Constructor.

Jolt: JPH::BodyCreationSettings::BodyCreationSettings (constructor)

C: `JPH_BodyCreationSettings_Create3`
*>
extern fn BodyCreationSettings* body_creation_settings_create3(Shape* shape, RVec3* position, Quat* rotation, MotionType motion_type, ObjectLayer object_layer) @cname("JPH_BodyCreationSettings_Create3");

<*
Destroys the BodyCreationSettings instance.

C: `JPH_BodyCreationSettings_Destroy`
*>
extern fn void BodyCreationSettings.destroy(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_Destroy");

<*
Position of the body (not of the center of mass).

Jolt: JPH::BodyCreationSettings::mPosition (field)

C: `JPH_BodyCreationSettings_GetPosition`
*>
extern fn void BodyCreationSettings.get_position(BodyCreationSettings* self, RVec3* result) @cname("JPH_BodyCreationSettings_GetPosition");

<*
Position of the body (not of the center of mass).

Jolt: JPH::BodyCreationSettings::mPosition (field)

C: `JPH_BodyCreationSettings_SetPosition`
*>
extern fn void BodyCreationSettings.set_position(BodyCreationSettings* self, RVec3* value) @cname("JPH_BodyCreationSettings_SetPosition");

<*
Rotation of the body.

Jolt: JPH::BodyCreationSettings::mRotation (field)

C: `JPH_BodyCreationSettings_GetRotation`
*>
extern fn void BodyCreationSettings.get_rotation(BodyCreationSettings* self, Quat* result) @cname("JPH_BodyCreationSettings_GetRotation");

<*
Rotation of the body.

Jolt: JPH::BodyCreationSettings::mRotation (field)

C: `JPH_BodyCreationSettings_SetRotation`
*>
extern fn void BodyCreationSettings.set_rotation(BodyCreationSettings* self, Quat* value) @cname("JPH_BodyCreationSettings_SetRotation");

<*
World space linear velocity of the center of mass (m/s).

Jolt: JPH::BodyCreationSettings::mLinearVelocity (field)

C: `JPH_BodyCreationSettings_GetLinearVelocity`
*>
extern fn void BodyCreationSettings.get_linear_velocity(BodyCreationSettings* self, Vec3* velocity) @cname("JPH_BodyCreationSettings_GetLinearVelocity");

<*
World space linear velocity of the center of mass (m/s).

Jolt: JPH::BodyCreationSettings::mLinearVelocity (field)

C: `JPH_BodyCreationSettings_SetLinearVelocity`
*>
extern fn void BodyCreationSettings.set_linear_velocity(BodyCreationSettings* self, Vec3* velocity) @cname("JPH_BodyCreationSettings_SetLinearVelocity");

<*
World space angular velocity (rad/s).

Jolt: JPH::BodyCreationSettings::mAngularVelocity (field)

C: `JPH_BodyCreationSettings_GetAngularVelocity`
*>
extern fn void BodyCreationSettings.get_angular_velocity(BodyCreationSettings* self, Vec3* velocity) @cname("JPH_BodyCreationSettings_GetAngularVelocity");

<*
World space angular velocity (rad/s).

Jolt: JPH::BodyCreationSettings::mAngularVelocity (field)

C: `JPH_BodyCreationSettings_SetAngularVelocity`
*>
extern fn void BodyCreationSettings.set_angular_velocity(BodyCreationSettings* self, Vec3* velocity) @cname("JPH_BodyCreationSettings_SetAngularVelocity");

<*
User data value (can be used by application).

Jolt: JPH::BodyCreationSettings::mUserData (field)

C: `JPH_BodyCreationSettings_GetUserData`
*>
extern fn ulong BodyCreationSettings.get_user_data(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetUserData");

<*
User data value (can be used by application).

Jolt: JPH::BodyCreationSettings::mUserData (field)

C: `JPH_BodyCreationSettings_SetUserData`
*>
extern fn void BodyCreationSettings.set_user_data(BodyCreationSettings* self, ulong value) @cname("JPH_BodyCreationSettings_SetUserData");

<*
Name: Collision settings
The collision layer this body belongs to (determines if two objects can collide).

Jolt: JPH::BodyCreationSettings::mObjectLayer (field)

C: `JPH_BodyCreationSettings_GetObjectLayer`
*>
extern fn ObjectLayer BodyCreationSettings.get_object_layer(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetObjectLayer");

<*
Name: Collision settings
The collision layer this body belongs to (determines if two objects can collide).

Jolt: JPH::BodyCreationSettings::mObjectLayer (field)

C: `JPH_BodyCreationSettings_SetObjectLayer`
*>
extern fn void BodyCreationSettings.set_object_layer(BodyCreationSettings* self, ObjectLayer value) @cname("JPH_BodyCreationSettings_SetObjectLayer");

<*
The collision group this body belongs to (determines if two objects can collide).

Jolt: JPH::BodyCreationSettings::mCollisionGroup (field)

C: `JPH_BodyCreationSettings_GetCollisionGroup`
*>
extern fn void BodyCreationSettings.get_collision_group(BodyCreationSettings* self, CollisionGroup* result) @cname("JPH_BodyCreationSettings_GetCollisionGroup");

<*
The collision group this body belongs to (determines if two objects can collide).

Jolt: JPH::BodyCreationSettings::mCollisionGroup (field)

C: `JPH_BodyCreationSettings_SetCollisionGroup`
*>
extern fn void BodyCreationSettings.set_collision_group(BodyCreationSettings* self, CollisionGroup* value) @cname("JPH_BodyCreationSettings_SetCollisionGroup");

<*
Name: Simulation properties
Motion type, determines if the object is static, dynamic or kinematic.

Jolt: JPH::BodyCreationSettings::mMotionType (field)

C: `JPH_BodyCreationSettings_GetMotionType`
*>
extern fn MotionType BodyCreationSettings.get_motion_type(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetMotionType");

<*
Name: Simulation properties
Motion type, determines if the object is static, dynamic or kinematic.

Jolt: JPH::BodyCreationSettings::mMotionType (field)

C: `JPH_BodyCreationSettings_SetMotionType`
*>
extern fn void BodyCreationSettings.set_motion_type(BodyCreationSettings* self, MotionType value) @cname("JPH_BodyCreationSettings_SetMotionType");

<*
Which degrees of freedom this body has (can be used to limit simulation to 2D).

Jolt: JPH::BodyCreationSettings::mAllowedDOFs (field)

C: `JPH_BodyCreationSettings_GetAllowedDOFs`
*>
extern fn AllowedDOFs BodyCreationSettings.get_allowed_do_fs(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetAllowedDOFs");

<*
Which degrees of freedom this body has (can be used to limit simulation to 2D).

Jolt: JPH::BodyCreationSettings::mAllowedDOFs (field)

C: `JPH_BodyCreationSettings_SetAllowedDOFs`
*>
extern fn void BodyCreationSettings.set_allowed_do_fs(BodyCreationSettings* self, AllowedDOFs value) @cname("JPH_BodyCreationSettings_SetAllowedDOFs");

<*
When this body is created as static, this setting tells the system to create a MotionProperties object so that the object can be switched to kinematic or dynamic.

Jolt: JPH::BodyCreationSettings::mAllowDynamicOrKinematic (field)

C: `JPH_BodyCreationSettings_GetAllowDynamicOrKinematic`
*>
extern fn bool BodyCreationSettings.get_allow_dynamic_or_kinematic(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetAllowDynamicOrKinematic");

<*
When this body is created as static, this setting tells the system to create a MotionProperties object so that the object can be switched to kinematic or dynamic.

Jolt: JPH::BodyCreationSettings::mAllowDynamicOrKinematic (field)

C: `JPH_BodyCreationSettings_SetAllowDynamicOrKinematic`
*>
extern fn void BodyCreationSettings.set_allow_dynamic_or_kinematic(BodyCreationSettings* self, bool value) @cname("JPH_BodyCreationSettings_SetAllowDynamicOrKinematic");

<*
If this body is a sensor. A sensor will receive collision callbacks, but will not cause any collision responses and can be used as a trigger volume. See description at Body::SetIsSensor.

Jolt: JPH::BodyCreationSettings::mIsSensor (field)

C: `JPH_BodyCreationSettings_GetIsSensor`
*>
extern fn bool BodyCreationSettings.get_is_sensor(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetIsSensor");

<*
If this body is a sensor. A sensor will receive collision callbacks, but will not cause any collision responses and can be used as a trigger volume. See description at Body::SetIsSensor.

Jolt: JPH::BodyCreationSettings::mIsSensor (field)

C: `JPH_BodyCreationSettings_SetIsSensor`
*>
extern fn void BodyCreationSettings.set_is_sensor(BodyCreationSettings* self, bool value) @cname("JPH_BodyCreationSettings_SetIsSensor");

<*
If kinematic objects can generate contact points against other kinematic or static objects. See description at Body::SetCollideKinematicVsNonDynamic.

Jolt: JPH::BodyCreationSettings::mCollideKinematicVsNonDynamic (field)

C: `JPH_BodyCreationSettings_GetCollideKinematicVsNonDynamic`
*>
extern fn bool BodyCreationSettings.get_collide_kinematic_vs_non_dynamic(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetCollideKinematicVsNonDynamic");

<*
If kinematic objects can generate contact points against other kinematic or static objects. See description at Body::SetCollideKinematicVsNonDynamic.

Jolt: JPH::BodyCreationSettings::mCollideKinematicVsNonDynamic (field)

C: `JPH_BodyCreationSettings_SetCollideKinematicVsNonDynamic`
*>
extern fn void BodyCreationSettings.set_collide_kinematic_vs_non_dynamic(BodyCreationSettings* self, bool value) @cname("JPH_BodyCreationSettings_SetCollideKinematicVsNonDynamic");

<*
If this body should use manifold reduction (see description at Body::SetUseManifoldReduction).

Jolt: JPH::BodyCreationSettings::mUseManifoldReduction (field)

C: `JPH_BodyCreationSettings_GetUseManifoldReduction`
*>
extern fn bool BodyCreationSettings.get_use_manifold_reduction(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetUseManifoldReduction");

<*
If this body should use manifold reduction (see description at Body::SetUseManifoldReduction).

Jolt: JPH::BodyCreationSettings::mUseManifoldReduction (field)

C: `JPH_BodyCreationSettings_SetUseManifoldReduction`
*>
extern fn void BodyCreationSettings.set_use_manifold_reduction(BodyCreationSettings* self, bool value) @cname("JPH_BodyCreationSettings_SetUseManifoldReduction");

<*
Set to indicate that the gyroscopic force should be applied to this body (aka Dzhanibekov effect, see https://en.wikipedia.org/wiki/Tennis_racket_theorem).

Jolt: JPH::BodyCreationSettings::mApplyGyroscopicForce (field)

C: `JPH_BodyCreationSettings_GetApplyGyroscopicForce`
*>
extern fn bool BodyCreationSettings.get_apply_gyroscopic_force(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetApplyGyroscopicForce");

<*
Set to indicate that the gyroscopic force should be applied to this body (aka Dzhanibekov effect, see https://en.wikipedia.org/wiki/Tennis_racket_theorem).

Jolt: JPH::BodyCreationSettings::mApplyGyroscopicForce (field)

C: `JPH_BodyCreationSettings_SetApplyGyroscopicForce`
*>
extern fn void BodyCreationSettings.set_apply_gyroscopic_force(BodyCreationSettings* self, bool value) @cname("JPH_BodyCreationSettings_SetApplyGyroscopicForce");

<*
Motion quality, or how well it detects collisions when it has a high velocity.

Jolt: JPH::BodyCreationSettings::mMotionQuality (field)

C: `JPH_BodyCreationSettings_GetMotionQuality`
*>
extern fn MotionQuality BodyCreationSettings.get_motion_quality(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetMotionQuality");

<*
Motion quality, or how well it detects collisions when it has a high velocity.

Jolt: JPH::BodyCreationSettings::mMotionQuality (field)

C: `JPH_BodyCreationSettings_SetMotionQuality`
*>
extern fn void BodyCreationSettings.set_motion_quality(BodyCreationSettings* self, MotionQuality value) @cname("JPH_BodyCreationSettings_SetMotionQuality");

<*
Set to indicate that extra effort should be made to try to remove ghost contacts (collisions with internal edges of a mesh). This is more expensive but makes bodies move smoother over a mesh with convex edges.

Jolt: JPH::BodyCreationSettings::mEnhancedInternalEdgeRemoval (field)

C: `JPH_BodyCreationSettings_GetEnhancedInternalEdgeRemoval`
*>
extern fn bool BodyCreationSettings.get_enhanced_internal_edge_removal(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetEnhancedInternalEdgeRemoval");

<*
Set to indicate that extra effort should be made to try to remove ghost contacts (collisions with internal edges of a mesh). This is more expensive but makes bodies move smoother over a mesh with convex edges.

Jolt: JPH::BodyCreationSettings::mEnhancedInternalEdgeRemoval (field)

C: `JPH_BodyCreationSettings_SetEnhancedInternalEdgeRemoval`
*>
extern fn void BodyCreationSettings.set_enhanced_internal_edge_removal(BodyCreationSettings* self, bool value) @cname("JPH_BodyCreationSettings_SetEnhancedInternalEdgeRemoval");

<*
If this body can go to sleep or not.

Jolt: JPH::BodyCreationSettings::mAllowSleeping (field)

C: `JPH_BodyCreationSettings_GetAllowSleeping`
*>
extern fn bool BodyCreationSettings.get_allow_sleeping(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetAllowSleeping");

<*
If this body can go to sleep or not.

Jolt: JPH::BodyCreationSettings::mAllowSleeping (field)

C: `JPH_BodyCreationSettings_SetAllowSleeping`
*>
extern fn void BodyCreationSettings.set_allow_sleeping(BodyCreationSettings* self, bool value) @cname("JPH_BodyCreationSettings_SetAllowSleeping");

<*
Friction of the body (dimensionless number, usually between 0 and 1, 0 = no friction, 1 = friction force equals force that presses the two bodies together). Note that bodies can have negative friction but the combined friction (see PhysicsSystem::SetCombineFriction) should never go below zero.

Jolt: JPH::BodyCreationSettings::mFriction (field)

C: `JPH_BodyCreationSettings_GetFriction`
*>
extern fn float BodyCreationSettings.get_friction(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetFriction");

<*
Friction of the body (dimensionless number, usually between 0 and 1, 0 = no friction, 1 = friction force equals force that presses the two bodies together). Note that bodies can have negative friction but the combined friction (see PhysicsSystem::SetCombineFriction) should never go below zero.

Jolt: JPH::BodyCreationSettings::mFriction (field)

C: `JPH_BodyCreationSettings_SetFriction`
*>
extern fn void BodyCreationSettings.set_friction(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetFriction");

<*
Restitution of body (dimensionless number, usually between 0 and 1, 0 = completely inelastic collision response, 1 = completely elastic collision response). Note that bodies can have negative restitution but the combined restitution (see PhysicsSystem::SetCombineRestitution) should never go below zero.

Jolt: JPH::BodyCreationSettings::mRestitution (field)

C: `JPH_BodyCreationSettings_GetRestitution`
*>
extern fn float BodyCreationSettings.get_restitution(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetRestitution");

<*
Restitution of body (dimensionless number, usually between 0 and 1, 0 = completely inelastic collision response, 1 = completely elastic collision response). Note that bodies can have negative restitution but the combined restitution (see PhysicsSystem::SetCombineRestitution) should never go below zero.

Jolt: JPH::BodyCreationSettings::mRestitution (field)

C: `JPH_BodyCreationSettings_SetRestitution`
*>
extern fn void BodyCreationSettings.set_restitution(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetRestitution");

<*
Linear damping: dv/dt = -c * v. c. Value should be zero or positive and is usually close to 0.

Jolt: JPH::BodyCreationSettings::mLinearDamping (field)

C: `JPH_BodyCreationSettings_GetLinearDamping`
*>
extern fn float BodyCreationSettings.get_linear_damping(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetLinearDamping");

<*
Linear damping: dv/dt = -c * v. c. Value should be zero or positive and is usually close to 0.

Jolt: JPH::BodyCreationSettings::mLinearDamping (field)

C: `JPH_BodyCreationSettings_SetLinearDamping`
*>
extern fn void BodyCreationSettings.set_linear_damping(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetLinearDamping");

<*
Angular damping: dw/dt = -c * w. c. Value should be zero or positive and is usually close to 0.

Jolt: JPH::BodyCreationSettings::mAngularDamping (field)

C: `JPH_BodyCreationSettings_GetAngularDamping`
*>
extern fn float BodyCreationSettings.get_angular_damping(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetAngularDamping");

<*
Angular damping: dw/dt = -c * w. c. Value should be zero or positive and is usually close to 0.

Jolt: JPH::BodyCreationSettings::mAngularDamping (field)

C: `JPH_BodyCreationSettings_SetAngularDamping`
*>
extern fn void BodyCreationSettings.set_angular_damping(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetAngularDamping");

<*
Maximum linear velocity that this body can reach (m/s).

Jolt: JPH::BodyCreationSettings::mMaxLinearVelocity (field)

C: `JPH_BodyCreationSettings_GetMaxLinearVelocity`
*>
extern fn float BodyCreationSettings.get_max_linear_velocity(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetMaxLinearVelocity");

<*
Maximum linear velocity that this body can reach (m/s).

Jolt: JPH::BodyCreationSettings::mMaxLinearVelocity (field)

C: `JPH_BodyCreationSettings_SetMaxLinearVelocity`
*>
extern fn void BodyCreationSettings.set_max_linear_velocity(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetMaxLinearVelocity");

<*
Maximum angular velocity that this body can reach (rad/s).

Jolt: JPH::BodyCreationSettings::mMaxAngularVelocity (field)

C: `JPH_BodyCreationSettings_GetMaxAngularVelocity`
*>
extern fn float BodyCreationSettings.get_max_angular_velocity(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetMaxAngularVelocity");

<*
Maximum angular velocity that this body can reach (rad/s).

Jolt: JPH::BodyCreationSettings::mMaxAngularVelocity (field)

C: `JPH_BodyCreationSettings_SetMaxAngularVelocity`
*>
extern fn void BodyCreationSettings.set_max_angular_velocity(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetMaxAngularVelocity");

<*
Value to multiply gravity with for this body.

Jolt: JPH::BodyCreationSettings::mGravityFactor (field)

C: `JPH_BodyCreationSettings_GetGravityFactor`
*>
extern fn float BodyCreationSettings.get_gravity_factor(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetGravityFactor");

<*
Value to multiply gravity with for this body.

Jolt: JPH::BodyCreationSettings::mGravityFactor (field)

C: `JPH_BodyCreationSettings_SetGravityFactor`
*>
extern fn void BodyCreationSettings.set_gravity_factor(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetGravityFactor");

<*
Used only when this body is dynamic and colliding. Override for the number of solver velocity iterations to run, 0 means use the default in PhysicsSettings::mNumVelocitySteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::BodyCreationSettings::mNumVelocityStepsOverride (field)

C: `JPH_BodyCreationSettings_GetNumVelocityStepsOverride`
*>
extern fn uint BodyCreationSettings.get_num_velocity_steps_override(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetNumVelocityStepsOverride");

<*
Used only when this body is dynamic and colliding. Override for the number of solver velocity iterations to run, 0 means use the default in PhysicsSettings::mNumVelocitySteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::BodyCreationSettings::mNumVelocityStepsOverride (field)

C: `JPH_BodyCreationSettings_SetNumVelocityStepsOverride`
*>
extern fn void BodyCreationSettings.set_num_velocity_steps_override(BodyCreationSettings* self, uint value) @cname("JPH_BodyCreationSettings_SetNumVelocityStepsOverride");

<*
Used only when this body is dynamic and colliding. Override for the number of solver position iterations to run, 0 means use the default in PhysicsSettings::mNumPositionSteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::BodyCreationSettings::mNumPositionStepsOverride (field)

C: `JPH_BodyCreationSettings_GetNumPositionStepsOverride`
*>
extern fn uint BodyCreationSettings.get_num_position_steps_override(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetNumPositionStepsOverride");

<*
Used only when this body is dynamic and colliding. Override for the number of solver position iterations to run, 0 means use the default in PhysicsSettings::mNumPositionSteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::BodyCreationSettings::mNumPositionStepsOverride (field)

C: `JPH_BodyCreationSettings_SetNumPositionStepsOverride`
*>
extern fn void BodyCreationSettings.set_num_position_steps_override(BodyCreationSettings* self, uint value) @cname("JPH_BodyCreationSettings_SetNumPositionStepsOverride");

<*
Name: Mass properties of the body (by default calculated by the shape)
Determines how mMassPropertiesOverride will be used.

Jolt: JPH::BodyCreationSettings::mOverrideMassProperties (field)

C: `JPH_BodyCreationSettings_GetOverrideMassProperties`
*>
extern fn OverrideMassProperties BodyCreationSettings.get_override_mass_properties(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetOverrideMassProperties");

<*
Name: Mass properties of the body (by default calculated by the shape)
Determines how mMassPropertiesOverride will be used.

Jolt: JPH::BodyCreationSettings::mOverrideMassProperties (field)

C: `JPH_BodyCreationSettings_SetOverrideMassProperties`
*>
extern fn void BodyCreationSettings.set_override_mass_properties(BodyCreationSettings* self, OverrideMassProperties value) @cname("JPH_BodyCreationSettings_SetOverrideMassProperties");

<*
When calculating the inertia (not when it is provided) the calculated inertia will be multiplied by this value.

Jolt: JPH::BodyCreationSettings::mInertiaMultiplier (field)

C: `JPH_BodyCreationSettings_GetInertiaMultiplier`
*>
extern fn float BodyCreationSettings.get_inertia_multiplier(BodyCreationSettings* self) @cname("JPH_BodyCreationSettings_GetInertiaMultiplier");

<*
When calculating the inertia (not when it is provided) the calculated inertia will be multiplied by this value.

Jolt: JPH::BodyCreationSettings::mInertiaMultiplier (field)

C: `JPH_BodyCreationSettings_SetInertiaMultiplier`
*>
extern fn void BodyCreationSettings.set_inertia_multiplier(BodyCreationSettings* self, float value) @cname("JPH_BodyCreationSettings_SetInertiaMultiplier");

<*
Contains replacement mass settings which override the automatically calculated values.

Jolt: JPH::BodyCreationSettings::mMassPropertiesOverride (field)

C: `JPH_BodyCreationSettings_GetMassPropertiesOverride`
*>
extern fn void BodyCreationSettings.get_mass_properties_override(BodyCreationSettings* self, MassProperties* result) @cname("JPH_BodyCreationSettings_GetMassPropertiesOverride");

<*
Contains replacement mass settings which override the automatically calculated values.

Jolt: JPH::BodyCreationSettings::mMassPropertiesOverride (field)

C: `JPH_BodyCreationSettings_SetMassPropertiesOverride`
*>
extern fn void BodyCreationSettings.set_mass_properties_override(BodyCreationSettings* self, MassProperties* mass_properties) @cname("JPH_BodyCreationSettings_SetMassPropertiesOverride");

<*
Destroy a body.
Make sure that you remove the body from the physics system using BodyInterface::RemoveBody before calling this function.

Jolt: JPH::BodyInterface::DestroyBody

C: `JPH_BodyInterface_DestroyBody`
*>
extern fn void BodyInterface.destroy_body(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_DestroyBody");

<*
Combines CreateBody and AddBody
Returns: Created body ID or an invalid ID when out of bodies.

Jolt: JPH::BodyInterface::CreateAndAddBody

C: `JPH_BodyInterface_CreateAndAddBody`
*>
extern fn BodyID BodyInterface.create_and_add_body(BodyInterface* self, BodyCreationSettings* settings, Activation activation_mode) @cname("JPH_BodyInterface_CreateAndAddBody");

<*
Create a rigid body
Returns: Created body or null when out of bodies.

Jolt: JPH::BodyInterface::CreateBody

C: `JPH_BodyInterface_CreateBody`
*>
extern fn Body* BodyInterface.create_body(BodyInterface* self, BodyCreationSettings* settings) @cname("JPH_BodyInterface_CreateBody");

<*
Create a rigid body with specified ID. This function can be used if a simulation is to run in sync between clients or if a simulation needs to be restored exactly.
The ID created on the server can be replicated to the client and used to create a deterministic simulation.
Returns: Created body or null when the body ID is invalid or a body of the same ID already exists.

Jolt: JPH::BodyInterface::CreateBodyWithID

C: `JPH_BodyInterface_CreateBodyWithID`
*>
extern fn Body* BodyInterface.create_body_with_id(BodyInterface* self, BodyID body_id, BodyCreationSettings* settings) @cname("JPH_BodyInterface_CreateBodyWithID");

<*
Advanced use only. Creates a rigid body without specifying an ID. This body cannot be added to the physics system until it has been assigned a body ID.
This can be used to decouple allocation from registering the body. A call to CreateBodyWithoutID followed by AssignBodyID is equivalent to calling CreateBodyWithID.
Returns: Created body.

Jolt: JPH::BodyInterface::CreateBodyWithoutID

C: `JPH_BodyInterface_CreateBodyWithoutID`
*>
extern fn Body* BodyInterface.create_body_without_id(BodyInterface* self, BodyCreationSettings* settings) @cname("JPH_BodyInterface_CreateBodyWithoutID");

<*
Advanced use only. Destroy a body previously created with CreateBodyWithoutID that hasn't gotten an ID yet through the AssignBodyID function,
or a body that has had its body ID unassigned through UnassignBodyIDs. Bodies that have an ID should be destroyed through DestroyBody.

Jolt: JPH::BodyInterface::DestroyBodyWithoutID

C: `JPH_BodyInterface_DestroyBodyWithoutID`
*>
extern fn void BodyInterface.destroy_body_without_id(BodyInterface* self, Body* body) @cname("JPH_BodyInterface_DestroyBodyWithoutID");

<*
Advanced use only. Assigns the next available body ID to a body that was created using CreateBodyWithoutID. After this call, the body can be added to the physics system.
Returns: false if the body already has an ID or out of body ids.

Jolt: JPH::BodyInterface::AssignBodyID

C: `JPH_BodyInterface_AssignBodyID`
*>
extern fn bool BodyInterface.assign_body_id(BodyInterface* self, Body* body) @cname("JPH_BodyInterface_AssignBodyID");

<*
Advanced use only. Assigns a body ID to a body that was created using CreateBodyWithoutID. After this call, the body can be added to the physics system.
Returns: false if the body already has an ID or if the ID is not valid.

Jolt: JPH::BodyInterface::AssignBodyID

C: `JPH_BodyInterface_AssignBodyID2`
*>
extern fn bool BodyInterface.assign_body_id2(BodyInterface* self, Body* body, BodyID body_id) @cname("JPH_BodyInterface_AssignBodyID2");

<*
Advanced use only. See UnassignBodyIDs. Unassigns the ID of a single body.

Jolt: JPH::BodyInterface::UnassignBodyID

C: `JPH_BodyInterface_UnassignBodyID`
*>
extern fn Body* BodyInterface.unassign_body_id(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_UnassignBodyID");

<*
Create a soft body
Returns: Created body or null when out of bodies.

Jolt: JPH::BodyInterface::CreateSoftBody

C: `JPH_BodyInterface_CreateSoftBody`
*>
extern fn Body* BodyInterface.create_soft_body(BodyInterface* self, SoftBodyCreationSettings* settings) @cname("JPH_BodyInterface_CreateSoftBody");

<*
Create a soft body with specified ID. See comments at CreateBodyWithID.

Jolt: JPH::BodyInterface::CreateSoftBodyWithID

C: `JPH_BodyInterface_CreateSoftBodyWithID`
*>
extern fn Body* BodyInterface.create_soft_body_with_id(BodyInterface* self, BodyID body_id, SoftBodyCreationSettings* settings) @cname("JPH_BodyInterface_CreateSoftBodyWithID");

<*
Advanced use only. Creates a body without specifying an ID. See comments at CreateBodyWithoutID.

Jolt: JPH::BodyInterface::CreateSoftBodyWithoutID

C: `JPH_BodyInterface_CreateSoftBodyWithoutID`
*>
extern fn Body* BodyInterface.create_soft_body_without_id(BodyInterface* self, SoftBodyCreationSettings* settings) @cname("JPH_BodyInterface_CreateSoftBodyWithoutID");

<*
Combines CreateSoftBody and AddBody
Returns: Created body ID or an invalid ID when out of bodies.

Jolt: JPH::BodyInterface::CreateAndAddSoftBody

C: `JPH_BodyInterface_CreateAndAddSoftBody`
*>
extern fn BodyID BodyInterface.create_and_add_soft_body(BodyInterface* self, SoftBodyCreationSettings* settings, Activation activation_mode) @cname("JPH_BodyInterface_CreateAndAddSoftBody");

<*
Add body to the physics system.
Note that if you need to add multiple bodies, use the AddBodiesPrepare/AddBodiesFinalize function.
Adding many bodies, one at a time, results in a really inefficient broadphase until PhysicsSystem::OptimizeBroadPhase is called or when PhysicsSystem::Update rebuilds the tree!
After adding, to get a body by ID use the BodyLockRead or BodyLockWrite interface!.

Jolt: JPH::BodyInterface::AddBody

C: `JPH_BodyInterface_AddBody`
*>
extern fn void BodyInterface.add_body(BodyInterface* self, BodyID body_id, Activation activation_mode) @cname("JPH_BodyInterface_AddBody");

<*
Remove body from the physics system. Note that you need to add a body to the physics system before you can remove it.

Jolt: JPH::BodyInterface::RemoveBody

C: `JPH_BodyInterface_RemoveBody`
*>
extern fn void BodyInterface.remove_body(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_RemoveBody");

<*
Removes the body from the physics system and destroys it.

C: `JPH_BodyInterface_RemoveAndDestroyBody`
*>
extern fn void BodyInterface.remove_and_destroy_body(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_RemoveAndDestroyBody");

<*
Check if a body has been added to the physics system.

Jolt: JPH::BodyInterface::IsAdded

C: `JPH_BodyInterface_IsAdded`
*>
extern fn bool BodyInterface.is_added(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_IsAdded");

<*
Name: Body type
@{
See: Body.GetBodyType.

Jolt: JPH::BodyInterface::GetBodyType

C: `JPH_BodyInterface_GetBodyType`
*>
extern fn BodyType BodyInterface.get_body_type(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetBodyType");

<*
See: Body.SetLinearVelocity.

Jolt: JPH::BodyInterface::SetLinearVelocity

C: `JPH_BodyInterface_SetLinearVelocity`
*>
extern fn void BodyInterface.set_linear_velocity(BodyInterface* self, BodyID body_id, Vec3* velocity) @cname("JPH_BodyInterface_SetLinearVelocity");

<*
See: Body.GetLinearVelocity.

Jolt: JPH::BodyInterface::GetLinearVelocity

C: `JPH_BodyInterface_GetLinearVelocity`
*>
extern fn void BodyInterface.get_linear_velocity(BodyInterface* self, BodyID body_id, Vec3* velocity) @cname("JPH_BodyInterface_GetLinearVelocity");

<*
See: Body.GetCenterOfMassPosition.

Jolt: JPH::BodyInterface::GetCenterOfMassPosition

C: `JPH_BodyInterface_GetCenterOfMassPosition`
*>
extern fn void BodyInterface.get_center_of_mass_position(BodyInterface* self, BodyID body_id, RVec3* position) @cname("JPH_BodyInterface_GetCenterOfMassPosition");

<*
See: Body.GetMotionType.

Jolt: JPH::BodyInterface::GetMotionType

C: `JPH_BodyInterface_GetMotionType`
*>
extern fn MotionType BodyInterface.get_motion_type(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetMotionType");

<*
Name: Body motion type
@{
See: Body.SetMotionType.

Jolt: JPH::BodyInterface::SetMotionType

C: `JPH_BodyInterface_SetMotionType`
*>
extern fn void BodyInterface.set_motion_type(BodyInterface* self, BodyID body_id, MotionType motion_type, Activation activation_mode) @cname("JPH_BodyInterface_SetMotionType");

<*
See: Body.GetRestitution.

Jolt: JPH::BodyInterface::GetRestitution

C: `JPH_BodyInterface_GetRestitution`
*>
extern fn float BodyInterface.get_restitution(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetRestitution");

<*
Name: Restitution
@{
See: Body.SetRestitution.

Jolt: JPH::BodyInterface::SetRestitution

C: `JPH_BodyInterface_SetRestitution`
*>
extern fn void BodyInterface.set_restitution(BodyInterface* self, BodyID body_id, float restitution) @cname("JPH_BodyInterface_SetRestitution");

<*
See: Body.GetFriction.

Jolt: JPH::BodyInterface::GetFriction

C: `JPH_BodyInterface_GetFriction`
*>
extern fn float BodyInterface.get_friction(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetFriction");

<*
Name: Friction
@{
See: Body.SetFriction.

Jolt: JPH::BodyInterface::SetFriction

C: `JPH_BodyInterface_SetFriction`
*>
extern fn void BodyInterface.set_friction(BodyInterface* self, BodyID body_id, float friction) @cname("JPH_BodyInterface_SetFriction");

<*
Sets the position.

Jolt: JPH::BodyInterface::SetPosition

C: `JPH_BodyInterface_SetPosition`
*>
extern fn void BodyInterface.set_position(BodyInterface* self, BodyID body_id, RVec3* position, Activation activation_mode) @cname("JPH_BodyInterface_SetPosition");

<*
Gets the position.

Jolt: JPH::BodyInterface::GetPosition

C: `JPH_BodyInterface_GetPosition`
*>
extern fn void BodyInterface.get_position(BodyInterface* self, BodyID body_id, RVec3* result) @cname("JPH_BodyInterface_GetPosition");

<*
Sets the rotation.

Jolt: JPH::BodyInterface::SetRotation

C: `JPH_BodyInterface_SetRotation`
*>
extern fn void BodyInterface.set_rotation(BodyInterface* self, BodyID body_id, Quat* rotation, Activation activation_mode) @cname("JPH_BodyInterface_SetRotation");

<*
Gets the rotation.

Jolt: JPH::BodyInterface::GetRotation

C: `JPH_BodyInterface_GetRotation`
*>
extern fn void BodyInterface.get_rotation(BodyInterface* self, BodyID body_id, Quat* result) @cname("JPH_BodyInterface_GetRotation");

<*
Name: Position and rotation of a body
@{.

Jolt: JPH::BodyInterface::SetPositionAndRotation

C: `JPH_BodyInterface_SetPositionAndRotation`
*>
extern fn void BodyInterface.set_position_and_rotation(BodyInterface* self, BodyID body_id, RVec3* position, Quat* rotation, Activation activation_mode) @cname("JPH_BodyInterface_SetPositionAndRotation");

<*
Will only update the position/rotation and activate the body when the difference is larger than a very small number. This avoids updating the broadphase/waking up a body when the resulting position/orientation doesn't really change.

Jolt: JPH::BodyInterface::SetPositionAndRotationWhenChanged

C: `JPH_BodyInterface_SetPositionAndRotationWhenChanged`
*>
extern fn void BodyInterface.set_position_and_rotation_when_changed(BodyInterface* self, BodyID body_id, RVec3* position, Quat* rotation, Activation activation_mode) @cname("JPH_BodyInterface_SetPositionAndRotationWhenChanged");

<*
Gets the position and rotation.

Jolt: JPH::BodyInterface::GetPositionAndRotation

C: `JPH_BodyInterface_GetPositionAndRotation`
*>
extern fn void BodyInterface.get_position_and_rotation(BodyInterface* self, BodyID body_id, RVec3* position, Quat* rotation) @cname("JPH_BodyInterface_GetPositionAndRotation");

<*
Set the complete motion state of a body.
Note that the linear velocity is the velocity of the center of mass, which may not coincide with the position of your object, to correct for this: \f$VelocityCOM = Velocity - AngularVelocity \times ShapeCOM\f$.

Jolt: JPH::BodyInterface::SetPositionRotationAndVelocity

C: `JPH_BodyInterface_SetPositionRotationAndVelocity`
*>
extern fn void BodyInterface.set_position_rotation_and_velocity(BodyInterface* self, BodyID body_id, RVec3* position, Quat* rotation, Vec3* linear_velocity, Vec3* angular_velocity) @cname("JPH_BodyInterface_SetPositionRotationAndVelocity");

<*
See: Body.GetCollisionGroup.

Jolt: JPH::BodyInterface::GetCollisionGroup

C: `JPH_BodyInterface_GetCollisionGroup`
*>
extern fn void BodyInterface.get_collision_group(BodyInterface* self, BodyID body_id, CollisionGroup* result) @cname("JPH_BodyInterface_GetCollisionGroup");

<*
Name: Collision group
@{
See: Body.SetCollisionGroup.

Jolt: JPH::BodyInterface::SetCollisionGroup

C: `JPH_BodyInterface_SetCollisionGroup`
*>
extern fn void BodyInterface.set_collision_group(BodyInterface* self, BodyID body_id, CollisionGroup* group) @cname("JPH_BodyInterface_SetCollisionGroup");

<*
Get the current shape.

Jolt: JPH::BodyInterface::GetShape

C: `JPH_BodyInterface_GetShape`
*>
extern fn Shape* BodyInterface.get_shape(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetShape");

<*
Set a new shape on the body
Param inBodyID: Body ID of body that had its shape changed
Param inShape: The new shape
Param inUpdateMassProperties: When true, the mass and inertia tensor is recalculated
Param inActivationMode: Whether or not to activate the body.

Jolt: JPH::BodyInterface::SetShape

C: `JPH_BodyInterface_SetShape`
*>
extern fn void BodyInterface.set_shape(BodyInterface* self, BodyID body_id, Shape* shape, bool update_mass_properties, Activation activation_mode) @cname("JPH_BodyInterface_SetShape");

<*
Notify all systems to indicate that a shape has changed (usable for MutableCompoundShapes)
Param inBodyID: Body ID of body that had its shape changed
Param inPreviousCenterOfMass: Center of mass of the shape before the alterations
Param inUpdateMassProperties: When true, the mass and inertia tensor is recalculated
Param inActivationMode: Whether or not to activate the body.

Jolt: JPH::BodyInterface::NotifyShapeChanged

C: `JPH_BodyInterface_NotifyShapeChanged`
*>
extern fn void BodyInterface.notify_shape_changed(BodyInterface* self, BodyID body_id, Vec3* previous_center_of_mass, bool update_mass_properties, Activation activation_mode) @cname("JPH_BodyInterface_NotifyShapeChanged");

<*
Name: Activate / deactivate a body. Note that you need to add a body to the physics system before you can activate it.
@{.

Jolt: JPH::BodyInterface::ActivateBody

C: `JPH_BodyInterface_ActivateBody`
*>
extern fn void BodyInterface.activate_body(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_ActivateBody");

<*
Activates the given bodies.

C: `JPH_BodyInterface_ActivateBodies`
*>
extern fn void BodyInterface.activate_bodies(BodyInterface* self, BodyID* body_i_ds, uint count) @cname("JPH_BodyInterface_ActivateBodies");

<*
Activates all bodies overlapping the given axis-aligned box.

C: `JPH_BodyInterface_ActivateBodiesInAABox`
*>
extern fn void BodyInterface.activate_bodies_in_aa_box(BodyInterface* self, AABox* box, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter) @cname("JPH_BodyInterface_ActivateBodiesInAABox");

<*
Deactivates the given body.

C: `JPH_BodyInterface_DeactivateBody`
*>
extern fn void BodyInterface.deactivate_body(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_DeactivateBody");

<*
Deactivates the given bodies.

C: `JPH_BodyInterface_DeactivateBodies`
*>
extern fn void BodyInterface.deactivate_bodies(BodyInterface* self, BodyID* body_i_ds, uint count) @cname("JPH_BodyInterface_DeactivateBodies");

<*
Checks if a body is currently actively simulating.

Jolt: JPH::BodyInterface::IsActive

C: `JPH_BodyInterface_IsActive`
*>
extern fn bool BodyInterface.is_active(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_IsActive");

<*
See: Body.ResetSleepTimer.

Jolt: JPH::BodyInterface::ResetSleepTimer

C: `JPH_BodyInterface_ResetSleepTimer`
*>
extern fn void BodyInterface.reset_sleep_timer(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_ResetSleepTimer");

<*
See: Body.GetObjectLayer.

Jolt: JPH::BodyInterface::GetObjectLayer

C: `JPH_BodyInterface_GetObjectLayer`
*>
extern fn ObjectLayer BodyInterface.get_object_layer(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetObjectLayer");

<*
Name: Object layer of a body
@{
The collision layer this body belongs to (determines if two objects can collide).

Jolt: JPH::BodyInterface::SetObjectLayer

C: `JPH_BodyInterface_SetObjectLayer`
*>
extern fn void BodyInterface.set_object_layer(BodyInterface* self, BodyID body_id, ObjectLayer layer) @cname("JPH_BodyInterface_SetObjectLayer");

<*
See: Body.GetWorldTransform.

Jolt: JPH::BodyInterface::GetWorldTransform

C: `JPH_BodyInterface_GetWorldTransform`
*>
extern fn void BodyInterface.get_world_transform(BodyInterface* self, BodyID body_id, RMat4* result) @cname("JPH_BodyInterface_GetWorldTransform");

<*
See: Body.GetCenterOfMassTransform.

Jolt: JPH::BodyInterface::GetCenterOfMassTransform

C: `JPH_BodyInterface_GetCenterOfMassTransform`
*>
extern fn void BodyInterface.get_center_of_mass_transform(BodyInterface* self, BodyID body_id, RMat4* result) @cname("JPH_BodyInterface_GetCenterOfMassTransform");

<*
Set velocity of body such that it will be positioned at inTargetPosition/Rotation in inDeltaTime seconds (will activate body if needed).

Jolt: JPH::BodyInterface::MoveKinematic

C: `JPH_BodyInterface_MoveKinematic`
*>
extern fn void BodyInterface.move_kinematic(BodyInterface* self, BodyID body_id, RVec3* target_position, Quat* target_rotation, float delta_time) @cname("JPH_BodyInterface_MoveKinematic");

<*
See: Body.ApplyBuoyancyImpulse.

Jolt: JPH::BodyInterface::ApplyBuoyancyImpulse

C: `JPH_BodyInterface_ApplyBuoyancyImpulse`
*>
extern fn bool BodyInterface.apply_buoyancy_impulse(BodyInterface* self, BodyID body_id, RVec3* surface_position, Vec3* surface_normal, float buoyancy, float linear_drag, float angular_drag, Vec3* fluid_velocity, Vec3* gravity, float delta_time) @cname("JPH_BodyInterface_ApplyBuoyancyImpulse");

<*
Linear or angular velocity (functions will activate body if needed).
Note that the linear velocity is the velocity of the center of mass, which may not coincide with the position of your object, to correct for this: \f$VelocityCOM = Velocity - AngularVelocity \times ShapeCOM\f$.

Jolt: JPH::BodyInterface::SetLinearAndAngularVelocity

C: `JPH_BodyInterface_SetLinearAndAngularVelocity`
*>
extern fn void BodyInterface.set_linear_and_angular_velocity(BodyInterface* self, BodyID body_id, Vec3* linear_velocity, Vec3* angular_velocity) @cname("JPH_BodyInterface_SetLinearAndAngularVelocity");

<*
Gets the linear and angular velocity.

Jolt: JPH::BodyInterface::GetLinearAndAngularVelocity

C: `JPH_BodyInterface_GetLinearAndAngularVelocity`
*>
extern fn void BodyInterface.get_linear_and_angular_velocity(BodyInterface* self, BodyID body_id, Vec3* linear_velocity, Vec3* angular_velocity) @cname("JPH_BodyInterface_GetLinearAndAngularVelocity");

<*
Add velocity to current velocity.

Jolt: JPH::BodyInterface::AddLinearVelocity

C: `JPH_BodyInterface_AddLinearVelocity`
*>
extern fn void BodyInterface.add_linear_velocity(BodyInterface* self, BodyID body_id, Vec3* linear_velocity) @cname("JPH_BodyInterface_AddLinearVelocity");

<*
Add linear and angular to current velocities.

Jolt: JPH::BodyInterface::AddLinearAndAngularVelocity

C: `JPH_BodyInterface_AddLinearAndAngularVelocity`
*>
extern fn void BodyInterface.add_linear_and_angular_velocity(BodyInterface* self, BodyID body_id, Vec3* linear_velocity, Vec3* angular_velocity) @cname("JPH_BodyInterface_AddLinearAndAngularVelocity");

<*
See: Body.SetAngularVelocity.

Jolt: JPH::BodyInterface::SetAngularVelocity

C: `JPH_BodyInterface_SetAngularVelocity`
*>
extern fn void BodyInterface.set_angular_velocity(BodyInterface* self, BodyID body_id, Vec3* angular_velocity) @cname("JPH_BodyInterface_SetAngularVelocity");

<*
See: Body.GetAngularVelocity.

Jolt: JPH::BodyInterface::GetAngularVelocity

C: `JPH_BodyInterface_GetAngularVelocity`
*>
extern fn void BodyInterface.get_angular_velocity(BodyInterface* self, BodyID body_id, Vec3* angular_velocity) @cname("JPH_BodyInterface_GetAngularVelocity");

<*
Velocity of point inPoint (in world space, e.g. on the surface of the body) of the body. See Body::GetPointVelocity.

Jolt: JPH::BodyInterface::GetPointVelocity

C: `JPH_BodyInterface_GetPointVelocity`
*>
extern fn void BodyInterface.get_point_velocity(BodyInterface* self, BodyID body_id, RVec3* point, Vec3* velocity) @cname("JPH_BodyInterface_GetPointVelocity");

<*
Name: Add forces to the body. Note that you should add a body to the physics system before applying forces or torques.
@{
See: Body.AddForce.

Jolt: JPH::BodyInterface::AddForce

C: `JPH_BodyInterface_AddForce`
*>
extern fn void BodyInterface.add_force(BodyInterface* self, BodyID body_id, Vec3* force) @cname("JPH_BodyInterface_AddForce");

<*
Name: Add forces to the body. Note that you should add a body to the physics system before applying forces or torques.
@{
See: Body.AddForce.

Jolt: JPH::BodyInterface::AddForce

C: `JPH_BodyInterface_AddForce2`
*>
extern fn void BodyInterface.add_force2(BodyInterface* self, BodyID body_id, Vec3* force, RVec3* point) @cname("JPH_BodyInterface_AddForce2");

<*
See: Body.AddTorque.

Jolt: JPH::BodyInterface::AddTorque

C: `JPH_BodyInterface_AddTorque`
*>
extern fn void BodyInterface.add_torque(BodyInterface* self, BodyID body_id, Vec3* torque) @cname("JPH_BodyInterface_AddTorque");

<*
A combination of Body::AddForce and Body::AddTorque.

Jolt: JPH::BodyInterface::AddForceAndTorque

C: `JPH_BodyInterface_AddForceAndTorque`
*>
extern fn void BodyInterface.add_force_and_torque(BodyInterface* self, BodyID body_id, Vec3* force, Vec3* torque) @cname("JPH_BodyInterface_AddForceAndTorque");

<*
Name: Add an impulse to the body. Note that you should add a body to the physics system before applying impulses.
@{
Applied at center of mass. See Body::AddImpulse.

Jolt: JPH::BodyInterface::AddImpulse

C: `JPH_BodyInterface_AddImpulse`
*>
extern fn void BodyInterface.add_impulse(BodyInterface* self, BodyID body_id, Vec3* impulse) @cname("JPH_BodyInterface_AddImpulse");

<*
Applied at world space position inPoint. See Body::AddImpulse.

Jolt: JPH::BodyInterface::AddImpulse

C: `JPH_BodyInterface_AddImpulse2`
*>
extern fn void BodyInterface.add_impulse2(BodyInterface* self, BodyID body_id, Vec3* impulse, RVec3* point) @cname("JPH_BodyInterface_AddImpulse2");

<*
See: Body.AddAngularImpulse.

Jolt: JPH::BodyInterface::AddAngularImpulse

C: `JPH_BodyInterface_AddAngularImpulse`
*>
extern fn void BodyInterface.add_angular_impulse(BodyInterface* self, BodyID body_id, Vec3* angular_impulse) @cname("JPH_BodyInterface_AddAngularImpulse");

<*
Name: Body motion quality
@{
How well it detects collisions when it has a high velocity.

Jolt: JPH::BodyInterface::SetMotionQuality

C: `JPH_BodyInterface_SetMotionQuality`
*>
extern fn void BodyInterface.set_motion_quality(BodyInterface* self, BodyID body_id, MotionQuality quality) @cname("JPH_BodyInterface_SetMotionQuality");

<*
See: MotionProperties.GetMotionQuality.

Jolt: JPH::BodyInterface::GetMotionQuality

C: `JPH_BodyInterface_GetMotionQuality`
*>
extern fn MotionQuality BodyInterface.get_motion_quality(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetMotionQuality");

<*
Get inverse inertia tensor in world space
See: Body.GetInverseInertia.

Jolt: JPH::BodyInterface::GetInverseInertia

C: `JPH_BodyInterface_GetInverseInertia`
*>
extern fn void BodyInterface.get_inverse_inertia(BodyInterface* self, BodyID body_id, Mat4* result) @cname("JPH_BodyInterface_GetInverseInertia");

<*
Name: Gravity factor
@{
See: MotionProperties.SetGravityFactor.

Jolt: JPH::BodyInterface::SetGravityFactor

C: `JPH_BodyInterface_SetGravityFactor`
*>
extern fn void BodyInterface.set_gravity_factor(BodyInterface* self, BodyID body_id, float value) @cname("JPH_BodyInterface_SetGravityFactor");

<*
See: MotionProperties.GetGravityFactor.

Jolt: JPH::BodyInterface::GetGravityFactor

C: `JPH_BodyInterface_GetGravityFactor`
*>
extern fn float BodyInterface.get_gravity_factor(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetGravityFactor");

<*
Name: Manifold reduction
@{
See: Body.SetUseManifoldReduction.

Jolt: JPH::BodyInterface::SetUseManifoldReduction

C: `JPH_BodyInterface_SetUseManifoldReduction`
*>
extern fn void BodyInterface.set_use_manifold_reduction(BodyInterface* self, BodyID body_id, bool value) @cname("JPH_BodyInterface_SetUseManifoldReduction");

<*
See: Body.GetUseManifoldReduction.

Jolt: JPH::BodyInterface::GetUseManifoldReduction

C: `JPH_BodyInterface_GetUseManifoldReduction`
*>
extern fn bool BodyInterface.get_use_manifold_reduction(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetUseManifoldReduction");

<*
Sets the user data.

Jolt: JPH::BodyInterface::SetUserData

C: `JPH_BodyInterface_SetUserData`
*>
extern fn void BodyInterface.set_user_data(BodyInterface* self, BodyID body_id, ulong in_user_data) @cname("JPH_BodyInterface_SetUserData");

<*
Get the user data for a body.

Jolt: JPH::BodyInterface::GetUserData

C: `JPH_BodyInterface_GetUserData`
*>
extern fn ulong BodyInterface.get_user_data(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_GetUserData");

<*
Name: Sensor
@{
See: Body.SetIsSensor.

Jolt: JPH::BodyInterface::SetIsSensor

C: `JPH_BodyInterface_SetIsSensor`
*>
extern fn void BodyInterface.set_is_sensor(BodyInterface* self, BodyID body_id, bool value) @cname("JPH_BodyInterface_SetIsSensor");

<*
See: Body.IsSensor.

Jolt: JPH::BodyInterface::IsSensor

C: `JPH_BodyInterface_IsSensor`
*>
extern fn bool BodyInterface.is_sensor(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_IsSensor");

<*
Get the material for a particular sub shape.

Jolt: JPH::BodyInterface::GetMaterial

C: `JPH_BodyInterface_GetMaterial`
*>
extern fn PhysicsMaterial* BodyInterface.get_material(BodyInterface* self, BodyID body_id, SubShapeID sub_shape_id) @cname("JPH_BodyInterface_GetMaterial");

<*
Set the Body::EFlags::InvalidateContactCache flag for the specified body. This means that the collision cache is invalid for any body pair involving that body until the next physics step.

Jolt: JPH::BodyInterface::InvalidateContactCache

C: `JPH_BodyInterface_InvalidateContactCache`
*>
extern fn void BodyInterface.invalidate_contact_cache(BodyInterface* self, BodyID body_id) @cname("JPH_BodyInterface_InvalidateContactCache");

<*
Locks the body for reading and returns its read lock.

C: `JPH_BodyLockInterface_LockRead`
*>
extern fn void BodyLockInterface.lock_read(BodyLockInterface* self, BodyID body_id, BodyLockRead* out_lock) @cname("JPH_BodyLockInterface_LockRead");

<*
Releases a read lock previously acquired with LockRead.

C: `JPH_BodyLockInterface_UnlockRead`
*>
extern fn void BodyLockInterface.unlock_read(BodyLockInterface* self, BodyLockRead* io_lock) @cname("JPH_BodyLockInterface_UnlockRead");

<*
Locks the body for writing and returns its write lock.

C: `JPH_BodyLockInterface_LockWrite`
*>
extern fn void BodyLockInterface.lock_write(BodyLockInterface* self, BodyID body_id, BodyLockWrite* out_lock) @cname("JPH_BodyLockInterface_LockWrite");

<*
Releases a write lock previously acquired with LockWrite.

C: `JPH_BodyLockInterface_UnlockWrite`
*>
extern fn void BodyLockInterface.unlock_write(BodyLockInterface* self, BodyLockWrite* io_lock) @cname("JPH_BodyLockInterface_UnlockWrite");

<*
Locks multiple bodies for reading and returns read locks for them.

C: `JPH_BodyLockInterface_LockMultiRead`
*>
extern fn BodyLockMultiRead* BodyLockInterface.lock_multi_read(BodyLockInterface* self, BodyID* body_i_ds, uint count) @cname("JPH_BodyLockInterface_LockMultiRead");

<*
Destroys the BodyLockMultiRead instance.

C: `JPH_BodyLockMultiRead_Destroy`
*>
extern fn void BodyLockMultiRead.destroy(BodyLockMultiRead* self) @cname("JPH_BodyLockMultiRead_Destroy");

<*
Returns the body at the given index.

C: `JPH_BodyLockMultiRead_GetBody`
*>
extern fn Body* BodyLockMultiRead.get_body(BodyLockMultiRead* self, uint body_index) @cname("JPH_BodyLockMultiRead_GetBody");

<*
Locks multiple bodies for writing and returns write locks for them.

C: `JPH_BodyLockInterface_LockMultiWrite`
*>
extern fn BodyLockMultiWrite* BodyLockInterface.lock_multi_write(BodyLockInterface* self, BodyID* body_i_ds, uint count) @cname("JPH_BodyLockInterface_LockMultiWrite");

<*
Destroys the BodyLockMultiWrite instance.

C: `JPH_BodyLockMultiWrite_Destroy`
*>
extern fn void BodyLockMultiWrite.destroy(BodyLockMultiWrite* self) @cname("JPH_BodyLockMultiWrite_Destroy");

<*
Returns the body at the given index.

C: `JPH_BodyLockMultiWrite_GetBody`
*>
extern fn Body* BodyLockMultiWrite.get_body(BodyLockMultiWrite* self, uint body_index) @cname("JPH_BodyLockMultiWrite_GetBody");

<*
Get the allowed degrees of freedom that this body has (this can be changed by calling SetMassProperties).

Jolt: JPH::MotionProperties::GetAllowedDOFs

C: `JPH_MotionProperties_GetAllowedDOFs`
*>
extern fn AllowedDOFs MotionProperties.get_allowed_do_fs(MotionProperties* self) @cname("JPH_MotionProperties_GetAllowedDOFs");

<*
Linear damping: dv/dt = -c * v. Value should be zero or positive and is usually close to 0.

Jolt: JPH::MotionProperties::mLinearDamping (field)

C: `JPH_MotionProperties_SetLinearDamping`
*>
extern fn void MotionProperties.set_linear_damping(MotionProperties* self, float damping) @cname("JPH_MotionProperties_SetLinearDamping");

<*
Get linear damping: dv/dt = -c * v. c. Value should be zero or positive and is usually close to 0.

Jolt: JPH::MotionProperties::GetLinearDamping

C: `JPH_MotionProperties_GetLinearDamping`
*>
extern fn float MotionProperties.get_linear_damping(MotionProperties* self) @cname("JPH_MotionProperties_GetLinearDamping");

<*
Angular damping: dw/dt = -c * w. Value should be zero or positive and is usually close to 0.

Jolt: JPH::MotionProperties::mAngularDamping (field)

C: `JPH_MotionProperties_SetAngularDamping`
*>
extern fn void MotionProperties.set_angular_damping(MotionProperties* self, float damping) @cname("JPH_MotionProperties_SetAngularDamping");

<*
Get angular damping: dw/dt = -c * w. c. Value should be zero or positive and is usually close to 0.

Jolt: JPH::MotionProperties::GetAngularDamping

C: `JPH_MotionProperties_GetAngularDamping`
*>
extern fn float MotionProperties.get_angular_damping(MotionProperties* self) @cname("JPH_MotionProperties_GetAngularDamping");

<*
Set the mass and inertia tensor.

Jolt: JPH::MotionProperties::SetMassProperties

C: `JPH_MotionProperties_SetMassProperties`
*>
extern fn void MotionProperties.set_mass_properties(MotionProperties* self, AllowedDOFs allowed_do_fs, MassProperties* mass_properties) @cname("JPH_MotionProperties_SetMassProperties");

<*
Returns the inverse mass without checking whether the body is dynamic.

C: `JPH_MotionProperties_GetInverseMassUnchecked`
*>
extern fn float MotionProperties.get_inverse_mass_unchecked(MotionProperties* self) @cname("JPH_MotionProperties_GetInverseMassUnchecked");

<*
Set the inverse mass (1 / mass).
Note that mass and inertia are linearly related (e.g. inertia of a sphere with mass m and radius r is \f$2/5 \: m \: r^2\f$).
If you change mass, inertia should probably change as well. You can use ScaleToMass to update mass and inertia at the same time.
If all your translation degrees of freedom are restricted, make sure this is zero (see EAllowedDOFs).

Jolt: JPH::MotionProperties::SetInverseMass

C: `JPH_MotionProperties_SetInverseMass`
*>
extern fn void MotionProperties.set_inverse_mass(MotionProperties* self, float inverse_mass) @cname("JPH_MotionProperties_SetInverseMass");

<*
Diagonal of inverse inertia matrix: D. Should only be called on a dynamic object (static or kinematic bodies have infinite mass so should be treated as D = 0).

Jolt: JPH::MotionProperties::GetInverseInertiaDiagonal

C: `JPH_MotionProperties_GetInverseInertiaDiagonal`
*>
extern fn void MotionProperties.get_inverse_inertia_diagonal(MotionProperties* self, Vec3* result) @cname("JPH_MotionProperties_GetInverseInertiaDiagonal");

<*
Rotation (R) that takes inverse inertia diagonal to local space: \f$I_{body}^{-1} = R \: D \: R^{-1}\f$.

Jolt: JPH::MotionProperties::GetInertiaRotation

C: `JPH_MotionProperties_GetInertiaRotation`
*>
extern fn void MotionProperties.get_inertia_rotation(MotionProperties* self, Quat* result) @cname("JPH_MotionProperties_GetInertiaRotation");

<*
Set the inverse inertia tensor in local space by setting the diagonal and the rotation: \f$I_{body}^{-1} = R \: D \: R^{-1}\f$.
Note that mass and inertia are linearly related (e.g. inertia of a sphere with mass m and radius r is \f$2/5 \: m \: r^2\f$).
If you change inertia, mass should probably change as well. You can use ScaleToMass to update mass and inertia at the same time.
If all your rotation degrees of freedom are restricted, make sure this is zero (see EAllowedDOFs).

Jolt: JPH::MotionProperties::SetInverseInertia

C: `JPH_MotionProperties_SetInverseInertia`
*>
extern fn void MotionProperties.set_inverse_inertia(MotionProperties* self, Vec3* diagonal, Quat* rot) @cname("JPH_MotionProperties_SetInverseInertia");

<*
Sets the mass to inMass and scale the inertia tensor based on the ratio between the old and new mass.
Note that this only works when the current mass is finite (i.e. the body is dynamic and translational degrees of freedom are not restricted).

Jolt: JPH::MotionProperties::ScaleToMass

C: `JPH_MotionProperties_ScaleToMass`
*>
extern fn void MotionProperties.scale_to_mass(MotionProperties* self, float mass) @cname("JPH_MotionProperties_ScaleToMass");

<*
Using eigendecomposition, decompose the inertia tensor into a diagonal matrix D and a right-handed rotation matrix R so that the inertia tensor is \f$R \: D \: R^{-1}\f$.
See: https://en.wikipedia.org/wiki/Moment_of_inertia section 'Principal axes'
Param outRotation: The rotation matrix R
Param outDiagonal: The diagonal of the diagonal matrix D
Returns: True if successful, false if failed.

Jolt: JPH::MassProperties::DecomposePrincipalMomentsOfInertia

C: `JPH_MassProperties_DecomposePrincipalMomentsOfInertia`
*>
extern fn void MassProperties.decompose_principal_moments_of_inertia(MassProperties* self, Mat4* rotation, Vec3* diagonal) @cname("JPH_MassProperties_DecomposePrincipalMomentsOfInertia");

<*
Set the mass and scale the inertia tensor to match the mass.

Jolt: JPH::MassProperties::ScaleToMass

C: `JPH_MassProperties_ScaleToMass`
*>
extern fn void MassProperties.scale_to_mass(MassProperties* self, float mass) @cname("JPH_MassProperties_ScaleToMass");

<*
Calculates the size of the solid box that has an inertia tensor diagonal inInertiaDiagonal.

Jolt: JPH::MassProperties::sGetEquivalentSolidBoxSize

C: `JPH_MassProperties_GetEquivalentSolidBoxSize`
*>
extern fn void mass_properties_get_equivalent_solid_box_size(float mass, Vec3* inertia_diagonal, Vec3* result) @cname("JPH_MassProperties_GetEquivalentSolidBoxSize");

<*
Get the id of this body.

Jolt: JPH::Body::GetID

C: `JPH_Body_GetID`
*>
extern fn BodyID Body.get_id(Body* self) @cname("JPH_Body_GetID");

<*
Get the type of body (rigid or soft).

Jolt: JPH::Body::GetBodyType

C: `JPH_Body_GetBodyType`
*>
extern fn BodyType Body.get_body_type(Body* self) @cname("JPH_Body_GetBodyType");

<*
Check if this body is a rigid body.

Jolt: JPH::Body::IsRigidBody

C: `JPH_Body_IsRigidBody`
*>
extern fn bool Body.is_rigid_body(Body* self) @cname("JPH_Body_IsRigidBody");

<*
Check if this body is a soft body.

Jolt: JPH::Body::IsSoftBody

C: `JPH_Body_IsSoftBody`
*>
extern fn bool Body.is_soft_body(Body* self) @cname("JPH_Body_IsSoftBody");

<*
If this body is currently actively simulating (true) or sleeping (false).

Jolt: JPH::Body::IsActive

C: `JPH_Body_IsActive`
*>
extern fn bool Body.is_active(Body* self) @cname("JPH_Body_IsActive");

<*
Check if this body is static (not movable).

Jolt: JPH::Body::IsStatic

C: `JPH_Body_IsStatic`
*>
extern fn bool Body.is_static(Body* self) @cname("JPH_Body_IsStatic");

<*
Check if this body is kinematic (keyframed), which means that it will move according to its current velocity, but forces don't affect it.

Jolt: JPH::Body::IsKinematic

C: `JPH_Body_IsKinematic`
*>
extern fn bool Body.is_kinematic(Body* self) @cname("JPH_Body_IsKinematic");

<*
Check if this body is dynamic, which means that it moves and forces can act on it.

Jolt: JPH::Body::IsDynamic

C: `JPH_Body_IsDynamic`
*>
extern fn bool Body.is_dynamic(Body* self) @cname("JPH_Body_IsDynamic");

<*
Check if a body could be made kinematic or dynamic (if it was created dynamic or with mAllowDynamicOrKinematic set to true).

Jolt: JPH::Body::CanBeKinematicOrDynamic

C: `JPH_Body_CanBeKinematicOrDynamic`
*>
extern fn bool Body.can_be_kinematic_or_dynamic(Body* self) @cname("JPH_Body_CanBeKinematicOrDynamic");

<*
Change the body to a sensor. A sensor will receive collision callbacks, but will not cause any collision responses and can be used as a trigger volume.
The cheapest sensor (in terms of CPU usage) is a sensor with motion type Static (they can be moved around using BodyInterface::SetPosition/SetPositionAndRotation).
These sensors will only detect collisions with active Dynamic or Kinematic bodies. As soon as a body go to sleep, the contact point with the sensor will be lost.
If you make a sensor Dynamic or Kinematic and activate them, the sensor will be able to detect collisions with sleeping bodies too. An active sensor will never go to sleep automatically.
When you make a Dynamic or Kinematic sensor, make sure it is in an ObjectLayer that does not collide with Static bodies or other sensors to avoid extra overhead in the broad phase.

Jolt: JPH::Body::SetIsSensor

C: `JPH_Body_SetIsSensor`
*>
extern fn void Body.set_is_sensor(Body* self, bool value) @cname("JPH_Body_SetIsSensor");

<*
Check if this body is a sensor.

Jolt: JPH::Body::IsSensor

C: `JPH_Body_IsSensor`
*>
extern fn bool Body.is_sensor(Body* self) @cname("JPH_Body_IsSensor");

<*
If kinematic objects can generate contact points against other kinematic or static objects.
Note that turning this on can be CPU intensive as much more collision detection work will be done without any effect on the simulation (kinematic objects are not affected by other kinematic/static objects).
This can be used to make sensors detect static objects. Note that the sensor must be kinematic and active for it to detect static objects.

Jolt: JPH::Body::SetCollideKinematicVsNonDynamic

C: `JPH_Body_SetCollideKinematicVsNonDynamic`
*>
extern fn void Body.set_collide_kinematic_vs_non_dynamic(Body* self, bool value) @cname("JPH_Body_SetCollideKinematicVsNonDynamic");

<*
Check if kinematic objects can generate contact points against other kinematic or static objects.

Jolt: JPH::Body::GetCollideKinematicVsNonDynamic

C: `JPH_Body_GetCollideKinematicVsNonDynamic`
*>
extern fn bool Body.get_collide_kinematic_vs_non_dynamic(Body* self) @cname("JPH_Body_GetCollideKinematicVsNonDynamic");

<*
If PhysicsSettings::mUseManifoldReduction is true, this allows turning off manifold reduction for this specific body.
Manifold reduction by default will combine contacts with similar normals that come from different SubShapeIDs (e.g. different triangles in a mesh shape or different compound shapes).
If the application requires tracking exactly which SubShapeIDs are in contact, you can turn off manifold reduction. Note that this comes at a performance cost.
Consider using BodyInterface::SetUseManifoldReduction if the body could already be in contact with other bodies to ensure that the contact cache is invalidated and you get the correct contact callbacks.

Jolt: JPH::Body::SetUseManifoldReduction

C: `JPH_Body_SetUseManifoldReduction`
*>
extern fn void Body.set_use_manifold_reduction(Body* self, bool value) @cname("JPH_Body_SetUseManifoldReduction");

<*
Check if this body can use manifold reduction.

Jolt: JPH::Body::GetUseManifoldReduction

C: `JPH_Body_GetUseManifoldReduction`
*>
extern fn bool Body.get_use_manifold_reduction(Body* self) @cname("JPH_Body_GetUseManifoldReduction");

<*
Checks if the combination of this body and inBody2 should use manifold reduction.

Jolt: JPH::Body::GetUseManifoldReductionWithBody

C: `JPH_Body_GetUseManifoldReductionWithBody`
*>
extern fn bool Body.get_use_manifold_reduction_with_body(Body* self, Body* other) @cname("JPH_Body_GetUseManifoldReductionWithBody");

<*
Set to indicate that the gyroscopic force should be applied to this body (aka Dzhanibekov effect, see https://en.wikipedia.org/wiki/Tennis_racket_theorem).

Jolt: JPH::Body::SetApplyGyroscopicForce

C: `JPH_Body_SetApplyGyroscopicForce`
*>
extern fn void Body.set_apply_gyroscopic_force(Body* self, bool value) @cname("JPH_Body_SetApplyGyroscopicForce");

<*
Check if the gyroscopic force is being applied for this body.

Jolt: JPH::Body::GetApplyGyroscopicForce

C: `JPH_Body_GetApplyGyroscopicForce`
*>
extern fn bool Body.get_apply_gyroscopic_force(Body* self) @cname("JPH_Body_GetApplyGyroscopicForce");

<*
Set to indicate that extra effort should be made to try to remove ghost contacts (collisions with internal edges of a mesh). This is more expensive but makes bodies move smoother over a mesh with convex edges.

Jolt: JPH::Body::SetEnhancedInternalEdgeRemoval

C: `JPH_Body_SetEnhancedInternalEdgeRemoval`
*>
extern fn void Body.set_enhanced_internal_edge_removal(Body* self, bool value) @cname("JPH_Body_SetEnhancedInternalEdgeRemoval");

<*
Check if enhanced internal edge removal is turned on.

Jolt: JPH::Body::GetEnhancedInternalEdgeRemoval

C: `JPH_Body_GetEnhancedInternalEdgeRemoval`
*>
extern fn bool Body.get_enhanced_internal_edge_removal(Body* self) @cname("JPH_Body_GetEnhancedInternalEdgeRemoval");

<*
Checks if the combination of this body and inBody2 should use enhanced internal edge removal.

Jolt: JPH::Body::GetEnhancedInternalEdgeRemovalWithBody

C: `JPH_Body_GetEnhancedInternalEdgeRemovalWithBody`
*>
extern fn bool Body.get_enhanced_internal_edge_removal_with_body(Body* self, Body* other) @cname("JPH_Body_GetEnhancedInternalEdgeRemovalWithBody");

<*
Get the bodies motion type.

Jolt: JPH::Body::GetMotionType

C: `JPH_Body_GetMotionType`
*>
extern fn MotionType Body.get_motion_type(Body* self) @cname("JPH_Body_GetMotionType");

<*
Set the motion type of this body. Consider using BodyInterface::SetMotionType instead of this function if the body may be active or if it needs to be activated.

Jolt: JPH::Body::SetMotionType

C: `JPH_Body_SetMotionType`
*>
extern fn void Body.set_motion_type(Body* self, MotionType motion_type) @cname("JPH_Body_SetMotionType");

<*
Get broadphase layer, this determines in which broad phase sub-tree the object is placed.

Jolt: JPH::Body::GetBroadPhaseLayer

C: `JPH_Body_GetBroadPhaseLayer`
*>
extern fn BroadPhaseLayer Body.get_broad_phase_layer(Body* self) @cname("JPH_Body_GetBroadPhaseLayer");

<*
Get object layer, this determines which other objects it collides with.

Jolt: JPH::Body::GetObjectLayer

C: `JPH_Body_GetObjectLayer`
*>
extern fn ObjectLayer Body.get_object_layer(Body* self) @cname("JPH_Body_GetObjectLayer");

<*
Collision group and sub-group ID, determines which other objects it collides with.

Jolt: JPH::Body::GetCollisionGroup

C: `JPH_Body_GetCollisionGroup`
*>
extern fn void Body.get_collision_group(Body* self, CollisionGroup* result) @cname("JPH_Body_GetCollisionGroup");

<*
The collision group this body belongs to (determines if two objects can collide).

Jolt: JPH::Body::mCollisionGroup (field)

C: `JPH_Body_SetCollisionGroup`
*>
extern fn void Body.set_collision_group(Body* self, CollisionGroup* value) @cname("JPH_Body_SetCollisionGroup");

<*
If this body can go to sleep. Note that disabling sleeping on a sleeping object will not wake it up.

Jolt: JPH::Body::GetAllowSleeping

C: `JPH_Body_GetAllowSleeping`
*>
extern fn bool Body.get_allow_sleeping(Body* self) @cname("JPH_Body_GetAllowSleeping");

<*
Sets the allow sleeping.

Jolt: JPH::Body::SetAllowSleeping

C: `JPH_Body_SetAllowSleeping`
*>
extern fn void Body.set_allow_sleeping(Body* self, bool allow_sleeping) @cname("JPH_Body_SetAllowSleeping");

<*
Resets the sleep timer. This does not wake up the body if it is sleeping, but allows resetting the system that detects when a body is sleeping.

Jolt: JPH::Body::ResetSleepTimer

C: `JPH_Body_ResetSleepTimer`
*>
extern fn void Body.reset_sleep_timer(Body* self) @cname("JPH_Body_ResetSleepTimer");

<*
Friction (dimensionless number, usually between 0 and 1, 0 = no friction, 1 = friction force equals force that presses the two bodies together). Note that bodies can have negative friction but the combined friction (see PhysicsSystem::SetCombineFriction) should never go below zero.

Jolt: JPH::Body::GetFriction

C: `JPH_Body_GetFriction`
*>
extern fn float Body.get_friction(Body* self) @cname("JPH_Body_GetFriction");

<*
Friction of the body (dimensionless number, usually between 0 and 1, 0 = no friction, 1 = friction force equals force that presses the two bodies together). Note that bodies can have negative friction but the combined friction (see PhysicsSystem::SetCombineFriction) should never go below zero.

Jolt: JPH::Body::mFriction (field)

C: `JPH_Body_SetFriction`
*>
extern fn void Body.set_friction(Body* self, float friction) @cname("JPH_Body_SetFriction");

<*
Restitution (dimensionless number, usually between 0 and 1, 0 = completely inelastic collision response, 1 = completely elastic collision response). Note that bodies can have negative restitution but the combined restitution (see PhysicsSystem::SetCombineRestitution) should never go below zero.

Jolt: JPH::Body::GetRestitution

C: `JPH_Body_GetRestitution`
*>
extern fn float Body.get_restitution(Body* self) @cname("JPH_Body_GetRestitution");

<*
Restitution of body (dimensionless number, usually between 0 and 1, 0 = completely inelastic collision response, 1 = completely elastic collision response). Note that bodies can have negative restitution but the combined restitution (see PhysicsSystem::SetCombineRestitution) should never go below zero.

Jolt: JPH::Body::mRestitution (field)

C: `JPH_Body_SetRestitution`
*>
extern fn void Body.set_restitution(Body* self, float restitution) @cname("JPH_Body_SetRestitution");

<*
Get world space linear velocity of the center of mass (unit: m/s).

Jolt: JPH::Body::GetLinearVelocity

C: `JPH_Body_GetLinearVelocity`
*>
extern fn void Body.get_linear_velocity(Body* self, Vec3* velocity) @cname("JPH_Body_GetLinearVelocity");

<*
Set world space linear velocity of the center of mass (unit: m/s).
Note that it is illegal to set a non-zero linear velocity on a sleeping body without waking it up afterwards.
If you want the body to wake up when it is sleeping, use BodyInterface::SetLinearVelocity instead.

Jolt: JPH::Body::SetLinearVelocity

C: `JPH_Body_SetLinearVelocity`
*>
extern fn void Body.set_linear_velocity(Body* self, Vec3* velocity) @cname("JPH_Body_SetLinearVelocity");

<*
Set world space linear velocity of the center of mass, will make sure the value is clamped against the maximum linear velocity.
Note that it is illegal to set a non-zero linear velocity on a sleeping body without waking it up afterwards.
If you want the body to wake up when it is sleeping, use BodyInterface::SetLinearVelocity instead.

Jolt: JPH::Body::SetLinearVelocityClamped

C: `JPH_Body_SetLinearVelocityClamped`
*>
extern fn void Body.set_linear_velocity_clamped(Body* self, Vec3* velocity) @cname("JPH_Body_SetLinearVelocityClamped");

<*
Get world space angular velocity of the center of mass (unit: rad/s).

Jolt: JPH::Body::GetAngularVelocity

C: `JPH_Body_GetAngularVelocity`
*>
extern fn void Body.get_angular_velocity(Body* self, Vec3* velocity) @cname("JPH_Body_GetAngularVelocity");

<*
Set world space angular velocity of the center of mass (unit: rad/s).
Note that it is illegal to set a non-zero angular velocity on a sleeping body without waking it up afterwards.
If you want the body to wake up when it is sleeping, use BodyInterface::SetAngularVelocity instead.

Jolt: JPH::Body::SetAngularVelocity

C: `JPH_Body_SetAngularVelocity`
*>
extern fn void Body.set_angular_velocity(Body* self, Vec3* velocity) @cname("JPH_Body_SetAngularVelocity");

<*
Set world space angular velocity of the center of mass, will make sure the value is clamped against the maximum angular velocity.
Note that it is illegal to set a non-zero angular velocity on a sleeping body without waking it up afterwards.
If you want the body to wake up when it is sleeping, use BodyInterface::SetAngularVelocity instead.

Jolt: JPH::Body::SetAngularVelocityClamped

C: `JPH_Body_SetAngularVelocityClamped`
*>
extern fn void Body.set_angular_velocity_clamped(Body* self, Vec3* velocity) @cname("JPH_Body_SetAngularVelocityClamped");

<*
Velocity of point inPoint (in center of mass space, e.g. on the surface of the body) of the body (unit: m/s).

Jolt: JPH::Body::GetPointVelocityCOM

C: `JPH_Body_GetPointVelocityCOM`
*>
extern fn void Body.get_point_velocity_com(Body* self, Vec3* point_relative_to_com, Vec3* velocity) @cname("JPH_Body_GetPointVelocityCOM");

<*
Velocity of point inPoint (in world space, e.g. on the surface of the body) of the body (unit: m/s).

Jolt: JPH::Body::GetPointVelocity

C: `JPH_Body_GetPointVelocity`
*>
extern fn void Body.get_point_velocity(Body* self, RVec3* point, Vec3* velocity) @cname("JPH_Body_GetPointVelocity");

<*
Add force (unit: N) at center of mass for the next time step, will be reset after the next call to PhysicsSystem::Update.
If you want the body to wake up when it is sleeping, use BodyInterface::AddForce instead.

Jolt: JPH::Body::AddForce

C: `JPH_Body_AddForce`
*>
extern fn void Body.add_force(Body* self, Vec3* force) @cname("JPH_Body_AddForce");

<*
Add force (unit: N) at world space position inPosition for the next time step, will be reset after the next call to PhysicsSystem::Update.
If you want the body to wake up when it is sleeping, use BodyInterface::AddForce instead.

Jolt: JPH::Body::AddForce

C: `JPH_Body_AddForceAtPosition`
*>
extern fn void Body.add_force_at_position(Body* self, Vec3* force, RVec3* position) @cname("JPH_Body_AddForceAtPosition");

<*
Add torque (unit: N m) for the next time step, will be reset after the next call to PhysicsSystem::Update.
If you want the body to wake up when it is sleeping, use BodyInterface::AddTorque instead.

Jolt: JPH::Body::AddTorque

C: `JPH_Body_AddTorque`
*>
extern fn void Body.add_torque(Body* self, Vec3* force) @cname("JPH_Body_AddTorque");

<*
Gets the accumulated force.

Jolt: JPH::Body::GetAccumulatedForce

C: `JPH_Body_GetAccumulatedForce`
*>
extern fn void Body.get_accumulated_force(Body* self, Vec3* force) @cname("JPH_Body_GetAccumulatedForce");

<*
Gets the accumulated torque.

Jolt: JPH::Body::GetAccumulatedTorque

C: `JPH_Body_GetAccumulatedTorque`
*>
extern fn void Body.get_accumulated_torque(Body* self, Vec3* force) @cname("JPH_Body_GetAccumulatedTorque");

<*
Resets the accumulated force on this body.

C: `JPH_Body_ResetForce`
*>
extern fn void Body.reset_force(Body* self) @cname("JPH_Body_ResetForce");

<*
Resets the accumulated torque on this body.

C: `JPH_Body_ResetTorque`
*>
extern fn void Body.reset_torque(Body* self) @cname("JPH_Body_ResetTorque");

<*
Resets the linear and angular velocity of this body.

C: `JPH_Body_ResetMotion`
*>
extern fn void Body.reset_motion(Body* self) @cname("JPH_Body_ResetMotion");

<*
Get inverse inertia tensor in world space.

Jolt: JPH::Body::GetInverseInertia

C: `JPH_Body_GetInverseInertia`
*>
extern fn void Body.get_inverse_inertia(Body* self, Mat4* result) @cname("JPH_Body_GetInverseInertia");

<*
Add impulse to center of mass (unit: kg m/s).
If you want the body to wake up when it is sleeping, use BodyInterface::AddImpulse instead.

Jolt: JPH::Body::AddImpulse

C: `JPH_Body_AddImpulse`
*>
extern fn void Body.add_impulse(Body* self, Vec3* impulse) @cname("JPH_Body_AddImpulse");

<*
Add impulse to point in world space (unit: kg m/s).
If you want the body to wake up when it is sleeping, use BodyInterface::AddImpulse instead.

Jolt: JPH::Body::AddImpulse

C: `JPH_Body_AddImpulseAtPosition`
*>
extern fn void Body.add_impulse_at_position(Body* self, Vec3* impulse, RVec3* position) @cname("JPH_Body_AddImpulseAtPosition");

<*
Add angular impulse in world space (unit: N m s).
If you want the body to wake up when it is sleeping, use BodyInterface::AddAngularImpulse instead.

Jolt: JPH::Body::AddAngularImpulse

C: `JPH_Body_AddAngularImpulse`
*>
extern fn void Body.add_angular_impulse(Body* self, Vec3* angular_impulse) @cname("JPH_Body_AddAngularImpulse");

<*
Set velocity of body such that it will be positioned at inTargetPosition/inTargetRotation in inDeltaTime seconds.
Note that it is illegal to provide a new position/orientation on a sleeping body without waking it up afterwards.
If you want the body to wake up when it is sleeping, use BodyInterface::MoveKinematic instead.

Jolt: JPH::Body::MoveKinematic

C: `JPH_Body_MoveKinematic`
*>
extern fn void Body.move_kinematic(Body* self, RVec3* target_position, Quat* target_rotation, float delta_time) @cname("JPH_Body_MoveKinematic");

<*
Applies an impulse to the body that simulates fluid buoyancy and drag.
If you want the body to wake up when it is sleeping, use BodyInterface::ApplyBuoyancyImpulse instead.
Param inSurfacePosition: Position of the fluid surface in world space
Param inSurfaceNormal: Normal of the fluid surface (should point up)
Param inBuoyancy: The buoyancy factor for the body. 1 = neutral body, < 1 sinks, > 1 floats. Note that we don't use the fluid density since it is harder to configure than a simple number between [0, 2]
Param inLinearDrag: Linear drag factor that slows down the body when in the fluid (approx. 0.5)
Param inAngularDrag: Angular drag factor that slows down rotation when the body is in the fluid (approx. 0.01)
Param inFluidVelocity: The average velocity of the fluid (in m/s) in which the body resides
Param inGravity: The gravity vector (pointing down)
Param inDeltaTime: Delta time of the next simulation step (in s)
Returns: true if an impulse was applied, false if the body was not in the fluid.

Jolt: JPH::Body::ApplyBuoyancyImpulse

C: `JPH_Body_ApplyBuoyancyImpulse`
*>
extern fn bool Body.apply_buoyancy_impulse(Body* self, RVec3* surface_position, Vec3* surface_normal, float buoyancy, float linear_drag, float angular_drag, Vec3* fluid_velocity, Vec3* gravity, float delta_time) @cname("JPH_Body_ApplyBuoyancyImpulse");

<*
Check if this body has been added to the physics system.

Jolt: JPH::Body::IsInBroadPhase

C: `JPH_Body_IsInBroadPhase`
*>
extern fn bool Body.is_in_broad_phase(Body* self) @cname("JPH_Body_IsInBroadPhase");

<*
Check if this body has been changed in such a way that the collision cache should be considered invalid for any body interacting with this body.

Jolt: JPH::Body::IsCollisionCacheInvalid

C: `JPH_Body_IsCollisionCacheInvalid`
*>
extern fn bool Body.is_collision_cache_invalid(Body* self) @cname("JPH_Body_IsCollisionCacheInvalid");

<*
Get the shape of this body.

Jolt: JPH::Body::GetShape

C: `JPH_Body_GetShape`
*>
extern fn Shape* Body.get_shape(Body* self) @cname("JPH_Body_GetShape");

<*
World space position of the body.

Jolt: JPH::Body::GetPosition

C: `JPH_Body_GetPosition`
*>
extern fn void Body.get_position(Body* self, RVec3* result) @cname("JPH_Body_GetPosition");

<*
World space rotation of the body.

Jolt: JPH::Body::GetRotation

C: `JPH_Body_GetRotation`
*>
extern fn void Body.get_rotation(Body* self, Quat* result) @cname("JPH_Body_GetRotation");

<*
Calculates the transform of this body.

Jolt: JPH::Body::GetWorldTransform

C: `JPH_Body_GetWorldTransform`
*>
extern fn void Body.get_world_transform(Body* self, RMat4* result) @cname("JPH_Body_GetWorldTransform");

<*
Gets the world space position of this body's center of mass.

Jolt: JPH::Body::GetCenterOfMassPosition

C: `JPH_Body_GetCenterOfMassPosition`
*>
extern fn void Body.get_center_of_mass_position(Body* self, RVec3* result) @cname("JPH_Body_GetCenterOfMassPosition");

<*
Calculates the transform for this body's center of mass.

Jolt: JPH::Body::GetCenterOfMassTransform

C: `JPH_Body_GetCenterOfMassTransform`
*>
extern fn void Body.get_center_of_mass_transform(Body* self, RMat4* result) @cname("JPH_Body_GetCenterOfMassTransform");

<*
Calculates the inverse of the transform for this body's center of mass.

Jolt: JPH::Body::GetInverseCenterOfMassTransform

C: `JPH_Body_GetInverseCenterOfMassTransform`
*>
extern fn void Body.get_inverse_center_of_mass_transform(Body* self, RMat4* result) @cname("JPH_Body_GetInverseCenterOfMassTransform");

<*
Get world space bounding box.

Jolt: JPH::Body::GetWorldSpaceBounds

C: `JPH_Body_GetWorldSpaceBounds`
*>
extern fn void Body.get_world_space_bounds(Body* self, AABox* result) @cname("JPH_Body_GetWorldSpaceBounds");

<*
Get surface normal of a particular sub shape and its world space surface position on this body.

Jolt: JPH::Body::GetWorldSpaceSurfaceNormal

C: `JPH_Body_GetWorldSpaceSurfaceNormal`
*>
extern fn void Body.get_world_space_surface_normal(Body* self, SubShapeID sub_shape_id, RVec3* position, Vec3* normal) @cname("JPH_Body_GetWorldSpaceSurfaceNormal");

<*
Access to the motion properties.

Jolt: JPH::Body::GetMotionProperties

C: `JPH_Body_GetMotionProperties`
*>
extern fn MotionProperties* Body.get_motion_properties(Body* self) @cname("JPH_Body_GetMotionProperties");

<*
Access to the motion properties (version that does not check if the object is kinematic or dynamic).

Jolt: JPH::Body::GetMotionPropertiesUnchecked

C: `JPH_Body_GetMotionPropertiesUnchecked`
*>
extern fn MotionProperties* Body.get_motion_properties_unchecked(Body* self) @cname("JPH_Body_GetMotionPropertiesUnchecked");

<*
User data, can be used for anything by the application.

Jolt: JPH::Body::mUserData (field)

C: `JPH_Body_SetUserData`
*>
extern fn void Body.set_user_data(Body* self, ulong user_data) @cname("JPH_Body_SetUserData");

<*
Access to the user data, can be used for anything by the application.

Jolt: JPH::Body::GetUserData

C: `JPH_Body_GetUserData`
*>
extern fn ulong Body.get_user_data(Body* self) @cname("JPH_Body_GetUserData");

<*
Returns the body that represents the fixed world.

C: `JPH_Body_GetFixedToWorldBody`
*>
extern fn Body* body_get_fixed_to_world_body() @cname("JPH_Body_GetFixedToWorldBody");

<*
Returns the number of vertices in the soft body, or 0 if this body is not a soft body.

C: `JPH_Body_GetSoftBodyVertexCount`
*>
extern fn uint Body.get_soft_body_vertex_count(Body* self) @cname("JPH_Body_GetSoftBodyVertexCount");

<*
Writes the world space position of the soft body vertex at the given index. Does nothing if this body is not a soft body or the index is out of range.

C: `JPH_Body_GetSoftBodyVertexPosition`
*>
extern fn void Body.get_soft_body_vertex_position(Body* self, uint index, Vec3* out_pos) @cname("JPH_Body_GetSoftBodyVertexPosition");

<*
Copies the world space positions of the soft body vertices into outPositions and writes the total vertex count to outCount.

C: `JPH_Body_GetSoftBodyVertexPositions`
*>
extern fn void Body.get_soft_body_vertex_positions(Body* self, Vec3* out_positions, uint capacity, uint* out_count) @cname("JPH_Body_GetSoftBodyVertexPositions");

<*
Sets the C callback procedures used by body filters.

C: `JPH_BodyFilter_SetProcs`
*>
extern fn void body_filter_set_procs(BodyFilter_Procs* procs) @cname("JPH_BodyFilter_SetProcs");

<*
Class function to filter out bodies, returns true if test should collide with body.

C: `JPH_BodyFilter_Create`
*>
extern fn BodyFilter* body_filter_create(void* user_data) @cname("JPH_BodyFilter_Create");

<*
Destroys the BodyFilter instance.

C: `JPH_BodyFilter_Destroy`
*>
extern fn void BodyFilter.destroy(BodyFilter* self) @cname("JPH_BodyFilter_Destroy");

<*
Sets the C callback procedures used by body activation listeners.

C: `JPH_BodyActivationListener_SetProcs`
*>
extern fn void body_activation_listener_set_procs(BodyActivationListener_Procs* procs) @cname("JPH_BodyActivationListener_SetProcs");

<*
A listener class that receives events when a body activates or deactivates.
It can be registered with the BodyManager (or PhysicsSystem).

C: `JPH_BodyActivationListener_Create`
*>
extern fn BodyActivationListener* body_activation_listener_create(void* user_data) @cname("JPH_BodyActivationListener_Create");

<*
Destroys the BodyActivationListener instance.

C: `JPH_BodyActivationListener_Destroy`
*>
extern fn void BodyActivationListener.destroy(BodyActivationListener* self) @cname("JPH_BodyActivationListener_Destroy");

<*
Sets the C callback procedures used by body draw filters.

C: `JPH_BodyDrawFilter_SetProcs`
*>
extern fn void body_draw_filter_set_procs(BodyDrawFilter_Procs* procs) @cname("JPH_BodyDrawFilter_SetProcs");

<*
Class function to filter out bodies for debug rendering, returns true if body should be rendered.

C: `JPH_BodyDrawFilter_Create`
*>
extern fn BodyDrawFilter* body_draw_filter_create(void* user_data) @cname("JPH_BodyDrawFilter_Create");

<*
Destroys the BodyDrawFilter instance.

C: `JPH_BodyDrawFilter_Destroy`
*>
extern fn void BodyDrawFilter.destroy(BodyDrawFilter* self) @cname("JPH_BodyDrawFilter_Destroy");

<*
Returns the soft body motion properties, or null if this is not a soft body.

C: `JPH_Body_GetSoftBodyMotionProperties`
*>
extern fn SoftBodyMotionProperties* Body.get_soft_body_motion_properties(Body* self) @cname("JPH_Body_GetSoftBodyMotionProperties");
