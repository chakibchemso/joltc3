module jolt::physics::collision::shape;

import jolt::core;
import jolt::geometry;
import jolt::math;
import jolt::physics::body;
import jolt::renderer;

<*
Alias for `uint` (C: `JPH_SubShapeID`).
*>
alias SubShapeID = uint;

<*
Class that can construct shapes and that is serializable using the ObjectStream system.
Can be used to store shape data in 'uncooked' form (i.e. in a form that is still human readable and authorable).
Once the shape has been created using the Create() function, the data will be moved into the Shape class
in a form that is optimized for collision detection. After this, the ShapeSettings object is no longer needed
and can be destroyed. Each shape class has a derived class of the ShapeSettings object to store shape specific
data.
*>
typedef ShapeSettings = void;

<*
Class that constructs a ConvexShape (abstract)
*>
typedef ConvexShapeSettings = void;

<*
Class that constructs a SphereShape
*>
typedef SphereShapeSettings = void;

<*
Class that constructs a BoxShape
*>
typedef BoxShapeSettings = void;

<*
Class that constructs a PlaneShape
*>
typedef PlaneShapeSettings = void;

<*
Class that constructs a TriangleShape
*>
typedef TriangleShapeSettings = void;

<*
Class that constructs a CapsuleShape
*>
typedef CapsuleShapeSettings = void;

<*
Class that constructs a TaperedCapsuleShape
*>
typedef TaperedCapsuleShapeSettings = void;

<*
Class that constructs a CylinderShape
*>
typedef CylinderShapeSettings = void;

<*
Class that constructs a TaperedCylinderShape
*>
typedef TaperedCylinderShapeSettings = void;

<*
Class that constructs a ConvexHullShape
*>
typedef ConvexHullShapeSettings = void;

<*
Base class settings to construct a compound shape
*>
typedef CompoundShapeSettings = void;

<*
Class that constructs a StaticCompoundShape. Note that if you only want a compound of 1 shape, use a RotatedTranslatedShape instead.
*>
typedef StaticCompoundShapeSettings = void;

<*
Class that constructs a MutableCompoundShape.
*>
typedef MutableCompoundShapeSettings = void;

<*
Class that constructs a MeshShape
*>
typedef MeshShapeSettings = void;

<*
Class that constructs a HeightFieldShape
*>
typedef HeightFieldShapeSettings = void;

<*
Class that constructs a RotatedTranslatedShape
*>
typedef RotatedTranslatedShapeSettings = void;

<*
Class that constructs a ScaledShape
*>
typedef ScaledShapeSettings = void;

<*
Class that constructs an OffsetCenterOfMassShape
*>
typedef OffsetCenterOfMassShapeSettings = void;

<*
Class that constructs an EmptyShape
*>
typedef EmptyShapeSettings = void;

<*
Base class for all shapes (collision volume of a body). Defines a virtual interface for collision detection.
*>
typedef Shape = void;

<*
Base class for all convex shapes. Defines a virtual interface.
*>
typedef ConvexShape = void;

<*
A sphere, centered around the origin.
Note that it is implemented as a point with convex radius.
*>
typedef SphereShape = void;

<*
A box, centered around the origin
*>
typedef BoxShape = void;

<*
A plane shape. The negative half space is considered solid. Planes cannot be dynamic objects, only static or kinematic.
The plane is considered an infinite shape, but testing collision outside of its bounding box (defined by the half-extent parameter) will not return a collision result.
At the edge of the bounding box collision with the plane will be inconsistent. If you need something of a well defined size, a box shape may be better.
*>
typedef PlaneShape = void;

<*
A capsule, implemented as a line segment with convex radius
*>
typedef CapsuleShape = void;

<*
A cylinder
*>
typedef CylinderShape = void;

<*
A cylinder with different top and bottom radii
*>
typedef TaperedCylinderShape = void;

<*
A single triangle, not the most efficient way of creating a world filled with triangles but can be used as a query shape for example.
*>
typedef TriangleShape = void;

<*
A capsule with different top and bottom radii
*>
typedef TaperedCapsuleShape = void;

<*
A convex hull
*>
typedef ConvexHullShape = void;

<*
Base class for a compound shape
*>
typedef CompoundShape = void;

<*
A compound shape, sub shapes can be rotated and translated.
Sub shapes cannot be modified once the shape is constructed.
Shifts all child objects so that they're centered around the center of mass.
*>
typedef StaticCompoundShape = void;

<*
A compound shape, sub shapes can be rotated and translated.
This shape is optimized for adding / removing and changing the rotation / translation of sub shapes but is less efficient in querying.
Shifts all child objects so that they're centered around the center of mass (which needs to be kept up to date by calling AdjustCenterOfMass).
Note: If you're using MutableCompoundShape and are querying data while modifying the shape you'll have a race condition.
In this case it is best to create a new MutableCompoundShape using the Clone function. You replace the shape on a body using BodyInterface::SetShape.
If a query is still working on the old shape, it will have taken a reference and keep the old shape alive until the query finishes.
When you modify a MutableCompoundShape, beware that the SubShapeIDs of all other shapes can change. So be careful when storing SubShapeIDs.
*>
typedef MutableCompoundShape = void;

<*
A mesh shape, consisting of triangles. Mesh shapes are mostly used for static geometry.
They can be used by dynamic or kinematic objects but only if they don't collide with other mesh or heightfield shapes as those collisions are currently not supported.
Note that if you make a mesh shape a dynamic or kinematic object, you need to provide a mass yourself as mesh shapes don't need to form a closed hull so don't have a well defined volume from which the mass can be calculated.
*>
typedef MeshShape = void;

<*
A height field shape. Cannot be used as a dynamic object.
Note: If you're using HeightFieldShape and are querying data while modifying the shape you'll have a race condition.
In this case it is best to create a new HeightFieldShape using the Clone function. You replace the shape on a body using BodyInterface::SetShape.
If a query is still working on the old shape, it will have taken a reference and keep the old shape alive until the query finishes.
*>
typedef HeightFieldShape = void;

<*
Base class for shapes that decorate another shape with extra functionality (e.g. scale, translation etc.)
*>
typedef DecoratedShape = void;

<*
A rotated translated shape will rotate and translate a child shape.
Shifts the child object so that it is centered around the center of mass.
*>
typedef RotatedTranslatedShape = void;

<*
A shape that scales a child shape in local space of that shape. The scale can be non-uniform and can even turn it inside out when one or three components of the scale are negative.
*>
typedef ScaledShape = void;

<*
This shape will shift the center of mass of a child shape, it can e.g. be used to lower the center of mass of an unstable object like a boat to make it stable
*>
typedef OffsetCenterOfMassShape = void;

<*
An empty shape that has no volume and collides with nothing.
Possible use cases:
- As a placeholder for a shape that will be created later. E.g. if you first need to create a body and only then know what shape it will have.
- If you need a kinematic body to attach a constraint to, but you don't want the body to collide with anything.
Note that, if possible, you should also put your body in an ObjectLayer that doesn't collide with anything.
This ensures that collisions will be filtered out at broad phase level instead of at narrow phase level, this is more efficient.
*>
typedef EmptyShape = void;

<*
A helper class that contains cached information about a polyhedron vertex
*>
struct Point
{
	<*
	X coordinate of the point.
	*>
	float x;
	<*
	Y coordinate of the point.
	*>
	float y;
}

<*
A pair of bodies and their sub shape ID's. Can be used as a key in a map to find a contact point.
*>
struct SubShapeIDPair
{
	<*
	Body ID of the first body.
	*>
	BodyID body1_id;
	<*
	Sub shape ID on the first body.
	*>
	SubShapeID sub_shape_id1;
	<*
	Body ID of the second body.
	*>
	BodyID body2_id;
	<*
	Sub shape ID on the second body.
	*>
	SubShapeID sub_shape_id2;
}

<*
Face that is supporting during a collision.
*>
struct SupportingFace
{
	<*
	Number of vertices in the supporting face.
	*>
	uint count;
	<*
	Vertices of the supporting face.
	*>
	Vec3[32] vertices;
}

<*
Shapes are categorized in groups, each shape can return which group it belongs to through its Shape::GetType function.

Jolt: JPH::EShapeType
*>
constset ShapeType : int
{
	// Used by ConvexShape, all shapes that use the generic convex vs convex collision detection system (box, sphere, capsule, tapered capsule, cylinder, triangle)
	CONVEX = 0,
	// Used by CompoundShape
	COMPOUND = 1,
	// Used by DecoratedShape
	DECORATED = 2,
	// Used by MeshShape
	MESH = 3,
	// Used by HeightFieldShape
	HEIGHT_FIELD = 4,
	// Used by SoftBodyShape
	SOFT_BODY = 5,
	USER1 = 6,
	USER2 = 7,
	USER3 = 8,
	USER4 = 9,
	COUNT = 10,
	FORCE32 = 2147483647,
}

<*
This enumerates all shape types, each shape can return its type through Shape::GetSubType

Jolt: JPH::EShapeSubType
*>
constset ShapeSubType : int
{
	SPHERE = 0,
	BOX = 1,
	TRIANGLE = 2,
	CAPSULE = 3,
	TAPERED_CAPSULE = 4,
	CYLINDER = 5,
	CONVEX_HULL = 6,
	STATIC_COMPOUND = 7,
	MUTABLE_COMPOUND = 8,
	ROTATED_TRANSLATED = 9,
	SCALED = 10,
	OFFSET_CENTER_OF_MASS = 11,
	MESH = 12,
	HEIGHT_FIELD = 13,
	SOFT_BODY = 14,
	COUNT = 15,
	FORCE32 = 2147483647,
}

<*
C enum (C: `JPH_Mesh_Shape_BuildQuality`).

