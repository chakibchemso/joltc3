module jolt::physics::soft_body;

import jolt::core;
import jolt::geometry;
import jolt::math;
import jolt::physics::body;
import jolt::physics::collision;

<*
This class contains the information needed to create a soft body object
Note: Soft bodies are still in development and come with several caveats. Read the Architecture and API documentation for more information!
*>
typedef SoftBodyCreationSettings = void;

<*
This class defines the setup of all particles and their constraints.
It is used during the simulation and can be shared between multiple soft bodies.
*>
typedef SoftBodySharedSettings = void;

<*
This class contains the runtime information of a soft body.
*>
typedef SoftBodyMotionProperties = void;

<*
A listener class that receives collision contact events for soft bodies against rigid bodies.
It can be registered with the PhysicsSystem.
*>
typedef SoftBodyContactListener = void;

<*
An interface to query which vertices of a soft body are colliding with other bodies
*>
typedef SoftBodyManifold = void;

<*
Soft body vertex reference.
*>
struct SoftVertex
{
	<*
	Position of the vertex.
	*>
	Vec3 position;
	<*
	Velocity of the vertex.
	*>
	Vec3 velocity;
	<*
	Inverse mass of the vertex.
	*>
	float inv_mass;
}

<*
Soft body triangle.
*>
struct SoftFace
{
	<*
	Index of the first vertex of the face.
	*>
	uint vertex1;
	<*
	Index of the second vertex of the face.
	*>
	uint vertex2;
	<*
	Index of the third vertex of the face.
	*>
	uint vertex3;
	<*
	Index of the material assigned to the face.
	*>
	uint material_index;
}

<*
Attributes of a soft body vertex.
*>
struct SoftBodyVertexAttributes
{
	<*
	Compliance of the normal edges attached to this vertex.
	*>
	float compliance;
	<*
	Compliance of the shear edges attached to this vertex.
	*>
	float shear_compliance;
	<*
	Compliance of the bend edges attached to this vertex.
	*>
	float bend_compliance;
	<*
	Type of long range attachment constraint to create.
	*>
	SoftBodyLRAType lra_type;
	<*
	Multiplier for the maximum distance of the long range attachment constraint.
	*>
	float lra_max_distance_multiplier;
}

<*
Soft body edge.
*>
struct SoftEdge
{
	<*
	Index of the first vertex of the edge.
	*>
	uint vertex1;
	<*
	Index of the second vertex of the edge.
	*>
	uint vertex2;
	<*
	Rest length of the edge spring.
	*>
	float rest_length;
	<*
	Inverse of the stiffness of the edge spring.
	*>
	float compliance;
}

<*
Soft body dihedral bend constraint.
*>
struct SoftDihedralBend
{
	<*
	Index of the first vertex of the two triangles that share an edge.
	*>
	uint vertex1;
	<*
	Index of the second vertex of the two triangles that share an edge.
	*>
	uint vertex2;
	<*
	Index of the third vertex of the two triangles that share an edge.
	*>
	uint vertex3;
	<*
	Index of the fourth vertex of the two triangles that share an edge.
	*>
	uint vertex4;
	<*
	Inverse of the stiffness of the bend constraint.
	*>
	float compliance;
	<*
	Initial angle between the normals of the triangles, calculated by CalculateBendConstraintConstants.
	*>
	float initial_angle;
}

<*
Soft body volume constraint.
*>
struct SoftVolume
{
	<*
	Index of the first vertex of the tetrahedron.
	*>
	uint vertex1;
	<*
	Index of the second vertex of the tetrahedron.
	*>
	uint vertex2;
	<*
	Index of the third vertex of the tetrahedron.
	*>
	uint vertex3;
	<*
	Index of the fourth vertex of the tetrahedron.
	*>
	uint vertex4;
	<*
	Six times the rest volume of the tetrahedron, calculated by CalculateVolumeConstraintVolumes.
	*>
	float six_rest_volume;
	<*
	Inverse of the stiffness of the volume constraint.
	*>
	float compliance;
}

<*
Inverse bind matrix for a soft body skin vertex.
*>
struct SoftInvBind
{
	<*
	Joint index to which this inverse bind matrix is attached.
	*>
	uint joint_index;
	<*
	Inverse bind matrix that takes a vertex in its bind pose to joint local space.
	*>
	Mat4 inv_bind;
}

<*
Skin weight for a soft body vertex.
*>
struct SoftSkinWeight
{
	<*
	Index of the inverse bind matrix.
	*>
	uint inv_bind_index;
	<*
	Weight with which this inverse bind matrix skins the vertex.
	*>
	float weight;
}

<*
Skinned soft body vertex.
*>
struct SoftSkinned
{
	<*
	Index of the vertex being skinned.
	*>
	uint vertex;
	<*
	Skin weights for the vertex, terminated by the first weight that is zero.
	*>
	SoftSkinWeight[4] weights;
	<*
	Maximum distance the vertex can reach from the skinned vertex.
	*>
	float max_distance;
	<*
	Distance behind the skinned vertex at which the back stop activates.
	*>
	float back_stop_distance;
	<*
	Radius of the back stop sphere.
	*>
	float back_stop_radius;
	<*
	Packed normal information: lowest 24 bits are the start index in the skinned constraint normals, highest 8 bits are the face count.
	*>
	uint normal_info;
}

<*
Long range attachment constraint for a soft body vertex.
*>
struct SoftLRA
{
	<*
	Index of the first vertex of the long range attachment constraint.
	*>
	uint vertex1;
	<*
	Index of the second vertex of the long range attachment constraint.
	*>
	uint vertex2;
	<*
	Maximum distance of the long range attachment constraint.
	*>
	float max_distance;
}

<*
Rod stretch/shear constraint.
*>
struct SoftRodStretchShear
{
	<*
	Index of the first vertex of the rod.
	*>
	uint vertex1;
	<*
	Index of the second vertex of the rod.
	*>
	uint vertex2;
	<*
	Rest length of the rod.
	*>
	float length;
	<*
	Inverse mass of the rod, or 0 for a static rod.
	*>
	float inv_mass;
	<*
	Inverse of the stiffness of the rod.
	*>
	float compliance;
	<*
	Bishop frame of the rod in its rest pose.
	*>
	Quat bishop;
}

<*
Rod bend/twist constraint.
*>
struct SoftRodBendTwist
{
	<*
	Index of the first rod in the rod stretch/shear constraint list.
	*>
	uint rod1;
	<*
	Index of the second rod in the rod stretch/shear constraint list.
	*>
	uint rod2;
	<*
	Inverse of the stiffness of the rod bend/twist constraint.
	*>
	float compliance;
	<*
	Initial rotation between the rods, equal to rod1.bishop.Conjugated() * rod2.bishop.
	*>
	Quat omega0;
}

<*
Run time information for a single particle of a soft body
Note that at run-time you should only modify the inverse mass and/or velocity of a vertex to control the soft body.
Modifying the position can lead to missed collisions.
The other members are used internally by the soft body solver.
*>
struct SoftBodyVertex
{
	<*
	Internal use only. Position at the previous time step
	*>
	Vec3 previous_position;
	<*
	Position, relative to the center of mass of the soft body
	*>
	Vec3 position;
	<*
	Velocity, relative to the center of mass of the soft body
	*>
	Vec3 velocity;
	<*
	Internal use only. Nearest collision plane, relative to the center of mass of the soft body
	*>
	Plane collision_plane;
	<*
	Internal use only. Index in the colliding shapes list of the body we may collide with
	*>
	int colliding_shape_index;
	<*
	True if the vertex has collided with anything in the last update
	*>
	bool has_contact;
	<*
	Internal use only. Used while finding the collision plane, stores the largest penetration found so far
	*>
	float largest_penetration;
	<*
	Inverse mass (1 / mass)
	*>
	float inv_mass;
}

