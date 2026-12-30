module jolt::physics::character;

import jolt::core;
import jolt::geometry;
import jolt::math;
import jolt::physics::body;
import jolt::physics::collision;
import jolt::physics::collision::shape;

<*
Alias for `uint` (C: `JPH_CharacterID`).
*>
alias CharacterID = uint;

<*
Base class for character class
*>
typedef CharacterBase = void;

<*
Runtime character object.
This object usually represents the player or a humanoid AI. It uses a single rigid body,
usually with a capsule shape to simulate movement and collision for the character.
The character is a keyframed object, the application controls it by setting the velocity.
*>
typedef Character = void;

<*
Runtime character object.
This object usually represents the player. Contrary to the Character class it doesn't use a rigid body but moves doing collision checks only (hence the name virtual).
The advantage of this is that you can determine when the character moves in the frame (usually this has to happen at a very particular point in the frame)
but the downside is that other objects don't see this virtual character. To make a CharacterVirtual visible to the simulation, you can optionally create an inner
rigid body through CharacterVirtualSettings::mInnerBodyShape. A CharacterVirtual is not tracked by the PhysicsSystem so you need to update it yourself. This also means
that a call to PhysicsSystem::SaveState will not save its state, you need to call CharacterVirtual::SaveState yourself.
*>
typedef CharacterVirtual = void;

<*
This class receives callbacks when a virtual character hits something.
Once created, register it on a CharacterVirtual by using the character's SetListener method.
*>
typedef CharacterContactListener = void;

<*
Interface class that allows a CharacterVirtual to check collision with other CharacterVirtual instances.
Since CharacterVirtual instances are not registered anywhere, it is up to the application to test collision against relevant characters.
The characters could be stored in a tree structure to make this more efficient.
*>
typedef CharacterVsCharacterCollision = void;

<*
Settings struct with settings for ExtendedUpdate
*>
struct ExtendedUpdateSettings
{
	<*
	See StickToFloor inStepDown parameter. Can be zero to turn off.
	*>
	Vec3 stick_to_floor_step_down;
	<*
	See WalkStairs inStepUp parameter. Can be zero to turn off.
	*>
	Vec3 walk_stairs_step_up;
	<*
	See WalkStairs inStepForward parameter. Note that the parameter only indicates a magnitude, direction is taken from current velocity.
	*>
	float walk_stairs_min_step_forward;
	<*
	See WalkStairs inStepForwardTest parameter. Note that the parameter only indicates a magnitude, direction is taken from current velocity.
	*>
	float walk_stairs_step_forward_test;
	<*
	Cosine of the maximum angle between the horizontal ground normal and the character forward vector at which the character will still walk up a stair.
	*>
	float walk_stairs_cos_angle_forward_contact;
	<*
	Extra distance to step down after walking up stairs.
	*>
	Vec3 walk_stairs_step_down_extra;
}

<*
Base class for configuration of a character
*>
struct CharacterBaseSettings
{
	<*
	Vector indicating the up direction of the character
	*>
	Vec3 up;
	<*
	Plane that defines the supporting volume of the character.
	*>
	Plane supporting_volume;
	<*
	Maximum angle of slope that character can still walk on (radians).
	*>
	float max_slope_angle;
	<*
	Set to indicate that extra effort should be made to try to remove ghost contacts (collisions with internal edges of a mesh). This is more expensive but makes bodies move smoother over a mesh with convex edges.
	*>
	bool enhanced_internal_edge_removal;
	<*
	Initial shape that represents the character's volume.
	Usually this is a capsule, make sure the shape is made so that the bottom of the shape is at (0, 0, 0).
	*>
	Shape* shape;
}

<*
Contains the configuration of a character
*>
struct CharacterSettings
{
	<*
	Base settings shared by all character types.
	*>
	CharacterBaseSettings base;
	<*
	Layer that this character will be added to
	*>
	ObjectLayer layer;
	<*
	Mass of the character
	*>
	float mass;
	<*
	Friction for the character
	*>
	float friction;
	<*
	Value to multiply gravity with for this character
	*>
	float gravity_factor;
	<*
	Allowed degrees of freedom for this character
	*>
	AllowedDOFs allowed_do_fs;
}

<*
Contains the configuration of a character
*>
struct CharacterVirtualSettings
{
	<*
	Base settings shared by all character types.
	*>
	CharacterBaseSettings base;
	<*
	ID to give to this character. This is used for deterministically sorting and as an identifier to represent the character in the contact removal callback.
	*>
	CharacterID id;
	<*
	Character mass (kg). Used to push down objects with gravity when the character is standing on top.
	*>
	float mass;
	<*
	Maximum force with which the character can push other bodies (N).
	*>
	float max_strength;
	<*
	An extra offset applied to the shape in local space. This allows applying an extra offset to the shape in local space.
	*>
	Vec3 shape_offset;
	<*
	Name: Movement settings
	When colliding with back faces, the character will not be able to move through back facing triangles. Use this if you have triangles that need to collide on both sides.
	*>
	BackFaceMode back_face_mode;
	<*
	How far to scan outside of the shape for predictive contacts. A value of 0 will most likely cause the character to get stuck as it cannot properly calculate a sliding direction anymore. A value that's too high will cause ghost collisions.
	*>
	float predictive_contact_distance;
	<*
	Max amount of collision loops
	*>
	uint max_collision_iterations;
	<*
	How often to try stepping in the constraint solving
	*>
	uint max_constraint_iterations;
	<*
	Early out condition: If this much time is left to simulate we are done
	*>
	float min_time_remaining;
	<*
	How far we're willing to penetrate geometry
	*>
	float collision_tolerance;
	<*
	How far we try to stay away from the geometry, this ensures that the sweep will hit as little as possible lowering the collision cost and reducing the risk of getting stuck
	*>
	float character_padding;
	<*
	Max num hits to collect in order to avoid excess of contact points collection
	*>
	uint max_num_hits;
	<*
	Cos(angle) where angle is the maximum angle between two hits contact normals that are allowed to be merged during hit reduction. Default is around 2.5 degrees. Set to -1 to turn off.
	*>
	float hit_reduction_cos_max_angle;
	<*
	This value governs how fast a penetration will be resolved, 0 = nothing is resolved, 1 = everything in one update
	*>
	float penetration_recovery_speed;
	<*
	This character can optionally have an inner rigid body. This rigid body can be used to give the character presence in the world. When set it means that:
	- Regular collision checks (e.g. NarrowPhaseQuery::CastRay) will collide with the rigid body (they cannot collide with CharacterVirtual since it is not added to the broad phase)
	- Regular contact callbacks will be called through the ContactListener (next to the ones that will be passed to the CharacterContactListener)
	- Fast moving objects of motion quality LinearCast will not be able to pass through the CharacterVirtual in 1 time step
	*>
	Shape* inner_body_shape;
	<*
	For a deterministic simulation, it is important to have a deterministic body ID. When set and when mInnerBodyShape is specified,
	the inner body will be created with this specified ID instead of a generated ID.
	*>
	BodyID inner_body_id_override;
	<*
	Layer that the inner rigid body will be added to
	*>
	ObjectLayer inner_body_layer;
}

<*
This class contains settings that allow you to override the behavior of a character's collision response
*>
struct CharacterContactSettings
{
	<*
	True when the object can push the virtual character.
	*>
	bool can_push_character;
	<*
	True when the virtual character can apply impulses (push) the body.
	Note that this only works against rigid bodies. Other CharacterVirtual objects can only be moved in their own update,
	so you must ensure that in their OnCharacterContactAdded mCanPushCharacter is true.
	*>
	bool can_receive_impulses;
}