Jolt: JPH::EBuildQuality
*>
constset Mesh_Shape_BuildQuality : int
{
	// Favor runtime performance, takes more time to build the MeshShape but performs better
	FAVOR_RUNTIME_PERFORMANCE = 0,
	// Favor build speed, build the tree faster but the MeshShape will be slower
	FAVOR_BUILD_SPEED = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Destroys the ShapeSettings instance.

C: `JPH_ShapeSettings_Destroy`
*>
extern fn void ShapeSettings.destroy(ShapeSettings* self) @cname("JPH_ShapeSettings_Destroy");

<*
User data (to be used freely by the application).

Jolt: JPH::ShapeSettings::mUserData (field)

C: `JPH_ShapeSettings_GetUserData`
*>
extern fn ulong ShapeSettings.get_user_data(ShapeSettings* self) @cname("JPH_ShapeSettings_GetUserData");

<*
User data (to be used freely by the application).

Jolt: JPH::ShapeSettings::mUserData (field)

C: `JPH_ShapeSettings_SetUserData`
*>
extern fn void ShapeSettings.set_user_data(ShapeSettings* self, ulong user_data) @cname("JPH_ShapeSettings_SetUserData");

<*
Draw the shape at a particular location with a particular color (debugging purposes).

Jolt: JPH::Shape::Draw

C: `JPH_Shape_Draw`
*>
extern fn void Shape.draw(Shape* self, DebugRenderer* renderer, RMat4* center_of_mass_transform, Vec3* scale, Color color, bool use_material_colors, bool draw_wireframe) @cname("JPH_Shape_Draw");

<*
Destroys the Shape instance.

Jolt: JPH::Shape::Release

C: `JPH_Shape_Destroy`
*>
extern fn void Shape.destroy(Shape* self) @cname("JPH_Shape_Destroy");

<*
Get type.

Jolt: JPH::Shape::GetType

C: `JPH_Shape_GetType`
*>
extern fn ShapeType Shape.get_type(Shape* self) @cname("JPH_Shape_GetType");

<*
Gets the sub type.

Jolt: JPH::Shape::GetSubType

C: `JPH_Shape_GetSubType`
*>
extern fn ShapeSubType Shape.get_sub_type(Shape* self) @cname("JPH_Shape_GetSubType");

<*
User data (to be used freely by the application).

Jolt: JPH::Shape::GetUserData

C: `JPH_Shape_GetUserData`
*>
extern fn ulong Shape.get_user_data(Shape* self) @cname("JPH_Shape_GetUserData");

<*
Sets the user data.

Jolt: JPH::Shape::SetUserData

C: `JPH_Shape_SetUserData`
*>
extern fn void Shape.set_user_data(Shape* self, ulong user_data) @cname("JPH_Shape_SetUserData");

<*
Check if this shape can only be used to create a static body or if it can also be dynamic/kinematic.

Jolt: JPH::Shape::MustBeStatic

C: `JPH_Shape_MustBeStatic`
*>
extern fn bool Shape.must_be_static(Shape* self) @cname("JPH_Shape_MustBeStatic");

<*
All shapes are centered around their center of mass. This function returns the center of mass position that needs to be applied to transform the shape to where it was created.

Jolt: JPH::Shape::GetCenterOfMass

C: `JPH_Shape_GetCenterOfMass`
*>
extern fn void Shape.get_center_of_mass(Shape* self, Vec3* result) @cname("JPH_Shape_GetCenterOfMass");

<*
Get local bounding box including convex radius, this box is centered around the center of mass rather than the world transform.

Jolt: JPH::Shape::GetLocalBounds

C: `JPH_Shape_GetLocalBounds`
*>
extern fn void Shape.get_local_bounds(Shape* self, AABox* result) @cname("JPH_Shape_GetLocalBounds");

<*
Get the max number of sub shape ID bits that are needed to be able to address any leaf shape in this shape. Used mainly for checking that it is smaller or equal than SubShapeID::MaxBits.

Jolt: JPH::Shape::GetSubShapeIDBitsRecursive

C: `JPH_Shape_GetSubShapeIDBitsRecursive`
*>
extern fn uint Shape.get_sub_shape_id_bits_recursive(Shape* self) @cname("JPH_Shape_GetSubShapeIDBitsRecursive");

<*
Get world space bounds including convex radius.
This shape is scaled by inScale in local space first.
This function can be overridden to return a closer fitting world space bounding box, by default it will just transform what GetLocalBounds() returns.

Jolt: JPH::Shape::GetWorldSpaceBounds

C: `JPH_Shape_GetWorldSpaceBounds`
*>
extern fn void Shape.get_world_space_bounds(Shape* self, RMat4* center_of_mass_transform, Vec3* scale, AABox* result) @cname("JPH_Shape_GetWorldSpaceBounds");

<*
Returns the radius of the biggest sphere that fits entirely in the shape. In case this shape consists of multiple sub shapes, it returns the smallest sphere of the parts.
This can be used as a measure of how far the shape can be moved without risking going through geometry.

Jolt: JPH::Shape::GetInnerRadius

C: `JPH_Shape_GetInnerRadius`
*>
extern fn float Shape.get_inner_radius(Shape* self) @cname("JPH_Shape_GetInnerRadius");

<*
Calculate the mass and inertia of this shape.

Jolt: JPH::Shape::GetMassProperties

C: `JPH_Shape_GetMassProperties`
*>
extern fn void Shape.get_mass_properties(Shape* self, MassProperties* result) @cname("JPH_Shape_GetMassProperties");

<*
Get the leaf shape for a particular sub shape ID.
Param inSubShapeID: The full sub shape ID that indicates the path to the leaf shape
Param outRemainder: What remains of the sub shape ID after removing the path to the leaf shape (could e.g. refer to a triangle within a MeshShape)
Returns: The shape or null if the sub shape ID is invalid.

Jolt: JPH::Shape::GetLeafShape

C: `JPH_Shape_GetLeafShape`
*>
extern fn Shape* Shape.get_leaf_shape(Shape* self, SubShapeID sub_shape_id, SubShapeID* remainder) @cname("JPH_Shape_GetLeafShape");

<*
Get the material assigned to a particular sub shape ID.

Jolt: JPH::Shape::GetMaterial

C: `JPH_Shape_GetMaterial`
*>
extern fn PhysicsMaterial* Shape.get_material(Shape* self, SubShapeID sub_shape_id) @cname("JPH_Shape_GetMaterial");

<*
Get the surface normal of a particular sub shape ID and point on surface (all vectors are relative to center of mass for this shape).
Note: When you have a CollideShapeResult or ShapeCastResult you should use -mPenetrationAxis.Normalized() as contact normal as GetSurfaceNormal will only return face normals (and not vertex or edge normals).

Jolt: JPH::Shape::GetSurfaceNormal

C: `JPH_Shape_GetSurfaceNormal`
*>
extern fn void Shape.get_surface_normal(Shape* self, SubShapeID sub_shape_id, Vec3* local_position, Vec3* normal) @cname("JPH_Shape_GetSurfaceNormal");

<*
Get the vertices of the face that faces inDirection the most (includes any convex radius). Note that this function can only return faces of
convex shapes or triangles, which is why a sub shape ID to get to that leaf must be provided.
Param inSubShapeID: Sub shape ID of target shape
Param inDirection: Direction that the face should be facing (in local space to this shape)
Param inCenterOfMassTransform: Transform to transform outVertices with
Param inScale: Scale in local space of the shape (scales relative to its center of mass)
Param outVertices: Resulting face. The returned face can be empty if the shape doesn't have polygons to return (e.g. because it's a sphere). The face will be returned in world space.

Jolt: JPH::Shape::GetSupportingFace

C: `JPH_Shape_GetSupportingFace`
*>
extern fn void Shape.get_supporting_face(Shape* self, SubShapeID sub_shape_id, Vec3* direction, Vec3* scale, Mat4* center_of_mass_transform, SupportingFace* out_vertices) @cname("JPH_Shape_GetSupportingFace");

<*
< Volume of this shape (m^3). Note that for compound shapes the volume may be incorrect since child shapes can overlap which is not accounted for.

Jolt: JPH::Shape::GetVolume

C: `JPH_Shape_GetVolume`
*>
extern fn float Shape.get_volume(Shape* self) @cname("JPH_Shape_GetVolume");

<*
Test if inScale is a valid scale for this shape. Some shapes can only be scaled uniformly, compound shapes cannot handle shapes
being rotated and scaled (this would cause shearing), scale can never be zero. When the scale is invalid, the function will return false.

Here's a list of supported scales:
* SphereShape: Scale must be uniform (signs of scale are ignored).
* BoxShape: Any scale supported (signs of scale are ignored).
* TriangleShape: Any scale supported when convex radius is zero, otherwise only uniform scale supported.
* CapsuleShape: Scale must be uniform (signs of scale are ignored).
* TaperedCapsuleShape: Scale must be uniform (sign of Y scale can be used to flip the capsule).
* CylinderShape: Scale must be uniform in XZ plane, Y can scale independently (signs of scale are ignored).
* RotatedTranslatedShape: Scale must not cause shear in the child shape.
* CompoundShape: Scale must not cause shear in any of the child shapes.

Jolt: JPH::Shape::IsValidScale

C: `JPH_Shape_IsValidScale`
*>
extern fn bool Shape.is_valid_scale(Shape* self, Vec3* scale) @cname("JPH_Shape_IsValidScale");

<*
This function will make sure that if you wrap this shape in a ScaledShape that the scale is valid.
Note that this involves discarding components of the scale that are invalid, so the resulting scaled shape may be different than the requested scale.
Compare the return value of this function with the scale you passed in to detect major inconsistencies and possibly warn the user.
Param inScale: Local space scale for this shape.
Returns: Scale that can be used to wrap this shape in a ScaledShape. IsValidScale will return true for this scale.

Jolt: JPH::Shape::MakeScaleValid

C: `JPH_Shape_MakeScaleValid`
*>
extern fn void Shape.make_scale_valid(Shape* self, Vec3* scale, Vec3* result) @cname("JPH_Shape_MakeScaleValid");

