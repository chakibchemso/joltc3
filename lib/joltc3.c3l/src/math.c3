module jolt::math;

<*
Alias for `Vec3` (C: `JPH_RVec3`).
*>
alias RVec3 = Vec3;

<*
Alias for `Mat4` (C: `JPH_RMat4`).
*>
alias RMat4 = Mat4;

<*
3 component vector (stored as 4 vectors).
Note that we keep the 4th component the same as the 3rd component to avoid divisions by zero when JPH_FLOATING_POINT_EXCEPTIONS_ENABLED defined
*>
struct Vec3
{
	<*
	X component of the vector.
	*>
	float x;
	<*
	Y component of the vector.
	*>
	float y;
	<*
	Z component of the vector.
	*>
	float z;
}

<*
Value struct (C: `JPH_Vec4`).
*>
struct Vec4
{
	<*
	X component of the vector.
	*>
	float x;
	<*
	Y component of the vector.
	*>
	float y;
	<*
	Z component of the vector.
	*>
	float z;
	<*
	W component of the vector.
	*>
	float w;
}

<*
Quaternion class, quaternions are 4 dimensional vectors which can describe rotations in 3 dimensional
space if their length is 1.
They are written as:
\f$q = w + x \: i + y \: j + z \: k\f$
or in vector notation:
\f$q = [w, v] = [w, x, y, z]\f$
Where:
w = the real part
v = the imaginary part, (x, y, z)
Note that we store the quaternion in a Vec4 as [x, y, z, w] because that makes
it easy to extract the rotation axis of the quaternion:
q = [cos(angle / 2), sin(angle / 2) * rotation_axis]
*>
struct Quat
{
	<*
	X component of the vector part of the quaternion.
	*>
	float x;
	<*
	Y component of the vector part of the quaternion.
	*>
	float y;
	<*
	Z component of the vector part of the quaternion.
	*>
	float z;
	<*
	W component, the scalar part of the quaternion.
	*>
	float w;
}

<*
Holds a 4x4 matrix of floats, but supports also operations on the 3x3 upper left part of the matrix.
*>
struct Mat4
{
	<*
	Columns of the matrix.
	*>
	Vec4[4] column;
}

<*
Returns the sine of the given angle in radians.

C: `JPH_Math_Sin`
*>
extern fn float sin(float value) @cname("JPH_Math_Sin");

<*
Returns the cosine of the given angle in radians.

C: `JPH_Math_Cos`
*>
extern fn float cos(float value) @cname("JPH_Math_Cos");

<*
Create quaternion that rotates a vector from the direction of inFrom to the direction of inTo along the shortest path
See: https://www.euclideanspace.com/maths/algebra/vectors/angleBetween/index.htm.

Jolt: JPH::Quat::sFromTo

C: `JPH_Quat_FromTo`
*>
extern fn void quat_from_to(Vec3* from, Vec3* to, Quat* quat) @cname("JPH_Quat_FromTo");

<*
Get axis and angle that represents this quaternion, outAngle will always be in the range \f$[0, \pi]\f$.

Jolt: JPH::Quat::GetAxisAngle

C: `JPH_Quat_GetAxisAngle`
*>
extern fn void Quat.get_axis_angle(Quat* self, Vec3* out_axis, float* out_angle) @cname("JPH_Quat_GetAxisAngle");

<*
Conversion to Euler angles. Rotation order is X then Y then Z (RotZ * RotY * RotX). Angles in radians.

Jolt: JPH::Quat::GetEulerAngles

C: `JPH_Quat_GetEulerAngles`
*>
extern fn void Quat.get_euler_angles(Quat* self, Vec3* result) @cname("JPH_Quat_GetEulerAngles");

<*
Rotate a the vector (1, 0, 0) with this quaternion.

Jolt: JPH::Quat::RotateAxisX

C: `JPH_Quat_RotateAxisX`
*>
extern fn void Quat.rotate_axis_x(Quat* self, Vec3* result) @cname("JPH_Quat_RotateAxisX");

<*
Rotate a the vector (0, 1, 0) with this quaternion.

Jolt: JPH::Quat::RotateAxisY

C: `JPH_Quat_RotateAxisY`
*>
extern fn void Quat.rotate_axis_y(Quat* self, Vec3* result) @cname("JPH_Quat_RotateAxisY");

