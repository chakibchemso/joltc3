#!/usr/bin/env python3
"""Generate C3 bindings for joltc from joltc.h, using Jolt C++ headers for docs."""
import re
import sys
from pathlib import Path
from collections import defaultdict

sys.path.insert(0, str(Path(__file__).resolve().parent))
import cparse
import joltindex

ROOT = Path(__file__).resolve().parent.parent
JOLTC = ROOT / 'third_party' / 'joltc'
HEADER = JOLTC / 'include' / 'joltc.h'
CPP = JOLTC / 'src' / 'joltc.cpp'
JOLT = JOLTC / 'build' / '_deps' / 'joltphysics-src' / 'Jolt'
OUT = ROOT / 'lib' / 'joltc3.c3l' / 'src'

C3_KEYWORDS = {
    'asm', 'assert', 'bitstruct', 'break', 'case', 'catch', 'const', 'constdef', 'continue',
    'default', 'defer', 'do', 'else', 'enum', 'extern', 'false', 'fault', 'fn', 'for', 'foreach',
    'foreach_r', 'if', 'inline', 'import', 'macro', 'module', 'nextcase', 'null', 'return',
    'struct', 'switch', 'true', 'try', 'typedef', 'union', 'var', 'while',
}

BASE_MAP = {
    'uint32_t': 'uint', 'int32_t': 'int', 'uint64_t': 'ulong', 'int64_t': 'long',
    'uint16_t': 'ushort', 'int16_t': 'short', 'uint8_t': 'char', 'int8_t': 'ichar',
    'size_t': 'usz', 'ptrdiff_t': 'isz', 'uintptr_t': 'uptr', 'intptr_t': 'iptr',
    'float': 'float', 'double': 'double', 'bool': 'bool', 'char': 'char', 'int': 'int',
    'unsigned int': 'uint', 'unsigned char': 'char', 'void': 'void',
}

TYPE_MODULE_OVERRIDES = {
    'Bool': 'jolt',
    'Mat4': 'jolt::math',
    'RVec3': 'jolt::math',
    'RMat4': 'jolt::math',
    'SupportingFace': 'jolt::physics::collision::shape',
    'JobSystemThreadPoolConfig': 'jolt::core',
    'JobSystemConfig': 'jolt::core',
    'PhysicsSystemSettings': 'jolt::physics',
    'SkeletonJoint': 'jolt::skeleton',
    'SoftVertex': 'jolt::physics::soft_body',
    'SoftFace': 'jolt::physics::soft_body',
    'SoftBodyVertexAttributes': 'jolt::physics::soft_body',
    'SoftEdge': 'jolt::physics::soft_body',
    'SoftDihedralBend': 'jolt::physics::soft_body',
    'SoftVolume': 'jolt::physics::soft_body',
    'SoftInvBind': 'jolt::physics::soft_body',
    'SoftSkinWeight': 'jolt::physics::soft_body',
    'SoftSkinned': 'jolt::physics::soft_body',
    'SoftLRA': 'jolt::physics::soft_body',
    'SoftRodStretchShear': 'jolt::physics::soft_body',
    'SoftRodBendTwist': 'jolt::physics::soft_body',
    'ObjectLayer': 'jolt::physics::collision',
    'BroadPhaseLayer': 'jolt::physics::collision::broad_phase',
    'CollisionGroupID': 'jolt::physics::collision',
    'CollisionSubGroupID': 'jolt::physics::collision',
    'CharacterID': 'jolt::physics::character',
    'Color': 'jolt::core',
}

TYPE_DOC_SOURCE = {
    'Mat4': 'Mat44',
    'RVec3': 'DVec3',
    'RMat4': 'DMat44',
}

ENUM_JOLT_OVERRIDES = {
    'PhysicsUpdateError': 'EPhysicsUpdateError',
    'BodyManager_ShapeColor': 'EShapeColor',
    'DebugRenderer_CastShadow': 'ECastShadow',
    'DebugRenderer_DrawMode': 'EDrawMode',
    'Mesh_Shape_BuildQuality': 'EBuildQuality',
    'SoftBodyBendType': 'EBendType',
    'SoftBodyLRAType': 'ELRAType',
    'CollisionCollectorType': None,
    'SixDOFConstraintAxis': None,
}

ENUM_MODULE_OVERRIDES = {
    'CollisionCollectorType': 'jolt::physics::collision',
    'SixDOFConstraintAxis': 'jolt::physics::constraints',
    'BodyManager_ShapeColor': 'jolt::physics::body',
    'DebugRenderer_CastShadow': 'jolt::renderer',
    'DebugRenderer_DrawMode': 'jolt::renderer',
    'Mesh_Shape_BuildQuality': 'jolt::physics::collision::shape',
    'SoftBodyBendType': 'jolt::physics::soft_body',
    'SoftBodyLRAType': 'jolt::physics::soft_body',
}

PSEUDO_GROUPS = {
    'Math': ('jolt::math', True),
}

GROUP_MODULE_OVERRIDES = {
    'JobSystemCallback': 'jolt::core',
}

FREE_FUNCTION_MODULE_OVERRIDES = {
    'JPH_EstimateCollisionResponse': 'jolt::physics::collision',
}