<*
Encapsulates a collision contact between a character and another rigid body / character
*>
struct CharacterContact
{
	<*
	Hash of the body and character identifiers used to identify the contact.
	*>
	ulong hash;
	<*
	ID of the body we are colliding with, if any.
	*>
	BodyID body_b;
	<*
	ID of the character we are colliding with, if any.
	*>
	CharacterID character_idb;
	<*
	Sub shape ID of the body or character we are colliding with.
	*>
	SubShapeID sub_shape_idb;
	<*
	Position where the character makes contact
	*>
	RVec3 position;
	<*
	Velocity of the contact point
	*>
	Vec3 linear_velocity;
	<*
	Contact normal, pointing towards the character
	*>
	Vec3 contact_normal;
	<*
	Surface normal of the contact. Has been flipped if the contact is back facing (mIsBackFacingContact) and is equal to the contact normal if the contact normal is pointing up more.
	*>
	Vec3 surface_normal;
	<*
	Distance to the contact <= 0 means that it is an actual contact, > 0 means predictive
	*>
	float distance;
	<*
	Fraction along the path where this contact takes place
	*>
	float fraction;
	<*
	Motion type of B, used to determine the priority of the contact
	*>
	MotionType motion_type_b;
	<*
	If B is a sensor
	*>
	bool is_sensor_b;
	<*
	Character we're colliding with (if not nullptr). Note that this may be a dangling pointer when accessed through GetActiveContacts(), use mCharacterIDB instead.
	*>
	CharacterVirtual* character_b;
	<*
	User data of B
	*>
	ulong user_data;
	<*
	Material of B
	*>
	PhysicsMaterial* material;
	<*
	If the character actually collided with the contact (can be false if a predictive contact never becomes a real one)
	*>
	bool had_collision;
	<*
	If the contact validate callback chose to discard this contact or when the body is a sensor
	*>
	bool was_discarded;
	<*
	When true, the velocity of the contact point can push the character
	*>
	bool can_push_character;
	<*
	If this contact came from a back facing triangle / collision shape
	*>
	bool is_back_facing_contact;
}

<*
Callback function type for the on_adjust_body_velocity procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnAdjustBodyVelocity`).
*>
alias CharacterContactListener_ProcsOnAdjustBodyVelocityFn = fn void(void* user_data, CharacterVirtual* character, Body* body2, Vec3* io_linear_velocity, Vec3* io_angular_velocity);
<*
Callback function type for the on_contact_validate procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnContactValidate`).
*>
alias CharacterContactListener_ProcsOnContactValidateFn = fn bool(void* user_data, CharacterVirtual* character, CharacterContact* contact);
<*
Callback function type for the on_character_contact_validate procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnCharacterContactValidate`).
*>
alias CharacterContactListener_ProcsOnCharacterContactValidateFn = fn bool(void* user_data, CharacterVirtual* character, CharacterContact* contact);
<*
Callback function type for the on_contact_added procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnContactAdded`).
*>
alias CharacterContactListener_ProcsOnContactAddedFn = fn void(void* user_data, CharacterVirtual* character, CharacterContact* contact, CharacterContactSettings* io_settings);
<*
Callback function type for the on_contact_persisted procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnContactPersisted`).
*>
alias CharacterContactListener_ProcsOnContactPersistedFn = fn void(void* user_data, CharacterVirtual* character, CharacterContact* contact, CharacterContactSettings* io_settings);
<*
Callback function type for the on_contact_removed procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnContactRemoved`).
*>
alias CharacterContactListener_ProcsOnContactRemovedFn = fn void(void* user_data, CharacterVirtual* character, BodyID body_id2, SubShapeID sub_shape_id2);
<*
Callback function type for the on_character_contact_added procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnCharacterContactAdded`).
*>
alias CharacterContactListener_ProcsOnCharacterContactAddedFn = fn void(void* user_data, CharacterVirtual* character, CharacterContact* contact, CharacterContactSettings* io_settings);
<*
Callback function type for the on_character_contact_persisted procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnCharacterContactPersisted`).
*>
alias CharacterContactListener_ProcsOnCharacterContactPersistedFn = fn void(void* user_data, CharacterVirtual* character, CharacterContact* contact, CharacterContactSettings* io_settings);
<*
Callback function type for the on_character_contact_removed procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnCharacterContactRemoved`).
*>
alias CharacterContactListener_ProcsOnCharacterContactRemovedFn = fn void(void* user_data, CharacterVirtual* character, CharacterID other_character_id, SubShapeID sub_shape_id2);
<*
Callback function type for the on_contact_solve procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnContactSolve`).
*>
alias CharacterContactListener_ProcsOnContactSolveFn = fn void(void* user_data, CharacterVirtual* character, BodyID body_id2, SubShapeID sub_shape_id2, RVec3* contact_position, Vec3* contact_normal, Vec3* contact_velocity, PhysicsMaterial* contact_material, Vec3* character_velocity, Vec3* new_character_velocity);
<*
Callback function type for the on_character_contact_solve procedure of CharacterContactListener_Procs (C: `JPH_CharacterContactListener_Procs.OnCharacterContactSolve`).
*>
alias CharacterContactListener_ProcsOnCharacterContactSolveFn = fn void(void* user_data, CharacterVirtual* character, CharacterVirtual* other_character, SubShapeID sub_shape_id2, RVec3* contact_position, Vec3* contact_normal, Vec3* contact_velocity, PhysicsMaterial* contact_material, Vec3* character_velocity, Vec3* new_character_velocity);
<*
This class receives callbacks when a virtual character hits something.
Once created, register it on a CharacterVirtual by using the character's SetListener method.
*>
struct CharacterContactListener_Procs
{
	<*
	Callback to adjust the velocity of a body as seen by the character. Can be adjusted to e.g. implement a conveyor belt or an inertial dampener system of a sci-fi space ship.
	Note that inBody2 is locked during the callback so you can read its properties freely.
	*>
	CharacterContactListener_ProcsOnAdjustBodyVelocityFn on_adjust_body_velocity;
	<*
	Checks if a character can collide with specified body. Return true if the contact is valid.
	*>
	CharacterContactListener_ProcsOnContactValidateFn on_contact_validate;
	<*
	Same as OnContactValidate but when colliding with a CharacterVirtual
	*>
	CharacterContactListener_ProcsOnCharacterContactValidateFn on_character_contact_validate;
	<*
	Called whenever the character collides with a body for the first time.
	Param inCharacter: Character that is being solved
	Param inContact: Contact that we're colliding against
	Param ioSettings: Settings returned by the contact callback to indicate how the character should behave
	*>
	CharacterContactListener_ProcsOnContactAddedFn on_contact_added;
	<*
	Called whenever the character persists colliding with a body.
	Param inCharacter: Character that is being solved
	Param inContact: Contact that we're colliding against
	Param ioSettings: Settings returned by the contact callback to indicate how the character should behave
	*>
	CharacterContactListener_ProcsOnContactPersistedFn on_contact_persisted;
	<*
	Called whenever the character loses contact with a body.
	Note that there is no guarantee that the body or its sub shape still exists at this point. The body may have been deleted since the last update.
	Param inCharacter: Character that is being solved
	Param inBodyID2: Body ID of body that is being hit
	Param inSubShapeID2: Sub shape ID of shape that is being hit
	*>
	CharacterContactListener_ProcsOnContactRemovedFn on_contact_removed;
	<*
	Same as OnContactAdded but when colliding with a CharacterVirtual
	*>
	CharacterContactListener_ProcsOnCharacterContactAddedFn on_character_contact_added;
	<*
	Same as OnContactPersisted but when colliding with a CharacterVirtual
	*>
	CharacterContactListener_ProcsOnCharacterContactPersistedFn on_character_contact_persisted;
	<*
	Same as OnContactRemoved but when colliding with a CharacterVirtual
	Note that inOtherCharacterID can be the ID of a character that has been deleted. This happens if the character was in contact with this character during the last update, but has been deleted since.
	*>
	CharacterContactListener_ProcsOnCharacterContactRemovedFn on_character_contact_removed;
	<*
	Called whenever a contact is being used by the solver. Allows the listener to override the resulting character velocity (e.g. by preventing sliding along certain surfaces).
	Param inCharacter: Character that is being solved
	Param inBodyID2: Body ID of body that is being hit
	Param inSubShapeID2: Sub shape ID of shape that is being hit
	Param inContactPosition: World space contact position
	Param inContactNormal: World space contact normal
	Param inContactVelocity: World space velocity of contact point (e.g. for a moving platform)
	Param inContactMaterial: Material of contact point
	Param inCharacterVelocity: World space velocity of the character prior to hitting this contact
	Param ioNewCharacterVelocity: Contains the calculated world space velocity of the character after hitting this contact, this velocity slides along the surface of the contact. Can be modified by the listener to provide an alternative velocity.
	*>
	CharacterContactListener_ProcsOnContactSolveFn on_contact_solve;
	<*
	Same as OnContactSolve but when colliding with a CharacterVirtual
	*>
	CharacterContactListener_ProcsOnCharacterContactSolveFn on_character_contact_solve;
}

