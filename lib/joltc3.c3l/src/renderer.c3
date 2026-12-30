module jolt::renderer;

import jolt::core;
import jolt::geometry;
import jolt::math;

<*
Simple triangle renderer for debugging purposes.
Inherit from this class to provide your own implementation.
Implement the following virtual functions:
- DrawLine
- DrawTriangle
- DrawText3D
- CreateTriangleBatch
- DrawGeometry
Make sure you call Initialize() from the constructor of your implementation.
The CreateTriangleBatch is used to prepare a batch of triangles to be drawn by a single DrawGeometry call,
which means that Jolt can render a complex scene much more efficiently than when each triangle in that scene would have been drawn through DrawTriangle.
Note that an implementation that implements CreateTriangleBatch and DrawGeometry is provided by DebugRendererSimple which can be used to start quickly.
*>
typedef DebugRenderer = void;

<*
Callback function type for the draw_line procedure of DebugRenderer_Procs (C: `JPH_DebugRenderer_Procs.DrawLine`).
*>
alias DebugRenderer_ProcsDrawLineFn = fn void(void* user_data, RVec3* from, RVec3* to, Color color);
<*
Callback function type for the draw_triangle procedure of DebugRenderer_Procs (C: `JPH_DebugRenderer_Procs.DrawTriangle`).
*>
alias DebugRenderer_ProcsDrawTriangleFn = fn void(void* user_data, RVec3* v1, RVec3* v2, RVec3* v3, Color color, DebugRenderer_CastShadow cast_shadow);
<*
Callback function type for the draw_text3_d procedure of DebugRenderer_Procs (C: `JPH_DebugRenderer_Procs.DrawText3D`).
*>
alias DebugRenderer_ProcsDrawText3DFn = fn void(void* user_data, RVec3* position, char* str, Color color, float height);
<*
Simple triangle renderer for debugging purposes.
Inherit from this class to provide your own implementation.
Implement the following virtual functions:
- DrawLine
- DrawTriangle
- DrawText3D
- CreateTriangleBatch
- DrawGeometry
Make sure you call Initialize() from the constructor of your implementation.
The CreateTriangleBatch is used to prepare a batch of triangles to be drawn by a single DrawGeometry call,
which means that Jolt can render a complex scene much more efficiently than when each triangle in that scene would have been drawn through DrawTriangle.
Note that an implementation that implements CreateTriangleBatch and DrawGeometry is provided by DebugRendererSimple which can be used to start quickly.
*>
struct DebugRenderer_Procs
{
	<*
	Draw line
	*>
	DebugRenderer_ProcsDrawLineFn draw_line;
	<*
	Draw a single back face culled triangle
	*>
	DebugRenderer_ProcsDrawTriangleFn draw_triangle;
	<*
	Draw text
	*>
	DebugRenderer_ProcsDrawText3DFn draw_text3_d;
}

<*
Enum that determines if a shadow should be cast or not