CURATED_FUNCTION_DOCS = {
    'JPH_RegisterDefaultAllocator': 'Registers the default memory allocator with Jolt.',
    'JPH_CreateFactory': 'Creates the Jolt factory. Call before creating any Jolt objects.',
    'JPH_DestroyFactory': 'Destroys the Jolt factory. Call after destroying all Jolt objects.',
    'JPH_RegisterTypes': 'Registers all Jolt object types for serialization.',
    'JPH_UnregisterTypes': 'Unregisters all Jolt object types.',
    'JPH_SetTraceHandler': 'Sets the callback that receives trace messages from Jolt.',
    'JPH_SetAssertFailureHandler': 'Sets the callback invoked when a Jolt assertion fails.',
    'JPH_Math_Sin': 'Returns the sine of the given angle in radians.',
    'JPH_Math_Cos': 'Returns the cosine of the given angle in radians.',
    'JPH_JobSystem_Destroy': 'Destroys the job system.',
    'JPH_JobSystemThreadPool_Create': 'Creates a job system backed by a thread pool.',
    'JPH_JobSystemCallback_Create': 'Creates a job system that dispatches jobs through user callbacks.',
    'JPH_TempAllocator_CreateDefault': 'Creates the default temporary allocator.',
    'JPH_TempAllocatorImpl_Create': 'Creates a stack-based temporary allocator with the given size in bytes.',
    'JPH_TempAllocatorImplWithMallocFallback_Create': 'Creates a stack-based temporary allocator that falls back to malloc.',
    'JPH_TempAllocatorMalloc_Create': 'Creates a temporary allocator that uses malloc and free.',
    'JPH_TempAllocator_Destroy': 'Destroys the temporary allocator.',
    'JPH_LinearCurve_Destroy': 'Destroys the curve.',
    'JPH_ContactListener_SetProcs': 'Sets the C callback procedures used by all contact listeners.',
    'JPH_BodyActivationListener_SetProcs': 'Sets the C callback procedures used by body activation listeners.',
    'JPH_BroadPhaseLayerFilter_SetProcs': 'Sets the C callback procedures used by broad phase layer filters.',
    'JPH_ObjectLayerFilter_SetProcs': 'Sets the C callback procedures used by object layer filters.',
    'JPH_BodyFilter_SetProcs': 'Sets the C callback procedures used by body filters.',
    'JPH_ShapeFilter_SetProcs': 'Sets the C callback procedures used by shape filters.',
    'JPH_SimShapeFilter_SetProcs': 'Sets the C callback procedures used by simulation shape filters.',
    'JPH_BodyDrawFilter_SetProcs': 'Sets the C callback procedures used by body draw filters.',
    'JPH_CharacterContactListener_SetProcs': 'Sets the C callback procedures used by character contact listeners.',
    'JPH_CharacterVsCharacterCollision_SetProcs': 'Sets the C callback procedures used by character versus character collisions.',
    'JPH_DebugRenderer_SetProcs': 'Sets the C callback procedures used by debug renderers.',
    'JPH_SoftBodyContactListener_SetProcs': 'Sets the C callback procedures used by soft body contact listeners.',
    'JPH_PhysicsStepListener_SetProcs': 'Sets the C callback procedures used by physics step listeners.',
    'JPH_Quat_Add': 'Adds two quaternions component wise.',
    'JPH_Quat_Subtract': 'Subtracts two quaternions component wise.',
    'JPH_Quat_Multiply': 'Multiplies two quaternions, composing their rotations.',
    'JPH_Quat_MultiplyScalar': 'Multiplies all components of the quaternion by a scalar.',
    'JPH_Quat_DivideScalar': 'Divides all components of the quaternion by a scalar.',
    'JPH_Quat_Rotate': 'Rotates a vector by this quaternion.',
    'JPH_Vec3_Negate': 'Returns the negated vector.',
    'JPH_Vec3_Add': 'Adds two vectors component wise.',
    'JPH_Vec3_Subtract': 'Subtracts two vectors component wise.',
    'JPH_Vec3_Multiply': 'Multiplies two vectors component wise.',
    'JPH_Vec3_MultiplyScalar': 'Multiplies the vector by a scalar.',
    'JPH_Vec3_MultiplyMatrix': 'Multiplies the vector by a matrix.',
    'JPH_Vec3_Divide': 'Divides two vectors component wise.',
    'JPH_Vec3_DivideScalar': 'Divides the vector by a scalar.',
    'JPH_Mat4_Add': 'Per element addition of matrices.',
    'JPH_Mat4_Subtract': 'Per element subtraction of matrices.',
    'JPH_Mat4_Multiply': 'Multiplies two matrices.',
    'JPH_Mat4_MultiplyScalar': 'Multiplies the matrix by a scalar.',
    'JPH_Mat4_GetAxisX': 'Returns the X axis (column 0) of the matrix.',
    'JPH_Mat4_GetAxisY': 'Returns the Y axis (column 1) of the matrix.',
    'JPH_Mat4_GetAxisZ': 'Returns the Z axis (column 2) of the matrix.',
    'JPH_Mat4_GetTranslation': 'Returns the translation (column 3) of the matrix.',
    'JPH_Mat4_GetQuaternion': 'Converts the rotation part of the matrix to a quaternion.',
    'JPH_Mat4_GetRotation': 'Returns the rotation part of the matrix.',
    'JPH_DebugRenderer_SetCameraPos': 'Sets the camera position used by the debug renderer.',
    'JPH_DebugRenderer_DrawWireUnitSphere': 'Draws a wireframe unit sphere at the given transform and color.',
    'JPH_DebugRenderer_DrawUnitSphere': 'Draws a shaded unit sphere at the given transform and color.',
    'JPH_BodyLockInterface_LockRead': 'Locks the body for reading and returns its read lock.',
    'JPH_BodyLockInterface_UnlockRead': 'Releases a read lock previously acquired with LockRead.',
    'JPH_BodyLockInterface_LockWrite': 'Locks the body for writing and returns its write lock.',
    'JPH_BodyLockInterface_UnlockWrite': 'Releases a write lock previously acquired with LockWrite.',
    'JPH_BodyLockMultiRead_GetBody': 'Returns the body at the given index.',
    'JPH_BodyLockMultiWrite_GetBody': 'Returns the body at the given index.',
    'JPH_MotionProperties_GetInverseMassUnchecked': 'Returns the inverse mass without checking whether the body is dynamic.',
    'JPH_Body_GetFixedToWorldBody': 'Returns the body that represents the fixed world.',
    'JPH_Body_GetSoftBodyMotionProperties': 'Returns the soft body motion properties, or null if this is not a soft body.',
    'JPH_CharacterBase_GetCosMaxSlopeAngle': 'Returns the cosine of the maximum slope angle the character can walk up.',
    'JPH_CharacterBase_GetUp': 'Returns the character up vector.',
    'JPH_CollisionEstimationResult_FreeMembers': 'Frees the memory allocated for the contact impulse array.',
    'JPH_RayCast_GetPointOnRay': 'Returns the point at the given distance along the ray.',
    'JPH_RRayCast_GetPointOnRay': 'Returns the point at the given distance along the ray.',
    'JPH_ContactManifold_GetSubShapeID2': 'Returns the sub shape ID of the second shape in the contact manifold.',
    'JPH_ContactManifold_GetPointCount': 'Returns the number of contact points in the manifold.',
    'JPH_CollisionDispatch_CollideShapeVsShape': 'Collides two shapes and reports the results through the collector.',
    'JPH_CollisionDispatch_CastShapeVsShapeLocalSpace': 'Casts a shape against another shape in local space and reports the results through the collector.',
    'JPH_CollisionDispatch_CastShapeVsShapeWorldSpace': 'Casts a shape against another shape in world space and reports the results through the collector.',
    'JPH_LinearCurve_GetPointCount': 'Returns the number of points on the curve.',
    'JPH_LinearCurve_GetPoint': 'Returns the point at the given index.',
    'JPH_VehicleConstraint_AsPhysicsStepListener': 'Returns this constraint as a physics step listener.',
    'JPH_VehicleTransmission_SetMode': 'Sets the transmission mode.',
    'JPH_WheeledVehicleControllerSettings_AddDifferential': 'Adds a differential to the controller settings.',
    'JPH_BroadPhaseLayerInterfaceMask_ConfigureLayer': 'Configures which object layer groups are included in or excluded from the given broad phase layer.',
    'JPH_BroadPhaseLayerInterfaceTable_MapObjectToBroadPhaseLayer': 'Maps an object layer to a broad phase layer.',
    'JPH_EstimateCollisionResponse': 'Estimates the contact impulses and resulting body velocity changes for a collision.',
    'JPH_SixDOFConstraintSettings_MakeFreeAxis': 'Marks the given axis as free.',
    'JPH_SixDOFConstraintSettings_IsFreeAxis': 'Returns true if the given axis is free.',
    'JPH_SixDOFConstraintSettings_MakeFixedAxis': 'Marks the given axis as fixed.',
    'JPH_SixDOFConstraintSettings_IsFixedAxis': 'Returns true if the given axis is fixed.',
    'JPH_RagdollSettings_ResizeParts': 'Resizes the parts array to the given number of parts.',
    'JPH_SoftBodySharedSettings_AddVertex': 'Adds a vertex and returns its index.',
    'JPH_SoftBodySharedSettings_AddVertices': 'Adds multiple vertices and returns the index of the first one.',
    'JPH_SoftBodySharedSettings_RemoveVertex': 'Removes the vertex at the given index.',
    'JPH_SoftBodySharedSettings_AddFace': 'Adds a face and returns its index.',
    'JPH_SoftBodySharedSettings_AddFaces': 'Adds multiple faces and returns the index of the first one.',
    'JPH_SoftBodySharedSettings_RemoveFace': 'Removes the face at the given index.',
    'JPH_SoftBodySharedSettings_AddEdgeConstraint': 'Adds an edge constraint and returns its index.',
    'JPH_SoftBodySharedSettings_AddDihedralBendConstraint': 'Adds a dihedral bend constraint and returns its index.',
    'JPH_SoftBodySharedSettings_AddVolumeConstraint': 'Adds a volume constraint and returns its index.',
    'JPH_SoftBodySharedSettings_AddLRAConstraint': 'Adds a long range attachment constraint and returns its index.',
    'JPH_SoftBodySharedSettings_AddInvBind': 'Adds an inverse bind entry and returns its index.',
    'JPH_SoftBodySharedSettings_AddSkinnedConstraint': 'Adds a skinned constraint and returns its index.',
    'JPH_SoftBodySharedSettings_AddRodStretchShearConstraint': 'Adds a rod stretch/shear constraint and returns its index.',
    'JPH_SoftBodySharedSettings_AddRodBendTwistConstraint': 'Adds a rod bend/twist constraint and returns its index.',
    'JPH_DrawSettings_InitDefault': 'Initializes the draw settings with default values.',
    'JPH_CollideShapeResult_FreeMembers': 'Frees the face arrays allocated in a collision result.',
    'JPH_PhysicsSystem_Destroy': 'Destroys the physics system. The broad phase layer interface and layer filters are not owned by the physics system and must be destroyed separately.',
    'JPH_PhysicsSystem_GetNumConstraints': 'Returns the number of constraints in the physics system.',
    'JPH_PhysicsSystem_ActivateBodiesInAABox': 'Activates all bodies in the given axis-aligned box that match the given object layer.',
    'JPH_PhysicsSystem_GetBodyPtr': 'Returns the body with the given ID, or null if it does not exist.',
    'JPH_BodyInterface_RemoveAndDestroyBody': 'Removes the body from the physics system and destroys it.',
    'JPH_Body_GetSoftBodyVertexCount': 'Returns the number of vertices in the soft body, or 0 if this body is not a soft body.',
    'JPH_Body_GetSoftBodyVertexPosition': 'Writes the world space position of the soft body vertex at the given index. Does nothing if this body is not a soft body or the index is out of range.',
    'JPH_Body_GetSoftBodyVertexPositions': 'Copies the world space positions of the soft body vertices into outPositions and writes the total vertex count to outCount.',
    'JPH_CharacterVirtual_GetNumActiveContacts': 'Returns the number of active contacts found by the character.',
    'JPH_CharacterVirtual_GetActiveContact': 'Writes the active contact at the given index to result.',
    'JPH_HingeConstraint_SetMotorSettings': 'Sets the motor settings of the hinge constraint.',
    'JPH_SliderConstraint_SetMotorSettings': 'Sets the motor settings of the slider constraint.',
    'JPH_SkeletonPose_SetJointState': 'Sets the local space translation and rotation of the joint at the given index.',
    'JPH_SkeletonPose_SetJointMatrix': 'Sets the local space matrix of the joint at the given index.',
    'JPH_SkeletonPose_SetJointMatrices': 'Sets the local space matrices of the joints from the given array, up to the number of joints in the pose.',
    'JPH_SkeletonPose_CalculateLocalSpaceJointMatrices': 'Calculates the local space joint matrices and writes them to outMatrices.',
    'JPH_SkeletalAnimation_GetAnimatedJointCount': 'Returns the number of animated joints in the animation.',
    'JPH_SkeletalAnimation_AddAnimatedJoint': 'Adds an animated joint with the given name.',
    'JPH_SkeletalAnimation_AddKeyframe': 'Adds a translation and rotation keyframe at the given time to the animated joint at the given index.',
    'JPH_SkeletonMapper_MapReverse': 'Maps a pose from skeleton 2 model space back to skeleton 1 model space.',
    'JPH_SoftBodyMotionProperties_GetVertexCount': 'Returns the number of vertices in the soft body.',
    'JPH_SoftBodyMotionProperties_GetVertex': 'Writes the vertex at the given index and returns true if the index is valid.',
    'JPH_SoftBodyMotionProperties_GetVertexPosition': 'Writes the local space position of the vertex at the given index and returns true if the index is valid.',
    'JPH_SoftBodyMotionProperties_GetVertexVelocity': 'Writes the velocity of the vertex at the given index and returns true if the index is valid.',
    'JPH_SoftBodyMotionProperties_SetVertexVelocity': 'Sets the velocity of the vertex at the given index and returns true if the index is valid.',
    'JPH_SoftBodyMotionProperties_GetVertexInvMass': 'Writes the inverse mass of the vertex at the given index and returns true if the index is valid.',
    'JPH_SoftBodyMotionProperties_SetVertexInvMass': 'Sets the inverse mass of the vertex at the given index and returns true if the index is valid.',
    'JPH_SoftBodyMotionProperties_GetVertexPositions': 'Copies the local space vertex positions into outPositions and writes the total vertex count to outCount.',
    'JPH_SoftBodyMotionProperties_GetFaceCount': 'Returns the number of faces in the soft body.',
    'JPH_SoftBodyMotionProperties_GetFace': 'Writes the face at the given index and returns true if the index is valid.',
    'JPH_SoftBodyMotionProperties_GetRodCount': 'Returns the number of rod stretch/shear constraints in the soft body shared settings.',
    'JPH_SoftBodyManifold_GetVertexCount': 'Returns the number of vertices in the soft body manifold.',
    'JPH_SoftBodyManifold_GetVertex': 'Writes the vertex at the given index and returns true if the index is valid.',
    'JPH_SoftBodyManifold_GetLocalContactPoint': 'Writes the local space contact point for the vertex at the given index and returns true if the vertex has a contact.',
    'JPH_SoftBodyManifold_GetWorldContactPoint': 'Writes the world space contact point for the vertex at the given index and returns true if the vertex has a contact.',
    'JPH_SoftBodyManifold_GetContactNormal': 'Writes the contact normal in local space for the vertex at the given index and returns true if the vertex has a contact.',
    'JPH_SoftBodyManifold_GetWorldContactNormal': 'Writes the contact normal in world space for the vertex at the given index and returns true if the vertex has a contact.',
    'JPH_SoftBodyManifold_GetContactBodyID': 'Returns the ID of the body in contact with the vertex at the given index.',
    'JPH_SoftBodyManifold_GetSensorContactCount': 'Returns the number of sensors that are in contact with the soft body.',
    'JPH_SoftBodyManifold_GetSensorContactBodyID': 'Returns the body ID of the sensor contact at the given index.',
    'JPH_TrackedVehicleController_GetTrack': 'Returns the track for the given track side.',
    'JPH_LinearCurve_Create': 'Creates an empty linear curve.',
    'JPH_Vec3_AxisY': 'Returns a unit vector pointing along the Y axis.',
    'JPH_Vec3_AxisZ': 'Returns a unit vector pointing along the Z axis.',
    'JPH_BodyInterface_ActivateBodies': 'Activates the given bodies.',
    'JPH_BodyInterface_ActivateBodiesInAABox': 'Activates all bodies overlapping the given axis-aligned box.',
    'JPH_BodyInterface_DeactivateBody': 'Deactivates the given body.',
    'JPH_BodyInterface_DeactivateBodies': 'Deactivates the given bodies.',
    'JPH_BodyLockInterface_LockMultiRead': 'Locks multiple bodies for reading and returns read locks for them.',
    'JPH_BodyLockInterface_LockMultiWrite': 'Locks multiple bodies for writing and returns write locks for them.',
    'JPH_Body_ResetForce': 'Resets the accumulated force on this body.',
    'JPH_Body_ResetTorque': 'Resets the accumulated torque on this body.',
    'JPH_Body_ResetMotion': 'Resets the linear and angular velocity of this body.',
    'JPH_Constraint_SetupVelocityConstraint': 'Prepares the constraint for velocity solving for the given time step.',
    'JPH_Constraint_WarmStartVelocityConstraint': 'Applies warm start impulses to the constraint for the given warm start ratio.',
    'JPH_Constraint_SolveVelocityConstraint': 'Solves the velocity constraint for the given time step.',
    'JPH_Constraint_SolvePositionConstraint': 'Solves the position constraint for the given time step and Baumgarte factor.',
    'JPH_HingeConstraint_HasLimits': 'Returns true if the hinge has rotation limits enabled.',
    'JPH_SliderConstraint_HasLimits': 'Returns true if the slider has translation limits enabled.',
    'JPH_SixDOFConstraint_IsFreeAxis': 'Returns true if the given axis is free.',
    'JPH_VehicleConstraint_IsGravityOverridden': 'Returns true if the vehicle gravity is currently overridden.',
    'JPH_MotorcycleController_IsLeanSteeringLimitEnabled': 'Returns true if the lean steering limit is enabled.',
    'JPH_Skeleton_AddJoint': 'Adds a joint with the given name and returns its index.',
    'JPH_Skeleton_AddJoint2': 'Adds a joint with the given name and parent joint index and returns its index.',
    'JPH_Skeleton_AddJoint3': 'Adds a joint with the given name and parent joint name and returns its index.',
    'JPH_SkeletalAnimation_IsLooping': 'Returns true if the animation loops.',
}

