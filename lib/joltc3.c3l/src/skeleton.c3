module jolt::skeleton;

import jolt::math;

<*
Resource that contains the joint hierarchy for a skeleton
*>
typedef Skeleton = void;

<*
Instance of a skeleton, contains the pose the current skeleton is in
*>
typedef SkeletonPose = void;

<*
Resource for a skinned animation
*>
typedef SkeletalAnimation = void;

<*
Class that is able to map a low detail (ragdoll) skeleton to a high detail (animation) skeleton and vice versa
*>
typedef SkeletonMapper = void;

<*
Entry in a Skeleton.
*>
struct SkeletonJoint
{
	char* name;
	char* parent_name;
	<*
	Index of the parent joint, or -1 if this joint has no parent.
	*>
	int parent_joint_index;
}

<*
Resource that contains the joint hierarchy for a skeleton.

Jolt: JPH::Skeleton::Skeleton (constructor)

C: `JPH_Skeleton_Create`
*>
extern fn Skeleton* skeleton_create() @cname("JPH_Skeleton_Create");

<*
Destroys the Skeleton instance.

Jolt: JPH::Skeleton::Release

C: `JPH_Skeleton_Destroy`
*>
extern fn void Skeleton.destroy(Skeleton* self) @cname("JPH_Skeleton_Destroy");

<*
Adds a joint with the given name and returns its index.

C: `JPH_Skeleton_AddJoint`
*>
extern fn uint Skeleton.add_joint(Skeleton* self, char* name) @cname("JPH_Skeleton_AddJoint");

<*
Adds a joint with the given name and parent joint index and returns its index.

C: `JPH_Skeleton_AddJoint2`
*>
extern fn uint Skeleton.add_joint2(Skeleton* self, char* name, int parent_index) @cname("JPH_Skeleton_AddJoint2");

<*
Adds a joint with the given name and parent joint name and returns its index.

C: `JPH_Skeleton_AddJoint3`
*>
extern fn uint Skeleton.add_joint3(Skeleton* self, char* name, char* parent_name) @cname("JPH_Skeleton_AddJoint3");

<*
Gets the joint count.

Jolt: JPH::Skeleton::GetJointCount

C: `JPH_Skeleton_GetJointCount`
*>
extern fn int Skeleton.get_joint_count(Skeleton* self) @cname("JPH_Skeleton_GetJointCount");

<*
Gets the joint.

Jolt: JPH::Skeleton::GetJoint

C: `JPH_Skeleton_GetJoint`
*>
extern fn void Skeleton.get_joint(Skeleton* self, int index, SkeletonJoint* joint) @cname("JPH_Skeleton_GetJoint");

<*
Find joint by name.

Jolt: JPH::Skeleton::GetJointIndex

C: `JPH_Skeleton_GetJointIndex`
*>
extern fn int Skeleton.get_joint_index(Skeleton* self, char* name) @cname("JPH_Skeleton_GetJointIndex");

<*
Fill in parent joint indices based on name.

Jolt: JPH::Skeleton::CalculateParentJointIndices

C: `JPH_Skeleton_CalculateParentJointIndices`
*>
extern fn void Skeleton.calculate_parent_joint_indices(Skeleton* self) @cname("JPH_Skeleton_CalculateParentJointIndices");

<*
Many of the algorithms that use the Skeleton class require that parent joints are in the mJoints array before their children.
This function returns true if this is the case, false if not.

Jolt: JPH::Skeleton::AreJointsCorrectlyOrdered

C: `JPH_Skeleton_AreJointsCorrectlyOrdered`
*>
extern fn bool Skeleton.are_joints_correctly_ordered(Skeleton* self) @cname("JPH_Skeleton_AreJointsCorrectlyOrdered");

<*
Instance of a skeleton, contains the pose the current skeleton is in.

Jolt: JPH::SkeletonPose::SkeletonPose (constructor)

C: `JPH_SkeletonPose_Create`
*>
extern fn SkeletonPose* skeleton_pose_create() @cname("JPH_SkeletonPose_Create");

<*
Destroys the SkeletonPose instance.

C: `JPH_SkeletonPose_Destroy`
*>
extern fn void SkeletonPose.destroy(SkeletonPose* self) @cname("JPH_SkeletonPose_Destroy");

