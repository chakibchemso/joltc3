module jolt::physics::ragdoll;

import jolt::math;
import jolt::physics::body;
import jolt::physics::collision;
import jolt::physics::collision::shape;
import jolt::physics::constraints;
import jolt::skeleton;

<*
Contains the structure of a ragdoll
*>
typedef RagdollSettings = void;

<*
Runtime ragdoll information
*>
typedef Ragdoll = void;

<*
Contains the structure of a ragdoll.

Jolt: JPH::RagdollSettings::RagdollSettings (constructor)

C: `JPH_RagdollSettings_Create`
*>
extern fn RagdollSettings* ragdoll_settings_create() @cname("JPH_RagdollSettings_Create");

<*
Destroys the RagdollSettings instance.

Jolt: JPH::RagdollSettings::Release

C: `JPH_RagdollSettings_Destroy`
*>
extern fn void RagdollSettings.destroy(RagdollSettings* self) @cname("JPH_RagdollSettings_Destroy");

<*
Access to the skeleton of this ragdoll.

Jolt: JPH::RagdollSettings::GetSkeleton

C: `JPH_RagdollSettings_GetSkeleton`
*>
extern fn Skeleton* RagdollSettings.get_skeleton(RagdollSettings* self) @cname("JPH_RagdollSettings_GetSkeleton");

<*
The skeleton for this ragdoll.

Jolt: JPH::RagdollSettings::mSkeleton (field)

C: `JPH_RagdollSettings_SetSkeleton`
*>
extern fn void RagdollSettings.set_skeleton(RagdollSettings* self, Skeleton* skeleton) @cname("JPH_RagdollSettings_SetSkeleton");

<*
Stabilize the constraints of the ragdoll
Returns: True on success, false on failure.

Jolt: JPH::RagdollSettings::Stabilize

C: `JPH_RagdollSettings_Stabilize`
*>
extern fn bool RagdollSettings.stabilize(RagdollSettings* self) @cname("JPH_RagdollSettings_Stabilize");

<*
After the ragdoll has been fully configured, call this function to automatically create and add a GroupFilterTable collision filter to all bodies
and configure them so that parent and children don't collide.

This will:
- Create a GroupFilterTable and assign it to all of the bodies in a ragdoll.
- Each body in your ragdoll will get a SubGroupID that is equal to the joint index in the Skeleton that it is attached to.
- Loop over all joints in the Skeleton and call GroupFilterTable::DisableCollision(joint index, parent joint index).
- When a pose is provided through inJointMatrices the function will detect collisions between joints
(they must be separated by more than inMinSeparationDistance to be treated as not colliding) and automatically disable collisions.

When you create an instance using Ragdoll::CreateRagdoll pass in a unique GroupID for each ragdoll (e.g. a simple counter), note that this number
should be unique throughout the PhysicsSystem, so if you have different types of ragdolls they should not share the same GroupID.

Jolt: JPH::RagdollSettings::DisableParentChildCollisions

C: `JPH_RagdollSettings_DisableParentChildCollisions`
*>
extern fn void RagdollSettings.disable_parent_child_collisions(RagdollSettings* self, Mat4* joint_matrices, float min_separation_distance) @cname("JPH_RagdollSettings_DisableParentChildCollisions");

<*
Calculate the map needed for GetBodyIndexToConstraintIndex().

Jolt: JPH::RagdollSettings::CalculateBodyIndexToConstraintIndex

C: `JPH_RagdollSettings_CalculateBodyIndexToConstraintIndex`
*>
extern fn void RagdollSettings.calculate_body_index_to_constraint_index(RagdollSettings* self) @cname("JPH_RagdollSettings_CalculateBodyIndexToConstraintIndex");

<*
Map a single body index to a constraint index.

Jolt: JPH::RagdollSettings::GetConstraintIndexForBodyIndex

C: `JPH_RagdollSettings_GetConstraintIndexForBodyIndex`
*>
extern fn int RagdollSettings.get_constraint_index_for_body_index(RagdollSettings* self, int body_index) @cname("JPH_RagdollSettings_GetConstraintIndexForBodyIndex");

<*
Calculate the map needed for GetConstraintIndexToBodyIdxPair().

Jolt: JPH::RagdollSettings::CalculateConstraintIndexToBodyIdxPair

C: `JPH_RagdollSettings_CalculateConstraintIndexToBodyIdxPair`
*>
extern fn void RagdollSettings.calculate_constraint_index_to_body_idx_pair(RagdollSettings* self) @cname("JPH_RagdollSettings_CalculateConstraintIndexToBodyIdxPair");

<*
Resizes the parts array to the given number of parts.

C: `JPH_RagdollSettings_ResizeParts`
*>
extern fn void RagdollSettings.resize_parts(RagdollSettings* self, int count) @cname("JPH_RagdollSettings_ResizeParts");