FUNCTION_DOC_OVERRIDES = {
    'JPH_PhysicsSystem_Create': (
        'Creates and initializes a physics system using the supplied settings.',
        'Jolt: JPH::PhysicsSystem',
    ),
}

CURATED_DOCS = {
    'PhysicsSystemSettings': (
        'Settings used to construct a PhysicsSystem. Selects the broad phase layer interface, '
        'the object-layer pair filter and the object-vs-broadphase-layer filter, all of which must '
        'outlive the physics system.'
    ),
    'JobSystemThreadPoolConfig': 'Configuration for the thread pool job system.',
    'JobSystemConfig': 'Configuration for a callback based job system.',
    'Bool': 'Boolean type used by the joltc C API (32-bit unsigned integer).',
    'SupportingFace': 'Face that is supporting during a collision.',
    'SkeletonJoint': 'Entry in a Skeleton.',
    'SoftVertex': 'Soft body vertex reference.',
    'SoftFace': 'Soft body triangle.',
    'SoftBodyVertexAttributes': 'Attributes of a soft body vertex.',
    'SoftEdge': 'Soft body edge.',
    'SoftDihedralBend': 'Soft body dihedral bend constraint.',
    'SoftVolume': 'Soft body volume constraint.',
    'SoftInvBind': 'Inverse bind matrix for a soft body skin vertex.',
    'SoftSkinWeight': 'Skin weight for a soft body vertex.',
    'SoftSkinned': 'Skinned soft body vertex.',
    'SoftLRA': 'Long range attachment constraint for a soft body vertex.',
    'SoftRodStretchShear': 'Rod stretch/shear constraint.',
    'SoftRodBendTwist': 'Rod bend/twist constraint.',
}