<*
Callback function type for the collide_character procedure of CharacterVsCharacterCollision_Procs (C: `JPH_CharacterVsCharacterCollision_Procs.CollideCharacter`).
*>
alias CharacterVsCharacterCollision_ProcsCollideCharacterFn = fn void(void* user_data, CharacterVirtual* character, RMat4* center_of_mass_transform, CollideShapeSettings* collide_shape_settings, RVec3* base_offset);
<*
Callback function type for the cast_character procedure of CharacterVsCharacterCollision_Procs (C: `JPH_CharacterVsCharacterCollision_Procs.CastCharacter`).
*>
alias CharacterVsCharacterCollision_ProcsCastCharacterFn = fn void(void* user_data, CharacterVirtual* character, RMat4* center_of_mass_transform, Vec3* direction, ShapeCastSettings* shape_cast_settings, RVec3* base_offset);
<*
Interface class that allows a CharacterVirtual to check collision with other CharacterVirtual instances.
Since CharacterVirtual instances are not registered anywhere, it is up to the application to test collision against relevant characters.
The characters could be stored in a tree structure to make this more efficient.
*>
struct CharacterVsCharacterCollision_Procs
{
	<*
	Collide a character against other CharacterVirtuals.
	Param inCharacter: The character to collide.
	Param inCenterOfMassTransform: Center of mass transform for this character.
	Param inCollideShapeSettings: Settings for the collision check.
	Param inBaseOffset: All hit results will be returned relative to this offset, can be zero to get results in world position, but when you're testing far from the origin you get better precision by picking a position that's closer e.g. GetPosition() since floats are most accurate near the origin
	Param ioCollector: Collision collector that receives the collision results.
	*>
	CharacterVsCharacterCollision_ProcsCollideCharacterFn collide_character;
	<*
	Cast a character against other CharacterVirtuals.
	Param inCharacter: The character to cast.
	Param inCenterOfMassTransform: Center of mass transform for this character.
	Param inDirection: Direction and length to cast in.
	Param inShapeCastSettings: Settings for the shape cast.
	Param inBaseOffset: All hit results will be returned relative to this offset, can be zero to get results in world position, but when you're testing far from the origin you get better precision by picking a position that's closer e.g. GetPosition() since floats are most accurate near the origin
	Param ioCollector: Collision collector that receives the collision results.
	*>
	CharacterVsCharacterCollision_ProcsCastCharacterFn cast_character;
}

<*
C enum (C: `JPH_GroundState`).

Jolt: JPH::EGroundState
*>
constset GroundState : int
{
	// Character is on the ground and can move freely.
	ON_GROUND = 0,
	// Character is on a slope that is too steep and can't climb up any further. The caller should start applying downward velocity if sliding from the slope is desired.
	ON_STEEP_GROUND = 1,
	// Character is touching an object, but is not supported by it and should fall. The GetGroundXXX functions will return information about the touched object.
	NOT_SUPPORTED = 2,
	// Character is in the air and is not touching anything.
	IN_AIR = 3,
	COUNT = 4,
	FORCE32 = 2147483647,
}

<*
Destroys the CharacterBase instance.

C: `JPH_CharacterBase_Destroy`
*>
extern fn void CharacterBase.destroy(CharacterBase* self) @cname("JPH_CharacterBase_Destroy");

<*
Returns the cosine of the maximum slope angle the character can walk up.

C: `JPH_CharacterBase_GetCosMaxSlopeAngle`
*>
extern fn float CharacterBase.get_cos_max_slope_angle(CharacterBase* self) @cname("JPH_CharacterBase_GetCosMaxSlopeAngle");

<*
Set the maximum angle of slope that character can still walk on (radians).

Jolt: JPH::CharacterBase::SetMaxSlopeAngle

C: `JPH_CharacterBase_SetMaxSlopeAngle`
*>
extern fn void CharacterBase.set_max_slope_angle(CharacterBase* self, float max_slope_angle) @cname("JPH_CharacterBase_SetMaxSlopeAngle");

<*
Returns the character up vector.

C: `JPH_CharacterBase_GetUp`
*>
extern fn void CharacterBase.get_up(CharacterBase* self, Vec3* result) @cname("JPH_CharacterBase_GetUp");

<*
Set the up vector for the character.

Jolt: JPH::CharacterBase::SetUp

C: `JPH_CharacterBase_SetUp`
*>
extern fn void CharacterBase.set_up(CharacterBase* self, Vec3* value) @cname("JPH_CharacterBase_SetUp");

<*
Check if the normal of the ground surface is too steep to walk on.

Jolt: JPH::CharacterBase::IsSlopeTooSteep

C: `JPH_CharacterBase_IsSlopeTooSteep`
*>
extern fn bool CharacterBase.is_slope_too_steep(CharacterBase* self, Vec3* value) @cname("JPH_CharacterBase_IsSlopeTooSteep");

<*
Get the current shape that the character is using.

Jolt: JPH::CharacterBase::GetShape

C: `JPH_CharacterBase_GetShape`
*>
extern fn Shape* CharacterBase.get_shape(CharacterBase* self) @cname("JPH_CharacterBase_GetShape");

<*
Current ground state.

Jolt: JPH::CharacterBase::GetGroundState

C: `JPH_CharacterBase_GetGroundState`
*>
extern fn GroundState CharacterBase.get_ground_state(CharacterBase* self) @cname("JPH_CharacterBase_GetGroundState");

<*
Returns true if the player is supported by normal or steep ground.

Jolt: JPH::CharacterBase::IsSupported

C: `JPH_CharacterBase_IsSupported`
*>
extern fn bool CharacterBase.is_supported(CharacterBase* self) @cname("JPH_CharacterBase_IsSupported");