<*
Contact settings for a soft body contact.
The values are filled in with their defaults by the system so the callback doesn't need to modify anything, but it can if it wants to.
*>
struct SoftBodyContactSettings
{
	<*
	Scale factor for the inverse mass of the soft body (0 = infinite mass, 1 = use original mass, 2 = body has half the mass). For the same contact pair, you should strive to keep the value the same over time.
	*>
	float inv_mass_scale1;
	<*
	Scale factor for the inverse mass of the other body (0 = infinite mass, 1 = use original mass, 2 = body has half the mass). For the same contact pair, you should strive to keep the value the same over time.
	*>
	float inv_mass_scale2;
	<*
	Scale factor for the inverse inertia of the other body (usually same as mInvMassScale2)
	*>
	float inv_inertia_scale2;
	<*
	If the contact should be treated as a sensor vs body contact (no collision response)
	*>
	bool is_sensor;
}

<*
Callback function type for the on_soft_body_contact_validate procedure of SoftBodyContactListener_Procs (C: `JPH_SoftBodyContactListener_Procs.OnSoftBodyContactValidate`).
*>
alias SoftBodyContactListener_ProcsOnSoftBodyContactValidateFn = fn SoftBodyValidateResult(void* user_data, Body* soft_body, Body* other_body, SoftBodyContactSettings* io_settings);
<*
Callback function type for the on_soft_body_contact_added procedure of SoftBodyContactListener_Procs (C: `JPH_SoftBodyContactListener_Procs.OnSoftBodyContactAdded`).
*>
alias SoftBodyContactListener_ProcsOnSoftBodyContactAddedFn = fn void(void* user_data, Body* soft_body, SoftBodyManifold* manifold);
<*
A listener class that receives collision contact events for soft bodies against rigid bodies.
It can be registered with the PhysicsSystem.
*>
struct SoftBodyContactListener_Procs
{
	<*
	Called whenever the soft body's aabox overlaps with another body's aabox (so receiving this callback doesn't tell if any of the vertices will collide).
	This callback can be used to change the behavior of the collision response for all vertices in the soft body or to completely reject the contact.
	Note that this callback is called when all bodies are locked, so don't use any locking functions!
	Param inSoftBody: The soft body that collided. It is safe to access this as the soft body is only updated on the current thread.
	Param inOtherBody: The other body that collided. Note that accessing the position/orientation/velocity of inOtherBody may result in a race condition as other threads may be modifying the body at the same time.
	Param ioSettings: The settings for all contact points that are generated by this collision.
	Returns: Whether the contact should be processed or not.
	*>
	SoftBodyContactListener_ProcsOnSoftBodyContactValidateFn on_soft_body_contact_validate;
	<*
	Called after all contact points for a soft body have been handled.
	Note that this callback is called when all bodies are locked, so don't use any locking functions!
	You will receive a single callback for a soft body per simulation step for performance reasons, this callback will apply to all vertices in the soft body.
	Param inSoftBody: The soft body that collided. It is safe to access this as the soft body is only updated on the current thread.
	Param inManifold: The manifold that describes which vertices collide and with what body they collide. Other bodies may be modified by other threads during this callback.
	*>
	SoftBodyContactListener_ProcsOnSoftBodyContactAddedFn on_soft_body_contact_added;
}

<*
Return value for the OnSoftBodyContactValidate callback. Determines if the contact will be processed or not.

Jolt: JPH::SoftBodyValidateResult
*>
constset SoftBodyValidateResult : int
{
	// Accept this contact
	ACCEPT_CONTACT = 0,
	// Reject this contact
	REJECT_CONTACT = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Which type of bend constraint should be created

Jolt: JPH::EBendType
*>
constset SoftBodyBendType : int
{
	// No bend constraints will be created
	NONE = 0,
	// A simple distance constraint
	DISTANCE = 1,
	// A dihedral bend constraint (most expensive, but also supports triangles that are initially not in the same plane)
	DIHEDRAL = 2,
}

<*
The type of long range attachment constraint to create

Jolt: JPH::ELRAType
*>
constset SoftBodyLRAType : int
{
	// Don't create a LRA constraint
	NONE = 0,
	// Create a LRA constraint based on Euclidean distance between the closest kinematic vertex and this vertex
	EUCLIDEAN_DISTANCE = 1,
	// Create a LRA constraint based on the geodesic distance between the closest kinematic vertex and this vertex (follows the edge constraints)
	GEODESIC_DISTANCE = 2,
}

<*
This class defines the setup of all particles and their constraints.
It is used during the simulation and can be shared between multiple soft bodies.

Jolt: JPH::SoftBodySharedSettings::SoftBodySharedSettings (constructor)

C: `JPH_SoftBodySharedSettings_Create`
*>
extern fn SoftBodySharedSettings* soft_body_shared_settings_create() @cname("JPH_SoftBodySharedSettings_Create");

<*
Create a cube. This can be used to create a simple soft body for testing purposes.
It will contain edge constraints, volume constraints and faces.
Param inGridSize: Number of points along each axis
Param inGridSpacing: Distance between points.

Jolt: JPH::SoftBodySharedSettings::sCreateCube

C: `JPH_SoftBodySharedSettings_CreateCube`
*>
extern fn SoftBodySharedSettings* soft_body_shared_settings_create_cube(uint grid_size, float grid_spacing) @cname("JPH_SoftBodySharedSettings_CreateCube");

<*
Clone this object.

Jolt: JPH::SoftBodySharedSettings::Clone

C: `JPH_SoftBodySharedSettings_Clone`
*>
extern fn SoftBodySharedSettings* SoftBodySharedSettings.clone(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_Clone");

<*
Destroys the SoftBodySharedSettings instance.

Jolt: JPH::SoftBodySharedSettings::Release

C: `JPH_SoftBodySharedSettings_Destroy`
*>
extern fn void SoftBodySharedSettings.destroy(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_Destroy");

<*
Adds a vertex and returns its index.

C: `JPH_SoftBodySharedSettings_AddVertex`
*>
extern fn void SoftBodySharedSettings.add_vertex(SoftBodySharedSettings* self, SoftVertex* vertex) @cname("JPH_SoftBodySharedSettings_AddVertex");

<*
Adds multiple vertices and returns the index of the first one.

C: `JPH_SoftBodySharedSettings_AddVertices`
*>
extern fn void SoftBodySharedSettings.add_vertices(SoftBodySharedSettings* self, SoftVertex* vertices, uint count) @cname("JPH_SoftBodySharedSettings_AddVertices");

<*
Removes the vertex at the given index.

C: `JPH_SoftBodySharedSettings_RemoveVertex`
*>
extern fn bool SoftBodySharedSettings.remove_vertex(SoftBodySharedSettings* self, uint index) @cname("JPH_SoftBodySharedSettings_RemoveVertex");

<*
Gets the vertex count.

C: `JPH_SoftBodySharedSettings_GetVertexCount`
*>
extern fn uint SoftBodySharedSettings.get_vertex_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetVertexCount");

<*
Gets the vertex.

C: `JPH_SoftBodySharedSettings_GetVertex`
*>
extern fn bool SoftBodySharedSettings.get_vertex(SoftBodySharedSettings* self, uint index, SoftVertex* out_vertex) @cname("JPH_SoftBodySharedSettings_GetVertex");

<*
Adds a face and returns its index.

C: `JPH_SoftBodySharedSettings_AddFace`
*>
extern fn void SoftBodySharedSettings.add_face(SoftBodySharedSettings* self, SoftFace* face) @cname("JPH_SoftBodySharedSettings_AddFace");

<*
Adds multiple faces and returns the index of the first one.

C: `JPH_SoftBodySharedSettings_AddFaces`
*>
extern fn void SoftBodySharedSettings.add_faces(SoftBodySharedSettings* self, SoftFace* faces, uint count) @cname("JPH_SoftBodySharedSettings_AddFaces");

<*
Removes the face at the given index.

C: `JPH_SoftBodySharedSettings_RemoveFace`
*>
extern fn bool SoftBodySharedSettings.remove_face(SoftBodySharedSettings* self, uint index) @cname("JPH_SoftBodySharedSettings_RemoveFace");

<*
Gets the face count.

C: `JPH_SoftBodySharedSettings_GetFaceCount`
*>
extern fn uint SoftBodySharedSettings.get_face_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetFaceCount");

<*
Gets the face.

C: `JPH_SoftBodySharedSettings_GetFace`
*>
extern fn bool SoftBodySharedSettings.get_face(SoftBodySharedSettings* self, uint index, SoftFace* out_face) @cname("JPH_SoftBodySharedSettings_GetFace");

<*
Automatically create constraints based on the faces of the soft body
Param inVertexAttributes: A list of attributes for each vertex (1-on-1 with mVertices, note that if the list is smaller than mVertices the last element will be repeated). This defines the properties of the constraints that are created.
Param inVertexAttributesLength: The length of inVertexAttributes
Param inBendType: The type of bend constraint to create
Param inAngleTolerance: Shear edges are created when two connected triangles form a quad (are roughly in the same plane and form a square with roughly 90 degree angles). This defines the tolerance (in radians).

Jolt: JPH::SoftBodySharedSettings::CreateConstraints

C: `JPH_SoftBodySharedSettings_CreateConstraints`
*>
extern fn void SoftBodySharedSettings.create_constraints(SoftBodySharedSettings* self, float compliance, SoftBodyBendType bend_type) @cname("JPH_SoftBodySharedSettings_CreateConstraints");

<*
Automatically create constraints based on the faces of the soft body
Param inVertexAttributes: A list of attributes for each vertex (1-on-1 with mVertices, note that if the list is smaller than mVertices the last element will be repeated). This defines the properties of the constraints that are created.
Param inVertexAttributesLength: The length of inVertexAttributes
Param inBendType: The type of bend constraint to create
Param inAngleTolerance: Shear edges are created when two connected triangles form a quad (are roughly in the same plane and form a square with roughly 90 degree angles). This defines the tolerance (in radians).

Jolt: JPH::SoftBodySharedSettings::CreateConstraints

C: `JPH_SoftBodySharedSettings_CreateConstraints2`
*>
extern fn void SoftBodySharedSettings.create_constraints2(SoftBodySharedSettings* self, SoftBodyVertexAttributes* attributes, uint attribute_count, SoftBodyBendType bend_type, float angle_tolerance) @cname("JPH_SoftBodySharedSettings_CreateConstraints2");

<*
Calculate the initial lengths of all springs of the edges of this soft body (if you use CreateConstraint, this is already done).

Jolt: JPH::SoftBodySharedSettings::CalculateEdgeLengths

C: `JPH_SoftBodySharedSettings_CalculateEdgeLengths`
*>
extern fn void SoftBodySharedSettings.calculate_edge_lengths(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_CalculateEdgeLengths");

<*
Calculate the properties of the rods
Note that this can swap mVertex of the RodStretchShear constraints if two rods are connected through a RodBendTwist constraint but point in opposite directions.

Jolt: JPH::SoftBodySharedSettings::CalculateRodProperties

C: `JPH_SoftBodySharedSettings_CalculateRodProperties`
*>
extern fn void SoftBodySharedSettings.calculate_rod_properties(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_CalculateRodProperties");

<*
Calculate the max lengths for the long range attachment constraints based on Euclidean distance (if you use CreateConstraints, this is already done)
Param inMaxDistanceMultiplier: Multiplier for the max distance of the LRA constraint, e.g. 1.01 means the max distance is 1% longer than the calculated distance in the rest pose.

Jolt: JPH::SoftBodySharedSettings::CalculateLRALengths

C: `JPH_SoftBodySharedSettings_CalculateLRALengths`
*>
extern fn void SoftBodySharedSettings.calculate_lra_lengths(SoftBodySharedSettings* self, float max_distance_multiplier) @cname("JPH_SoftBodySharedSettings_CalculateLRALengths");

<*
Calculate the constants for the bend constraints (if you use CreateConstraints, this is already done).

Jolt: JPH::SoftBodySharedSettings::CalculateBendConstraintConstants

C: `JPH_SoftBodySharedSettings_CalculateBendConstraintConstants`
*>
extern fn void SoftBodySharedSettings.calculate_bend_constraint_constants(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_CalculateBendConstraintConstants");

<*
Calculates the initial volume of all tetrahedra of this soft body.

Jolt: JPH::SoftBodySharedSettings::CalculateVolumeConstraintVolumes

C: `JPH_SoftBodySharedSettings_CalculateVolumeConstraintVolumes`
*>
extern fn void SoftBodySharedSettings.calculate_volume_constraint_volumes(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_CalculateVolumeConstraintVolumes");

<*
Calculate information needed to be able to calculate the skinned constraint normals at run-time.

Jolt: JPH::SoftBodySharedSettings::CalculateSkinnedConstraintNormals

C: `JPH_SoftBodySharedSettings_CalculateSkinnedConstraintNormals`
*>
extern fn void SoftBodySharedSettings.calculate_skinned_constraint_normals(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_CalculateSkinnedConstraintNormals");

<*
Optimize the soft body settings without results.

Jolt: JPH::SoftBodySharedSettings::Optimize

C: `JPH_SoftBodySharedSettings_Optimize`
*>
extern fn void SoftBodySharedSettings.optimize(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_Optimize");

<*
Adds an edge constraint and returns its index.

C: `JPH_SoftBodySharedSettings_AddEdgeConstraint`
*>
extern fn void SoftBodySharedSettings.add_edge_constraint(SoftBodySharedSettings* self, SoftEdge* edge) @cname("JPH_SoftBodySharedSettings_AddEdgeConstraint");

<*
Gets the edge constraint count.

C: `JPH_SoftBodySharedSettings_GetEdgeConstraintCount`
*>
extern fn uint SoftBodySharedSettings.get_edge_constraint_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetEdgeConstraintCount");

<*
Gets the edge constraint.

C: `JPH_SoftBodySharedSettings_GetEdgeConstraint`
*>
extern fn bool SoftBodySharedSettings.get_edge_constraint(SoftBodySharedSettings* self, uint index, SoftEdge* out_edge) @cname("JPH_SoftBodySharedSettings_GetEdgeConstraint");

<*
Sets the edge rest length.

C: `JPH_SoftBodySharedSettings_SetEdgeRestLength`
*>
extern fn bool SoftBodySharedSettings.set_edge_rest_length(SoftBodySharedSettings* self, uint index, float rest_length) @cname("JPH_SoftBodySharedSettings_SetEdgeRestLength");

<*
Adds a dihedral bend constraint and returns its index.

C: `JPH_SoftBodySharedSettings_AddDihedralBendConstraint`
*>
extern fn void SoftBodySharedSettings.add_dihedral_bend_constraint(SoftBodySharedSettings* self, SoftDihedralBend* bend) @cname("JPH_SoftBodySharedSettings_AddDihedralBendConstraint");

<*
Gets the dihedral bend constraint count.

C: `JPH_SoftBodySharedSettings_GetDihedralBendConstraintCount`
*>
extern fn uint SoftBodySharedSettings.get_dihedral_bend_constraint_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetDihedralBendConstraintCount");

<*
Gets the dihedral bend constraint.

C: `JPH_SoftBodySharedSettings_GetDihedralBendConstraint`
*>
extern fn bool SoftBodySharedSettings.get_dihedral_bend_constraint(SoftBodySharedSettings* self, uint index, SoftDihedralBend* out_bend) @cname("JPH_SoftBodySharedSettings_GetDihedralBendConstraint");

<*
Adds a volume constraint and returns its index.

C: `JPH_SoftBodySharedSettings_AddVolumeConstraint`
*>
extern fn void SoftBodySharedSettings.add_volume_constraint(SoftBodySharedSettings* self, SoftVolume* volume) @cname("JPH_SoftBodySharedSettings_AddVolumeConstraint");

<*
Gets the volume constraint count.

C: `JPH_SoftBodySharedSettings_GetVolumeConstraintCount`
*>
extern fn uint SoftBodySharedSettings.get_volume_constraint_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetVolumeConstraintCount");

<*
Gets the volume constraint.

C: `JPH_SoftBodySharedSettings_GetVolumeConstraint`
*>
extern fn bool SoftBodySharedSettings.get_volume_constraint(SoftBodySharedSettings* self, uint index, SoftVolume* out_volume) @cname("JPH_SoftBodySharedSettings_GetVolumeConstraint");

<*
Adds a long range attachment constraint and returns its index.

C: `JPH_SoftBodySharedSettings_AddLRAConstraint`
*>
extern fn void SoftBodySharedSettings.add_lra_constraint(SoftBodySharedSettings* self, SoftLRA* lra) @cname("JPH_SoftBodySharedSettings_AddLRAConstraint");

<*
Gets the lra constraint count.

C: `JPH_SoftBodySharedSettings_GetLRAConstraintCount`
*>
extern fn uint SoftBodySharedSettings.get_lra_constraint_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetLRAConstraintCount");

<*
Gets the lra constraint.

C: `JPH_SoftBodySharedSettings_GetLRAConstraint`
*>
extern fn bool SoftBodySharedSettings.get_lra_constraint(SoftBodySharedSettings* self, uint index, SoftLRA* out_lra) @cname("JPH_SoftBodySharedSettings_GetLRAConstraint");

<*
Adds an inverse bind entry and returns its index.

C: `JPH_SoftBodySharedSettings_AddInvBind`
*>
extern fn void SoftBodySharedSettings.add_inv_bind(SoftBodySharedSettings* self, SoftInvBind* inv_bind) @cname("JPH_SoftBodySharedSettings_AddInvBind");

<*
Gets the inv bind count.

C: `JPH_SoftBodySharedSettings_GetInvBindCount`
*>
extern fn uint SoftBodySharedSettings.get_inv_bind_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetInvBindCount");

<*
Gets the inv bind.

C: `JPH_SoftBodySharedSettings_GetInvBind`
*>
extern fn bool SoftBodySharedSettings.get_inv_bind(SoftBodySharedSettings* self, uint index, SoftInvBind* out_inv_bind) @cname("JPH_SoftBodySharedSettings_GetInvBind");

<*
Adds a skinned constraint and returns its index.

C: `JPH_SoftBodySharedSettings_AddSkinnedConstraint`
*>
extern fn void SoftBodySharedSettings.add_skinned_constraint(SoftBodySharedSettings* self, SoftSkinned* skinned) @cname("JPH_SoftBodySharedSettings_AddSkinnedConstraint");

<*
Gets the skinned constraint count.

C: `JPH_SoftBodySharedSettings_GetSkinnedConstraintCount`
*>
extern fn uint SoftBodySharedSettings.get_skinned_constraint_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetSkinnedConstraintCount");

<*
Gets the skinned constraint.

C: `JPH_SoftBodySharedSettings_GetSkinnedConstraint`
*>
extern fn bool SoftBodySharedSettings.get_skinned_constraint(SoftBodySharedSettings* self, uint index, SoftSkinned* out_skinned) @cname("JPH_SoftBodySharedSettings_GetSkinnedConstraint");

<*
Adds a rod stretch/shear constraint and returns its index.

C: `JPH_SoftBodySharedSettings_AddRodStretchShearConstraint`
*>
extern fn void SoftBodySharedSettings.add_rod_stretch_shear_constraint(SoftBodySharedSettings* self, SoftRodStretchShear* rod) @cname("JPH_SoftBodySharedSettings_AddRodStretchShearConstraint");

<*
Gets the rod stretch shear constraint count.

C: `JPH_SoftBodySharedSettings_GetRodStretchShearConstraintCount`
*>
extern fn uint SoftBodySharedSettings.get_rod_stretch_shear_constraint_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetRodStretchShearConstraintCount");

<*
Gets the rod stretch shear constraint.

C: `JPH_SoftBodySharedSettings_GetRodStretchShearConstraint`
*>
extern fn bool SoftBodySharedSettings.get_rod_stretch_shear_constraint(SoftBodySharedSettings* self, uint index, SoftRodStretchShear* out_rod) @cname("JPH_SoftBodySharedSettings_GetRodStretchShearConstraint");

<*
Adds a rod bend/twist constraint and returns its index.

C: `JPH_SoftBodySharedSettings_AddRodBendTwistConstraint`
*>
extern fn void SoftBodySharedSettings.add_rod_bend_twist_constraint(SoftBodySharedSettings* self, SoftRodBendTwist* rod) @cname("JPH_SoftBodySharedSettings_AddRodBendTwistConstraint");

<*
Gets the rod bend twist constraint count.

C: `JPH_SoftBodySharedSettings_GetRodBendTwistConstraintCount`
*>
extern fn uint SoftBodySharedSettings.get_rod_bend_twist_constraint_count(SoftBodySharedSettings* self) @cname("JPH_SoftBodySharedSettings_GetRodBendTwistConstraintCount");

<*
Gets the rod bend twist constraint.

C: `JPH_SoftBodySharedSettings_GetRodBendTwistConstraint`
*>
extern fn bool SoftBodySharedSettings.get_rod_bend_twist_constraint(SoftBodySharedSettings* self, uint index, SoftRodBendTwist* out_rod) @cname("JPH_SoftBodySharedSettings_GetRodBendTwistConstraint");

<*
Constructor.

Jolt: JPH::SoftBodyCreationSettings::SoftBodyCreationSettings (constructor)

C: `JPH_SoftBodyCreationSettings_Create`
*>
extern fn SoftBodyCreationSettings* soft_body_creation_settings_create() @cname("JPH_SoftBodyCreationSettings_Create");

<*
Constructor.

Jolt: JPH::SoftBodyCreationSettings::SoftBodyCreationSettings (constructor)

C: `JPH_SoftBodyCreationSettings_Create2`
*>
extern fn SoftBodyCreationSettings* soft_body_creation_settings_create2(SoftBodySharedSettings* settings, RVec3* position, Quat* rotation, ObjectLayer object_layer) @cname("JPH_SoftBodyCreationSettings_Create2");

<*
Destroys the SoftBodyCreationSettings instance.

C: `JPH_SoftBodyCreationSettings_Destroy`
*>
extern fn void SoftBodyCreationSettings.destroy(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_Destroy");

<*
Defines the configuration of this soft body.

Jolt: JPH::SoftBodyCreationSettings::mSettings (field)

C: `JPH_SoftBodyCreationSettings_GetSettings`
*>
extern fn SoftBodySharedSettings* SoftBodyCreationSettings.get_settings(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetSettings");

<*
Defines the configuration of this soft body.

Jolt: JPH::SoftBodyCreationSettings::mSettings (field)

C: `JPH_SoftBodyCreationSettings_SetSettings`
*>
extern fn void SoftBodyCreationSettings.set_settings(SoftBodyCreationSettings* self, SoftBodySharedSettings* shared_settings) @cname("JPH_SoftBodyCreationSettings_SetSettings");

<*
Gets the position.

C: `JPH_SoftBodyCreationSettings_GetPosition`
*>
extern fn void SoftBodyCreationSettings.get_position(SoftBodyCreationSettings* self, RVec3* result) @cname("JPH_SoftBodyCreationSettings_GetPosition");

<*
Sets the position.

C: `JPH_SoftBodyCreationSettings_SetPosition`
*>
extern fn void SoftBodyCreationSettings.set_position(SoftBodyCreationSettings* self, RVec3* value) @cname("JPH_SoftBodyCreationSettings_SetPosition");

<*
Gets the rotation.

C: `JPH_SoftBodyCreationSettings_GetRotation`
*>
extern fn void SoftBodyCreationSettings.get_rotation(SoftBodyCreationSettings* self, Quat* result) @cname("JPH_SoftBodyCreationSettings_GetRotation");

<*
Sets the rotation.

C: `JPH_SoftBodyCreationSettings_SetRotation`
*>
extern fn void SoftBodyCreationSettings.set_rotation(SoftBodyCreationSettings* self, Quat* value) @cname("JPH_SoftBodyCreationSettings_SetRotation");

<*
User data value (can be used by application).

Jolt: JPH::SoftBodyCreationSettings::mUserData (field)

C: `JPH_SoftBodyCreationSettings_GetUserData`
*>
extern fn ulong SoftBodyCreationSettings.get_user_data(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetUserData");

<*
User data value (can be used by application).

Jolt: JPH::SoftBodyCreationSettings::mUserData (field)

C: `JPH_SoftBodyCreationSettings_SetUserData`
*>
extern fn void SoftBodyCreationSettings.set_user_data(SoftBodyCreationSettings* self, ulong user_data) @cname("JPH_SoftBodyCreationSettings_SetUserData");

<*
Name: Collision settings
The collision layer this body belongs to (determines if two objects can collide).

Jolt: JPH::SoftBodyCreationSettings::mObjectLayer (field)

C: `JPH_SoftBodyCreationSettings_GetObjectLayer`
*>
extern fn ObjectLayer SoftBodyCreationSettings.get_object_layer(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetObjectLayer");

<*
Name: Collision settings
The collision layer this body belongs to (determines if two objects can collide).

Jolt: JPH::SoftBodyCreationSettings::mObjectLayer (field)

C: `JPH_SoftBodyCreationSettings_SetObjectLayer`
*>
extern fn void SoftBodyCreationSettings.set_object_layer(SoftBodyCreationSettings* self, ObjectLayer value) @cname("JPH_SoftBodyCreationSettings_SetObjectLayer");

<*
The collision group this body belongs to (determines if two objects can collide).

Jolt: JPH::SoftBodyCreationSettings::mCollisionGroup (field)

C: `JPH_SoftBodyCreationSettings_GetCollisionGroup`
*>
extern fn void SoftBodyCreationSettings.get_collision_group(SoftBodyCreationSettings* self, CollisionGroup* result) @cname("JPH_SoftBodyCreationSettings_GetCollisionGroup");

<*
The collision group this body belongs to (determines if two objects can collide).

Jolt: JPH::SoftBodyCreationSettings::mCollisionGroup (field)

C: `JPH_SoftBodyCreationSettings_SetCollisionGroup`
*>
extern fn void SoftBodyCreationSettings.set_collision_group(SoftBodyCreationSettings* self, CollisionGroup* group) @cname("JPH_SoftBodyCreationSettings_SetCollisionGroup");

<*
Number of solver iterations.

Jolt: JPH::SoftBodyCreationSettings::mNumIterations (field)

C: `JPH_SoftBodyCreationSettings_GetNumIterations`
*>
extern fn uint SoftBodyCreationSettings.get_num_iterations(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetNumIterations");

<*
Number of solver iterations.

Jolt: JPH::SoftBodyCreationSettings::mNumIterations (field)

C: `JPH_SoftBodyCreationSettings_SetNumIterations`
*>
extern fn void SoftBodyCreationSettings.set_num_iterations(SoftBodyCreationSettings* self, uint iterations) @cname("JPH_SoftBodyCreationSettings_SetNumIterations");

<*
Linear damping: dv/dt = -mLinearDamping * v. Value should be zero or positive and is usually close to 0.

Jolt: JPH::SoftBodyCreationSettings::mLinearDamping (field)

C: `JPH_SoftBodyCreationSettings_GetLinearDamping`
*>
extern fn float SoftBodyCreationSettings.get_linear_damping(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetLinearDamping");

<*
Linear damping: dv/dt = -mLinearDamping * v. Value should be zero or positive and is usually close to 0.

Jolt: JPH::SoftBodyCreationSettings::mLinearDamping (field)

C: `JPH_SoftBodyCreationSettings_SetLinearDamping`
*>
extern fn void SoftBodyCreationSettings.set_linear_damping(SoftBodyCreationSettings* self, float value) @cname("JPH_SoftBodyCreationSettings_SetLinearDamping");

<*
Maximum linear velocity that a vertex can reach (m/s).

Jolt: JPH::SoftBodyCreationSettings::mMaxLinearVelocity (field)

C: `JPH_SoftBodyCreationSettings_GetMaxLinearVelocity`
*>
extern fn float SoftBodyCreationSettings.get_max_linear_velocity(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetMaxLinearVelocity");

<*
Maximum linear velocity that a vertex can reach (m/s).

Jolt: JPH::SoftBodyCreationSettings::mMaxLinearVelocity (field)

C: `JPH_SoftBodyCreationSettings_SetMaxLinearVelocity`
*>
extern fn void SoftBodyCreationSettings.set_max_linear_velocity(SoftBodyCreationSettings* self, float value) @cname("JPH_SoftBodyCreationSettings_SetMaxLinearVelocity");

<*
Restitution when colliding.

Jolt: JPH::SoftBodyCreationSettings::mRestitution (field)

C: `JPH_SoftBodyCreationSettings_GetRestitution`
*>
extern fn float SoftBodyCreationSettings.get_restitution(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetRestitution");

<*
Restitution when colliding.

Jolt: JPH::SoftBodyCreationSettings::mRestitution (field)

C: `JPH_SoftBodyCreationSettings_SetRestitution`
*>
extern fn void SoftBodyCreationSettings.set_restitution(SoftBodyCreationSettings* self, float value) @cname("JPH_SoftBodyCreationSettings_SetRestitution");

<*
Friction coefficient when colliding.

Jolt: JPH::SoftBodyCreationSettings::mFriction (field)

C: `JPH_SoftBodyCreationSettings_GetFriction`
*>
extern fn float SoftBodyCreationSettings.get_friction(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetFriction");

<*
Friction coefficient when colliding.

Jolt: JPH::SoftBodyCreationSettings::mFriction (field)

C: `JPH_SoftBodyCreationSettings_SetFriction`
*>
extern fn void SoftBodyCreationSettings.set_friction(SoftBodyCreationSettings* self, float value) @cname("JPH_SoftBodyCreationSettings_SetFriction");

<*
n * R * T, amount of substance * ideal gas constant * absolute temperature, see https://en.wikipedia.org/wiki/Pressure.

Jolt: JPH::SoftBodyCreationSettings::mPressure (field)

C: `JPH_SoftBodyCreationSettings_GetPressure`
*>
extern fn float SoftBodyCreationSettings.get_pressure(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetPressure");

<*
n * R * T, amount of substance * ideal gas constant * absolute temperature, see https://en.wikipedia.org/wiki/Pressure.

Jolt: JPH::SoftBodyCreationSettings::mPressure (field)

C: `JPH_SoftBodyCreationSettings_SetPressure`
*>
extern fn void SoftBodyCreationSettings.set_pressure(SoftBodyCreationSettings* self, float value) @cname("JPH_SoftBodyCreationSettings_SetPressure");

<*
Value to multiply gravity with for this body.

Jolt: JPH::SoftBodyCreationSettings::mGravityFactor (field)

C: `JPH_SoftBodyCreationSettings_GetGravityFactor`
*>
extern fn float SoftBodyCreationSettings.get_gravity_factor(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetGravityFactor");

<*
Value to multiply gravity with for this body.

Jolt: JPH::SoftBodyCreationSettings::mGravityFactor (field)

C: `JPH_SoftBodyCreationSettings_SetGravityFactor`
*>
extern fn void SoftBodyCreationSettings.set_gravity_factor(SoftBodyCreationSettings* self, float value) @cname("JPH_SoftBodyCreationSettings_SetGravityFactor");

<*
How big the particles are, can be used to push the vertices a little bit away from the surface of other bodies to prevent z-fighting.

Jolt: JPH::SoftBodyCreationSettings::mVertexRadius (field)

C: `JPH_SoftBodyCreationSettings_GetVertexRadius`
*>
extern fn float SoftBodyCreationSettings.get_vertex_radius(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetVertexRadius");

<*
How big the particles are, can be used to push the vertices a little bit away from the surface of other bodies to prevent z-fighting.

Jolt: JPH::SoftBodyCreationSettings::mVertexRadius (field)

C: `JPH_SoftBodyCreationSettings_SetVertexRadius`
*>
extern fn void SoftBodyCreationSettings.set_vertex_radius(SoftBodyCreationSettings* self, float value) @cname("JPH_SoftBodyCreationSettings_SetVertexRadius");

<*
Update the position of the body while simulating (set to false for something that is attached to the static world).

Jolt: JPH::SoftBodyCreationSettings::mUpdatePosition (field)

C: `JPH_SoftBodyCreationSettings_GetUpdatePosition`
*>
extern fn bool SoftBodyCreationSettings.get_update_position(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetUpdatePosition");

<*
Update the position of the body while simulating (set to false for something that is attached to the static world).

Jolt: JPH::SoftBodyCreationSettings::mUpdatePosition (field)

C: `JPH_SoftBodyCreationSettings_SetUpdatePosition`
*>
extern fn void SoftBodyCreationSettings.set_update_position(SoftBodyCreationSettings* self, bool value) @cname("JPH_SoftBodyCreationSettings_SetUpdatePosition");

<*
Bake specified mRotation in the vertices and set the body rotation to identity (simulation is slightly more accurate if the rotation of a soft body is kept to identity).

Jolt: JPH::SoftBodyCreationSettings::mMakeRotationIdentity (field)

C: `JPH_SoftBodyCreationSettings_GetMakeRotationIdentity`
*>
extern fn bool SoftBodyCreationSettings.get_make_rotation_identity(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetMakeRotationIdentity");

<*
Bake specified mRotation in the vertices and set the body rotation to identity (simulation is slightly more accurate if the rotation of a soft body is kept to identity).

Jolt: JPH::SoftBodyCreationSettings::mMakeRotationIdentity (field)

C: `JPH_SoftBodyCreationSettings_SetMakeRotationIdentity`
*>
extern fn void SoftBodyCreationSettings.set_make_rotation_identity(SoftBodyCreationSettings* self, bool value) @cname("JPH_SoftBodyCreationSettings_SetMakeRotationIdentity");

<*
If this body can go to sleep or not.

Jolt: JPH::SoftBodyCreationSettings::mAllowSleeping (field)

C: `JPH_SoftBodyCreationSettings_GetAllowSleeping`
*>
extern fn bool SoftBodyCreationSettings.get_allow_sleeping(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetAllowSleeping");

<*
If this body can go to sleep or not.

Jolt: JPH::SoftBodyCreationSettings::mAllowSleeping (field)

C: `JPH_SoftBodyCreationSettings_SetAllowSleeping`
*>
extern fn void SoftBodyCreationSettings.set_allow_sleeping(SoftBodyCreationSettings* self, bool value) @cname("JPH_SoftBodyCreationSettings_SetAllowSleeping");

<*
If the faces in this soft body should be treated as double sided for the purpose of collision detection (ray cast / collide shape / cast shape).

Jolt: JPH::SoftBodyCreationSettings::mFacesDoubleSided (field)

C: `JPH_SoftBodyCreationSettings_GetFacesDoubleSided`
*>
extern fn bool SoftBodyCreationSettings.get_faces_double_sided(SoftBodyCreationSettings* self) @cname("JPH_SoftBodyCreationSettings_GetFacesDoubleSided");

<*
If the faces in this soft body should be treated as double sided for the purpose of collision detection (ray cast / collide shape / cast shape).

Jolt: JPH::SoftBodyCreationSettings::mFacesDoubleSided (field)

C: `JPH_SoftBodyCreationSettings_SetFacesDoubleSided`
*>
extern fn void SoftBodyCreationSettings.set_faces_double_sided(SoftBodyCreationSettings* self, bool value) @cname("JPH_SoftBodyCreationSettings_SetFacesDoubleSided");

<*
Get the shared settings of the soft body.

Jolt: JPH::SoftBodyMotionProperties::GetSettings

C: `JPH_SoftBodyMotionProperties_GetSettings`
*>
extern fn SoftBodySharedSettings* SoftBodyMotionProperties.get_settings(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetSettings");

<*
Returns the number of vertices in the soft body.

C: `JPH_SoftBodyMotionProperties_GetVertexCount`
*>
extern fn uint SoftBodyMotionProperties.get_vertex_count(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetVertexCount");

<*
Writes the vertex at the given index and returns true if the index is valid.

C: `JPH_SoftBodyMotionProperties_GetVertex`
*>
extern fn bool SoftBodyMotionProperties.get_vertex(SoftBodyMotionProperties* self, uint index, SoftBodyVertex* out_vertex) @cname("JPH_SoftBodyMotionProperties_GetVertex");

<*
Writes the local space position of the vertex at the given index and returns true if the index is valid.

C: `JPH_SoftBodyMotionProperties_GetVertexPosition`
*>
extern fn bool SoftBodyMotionProperties.get_vertex_position(SoftBodyMotionProperties* self, uint index, Vec3* out_position) @cname("JPH_SoftBodyMotionProperties_GetVertexPosition");

<*
Writes the velocity of the vertex at the given index and returns true if the index is valid.

C: `JPH_SoftBodyMotionProperties_GetVertexVelocity`
*>
extern fn bool SoftBodyMotionProperties.get_vertex_velocity(SoftBodyMotionProperties* self, uint index, Vec3* out_velocity) @cname("JPH_SoftBodyMotionProperties_GetVertexVelocity");

<*
Sets the velocity of the vertex at the given index and returns true if the index is valid.

C: `JPH_SoftBodyMotionProperties_SetVertexVelocity`
*>
extern fn bool SoftBodyMotionProperties.set_vertex_velocity(SoftBodyMotionProperties* self, uint index, Vec3* velocity) @cname("JPH_SoftBodyMotionProperties_SetVertexVelocity");

<*
Writes the inverse mass of the vertex at the given index and returns true if the index is valid.

C: `JPH_SoftBodyMotionProperties_GetVertexInvMass`
*>
extern fn bool SoftBodyMotionProperties.get_vertex_inv_mass(SoftBodyMotionProperties* self, uint index, float* out_inv_mass) @cname("JPH_SoftBodyMotionProperties_GetVertexInvMass");

<*
Sets the inverse mass of the vertex at the given index and returns true if the index is valid.

C: `JPH_SoftBodyMotionProperties_SetVertexInvMass`
*>
extern fn bool SoftBodyMotionProperties.set_vertex_inv_mass(SoftBodyMotionProperties* self, uint index, float inv_mass) @cname("JPH_SoftBodyMotionProperties_SetVertexInvMass");

<*
Copies the local space vertex positions into outPositions and writes the total vertex count to outCount.

C: `JPH_SoftBodyMotionProperties_GetVertexPositions`
*>
extern fn void SoftBodyMotionProperties.get_vertex_positions(SoftBodyMotionProperties* self, Vec3* out_positions, uint capacity, uint* out_count) @cname("JPH_SoftBodyMotionProperties_GetVertexPositions");

<*
Returns the number of faces in the soft body.

C: `JPH_SoftBodyMotionProperties_GetFaceCount`
*>
extern fn uint SoftBodyMotionProperties.get_face_count(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetFaceCount");

<*
Writes the face at the given index and returns true if the index is valid.

C: `JPH_SoftBodyMotionProperties_GetFace`
*>
extern fn bool SoftBodyMotionProperties.get_face(SoftBodyMotionProperties* self, uint index, SoftFace* out_face) @cname("JPH_SoftBodyMotionProperties_GetFace");

<*
Get the number of solver iterations.

Jolt: JPH::SoftBodyMotionProperties::GetNumIterations

C: `JPH_SoftBodyMotionProperties_GetNumIterations`
*>
extern fn uint SoftBodyMotionProperties.get_num_iterations(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetNumIterations");

<*
Number of solver iterations.

Jolt: JPH::SoftBodyMotionProperties::mNumIterations (field)

C: `JPH_SoftBodyMotionProperties_SetNumIterations`
*>
extern fn void SoftBodyMotionProperties.set_num_iterations(SoftBodyMotionProperties* self, uint iterations) @cname("JPH_SoftBodyMotionProperties_SetNumIterations");

<*
Get the pressure of the soft body.

Jolt: JPH::SoftBodyMotionProperties::GetPressure

C: `JPH_SoftBodyMotionProperties_GetPressure`
*>
extern fn float SoftBodyMotionProperties.get_pressure(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetPressure");

<*
n * R * T, amount of substance * ideal gas constant * absolute temperature, see https://en.wikipedia.org/wiki/Pressure.

Jolt: JPH::SoftBodyMotionProperties::mPressure (field)

C: `JPH_SoftBodyMotionProperties_SetPressure`
*>
extern fn void SoftBodyMotionProperties.set_pressure(SoftBodyMotionProperties* self, float pressure) @cname("JPH_SoftBodyMotionProperties_SetPressure");

<*
Update the position of the body while simulating (set to false for something that is attached to the static world).

Jolt: JPH::SoftBodyMotionProperties::GetUpdatePosition

C: `JPH_SoftBodyMotionProperties_GetUpdatePosition`
*>
extern fn bool SoftBodyMotionProperties.get_update_position(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetUpdatePosition");

<*
Update the position of the body while simulating (set to false for something that is attached to the static world).

Jolt: JPH::SoftBodyMotionProperties::mUpdatePosition (field)

C: `JPH_SoftBodyMotionProperties_SetUpdatePosition`
*>
extern fn void SoftBodyMotionProperties.set_update_position(SoftBodyMotionProperties* self, bool update_position) @cname("JPH_SoftBodyMotionProperties_SetUpdatePosition");

<*
If the faces in this soft body should be treated as double sided for the purpose of collision detection (ray cast / collide shape / cast shape).

Jolt: JPH::SoftBodyMotionProperties::GetFacesDoubleSided

C: `JPH_SoftBodyMotionProperties_GetFacesDoubleSided`
*>
extern fn bool SoftBodyMotionProperties.get_faces_double_sided(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetFacesDoubleSided");

<*
If the faces in this soft body should be treated as double sided for the purpose of collision detection (ray cast / collide shape / cast shape).

Jolt: JPH::SoftBodyMotionProperties::mFacesDoubleSided (field)

C: `JPH_SoftBodyMotionProperties_SetFacesDoubleSided`
*>
extern fn void SoftBodyMotionProperties.set_faces_double_sided(SoftBodyMotionProperties* self, bool faces_double_sided) @cname("JPH_SoftBodyMotionProperties_SetFacesDoubleSided");

<*
Global setting to turn on/off skin constraints.

Jolt: JPH::SoftBodyMotionProperties::GetEnableSkinConstraints

C: `JPH_SoftBodyMotionProperties_GetEnableSkinConstraints`
*>
extern fn bool SoftBodyMotionProperties.get_enable_skin_constraints(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetEnableSkinConstraints");

<*
If skin constraints are enabled.

Jolt: JPH::SoftBodyMotionProperties::mEnableSkinConstraints (field)

C: `JPH_SoftBodyMotionProperties_SetEnableSkinConstraints`
*>
extern fn void SoftBodyMotionProperties.set_enable_skin_constraints(SoftBodyMotionProperties* self, bool enabled) @cname("JPH_SoftBodyMotionProperties_SetEnableSkinConstraints");

<*
Multiplier applied to Skinned::mMaxDistance to allow tightening or loosening of the skin constraints. 0 to hard skin all vertices.

Jolt: JPH::SoftBodyMotionProperties::GetSkinnedMaxDistanceMultiplier

C: `JPH_SoftBodyMotionProperties_GetSkinnedMaxDistanceMultiplier`
*>
extern fn float SoftBodyMotionProperties.get_skinned_max_distance_multiplier(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetSkinnedMaxDistanceMultiplier");

<*
Multiplier applied to Skinned::mMaxDistance to allow tightening or loosening of the skin constraints.

Jolt: JPH::SoftBodyMotionProperties::mSkinnedMaxDistanceMultiplier (field)

C: `JPH_SoftBodyMotionProperties_SetSkinnedMaxDistanceMultiplier`
*>
extern fn void SoftBodyMotionProperties.set_skinned_max_distance_multiplier(SoftBodyMotionProperties* self, float multiplier) @cname("JPH_SoftBodyMotionProperties_SetSkinnedMaxDistanceMultiplier");

<*
How big the particles are, can be used to push the vertices a little bit away from the surface of other bodies to prevent z-fighting.

Jolt: JPH::SoftBodyMotionProperties::GetVertexRadius

C: `JPH_SoftBodyMotionProperties_GetVertexRadius`
*>
extern fn float SoftBodyMotionProperties.get_vertex_radius(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetVertexRadius");

<*
How big the particles are, can be used to push the vertices a little bit away from the surface of other bodies to prevent z-fighting.

Jolt: JPH::SoftBodyMotionProperties::mVertexRadius (field)

C: `JPH_SoftBodyMotionProperties_SetVertexRadius`
*>
extern fn void SoftBodyMotionProperties.set_vertex_radius(SoftBodyMotionProperties* self, float radius) @cname("JPH_SoftBodyMotionProperties_SetVertexRadius");

<*
Get local bounding box.

Jolt: JPH::SoftBodyMotionProperties::GetLocalBounds

C: `JPH_SoftBodyMotionProperties_GetLocalBounds`
*>
extern fn void SoftBodyMotionProperties.get_local_bounds(SoftBodyMotionProperties* self, AABox* result) @cname("JPH_SoftBodyMotionProperties_GetLocalBounds");

<*
Get the volume of the soft body. Note can become negative if the shape is inside out!.

Jolt: JPH::SoftBodyMotionProperties::GetVolume

C: `JPH_SoftBodyMotionProperties_GetVolume`
*>
extern fn float SoftBodyMotionProperties.get_volume(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetVolume");

<*
Calculate the total mass and inertia of this body based on the current state of the vertices.

Jolt: JPH::SoftBodyMotionProperties::CalculateMassAndInertia

C: `JPH_SoftBodyMotionProperties_CalculateMassAndInertia`
*>
extern fn void SoftBodyMotionProperties.calculate_mass_and_inertia(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_CalculateMassAndInertia");

<*
Returns the number of rod stretch/shear constraints in the soft body shared settings.

C: `JPH_SoftBodyMotionProperties_GetRodCount`
*>
extern fn uint SoftBodyMotionProperties.get_rod_count(SoftBodyMotionProperties* self) @cname("JPH_SoftBodyMotionProperties_GetRodCount");

<*
Access to the state of rods.

Jolt: JPH::SoftBodyMotionProperties::GetRodRotation

C: `JPH_SoftBodyMotionProperties_GetRodRotation`
*>
extern fn bool SoftBodyMotionProperties.get_rod_rotation(SoftBodyMotionProperties* self, uint index, Quat* result) @cname("JPH_SoftBodyMotionProperties_GetRodRotation");

<*
Gets the rod angular velocity.

Jolt: JPH::SoftBodyMotionProperties::GetRodAngularVelocity

C: `JPH_SoftBodyMotionProperties_GetRodAngularVelocity`
*>
extern fn bool SoftBodyMotionProperties.get_rod_angular_velocity(SoftBodyMotionProperties* self, uint index, Vec3* result) @cname("JPH_SoftBodyMotionProperties_GetRodAngularVelocity");

<*
Skin vertices to supplied joints, information is used by the skinned constraints.
Param inCenterOfMassTransform: Value of Body::GetCenterOfMassTransform().
Param inJointMatrices: The joint matrices must be expressed relative to inCenterOfMassTransform.
Param inNumJoints: Indicates how large the inJointMatrices array is (used only for validating out of bounds).
Param inHardSkinAll: Can be used to position all vertices on the skinned vertices and can be used to hard reset the soft body.
Param ioTempAllocator: Allocator.

Jolt: JPH::SoftBodyMotionProperties::SkinVertices

C: `JPH_SoftBodyMotionProperties_SkinVertices`
*>
extern fn void SoftBodyMotionProperties.skin_vertices(SoftBodyMotionProperties* self, RMat4* center_of_mass_transform, Mat4* joint_matrices, uint joint_count, bool hard_skin_all, TempAllocator* temp_allocator) @cname("JPH_SoftBodyMotionProperties_SkinVertices");

<*
This function allows you to update the soft body immediately without going through the PhysicsSystem.
This is useful if the soft body is teleported and needs to 'settle' or it can be used if a the soft body
is not added to the PhysicsSystem and needs to be updated manually. One reason for not adding it to the
PhysicsSystem is that you might want to update a soft body immediately after updating an animated object
that has the soft body attached to it. If the soft body is added to the PhysicsSystem it will be updated
by it, so calling this function will effectively update it twice. Note that when you use this function,
only the current thread will be used, whereas if you update through the PhysicsSystem, multiple threads may
be used.
Note that this will bypass any sleep checks. Since the dynamic objects that the soft body touches
will not move during this call, there can be simulation artifacts if you call this function multiple times
without running the physics simulation step.

Jolt: JPH::SoftBodyMotionProperties::CustomUpdate

C: `JPH_SoftBodyMotionProperties_CustomUpdate`
*>
extern fn void SoftBodyMotionProperties.custom_update(SoftBodyMotionProperties* self, float delta_time, Body* body, PhysicsSystem* system) @cname("JPH_SoftBodyMotionProperties_CustomUpdate");

<*
Returns the number of vertices in the soft body manifold.

C: `JPH_SoftBodyManifold_GetVertexCount`
*>
extern fn uint SoftBodyManifold.get_vertex_count(SoftBodyManifold* self) @cname("JPH_SoftBodyManifold_GetVertexCount");

<*
Writes the vertex at the given index and returns true if the index is valid.

C: `JPH_SoftBodyManifold_GetVertex`
*>
extern fn bool SoftBodyManifold.get_vertex(SoftBodyManifold* self, uint index, SoftBodyVertex* out_vertex) @cname("JPH_SoftBodyManifold_GetVertex");

<*
Check if a vertex has collided with something in this update.

Jolt: JPH::SoftBodyManifold::HasContact

C: `JPH_SoftBodyManifold_HasContact`
*>
extern fn bool SoftBodyManifold.has_contact(SoftBodyManifold* self, uint index) @cname("JPH_SoftBodyManifold_HasContact");

<*
Writes the local space contact point for the vertex at the given index and returns true if the vertex has a contact.

C: `JPH_SoftBodyManifold_GetLocalContactPoint`
*>
extern fn bool SoftBodyManifold.get_local_contact_point(SoftBodyManifold* self, uint index, Vec3* result) @cname("JPH_SoftBodyManifold_GetLocalContactPoint");

<*
Writes the world space contact point for the vertex at the given index and returns true if the vertex has a contact.

C: `JPH_SoftBodyManifold_GetWorldContactPoint`
*>
extern fn bool SoftBodyManifold.get_world_contact_point(SoftBodyManifold* self, Body* soft_body, uint index, RVec3* result) @cname("JPH_SoftBodyManifold_GetWorldContactPoint");

<*
Writes the contact normal in local space for the vertex at the given index and returns true if the vertex has a contact.

C: `JPH_SoftBodyManifold_GetContactNormal`
*>
extern fn bool SoftBodyManifold.get_contact_normal(SoftBodyManifold* self, uint index, Vec3* result) @cname("JPH_SoftBodyManifold_GetContactNormal");

<*
Writes the contact normal in world space for the vertex at the given index and returns true if the vertex has a contact.

C: `JPH_SoftBodyManifold_GetWorldContactNormal`
*>
extern fn bool SoftBodyManifold.get_world_contact_normal(SoftBodyManifold* self, Body* soft_body, uint index, Vec3* result) @cname("JPH_SoftBodyManifold_GetWorldContactNormal");

<*
Returns the ID of the body in contact with the vertex at the given index.

C: `JPH_SoftBodyManifold_GetContactBodyID`
*>
extern fn BodyID SoftBodyManifold.get_contact_body_id(SoftBodyManifold* self, uint index) @cname("JPH_SoftBodyManifold_GetContactBodyID");

<*
Returns the number of sensors that are in contact with the soft body.

C: `JPH_SoftBodyManifold_GetSensorContactCount`
*>
extern fn uint SoftBodyManifold.get_sensor_contact_count(SoftBodyManifold* self) @cname("JPH_SoftBodyManifold_GetSensorContactCount");

<*
Returns the body ID of the sensor contact at the given index.

C: `JPH_SoftBodyManifold_GetSensorContactBodyID`
*>
extern fn BodyID SoftBodyManifold.get_sensor_contact_body_id(SoftBodyManifold* self, uint index) @cname("JPH_SoftBodyManifold_GetSensorContactBodyID");

<*
Sets the C callback procedures used by soft body contact listeners.

C: `JPH_SoftBodyContactListener_SetProcs`
*>
extern fn void soft_body_contact_listener_set_procs(SoftBodyContactListener_Procs* procs) @cname("JPH_SoftBodyContactListener_SetProcs");

<*
A listener class that receives collision contact events for soft bodies against rigid bodies.
It can be registered with the PhysicsSystem.

C: `JPH_SoftBodyContactListener_Create`
*>
extern fn SoftBodyContactListener* soft_body_contact_listener_create(void* user_data) @cname("JPH_SoftBodyContactListener_Create");

<*
Destroys the SoftBodyContactListener instance.

C: `JPH_SoftBodyContactListener_Destroy`
*>
extern fn void SoftBodyContactListener.destroy(SoftBodyContactListener* self) @cname("JPH_SoftBodyContactListener_Destroy");