<*
Rotate a the vector (0, 0, 1) with this quaternion.

Jolt: JPH::Quat::RotateAxisZ

C: `JPH_Quat_RotateAxisZ`
*>
extern fn void Quat.rotate_axis_z(Quat* self, Vec3* result) @cname("JPH_Quat_RotateAxisZ");

<*
Get inverse quaternion.

Jolt: JPH::Quat::Inversed

C: `JPH_Quat_Inversed`
*>
extern fn void Quat.inversed(Quat* self, Quat* result) @cname("JPH_Quat_Inversed");

<*
Get a quaternion that is perpendicular to this quaternion.

Jolt: JPH::Quat::GetPerpendicular

C: `JPH_Quat_GetPerpendicular`
*>
extern fn void Quat.get_perpendicular(Quat* self, Quat* result) @cname("JPH_Quat_GetPerpendicular");

<*
Get rotation angle around inAxis (uses Swing Twist Decomposition to get the twist quaternion and uses q(axis, angle) = [cos(angle / 2), axis * sin(angle / 2)]).

Jolt: JPH::Quat::GetRotationAngle

C: `JPH_Quat_GetRotationAngle`
*>
extern fn float Quat.get_rotation_angle(Quat* self, Vec3* axis) @cname("JPH_Quat_GetRotationAngle");

<*
Conversion from Euler angles. Rotation order is X then Y then Z (RotZ * RotY * RotX). Angles in radians.

Jolt: JPH::Quat::sEulerAngles

C: `JPH_Quat_FromEulerAngles`
*>
extern fn void quat_from_euler_angles(Vec3* angles, Quat* result) @cname("JPH_Quat_FromEulerAngles");

<*
Adds two quaternions component wise.

C: `JPH_Quat_Add`
*>
extern fn void Quat.add(Quat* self, Quat* q2, Quat* result) @cname("JPH_Quat_Add");

<*
Subtracts two quaternions component wise.

C: `JPH_Quat_Subtract`
*>
extern fn void Quat.subtract(Quat* self, Quat* q2, Quat* result) @cname("JPH_Quat_Subtract");

<*
Multiplies two quaternions, composing their rotations.

C: `JPH_Quat_Multiply`
*>
extern fn void Quat.multiply(Quat* self, Quat* q2, Quat* result) @cname("JPH_Quat_Multiply");

<*
Multiplies all components of the quaternion by a scalar.

C: `JPH_Quat_MultiplyScalar`
*>
extern fn void Quat.multiply_scalar(Quat* self, float scalar, Quat* result) @cname("JPH_Quat_MultiplyScalar");

<*
Divides all components of the quaternion by a scalar.

C: `JPH_Quat_DivideScalar`
*>
extern fn void Quat.divide_scalar(Quat* self, float scalar, Quat* result) @cname("JPH_Quat_DivideScalar");

<*
Dot product.

Jolt: JPH::Quat::Dot

C: `JPH_Quat_Dot`
*>
extern fn void Quat.dot(Quat* self, Quat* q2, float* result) @cname("JPH_Quat_Dot");

<*
The conjugate [w, -x, -y, -z] is the same as the inverse for unit quaternions.

Jolt: JPH::Quat::Conjugated

C: `JPH_Quat_Conjugated`
*>
extern fn void Quat.conjugated(Quat* self, Quat* result) @cname("JPH_Quat_Conjugated");

<*
Swing Twist Decomposition: any quaternion can be split up as:

\f[q = q_{swing} \: q_{twist}\f]

where \f$q_{twist}\f$ rotates only around axis v.

\f$q_{twist}\f$ is:

\f[q_{twist} = \frac{[q_w, q_{ijk} \cdot v \: v]}{\left|[q_w, q_{ijk} \cdot v \: v]\right|}\f]

where q_w is the real part of the quaternion and q_i the imaginary part (a 3 vector).

The swing can then be calculated as:

\f[q_{swing} = q \: q_{twist}^* \f]

Where \f$q_{twist}^*\f$ = complex conjugate of \f$q_{twist}\f$.

Jolt: JPH::Quat::GetTwist

C: `JPH_Quat_GetTwist`
*>
extern fn void Quat.get_twist(Quat* self, Vec3* axis, Quat* result) @cname("JPH_Quat_GetTwist");