<*
Get the contact point with the ground.

Jolt: JPH::CharacterBase::GetGroundPosition

C: `JPH_CharacterBase_GetGroundPosition`
*>
extern fn void CharacterBase.get_ground_position(CharacterBase* self, RVec3* position) @cname("JPH_CharacterBase_GetGroundPosition");

<*
Get the contact normal with the ground.

Jolt: JPH::CharacterBase::GetGroundNormal

C: `JPH_CharacterBase_GetGroundNormal`
*>
extern fn void CharacterBase.get_ground_normal(CharacterBase* self, Vec3* normal) @cname("JPH_CharacterBase_GetGroundNormal");

<*
Velocity in world space of ground.

Jolt: JPH::CharacterBase::GetGroundVelocity

C: `JPH_CharacterBase_GetGroundVelocity`
*>
extern fn void CharacterBase.get_ground_velocity(CharacterBase* self, Vec3* velocity) @cname("JPH_CharacterBase_GetGroundVelocity");

<*
Material that the character is standing on.

Jolt: JPH::CharacterBase::GetGroundMaterial

C: `JPH_CharacterBase_GetGroundMaterial`
*>
extern fn PhysicsMaterial* CharacterBase.get_ground_material(CharacterBase* self) @cname("JPH_CharacterBase_GetGroundMaterial");

<*
BodyID of the object the character is standing on. Note may have been removed!.

Jolt: JPH::CharacterBase::GetGroundBodyID

C: `JPH_CharacterBase_GetGroundBodyId`
*>
extern fn BodyID CharacterBase.get_ground_body_id(CharacterBase* self) @cname("JPH_CharacterBase_GetGroundBodyId");

<*
Sub part of the body that we're standing on.

Jolt: JPH::CharacterBase::GetGroundSubShapeID

C: `JPH_CharacterBase_GetGroundSubShapeId`
*>
extern fn SubShapeID CharacterBase.get_ground_sub_shape_id(CharacterBase* self) @cname("JPH_CharacterBase_GetGroundSubShapeId");

<*
User data value of the body that we're standing on.

Jolt: JPH::CharacterBase::GetGroundUserData

C: `JPH_CharacterBase_GetGroundUserData`
*>
extern fn ulong CharacterBase.get_ground_user_data(CharacterBase* self) @cname("JPH_CharacterBase_GetGroundUserData");

<*
Initializes the CharacterSettings with default values.

C: `JPH_CharacterSettings_Init`
*>
extern fn void CharacterSettings.init(CharacterSettings* self) @cname("JPH_CharacterSettings_Init");

<*
Constructor
Param inSettings: The settings for the character
Param inPosition: Initial position for the character
Param inRotation: Initial rotation for the character (usually only around Y)
Param inUserData: Application specific value
Param inSystem: Physics system that this character will be added to later.

Jolt: JPH::Character::Character (constructor)

C: `JPH_Character_Create`
*>
extern fn Character* character_create(CharacterSettings* settings, RVec3* position, Quat* rotation, ulong user_data, PhysicsSystem* system) @cname("JPH_Character_Create");

<*
Add bodies and constraints to the system and optionally activate the bodies.

Jolt: JPH::Character::AddToPhysicsSystem

C: `JPH_Character_AddToPhysicsSystem`
*>
extern fn void Character.add_to_physics_system(Character* self, Activation activation_mode, bool lock_bodies) @cname("JPH_Character_AddToPhysicsSystem");

<*
Remove bodies and constraints from the system.

Jolt: JPH::Character::RemoveFromPhysicsSystem

C: `JPH_Character_RemoveFromPhysicsSystem`
*>
extern fn void Character.remove_from_physics_system(Character* self, bool lock_bodies) @cname("JPH_Character_RemoveFromPhysicsSystem");

<*
Wake up the character.

Jolt: JPH::Character::Activate

C: `JPH_Character_Activate`
*>
extern fn void Character.activate(Character* self, bool lock_bodies) @cname("JPH_Character_Activate");

<*
Needs to be called after every PhysicsSystem::Update
Param inMaxSeparationDistance: Max distance between the floor and the character to still consider the character standing on the floor
Param inLockBodies: If the collision query should use the locking body interface (true) or the non locking body interface (false).

Jolt: JPH::Character::PostSimulation

C: `JPH_Character_PostSimulation`
*>
extern fn void Character.post_simulation(Character* self, float max_separation_distance, bool lock_bodies) @cname("JPH_Character_PostSimulation");

<*
Control the velocity of the character.

Jolt: JPH::Character::SetLinearAndAngularVelocity

C: `JPH_Character_SetLinearAndAngularVelocity`
*>
extern fn void Character.set_linear_and_angular_velocity(Character* self, Vec3* linear_velocity, Vec3* angular_velocity, bool lock_bodies) @cname("JPH_Character_SetLinearAndAngularVelocity");

<*
Get the linear velocity of the character (m / s).

Jolt: JPH::Character::GetLinearVelocity

C: `JPH_Character_GetLinearVelocity`
*>
extern fn void Character.get_linear_velocity(Character* self, Vec3* result) @cname("JPH_Character_GetLinearVelocity");

<*
Set the linear velocity of the character (m / s).

Jolt: JPH::Character::SetLinearVelocity

C: `JPH_Character_SetLinearVelocity`
*>
extern fn void Character.set_linear_velocity(Character* self, Vec3* value, bool lock_bodies) @cname("JPH_Character_SetLinearVelocity");

<*
Add world space linear velocity to current velocity (m / s).

Jolt: JPH::Character::AddLinearVelocity

C: `JPH_Character_AddLinearVelocity`
*>
extern fn void Character.add_linear_velocity(Character* self, Vec3* value, bool lock_bodies) @cname("JPH_Character_AddLinearVelocity");

<*
Add impulse to the center of mass of the character.

Jolt: JPH::Character::AddImpulse

C: `JPH_Character_AddImpulse`
*>
extern fn void Character.add_impulse(Character* self, Vec3* value, bool lock_bodies) @cname("JPH_Character_AddImpulse");

<*
Get the body associated with this character.

Jolt: JPH::Character::GetBodyID

C: `JPH_Character_GetBodyID`
*>
extern fn BodyID Character.get_body_id(Character* self) @cname("JPH_Character_GetBodyID");

<*
Get position / rotation of the body.

Jolt: JPH::Character::GetPositionAndRotation

C: `JPH_Character_GetPositionAndRotation`
*>
extern fn void Character.get_position_and_rotation(Character* self, RVec3* position, Quat* rotation, bool lock_bodies) @cname("JPH_Character_GetPositionAndRotation");

<*
Set the position / rotation of the body, optionally activating it.

Jolt: JPH::Character::SetPositionAndRotation

C: `JPH_Character_SetPositionAndRotation`
*>
extern fn void Character.set_position_and_rotation(Character* self, RVec3* position, Quat* rotation, Activation activation_mode, bool lock_bodies) @cname("JPH_Character_SetPositionAndRotation");

<*
Get the position of the character.

Jolt: JPH::Character::GetPosition

C: `JPH_Character_GetPosition`
*>
extern fn void Character.get_position(Character* self, RVec3* position, bool lock_bodies) @cname("JPH_Character_GetPosition");

<*
Set the position of the character, optionally activating it.

Jolt: JPH::Character::SetPosition

