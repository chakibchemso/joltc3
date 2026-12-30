module jolt::geometry;

import jolt::math;

<*
An infinite plane described by the formula X . Normal + Constant = 0.
*>
struct Plane
{
	<*
	Normal vector of the plane.
	*>
	Vec3 normal;
	<*
	Signed distance from the origin to the plane along its normal.
	*>
	float distance;
}

<*
Axis aligned box
*>
struct AABox
{
	<*
	Bounding box min and max
	*>
	Vec3 min;
	<*
	Maximum corner of the bounding box.
	*>
	Vec3 max;
}

<*
Class that holds the information of one triangle
*>
struct Triangle
{
	<*
	First vertex of the triangle.
	*>
	Vec3 v1;
	<*
	Second vertex of the triangle.
	*>
	Vec3 v2;
	<*
	Third vertex of the triangle.
	*>
	Vec3 v3;
	<*
	Index of the material assigned to the triangle.
	*>
	uint material_index;
}

<*
Triangle with 32-bit indices
*>
struct IndexedTriangleNoMaterial
{
	<*
	Index of the first vertex.
	*>
	uint i1;
	<*
	Index of the second vertex.
	*>
	uint i2;
	<*
	Index of the third vertex.
	*>
	uint i3;
}

<*
Triangle with 32-bit indices and material index
*>
struct IndexedTriangle
{
	<*
	Index of the first vertex.
	*>
	uint i1;
	<*
	Index of the second vertex.
	*>
	uint i2;
	<*
	Index of the third vertex.
	*>
	uint i3;
	<*
	Index of the material assigned to the triangle.
	*>
	uint material_index;
	<*
	User data that can be used for anything by the application, e.g. for tracking the original index of the triangle
	*>
	uint user_data;
}