<*
Name: Skeleton
@{.

Jolt: JPH::SkeletonPose::SetSkeleton

C: `JPH_SkeletonPose_SetSkeleton`
*>
extern fn void SkeletonPose.set_skeleton(SkeletonPose* self, Skeleton* skeleton) @cname("JPH_SkeletonPose_SetSkeleton");

<*
Skeleton definition.

Jolt: JPH::SkeletonPose::mSkeleton (field)

C: `JPH_SkeletonPose_GetSkeleton`
*>
extern fn Skeleton* SkeletonPose.get_skeleton(SkeletonPose* self) @cname("JPH_SkeletonPose_GetSkeleton");

<*
Extra offset applied to the root (and therefore also to all of its children).

Jolt: JPH::SkeletonPose::SetRootOffset

C: `JPH_SkeletonPose_SetRootOffset`
*>
extern fn void SkeletonPose.set_root_offset(SkeletonPose* self, RVec3* offset) @cname("JPH_SkeletonPose_SetRootOffset");

<*
Gets the root offset.

Jolt: JPH::SkeletonPose::GetRootOffset

C: `JPH_SkeletonPose_GetRootOffset`
*>
extern fn void SkeletonPose.get_root_offset(SkeletonPose* self, RVec3* result) @cname("JPH_SkeletonPose_GetRootOffset");

<*
Name: Properties of the joints
@{.

Jolt: JPH::SkeletonPose::GetJointCount

C: `JPH_SkeletonPose_GetJointCount`
*>
extern fn int SkeletonPose.get_joint_count(SkeletonPose* self) @cname("JPH_SkeletonPose_GetJointCount");

<*
Gets the joint state.

Jolt: JPH::SkeletonPose::GetJoint

C: `JPH_SkeletonPose_GetJointState`
*>
extern fn void SkeletonPose.get_joint_state(SkeletonPose* self, int index, Vec3* out_translation, Quat* out_rotation) @cname("JPH_SkeletonPose_GetJointState");

<*
Sets the local space translation and rotation of the joint at the given index.

C: `JPH_SkeletonPose_SetJointState`
*>
extern fn void SkeletonPose.set_joint_state(SkeletonPose* self, int index, Vec3* translation, Quat* rotation) @cname("JPH_SkeletonPose_SetJointState");

<*
Gets the joint matrix.

Jolt: JPH::SkeletonPose::GetJointMatrix

C: `JPH_SkeletonPose_GetJointMatrix`
*>
extern fn void SkeletonPose.get_joint_matrix(SkeletonPose* self, int index, Mat4* result) @cname("JPH_SkeletonPose_GetJointMatrix");

<*
Sets the local space matrix of the joint at the given index.

C: `JPH_SkeletonPose_SetJointMatrix`
*>
extern fn void SkeletonPose.set_joint_matrix(SkeletonPose* self, int index, Mat4* matrix) @cname("JPH_SkeletonPose_SetJointMatrix");

<*
Name: Joint matrices
@{.

Jolt: JPH::SkeletonPose::GetJointMatrices

C: `JPH_SkeletonPose_GetJointMatrices`
*>
extern fn void SkeletonPose.get_joint_matrices(SkeletonPose* self, Mat4* out_matrices, int count) @cname("JPH_SkeletonPose_GetJointMatrices");

<*
Sets the local space matrices of the joints from the given array, up to the number of joints in the pose.

C: `JPH_SkeletonPose_SetJointMatrices`
*>
extern fn void SkeletonPose.set_joint_matrices(SkeletonPose* self, Mat4* matrices, int count) @cname("JPH_SkeletonPose_SetJointMatrices");

<*
Convert the joint states to joint matrices.

Jolt: JPH::SkeletonPose::CalculateJointMatrices

C: `JPH_SkeletonPose_CalculateJointMatrices`
*>
extern fn void SkeletonPose.calculate_joint_matrices(SkeletonPose* self) @cname("JPH_SkeletonPose_CalculateJointMatrices");

<*
Convert joint matrices to joint states.

Jolt: JPH::SkeletonPose::CalculateJointStates

C: `JPH_SkeletonPose_CalculateJointStates`
*>
extern fn void SkeletonPose.calculate_joint_states(SkeletonPose* self) @cname("JPH_SkeletonPose_CalculateJointStates");

<*
Calculates the local space joint matrices and writes them to outMatrices.

C: `JPH_SkeletonPose_CalculateLocalSpaceJointMatrices`
*>
extern fn void SkeletonPose.calculate_local_space_joint_matrices(SkeletonPose* self, Mat4* out_matrices) @cname("JPH_SkeletonPose_CalculateLocalSpaceJointMatrices");

<*
Resource for a skinned animation.

Jolt: JPH::SkeletalAnimation::SkeletalAnimation (constructor)

C: `JPH_SkeletalAnimation_Create`
*>
extern fn SkeletalAnimation* skeletal_animation_create() @cname("JPH_SkeletalAnimation_Create");

<*
Destroys the SkeletalAnimation instance.

Jolt: JPH::SkeletalAnimation::Release

C: `JPH_SkeletalAnimation_Destroy`
*>
extern fn void SkeletalAnimation.destroy(SkeletalAnimation* self) @cname("JPH_SkeletalAnimation_Destroy");

<*
Get the length (in seconds) of this animation.

Jolt: JPH::SkeletalAnimation::GetDuration

C: `JPH_SkeletalAnimation_GetDuration`
*>
extern fn float SkeletalAnimation.get_duration(SkeletalAnimation* self) @cname("JPH_SkeletalAnimation_GetDuration");

<*
Returns true if the animation loops.

C: `JPH_SkeletalAnimation_IsLooping`
*>
extern fn bool SkeletalAnimation.is_looping(SkeletalAnimation* self) @cname("JPH_SkeletalAnimation_IsLooping");

<*
If the animation is looping or not. If an animation is looping, the animation will continue playing after completion.

Jolt: JPH::SkeletalAnimation::SetIsLooping

C: `JPH_SkeletalAnimation_SetIsLooping`
*>
extern fn void SkeletalAnimation.set_is_looping(SkeletalAnimation* self, bool looping) @cname("JPH_SkeletalAnimation_SetIsLooping");

<*
Scale the size of all joints by inScale.

Jolt: JPH::SkeletalAnimation::ScaleJoints

C: `JPH_SkeletalAnimation_ScaleJoints`
*>
extern fn void SkeletalAnimation.scale_joints(SkeletalAnimation* self, float scale) @cname("JPH_SkeletalAnimation_ScaleJoints");

<*
Get the (interpolated) joint transforms at time inTime.

Jolt: JPH::SkeletalAnimation::Sample

C: `JPH_SkeletalAnimation_Sample`
*>
extern fn void SkeletalAnimation.sample(SkeletalAnimation* self, float time, SkeletonPose* pose) @cname("JPH_SkeletalAnimation_Sample");

<*
Returns the number of animated joints in the animation.

C: `JPH_SkeletalAnimation_GetAnimatedJointCount`
*>
extern fn int SkeletalAnimation.get_animated_joint_count(SkeletalAnimation* self) @cname("JPH_SkeletalAnimation_GetAnimatedJointCount");

<*
Adds an animated joint with the given name.

C: `JPH_SkeletalAnimation_AddAnimatedJoint`
*>
extern fn void SkeletalAnimation.add_animated_joint(SkeletalAnimation* self, char* joint_name) @cname("JPH_SkeletalAnimation_AddAnimatedJoint");

<*
Adds a translation and rotation keyframe at the given time to the animated joint at the given index.

C: `JPH_SkeletalAnimation_AddKeyframe`
*>
extern fn void SkeletalAnimation.add_keyframe(SkeletalAnimation* self, int joint_index, float time, Vec3* translation, Quat* rotation) @cname("JPH_SkeletalAnimation_AddKeyframe");

<*
Class that is able to map a low detail (ragdoll) skeleton to a high detail (animation) skeleton and vice versa.

Jolt: JPH::SkeletonMapper::SkeletonMapper (constructor)

C: `JPH_SkeletonMapper_Create`
*>
extern fn SkeletonMapper* skeleton_mapper_create() @cname("JPH_SkeletonMapper_Create");

<*
Destroys the SkeletonMapper instance.

Jolt: JPH::SkeletonMapper::Release

C: `JPH_SkeletonMapper_Destroy`
*>
extern fn void SkeletonMapper.destroy(SkeletonMapper* self) @cname("JPH_SkeletonMapper_Destroy");

<*
Initialize the skeleton mapper. Skeleton 1 should be the (low detail) ragdoll skeleton and skeleton 2 the (high detail) animation skeleton.
We assume that each joint in skeleton 1 can be mapped to a joint in skeleton 2 (if not mapping from animation skeleton to ragdoll skeleton will be undefined).
Skeleton 2 should have the same hierarchy as skeleton 1 but can contain extra joints between those in skeleton 1 and it can have extra joints at the root and leaves of the skeleton.
Param inSkeleton1: Source skeleton to map from.
Param inNeutralPose1: Neutral pose of the source skeleton (model space)
Param inSkeleton2: Target skeleton to map to.
Param inNeutralPose2: Neutral pose of the target skeleton (model space), inNeutralPose1 and inNeutralPose2 must match as closely as possible, preferably the position of the mappable joints should be identical.
Param inCanMapJoint: Function that checks if joints in skeleton 1 and skeleton 2 are equal.

Jolt: JPH::SkeletonMapper::Initialize

C: `JPH_SkeletonMapper_Initialize`
*>
extern fn void SkeletonMapper.initialize(SkeletonMapper* self, Skeleton* skeleton1, Mat4* neutral_pose1, Skeleton* skeleton2, Mat4* neutral_pose2) @cname("JPH_SkeletonMapper_Initialize");

<*
After Initialize(), this can be called to lock the translation of all joints in skeleton 2 below the first mapped joint to those of the neutral pose.
Because constraints are never 100% rigid, there's always a little bit of stretch in the ragdoll when the ragdoll is under stress.
Locking the translations of the pose will remove the visual stretch from the ragdoll but will introduce a difference between the
physical simulation and the visual representation.
Param inSkeleton2: Target skeleton to map to.
Param inNeutralPose2: Neutral pose to take reference translations from.

Jolt: JPH::SkeletonMapper::LockAllTranslations

C: `JPH_SkeletonMapper_LockAllTranslations`
*>
extern fn void SkeletonMapper.lock_all_translations(SkeletonMapper* self, Skeleton* skeleton2, Mat4* neutral_pose2) @cname("JPH_SkeletonMapper_LockAllTranslations");

<*
This can be called so lock the translation of a specified set of joints in skeleton 2.
Because constraints are never 100% rigid, there's always a little bit of stretch in the ragdoll when the ragdoll is under stress.
Locking the translations of the pose will remove the visual stretch from the ragdoll but will introduce a difference between the
physical simulation and the visual representation.
Param inSkeleton2: Target skeleton to map to.
Param inLockedTranslations: An array of bools the size of inSkeleton2->GetJointCount(), for each joint indicating if the joint is locked.
Param inNeutralPose2: Neutral pose to take reference translations from.

Jolt: JPH::SkeletonMapper::LockTranslations

C: `JPH_SkeletonMapper_LockTranslations`
*>
extern fn void SkeletonMapper.lock_translations(SkeletonMapper* self, Skeleton* skeleton2, bool* locked_translations, Mat4* neutral_pose2) @cname("JPH_SkeletonMapper_LockTranslations");

<*
Map a pose. Joints that were directly mappable will be copied in model space from pose 1 to pose 2. Any joints that are only present in skeleton 2
will get their model space transform calculated through the local space transforms of pose 2. Joints that are part of a joint chain between two
mapped joints will be reoriented towards the next joint in skeleton 1. This means that it is possible for unmapped joints to have some animation,
but very extreme animation poses will show artifacts.
Param inPose1ModelSpace: Pose on skeleton 1 in model space
Param inPose2LocalSpace: Pose on skeleton 2 in local space (used for the joints that cannot be mapped)
Param outPose2ModelSpace: Model space pose on skeleton 2 (the output of the mapping).

Jolt: JPH::SkeletonMapper::Map

C: `JPH_SkeletonMapper_Map`
*>
extern fn void SkeletonMapper.map(SkeletonMapper* self, Mat4* pose1_model_space, Mat4* pose2_local_space, Mat4* out_pose2_model_space) @cname("JPH_SkeletonMapper_Map");

<*
Maps a pose from skeleton 2 model space back to skeleton 1 model space.

C: `JPH_SkeletonMapper_MapReverse`
*>
extern fn void SkeletonMapper.map_reverse(SkeletonMapper* self, Mat4* pose2_model_space, Mat4* out_pose1_model_space) @cname("JPH_SkeletonMapper_MapReverse");

<*
Search through the directly mapped joints (mMappings) and find inJoint1Idx, returns the corresponding Joint2Idx or -1 if not found.

Jolt: JPH::SkeletonMapper::GetMappedJointIdx

C: `JPH_SkeletonMapper_GetMappedJointIndex`
*>
extern fn int SkeletonMapper.get_mapped_joint_index(SkeletonMapper* self, int joint1_index) @cname("JPH_SkeletonMapper_GetMappedJointIndex");

<*
Search through the locked translations (mLockedTranslations) and find if joint inJoint2Idx is locked.

Jolt: JPH::SkeletonMapper::IsJointTranslationLocked

C: `JPH_SkeletonMapper_IsJointTranslationLocked`
*>
extern fn bool SkeletonMapper.is_joint_translation_locked(SkeletonMapper* self, int joint2_index) @cname("JPH_SkeletonMapper_IsJointTranslationLocked");