C: `JPH_Character_SetPosition`
*>
extern fn void Character.set_position(Character* self, RVec3* position, Activation activation_mode, bool lock_bodies) @cname("JPH_Character_SetPosition");

<*
Get the rotation of the character.

Jolt: JPH::Character::GetRotation

C: `JPH_Character_GetRotation`
*>
extern fn void Character.get_rotation(Character* self, Quat* rotation, bool lock_bodies) @cname("JPH_Character_GetRotation");

<*
Set the rotation of the character, optionally activating it.

Jolt: JPH::Character::SetRotation

C: `JPH_Character_SetRotation`
*>
extern fn void Character.set_rotation(Character* self, Quat* rotation, Activation activation_mode, bool lock_bodies) @cname("JPH_Character_SetRotation");

<*
Position of the center of mass of the underlying rigid body.

Jolt: JPH::Character::GetCenterOfMassPosition

C: `JPH_Character_GetCenterOfMassPosition`
*>
extern fn void Character.get_center_of_mass_position(Character* self, RVec3* result, bool lock_bodies) @cname("JPH_Character_GetCenterOfMassPosition");

<*
Calculate the world transform of the character.

Jolt: JPH::Character::GetWorldTransform

C: `JPH_Character_GetWorldTransform`
*>
extern fn void Character.get_world_transform(Character* self, RMat4* result, bool lock_bodies) @cname("JPH_Character_GetWorldTransform");

<*
Get the layer of the character.

Jolt: JPH::Character::GetLayer

C: `JPH_Character_GetLayer`
*>
extern fn ObjectLayer Character.get_layer(Character* self) @cname("JPH_Character_GetLayer");

<*
Update the layer of the character.

Jolt: JPH::Character::SetLayer

C: `JPH_Character_SetLayer`
*>
extern fn void Character.set_layer(Character* self, ObjectLayer value, bool lock_bodies) @cname("JPH_Character_SetLayer");

<*
Switch the shape of the character (e.g. for stance). When inMaxPenetrationDepth is not FLT_MAX, it checks
if the new shape collides before switching shape. Returns true if the switch succeeded.

Jolt: JPH::Character::SetShape

C: `JPH_Character_SetShape`
*>
extern fn void Character.set_shape(Character* self, Shape* shape, float max_penetration_depth, bool lock_bodies) @cname("JPH_Character_SetShape");

<*
Initializes the CharacterVirtualSettings with default values.

C: `JPH_CharacterVirtualSettings_Init`
*>
extern fn void CharacterVirtualSettings.init(CharacterVirtualSettings* self) @cname("JPH_CharacterVirtualSettings_Init");

<*
Constructor
Param inSettings: The settings for the character
Param inPosition: Initial position for the character
Param inRotation: Initial rotation for the character (usually only around the up-axis)
Param inUserData: Application specific value
Param inSystem: Physics system that this character will be added to.

Jolt: JPH::CharacterVirtual::CharacterVirtual (constructor)

C: `JPH_CharacterVirtual_Create`
*>
extern fn CharacterVirtual* character_virtual_create(CharacterVirtualSettings* settings, RVec3* position, Quat* rotation, ulong user_data, PhysicsSystem* system) @cname("JPH_CharacterVirtual_Create");

<*
The ID of this character.

Jolt: JPH::CharacterVirtual::GetID