<*
Scale this shape. Note that not all shapes support all scales, this will return a shape that matches the scale as accurately as possible. See Shape::IsValidScale for more information.
Param inScale: The scale to use for this shape (note: this scale is applied to the entire shape in the space it was created, most other functions apply the scale in the space of the leaf shapes and from the center of mass!).

Jolt: JPH::Shape::ScaleShape

C: `JPH_Shape_ScaleShape`
*>
extern fn Shape* Shape.scale_shape(Shape* self, Vec3* scale) @cname("JPH_Shape_ScaleShape");

<*
Cast a ray against this shape, returns true if it finds a hit closer than ioHit.mFraction and updates that fraction. Otherwise ioHit is left untouched and the function returns false.
Note that the ray should be relative to the center of mass of this shape (i.e. subtract Shape::GetCenterOfMass() from RayCast::mOrigin if you want to cast against the shape in the space it was created).
Convex objects will be treated as solid (meaning if the ray starts inside, you'll get a hit fraction of 0) and back face hits against triangles are returned.
If you want the surface normal of the hit use GetSurfaceNormal(ioHit.mSubShapeID2, inRay.GetPointOnRay(ioHit.mFraction)).

Jolt: JPH::Shape::CastRay

C: `JPH_Shape_CastRay`
*>
extern fn bool Shape.cast_ray(Shape* self, Vec3* origin, Vec3* direction, RayCastResult* hit) @cname("JPH_Shape_CastRay");

<*
Cast a ray against this shape. Allows returning multiple hits through ioCollector. Note that this version is more flexible but also slightly slower than the CastRay function that returns only a single hit.
If you want the surface normal of the hit use GetSurfaceNormal(collected sub shape ID, inRay.GetPointOnRay(collected faction)).

Jolt: JPH::Shape::CastRay

C: `JPH_Shape_CastRay2`
*>
extern fn bool Shape.cast_ray2(Shape* self, Vec3* origin, Vec3* direction, RayCastSettings* ray_cast_settings, CollisionCollectorType collector_type, CastRayResultCallback callback, void* user_data, ShapeFilter* shape_filter) @cname("JPH_Shape_CastRay2");

<*
Check if inPoint is inside this shape. For this tests all shapes are treated as if they were solid.
Note that inPoint should be relative to the center of mass of this shape (i.e. subtract Shape::GetCenterOfMass() from inPoint if you want to test against the shape in the space it was created).
For a mesh shape, this test will only provide sensible information if the mesh is a closed manifold.
For each shape that collides, ioCollector will receive a hit.

Jolt: JPH::Shape::CollidePoint

C: `JPH_Shape_CollidePoint`
*>
extern fn bool Shape.collide_point(Shape* self, Vec3* point, ShapeFilter* shape_filter) @cname("JPH_Shape_CollidePoint");

<*
Check if inPoint is inside this shape. For this tests all shapes are treated as if they were solid.
Note that inPoint should be relative to the center of mass of this shape (i.e. subtract Shape::GetCenterOfMass() from inPoint if you want to test against the shape in the space it was created).
For a mesh shape, this test will only provide sensible information if the mesh is a closed manifold.
For each shape that collides, ioCollector will receive a hit.

Jolt: JPH::Shape::CollidePoint

C: `JPH_Shape_CollidePoint2`
*>
extern fn bool Shape.collide_point2(Shape* self, Vec3* point, CollisionCollectorType collector_type, CollidePointResultCallback callback, void* user_data, ShapeFilter* shape_filter) @cname("JPH_Shape_CollidePoint2");

<*
Uniform density of the interior of the convex object (kg / m^3).

Jolt: JPH::ConvexShapeSettings::mDensity (field)

C: `JPH_ConvexShapeSettings_GetDensity`
*>
extern fn float ConvexShapeSettings.get_density(ConvexShapeSettings* self) @cname("JPH_ConvexShapeSettings_GetDensity");

<*
Set the density of the object in kg / m^3.

Jolt: JPH::ConvexShapeSettings::SetDensity

C: `JPH_ConvexShapeSettings_SetDensity`
*>
extern fn void ConvexShapeSettings.set_density(ConvexShapeSettings* self, float value) @cname("JPH_ConvexShapeSettings_SetDensity");

<*
Get density of the shape (kg / m^3).

Jolt: JPH::ConvexShape::GetDensity

C: `JPH_ConvexShape_GetDensity`
*>
extern fn float ConvexShape.get_density(ConvexShape* self) @cname("JPH_ConvexShape_GetDensity");

<*
Set density of the shape (kg / m^3).

Jolt: JPH::ConvexShape::SetDensity

C: `JPH_ConvexShape_SetDensity`
*>
extern fn void ConvexShape.set_density(ConvexShape* self, float in_density) @cname("JPH_ConvexShape_SetDensity");

<*
Create a box with half edge length inHalfExtent and convex radius inConvexRadius.
(internally the convex radius will be subtracted from the half extent so the total box will not grow with the convex radius).

Jolt: JPH::BoxShapeSettings::BoxShapeSettings (constructor)

C: `JPH_BoxShapeSettings_Create`
*>
extern fn BoxShapeSettings* box_shape_settings_create(Vec3* half_extent, float convex_radius) @cname("JPH_BoxShapeSettings_Create");

<*
Creates the shape described by these settings.

Jolt: JPH::BoxShapeSettings::Create

C: `JPH_BoxShapeSettings_CreateShape`
*>
extern fn BoxShape* BoxShapeSettings.create_shape(BoxShapeSettings* self) @cname("JPH_BoxShapeSettings_CreateShape");

<*
Create a box with half edge length inHalfExtent and convex radius inConvexRadius.
(internally the convex radius will be subtracted from the half extent so the total box will not grow with the convex radius).

Jolt: JPH::BoxShape::BoxShape (constructor)

C: `JPH_BoxShape_Create`
*>
extern fn BoxShape* box_shape_create(Vec3* half_extent, float convex_radius) @cname("JPH_BoxShape_Create");

<*
Get half extent of box.

Jolt: JPH::BoxShape::GetHalfExtent

C: `JPH_BoxShape_GetHalfExtent`
*>
extern fn void BoxShape.get_half_extent(BoxShape* self, Vec3* half_extent) @cname("JPH_BoxShape_GetHalfExtent");

<*
Get the convex radius of this box.

Jolt: JPH::BoxShape::GetConvexRadius

C: `JPH_BoxShape_GetConvexRadius`
*>
extern fn float BoxShape.get_convex_radius(BoxShape* self) @cname("JPH_BoxShape_GetConvexRadius");

<*
Create a sphere with radius inRadius.

Jolt: JPH::SphereShapeSettings::SphereShapeSettings (constructor)

C: `JPH_SphereShapeSettings_Create`
*>
extern fn SphereShapeSettings* sphere_shape_settings_create(float radius) @cname("JPH_SphereShapeSettings_Create");

<*
Creates the shape described by these settings.

Jolt: JPH::SphereShapeSettings::Create

C: `JPH_SphereShapeSettings_CreateShape`
*>
extern fn SphereShape* SphereShapeSettings.create_shape(SphereShapeSettings* self) @cname("JPH_SphereShapeSettings_CreateShape");

<*
Gets the radius.

C: `JPH_SphereShapeSettings_GetRadius`
*>
extern fn float SphereShapeSettings.get_radius(SphereShapeSettings* self) @cname("JPH_SphereShapeSettings_GetRadius");

<*
Sets the radius.

C: `JPH_SphereShapeSettings_SetRadius`
*>
extern fn void SphereShapeSettings.set_radius(SphereShapeSettings* self, float radius) @cname("JPH_SphereShapeSettings_SetRadius");

<*
Create a sphere with radius inRadius.

Jolt: JPH::SphereShape::SphereShape (constructor)

C: `JPH_SphereShape_Create`
*>
extern fn SphereShape* sphere_shape_create(float radius) @cname("JPH_SphereShape_Create");

<*
Radius of the sphere.

Jolt: JPH::SphereShape::GetRadius

C: `JPH_SphereShape_GetRadius`
*>
extern fn float SphereShape.get_radius(SphereShape* self) @cname("JPH_SphereShape_GetRadius");

<*
Create a plane shape.

Jolt: JPH::PlaneShapeSettings::PlaneShapeSettings (constructor)

C: `JPH_PlaneShapeSettings_Create`
*>
extern fn PlaneShapeSettings* plane_shape_settings_create(Plane* plane, PhysicsMaterial* material, float half_extent) @cname("JPH_PlaneShapeSettings_Create");

<*
Creates the shape described by these settings.

Jolt: JPH::PlaneShapeSettings::Create

C: `JPH_PlaneShapeSettings_CreateShape`
*>
extern fn PlaneShape* PlaneShapeSettings.create_shape(PlaneShapeSettings* self) @cname("JPH_PlaneShapeSettings_CreateShape");

<*
Constructor.

Jolt: JPH::PlaneShape::PlaneShape (constructor)

C: `JPH_PlaneShape_Create`
*>
extern fn PlaneShape* plane_shape_create(Plane* plane, PhysicsMaterial* material, float half_extent) @cname("JPH_PlaneShape_Create");

<*
Get the plane.

Jolt: JPH::PlaneShape::GetPlane

C: `JPH_PlaneShape_GetPlane`
*>
extern fn void PlaneShape.get_plane(PlaneShape* self, Plane* result) @cname("JPH_PlaneShape_GetPlane");

<*
Get the half-extent of the bounding box of the plane.

Jolt: JPH::PlaneShape::GetHalfExtent

C: `JPH_PlaneShape_GetHalfExtent`
*>
extern fn float PlaneShape.get_half_extent(PlaneShape* self) @cname("JPH_PlaneShape_GetHalfExtent");

<*
Create a triangle with points (inV1, inV2, inV3) (counter clockwise) and convex radius inConvexRadius.
Note that the convex radius is currently only used for shape vs shape collision, for all other purposes the triangle is infinitely thin.

Jolt: JPH::TriangleShapeSettings::TriangleShapeSettings (constructor)

C: `JPH_TriangleShapeSettings_Create`
*>
extern fn TriangleShapeSettings* triangle_shape_settings_create(Vec3* v1, Vec3* v2, Vec3* v3, float convex_radius) @cname("JPH_TriangleShapeSettings_Create");

<*
Creates the shape described by these settings.

C: `JPH_TriangleShapeSettings_CreateShape`
*>
extern fn TriangleShape* TriangleShapeSettings.create_shape(TriangleShapeSettings* self) @cname("JPH_TriangleShapeSettings_CreateShape");

<*
Create a triangle with points (inV1, inV2, inV3) (counter clockwise) and convex radius inConvexRadius.
Note that the convex radius is currently only used for shape vs shape collision, for all other purposes the triangle is infinitely thin.

Jolt: JPH::TriangleShape::TriangleShape (constructor)

C: `JPH_TriangleShape_Create`
*>
extern fn TriangleShape* triangle_shape_create(Vec3* v1, Vec3* v2, Vec3* v3, float convex_radius) @cname("JPH_TriangleShape_Create");

<*
Convex radius.

Jolt: JPH::TriangleShape::GetConvexRadius

C: `JPH_TriangleShape_GetConvexRadius`
*>
extern fn float TriangleShape.get_convex_radius(TriangleShape* self) @cname("JPH_TriangleShape_GetConvexRadius");

<*
Get the vertices of the triangle.

Jolt: JPH::TriangleShape::GetVertex1

C: `JPH_TriangleShape_GetVertex1`
*>
extern fn void TriangleShape.get_vertex1(TriangleShape* self, Vec3* result) @cname("JPH_TriangleShape_GetVertex1");

<*
Gets the vertex.

Jolt: JPH::TriangleShape::GetVertex2

C: `JPH_TriangleShape_GetVertex2`
*>
extern fn void TriangleShape.get_vertex2(TriangleShape* self, Vec3* result) @cname("JPH_TriangleShape_GetVertex2");

<*
Gets the vertex.

Jolt: JPH::TriangleShape::GetVertex3

C: `JPH_TriangleShape_GetVertex3`
*>
extern fn void TriangleShape.get_vertex3(TriangleShape* self, Vec3* result) @cname("JPH_TriangleShape_GetVertex3");

<*
Create a capsule centered around the origin with one sphere cap at (0, -inHalfHeightOfCylinder, 0) and the other at (0, inHalfHeightOfCylinder, 0).

Jolt: JPH::CapsuleShapeSettings::CapsuleShapeSettings (constructor)

C: `JPH_CapsuleShapeSettings_Create`
*>
extern fn CapsuleShapeSettings* capsule_shape_settings_create(float half_height_of_cylinder, float radius) @cname("JPH_CapsuleShapeSettings_Create");

<*
Create a shape according to the settings specified by this object.
Note when mHalfHeightOfCylinder is 0, this will create a SphereShape instead of a CapsuleShape.

Jolt: JPH::CapsuleShapeSettings::Create

C: `JPH_CapsuleShapeSettings_CreateShape`
*>
extern fn CapsuleShape* CapsuleShapeSettings.create_shape(CapsuleShapeSettings* self) @cname("JPH_CapsuleShapeSettings_CreateShape");

<*
Create a capsule centered around the origin with one sphere cap at (0, -inHalfHeightOfCylinder, 0) and the other at (0, inHalfHeightOfCylinder, 0).

Jolt: JPH::CapsuleShape::CapsuleShape (constructor)

C: `JPH_CapsuleShape_Create`
*>
extern fn CapsuleShape* capsule_shape_create(float half_height_of_cylinder, float radius) @cname("JPH_CapsuleShape_Create");

<*
Radius of the cylinder.

Jolt: JPH::CapsuleShape::GetRadius

C: `JPH_CapsuleShape_GetRadius`
*>
extern fn float CapsuleShape.get_radius(CapsuleShape* self) @cname("JPH_CapsuleShape_GetRadius");

<*
Get half of the height of the cylinder.

Jolt: JPH::CapsuleShape::GetHalfHeightOfCylinder

C: `JPH_CapsuleShape_GetHalfHeightOfCylinder`
*>
extern fn float CapsuleShape.get_half_height_of_cylinder(CapsuleShape* self) @cname("JPH_CapsuleShape_GetHalfHeightOfCylinder");

<*
Create a shape centered around the origin with one top at (0, -inHalfHeight, 0) and the other at (0, inHalfHeight, 0) and radius inRadius.
(internally the convex radius will be subtracted from the cylinder the total cylinder will not grow with the convex radius, but the edges of the cylinder will be rounded a bit).

Jolt: JPH::CylinderShapeSettings::CylinderShapeSettings (constructor)

C: `JPH_CylinderShapeSettings_Create`
*>
extern fn CylinderShapeSettings* cylinder_shape_settings_create(float half_height, float radius, float convex_radius) @cname("JPH_CylinderShapeSettings_Create");

<*
Creates the shape described by these settings.

Jolt: JPH::CylinderShapeSettings::Create

C: `JPH_CylinderShapeSettings_CreateShape`
*>
extern fn CylinderShape* CylinderShapeSettings.create_shape(CylinderShapeSettings* self) @cname("JPH_CylinderShapeSettings_CreateShape");

<*
Create a shape centered around the origin with one top at (0, -inHalfHeight, 0) and the other at (0, inHalfHeight, 0) and radius inRadius.
(internally the convex radius will be subtracted from the cylinder the total cylinder will not grow with the convex radius, but the edges of the cylinder will be rounded a bit).

Jolt: JPH::CylinderShape::CylinderShape (constructor)

C: `JPH_CylinderShape_Create`
*>
extern fn CylinderShape* cylinder_shape_create(float half_height, float radius) @cname("JPH_CylinderShape_Create");

<*
Get radius of cylinder.

Jolt: JPH::CylinderShape::GetRadius

C: `JPH_CylinderShape_GetRadius`
*>
extern fn float CylinderShape.get_radius(CylinderShape* self) @cname("JPH_CylinderShape_GetRadius");

<*
Get half height of cylinder.

Jolt: JPH::CylinderShape::GetHalfHeight

C: `JPH_CylinderShape_GetHalfHeight`
*>
extern fn float CylinderShape.get_half_height(CylinderShape* self) @cname("JPH_CylinderShape_GetHalfHeight");

<*
Create a tapered cylinder centered around the origin with bottom at (0, -inHalfHeightOfTaperedCylinder, 0) with radius inBottomRadius and top at (0, inHalfHeightOfTaperedCylinder, 0) with radius inTopRadius.

Jolt: JPH::TaperedCylinderShapeSettings::TaperedCylinderShapeSettings (constructor)

C: `JPH_TaperedCylinderShapeSettings_Create`
*>
extern fn TaperedCylinderShapeSettings* tapered_cylinder_shape_settings_create(float half_height_of_tapered_cylinder, float top_radius, float bottom_radius, float convex_radius, PhysicsMaterial* material) @cname("JPH_TaperedCylinderShapeSettings_Create");

<*
Create a shape according to the settings specified by this object.
Note that this will return a CylinderShape if top and bottom radii are equal.

Jolt: JPH::TaperedCylinderShapeSettings::Create

C: `JPH_TaperedCylinderShapeSettings_CreateShape`
*>
extern fn TaperedCylinderShape* TaperedCylinderShapeSettings.create_shape(TaperedCylinderShapeSettings* self) @cname("JPH_TaperedCylinderShapeSettings_CreateShape");

<*
Get top radius of the tapered cylinder.

Jolt: JPH::TaperedCylinderShape::GetTopRadius

C: `JPH_TaperedCylinderShape_GetTopRadius`
*>
extern fn float TaperedCylinderShape.get_top_radius(TaperedCylinderShape* self) @cname("JPH_TaperedCylinderShape_GetTopRadius");

<*
Get bottom radius of the tapered cylinder.

Jolt: JPH::TaperedCylinderShape::GetBottomRadius

C: `JPH_TaperedCylinderShape_GetBottomRadius`
*>
extern fn float TaperedCylinderShape.get_bottom_radius(TaperedCylinderShape* self) @cname("JPH_TaperedCylinderShape_GetBottomRadius");

<*
Get convex radius of the tapered cylinder.

Jolt: JPH::TaperedCylinderShape::GetConvexRadius

C: `JPH_TaperedCylinderShape_GetConvexRadius`
*>
extern fn float TaperedCylinderShape.get_convex_radius(TaperedCylinderShape* self) @cname("JPH_TaperedCylinderShape_GetConvexRadius");

<*
Get half height of the tapered cylinder.

Jolt: JPH::TaperedCylinderShape::GetHalfHeight

C: `JPH_TaperedCylinderShape_GetHalfHeight`
*>
extern fn float TaperedCylinderShape.get_half_height(TaperedCylinderShape* self) @cname("JPH_TaperedCylinderShape_GetHalfHeight");

<*
Create a convex hull from inPoints and maximum convex radius inMaxConvexRadius, the radius is automatically lowered if the hull requires it.
(internally this will be subtracted so the total size will not grow with the convex radius).

Jolt: JPH::ConvexHullShapeSettings::ConvexHullShapeSettings (constructor)

C: `JPH_ConvexHullShapeSettings_Create`
*>
extern fn ConvexHullShapeSettings* convex_hull_shape_settings_create(Vec3* points, uint points_count, float max_convex_radius) @cname("JPH_ConvexHullShapeSettings_Create");

<*
Creates the shape described by these settings.

Jolt: JPH::ConvexHullShapeSettings::Create

C: `JPH_ConvexHullShapeSettings_CreateShape`
*>
extern fn ConvexHullShape* ConvexHullShapeSettings.create_shape(ConvexHullShapeSettings* self) @cname("JPH_ConvexHullShapeSettings_CreateShape");

<*
Get the number of vertices in this convex hull.

Jolt: JPH::ConvexHullShape::GetNumPoints

C: `JPH_ConvexHullShape_GetNumPoints`
*>
extern fn uint ConvexHullShape.get_num_points(ConvexHullShape* self) @cname("JPH_ConvexHullShape_GetNumPoints");

<*
Get a vertex of this convex hull relative to the center of mass.

Jolt: JPH::ConvexHullShape::GetPoint

C: `JPH_ConvexHullShape_GetPoint`
*>
extern fn void ConvexHullShape.get_point(ConvexHullShape* self, uint index, Vec3* result) @cname("JPH_ConvexHullShape_GetPoint");

<*
Get the number of faces in this convex hull.

Jolt: JPH::ConvexHullShape::GetNumFaces

C: `JPH_ConvexHullShape_GetNumFaces`
*>
extern fn uint ConvexHullShape.get_num_faces(ConvexHullShape* self) @cname("JPH_ConvexHullShape_GetNumFaces");

<*
Get the number of vertices in a face.

Jolt: JPH::ConvexHullShape::GetNumVerticesInFace

C: `JPH_ConvexHullShape_GetNumVerticesInFace`
*>
extern fn uint ConvexHullShape.get_num_vertices_in_face(ConvexHullShape* self, uint face_index) @cname("JPH_ConvexHullShape_GetNumVerticesInFace");

<*
Get the vertices indices of a face
Param inFaceIndex: Index of the face.
Param inMaxVertices: Maximum number of vertices to return.
Param outVertices: Array of vertices indices, must be at least inMaxVertices in size, the vertices are returned in counter clockwise order and the positions can be obtained using GetPoint(index).
Returns: Number of vertices in face, if this is bigger than inMaxVertices, not all vertices were retrieved.

Jolt: JPH::ConvexHullShape::GetFaceVertices

C: `JPH_ConvexHullShape_GetFaceVertices`
*>
extern fn uint ConvexHullShape.get_face_vertices(ConvexHullShape* self, uint face_index, uint max_vertices, uint* vertices) @cname("JPH_ConvexHullShape_GetFaceVertices");

<*
Create a mesh shape.

Jolt: JPH::MeshShapeSettings::MeshShapeSettings (constructor)

C: `JPH_MeshShapeSettings_Create`
*>
extern fn MeshShapeSettings* mesh_shape_settings_create(Triangle* triangles, uint triangle_count) @cname("JPH_MeshShapeSettings_Create");

<*
Create a mesh shape.

Jolt: JPH::MeshShapeSettings::MeshShapeSettings (constructor)

C: `JPH_MeshShapeSettings_Create2`
*>
extern fn MeshShapeSettings* mesh_shape_settings_create2(Vec3* vertices, uint vertices_count, IndexedTriangle* triangles, uint triangle_count) @cname("JPH_MeshShapeSettings_Create2");

<*
Maximum number of triangles in each leaf of the axis aligned box tree. This is a balance between memory and performance. Can be in the range [1, MeshShape::MaxTrianglesPerLeaf].
Sensible values are between 4 (for better performance) and 8 (for less memory usage).

Jolt: JPH::MeshShapeSettings::mMaxTrianglesPerLeaf (field)

C: `JPH_MeshShapeSettings_GetMaxTrianglesPerLeaf`
*>
extern fn uint MeshShapeSettings.get_max_triangles_per_leaf(MeshShapeSettings* self) @cname("JPH_MeshShapeSettings_GetMaxTrianglesPerLeaf");

<*
Maximum number of triangles in each leaf of the axis aligned box tree. This is a balance between memory and performance. Can be in the range [1, MeshShape::MaxTrianglesPerLeaf].
Sensible values are between 4 (for better performance) and 8 (for less memory usage).

Jolt: JPH::MeshShapeSettings::mMaxTrianglesPerLeaf (field)

C: `JPH_MeshShapeSettings_SetMaxTrianglesPerLeaf`
*>
extern fn void MeshShapeSettings.set_max_triangles_per_leaf(MeshShapeSettings* self, uint value) @cname("JPH_MeshShapeSettings_SetMaxTrianglesPerLeaf");

<*
Cosine of the threshold angle (if the angle between the two triangles is bigger than this, the edge is active, note that a concave edge is always inactive).
Setting this value too small can cause ghost collisions with edges, setting it too big can cause depenetration artifacts (objects not depenetrating quickly).
Valid ranges are between cos(0 degrees) and cos(90 degrees). The default value is cos(5 degrees).
Negative values will make all edges active and causes EActiveEdgeMode::CollideOnlyWithActive to behave as EActiveEdgeMode::CollideWithAll.
This speeds up the build process but will require all bodies that can interact with the mesh to use BodyCreationSettings::mEnhancedInternalEdgeRemoval = true.

Jolt: JPH::MeshShapeSettings::mActiveEdgeCosThresholdAngle (field)

C: `JPH_MeshShapeSettings_GetActiveEdgeCosThresholdAngle`
*>
extern fn float MeshShapeSettings.get_active_edge_cos_threshold_angle(MeshShapeSettings* self) @cname("JPH_MeshShapeSettings_GetActiveEdgeCosThresholdAngle");

<*
Cosine of the threshold angle (if the angle between the two triangles is bigger than this, the edge is active, note that a concave edge is always inactive).
Setting this value too small can cause ghost collisions with edges, setting it too big can cause depenetration artifacts (objects not depenetrating quickly).
Valid ranges are between cos(0 degrees) and cos(90 degrees). The default value is cos(5 degrees).
Negative values will make all edges active and causes EActiveEdgeMode::CollideOnlyWithActive to behave as EActiveEdgeMode::CollideWithAll.
This speeds up the build process but will require all bodies that can interact with the mesh to use BodyCreationSettings::mEnhancedInternalEdgeRemoval = true.

Jolt: JPH::MeshShapeSettings::mActiveEdgeCosThresholdAngle (field)

C: `JPH_MeshShapeSettings_SetActiveEdgeCosThresholdAngle`
*>
extern fn void MeshShapeSettings.set_active_edge_cos_threshold_angle(MeshShapeSettings* self, float value) @cname("JPH_MeshShapeSettings_SetActiveEdgeCosThresholdAngle");

<*
When true, we store the user data coming from Triangle::mUserData or IndexedTriangle::mUserData in the mesh shape.
This can be used to store additional data like the original index of the triangle in the mesh.
Can be retrieved using MeshShape::GetTriangleUserData.
Turning this on increases the memory used by the MeshShape by roughly 25%.

Jolt: JPH::MeshShapeSettings::mPerTriangleUserData (field)

C: `JPH_MeshShapeSettings_GetPerTriangleUserData`
*>
extern fn bool MeshShapeSettings.get_per_triangle_user_data(MeshShapeSettings* self) @cname("JPH_MeshShapeSettings_GetPerTriangleUserData");

<*
When true, we store the user data coming from Triangle::mUserData or IndexedTriangle::mUserData in the mesh shape.
This can be used to store additional data like the original index of the triangle in the mesh.
Can be retrieved using MeshShape::GetTriangleUserData.
Turning this on increases the memory used by the MeshShape by roughly 25%.

Jolt: JPH::MeshShapeSettings::mPerTriangleUserData (field)

C: `JPH_MeshShapeSettings_SetPerTriangleUserData`
*>
extern fn void MeshShapeSettings.set_per_triangle_user_data(MeshShapeSettings* self, bool value) @cname("JPH_MeshShapeSettings_SetPerTriangleUserData");

<*
Determines the quality of the tree building process.

Jolt: JPH::MeshShapeSettings::mBuildQuality (field)

C: `JPH_MeshShapeSettings_GetBuildQuality`
*>
extern fn Mesh_Shape_BuildQuality MeshShapeSettings.get_build_quality(MeshShapeSettings* self) @cname("JPH_MeshShapeSettings_GetBuildQuality");

<*
Determines the quality of the tree building process.

Jolt: JPH::MeshShapeSettings::mBuildQuality (field)

C: `JPH_MeshShapeSettings_SetBuildQuality`
*>
extern fn void MeshShapeSettings.set_build_quality(MeshShapeSettings* self, Mesh_Shape_BuildQuality value) @cname("JPH_MeshShapeSettings_SetBuildQuality");

<*
Sanitize the mesh data. Remove duplicate and degenerate triangles. This is called automatically when constructing the MeshShapeSettings with a list of (indexed-) triangles.

Jolt: JPH::MeshShapeSettings::Sanitize

C: `JPH_MeshShapeSettings_Sanitize`
*>
extern fn void MeshShapeSettings.sanitize(MeshShapeSettings* self) @cname("JPH_MeshShapeSettings_Sanitize");

<*
Creates the shape described by these settings.

Jolt: JPH::MeshShapeSettings::Create

C: `JPH_MeshShapeSettings_CreateShape`
*>
extern fn MeshShape* MeshShapeSettings.create_shape(MeshShapeSettings* self) @cname("JPH_MeshShapeSettings_CreateShape");

<*
Gets the triangle user data.

Jolt: JPH::MeshShape::GetTriangleUserData

C: `JPH_MeshShape_GetTriangleUserData`
*>
extern fn uint MeshShape.get_triangle_user_data(MeshShape* self, SubShapeID id) @cname("JPH_MeshShape_GetTriangleUserData");

<*
Create a height field shape of inSampleCount * inSampleCount vertices.
The height field is a surface defined by: inOffset + inScale * (x, inSamples[y * inSampleCount + x], y).
where x and y are integers in the range x and y e [0, inSampleCount - 1].
inSampleCount: inSampleCount / mBlockSize must be minimally 2 and a power of 2 is the most efficient in terms of performance and storage.
inSamples: inSampleCount^2 vertices.
inMaterialIndices: (inSampleCount - 1)^2 indices that index into inMaterialList.

Jolt: JPH::HeightFieldShapeSettings::HeightFieldShapeSettings (constructor)

C: `JPH_HeightFieldShapeSettings_Create`
*>
extern fn HeightFieldShapeSettings* height_field_shape_settings_create(float* samples, Vec3* offset, Vec3* scale, uint sample_count, char* material_indices) @cname("JPH_HeightFieldShapeSettings_Create");

<*
Determine the minimal and maximal value of mHeightSamples (will ignore cNoCollisionValue)
Param outMinValue: The minimal value of mHeightSamples or FLT_MAX if no samples have collision
Param outMaxValue: The maximal value of mHeightSamples or -FLT_MAX if no samples have collision
Param outQuantizationScale: (value - outMinValue) * outQuantizationScale quantizes a height sample to 16 bits.

Jolt: JPH::HeightFieldShapeSettings::DetermineMinAndMaxSample

C: `JPH_HeightFieldShapeSettings_DetermineMinAndMaxSample`
*>
extern fn void HeightFieldShapeSettings.determine_min_and_max_sample(HeightFieldShapeSettings* self, float* p_out_min_value, float* p_out_max_value, float* p_out_quantization_scale) @cname("JPH_HeightFieldShapeSettings_DetermineMinAndMaxSample");

<*
Given mBlockSize, mSampleCount and mHeightSamples, calculate the amount of bits needed to stay below absolute error inMaxError
Param inMaxError: Maximum allowed error in mHeightSamples after compression (note that this does not take mScale.Y into account)
Returns: Needed bits per sample in the range [1, 16].

Jolt: JPH::HeightFieldShapeSettings::CalculateBitsPerSampleForError

C: `JPH_HeightFieldShapeSettings_CalculateBitsPerSampleForError`
*>
extern fn uint HeightFieldShapeSettings.calculate_bits_per_sample_for_error(HeightFieldShapeSettings* self, float max_error) @cname("JPH_HeightFieldShapeSettings_CalculateBitsPerSampleForError");

<*
The height field is a surface defined by: mOffset + mScale * (x, mHeightSamples[y * mSampleCount + x], y).
where x and y are integers in the range x and y e [0, mSampleCount - 1].

Jolt: JPH::HeightFieldShapeSettings::mOffset (field)

C: `JPH_HeightFieldShapeSettings_GetOffset`
*>
extern fn void HeightFieldShapeSettings.get_offset(HeightFieldShapeSettings* self, Vec3* result) @cname("JPH_HeightFieldShapeSettings_GetOffset");

<*
The height field is a surface defined by: mOffset + mScale * (x, mHeightSamples[y * mSampleCount + x], y).
where x and y are integers in the range x and y e [0, mSampleCount - 1].

Jolt: JPH::HeightFieldShapeSettings::mOffset (field)

C: `JPH_HeightFieldShapeSettings_SetOffset`
*>
extern fn void HeightFieldShapeSettings.set_offset(HeightFieldShapeSettings* self, Vec3* value) @cname("JPH_HeightFieldShapeSettings_SetOffset");

<*
Gets the scale.

C: `JPH_HeightFieldShapeSettings_GetScale`
*>
extern fn void HeightFieldShapeSettings.get_scale(HeightFieldShapeSettings* self, Vec3* result) @cname("JPH_HeightFieldShapeSettings_GetScale");

<*
Sets the scale.

C: `JPH_HeightFieldShapeSettings_SetScale`
*>
extern fn void HeightFieldShapeSettings.set_scale(HeightFieldShapeSettings* self, Vec3* value) @cname("JPH_HeightFieldShapeSettings_SetScale");

<*
Gets the sample count.

C: `JPH_HeightFieldShapeSettings_GetSampleCount`
*>
extern fn uint HeightFieldShapeSettings.get_sample_count(HeightFieldShapeSettings* self) @cname("JPH_HeightFieldShapeSettings_GetSampleCount");

<*
Sets the sample count.

C: `JPH_HeightFieldShapeSettings_SetSampleCount`
*>
extern fn void HeightFieldShapeSettings.set_sample_count(HeightFieldShapeSettings* self, uint value) @cname("JPH_HeightFieldShapeSettings_SetSampleCount");

<*
Artificial minimal value of mHeightSamples, used for compression and can be used to update the terrain after creating with lower height values. If there are any lower values in mHeightSamples, this value will be ignored.

Jolt: JPH::HeightFieldShapeSettings::mMinHeightValue (field)

C: `JPH_HeightFieldShapeSettings_GetMinHeightValue`
*>
extern fn float HeightFieldShapeSettings.get_min_height_value(HeightFieldShapeSettings* self) @cname("JPH_HeightFieldShapeSettings_GetMinHeightValue");

<*
Artificial minimal value of mHeightSamples, used for compression and can be used to update the terrain after creating with lower height values. If there are any lower values in mHeightSamples, this value will be ignored.

Jolt: JPH::HeightFieldShapeSettings::mMinHeightValue (field)

C: `JPH_HeightFieldShapeSettings_SetMinHeightValue`
*>
extern fn void HeightFieldShapeSettings.set_min_height_value(HeightFieldShapeSettings* self, float value) @cname("JPH_HeightFieldShapeSettings_SetMinHeightValue");

<*
Artificial maximum value of mHeightSamples, used for compression and can be used to update the terrain after creating with higher height values. If there are any higher values in mHeightSamples, this value will be ignored.

Jolt: JPH::HeightFieldShapeSettings::mMaxHeightValue (field)

C: `JPH_HeightFieldShapeSettings_GetMaxHeightValue`
*>
extern fn float HeightFieldShapeSettings.get_max_height_value(HeightFieldShapeSettings* self) @cname("JPH_HeightFieldShapeSettings_GetMaxHeightValue");

<*
Artificial maximum value of mHeightSamples, used for compression and can be used to update the terrain after creating with higher height values. If there are any higher values in mHeightSamples, this value will be ignored.

Jolt: JPH::HeightFieldShapeSettings::mMaxHeightValue (field)

C: `JPH_HeightFieldShapeSettings_SetMaxHeightValue`
*>
extern fn void HeightFieldShapeSettings.set_max_height_value(HeightFieldShapeSettings* self, float value) @cname("JPH_HeightFieldShapeSettings_SetMaxHeightValue");

<*
The heightfield is divided in blocks of mBlockSize * mBlockSize * 2 triangles and the acceleration structure culls blocks only,
bigger block sizes reduce memory consumption but also reduce query performance. Valid values are [2, 8], does not need to be
a power of 2. Note that at run-time we'll perform one more grid subdivision, so the effective block size is half of what is provided here.

Jolt: JPH::HeightFieldShapeSettings::mBlockSize (field)

C: `JPH_HeightFieldShapeSettings_GetBlockSize`
*>
extern fn uint HeightFieldShapeSettings.get_block_size(HeightFieldShapeSettings* self) @cname("JPH_HeightFieldShapeSettings_GetBlockSize");

<*
The heightfield is divided in blocks of mBlockSize * mBlockSize * 2 triangles and the acceleration structure culls blocks only,
bigger block sizes reduce memory consumption but also reduce query performance. Valid values are [2, 8], does not need to be
a power of 2. Note that at run-time we'll perform one more grid subdivision, so the effective block size is half of what is provided here.

Jolt: JPH::HeightFieldShapeSettings::mBlockSize (field)

C: `JPH_HeightFieldShapeSettings_SetBlockSize`
*>
extern fn void HeightFieldShapeSettings.set_block_size(HeightFieldShapeSettings* self, uint value) @cname("JPH_HeightFieldShapeSettings_SetBlockSize");

<*
How many bits per sample to use to compress the height field. Can be in the range [1, 16].
Note that each sample is compressed relative to the min/max value of its block of mBlockSize * mBlockSize samples so the effective precision is higher.
Also note that increasing mBlockSize saves more memory than reducing the amount of bits per sample.

Jolt: JPH::HeightFieldShapeSettings::mBitsPerSample (field)

C: `JPH_HeightFieldShapeSettings_GetBitsPerSample`
*>
extern fn uint HeightFieldShapeSettings.get_bits_per_sample(HeightFieldShapeSettings* self) @cname("JPH_HeightFieldShapeSettings_GetBitsPerSample");

<*
How many bits per sample to use to compress the height field. Can be in the range [1, 16].
Note that each sample is compressed relative to the min/max value of its block of mBlockSize * mBlockSize samples so the effective precision is higher.
Also note that increasing mBlockSize saves more memory than reducing the amount of bits per sample.

Jolt: JPH::HeightFieldShapeSettings::mBitsPerSample (field)

C: `JPH_HeightFieldShapeSettings_SetBitsPerSample`
*>
extern fn void HeightFieldShapeSettings.set_bits_per_sample(HeightFieldShapeSettings* self, uint value) @cname("JPH_HeightFieldShapeSettings_SetBitsPerSample");

<*
Cosine of the threshold angle (if the angle between the two triangles is bigger than this, the edge is active, note that a concave edge is always inactive).
Setting this value too small can cause ghost collisions with edges, setting it too big can cause depenetration artifacts (objects not depenetrating quickly).
Valid ranges are between cos(0 degrees) and cos(90 degrees). The default value is cos(5 degrees).

Jolt: JPH::HeightFieldShapeSettings::mActiveEdgeCosThresholdAngle (field)

C: `JPH_HeightFieldShapeSettings_GetActiveEdgeCosThresholdAngle`
*>
extern fn float HeightFieldShapeSettings.get_active_edge_cos_threshold_angle(HeightFieldShapeSettings* self) @cname("JPH_HeightFieldShapeSettings_GetActiveEdgeCosThresholdAngle");

<*
Cosine of the threshold angle (if the angle between the two triangles is bigger than this, the edge is active, note that a concave edge is always inactive).
Setting this value too small can cause ghost collisions with edges, setting it too big can cause depenetration artifacts (objects not depenetrating quickly).
Valid ranges are between cos(0 degrees) and cos(90 degrees). The default value is cos(5 degrees).

Jolt: JPH::HeightFieldShapeSettings::mActiveEdgeCosThresholdAngle (field)

C: `JPH_HeightFieldShapeSettings_SetActiveEdgeCosThresholdAngle`
*>
extern fn void HeightFieldShapeSettings.set_active_edge_cos_threshold_angle(HeightFieldShapeSettings* self, float value) @cname("JPH_HeightFieldShapeSettings_SetActiveEdgeCosThresholdAngle");

<*
Creates the shape described by these settings.

Jolt: JPH::HeightFieldShapeSettings::Create

C: `JPH_HeightFieldShapeSettings_CreateShape`
*>
extern fn HeightFieldShape* HeightFieldShapeSettings.create_shape(HeightFieldShapeSettings* self) @cname("JPH_HeightFieldShapeSettings_CreateShape");

<*
Get the size of the height field. Note that this will always be rounded up to the nearest multiple of GetBlockSize().

Jolt: JPH::HeightFieldShape::GetSampleCount

C: `JPH_HeightFieldShape_GetSampleCount`
*>
extern fn uint HeightFieldShape.get_sample_count(HeightFieldShape* self) @cname("JPH_HeightFieldShape_GetSampleCount");

<*
Get the size of a block.

Jolt: JPH::HeightFieldShape::GetBlockSize

C: `JPH_HeightFieldShape_GetBlockSize`
*>
extern fn uint HeightFieldShape.get_block_size(HeightFieldShape* self) @cname("JPH_HeightFieldShape_GetBlockSize");

<*
Overload to get the material at a particular location.

Jolt: JPH::HeightFieldShape::GetMaterial

C: `JPH_HeightFieldShape_GetMaterial`
*>
extern fn PhysicsMaterial* HeightFieldShape.get_material(HeightFieldShape* self, uint x, uint y) @cname("JPH_HeightFieldShape_GetMaterial");

<*
Get height field position at sampled location (inX, inY).
where inX and inY are integers in the range inX e [0, mSampleCount - 1] and inY e [0, mSampleCount - 1].

Jolt: JPH::HeightFieldShape::GetPosition

C: `JPH_HeightFieldShape_GetPosition`
*>
extern fn void HeightFieldShape.get_position(HeightFieldShape* self, uint x, uint y, Vec3* result) @cname("JPH_HeightFieldShape_GetPosition");

<*
Check if height field at sampled location (inX, inY) has collision (has a hole or not).

Jolt: JPH::HeightFieldShape::IsNoCollision

C: `JPH_HeightFieldShape_IsNoCollision`
*>
extern fn bool HeightFieldShape.is_no_collision(HeightFieldShape* self, uint x, uint y) @cname("JPH_HeightFieldShape_IsNoCollision");

<*
Projects inLocalPosition (a point in the space of the shape) along the Y axis onto the surface and returns it in outSurfacePosition.
When there is no surface position (because of a hole or because the point is outside the heightfield) the function will return false.

Jolt: JPH::HeightFieldShape::ProjectOntoSurface

C: `JPH_HeightFieldShape_ProjectOntoSurface`
*>
extern fn bool HeightFieldShape.project_onto_surface(HeightFieldShape* self, Vec3* local_position, Vec3* out_surface_position, SubShapeID* out_sub_shape_id) @cname("JPH_HeightFieldShape_ProjectOntoSurface");

<*
Get the range of height values that this height field can encode. Can be used to determine the allowed range when setting the height values with SetHeights.

Jolt: JPH::HeightFieldShape::GetMinHeightValue

C: `JPH_HeightFieldShape_GetMinHeightValue`
*>
extern fn float HeightFieldShape.get_min_height_value(HeightFieldShape* self) @cname("JPH_HeightFieldShape_GetMinHeightValue");

<*
Gets the max height value.

Jolt: JPH::HeightFieldShape::GetMaxHeightValue

C: `JPH_HeightFieldShape_GetMaxHeightValue`
*>
extern fn float HeightFieldShape.get_max_height_value(HeightFieldShape* self) @cname("JPH_HeightFieldShape_GetMaxHeightValue");

<*
Create a tapered capsule centered around the origin with one sphere cap at (0, -inHalfHeightOfTaperedCylinder, 0) with radius inBottomRadius and the other at (0, inHalfHeightOfTaperedCylinder, 0) with radius inTopRadius.

Jolt: JPH::TaperedCapsuleShapeSettings::TaperedCapsuleShapeSettings (constructor)

C: `JPH_TaperedCapsuleShapeSettings_Create`
*>
extern fn TaperedCapsuleShapeSettings* tapered_capsule_shape_settings_create(float half_height_of_tapered_cylinder, float top_radius, float bottom_radius) @cname("JPH_TaperedCapsuleShapeSettings_Create");

<*
Create a shape according to the settings specified by this object.
Note that when one sphere fully contains the other sphere, this will return a RotatedTranslatedShape with a SphereShape, or a SphereShape if mHalfHeightOfTaperedCylinder is 0.

Jolt: JPH::TaperedCapsuleShapeSettings::Create

C: `JPH_TaperedCapsuleShapeSettings_CreateShape`
*>
extern fn TaperedCapsuleShape* TaperedCapsuleShapeSettings.create_shape(TaperedCapsuleShapeSettings* self) @cname("JPH_TaperedCapsuleShapeSettings_CreateShape");

<*
Get top radius of the tapered capsule.

Jolt: JPH::TaperedCapsuleShape::GetTopRadius

C: `JPH_TaperedCapsuleShape_GetTopRadius`
*>
extern fn float TaperedCapsuleShape.get_top_radius(TaperedCapsuleShape* self) @cname("JPH_TaperedCapsuleShape_GetTopRadius");

<*
Get bottom radius of the tapered capsule.

Jolt: JPH::TaperedCapsuleShape::GetBottomRadius

C: `JPH_TaperedCapsuleShape_GetBottomRadius`
*>
extern fn float TaperedCapsuleShape.get_bottom_radius(TaperedCapsuleShape* self) @cname("JPH_TaperedCapsuleShape_GetBottomRadius");

<*
Get half height between the top and bottom sphere center.

Jolt: JPH::TaperedCapsuleShape::GetHalfHeight

C: `JPH_TaperedCapsuleShape_GetHalfHeight`
*>
extern fn float TaperedCapsuleShape.get_half_height(TaperedCapsuleShape* self) @cname("JPH_TaperedCapsuleShape_GetHalfHeight");

<*
Add a shape to the compound.

Jolt: JPH::CompoundShapeSettings::AddShape

C: `JPH_CompoundShapeSettings_AddShape`
*>
extern fn void CompoundShapeSettings.add_shape(CompoundShapeSettings* self, Vec3* position, Quat* rotation, ShapeSettings* shape_settings, uint user_data) @cname("JPH_CompoundShapeSettings_AddShape");

<*
Add a shape to the compound.

Jolt: JPH::CompoundShapeSettings::AddShape

C: `JPH_CompoundShapeSettings_AddShape2`
*>
extern fn void CompoundShapeSettings.add_shape2(CompoundShapeSettings* self, Vec3* position, Quat* rotation, Shape* shape, uint user_data) @cname("JPH_CompoundShapeSettings_AddShape2");

<*
Get the total number of sub shapes.

Jolt: JPH::CompoundShape::GetNumSubShapes

C: `JPH_CompoundShape_GetNumSubShapes`
*>
extern fn uint CompoundShape.get_num_sub_shapes(CompoundShape* self) @cname("JPH_CompoundShape_GetNumSubShapes");

<*
Access to a particular sub shape.

Jolt: JPH::CompoundShape::GetSubShape

C: `JPH_CompoundShape_GetSubShape`
*>
extern fn void CompoundShape.get_sub_shape(CompoundShape* self, uint index, Shape** sub_shape, Vec3* position_com, Quat* rotation, uint* user_data) @cname("JPH_CompoundShape_GetSubShape");

<*
Convert SubShapeID to sub shape index
Param inSubShapeID: Sub shape id that indicates the leaf shape relative to this shape
Param outRemainder: This is the sub shape ID for the sub shape of the compound after popping off the index
Returns: The index of the sub shape of this compound.

Jolt: JPH::CompoundShape::GetSubShapeIndexFromID

C: `JPH_CompoundShape_GetSubShapeIndexFromID`
*>
extern fn uint CompoundShape.get_sub_shape_index_from_id(CompoundShape* self, SubShapeID id, SubShapeID* remainder) @cname("JPH_CompoundShape_GetSubShapeIndexFromID");

<*
Class that constructs a StaticCompoundShape. Note that if you only want a compound of 1 shape, use a RotatedTranslatedShape instead.

Jolt: JPH::StaticCompoundShapeSettings::StaticCompoundShapeSettings (constructor)

C: `JPH_StaticCompoundShapeSettings_Create`
*>
extern fn StaticCompoundShapeSettings* static_compound_shape_settings_create() @cname("JPH_StaticCompoundShapeSettings_Create");

<*
Constructor.

Jolt: JPH::StaticCompoundShape::StaticCompoundShape (constructor)

C: `JPH_StaticCompoundShape_Create`
*>
extern fn StaticCompoundShape* static_compound_shape_create(StaticCompoundShapeSettings* settings) @cname("JPH_StaticCompoundShape_Create");

<*
Class that constructs a MutableCompoundShape.

Jolt: JPH::MutableCompoundShapeSettings::MutableCompoundShapeSettings (constructor)

C: `JPH_MutableCompoundShapeSettings_Create`
*>
extern fn MutableCompoundShapeSettings* mutable_compound_shape_settings_create() @cname("JPH_MutableCompoundShapeSettings_Create");

<*
Constructor.

Jolt: JPH::MutableCompoundShape::MutableCompoundShape (constructor)

C: `JPH_MutableCompoundShape_Create`
*>
extern fn MutableCompoundShape* mutable_compound_shape_create(MutableCompoundShapeSettings* settings) @cname("JPH_MutableCompoundShape_Create");

<*
Adding a new shape.
Beware this can create a race condition if you're running collision queries in parallel. See class documentation for more information.
Param inPosition: The position of the new shape
Param inRotation: The orientation of the new shape
Param inShape: The shape to add
Param inUserData: User data that will be stored with the shape and can be retrieved using GetCompoundUserData
Param inIndex: Index where to insert the shape, UINT_MAX to add to the end
Returns: The index of the newly added shape.

Jolt: JPH::MutableCompoundShape::AddShape

C: `JPH_MutableCompoundShape_AddShape`
*>
extern fn uint MutableCompoundShape.add_shape(MutableCompoundShape* self, Vec3* position, Quat* rotation, Shape* child, uint user_data, uint index) @cname("JPH_MutableCompoundShape_AddShape");

<*
Remove a shape by index.
Beware this can create a race condition if you're running collision queries in parallel. See class documentation for more information.

Jolt: JPH::MutableCompoundShape::RemoveShape

C: `JPH_MutableCompoundShape_RemoveShape`
*>
extern fn void MutableCompoundShape.remove_shape(MutableCompoundShape* self, uint index) @cname("JPH_MutableCompoundShape_RemoveShape");

<*
Modify the position / orientation of a shape.
Beware this can create a race condition if you're running collision queries in parallel. See class documentation for more information.

Jolt: JPH::MutableCompoundShape::ModifyShape

C: `JPH_MutableCompoundShape_ModifyShape`
*>
extern fn void MutableCompoundShape.modify_shape(MutableCompoundShape* self, uint index, Vec3* position, Quat* rotation) @cname("JPH_MutableCompoundShape_ModifyShape");

<*
Modify the position / orientation and shape at the same time.
Beware this can create a race condition if you're running collision queries in parallel. See class documentation for more information.

Jolt: JPH::MutableCompoundShape::ModifyShape

C: `JPH_MutableCompoundShape_ModifyShape2`
*>
extern fn void MutableCompoundShape.modify_shape2(MutableCompoundShape* self, uint index, Vec3* position, Quat* rotation, Shape* new_shape) @cname("JPH_MutableCompoundShape_ModifyShape2");

<*
Recalculate the center of mass and shift all objects so they're centered around it
(this needs to be done of dynamic bodies and if the center of mass changes significantly due to adding / removing / repositioning sub shapes or else the simulation will look unnatural)
Note that after adjusting the center of mass of an object you need to call BodyInterface::NotifyShapeChanged and Constraint::NotifyShapeChanged on the relevant bodies / constraints.
Beware this can create a race condition if you're running collision queries in parallel. See class documentation for more information.

Jolt: JPH::MutableCompoundShape::AdjustCenterOfMass

C: `JPH_MutableCompoundShape_AdjustCenterOfMass`
*>
extern fn void MutableCompoundShape.adjust_center_of_mass(MutableCompoundShape* self) @cname("JPH_MutableCompoundShape_AdjustCenterOfMass");

<*
Access to the decorated inner shape.

Jolt: JPH::DecoratedShape::GetInnerShape

C: `JPH_DecoratedShape_GetInnerShape`
*>
extern fn Shape* DecoratedShape.get_inner_shape(DecoratedShape* self) @cname("JPH_DecoratedShape_GetInnerShape");

<*
Construct with shape settings, can be serialized.

Jolt: JPH::RotatedTranslatedShapeSettings::RotatedTranslatedShapeSettings (constructor)

C: `JPH_RotatedTranslatedShapeSettings_Create`
*>
extern fn RotatedTranslatedShapeSettings* rotated_translated_shape_settings_create(Vec3* position, Quat* rotation, ShapeSettings* shape_settings) @cname("JPH_RotatedTranslatedShapeSettings_Create");

<*
Construct with shape settings, can be serialized.

Jolt: JPH::RotatedTranslatedShapeSettings::RotatedTranslatedShapeSettings (constructor)

C: `JPH_RotatedTranslatedShapeSettings_Create2`
*>
extern fn RotatedTranslatedShapeSettings* rotated_translated_shape_settings_create2(Vec3* position, Quat* rotation, Shape* shape) @cname("JPH_RotatedTranslatedShapeSettings_Create2");

<*
Creates the shape described by these settings.

Jolt: JPH::RotatedTranslatedShapeSettings::Create

C: `JPH_RotatedTranslatedShapeSettings_CreateShape`
*>
extern fn RotatedTranslatedShape* RotatedTranslatedShapeSettings.create_shape(RotatedTranslatedShapeSettings* self) @cname("JPH_RotatedTranslatedShapeSettings_CreateShape");

<*
Constructor.

Jolt: JPH::RotatedTranslatedShape::RotatedTranslatedShape (constructor)

C: `JPH_RotatedTranslatedShape_Create`
*>
extern fn RotatedTranslatedShape* rotated_translated_shape_create(Vec3* position, Quat* rotation, Shape* shape) @cname("JPH_RotatedTranslatedShape_Create");

<*
Access the translation that has been applied to the inner shape.

Jolt: JPH::RotatedTranslatedShape::GetPosition

C: `JPH_RotatedTranslatedShape_GetPosition`
*>
extern fn void RotatedTranslatedShape.get_position(RotatedTranslatedShape* self, Vec3* position) @cname("JPH_RotatedTranslatedShape_GetPosition");

<*
Access the rotation that is applied to the inner shape.

Jolt: JPH::RotatedTranslatedShape::GetRotation

C: `JPH_RotatedTranslatedShape_GetRotation`
*>
extern fn void RotatedTranslatedShape.get_rotation(RotatedTranslatedShape* self, Quat* rotation) @cname("JPH_RotatedTranslatedShape_GetRotation");

<*
Constructor that decorates another shape with a scale.

Jolt: JPH::ScaledShapeSettings::ScaledShapeSettings (constructor)

C: `JPH_ScaledShapeSettings_Create`
*>
extern fn ScaledShapeSettings* scaled_shape_settings_create(ShapeSettings* shape_settings, Vec3* scale) @cname("JPH_ScaledShapeSettings_Create");

<*
Constructor that decorates another shape with a scale.

Jolt: JPH::ScaledShapeSettings::ScaledShapeSettings (constructor)

C: `JPH_ScaledShapeSettings_Create2`
*>
extern fn ScaledShapeSettings* scaled_shape_settings_create2(Shape* shape, Vec3* scale) @cname("JPH_ScaledShapeSettings_Create2");

<*
Creates the shape described by these settings.

C: `JPH_ScaledShapeSettings_CreateShape`
*>
extern fn ScaledShape* ScaledShapeSettings.create_shape(ScaledShapeSettings* self) @cname("JPH_ScaledShapeSettings_CreateShape");

<*
Constructor that decorates another shape with a scale.

Jolt: JPH::ScaledShape::ScaledShape (constructor)

C: `JPH_ScaledShape_Create`
*>
extern fn ScaledShape* scaled_shape_create(Shape* shape, Vec3* scale) @cname("JPH_ScaledShape_Create");

<*
Get the scale.

Jolt: JPH::ScaledShape::GetScale

C: `JPH_ScaledShape_GetScale`
*>
extern fn void ScaledShape.get_scale(ScaledShape* self, Vec3* result) @cname("JPH_ScaledShape_GetScale");

<*
Construct with shape settings, can be serialized.

Jolt: JPH::OffsetCenterOfMassShapeSettings::OffsetCenterOfMassShapeSettings (constructor)

C: `JPH_OffsetCenterOfMassShapeSettings_Create`
*>
extern fn OffsetCenterOfMassShapeSettings* offset_center_of_mass_shape_settings_create(Vec3* offset, ShapeSettings* shape_settings) @cname("JPH_OffsetCenterOfMassShapeSettings_Create");

<*
Construct with shape settings, can be serialized.

Jolt: JPH::OffsetCenterOfMassShapeSettings::OffsetCenterOfMassShapeSettings (constructor)

C: `JPH_OffsetCenterOfMassShapeSettings_Create2`
*>
extern fn OffsetCenterOfMassShapeSettings* offset_center_of_mass_shape_settings_create2(Vec3* offset, Shape* shape) @cname("JPH_OffsetCenterOfMassShapeSettings_Create2");

<*
Creates the shape described by these settings.

Jolt: JPH::OffsetCenterOfMassShapeSettings::Create

C: `JPH_OffsetCenterOfMassShapeSettings_CreateShape`
*>
extern fn OffsetCenterOfMassShape* OffsetCenterOfMassShapeSettings.create_shape(OffsetCenterOfMassShapeSettings* self) @cname("JPH_OffsetCenterOfMassShapeSettings_CreateShape");

<*
Constructor.

Jolt: JPH::OffsetCenterOfMassShape::OffsetCenterOfMassShape (constructor)

C: `JPH_OffsetCenterOfMassShape_Create`
*>
extern fn OffsetCenterOfMassShape* offset_center_of_mass_shape_create(Vec3* offset, Shape* shape) @cname("JPH_OffsetCenterOfMassShape_Create");

<*
Access the offset that is applied to the center of mass.

Jolt: JPH::OffsetCenterOfMassShape::GetOffset

C: `JPH_OffsetCenterOfMassShape_GetOffset`
*>
extern fn void OffsetCenterOfMassShape.get_offset(OffsetCenterOfMassShape* self, Vec3* result) @cname("JPH_OffsetCenterOfMassShape_GetOffset");

<*
Class that constructs an EmptyShape.

C: `JPH_EmptyShapeSettings_Create`
*>
extern fn EmptyShapeSettings* empty_shape_settings_create(Vec3* center_of_mass) @cname("JPH_EmptyShapeSettings_Create");

<*
Creates the shape described by these settings.

Jolt: JPH::EmptyShapeSettings::Create

C: `JPH_EmptyShapeSettings_CreateShape`
*>
extern fn EmptyShape* EmptyShapeSettings.create_shape(EmptyShapeSettings* self) @cname("JPH_EmptyShapeSettings_CreateShape");