<*
Decomposes quaternion into swing and twist component:

\f$q = q_{swing} \: q_{twist}\f$

where \f$q_{swing} \: \hat{x} = q_{twist} \: \hat{y} = q_{twist} \: \hat{z} = 0\f$

In other words:

- \f$q_{twist}\f$ only rotates around the X-axis.
- \f$q_{swing}\f$ only rotates around the Y and Z-axis.

See: Gino van den Bergen - Rotational Joint Limits in Quaternion Space - GDC 2016.

Jolt: JPH::Quat::GetSwingTwist

C: `JPH_Quat_GetSwingTwist`
*>
extern fn void Quat.get_swing_twist(Quat* self, Quat* out_swing, Quat* out_twist) @cname("JPH_Quat_GetSwingTwist");

<*
Linear interpolation between two quaternions (for small steps).
Param inFraction: is in the range [0, 1]
Param inDestination: The destination quaternion
Returns: (1 - inFraction) * this + fraction * inDestination.

Jolt: JPH::Quat::LERP

C: `JPH_Quat_Lerp`
*>
extern fn void Quat.lerp(Quat* self, Quat* to, float fraction, Quat* result) @cname("JPH_Quat_Lerp");

<*
Spherical linear interpolation between two quaternions.
Param inFraction: is in the range [0, 1]
Param inDestination: The destination quaternion
Returns: When fraction is zero this quaternion is returned, when fraction is 1 inDestination is returned.
When fraction is between 0 and 1 an interpolation along the shortest path is returned.

Jolt: JPH::Quat::SLERP

C: `JPH_Quat_Slerp`
*>
extern fn void Quat.slerp(Quat* self, Quat* to, float fraction, Quat* result) @cname("JPH_Quat_Slerp");

<*
Rotates a vector by this quaternion.

C: `JPH_Quat_Rotate`
*>
extern fn void Quat.rotate(Quat* self, Vec3* vec, Vec3* result) @cname("JPH_Quat_Rotate");

<*
Rotate a vector by the inverse of this quaternion.

Jolt: JPH::Quat::InverseRotate

C: `JPH_Quat_InverseRotate`
*>
extern fn void Quat.inverse_rotate(Quat* self, Vec3* vec, Vec3* result) @cname("JPH_Quat_InverseRotate");

<*
Vectors with the principal axis.

Jolt: JPH::Vec3::sAxisX

C: `JPH_Vec3_AxisX`
*>
extern fn void Vec3.axis_x(Vec3* self) @cname("JPH_Vec3_AxisX");

<*
Returns a unit vector pointing along the Y axis.

C: `JPH_Vec3_AxisY`
*>
extern fn void Vec3.axis_y(Vec3* self) @cname("JPH_Vec3_AxisY");

<*
Returns a unit vector pointing along the Z axis.

C: `JPH_Vec3_AxisZ`
*>
extern fn void Vec3.axis_z(Vec3* self) @cname("JPH_Vec3_AxisZ");

<*
Test if two vectors are close.

Jolt: JPH::Vec3::IsClose

C: `JPH_Vec3_IsClose`
*>
extern fn bool Vec3.is_close(Vec3* self, Vec3* v2, float max_dist_sq) @cname("JPH_Vec3_IsClose");

<*
Test if vector is near zero.

Jolt: JPH::Vec3::IsNearZero

C: `JPH_Vec3_IsNearZero`
*>
extern fn bool Vec3.is_near_zero(Vec3* self, float max_dist_sq) @cname("JPH_Vec3_IsNearZero");

<*
Test if length^2 of this vector is within the range [1 - inTolerance, 1 + inTolerance].

Jolt: JPH::Vec3::IsNormalized

C: `JPH_Vec3_IsNormalized`
*>
extern fn bool Vec3.is_normalized(Vec3* self, float tolerance) @cname("JPH_Vec3_IsNormalized");

<*
Test if vector contains NaN elements.

Jolt: JPH::Vec3::IsNaN

C: `JPH_Vec3_IsNaN`
*>
extern fn bool Vec3.is_na_n(Vec3* self) @cname("JPH_Vec3_IsNaN");

<*
Returns the negated vector.

C: `JPH_Vec3_Negate`
*>
extern fn void Vec3.negate(Vec3* self, Vec3* result) @cname("JPH_Vec3_Negate");