C: `JPH_CharacterVirtual_GetID`
*>
extern fn CharacterID CharacterVirtual.get_id(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetID");

<*
Set the contact listener.

Jolt: JPH::CharacterVirtual::SetListener

C: `JPH_CharacterVirtual_SetListener`
*>
extern fn void CharacterVirtual.set_listener(CharacterVirtual* self, CharacterContactListener* listener) @cname("JPH_CharacterVirtual_SetListener");

<*
Set the character vs character collision interface.

Jolt: JPH::CharacterVirtual::SetCharacterVsCharacterCollision

C: `JPH_CharacterVirtual_SetCharacterVsCharacterCollision`
*>
extern fn void CharacterVirtual.set_character_vs_character_collision(CharacterVirtual* self, CharacterVsCharacterCollision* character_vs_character_collision) @cname("JPH_CharacterVirtual_SetCharacterVsCharacterCollision");

<*
Get the linear velocity of the character (m / s).

Jolt: JPH::CharacterVirtual::GetLinearVelocity

C: `JPH_CharacterVirtual_GetLinearVelocity`
*>
extern fn void CharacterVirtual.get_linear_velocity(CharacterVirtual* self, Vec3* velocity) @cname("JPH_CharacterVirtual_GetLinearVelocity");

<*
Set the linear velocity of the character (m / s).

Jolt: JPH::CharacterVirtual::SetLinearVelocity

C: `JPH_CharacterVirtual_SetLinearVelocity`
*>
extern fn void CharacterVirtual.set_linear_velocity(CharacterVirtual* self, Vec3* velocity) @cname("JPH_CharacterVirtual_SetLinearVelocity");

<*
Get the position of the character.

Jolt: JPH::CharacterVirtual::GetPosition

C: `JPH_CharacterVirtual_GetPosition`
*>
extern fn void CharacterVirtual.get_position(CharacterVirtual* self, RVec3* position) @cname("JPH_CharacterVirtual_GetPosition");

<*
Set the position of the character.

Jolt: JPH::CharacterVirtual::SetPosition

C: `JPH_CharacterVirtual_SetPosition`
*>
extern fn void CharacterVirtual.set_position(CharacterVirtual* self, RVec3* position) @cname("JPH_CharacterVirtual_SetPosition");

<*
Get the rotation of the character.

Jolt: JPH::CharacterVirtual::GetRotation

C: `JPH_CharacterVirtual_GetRotation`
*>
extern fn void CharacterVirtual.get_rotation(CharacterVirtual* self, Quat* rotation) @cname("JPH_CharacterVirtual_GetRotation");

<*
Set the rotation of the character.

Jolt: JPH::CharacterVirtual::SetRotation

C: `JPH_CharacterVirtual_SetRotation`
*>
extern fn void CharacterVirtual.set_rotation(CharacterVirtual* self, Quat* rotation) @cname("JPH_CharacterVirtual_SetRotation");

<*
Calculate the world transform of the character.

Jolt: JPH::CharacterVirtual::GetWorldTransform

C: `JPH_CharacterVirtual_GetWorldTransform`
*>
extern fn void CharacterVirtual.get_world_transform(CharacterVirtual* self, RMat4* result) @cname("JPH_CharacterVirtual_GetWorldTransform");

<*
Calculates the transform for this character's center of mass.

Jolt: JPH::CharacterVirtual::GetCenterOfMassTransform

C: `JPH_CharacterVirtual_GetCenterOfMassTransform`
*>
extern fn void CharacterVirtual.get_center_of_mass_transform(CharacterVirtual* self, RMat4* result) @cname("JPH_CharacterVirtual_GetCenterOfMassTransform");

<*
Character mass (kg).

Jolt: JPH::CharacterVirtual::GetMass

C: `JPH_CharacterVirtual_GetMass`
*>
extern fn float CharacterVirtual.get_mass(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetMass");

<*
Sets the mass.

Jolt: JPH::CharacterVirtual::SetMass

C: `JPH_CharacterVirtual_SetMass`
*>
extern fn void CharacterVirtual.set_mass(CharacterVirtual* self, float value) @cname("JPH_CharacterVirtual_SetMass");

<*
Maximum force with which the character can push other bodies (N).

Jolt: JPH::CharacterVirtual::GetMaxStrength

C: `JPH_CharacterVirtual_GetMaxStrength`
*>
extern fn float CharacterVirtual.get_max_strength(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetMaxStrength");

<*
Sets the max strength.

Jolt: JPH::CharacterVirtual::SetMaxStrength

C: `JPH_CharacterVirtual_SetMaxStrength`
*>
extern fn void CharacterVirtual.set_max_strength(CharacterVirtual* self, float value) @cname("JPH_CharacterVirtual_SetMaxStrength");

<*
This value governs how fast a penetration will be resolved, 0 = nothing is resolved, 1 = everything in one update.

Jolt: JPH::CharacterVirtual::GetPenetrationRecoverySpeed

C: `JPH_CharacterVirtual_GetPenetrationRecoverySpeed`
*>
extern fn float CharacterVirtual.get_penetration_recovery_speed(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetPenetrationRecoverySpeed");

<*
Sets the penetration recovery speed.

Jolt: JPH::CharacterVirtual::SetPenetrationRecoverySpeed

C: `JPH_CharacterVirtual_SetPenetrationRecoverySpeed`
*>
extern fn void CharacterVirtual.set_penetration_recovery_speed(CharacterVirtual* self, float value) @cname("JPH_CharacterVirtual_SetPenetrationRecoverySpeed");

<*
Set to indicate that extra effort should be made to try to remove ghost contacts (collisions with internal edges of a mesh). This is more expensive but makes bodies move smoother over a mesh with convex edges.

Jolt: JPH::CharacterVirtual::GetEnhancedInternalEdgeRemoval

C: `JPH_CharacterVirtual_GetEnhancedInternalEdgeRemoval`
*>
extern fn bool CharacterVirtual.get_enhanced_internal_edge_removal(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetEnhancedInternalEdgeRemoval");

<*
Sets the enhanced internal edge removal.

Jolt: JPH::CharacterVirtual::SetEnhancedInternalEdgeRemoval

C: `JPH_CharacterVirtual_SetEnhancedInternalEdgeRemoval`
*>
extern fn void CharacterVirtual.set_enhanced_internal_edge_removal(CharacterVirtual* self, bool value) @cname("JPH_CharacterVirtual_SetEnhancedInternalEdgeRemoval");

<*
Character padding.

Jolt: JPH::CharacterVirtual::GetCharacterPadding

C: `JPH_CharacterVirtual_GetCharacterPadding`
*>
extern fn float CharacterVirtual.get_character_padding(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetCharacterPadding");

<*
Max num hits to collect in order to avoid excess of contact points collection.

Jolt: JPH::CharacterVirtual::GetMaxNumHits

C: `JPH_CharacterVirtual_GetMaxNumHits`
*>
extern fn uint CharacterVirtual.get_max_num_hits(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetMaxNumHits");

<*
Sets the max num hits.

Jolt: JPH::CharacterVirtual::SetMaxNumHits

C: `JPH_CharacterVirtual_SetMaxNumHits`
*>
extern fn void CharacterVirtual.set_max_num_hits(CharacterVirtual* self, uint value) @cname("JPH_CharacterVirtual_SetMaxNumHits");

<*
Cos(angle) where angle is the maximum angle between two hits contact normals that are allowed to be merged during hit reduction. Default is around 2.5 degrees. Set to -1 to turn off.

Jolt: JPH::CharacterVirtual::GetHitReductionCosMaxAngle

C: `JPH_CharacterVirtual_GetHitReductionCosMaxAngle`
*>
extern fn float CharacterVirtual.get_hit_reduction_cos_max_angle(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetHitReductionCosMaxAngle");

<*
Sets the hit reduction cos max angle.

Jolt: JPH::CharacterVirtual::SetHitReductionCosMaxAngle

C: `JPH_CharacterVirtual_SetHitReductionCosMaxAngle`
*>
extern fn void CharacterVirtual.set_hit_reduction_cos_max_angle(CharacterVirtual* self, float value) @cname("JPH_CharacterVirtual_SetHitReductionCosMaxAngle");

<*
Returns if we exceeded the maximum number of hits during the last collision check and had to discard hits based on distance.
This can be used to find areas that have too complex geometry for the character to navigate properly.
To solve you can either increase the max number of hits or simplify the geometry. Note that the character simulation will
try to do its best to select the most relevant contacts to avoid the character from getting stuck.

Jolt: JPH::CharacterVirtual::GetMaxHitsExceeded

C: `JPH_CharacterVirtual_GetMaxHitsExceeded`
*>
extern fn bool CharacterVirtual.get_max_hits_exceeded(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetMaxHitsExceeded");

<*
An extra offset applied to the shape in local space. This allows applying an extra offset to the shape in local space. Note that setting it on the fly can cause the shape to teleport into collision.

Jolt: JPH::CharacterVirtual::GetShapeOffset

C: `JPH_CharacterVirtual_GetShapeOffset`
*>
extern fn void CharacterVirtual.get_shape_offset(CharacterVirtual* self, Vec3* result) @cname("JPH_CharacterVirtual_GetShapeOffset");

<*
Sets the shape offset.

Jolt: JPH::CharacterVirtual::SetShapeOffset

C: `JPH_CharacterVirtual_SetShapeOffset`
*>
extern fn void CharacterVirtual.set_shape_offset(CharacterVirtual* self, Vec3* value) @cname("JPH_CharacterVirtual_SetShapeOffset");

<*
Access to the user data, can be used for anything by the application.

Jolt: JPH::CharacterVirtual::GetUserData

C: `JPH_CharacterVirtual_GetUserData`
*>
extern fn ulong CharacterVirtual.get_user_data(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetUserData");

<*
Sets the user data.

Jolt: JPH::CharacterVirtual::SetUserData

C: `JPH_CharacterVirtual_SetUserData`
*>
extern fn void CharacterVirtual.set_user_data(CharacterVirtual* self, ulong value) @cname("JPH_CharacterVirtual_SetUserData");

<*
Optional inner rigid body that proxies the character in the world. Can be used to update body properties.

Jolt: JPH::CharacterVirtual::GetInnerBodyID

C: `JPH_CharacterVirtual_GetInnerBodyID`
*>
extern fn BodyID CharacterVirtual.get_inner_body_id(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetInnerBodyID");

<*
This function can be called prior to calling Update() to convert a desired velocity into a velocity that won't make the character move further onto steep slopes.
This velocity can then be set on the character using SetLinearVelocity()
Param inDesiredVelocity: Velocity to clamp against steep walls
Returns: A new velocity vector that won't make the character move up steep slopes.

Jolt: JPH::CharacterVirtual::CancelVelocityTowardsSteepSlopes

C: `JPH_CharacterVirtual_CancelVelocityTowardsSteepSlopes`
*>
extern fn void CharacterVirtual.cancel_velocity_towards_steep_slopes(CharacterVirtual* self, Vec3* desired_velocity, Vec3* velocity) @cname("JPH_CharacterVirtual_CancelVelocityTowardsSteepSlopes");

<*
This function is internally called by Update, WalkStairs, StickToFloor and ExtendedUpdate and is responsible for tracking if contacts are added, persisted or removed.
If you want to do multiple operations on a character (e.g. first Update then WalkStairs), you can surround the code with a StartTrackingContactChanges and FinishTrackingContactChanges pair
to only receive a single callback per contact on the CharacterContactListener. If you don't do this then you could for example receive a contact added callback during the Update and a
contact persisted callback during WalkStairs.

Jolt: JPH::CharacterVirtual::StartTrackingContactChanges

C: `JPH_CharacterVirtual_StartTrackingContactChanges`
*>
extern fn void CharacterVirtual.start_tracking_contact_changes(CharacterVirtual* self) @cname("JPH_CharacterVirtual_StartTrackingContactChanges");

<*
This call triggers contact removal callbacks and is used in conjunction with StartTrackingContactChanges.

Jolt: JPH::CharacterVirtual::FinishTrackingContactChanges

C: `JPH_CharacterVirtual_FinishTrackingContactChanges`
*>
extern fn void CharacterVirtual.finish_tracking_contact_changes(CharacterVirtual* self) @cname("JPH_CharacterVirtual_FinishTrackingContactChanges");

<*
This is the main update function. It moves the character according to its current velocity (the character is similar to a kinematic body in the sense
that you set the velocity and the character will follow unless collision is blocking the way). Note it's your own responsibility to apply gravity to the character velocity!
Different surface materials (like ice) can be emulated by getting the ground material and adjusting the velocity and/or the max slope angle accordingly every frame.
Param inDeltaTime: Time step to simulate.
Param inGravity: Gravity vector (m/s^2). This gravity vector is only used when the character is standing on top of another object to apply downward force.
Param inBroadPhaseLayerFilter: Filter that is used to check if the character collides with something in the broadphase.
Param inObjectLayerFilter: Filter that is used to check if a character collides with a layer.
Param inBodyFilter: Filter that is used to check if a character collides with a body.
Param inShapeFilter: Filter that is used to check if a character collides with a subshape.
Param inAllocator: An allocator for temporary allocations. All memory will be freed by the time this function returns.

Jolt: JPH::CharacterVirtual::Update

C: `JPH_CharacterVirtual_Update`
*>
extern fn void CharacterVirtual.update(CharacterVirtual* self, float delta_time, ObjectLayer layer, PhysicsSystem* system, BodyFilter* body_filter, ShapeFilter* shape_filter, TempAllocator* temp_allocator) @cname("JPH_CharacterVirtual_Update");

<*
This function combines Update, StickToFloor and WalkStairs. This function serves as an example of how these functions could be combined.
Before calling, call SetLinearVelocity to update the horizontal/vertical speed of the character, typically this is:
- When on OnGround and not moving away from ground: velocity = GetGroundVelocity() + horizontal speed as input by player + optional vertical jump velocity + delta time * gravity
- Else: velocity = current vertical velocity + horizontal speed as input by player + delta time * gravity
Param inDeltaTime: Time step to simulate.
Param inGravity: Gravity vector (m/s^2). This gravity vector is only used when the character is standing on top of another object to apply downward force.
Param inSettings: A structure containing settings for the algorithm.
Param inBroadPhaseLayerFilter: Filter that is used to check if the character collides with something in the broadphase.
Param inObjectLayerFilter: Filter that is used to check if a character collides with a layer.
Param inBodyFilter: Filter that is used to check if a character collides with a body.
Param inShapeFilter: Filter that is used to check if a character collides with a subshape.
Param inAllocator: An allocator for temporary allocations. All memory will be freed by the time this function returns.

Jolt: JPH::CharacterVirtual::ExtendedUpdate

C: `JPH_CharacterVirtual_ExtendedUpdate`
*>
extern fn void CharacterVirtual.extended_update(CharacterVirtual* self, float delta_time, ExtendedUpdateSettings* settings, ObjectLayer layer, PhysicsSystem* system, BodyFilter* body_filter, ShapeFilter* shape_filter, TempAllocator* temp_allocator) @cname("JPH_CharacterVirtual_ExtendedUpdate");

<*
This function can be used after a character has teleported to determine the new contacts with the world.

Jolt: JPH::CharacterVirtual::RefreshContacts

C: `JPH_CharacterVirtual_RefreshContacts`
*>
extern fn void CharacterVirtual.refresh_contacts(CharacterVirtual* self, ObjectLayer layer, PhysicsSystem* system, BodyFilter* body_filter, ShapeFilter* shape_filter, TempAllocator* temp_allocator) @cname("JPH_CharacterVirtual_RefreshContacts");

<*
This function will return true if the character has moved into a slope that is too steep (e.g. a vertical wall).
You would call WalkStairs to attempt to step up stairs.
Param inLinearVelocity: The linear velocity that the player desired. This is used to determine if we're pushing into a step.

Jolt: JPH::CharacterVirtual::CanWalkStairs

C: `JPH_CharacterVirtual_CanWalkStairs`
*>
extern fn bool CharacterVirtual.can_walk_stairs(CharacterVirtual* self, Vec3* linear_velocity) @cname("JPH_CharacterVirtual_CanWalkStairs");

<*
When stair walking is needed, you can call the WalkStairs function to cast up, forward and down again to try to find a valid position
Param inDeltaTime: Time step to simulate.
Param inStepUp: The direction and distance to step up (this corresponds to the max step height)
Param inStepForward: The direction and distance to step forward after the step up
Param inStepForwardTest: When running at a high frequency, inStepForward can be very small and it's likely that you hit the side of the stairs on the way down. This could produce a normal that violates the max slope angle. If this happens, we test again using this distance from the up position to see if we find a valid slope.
Param inStepDownExtra: An additional translation that is added when stepping down at the end. Allows you to step further down than up. Set to zero if you don't want this. Should be in the opposite direction of up.
Param inBroadPhaseLayerFilter: Filter that is used to check if the character collides with something in the broadphase.
Param inObjectLayerFilter: Filter that is used to check if a character collides with a layer.
Param inBodyFilter: Filter that is used to check if a character collides with a body.
Param inShapeFilter: Filter that is used to check if a character collides with a subshape.
Param inAllocator: An allocator for temporary allocations. All memory will be freed by the time this function returns.
Returns: true if the stair walk was successful.

Jolt: JPH::CharacterVirtual::WalkStairs

C: `JPH_CharacterVirtual_WalkStairs`
*>
extern fn bool CharacterVirtual.walk_stairs(CharacterVirtual* self, float delta_time, Vec3* step_up, Vec3* step_forward, Vec3* step_forward_test, Vec3* step_down_extra, ObjectLayer layer, PhysicsSystem* system, BodyFilter* body_filter, ShapeFilter* shape_filter, TempAllocator* temp_allocator) @cname("JPH_CharacterVirtual_WalkStairs");

<*
This function can be used to artificially keep the character to the floor. Normally when a character is on a small step and starts moving horizontally, the character will
lose contact with the floor because the initial vertical velocity is zero while the horizontal velocity is quite high. To prevent the character from losing contact with the floor,
we do an additional collision check downwards and if we find the floor within a certain distance, we project the character onto the floor.
Param inStepDown: Max amount to project the character downwards (if no floor is found within this distance, the function will return false)
Param inBroadPhaseLayerFilter: Filter that is used to check if the character collides with something in the broadphase.
Param inObjectLayerFilter: Filter that is used to check if a character collides with a layer.
Param inBodyFilter: Filter that is used to check if a character collides with a body.
Param inShapeFilter: Filter that is used to check if a character collides with a subshape.
Param inAllocator: An allocator for temporary allocations. All memory will be freed by the time this function returns.
Returns: True if the character was successfully projected onto the floor.

Jolt: JPH::CharacterVirtual::StickToFloor

C: `JPH_CharacterVirtual_StickToFloor`
*>
extern fn bool CharacterVirtual.stick_to_floor(CharacterVirtual* self, Vec3* step_down, ObjectLayer layer, PhysicsSystem* system, BodyFilter* body_filter, ShapeFilter* shape_filter, TempAllocator* temp_allocator) @cname("JPH_CharacterVirtual_StickToFloor");

<*
Use the ground body ID to get an updated estimate of the ground velocity. This function can be used if the ground body has moved / changed velocity and you want a new estimate of the ground velocity.
It will not perform collision detection, so is less accurate than RefreshContacts but a lot faster.

Jolt: JPH::CharacterVirtual::UpdateGroundVelocity

C: `JPH_CharacterVirtual_UpdateGroundVelocity`
*>
extern fn void CharacterVirtual.update_ground_velocity(CharacterVirtual* self) @cname("JPH_CharacterVirtual_UpdateGroundVelocity");

<*
Switch the shape of the character (e.g. for stance).
Param inShape: The shape to switch to.
Param inMaxPenetrationDepth: When inMaxPenetrationDepth is not FLT_MAX, it checks if the new shape collides before switching shape. This is the max penetration we're willing to accept after the switch.
Param inBroadPhaseLayerFilter: Filter that is used to check if the character collides with something in the broadphase.
Param inObjectLayerFilter: Filter that is used to check if a character collides with a layer.
Param inBodyFilter: Filter that is used to check if a character collides with a body.
Param inShapeFilter: Filter that is used to check if a character collides with a subshape.
Param inAllocator: An allocator for temporary allocations. All memory will be freed by the time this function returns.
Returns: Returns true if the switch succeeded.

Jolt: JPH::CharacterVirtual::SetShape

C: `JPH_CharacterVirtual_SetShape`
*>
extern fn bool CharacterVirtual.set_shape(CharacterVirtual* self, Shape* shape, float max_penetration_depth, ObjectLayer layer, PhysicsSystem* system, BodyFilter* body_filter, ShapeFilter* shape_filter, TempAllocator* temp_allocator) @cname("JPH_CharacterVirtual_SetShape");

<*
Updates the shape of the inner rigid body. Should be called after a successful call to SetShape.

Jolt: JPH::CharacterVirtual::SetInnerBodyShape

C: `JPH_CharacterVirtual_SetInnerBodyShape`
*>
extern fn void CharacterVirtual.set_inner_body_shape(CharacterVirtual* self, Shape* shape) @cname("JPH_CharacterVirtual_SetInnerBodyShape");

<*
Returns the number of active contacts found by the character.

C: `JPH_CharacterVirtual_GetNumActiveContacts`
*>
extern fn uint CharacterVirtual.get_num_active_contacts(CharacterVirtual* self) @cname("JPH_CharacterVirtual_GetNumActiveContacts");

<*
Writes the active contact at the given index to result.

C: `JPH_CharacterVirtual_GetActiveContact`
*>
extern fn void CharacterVirtual.get_active_contact(CharacterVirtual* self, uint index, CharacterContact* result) @cname("JPH_CharacterVirtual_GetActiveContact");

<*
Check if the character is currently in contact with or has collided with another body in the last operation (e.g. Update or WalkStairs).

Jolt: JPH::CharacterVirtual::HasCollidedWith

C: `JPH_CharacterVirtual_HasCollidedWithBody`
*>
extern fn bool CharacterVirtual.has_collided_with_body(CharacterVirtual* self, BodyID body) @cname("JPH_CharacterVirtual_HasCollidedWithBody");

<*
Check if the character is currently in contact with or has collided with another body in the last operation (e.g. Update or WalkStairs).

Jolt: JPH::CharacterVirtual::HasCollidedWith

C: `JPH_CharacterVirtual_HasCollidedWith`
*>
extern fn bool CharacterVirtual.has_collided_with(CharacterVirtual* self, CharacterID other) @cname("JPH_CharacterVirtual_HasCollidedWith");

<*
Check if the character is currently in contact with or has collided with another body in the last operation (e.g. Update or WalkStairs).

Jolt: JPH::CharacterVirtual::HasCollidedWith

C: `JPH_CharacterVirtual_HasCollidedWithCharacter`
*>
extern fn bool CharacterVirtual.has_collided_with_character(CharacterVirtual* self, CharacterVirtual* other) @cname("JPH_CharacterVirtual_HasCollidedWithCharacter");

<*
Sets the C callback procedures used by character contact listeners.

C: `JPH_CharacterContactListener_SetProcs`
*>
extern fn void character_contact_listener_set_procs(CharacterContactListener_Procs* procs) @cname("JPH_CharacterContactListener_SetProcs");

<*
This class receives callbacks when a virtual character hits something.
Once created, register it on a CharacterVirtual by using the character's SetListener method.

C: `JPH_CharacterContactListener_Create`
*>
extern fn CharacterContactListener* character_contact_listener_create(void* user_data) @cname("JPH_CharacterContactListener_Create");

<*
Destroys the CharacterContactListener instance.

C: `JPH_CharacterContactListener_Destroy`
*>
extern fn void CharacterContactListener.destroy(CharacterContactListener* self) @cname("JPH_CharacterContactListener_Destroy");

<*
Sets the C callback procedures used by character versus character collisions.

C: `JPH_CharacterVsCharacterCollision_SetProcs`
*>
extern fn void character_vs_character_collision_set_procs(CharacterVsCharacterCollision_Procs* procs) @cname("JPH_CharacterVsCharacterCollision_SetProcs");

<*
Interface class that allows a CharacterVirtual to check collision with other CharacterVirtual instances.
Since CharacterVirtual instances are not registered anywhere, it is up to the application to test collision against relevant characters.
The characters could be stored in a tree structure to make this more efficient.

C: `JPH_CharacterVsCharacterCollision_Create`
*>
extern fn CharacterVsCharacterCollision* character_vs_character_collision_create(void* user_data) @cname("JPH_CharacterVsCharacterCollision_Create");

<*
Interface class that allows a CharacterVirtual to check collision with other CharacterVirtual instances.
Since CharacterVirtual instances are not registered anywhere, it is up to the application to test collision against relevant characters.
The characters could be stored in a tree structure to make this more efficient.

C: `JPH_CharacterVsCharacterCollision_CreateSimple`
*>
extern fn CharacterVsCharacterCollision* character_vs_character_collision_create_simple() @cname("JPH_CharacterVsCharacterCollision_CreateSimple");

<*
Add a character to the list of characters to check collision against.

Jolt: JPH::CharacterVsCharacterCollisionSimple::Add

C: `JPH_CharacterVsCharacterCollisionSimple_AddCharacter`
*>
extern fn void character_vs_character_collision_simple_add_character(CharacterVsCharacterCollision* character_vs_character, CharacterVirtual* character) @cname("JPH_CharacterVsCharacterCollisionSimple_AddCharacter");

<*
Remove a character from the list of characters to check collision against.

Jolt: JPH::CharacterVsCharacterCollisionSimple::Remove

C: `JPH_CharacterVsCharacterCollisionSimple_RemoveCharacter`
*>
extern fn void character_vs_character_collision_simple_remove_character(CharacterVsCharacterCollision* character_vs_character, CharacterVirtual* character) @cname("JPH_CharacterVsCharacterCollisionSimple_RemoveCharacter");

<*
Destroys the CharacterVsCharacterCollision instance.

C: `JPH_CharacterVsCharacterCollision_Destroy`
*>
extern fn void CharacterVsCharacterCollision.destroy(CharacterVsCharacterCollision* self) @cname("JPH_CharacterVsCharacterCollision_Destroy");