CURATED_CALLBACK_DOCS = {
    'JPH_CastRayResultCallback': 'Called for each hit reported by a ray cast.',
    'JPH_RayCastBodyResultCallback': 'Called for each broad phase hit reported by a ray cast.',
    'JPH_CollideShapeBodyResultCallback': 'Called for each body whose bounds overlap the collision shape.',
    'JPH_CollidePointResultCallback': 'Called for each hit reported by a collide point query.',
    'JPH_CollideShapeResultCallback': 'Called for each hit reported by a collide shape query.',
    'JPH_CastShapeResultCallback': 'Called for each hit reported by a shape cast.',
    'JPH_CastRayCollectorCallback': 'Collector callback for ray cast hits that returns the early out fraction.',
    'JPH_RayCastBodyCollectorCallback': 'Collector callback for broad phase ray cast hits that returns the early out fraction.',
    'JPH_CollideShapeBodyCollectorCallback': 'Collector callback for overlapping body hits that returns the early out fraction.',
    'JPH_CollidePointCollectorCallback': 'Collector callback for collide point hits that returns the early out fraction.',
    'JPH_CollideShapeCollectorCallback': 'Collector callback for collide shape hits that returns the early out fraction.',
    'JPH_CastShapeCollectorCallback': 'Collector callback for shape cast hits that returns the early out fraction.',
    'JPH_TraceFunc': 'Called when Jolt emits a trace message.',
    'JPH_AssertFailureFunc': 'Called when a Jolt assertion fails. Return true to trigger a debug break.',
    'JPH_JobFunction': 'Function executed by a job.',
    'JPH_QueueJobCallback': 'Queues a single job on the callback job system.',
    'JPH_QueueJobsCallback': 'Queues multiple jobs on the callback job system.',
    'JPH_TireMaxImpulseCallback': 'Calculates the maximum longitudinal and lateral tire impulses for a wheel.',
}

CURATED_FIELD_DOCS = {
    'JobSystemThreadPoolConfig.max_jobs': 'Maximum number of jobs that can be in flight.',
    'JobSystemThreadPoolConfig.max_barriers': 'Maximum number of barriers that can exist at the same time.',
    'JobSystemThreadPoolConfig.num_threads': 'Number of worker threads to create.',
    'JobSystemConfig.queue_job': 'Callback that queues a single job.',
    'JobSystemConfig.queue_jobs': 'Callback that queues multiple jobs.',
    'JobSystemConfig.max_concurrency': 'Maximum number of jobs that can run in parallel.',
    'JobSystemConfig.max_barriers': 'Maximum number of barriers that can exist at the same time.',
    'Plane.normal': 'Normal vector of the plane.',
    'Plane.distance': 'Signed distance from the origin to the plane along its normal.',
    'AABox.max': 'Maximum corner of the bounding box.',
    'Triangle.v1': 'First vertex of the triangle.',
    'Triangle.v2': 'Second vertex of the triangle.',
    'Triangle.v3': 'Third vertex of the triangle.',
    'Triangle.material_index': 'Index of the material assigned to the triangle.',
    'IndexedTriangleNoMaterial.i1': 'Index of the first vertex.',
    'IndexedTriangleNoMaterial.i2': 'Index of the second vertex.',
    'IndexedTriangleNoMaterial.i3': 'Index of the third vertex.',
    'IndexedTriangle.i1': 'Index of the first vertex.',
    'IndexedTriangle.i2': 'Index of the second vertex.',
    'IndexedTriangle.i3': 'Index of the third vertex.',
    'IndexedTriangle.material_index': 'Index of the material assigned to the triangle.',
    'Vec3.x': 'X component of the vector.',
    'Vec3.y': 'Y component of the vector.',
    'Vec3.z': 'Z component of the vector.',
    'Vec4.x': 'X component of the vector.',
    'Vec4.y': 'Y component of the vector.',
    'Vec4.z': 'Z component of the vector.',
    'Vec4.w': 'W component of the vector.',
    'Quat.x': 'X component of the vector part of the quaternion.',
    'Quat.y': 'Y component of the vector part of the quaternion.',
    'Quat.z': 'Z component of the vector part of the quaternion.',
    'Quat.w': 'W component, the scalar part of the quaternion.',
    'Mat4.column': 'Columns of the matrix.',
    'ExtendedUpdateSettings.walk_stairs_cos_angle_forward_contact': 'Cosine of the maximum angle between the horizontal ground normal and the character forward vector at which the character will still walk up a stair.',
    'ExtendedUpdateSettings.walk_stairs_step_down_extra': 'Extra distance to step down after walking up stairs.',
    'CharacterBaseSettings.supporting_volume': 'Plane that defines the supporting volume of the character.',
    'CharacterSettings.base': 'Base settings shared by all character types.',
    'CharacterVirtualSettings.base': 'Base settings shared by all character types.',
    'CharacterContact.hash': 'Hash of the body and character identifiers used to identify the contact.',
    'CharacterContact.body_b': 'ID of the body we are colliding with, if any.',
    'CharacterContact.character_idb': 'ID of the character we are colliding with, if any.',
    'CharacterContact.sub_shape_idb': 'Sub shape ID of the body or character we are colliding with.',
    'Point.x': 'X coordinate of the point.',
    'Point.y': 'Y coordinate of the point.',
    'SubShapeIDPair.body1_id': 'Body ID of the first body.',
    'SubShapeIDPair.sub_shape_id1': 'Sub shape ID on the first body.',
    'SubShapeIDPair.body2_id': 'Body ID of the second body.',
    'SubShapeIDPair.sub_shape_id2': 'Sub shape ID on the second body.',
    'SupportingFace.count': 'Number of vertices in the supporting face.',
    'SupportingFace.vertices': 'Vertices of the supporting face.',
    'CollideShapeResult.shape1_face_count': 'Number of vertices in shape1_faces.',
    'CollideShapeResult.shape2_face_count': 'Number of vertices in shape2_faces.',
    'CollideShapeSettings.base': 'Base settings shared by collision queries.',
    'ShapeCastSettings.base': 'Base settings shared by collision queries.',
    'RayCastResult.body_id': 'Body that was hit.',
    'RayCastResult.fraction': 'Hit fraction of the ray in the range [0, 1].',
    'ShapeCastResult.contact_point_on1': 'Contact point on the surface of shape 1.',
    'ShapeCastResult.contact_point_on2': 'Contact point on the surface of shape 2.',
    'ShapeCastResult.penetration_axis': 'Direction to move shape 2 out of collision along the shortest path.',
    'ShapeCastResult.penetration_depth': 'Penetration depth needed to resolve the collision.',
    'ShapeCastResult.sub_shape_id1': 'Sub shape ID that identifies the face on shape 1.',
    'ShapeCastResult.sub_shape_id2': 'Sub shape ID that identifies the face on shape 2.',
    'ShapeCastResult.body_id2': 'Body ID to which shape 2 belongs.',
    'CollisionGroup.group_id': 'ID of the collision group.',
    'CollisionGroup.sub_group_id': 'ID of the collision sub group.',
    'CollisionEstimationResult.contact_impulse_count': 'Number of contact impulses in contact_impulses.',
    'ShapeFilter_Procs.should_collide2': 'Filter function for shape versus shape queries. Returns true if the filter passes.',
    'SpringSettings.frequency_or_stiffness': 'Spring frequency in Hz when mode is FrequencyAndDamping, or stiffness when mode is StiffnessAndDamping.',
    'FixedConstraintSettings.base': 'Base settings shared by all constraints.',
    'FixedConstraintSettings.axis_x1': 'X axis of body 1 constraint reference frame.',
    'FixedConstraintSettings.axis_y1': 'Y axis of body 1 constraint reference frame.',
    'FixedConstraintSettings.axis_x2': 'X axis of body 2 constraint reference frame.',
    'FixedConstraintSettings.axis_y2': 'Y axis of body 2 constraint reference frame.',
    'DistanceConstraintSettings.base': 'Base settings shared by all constraints.',
    'DistanceConstraintSettings.max_distance': 'Maximum distance at which the two points are kept apart. If negative, it is replaced by the distance between point1 and point2.',
    'PointConstraintSettings.base': 'Base settings shared by all constraints.',
    'HingeConstraintSettings.base': 'Base settings shared by all constraints.',
    'HingeConstraintSettings.hinge_axis1': 'Hinge axis of body 1 in its constraint reference frame.',
    'HingeConstraintSettings.normal_axis1': 'Normal axis of body 1, perpendicular to hinge_axis1.',
    'HingeConstraintSettings.hinge_axis2': 'Hinge axis of body 2 in its constraint reference frame.',
    'HingeConstraintSettings.normal_axis2': 'Normal axis of body 2, perpendicular to hinge_axis2.',
    'HingeConstraintSettings.limits_max': 'Maximum hinge angle in radians, in the range [0, pi].',
    'SliderConstraintSettings.base': 'Base settings shared by all constraints.',
    'SliderConstraintSettings.slider_axis1': 'Slider axis of body 1 in its constraint reference frame.',
    'SliderConstraintSettings.normal_axis1': 'Normal axis of body 1, perpendicular to slider_axis1.',
    'SliderConstraintSettings.slider_axis2': 'Slider axis of body 2 in its constraint reference frame.',
    'SliderConstraintSettings.normal_axis2': 'Normal axis of body 2, perpendicular to slider_axis2.',
    'SliderConstraintSettings.limits_max': 'Maximum slider position in the range [0, inf].',
    'ConeConstraintSettings.base': 'Base settings shared by all constraints.',
    'ConeConstraintSettings.twist_axis1': 'Twist axis of body 1 in its constraint reference frame.',
    'ConeConstraintSettings.twist_axis2': 'Twist axis of body 2 in its constraint reference frame.',
    'SwingTwistConstraintSettings.base': 'Base settings shared by all constraints.',
    'SwingTwistConstraintSettings.twist_axis1': 'Twist axis of body 1 in its constraint reference frame.',
    'SwingTwistConstraintSettings.plane_axis1': 'Plane axis of body 1, perpendicular to twist_axis1.',
    'SwingTwistConstraintSettings.twist_axis2': 'Twist axis of body 2 in its constraint reference frame.',
    'SwingTwistConstraintSettings.plane_axis2': 'Plane axis of body 2, perpendicular to twist_axis2.',
    'SwingTwistConstraintSettings.twist_motor_settings': 'Motor settings around the twist axis.',
    'SixDOFConstraintSettings.base': 'Base settings shared by all constraints.',
    'SixDOFConstraintSettings.axis_x1': 'X axis of body 1 constraint reference frame.',
    'SixDOFConstraintSettings.axis_y1': 'Y axis of body 1 constraint reference frame.',
    'SixDOFConstraintSettings.axis_x2': 'X axis of body 2 constraint reference frame.',
    'SixDOFConstraintSettings.axis_y2': 'Y axis of body 2 constraint reference frame.',
    'SixDOFConstraintSettings.limit_max': 'Maximum limit for each axis.',
    'GearConstraintSettings.base': 'Base settings shared by all constraints.',
    'SoftVertex.position': 'Position of the vertex.',
    'SoftVertex.velocity': 'Velocity of the vertex.',
    'SoftVertex.inv_mass': 'Inverse mass of the vertex.',
    'SoftFace.vertex1': 'Index of the first vertex of the face.',
    'SoftFace.vertex2': 'Index of the second vertex of the face.',
    'SoftFace.vertex3': 'Index of the third vertex of the face.',
    'SoftFace.material_index': 'Index of the material assigned to the face.',
    'SoftBodyVertexAttributes.compliance': 'Compliance of the normal edges attached to this vertex.',
    'SoftBodyVertexAttributes.shear_compliance': 'Compliance of the shear edges attached to this vertex.',
    'SoftBodyVertexAttributes.bend_compliance': 'Compliance of the bend edges attached to this vertex.',
    'SoftBodyVertexAttributes.lra_type': 'Type of long range attachment constraint to create.',
    'SoftBodyVertexAttributes.lra_max_distance_multiplier': 'Multiplier for the maximum distance of the long range attachment constraint.',
    'SoftEdge.vertex1': 'Index of the first vertex of the edge.',
    'SoftEdge.vertex2': 'Index of the second vertex of the edge.',
    'SoftEdge.rest_length': 'Rest length of the edge spring.',
    'SoftEdge.compliance': 'Inverse of the stiffness of the edge spring.',
    'SoftDihedralBend.vertex1': 'Index of the first vertex of the two triangles that share an edge.',
    'SoftDihedralBend.vertex2': 'Index of the second vertex of the two triangles that share an edge.',
    'SoftDihedralBend.vertex3': 'Index of the third vertex of the two triangles that share an edge.',
    'SoftDihedralBend.vertex4': 'Index of the fourth vertex of the two triangles that share an edge.',
    'SoftDihedralBend.compliance': 'Inverse of the stiffness of the bend constraint.',
    'SoftDihedralBend.initial_angle': 'Initial angle between the normals of the triangles, calculated by CalculateBendConstraintConstants.',
    'SoftVolume.vertex1': 'Index of the first vertex of the tetrahedron.',
    'SoftVolume.vertex2': 'Index of the second vertex of the tetrahedron.',
    'SoftVolume.vertex3': 'Index of the third vertex of the tetrahedron.',
    'SoftVolume.vertex4': 'Index of the fourth vertex of the tetrahedron.',
    'SoftVolume.six_rest_volume': 'Six times the rest volume of the tetrahedron, calculated by CalculateVolumeConstraintVolumes.',
    'SoftVolume.compliance': 'Inverse of the stiffness of the volume constraint.',
    'SoftInvBind.joint_index': 'Joint index to which this inverse bind matrix is attached.',
    'SoftInvBind.inv_bind': 'Inverse bind matrix that takes a vertex in its bind pose to joint local space.',
    'SoftSkinWeight.inv_bind_index': 'Index of the inverse bind matrix.',
    'SoftSkinWeight.weight': 'Weight with which this inverse bind matrix skins the vertex.',
    'SoftSkinned.vertex': 'Index of the vertex being skinned.',
    'SoftSkinned.weights': 'Skin weights for the vertex, terminated by the first weight that is zero.',
    'SoftSkinned.max_distance': 'Maximum distance the vertex can reach from the skinned vertex.',
    'SoftSkinned.back_stop_distance': 'Distance behind the skinned vertex at which the back stop activates.',
    'SoftSkinned.back_stop_radius': 'Radius of the back stop sphere.',
    'SoftSkinned.normal_info': 'Packed normal information: lowest 24 bits are the start index in the skinned constraint normals, highest 8 bits are the face count.',
    'SoftLRA.vertex1': 'Index of the first vertex of the long range attachment constraint.',
    'SoftLRA.vertex2': 'Index of the second vertex of the long range attachment constraint.',
    'SoftLRA.max_distance': 'Maximum distance of the long range attachment constraint.',
    'SoftRodStretchShear.vertex1': 'Index of the first vertex of the rod.',
    'SoftRodStretchShear.vertex2': 'Index of the second vertex of the rod.',
    'SoftRodStretchShear.length': 'Rest length of the rod.',
    'SoftRodStretchShear.inv_mass': 'Inverse mass of the rod, or 0 for a static rod.',
    'SoftRodStretchShear.compliance': 'Inverse of the stiffness of the rod.',
    'SoftRodStretchShear.bishop': 'Bishop frame of the rod in its rest pose.',
    'SoftRodBendTwist.rod1': 'Index of the first rod in the rod stretch/shear constraint list.',
    'SoftRodBendTwist.rod2': 'Index of the second rod in the rod stretch/shear constraint list.',
    'SoftRodBendTwist.compliance': 'Inverse of the stiffness of the rod bend/twist constraint.',
    'SoftRodBendTwist.omega0': 'Initial rotation between the rods, equal to rod1.bishop.Conjugated() * rod2.bishop.',
    'VehicleConstraintSettings.base': 'Base settings shared by all constraints.',
    'VehicleConstraintSettings.wheels_count': 'Number of wheels in wheels.',
    'VehicleConstraintSettings.anti_roll_bars_count': 'Number of anti-roll bars in anti_roll_bars.',
    'VehicleTrackSettings.wheels_count': 'Number of wheels in wheels.',
    'PhysicsSystemSettings.max_bodies': 'Maximum number of bodies the physics system can hold.',
    'PhysicsSystemSettings.num_body_mutexes': 'Number of body mutexes; use 0 to auto-detect.',
    'PhysicsSystemSettings.max_body_pairs': 'Maximum number of body pairs that can be processed.',
    'PhysicsSystemSettings.max_contact_constraints': 'Maximum number of contact constraints that can be created.',
    'PhysicsSystemSettings._padding': 'Reserved padding for alignment. Do not use.',
    'SkeletonJoint.parent_joint_index': 'Index of the parent joint, or -1 if this joint has no parent.',
}