<*
Normalize vector.

Jolt: JPH::Vec3::Normalized

C: `JPH_Vec3_Normalized`
*>
extern fn void Vec3.normalized(Vec3* self, Vec3* result) @cname("JPH_Vec3_Normalized");

<*
Cross product.

Jolt: JPH::Vec3::Cross

C: `JPH_Vec3_Cross`
*>
extern fn void Vec3.cross(Vec3* self, Vec3* v2, Vec3* result) @cname("JPH_Vec3_Cross");

<*
Return the absolute value of each of the components.

Jolt: JPH::Vec3::Abs

C: `JPH_Vec3_Abs`
*>
extern fn void Vec3.abs(Vec3* self, Vec3* result) @cname("JPH_Vec3_Abs");

<*
Length of vector.

Jolt: JPH::Vec3::Length

C: `JPH_Vec3_Length`
*>
extern fn float Vec3.length(Vec3* self) @cname("JPH_Vec3_Length");

<*
Squared length of vector.

Jolt: JPH::Vec3::LengthSq

C: `JPH_Vec3_LengthSquared`
*>
extern fn float Vec3.length_squared(Vec3* self) @cname("JPH_Vec3_LengthSquared");

<*
Dot product.

Jolt: JPH::Vec3::Dot

C: `JPH_Vec3_DotProduct`
*>
extern fn void Vec3.dot_product(Vec3* self, Vec3* v2, float* result) @cname("JPH_Vec3_DotProduct");

<*
Normalize vector.

Jolt: JPH::Vec3::Normalized

C: `JPH_Vec3_Normalize`
*>
extern fn void Vec3.normalize(Vec3* self, Vec3* result) @cname("JPH_Vec3_Normalize");

<*
Adds two vectors component wise.

C: `JPH_Vec3_Add`
*>
extern fn void Vec3.add(Vec3* self, Vec3* v2, Vec3* result) @cname("JPH_Vec3_Add");

<*
Subtracts two vectors component wise.

C: `JPH_Vec3_Subtract`
*>
extern fn void Vec3.subtract(Vec3* self, Vec3* v2, Vec3* result) @cname("JPH_Vec3_Subtract");

<*
Multiplies two vectors component wise.

C: `JPH_Vec3_Multiply`
*>
extern fn void Vec3.multiply(Vec3* self, Vec3* v2, Vec3* result) @cname("JPH_Vec3_Multiply");

<*
Multiplies the vector by a scalar.

C: `JPH_Vec3_MultiplyScalar`
*>
extern fn void Vec3.multiply_scalar(Vec3* self, float scalar, Vec3* result) @cname("JPH_Vec3_MultiplyScalar");

<*
Multiplies the vector by a matrix.

C: `JPH_Vec3_MultiplyMatrix`
*>
extern fn void vec3_multiply_matrix(Mat4* left, Vec3* right, Vec3* result) @cname("JPH_Vec3_MultiplyMatrix");

<*
Divides two vectors component wise.

C: `JPH_Vec3_Divide`
*>
extern fn void Vec3.divide(Vec3* self, Vec3* v2, Vec3* result) @cname("JPH_Vec3_Divide");

<*
Divides the vector by a scalar.

C: `JPH_Vec3_DivideScalar`
*>
extern fn void Vec3.divide_scalar(Vec3* self, float scalar, Vec3* result) @cname("JPH_Vec3_DivideScalar");

<*
Get normalized vector that is perpendicular to this vector.

Jolt: JPH::Vec3::GetNormalizedPerpendicular

C: `JPH_Vec3_GetNormalizedPerpendicular`
*>
extern fn void Vec3.get_normalized_perpendicular(Vec3* self, Vec3* result) @cname("JPH_Vec3_GetNormalizedPerpendicular");

<*
Per element addition of matrices.

C: `JPH_Mat4_Add`
*>
extern fn void Mat4.add(Mat4* self, Mat4* m2, Mat4* result) @cname("JPH_Mat4_Add");

<*
Per element subtraction of matrices.

C: `JPH_Mat4_Subtract`
*>
extern fn void Mat4.subtract(Mat4* self, Mat4* m2, Mat4* result) @cname("JPH_Mat4_Subtract");

<*
Multiplies two matrices.