Jolt: JPH::ECastShadow
*>
constset DebugRenderer_CastShadow : int
{
	// This shape should cast a shadow
	ON = 0,
	// This shape should not cast a shadow
	OFF = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Determines how triangles are drawn

Jolt: JPH::EDrawMode
*>
constset DebugRenderer_DrawMode : int
{
	// Draw as a solid shape
	SOLID = 0,
	// Draw as wireframe
	WIREFRAME = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Sets the C callback procedures used by debug renderers.

C: `JPH_DebugRenderer_SetProcs`
*>
extern fn void debug_renderer_set_procs(DebugRenderer_Procs* procs) @cname("JPH_DebugRenderer_SetProcs");

<*
Constructor.

Jolt: JPH::DebugRenderer::DebugRenderer (constructor)

C: `JPH_DebugRenderer_Create`
*>
extern fn DebugRenderer* debug_renderer_create(void* user_data) @cname("JPH_DebugRenderer_Create");

<*
Destroys the DebugRenderer instance.

C: `JPH_DebugRenderer_Destroy`
*>
extern fn void DebugRenderer.destroy(DebugRenderer* self) @cname("JPH_DebugRenderer_Destroy");

<*
Call once after frame is complete. Releases unused dynamically generated geometry assets.

Jolt: JPH::DebugRenderer::NextFrame

C: `JPH_DebugRenderer_NextFrame`
*>
extern fn void DebugRenderer.next_frame(DebugRenderer* self) @cname("JPH_DebugRenderer_NextFrame");

<*
Sets the camera position used by the debug renderer.

C: `JPH_DebugRenderer_SetCameraPos`
*>
extern fn void DebugRenderer.set_camera_pos(DebugRenderer* self, RVec3* position) @cname("JPH_DebugRenderer_SetCameraPos");

<*
Draw line.

Jolt: JPH::DebugRenderer::DrawLine

C: `JPH_DebugRenderer_DrawLine`
*>
extern fn void DebugRenderer.draw_line(DebugRenderer* self, RVec3* from, RVec3* to, Color color) @cname("JPH_DebugRenderer_DrawLine");

<*
Draw wireframe box.

Jolt: JPH::DebugRenderer::DrawWireBox

C: `JPH_DebugRenderer_DrawWireBox`
*>
extern fn void DebugRenderer.draw_wire_box(DebugRenderer* self, AABox* box, Color color) @cname("JPH_DebugRenderer_DrawWireBox");

<*
Draw wireframe box.

Jolt: JPH::DebugRenderer::DrawWireBox

C: `JPH_DebugRenderer_DrawWireBox2`
*>
extern fn void DebugRenderer.draw_wire_box2(DebugRenderer* self, RMat4* matrix, AABox* box, Color color) @cname("JPH_DebugRenderer_DrawWireBox2");

<*
Draw a marker on a position.

Jolt: JPH::DebugRenderer::DrawMarker

C: `JPH_DebugRenderer_DrawMarker`
*>
extern fn void DebugRenderer.draw_marker(DebugRenderer* self, RVec3* position, Color color, float size) @cname("JPH_DebugRenderer_DrawMarker");

<*
Draw an arrow.

Jolt: JPH::DebugRenderer::DrawArrow

C: `JPH_DebugRenderer_DrawArrow`
*>
extern fn void DebugRenderer.draw_arrow(DebugRenderer* self, RVec3* from, RVec3* to, Color color, float size) @cname("JPH_DebugRenderer_DrawArrow");

<*
Draw coordinate system (3 arrows, x = red, y = green, z = blue).

Jolt: JPH::DebugRenderer::DrawCoordinateSystem

C: `JPH_DebugRenderer_DrawCoordinateSystem`
*>
extern fn void DebugRenderer.draw_coordinate_system(DebugRenderer* self, RMat4* matrix, float size) @cname("JPH_DebugRenderer_DrawCoordinateSystem");

<*
Draw a plane through inPoint with normal inNormal.

Jolt: JPH::DebugRenderer::DrawPlane

C: `JPH_DebugRenderer_DrawPlane`
*>
extern fn void DebugRenderer.draw_plane(DebugRenderer* self, RVec3* point, Vec3* normal, Color color, float size) @cname("JPH_DebugRenderer_DrawPlane");

<*
Draw wireframe triangle.

Jolt: JPH::DebugRenderer::DrawWireTriangle

C: `JPH_DebugRenderer_DrawWireTriangle`
*>
extern fn void DebugRenderer.draw_wire_triangle(DebugRenderer* self, RVec3* v1, RVec3* v2, RVec3* v3, Color color) @cname("JPH_DebugRenderer_DrawWireTriangle");

<*
Draw wireframe sphere.

Jolt: JPH::DebugRenderer::DrawWireSphere

C: `JPH_DebugRenderer_DrawWireSphere`
*>
extern fn void DebugRenderer.draw_wire_sphere(DebugRenderer* self, RVec3* center, float radius, Color color, int level) @cname("JPH_DebugRenderer_DrawWireSphere");

<*
Draws a wireframe unit sphere at the given transform and color.

C: `JPH_DebugRenderer_DrawWireUnitSphere`
*>
extern fn void DebugRenderer.draw_wire_unit_sphere(DebugRenderer* self, RMat4* matrix, Color color, int level) @cname("JPH_DebugRenderer_DrawWireUnitSphere");

<*
Draw a single back face culled triangle.

Jolt: JPH::DebugRenderer::DrawTriangle

C: `JPH_DebugRenderer_DrawTriangle`
*>
extern fn void DebugRenderer.draw_triangle(DebugRenderer* self, RVec3* v1, RVec3* v2, RVec3* v3, Color color, DebugRenderer_CastShadow cast_shadow) @cname("JPH_DebugRenderer_DrawTriangle");

<*
Draw a box.

Jolt: JPH::DebugRenderer::DrawBox

C: `JPH_DebugRenderer_DrawBox`
*>
extern fn void DebugRenderer.draw_box(DebugRenderer* self, AABox* box, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawBox");

<*
Draw a box.

Jolt: JPH::DebugRenderer::DrawBox

C: `JPH_DebugRenderer_DrawBox2`
*>
extern fn void DebugRenderer.draw_box2(DebugRenderer* self, RMat4* matrix, AABox* box, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawBox2");

<*
Draw a sphere.

Jolt: JPH::DebugRenderer::DrawSphere

C: `JPH_DebugRenderer_DrawSphere`
*>
extern fn void DebugRenderer.draw_sphere(DebugRenderer* self, RVec3* center, float radius, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawSphere");

<*
Draws a shaded unit sphere at the given transform and color.

C: `JPH_DebugRenderer_DrawUnitSphere`
*>
extern fn void DebugRenderer.draw_unit_sphere(DebugRenderer* self, RMat4 matrix, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawUnitSphere");

<*
Draw a capsule with one half sphere at (0, -inHalfHeightOfCylinder, 0) and the other half sphere at (0, inHalfHeightOfCylinder, 0) and radius inRadius.
The capsule will be transformed by inMatrix.

Jolt: JPH::DebugRenderer::DrawCapsule

C: `JPH_DebugRenderer_DrawCapsule`
*>
extern fn void DebugRenderer.draw_capsule(DebugRenderer* self, RMat4* matrix, float half_height_of_cylinder, float radius, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawCapsule");

<*
Draw a cylinder with top (0, inHalfHeight, 0) and bottom (0, -inHalfHeight, 0) and radius inRadius.
The cylinder will be transformed by inMatrix.

Jolt: JPH::DebugRenderer::DrawCylinder

C: `JPH_DebugRenderer_DrawCylinder`
*>
extern fn void DebugRenderer.draw_cylinder(DebugRenderer* self, RMat4* matrix, float half_height, float radius, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawCylinder");

<*
Draw a bottomless cone.
Param inTop: Top of cone, center of base is at inTop + inAxis.
Param inAxis: Height and direction of cone
Param inPerpendicular: Perpendicular vector to inAxis.
Param inHalfAngle: Specifies the cone angle in radians (angle measured between inAxis and cone surface).
Param inLength: The length of the cone.
Param inColor: Color to use for drawing the cone.
Param inCastShadow: determines if this geometry should cast a shadow or not.
Param inDrawMode: determines if we draw the geometry solid or in wireframe.

Jolt: JPH::DebugRenderer::DrawOpenCone

C: `JPH_DebugRenderer_DrawOpenCone`
*>
extern fn void DebugRenderer.draw_open_cone(DebugRenderer* self, RVec3* top, Vec3* axis, Vec3* perpendicular, float half_angle, float length, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawOpenCone");

<*
Draws cone rotation limits as used by the SwingTwistConstraintPart.
Param inMatrix: Matrix that transforms from constraint space to world space
Param inSwingYHalfAngle: See SwingTwistConstraintPart
Param inSwingZHalfAngle: See SwingTwistConstraintPart
Param inEdgeLength: Size of the edge of the cone shape
Param inColor: Color to use for drawing the cone.
Param inCastShadow: determines if this geometry should cast a shadow or not.
Param inDrawMode: determines if we draw the geometry solid or in wireframe.

Jolt: JPH::DebugRenderer::DrawSwingConeLimits

C: `JPH_DebugRenderer_DrawSwingConeLimits`
*>
extern fn void DebugRenderer.draw_swing_cone_limits(DebugRenderer* self, RMat4* matrix, float swing_y_half_angle, float swing_z_half_angle, float edge_length, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawSwingConeLimits");

<*
Draws rotation limits as used by the SwingTwistConstraintPart.
Param inMatrix: Matrix that transforms from constraint space to world space
Param inMinSwingYAngle: See SwingTwistConstraintPart
Param inMaxSwingYAngle: See SwingTwistConstraintPart
Param inMinSwingZAngle: See SwingTwistConstraintPart
Param inMaxSwingZAngle: See SwingTwistConstraintPart
Param inEdgeLength: Size of the edge of the cone shape
Param inColor: Color to use for drawing the cone.
Param inCastShadow: determines if this geometry should cast a shadow or not.
Param inDrawMode: determines if we draw the geometry solid or in wireframe.

Jolt: JPH::DebugRenderer::DrawSwingPyramidLimits

C: `JPH_DebugRenderer_DrawSwingPyramidLimits`
*>
extern fn void DebugRenderer.draw_swing_pyramid_limits(DebugRenderer* self, RMat4* matrix, float min_swing_y_angle, float max_swing_y_angle, float min_swing_z_angle, float max_swing_z_angle, float edge_length, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawSwingPyramidLimits");

<*
Draw a pie (part of a circle).
Param inCenter: The center of the circle.
Param inRadius: Radius of the circle.
Param inNormal: The plane normal in which the pie resides.
Param inAxis: The axis that defines an angle of 0 radians.
Param inMinAngle: The pie will be drawn between [inMinAngle, inMaxAngle] (in radians).
Param inMaxAngle: The pie will be drawn between [inMinAngle, inMaxAngle] (in radians).
Param inColor: Color to use for drawing the pie.
Param inCastShadow: determines if this geometry should cast a shadow or not.
Param inDrawMode: determines if we draw the geometry solid or in wireframe.

Jolt: JPH::DebugRenderer::DrawPie

C: `JPH_DebugRenderer_DrawPie`
*>
extern fn void DebugRenderer.draw_pie(DebugRenderer* self, RVec3* center, float radius, Vec3* normal, Vec3* axis, float min_angle, float max_angle, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawPie");

<*
Draw a tapered cylinder
Param inMatrix: Matrix that transforms the cylinder to world space.
Param inTop: Top of cylinder (along Y axis)
Param inBottom: Bottom of cylinder (along Y axis)
Param inTopRadius: Radius at the top
Param inBottomRadius: Radius at the bottom
Param inColor: Color to use for drawing the pie.
Param inCastShadow: determines if this geometry should cast a shadow or not.
Param inDrawMode: determines if we draw the geometry solid or in wireframe.

Jolt: JPH::DebugRenderer::DrawTaperedCylinder

C: `JPH_DebugRenderer_DrawTaperedCylinder`
*>
extern fn void DebugRenderer.draw_tapered_cylinder(DebugRenderer* self, RMat4* in_matrix, float top, float bottom, float top_radius, float bottom_radius, Color color, DebugRenderer_CastShadow cast_shadow, DebugRenderer_DrawMode draw_mode) @cname("JPH_DebugRenderer_DrawTaperedCylinder");