def snake(name):
    s = re.sub(r'([A-Z]+)([A-Z][a-z])', r'\1_\2', name)
    s = re.sub(r'([a-z0-9])([A-Z])', r'\1_\2', s)
    s = re.sub(r'[^A-Za-z0-9_]', '_', s)
    return s.lower()


def pascal(name):
    return ''.join(p[:1].upper() + p[1:] for p in re.split(r'[_\s]+', name) if p)


def ident(name):
    return name + '_' if name in C3_KEYWORDS else name


def strip_jph(name):
    return name[4:] if name.startswith('JPH_') else name


def cleanup_doc(text):
    if not text:
        return ''
    out = []
    for line in text.splitlines():
        s = line.rstrip()
        t = s.strip()
        if t.startswith('@param'):
            parts = t.split(None, 2)
            if len(parts) >= 2:
                s = 'Param ' + parts[1] + (': ' + parts[2] if len(parts) > 2 else '')
        elif t.startswith('@tparam'):
            parts = t.split(None, 2)
            if len(parts) >= 2:
                s = 'Template param ' + parts[1] + (': ' + parts[2] if len(parts) > 2 else '')
        elif t.startswith('@return'):
            s = 'Returns:' + t[len('@return'):]
        elif t.startswith('@note'):
            s = 'Note:' + t[len('@note'):]
        elif t.startswith('@deprecated'):
            s = 'Deprecated:' + t[len('@deprecated'):]
        elif t.startswith('@'):
            m = re.match(r'@(\w+)\s*(.*)$', t)
            if m:
                label = m.group(1).capitalize()
                label = {'See': 'See', 'Note': 'Note', 'Warning': 'Warning', 'returns': 'Returns'}.get(label, label)
                rest = m.group(2)
                rest = rest.replace('JPH::', '').replace('::', '.')
                s = label + (': ' + rest if rest else '')
        s = s.replace('@see ', 'See ').replace('@note ', 'Note ').replace('@return ', 'Returns ')
        out.append(s.replace('*>', '* >'))
    text = '\n'.join(out).strip()
    text = re.sub(r'\n{3,}', '\n\n', text)
    return text