C: `JPH_Mat4_Multiply`
*>
extern fn void Mat4.multiply(Mat4* self, Mat4* m2, Mat4* result) @cname("JPH_Mat4_Multiply");

<*
Multiplies the matrix by a scalar.

C: `JPH_Mat4_MultiplyScalar`
*>
extern fn void Mat4.multiply_scalar(Mat4* self, float scalar, Mat4* result) @cname("JPH_Mat4_MultiplyScalar");

<*
Zero matrix.

Jolt: JPH::Mat44::sZero

C: `JPH_Mat4_Zero`
*>
extern fn void Mat4.zero(Mat4* self) @cname("JPH_Mat4_Zero");

<*
Identity matrix.

Jolt: JPH::Mat44::sIdentity

C: `JPH_Mat4_Identity`
*>
extern fn void Mat4.identity(Mat4* self) @cname("JPH_Mat4_Identity");

<*
Rotate from quaternion.

Jolt: JPH::Mat44::sRotation

C: `JPH_Mat4_Rotation`
*>
extern fn void Mat4.rotation(Mat4* self, Quat* rotation) @cname("JPH_Mat4_Rotation");

<*
Rotate around arbitrary axis.

Jolt: JPH::Mat44::sRotation

C: `JPH_Mat4_Rotation2`
*>
extern fn void Mat4.rotation2(Mat4* self, Vec3* axis, float angle) @cname("JPH_Mat4_Rotation2");

<*
Get matrix that translates.

Jolt: JPH::Mat44::sTranslation

C: `JPH_Mat4_Translation`
*>
extern fn void Mat4.translation(Mat4* self, Vec3* translation) @cname("JPH_Mat4_Translation");

<*
Get matrix that rotates and translates.

Jolt: JPH::Mat44::sRotationTranslation

C: `JPH_Mat4_RotationTranslation`
*>
extern fn void Mat4.rotation_translation(Mat4* self, Quat* rotation, Vec3* translation) @cname("JPH_Mat4_RotationTranslation");

<*
Get inverse matrix of sRotationTranslation.

Jolt: JPH::Mat44::sInverseRotationTranslation

C: `JPH_Mat4_InverseRotationTranslation`
*>
extern fn void Mat4.inverse_rotation_translation(Mat4* self, Quat* rotation, Vec3* translation) @cname("JPH_Mat4_InverseRotationTranslation");

<*
Get matrix that scales uniformly.

Jolt: JPH::Mat44::sScale

C: `JPH_Mat4_Scale`
*>
extern fn void Mat4.scale(Mat4* self, Vec3* scale) @cname("JPH_Mat4_Scale");

<*
Transpose matrix.

Jolt: JPH::Mat44::Transposed

C: `JPH_Mat4_Transposed`
*>
extern fn void Mat4.transposed(Mat4* self, Mat4* result) @cname("JPH_Mat4_Transposed");

<*
Inverse 4x4 matrix.

Jolt: JPH::Mat44::Inversed

C: `JPH_Mat4_Inversed`
*>
extern fn void Mat4.inversed(Mat4* self, Mat4* result) @cname("JPH_Mat4_Inversed");

<*
Returns the X axis (column 0) of the matrix.

C: `JPH_Mat4_GetAxisX`
*>
extern fn void Mat4.get_axis_x(Mat4* self, Vec3* result) @cname("JPH_Mat4_GetAxisX");

<*
Returns the Y axis (column 1) of the matrix.

C: `JPH_Mat4_GetAxisY`
*>
extern fn void Mat4.get_axis_y(Mat4* self, Vec3* result) @cname("JPH_Mat4_GetAxisY");

<*
Returns the Z axis (column 2) of the matrix.

C: `JPH_Mat4_GetAxisZ`
*>
extern fn void Mat4.get_axis_z(Mat4* self, Vec3* result) @cname("JPH_Mat4_GetAxisZ");

<*
Returns the translation (column 3) of the matrix.

C: `JPH_Mat4_GetTranslation`
*>
extern fn void Mat4.get_translation(Mat4* self, Vec3* result) @cname("JPH_Mat4_GetTranslation");

<*
Converts the rotation part of the matrix to a quaternion.

C: `JPH_Mat4_GetQuaternion`
*>
extern fn void Mat4.get_quaternion(Mat4* self, Quat* result) @cname("JPH_Mat4_GetQuaternion");