<*
Gets the part count.

C: `JPH_RagdollSettings_GetPartCount`
*>
extern fn int RagdollSettings.get_part_count(RagdollSettings* self) @cname("JPH_RagdollSettings_GetPartCount");

<*
Sets the part shape.

C: `JPH_RagdollSettings_SetPartShape`
*>
extern fn void RagdollSettings.set_part_shape(RagdollSettings* self, int part_index, Shape* shape) @cname("JPH_RagdollSettings_SetPartShape");

<*
Sets the part position.

C: `JPH_RagdollSettings_SetPartPosition`
*>
extern fn void RagdollSettings.set_part_position(RagdollSettings* self, int part_index, RVec3* position) @cname("JPH_RagdollSettings_SetPartPosition");

<*
Sets the part rotation.

C: `JPH_RagdollSettings_SetPartRotation`
*>
extern fn void RagdollSettings.set_part_rotation(RagdollSettings* self, int part_index, Quat* rotation) @cname("JPH_RagdollSettings_SetPartRotation");

<*
Sets the part motion type.

C: `JPH_RagdollSettings_SetPartMotionType`
*>
extern fn void RagdollSettings.set_part_motion_type(RagdollSettings* self, int part_index, MotionType motion_type) @cname("JPH_RagdollSettings_SetPartMotionType");

<*
Sets the part object layer.

C: `JPH_RagdollSettings_SetPartObjectLayer`
*>
extern fn void RagdollSettings.set_part_object_layer(RagdollSettings* self, int part_index, ObjectLayer layer) @cname("JPH_RagdollSettings_SetPartObjectLayer");

<*
Sets the part mass properties.

C: `JPH_RagdollSettings_SetPartMassProperties`
*>
extern fn void RagdollSettings.set_part_mass_properties(RagdollSettings* self, int part_index, float mass) @cname("JPH_RagdollSettings_SetPartMassProperties");

<*
Sets the part to parent.

C: `JPH_RagdollSettings_SetPartToParent`
*>
extern fn void RagdollSettings.set_part_to_parent(RagdollSettings* self, int part_index, SwingTwistConstraintSettings* constraint_settings) @cname("JPH_RagdollSettings_SetPartToParent");

<*
Create ragdoll instance from these settings
Returns: Newly created ragdoll or null when out of bodies.

Jolt: JPH::RagdollSettings::CreateRagdoll

C: `JPH_RagdollSettings_CreateRagdoll`
*>
extern fn Ragdoll* RagdollSettings.create_ragdoll(RagdollSettings* self, PhysicsSystem* system, CollisionGroupID collision_group, ulong user_data) @cname("JPH_RagdollSettings_CreateRagdoll");

<*
Destroys the Ragdoll instance.

Jolt: JPH::Ragdoll::Release

C: `JPH_Ragdoll_Destroy`
*>
extern fn void Ragdoll.destroy(Ragdoll* self) @cname("JPH_Ragdoll_Destroy");

<*
Add bodies and constraints to the system and optionally activate the bodies.

Jolt: JPH::Ragdoll::AddToPhysicsSystem

C: `JPH_Ragdoll_AddToPhysicsSystem`
*>
extern fn void Ragdoll.add_to_physics_system(Ragdoll* self, Activation activation_mode, bool lock_bodies) @cname("JPH_Ragdoll_AddToPhysicsSystem");

<*
Remove bodies and constraints from the system.

Jolt: JPH::Ragdoll::RemoveFromPhysicsSystem

C: `JPH_Ragdoll_RemoveFromPhysicsSystem`
*>
extern fn void Ragdoll.remove_from_physics_system(Ragdoll* self, bool lock_bodies) @cname("JPH_Ragdoll_RemoveFromPhysicsSystem");

<*
Wake up all bodies in the ragdoll.

Jolt: JPH::Ragdoll::Activate

C: `JPH_Ragdoll_Activate`
*>
extern fn void Ragdoll.activate(Ragdoll* self, bool lock_bodies) @cname("JPH_Ragdoll_Activate");

<*
Check if one or more of the bodies in the ragdoll are active.
Note that this involves locking the bodies (if inLockBodies is true) and looping over them. An alternative and possibly faster
way could be to install a BodyActivationListener and count the number of active bodies of a ragdoll as they're activated / deactivated
(basically check if the body that activates / deactivates is in GetBodyIDs() and increment / decrement a counter).

Jolt: JPH::Ragdoll::IsActive

C: `JPH_Ragdoll_IsActive`
*>
extern fn bool Ragdoll.is_active(Ragdoll* self, bool lock_bodies) @cname("JPH_Ragdoll_IsActive");

<*
This function calls ResetWarmStart on all constraints. It can be used after calling SetPose to reset previous frames impulses. See: Constraint::ResetWarmStart.