def emit_doc(lines, doc, indent=''):
    doc = cleanup_doc(doc)
    if not doc:
        return
    lines.append(indent + '<*')
    for l in doc.splitlines():
        lines.append((indent + l).rstrip())
    lines.append(indent + '*>')


# ---------------------------------------------------------------- cpp mapping

CALL_PATTERNS = [
    re.compile(r'As(\w+)\s*\([^;{}]*?\)\s*->\s*(\w+)\s*\('),
    re.compile(r'As(\w+)\s*\([^;{}]*?\)\s*\.\s*(\w+)\s*\('),
    re.compile(r'new\s+JPH::(\w+)\s*\('),
    re.compile(r'JPH::(\w+)::(\w+)\s*\('),
    re.compile(r'JPH::(\w+)\s*\('),
]


def parse_cpp_defs(path):
    text = path.read_text(encoding='utf-8', errors='replace')
    text = re.sub(r'//[^\n]*', '', text)
    text = re.sub(r'/\*.*?\*/', '', text, flags=re.S)
    result = {}
    for m in re.finditer(r'(?m)^(?:[A-Za-z_][\w:<>]*[\s\*]+)+?(JPH_\w+)\s*\(', text):
        name = m.group(1)
        start = m.start(1)
        # find opening paren of signature
        p = text.index('(', start)
        depth = 0
        i = p
        while i < len(text):
            if text[i] == '(':
                depth += 1
            elif text[i] == ')':
                depth -= 1
                if depth == 0:
                    break
            i += 1
        j = i + 1
        while j < len(text) and text[j].isspace():
            j += 1
        if j >= len(text) or text[j] != '{':
            continue
        depth = 0
        k = j
        while k < len(text):
            if text[k] == '{':
                depth += 1
            elif text[k] == '}':
                depth -= 1
                if depth == 0:
                    break
            k += 1
        result[name] = text[j:k + 1]
    return result


def pick_doc(doc_list, param_count):
    if not doc_list:
        return None
    if len(doc_list) == 1:
        return doc_list[0]
    return min(doc_list, key=lambda m: (abs((m.param_count or 0) - param_count), (m.param_count or 0) < param_count))


def find_primary_mapping(body, group, jolt_classes):
    candidates = []
    for idx, pat in enumerate(CALL_PATTERNS):
        for m in pat.finditer(body):
            if pat is CALL_PATTERNS[0] or pat is CALL_PATTERNS[1]:
                candidates.append((m.start(), 'method', m.group(1), m.group(2)))
            elif pat is CALL_PATTERNS[2]:
                candidates.append((m.start(), 'ctor', m.group(1), None))
            elif pat is CALL_PATTERNS[3]:
                candidates.append((m.start(), 'static', m.group(1), m.group(2)))
            else:
                candidates.append((m.start(), 'free', m.group(1), None))
    candidates.sort(key=lambda c: c[0])
    # prefer receiver class matching the c group name
    for c in candidates:
        if c[2] == group and c[1] in ('method', 'ctor', 'static'):
            return c
    for c in candidates:
        if c[1] in ('method', 'ctor', 'static') and c[2] in jolt_classes:
            return c
    if candidates:
        return candidates[0]
    return None


# ---------------------------------------------------------------- main build