Jolt: JPH::Ragdoll::ResetWarmStart

C: `JPH_Ragdoll_ResetWarmStart`
*>
extern fn void Ragdoll.reset_warm_start(Ragdoll* self) @cname("JPH_Ragdoll_ResetWarmStart");

<*
Set the ragdoll to a pose (calls BodyInterface::SetPositionAndRotation to instantly move the ragdoll).

Jolt: JPH::Ragdoll::SetPose

C: `JPH_Ragdoll_SetPose`
*>
extern fn void Ragdoll.set_pose(Ragdoll* self, SkeletonPose* pose, bool lock_bodies) @cname("JPH_Ragdoll_SetPose");

<*
Lower level version of SetPose that directly takes the world space joint matrices.

Jolt: JPH::Ragdoll::SetPose

C: `JPH_Ragdoll_SetPose2`
*>
extern fn void Ragdoll.set_pose2(Ragdoll* self, RVec3* root_offset, Mat4* joint_matrices, bool lock_bodies) @cname("JPH_Ragdoll_SetPose2");

<*
Get the ragdoll pose (uses the world transform of the bodies to calculate the pose).

Jolt: JPH::Ragdoll::GetPose

C: `JPH_Ragdoll_GetPose`
*>
extern fn void Ragdoll.get_pose(Ragdoll* self, SkeletonPose* out_pose, bool lock_bodies) @cname("JPH_Ragdoll_GetPose");

<*
Lower level version of GetPose that directly returns the world space joint matrices.

Jolt: JPH::Ragdoll::GetPose

C: `JPH_Ragdoll_GetPose2`
*>
extern fn void Ragdoll.get_pose2(Ragdoll* self, RVec3* out_root_offset, Mat4* out_joint_matrices, bool lock_bodies) @cname("JPH_Ragdoll_GetPose2");

<*
Drive the ragdoll to a specific pose by activating the motors on each constraint.

Jolt: JPH::Ragdoll::DriveToPoseUsingMotors

C: `JPH_Ragdoll_DriveToPoseUsingMotors`
*>
extern fn void Ragdoll.drive_to_pose_using_motors(Ragdoll* self, SkeletonPose* pose) @cname("JPH_Ragdoll_DriveToPoseUsingMotors");

<*
Drive the ragdoll to a specific pose by setting velocities on each of the bodies so that it will reach inPose in inDeltaTime.

Jolt: JPH::Ragdoll::DriveToPoseUsingKinematics

C: `JPH_Ragdoll_DriveToPoseUsingKinematics`
*>
extern fn void Ragdoll.drive_to_pose_using_kinematics(Ragdoll* self, SkeletonPose* pose, float delta_time, bool lock_bodies) @cname("JPH_Ragdoll_DriveToPoseUsingKinematics");

<*
Get number of bodies in the ragdoll.

Jolt: JPH::Ragdoll::GetBodyCount

C: `JPH_Ragdoll_GetBodyCount`
*>
extern fn int Ragdoll.get_body_count(Ragdoll* self) @cname("JPH_Ragdoll_GetBodyCount");

<*
Access a body ID.

Jolt: JPH::Ragdoll::GetBodyID

C: `JPH_Ragdoll_GetBodyID`
*>
extern fn BodyID Ragdoll.get_body_id(Ragdoll* self, int body_index) @cname("JPH_Ragdoll_GetBodyID");

<*
Get number of constraints in the ragdoll.

Jolt: JPH::Ragdoll::GetConstraintCount

C: `JPH_Ragdoll_GetConstraintCount`
*>
extern fn int Ragdoll.get_constraint_count(Ragdoll* self) @cname("JPH_Ragdoll_GetConstraintCount");

<*
Access a constraint by index.

Jolt: JPH::Ragdoll::GetConstraint

C: `JPH_Ragdoll_GetConstraint`
*>
extern fn TwoBodyConstraint* Ragdoll.get_constraint(Ragdoll* self, int constraint_index) @cname("JPH_Ragdoll_GetConstraint");

<*
Get the position and orientation of the root of the ragdoll.

Jolt: JPH::Ragdoll::GetRootTransform

C: `JPH_Ragdoll_GetRootTransform`
*>
extern fn void Ragdoll.get_root_transform(Ragdoll* self, RVec3* out_position, Quat* out_rotation, bool lock_bodies) @cname("JPH_Ragdoll_GetRootTransform");

<*
Get the settings object that created this ragdoll.

Jolt: JPH::Ragdoll::GetRagdollSettings

C: `JPH_Ragdoll_GetRagdollSettings`
*>
extern fn RagdollSettings* Ragdoll.get_ragdoll_settings(Ragdoll* self) @cname("JPH_Ragdoll_GetRagdollSettings");