def main():
    model = cparse.parse_header(str(HEADER))
    jolt_classes, jolt_enums = joltindex.build_index(str(JOLT))
    cpp_defs = parse_cpp_defs(CPP)

    structs = model['structs']
    enums = model['enums']
    aliases = model['aliases']
    callbacks = model['callbacks']
    functions = model['functions']

    # enum env for array dims
    enum_env = {}
    for en in enums.values():
        for it in en.items:
            enum_env[it.name] = it.value
    enum_env['JPH_MAX_PHYSICS_JOBS'] = 2048

    def eval_int(expr):
        return cparse.parse_int_expr(expr, enum_env)

    # ------------------------------------------------------------ names
    cb_info = {}
    for c_name, cb in callbacks.items():
        cb_info[c_name] = strip_jph(c_name)

    def c3_type(tokens, refmods=None):
        clean = [t for t in tokens if t not in ('const', 'JPH_API_CALL', 'volatile')]
        stars = clean.count('*')
        base_tokens = [t for t in clean if t != '*']
        base = ' '.join(base_tokens)
        if base in BASE_MAP:
            b = BASE_MAP[base]
            mod = None
        elif base in cb_info:
            b = cb_info[base]
            mod = 'jolt'
            if refmods is not None:
                refmods.add(mod)
            return b if stars <= 1 else b + '*' * (stars - 1)
        elif base.startswith('JPH_'):
            b = strip_jph(base)
            mod = type_module.get(b)
        else:
            b = base
            mod = type_module.get(b)
        if refmods is not None and mod:
            refmods.add(mod)
        return b + '*' * stars

    # type names known for grouping
    c_type_names = [strip_jph(k) for k in list(structs) + list(enums) + list(aliases)]
    known_groups = set(c_type_names) | set(jolt_classes)

    # determine struct/enum/alias/callback modules
    type_module = {}

    def module_of_jolt(name):
        src = TYPE_DOC_SOURCE.get(name, name)
        cls = jolt_classes.get(src)
        if cls:
            return cls.module_path
        en = jolt_enums.get(src)
        if en:
            return en.module_path
        return None

    for c_name in list(structs) + list(enums) + list(aliases):
        short = strip_jph(c_name)
        mod = TYPE_MODULE_OVERRIDES.get(short)
        if not mod:
            mod = module_of_jolt(short)
        if not mod and short.endswith('_Procs'):
            base = short[:-6]
            mod = type_module.get(base)
            if not mod:
                mod = module_of_jolt(base)
        if not mod:
            mod = 'jolt'
        type_module[short] = mod
    for c_name in callbacks:
        type_module[strip_jph(c_name)] = 'jolt'

    # enums: jolt lookup
    enum_jolt = {}
    for c_name, en in enums.items():
        short = strip_jph(c_name)
        jn = ENUM_JOLT_OVERRIDES.get(short)
        if jn is None and short not in ENUM_JOLT_OVERRIDES:
            if short in jolt_enums:
                jn = short
            elif ('E' + short) in jolt_enums:
                jn = 'E' + short
            else:
                cands = [e for e in jolt_enums if e.endswith(short)]
                jn = cands[0] if len(cands) == 1 else None
        enum_jolt[short] = jn
        if short in ENUM_MODULE_OVERRIDES:
            type_module[short] = ENUM_MODULE_OVERRIDES[short]
        elif jn and jn in jolt_enums:
            newmod = jolt_enums[jn].module_path
            # keep override module if the c name is a nested enum (heuristic)
            if short not in ENUM_MODULE_OVERRIDES:
                type_module[short] = newmod

    # enum member naming
    enum_items = {}
    for c_name, en in enums.items():
        short = strip_jph(c_name)
        names = []
        used = {}
        for it in en.items:
            raw = it.name
            pre1 = '_JPH_' + short + '_'
            pre2 = 'JPH_' + short + '_'
            if raw.startswith(pre1):
                rest = raw[len(pre1):]
            elif raw.startswith(pre2):
                rest = raw[len(pre2):]
            elif raw.startswith('_JPH_'):
                rest = raw[len('_JPH_'):]
                # strip enum name prefix e.g. _JPH_X_Count -> Count
                for pref in (short + '_',):
                    if rest.startswith(pref):
                        rest = rest[len(pref):]
            elif raw.startswith('JPH_'):
                rest = raw[4:]
            else:
                rest = raw.lstrip('_')
            nm = snake(rest).upper()
            if nm in used:
                used[nm] += 1
                nm = nm + '_' + str(used[nm])
            else:
                used[nm] = 1
            names.append((nm, it.value, raw, rest))
        enum_items[short] = names

    # callbacks naming / param parsing
    cb_params = {}
    for c_name, cb in callbacks.items():
        params = []
        for p in cb.params:
            params.append((c3_type(p.ctype_tokens), ident(snake(p.name))))
        cb_params[c_name] = (c3_type(cb.ret_tokens), params)

    # ------------------------------------------------------------ constants
    constants = []
    for c_name, value in model['raw_constants']:
        v = value.strip()
        name = strip_jph(c_name)
        val = v
        if val.startswith('(') and val.endswith(')'):
            val = val[1:-1].strip()
        kind = 'int'
        m = re.match(r'^~0[Uu]?$', val)
        if m:
            val = '0xFFFFFFFFu'
        elif re.search(r'[fF]$', val) and re.search(r'[.eE]', val):
            kind = 'float'
        elif val.startswith('0x') or val.startswith('0X'):
            kind = 'uint'
        constants.append((name, val, kind))

    # ------------------------------------------------------------ functions
    func_infos = []
    used_method_names = defaultdict(set)
    used_free_names = defaultdict(set)
    diagnostics = {'unattached_group': [], 'dup_method': [], 'free_root': []}

    for fn in functions:
        c_rest = fn.name[4:]
        toks = c_rest.split('_')
        group = None
        group_len = 0
        for k in range(len(toks) - 1, 0, -1):
            cand = '_'.join(toks[:k])
            if cand in known_groups:
                group = cand
                group_len = k
                break
        if group is None and len(toks) > 1 and (toks[0] in known_groups or toks[0] in PSEUDO_GROUPS or toks[0] in GROUP_MODULE_OVERRIDES):
            group = toks[0]
            group_len = 1
        rest_tokens = toks[group_len:] if group else toks
        recv_short = None
        if fn.params:
            base = [t for t in fn.params[0].ctype_tokens if t not in ('const', 'JPH_API_CALL')]
            while base and base[-1] == '*':
                base.pop()
            if base:
                recv_short = strip_jph(base[-1]) if base[-1].startswith('JPH_') else base[-1]

        is_method = False
        if group and fn.params and recv_short == group:
            is_method = True

        info = {'fn': fn, 'group': group, 'is_method': is_method, 'recv': recv_short}
        if is_method:
            mname = snake('_'.join(rest_tokens))
            if mname in used_method_names[group]:
                diagnostics['dup_method'].append((fn.name, group, mname))
                mname = mname + '_'
            used_method_names[group].add(mname)
            info['c3_name'] = mname
            info['module'] = type_module.get(group, 'jolt')
            info['display'] = f'{group}.{mname}'
        else:
            mod = None
            if group in PSEUDO_GROUPS:
                mod, strip_group = PSEUDO_GROUPS[group]
                fname = snake('_'.join(rest_tokens)) if strip_group else snake(c_rest)
            elif group in GROUP_MODULE_OVERRIDES:
                mod = GROUP_MODULE_OVERRIDES[group]
                fname = snake(c_rest)
            else:
                fname = snake(c_rest)
                if group:
                    mod = type_module.get(group) or module_of_jolt(group)
            mod = FREE_FUNCTION_MODULE_OVERRIDES.get(fn.name, mod)
            if not mod:
                mod = 'jolt'
            info['c3_name'] = fname
            info['module'] = mod
            info['display'] = fname
            if group and group in c_type_names and recv_short != group:
                diagnostics['unattached_group'].append((fn.name, group, recv_short))
            if mod == 'jolt':
                diagnostics['free_root'].append(fn.name)
            if (mod, fname) in used_free_names[mod]:
                diagnostics['dup_method'].append((fn.name, mod, fname))
            used_free_names[mod].add((mod, fname))
        func_infos.append(info)

    # ------------------------------------------------------------ docs from cpp
    fn_doc = {}
    fn_origin = {}
    for info in func_infos:
        fn = info['fn']
        body = cpp_defs.get(fn.name)
        mapping = find_primary_mapping(body, info['group'], jolt_classes) if body else None
        cls_hint = TYPE_DOC_SOURCE.get(info['group'], info['group']) if info['group'] else None
        cls_name = cls_hint if cls_hint in jolt_classes else None
        kind_hint = member_hint = None
        if mapping:
            _, kind_hint, mapped_cls, member_hint = mapping
            if cls_name is None and kind_hint in ('method', 'ctor', 'static') and mapped_cls in jolt_classes:
                cls_name = mapped_cls
        jc = jolt_classes.get(cls_name) if cls_name else None
        arg_count = len(fn.params) - (1 if info['is_method'] else 0)
        suffix_base = re.sub(r'\d+$', '', snake(fn.method))
        doc = None
        origin = None
        if mapping and mapping[1] in ('method', 'ctor', 'static') and mapping[2] in jolt_classes:
            if mapping[1] == 'ctor':
                origin = f'Jolt: JPH::{mapping[2]}::{mapping[2]} (constructor)'
            else:
                origin = f'Jolt: JPH::{mapping[2]}::{mapping[3]}'

        def member_doc(key, count):
            lst = jc.members.get(key.lower())
            return pick_doc(lst, count) if lst else None

        if jc is not None and body:
            for cname in re.findall(r'JPH::' + re.escape(cls_name) + r'::(\w+)\s*\(', body):
                d = member_doc(cname, arg_count)
                if d:
                    doc = d.docs
                    origin = f'Jolt: JPH::{cls_name}::{d.name}'
                    break
            if not doc:
                best = None
                for cname in re.findall(r'(?:\.|->)\s*([A-Za-z_]\w*)\s*\(', body):
                    key = cname.lower()
                    if key not in jc.members:
                        continue
                    if key == suffix_base:
                        best = cname
                        break
                    if best is None and key not in ('begin', 'end', 'size', 'data', 'empty', 'push_back'):
                        best = cname
                if best:
                    d = member_doc(best, arg_count)
                    if d:
                        doc = d.docs
                        origin = f'Jolt: JPH::{cls_name}::{d.name}'
            if not doc and suffix_base == 'create':
                ctors = jc.members.get(cls_name.lower())
                if ctors:
                    d = pick_doc(ctors, arg_count)
                    if d:
                        doc = d.docs
                        origin = f'Jolt: JPH::{cls_name}::{cls_name} (constructor)'
            if not doc and mapping and kind_hint in ('method', 'static') and member_hint:
                d = member_doc(member_hint, arg_count)
                if d:
                    doc = d.docs
                    origin = f'Jolt: JPH::{mapping[2]}::{d.name}'
            if not doc and re.match(r'^(Get|Set)[A-Z]', fn.method):
                base = fn.method[3:]
                for cand in ('m' + base, base, 'in' + base, 'out' + base):
                    if cand in jc.fields:
                        doc = jc.fields[cand]
                        origin = f'Jolt: JPH::{cls_name}::{cand} (field)'
                        break
        if not doc and jc is not None and jc.docs:
            if (not info['is_method'] and re.search(r'Create|Construct', fn.name)) or fn.method.startswith('SetProcs'):
                doc = jc.docs
        if not doc and info['is_method'] and info['c3_name'] == 'destroy':
            doc = f'Destroys the {info["group"]} instance.'
        if fn.name in FUNCTION_DOC_OVERRIDES:
            doc, origin = FUNCTION_DOC_OVERRIDES[fn.name]
        if fn.name in CURATED_FUNCTION_DOCS:
            doc = CURATED_FUNCTION_DOCS[fn.name]
            origin = None
        if not doc and info['is_method']:
            if fn.method == 'Init':
                doc = f'Initializes the {info["group"]} with default values.'
            elif fn.method == 'CreateShape':
                doc = 'Creates the shape described by these settings.'
            elif re.match(r'^(Get|Set)[A-Z]', fn.method):
                verb, rest = fn.method[:3], fn.method[3:]
                words = snake(re.sub(r'\d+$', '', rest)).replace('_', ' ')
                doc = f'{verb}s the {words}.'
        if doc:
            doc = doc.rstrip()
            if not doc.endswith('.'):
                doc += '.'
            fn_doc[fn.name] = doc
        if origin:
            fn_origin[fn.name] = origin

    # ------------------------------------------------------------ emit
    module_decls = defaultdict(list)      # module -> list of (refs, text lines) chunks
    module_imports = defaultdict(set)

    def add_decl(module, refs, lines):
        module_imports[module].update(r for r in refs if r)
        module_decls[module].append(lines)

    # root callbacks
    for c_name in callbacks:
        short = strip_jph(c_name)
        ret, params = cb_params[c_name]
        refs = set()
        c3_type(callbacks[c_name].ret_tokens, refs)
        for p in callbacks[c_name].params:
            c3_type(p.ctype_tokens, refs)
        pstr = ', '.join(f'{t} {n}' for t, n in params)
        lines = []
        doc = CURATED_CALLBACK_DOCS.get(short, '')
        if doc:
            doc = f'{doc}\n\nC: `{c_name}`'
        else:
            doc = f'Callback type (C: `{c_name}`).'
        emit_doc(lines, doc)
        lines.append(f'alias {short} = fn {ret}({pstr});' if pstr else f'alias {short} = fn {ret}();')
        add_decl('jolt', refs - {'jolt'}, lines)

    # constants
    for name, val, kind in constants:
        lines = []
        doc_map = {
            'DEFAULT_COLLISION_TOLERANCE': 'Default collision tolerance.',
            'DEFAULT_PENETRATION_TOLERANCE': 'Default penetration tolerance.',
            'DEFAULT_CONVEX_RADIUS': 'Default convex radius.',
            'CAPSULE_PROJECTION_SLOP': 'Slop used when projecting capsules.',
            'MAX_PHYSICS_JOBS': 'Maximum number of physics jobs.',
            'MAX_PHYSICS_BARRIERS': 'Maximum number of physics barriers.',
            'INVALID_COLLISION_GROUP_ID': 'Invalid collision group id.',
            'INVALID_COLLISION_SUBGROUP_ID': 'Invalid collision subgroup id.',
            'M_PI': 'Pi constant.',
        }
        emit_doc(lines, doc_map.get(name, ''))
        lines.append(f'const {name} = {val};')
        add_decl('jolt', set(), lines)

    # aliases (including handle aliases)
    for c_name, al in aliases.items():
        short = strip_jph(c_name)
        refs = set()
        t = c3_type(al.ctype_tokens, refs)
        mod = type_module[short]
        lines = []
        doc = CURATED_DOCS.get(short, '')
        if not doc:
            src = c3_type(al.ctype_tokens)
            doc = f'Alias for `{src}` (C: `{c_name}`).'
        emit_doc(lines, doc)
        lines.append(f'alias {short} = {t};')
        add_decl(mod, refs, lines)

    # opaque handles
    for c_name, st in structs.items():
        if not st.opaque:
            continue
        short = strip_jph(c_name)
        mod = type_module[short]
        lines = []
        doc = CURATED_DOCS.get(short, '')
        src = TYPE_DOC_SOURCE.get(short, short)
        if not doc:
            jc = jolt_classes.get(src)
            if jc:
                doc = jc.docs
        emit_doc(lines, doc or f'Opaque handle (C: `{c_name}`).')
        lines.append(f'typedef {short} = void;')
        add_decl(mod, set(), lines)

    # structs with bodies
    for c_name, st in structs.items():
        if st.opaque:
            continue
        short = strip_jph(c_name)
        mod = type_module[short]
        refs = set()
        lines = []
        doc = CURATED_DOCS.get(short, '')
        src_class = None
        procs_class = None
        if short.endswith('_Procs'):
            procs_class = jolt_classes.get(short[:-6])
            if not doc and procs_class:
                doc = procs_class.docs
            if not doc:
                doc = f'Callback procedure table for {short[:-6]} (C: `{c_name}`).'
        else:
            src = TYPE_DOC_SOURCE.get(short, short)
            src_class = jolt_classes.get(src)
            if not doc and src_class:
                doc = src_class.docs
        struct_doc = doc or f'Value struct (C: `{c_name}`).'
        lines.append(f'struct {short}')
        lines.append('{')
        jolt_fields = {}
        if src_class:
            for k, v in src_class.fields.items():
                key = k[1:] if k.startswith('m') and len(k) > 1 and k[1].isupper() else k
                jolt_fields[snake(key)] = v
        field_alias_blocks = []
        for f in st.fields:
            fname = ident(snake(f.name))
            fdoc = CURATED_FIELD_DOCS.get(f'{short}.{snake(f.name)}') or jolt_fields.get(snake(f.name), '')
            if f.fn_ret is not None:
                if procs_class:
                    lst = procs_class.members.get(snake(f.name).replace('_', ''))
                    if lst:
                        fdoc = pick_doc(lst, len(f.fn_params)).docs
                alias_name = f'{short}{pascal(snake(f.name))}Fn'
                ret = c3_type(f.fn_ret, refs)
                params = []
                for p in f.fn_params:
                    params.append((c3_type(p.ctype_tokens, refs), ident(snake(p.name))))
                pstr = ', '.join(f'{t} {n}' for t, n in params)
                alias_lines = []
                emit_doc(alias_lines, f'Callback function type for the {fname} procedure of {short} (C: `{c_name}.{f.name}`).')
                alias_lines.append(f'alias {alias_name} = fn {ret}({pstr});' if pstr else f'alias {alias_name} = fn {ret}();')
                field_alias_blocks.append(alias_lines)
                if fdoc:
                    emit_doc(lines, fdoc, '\t')
                lines.append(f'\t{alias_name} {fname};')
            else:
                t = c3_type(f.ctype_tokens, refs)
                arr = ''
                if f.array:
                    arr = '[' + str(eval_int(f.array)) + ']'
                if fdoc:
                    emit_doc(lines, fdoc, '\t')
                lines.append(f'\t{t}{arr} {fname};')
        lines.append('}')
        all_lines = []
        for block in field_alias_blocks:
            all_lines.extend(block)
        emit_doc(all_lines, struct_doc)
        all_lines.extend(lines)
        add_decl(mod, refs, all_lines)

    # enums as constsets
    for c_name, en in enums.items():
        short = strip_jph(c_name)
        mod = type_module[short]
        jn = enum_jolt.get(short)
        je = jolt_enums.get(jn) if jn else None
        lines = []
        doc = ''
        if je and je.docs:
            doc = je.docs
        if short in CURATED_DOCS:
            doc = CURATED_DOCS[short]
        doc = doc or f'C enum (C: `{c_name}`).'
        if jn:
            doc = doc + f'\n\nJolt: JPH::{jn}'
        emit_doc(lines, doc)
        lines.append(f'constset {short} : int')
        lines.append('{')
        for nm, val, raw, rest in enum_items[short]:
            mdoc = ''
            if je:
                for cand in (raw.lower(), rest.lower(), snake(rest).lower()):
                    if cand in je.members:
                        mdoc = je.members[cand]
                        break
            if mdoc:
                for dl in cleanup_doc(mdoc).splitlines():
                    lines.append(f'\t// {dl}')
            lines.append(f'\t{nm} = {val},')
        lines.append('}')
        add_decl(mod, set(), lines)

    # functions
    for info in func_infos:
        fn = info['fn']
        mod = info['module']
        refs = set()
        ret = c3_type(fn.ret_tokens, refs)
        param_strs = []
        start = 0
        if info['is_method']:
            recv_t = c3_type(fn.params[0].ctype_tokens, refs)
            param_strs.append(f'{recv_t} self')
            start = 1
        for p in fn.params[start:]:
            t = c3_type(p.ctype_tokens, refs)
            n = ident(snake(p.name))
            if n == 'self' and info['is_method']:
                n = 'self_'
            if p.array:
                param_strs.append(f'{t}* {n}')
            else:
                param_strs.append(f'{t} {n}')
        lines = []
        doc = fn_doc.get(fn.name, '')
        origin = fn_origin.get(fn.name)
        full_doc = doc
        if origin:
            full_doc = (doc + '\n\n' if doc else '') + origin
        if not full_doc:
            full_doc = f'C: `{fn.name}`'
        else:
            full_doc = full_doc + f'\n\nC: `{fn.name}`'
        emit_doc(lines, full_doc)
        if info['is_method']:
            head = f"extern fn {ret} {info['group']}.{info['c3_name']}({', '.join(param_strs)}) @cname(\"{fn.name}\");"
        else:
            head = f"extern fn {ret} {info['c3_name']}({', '.join(param_strs)}) @cname(\"{fn.name}\");"
        lines.append(head)
        add_decl(mod, refs, lines)

    # ------------------------------------------------------------ write files
    if OUT.exists():
        for p in OUT.rglob('*.c3'):
            p.unlink()
    OUT.mkdir(parents=True, exist_ok=True)

    def mod_is_implicit(a, b):
        # is module a implicitly visible from module b?
        if a == b:
            return True
        if a == 'jolt' or b == 'jolt':
            return True
        if a.startswith(b + '::') or b.startswith(a + '::'):
            return True
        return False

    def file_for(mod):
        rest = mod[len('jolt'):]
        if not rest:
            return OUT / 'jolt.c3'
        parts = rest[2:].split('::')
        return OUT.joinpath(*parts[:-1]) / (parts[-1] + '.c3')

    files_written = 0
    for mod, chunks in module_decls.items():
        imports = sorted(m for m in module_imports[mod] if not mod_is_implicit(m, mod))
        lines = [f'module {mod};', '']
        for imp in imports:
            lines.append(f'import {imp};')
        if imports:
            lines.append('')
        for chunk in chunks:
            lines.extend(chunk)
            lines.append('')
        path = file_for(mod)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text('\n'.join(lines).rstrip() + '\n', encoding='utf-8')
        files_written += 1

    print(f'generated {files_written} files, {len(func_infos)} functions, {len(structs)} structs, {len(enums)} enums, {len(callbacks)} callbacks')
    print('modules:', len(module_decls), sorted(module_decls)[:12], '...')
    print('doc coverage: functions', sum(1 for i in func_infos if i['fn'].name in fn_doc), '/', len(func_infos))
    print('cpp defs parsed:', len(cpp_defs))
    print('diagnostics:')
    print('  unattached group:', len(diagnostics['unattached_group']))
    for x in diagnostics['unattached_group'][:40]:
        print('   ', x)
    print('  duplicate names:', len(diagnostics['dup_method']))
    for x in diagnostics['dup_method'][:20]:
        print('   ', x)
    print('  free funcs in root:', len(diagnostics['free_root']), diagnostics['free_root'][:40])


if __name__ == '__main__':
    main()
