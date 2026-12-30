module jolt::physics::constraints;

import jolt::math;
import jolt::physics::body;

<*
Base class for all physics constraints. A constraint removes one or more degrees of freedom for a rigid body.
*>
typedef Constraint = void;

<*
Base class for all constraints that involve 2 bodies. Body1 is usually considered the parent, Body2 the child.
*>
typedef TwoBodyConstraint = void;

<*
A fixed constraint welds two bodies together removing all degrees of freedom between them.
This variant uses Euler angles for the rotation constraint.
*>
typedef FixedConstraint = void;

<*
This constraint is a stiff spring that holds 2 points at a fixed distance from each other
*>
typedef DistanceConstraint = void;

<*
A point constraint constrains 2 bodies on a single point (removing 3 degrees of freedom)
*>
typedef PointConstraint = void;

<*
A hinge constraint constrains 2 bodies on a single point and allows only a single axis of rotation
*>
typedef HingeConstraint = void;

<*
A slider constraint allows movement in only 1 axis (and no rotation). Also known as a prismatic constraint.
*>
typedef SliderConstraint = void;

<*
A cone constraint constraints 2 bodies to a single point and limits the swing between the twist axis within a cone:
t1 . t2 <= cos(theta)
Where:
t1 = twist axis of body 1.
t2 = twist axis of body 2.
theta = half cone angle (angle from the principal axis of the cone to the edge).
Calculating the Jacobian:
Constraint equation:
C = t1 . t2 - cos(theta)
Derivative:
d/dt C = d/dt (t1 . t2) = (d/dt t1) . t2 + t1 . (d/dt t2) = (w1 x t1) . t2 + t1 . (w2 x t2) = (t1 x t2) . w1 + (t2 x t1) . w2
d/dt C = J v = [0, -t2 x t1, 0, t2 x t1] [v1, w1, v2, w2]
Where J is the Jacobian.
Note that this is the exact same equation as used in AngleConstraintPart if we use t2 x t1 as the world space axis
*>
typedef ConeConstraint = void;

<*
A swing twist constraint is a specialized constraint for humanoid ragdolls that allows limited rotation only
See: SwingTwistConstraintSettings for a description of the limits
*>
typedef SwingTwistConstraint = void;

<*
6 Degree Of Freedom Constraint. Allows control over each of the 6 degrees of freedom.
*>
typedef SixDOFConstraint = void;

<*
A gear constraint constrains the rotation of body1 to the rotation of body 2 using a gear.
Note that this constraint needs to be used in conjunction with a two hinge constraints.
*>
typedef GearConstraint = void;

<*
Settings for a linear or angular spring
*>
struct SpringSettings
{
	<*
	Selects the way in which the spring is defined. See the descriptions of the mFrequency, mStiffness and mDamping properties.
	*>
	SpringMode mode;
	<*
	Spring frequency in Hz when mode is FrequencyAndDamping, or stiffness when mode is StiffnessAndDamping.
	*>
	float frequency_or_stiffness;
	<*
	When mMode = ESpringMode::FrequencyAndDamping this is the damping ratio (0 = no damping, 1 = critical damping).

	When mMode = ESpringMode::StiffnessAndDamping this is the damping (c) in the spring equation F = -k * x - c * v for a linear or T = -k * theta - c * w for an angular spring.
	Units are N s / m for a linear spring and N s m / rad for an angular spring.

	When mMode = ESpringMode::MassNormalizedStiffnessAndDamping this is the damping (c) in the spring equation F = m_eff * (-k * x - c * v) for a linear or T = i_eff * (-k * theta - c * w) for an angular spring.
	m_eff / i_eff is the effective mass / inertia of the constraint.
	Units are 1 / s for a linear spring and 1 / rad s for an angular spring.

	Note that if you set this to 0, you will not get an infinite oscillation. Because we integrate physics using an explicit Euler scheme, there is always energy loss.
	This is done to keep the simulation from exploding, because with a damping of 0 and even the slightest rounding error, the oscillation could become bigger and bigger until the simulation explodes.
	*>
	float damping;
}

<*
Class that contains the settings for a constraint motor.
See the main page of the API documentation for more information on how to configure a motor.
*>
struct MotorSettings
{
	<*
	Settings for the spring that is used to drive to the position target (not used when motor is a velocity motor).
	*>
	SpringSettings spring_settings;
	<*
	Minimum force to apply in case of a linear constraint (N). Usually this is -mMaxForceLimit unless you want a motor that can e.g. push but not pull. Not used when motor is an angular motor.
	*>
	float min_force_limit;
	<*
	Maximum force to apply in case of a linear constraint (N). Not used when motor is an angular motor.
	*>
	float max_force_limit;
	<*
	Minimum torque to apply in case of a angular constraint (N m). Usually this is -mMaxTorqueLimit unless you want a motor that can e.g. push but not pull. Not used when motor is a linear motor.
	*>
	float min_torque_limit;
	<*
	Maximum torque to apply in case of a angular constraint (N m). Not used when motor is a linear motor.
	*>
	float max_torque_limit;
}

<*
Class used to store the configuration of a constraint. Allows run-time creation of constraints.
*>
struct ConstraintSettings
{
	<*
	If this constraint is enabled initially. Use Constraint::SetEnabled to toggle after creation.
	*>
	bool enabled;
	<*
	Priority of the constraint when solving. Higher numbers are more likely to be solved correctly.
	Note that if you want a deterministic simulation and you cannot guarantee the order in which constraints are added/removed, you can make the priority for all constraints unique to get a deterministic ordering.
	*>
	uint constraint_priority;
	<*
	Used only when the constraint is active. Override for the number of solver velocity iterations to run, 0 means use the default in PhysicsSettings::mNumVelocitySteps. The number of iterations to use is the max of all contacts and constraints in the island.
	*>
	uint num_velocity_steps_override;
	<*
	Used only when the constraint is active. Override for the number of solver position iterations to run, 0 means use the default in PhysicsSettings::mNumPositionSteps. The number of iterations to use is the max of all contacts and constraints in the island.
	*>
	uint num_position_steps_override;
	<*
	Size of constraint when drawing it through the debug renderer
	*>
	float draw_constraint_size;
	<*
	User data value (can be used by application)
	*>
	ulong user_data;
}

<*
Fixed constraint settings, used to create a fixed constraint
*>
struct FixedConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	When mSpace is WorldSpace mPoint1 and mPoint2 can be automatically calculated based on the positions of the bodies when the constraint is created (they will be fixated in their current relative position/orientation). Set this to false if you want to supply the attachment points yourself.
	*>
	bool auto_detect_point;
	<*
	Body 1 constraint reference frame (space determined by mSpace)
	*>
	RVec3 point1;
	<*
	X axis of body 1 constraint reference frame.
	*>
	Vec3 axis_x1;
	<*
	Y axis of body 1 constraint reference frame.
	*>
	Vec3 axis_y1;
	<*
	Body 2 constraint reference frame (space determined by mSpace)
	*>
	RVec3 point2;
	<*
	X axis of body 2 constraint reference frame.
	*>
	Vec3 axis_x2;
	<*
	Y axis of body 2 constraint reference frame.
	*>
	Vec3 axis_y2;
}

<*
Distance constraint settings, used to create a distance constraint
*>
struct DistanceConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	Body 1 constraint reference frame (space determined by mSpace).
	Constraint will keep mPoint1 (a point on body 1) and mPoint2 (a point on body 2) at the same distance.
	Note that this constraint can be used as a cheap PointConstraint by setting mPoint1 = mPoint2 (but this removes only 1 degree of freedom instead of 3).
	*>
	RVec3 point1;
	<*
	Body 2 constraint reference frame (space determined by mSpace)
	*>
	RVec3 point2;
	<*
	Ability to override the distance range at which the two points are kept apart. If the value is negative, it will be replaced by the distance between mPoint1 and mPoint2 (works only if mSpace is world space).
	*>
	float min_distance;
	<*
	Maximum distance at which the two points are kept apart. If negative, it is replaced by the distance between point1 and point2.
	*>
	float max_distance;
	<*
	When enabled, this makes the limits soft. When the constraint exceeds the limits, a spring force will pull it back.
	*>
	SpringSettings limits_spring_settings;
}

<*
Point constraint settings, used to create a point constraint
*>
struct PointConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	Body 1 constraint position (space determined by mSpace).
	*>
	RVec3 point1;
	<*
	Body 2 constraint position (space determined by mSpace).
	Note: Normally you would set mPoint1 = mPoint2 if the bodies are already placed how you want to constrain them (if mSpace = world space).
	*>
	RVec3 point2;
}

<*
Hinge constraint settings, used to create a hinge constraint
*>
struct HingeConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	Body 1 constraint reference frame (space determined by mSpace).
	Hinge axis is the axis where rotation is allowed.
	When the normal axis of both bodies align in world space, the hinge angle is defined to be 0.
	mHingeAxis1 and mNormalAxis1 should be perpendicular. mHingeAxis2 and mNormalAxis2 should also be perpendicular.
	If you configure the joint in world space and create both bodies with a relative rotation you want to be defined as zero,
	you can simply set mHingeAxis1 = mHingeAxis2 and mNormalAxis1 = mNormalAxis2.
	*>
	RVec3 point1;
	<*
	Hinge axis of body 1 in its constraint reference frame.
	*>
	Vec3 hinge_axis1;
	<*
	Normal axis of body 1, perpendicular to hinge_axis1.
	*>
	Vec3 normal_axis1;
	<*
	Body 2 constraint reference frame (space determined by mSpace)
	*>
	RVec3 point2;
	<*
	Hinge axis of body 2 in its constraint reference frame.
	*>
	Vec3 hinge_axis2;
	<*
	Normal axis of body 2, perpendicular to hinge_axis2.
	*>
	Vec3 normal_axis2;
	<*
	Rotation around the hinge axis will be limited between [mLimitsMin, mLimitsMax] where mLimitsMin e [-pi, 0] and mLimitsMax e [0, pi].
	Both angles are in radians.
	*>
	float limits_min;
	<*
	Maximum hinge angle in radians, in the range [0, pi].
	*>
	float limits_max;
	<*
	When enabled, this makes the limits soft. When the constraint exceeds the limits, a spring force will pull it back.
	*>
	SpringSettings limits_spring_settings;
	<*
	Maximum amount of torque (N m) to apply as friction when the constraint is not powered by a motor
	*>
	float max_friction_torque;
	<*
	In case the constraint is powered, this determines the motor settings around the hinge axis
	*>
	MotorSettings motor_settings;
}

<*
Slider constraint settings, used to create a slider constraint
*>
struct SliderConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	When mSpace is WorldSpace mPoint1 and mPoint2 can be automatically calculated based on the positions of the bodies when the constraint is created (the current relative position/orientation is chosen as the '0' position). Set this to false if you want to supply the attachment points yourself.
	*>
	bool auto_detect_point;
	<*
	Body 1 constraint reference frame (space determined by mSpace).
	Slider axis is the axis along which movement is possible (direction), normal axis is a perpendicular vector to define the frame.
	*>
	RVec3 point1;
	<*
	Slider axis of body 1 in its constraint reference frame.
	*>
	Vec3 slider_axis1;
	<*
	Normal axis of body 1, perpendicular to slider_axis1.
	*>
	Vec3 normal_axis1;
	<*
	Body 2 constraint reference frame (space determined by mSpace)
	*>
	RVec3 point2;
	<*
	Slider axis of body 2 in its constraint reference frame.
	*>
	Vec3 slider_axis2;
	<*
	Normal axis of body 2, perpendicular to slider_axis2.
	*>
	Vec3 normal_axis2;
	<*
	When the bodies move so that mPoint1 coincides with mPoint2 the slider position is defined to be 0, movement will be limited between [mLimitsMin, mLimitsMax] where mLimitsMin e [-inf, 0] and mLimitsMax e [0, inf]
	*>
	float limits_min;
	<*
	Maximum slider position in the range [0, inf].
	*>
	float limits_max;
	<*
	When enabled, this makes the limits soft. When the constraint exceeds the limits, a spring force will pull it back.
	*>
	SpringSettings limits_spring_settings;
	<*
	Maximum amount of friction force to apply (N) when not driven by a motor.
	*>
	float max_friction_force;
	<*
	In case the constraint is powered, this determines the motor settings around the sliding axis
	*>
	MotorSettings motor_settings;
}

<*
Cone constraint settings, used to create a cone constraint
*>
struct ConeConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	Body 1 constraint reference frame (space determined by mSpace)
	*>
	RVec3 point1;
	<*
	Twist axis of body 1 in its constraint reference frame.
	*>
	Vec3 twist_axis1;
	<*
	Body 2 constraint reference frame (space determined by mSpace)
	*>
	RVec3 point2;
	<*
	Twist axis of body 2 in its constraint reference frame.
	*>
	Vec3 twist_axis2;
	<*
	Half of maximum angle between twist axis of body 1 and 2
	*>
	float half_cone_angle;
}

<*
Swing twist constraint settings, used to create a swing twist constraint
All values in this structure are copied to the swing twist constraint and the settings object is no longer needed afterwards.
This image describes the limit settings:
Image: html Docs/SwingTwistConstraint.png
*>
struct SwingTwistConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	Name: Body 1 constraint reference frame (space determined by mSpace)
	*>
	RVec3 position1;
	<*
	Twist axis of body 1 in its constraint reference frame.
	*>
	Vec3 twist_axis1;
	<*
	Plane axis of body 1, perpendicular to twist_axis1.
	*>
	Vec3 plane_axis1;
	<*
	Name: Body 2 constraint reference frame (space determined by mSpace)
	*>
	RVec3 position2;
	<*
	Twist axis of body 2 in its constraint reference frame.
	*>
	Vec3 twist_axis2;
	<*
	Plane axis of body 2, perpendicular to twist_axis2.
	*>
	Vec3 plane_axis2;
	<*
	The type of swing constraint that we want to use.
	*>
	SwingType swing_type;
	<*
	Name: Swing rotation limits
	See image at Detailed Description. Angle in radians.
	*>
	float normal_half_cone_angle;
	<*
	See image at Detailed Description. Angle in radians.
	*>
	float plane_half_cone_angle;
	<*
	Name: Twist rotation limits
	See image at Detailed Description. Angle in radians. Should be \f$\in [-\pi, \pi]\f$.
	*>
	float twist_min_angle;
	<*
	See image at Detailed Description. Angle in radians. Should be \f$\in [-\pi, \pi]\f$.
	*>
	float twist_max_angle;
	<*
	Name: Friction
	Maximum amount of torque (N m) to apply as friction when the constraint is not powered by a motor
	*>
	float max_friction_torque;
	<*
	Name: In case the constraint is powered, this determines the motor settings around the swing and twist axis
	*>
	MotorSettings swing_motor_settings;
	<*
	Motor settings around the twist axis.
	*>
	MotorSettings twist_motor_settings;
}

<*
6 Degree Of Freedom Constraint setup structure. Allows control over each of the 6 degrees of freedom.
*>
struct SixDOFConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	Body 1 constraint reference frame (space determined by mSpace)
	*>
	RVec3 position1;
	<*
	X axis of body 1 constraint reference frame.
	*>
	Vec3 axis_x1;
	<*
	Y axis of body 1 constraint reference frame.
	*>
	Vec3 axis_y1;
	<*
	Body 2 constraint reference frame (space determined by mSpace)
	*>
	RVec3 position2;
	<*
	X axis of body 2 constraint reference frame.
	*>
	Vec3 axis_x2;
	<*
	Y axis of body 2 constraint reference frame.
	*>
	Vec3 axis_y2;
	<*
	Friction settings.
	For translation: Max friction force in N. 0 = no friction.
	For rotation: Max friction torque in Nm. 0 = no friction.
	*>
	float[6] max_friction;
	<*
	The type of swing constraint that we want to use.
	*>
	SwingType swing_type;
	<*
	Limits.
	For translation: Min and max linear limits in m (0 is frame of body 1 and 2 coincide).
	For rotation: Min and max angular limits in rad (0 is frame of body 1 and 2 coincide). See comments at Axis enum for limit ranges.

	Remove degree of freedom by setting min = FLT_MAX and max = -FLT_MAX. The constraint will be driven to 0 for this axis.

	Free movement over an axis is allowed when min = -FLT_MAX and max = FLT_MAX.

	Rotation limit around X-Axis: When limited, should be \f$\in [-\pi, \pi]\f$. Can be asymmetric around zero.

	Rotation limit around Y-Z Axis: Forms a pyramid or cone shaped limit:
	* For pyramid, should be \f$\in [-\pi, \pi]\f$ and does not need to be symmetrical around zero.
	* For cone should be \f$\in [0, \pi]\f$ and needs to be symmetrical around zero (min limit is assumed to be -max limit).
	*>
	float[6] limit_min;
	<*
	Maximum limit for each axis.
	*>
	float[6] limit_max;
	<*
	When enabled, this makes the limits soft. When the constraint exceeds the limits, a spring force will pull it back.
	Only soft translation limits are supported, soft rotation limits are not currently supported.
	*>
	SpringSettings[3] limits_spring_settings;
	<*
	Motor settings for each axis
	*>
	MotorSettings[6] motor_settings;
}

<*
Gear constraint settings
*>
struct GearConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	This determines in which space the constraint is setup, all properties below should be in the specified space
	*>
	ConstraintSpace space;
	<*
	Body 1 constraint reference frame (space determined by mSpace).
	*>
	Vec3 hinge_axis1;
	<*
	Body 2 constraint reference frame (space determined by mSpace)
	*>
	Vec3 hinge_axis2;
	<*
	Ratio between both gears, see SetRatio.
	*>
	float ratio;
}

<*
Enum to identify constraint type

Jolt: JPH::EConstraintType
*>
constset ConstraintType : int
{
	CONSTRAINT = 0,
	TWO_BODY_CONSTRAINT = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Enum to identify constraint sub type

Jolt: JPH::EConstraintSubType
*>
constset ConstraintSubType : int
{
	FIXED = 0,
	POINT = 1,
	HINGE = 2,
	SLIDER = 3,
	DISTANCE = 4,
	CONE = 5,
	SWING_TWIST = 6,
	SIX_DOF = 7,
	PATH = 8,
	VEHICLE = 9,
	RACK_AND_PINION = 10,
	GEAR = 11,
	PULLEY = 12,
	// User defined constraint types start here
	USER1 = 13,
	USER2 = 14,
	USER3 = 15,
	USER4 = 16,
	COUNT = 17,
	FORCE32 = 2147483647,
}

<*
Certain constraints support setting them up in local or world space. This governs what is used.

Jolt: JPH::EConstraintSpace
*>
constset ConstraintSpace : int
{
	// All constraint properties are specified in local space to center of mass of the bodies that are being constrained (so e.g. 'constraint position 1' will be local to body 1 COM, 'constraint position 2' will be local to body 2 COM). Note that this means you need to subtract Shape::GetCenterOfMass() from positions!
	LOCAL_TO_BODY_COM = 0,
	// All constraint properties are specified in world space
	WORLD_SPACE = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
C enum (C: `JPH_MotorState`).

Jolt: JPH::EMotorState
*>
constset MotorState : int
{
	// Motor is off
	OFF = 0,
	// Motor will drive to target velocity limited only by max force/torque that the motor can apply
	VELOCITY = 1,
	// Motor will drive to target position using: force = stiffness * (target_position - current_position) - damping * current_velocity
	POSITION = 2,
	COUNT = 3,
	FORCE32 = 2147483647,
}

<*
C enum (C: `JPH_SixDOFConstraintAxis`).
*>
constset SixDOFConstraintAxis : int
{
	TRANSLATION_X = 0,
	TRANSLATION_Y = 1,
	TRANSLATION_Z = 2,
	ROTATION_X = 3,
	ROTATION_Y = 4,
	ROTATION_Z = 5,
	NUM = 6,
	NUM_TRANSLATION = 3,
	FORCE32 = 2147483647,
}

<*
Enum used by constraints to specify how the spring is defined

Jolt: JPH::ESpringMode
*>
constset SpringMode : int
{
	// Frequency and damping are specified.
	FREQUENCY_AND_DAMPING = 0,
	// Stiffness and damping are specified.
	STIFFNESS_AND_DAMPING = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
Destroys the Constraint instance.

Jolt: JPH::Constraint::Release

C: `JPH_Constraint_Destroy`
*>
extern fn void Constraint.destroy(Constraint* self) @cname("JPH_Constraint_Destroy");

<*
Get the type of a constraint.

Jolt: JPH::Constraint::GetType

C: `JPH_Constraint_GetType`
*>
extern fn ConstraintType Constraint.get_type(Constraint* self) @cname("JPH_Constraint_GetType");

<*
Get the sub type of a constraint.

Jolt: JPH::Constraint::GetSubType

C: `JPH_Constraint_GetSubType`
*>
extern fn ConstraintSubType Constraint.get_sub_type(Constraint* self) @cname("JPH_Constraint_GetSubType");

<*
Priority of the constraint when solving. Higher numbers have are more likely to be solved correctly.
Note that if you want a deterministic simulation and you cannot guarantee the order in which constraints are added/removed, you can make the priority for all constraints unique to get a deterministic ordering.

Jolt: JPH::Constraint::GetConstraintPriority

C: `JPH_Constraint_GetConstraintPriority`
*>
extern fn uint Constraint.get_constraint_priority(Constraint* self) @cname("JPH_Constraint_GetConstraintPriority");

<*
Priority of the constraint when solving. Higher numbers have are more likely to be solved correctly.

Jolt: JPH::Constraint::mConstraintPriority (field)

C: `JPH_Constraint_SetConstraintPriority`
*>
extern fn void Constraint.set_constraint_priority(Constraint* self, uint priority) @cname("JPH_Constraint_SetConstraintPriority");

<*
Used only when the constraint is active. Override for the number of solver velocity iterations to run, 0 means use the default in PhysicsSettings::mNumVelocitySteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::Constraint::mNumVelocityStepsOverride (field)

C: `JPH_Constraint_GetNumVelocityStepsOverride`
*>
extern fn uint Constraint.get_num_velocity_steps_override(Constraint* self) @cname("JPH_Constraint_GetNumVelocityStepsOverride");

<*
Used only when the constraint is active. Override for the number of solver velocity iterations to run, 0 means use the default in PhysicsSettings::mNumVelocitySteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::Constraint::SetNumVelocityStepsOverride

C: `JPH_Constraint_SetNumVelocityStepsOverride`
*>
extern fn void Constraint.set_num_velocity_steps_override(Constraint* self, uint value) @cname("JPH_Constraint_SetNumVelocityStepsOverride");

<*
Used only when the constraint is active. Override for the number of solver position iterations to run, 0 means use the default in PhysicsSettings::mNumPositionSteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::Constraint::mNumPositionStepsOverride (field)

C: `JPH_Constraint_GetNumPositionStepsOverride`
*>
extern fn uint Constraint.get_num_position_steps_override(Constraint* self) @cname("JPH_Constraint_GetNumPositionStepsOverride");

<*
Used only when the constraint is active. Override for the number of solver position iterations to run, 0 means use the default in PhysicsSettings::mNumPositionSteps. The number of iterations to use is the max of all contacts and constraints in the island.

Jolt: JPH::Constraint::SetNumPositionStepsOverride

C: `JPH_Constraint_SetNumPositionStepsOverride`
*>
extern fn void Constraint.set_num_position_steps_override(Constraint* self, uint value) @cname("JPH_Constraint_SetNumPositionStepsOverride");

<*
Test if a constraint is enabled.

Jolt: JPH::Constraint::GetEnabled

C: `JPH_Constraint_GetEnabled`
*>
extern fn bool Constraint.get_enabled(Constraint* self) @cname("JPH_Constraint_GetEnabled");

<*
Enable / disable this constraint. This can e.g. be used to implement a breakable constraint by detecting that the constraint impulse
(see e.g. PointConstraint::GetTotalLambdaPosition) went over a certain limit and then disabling the constraint.
Note that although a disabled constraint will not affect the simulation in any way anymore, it does incur some processing overhead.
Alternatively you can remove a constraint from the constraint manager (which may be more costly if you want to disable the constraint for a short while).

Jolt: JPH::Constraint::SetEnabled

C: `JPH_Constraint_SetEnabled`
*>
extern fn void Constraint.set_enabled(Constraint* self, bool enabled) @cname("JPH_Constraint_SetEnabled");

<*
Access to the user data, can be used for anything by the application.

Jolt: JPH::Constraint::GetUserData

C: `JPH_Constraint_GetUserData`
*>
extern fn ulong Constraint.get_user_data(Constraint* self) @cname("JPH_Constraint_GetUserData");

<*
User data value (can be used by application).

Jolt: JPH::Constraint::mUserData (field)

C: `JPH_Constraint_SetUserData`
*>
extern fn void Constraint.set_user_data(Constraint* self, ulong user_data) @cname("JPH_Constraint_SetUserData");

<*
Notify the constraint that the shape of a body has changed and that its center of mass has moved by inDeltaCOM.
Bodies don't know which constraints are connected to them so the user is responsible for notifying the relevant constraints when a body changes.
Param inBodyID: ID of the body that has changed
Param inDeltaCOM: The delta of the center of mass of the body (shape->GetCenterOfMass() - shape_before_change->GetCenterOfMass()).

Jolt: JPH::Constraint::NotifyShapeChanged

C: `JPH_Constraint_NotifyShapeChanged`
*>
extern fn void Constraint.notify_shape_changed(Constraint* self, BodyID body_id, Vec3* delta_com) @cname("JPH_Constraint_NotifyShapeChanged");

<*
Notify the system that the configuration of the bodies and/or constraint has changed enough so that the warm start impulses should not be applied the next frame.
You can use this function for example when repositioning a ragdoll through Ragdoll::SetPose in such a way that the orientation of the bodies completely changes so that
the previous frame impulses are no longer a good approximation of what the impulses will be in the next frame. Calling this function when there are no big changes
will result in the constraints being much 'softer' than usual so they are more easily violated (e.g. a long chain of bodies might sag a bit if you call this every frame).

Jolt: JPH::Constraint::ResetWarmStart

C: `JPH_Constraint_ResetWarmStart`
*>
extern fn void Constraint.reset_warm_start(Constraint* self) @cname("JPH_Constraint_ResetWarmStart");

<*
Name: Solver interface
@{.

Jolt: JPH::Constraint::IsActive

C: `JPH_Constraint_IsActive`
*>
extern fn bool Constraint.is_active(Constraint* self) @cname("JPH_Constraint_IsActive");

<*
Prepares the constraint for velocity solving for the given time step.

C: `JPH_Constraint_SetupVelocityConstraint`
*>
extern fn void Constraint.setup_velocity_constraint(Constraint* self, float delta_time) @cname("JPH_Constraint_SetupVelocityConstraint");

<*
Applies warm start impulses to the constraint for the given warm start ratio.

C: `JPH_Constraint_WarmStartVelocityConstraint`
*>
extern fn void Constraint.warm_start_velocity_constraint(Constraint* self, float warm_start_impulse_ratio) @cname("JPH_Constraint_WarmStartVelocityConstraint");

<*
Solves the velocity constraint for the given time step.

C: `JPH_Constraint_SolveVelocityConstraint`
*>
extern fn bool Constraint.solve_velocity_constraint(Constraint* self, float delta_time) @cname("JPH_Constraint_SolveVelocityConstraint");

<*
Solves the position constraint for the given time step and Baumgarte factor.

C: `JPH_Constraint_SolvePositionConstraint`
*>
extern fn bool Constraint.solve_position_constraint(Constraint* self, float delta_time, float baumgarte) @cname("JPH_Constraint_SolvePositionConstraint");

<*
Access to the connected bodies.

Jolt: JPH::TwoBodyConstraint::GetBody1

C: `JPH_TwoBodyConstraint_GetBody1`
*>
extern fn Body* TwoBodyConstraint.get_body1(TwoBodyConstraint* self) @cname("JPH_TwoBodyConstraint_GetBody1");

<*
Gets the body.

Jolt: JPH::TwoBodyConstraint::GetBody2

C: `JPH_TwoBodyConstraint_GetBody2`
*>
extern fn Body* TwoBodyConstraint.get_body2(TwoBodyConstraint* self) @cname("JPH_TwoBodyConstraint_GetBody2");

<*
Calculates the transform that transforms from constraint space to body 1 space. The first column of the matrix is the primary constraint axis (e.g. the hinge axis / slider direction), second column the secondary etc.

Jolt: JPH::TwoBodyConstraint::GetConstraintToBody1Matrix

C: `JPH_TwoBodyConstraint_GetConstraintToBody1Matrix`
*>
extern fn void TwoBodyConstraint.get_constraint_to_body1_matrix(TwoBodyConstraint* self, Mat4* result) @cname("JPH_TwoBodyConstraint_GetConstraintToBody1Matrix");

<*
Calculates the transform that transforms from constraint space to body 2 space. The first column of the matrix is the primary constraint axis (e.g. the hinge axis / slider direction), second column the secondary etc.

Jolt: JPH::TwoBodyConstraint::GetConstraintToBody2Matrix

C: `JPH_TwoBodyConstraint_GetConstraintToBody2Matrix`
*>
extern fn void TwoBodyConstraint.get_constraint_to_body2_matrix(TwoBodyConstraint* self, Mat4* result) @cname("JPH_TwoBodyConstraint_GetConstraintToBody2Matrix");

<*
Initializes the FixedConstraintSettings with default values.

C: `JPH_FixedConstraintSettings_Init`
*>
extern fn void FixedConstraintSettings.init(FixedConstraintSettings* self) @cname("JPH_FixedConstraintSettings_Init");

<*
Constructor.

Jolt: JPH::FixedConstraint::FixedConstraint (constructor)

C: `JPH_FixedConstraint_Create`
*>
extern fn FixedConstraint* fixed_constraint_create(FixedConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_FixedConstraint_Create");

<*
Gets the settings.

Jolt: JPH::FixedConstraint::GetConstraintSettings

C: `JPH_FixedConstraint_GetSettings`
*>
extern fn void FixedConstraint.get_settings(FixedConstraint* self, FixedConstraintSettings* settings) @cname("JPH_FixedConstraint_GetSettings");

<*
Name: Get Lagrange multiplier from last physics update (the linear/angular impulse applied to satisfy the constraint).

Jolt: JPH::FixedConstraint::GetTotalLambdaPosition

C: `JPH_FixedConstraint_GetTotalLambdaPosition`
*>
extern fn void FixedConstraint.get_total_lambda_position(FixedConstraint* self, Vec3* result) @cname("JPH_FixedConstraint_GetTotalLambdaPosition");

<*
Gets the total lambda rotation.

Jolt: JPH::FixedConstraint::GetTotalLambdaRotation

C: `JPH_FixedConstraint_GetTotalLambdaRotation`
*>
extern fn void FixedConstraint.get_total_lambda_rotation(FixedConstraint* self, Vec3* result) @cname("JPH_FixedConstraint_GetTotalLambdaRotation");

<*
Initializes the DistanceConstraintSettings with default values.

C: `JPH_DistanceConstraintSettings_Init`
*>
extern fn void DistanceConstraintSettings.init(DistanceConstraintSettings* self) @cname("JPH_DistanceConstraintSettings_Init");

<*
Construct distance constraint.

Jolt: JPH::DistanceConstraint::DistanceConstraint (constructor)

C: `JPH_DistanceConstraint_Create`
*>
extern fn DistanceConstraint* distance_constraint_create(DistanceConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_DistanceConstraint_Create");

<*
Gets the settings.

Jolt: JPH::DistanceConstraint::GetConstraintSettings

C: `JPH_DistanceConstraint_GetSettings`
*>
extern fn void DistanceConstraint.get_settings(DistanceConstraint* self, DistanceConstraintSettings* settings) @cname("JPH_DistanceConstraint_GetSettings");

<*
Update the minimum and maximum distance for the constraint.

Jolt: JPH::DistanceConstraint::SetDistance

C: `JPH_DistanceConstraint_SetDistance`
*>
extern fn void DistanceConstraint.set_distance(DistanceConstraint* self, float min_distance, float max_distance) @cname("JPH_DistanceConstraint_SetDistance");

<*
Gets the min distance.

C: `JPH_DistanceConstraint_GetMinDistance`
*>
extern fn float DistanceConstraint.get_min_distance(DistanceConstraint* self) @cname("JPH_DistanceConstraint_GetMinDistance");

<*
Gets the max distance.

C: `JPH_DistanceConstraint_GetMaxDistance`
*>
extern fn float DistanceConstraint.get_max_distance(DistanceConstraint* self) @cname("JPH_DistanceConstraint_GetMaxDistance");

<*
Update the limits spring settings.

Jolt: JPH::DistanceConstraint::GetLimitsSpringSettings

C: `JPH_DistanceConstraint_GetLimitsSpringSettings`
*>
extern fn void DistanceConstraint.get_limits_spring_settings(DistanceConstraint* self, SpringSettings* result) @cname("JPH_DistanceConstraint_GetLimitsSpringSettings");

<*
Sets the limits spring settings.

C: `JPH_DistanceConstraint_SetLimitsSpringSettings`
*>
extern fn void DistanceConstraint.set_limits_spring_settings(DistanceConstraint* self, SpringSettings* settings) @cname("JPH_DistanceConstraint_SetLimitsSpringSettings");

<*
Name: Get Lagrange multiplier from last physics update (the linear impulse applied to satisfy the constraint).

Jolt: JPH::DistanceConstraint::GetTotalLambdaPosition

C: `JPH_DistanceConstraint_GetTotalLambdaPosition`
*>
extern fn float DistanceConstraint.get_total_lambda_position(DistanceConstraint* self) @cname("JPH_DistanceConstraint_GetTotalLambdaPosition");

<*
Initializes the PointConstraintSettings with default values.

C: `JPH_PointConstraintSettings_Init`
*>
extern fn void PointConstraintSettings.init(PointConstraintSettings* self) @cname("JPH_PointConstraintSettings_Init");

<*
Construct point constraint.

Jolt: JPH::PointConstraint::PointConstraint (constructor)

C: `JPH_PointConstraint_Create`
*>
extern fn PointConstraint* point_constraint_create(PointConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_PointConstraint_Create");

<*
Gets the settings.

Jolt: JPH::PointConstraint::GetConstraintSettings

C: `JPH_PointConstraint_GetSettings`
*>
extern fn void PointConstraint.get_settings(PointConstraint* self, PointConstraintSettings* settings) @cname("JPH_PointConstraint_GetSettings");

<*
Update the attachment point for body 1.

Jolt: JPH::PointConstraint::SetPoint1

C: `JPH_PointConstraint_SetPoint1`
*>
extern fn void PointConstraint.set_point1(PointConstraint* self, ConstraintSpace space, RVec3* value) @cname("JPH_PointConstraint_SetPoint1");

<*
Update the attachment point for body 2.

Jolt: JPH::PointConstraint::SetPoint2

C: `JPH_PointConstraint_SetPoint2`
*>
extern fn void PointConstraint.set_point2(PointConstraint* self, ConstraintSpace space, RVec3* value) @cname("JPH_PointConstraint_SetPoint2");

<*
Get the attachment point for body 1 relative to body 1 COM (transform by Body::GetCenterOfMassTransform to take to world space).

Jolt: JPH::PointConstraint::GetLocalSpacePoint1

C: `JPH_PointConstraint_GetLocalSpacePoint1`
*>
extern fn void PointConstraint.get_local_space_point1(PointConstraint* self, Vec3* result) @cname("JPH_PointConstraint_GetLocalSpacePoint1");

<*
Get the attachment point for body 2 relative to body 2 COM (transform by Body::GetCenterOfMassTransform to take to world space).

Jolt: JPH::PointConstraint::GetLocalSpacePoint2

C: `JPH_PointConstraint_GetLocalSpacePoint2`
*>
extern fn void PointConstraint.get_local_space_point2(PointConstraint* self, Vec3* result) @cname("JPH_PointConstraint_GetLocalSpacePoint2");

<*
Name: Get Lagrange multiplier from last physics update (the linear impulse applied to satisfy the constraint).

Jolt: JPH::PointConstraint::GetTotalLambdaPosition

C: `JPH_PointConstraint_GetTotalLambdaPosition`
*>
extern fn void PointConstraint.get_total_lambda_position(PointConstraint* self, Vec3* result) @cname("JPH_PointConstraint_GetTotalLambdaPosition");

<*
Initializes the HingeConstraintSettings with default values.

C: `JPH_HingeConstraintSettings_Init`
*>
extern fn void HingeConstraintSettings.init(HingeConstraintSettings* self) @cname("JPH_HingeConstraintSettings_Init");

<*
Construct hinge constraint.

Jolt: JPH::HingeConstraint::HingeConstraint (constructor)

C: `JPH_HingeConstraint_Create`
*>
extern fn HingeConstraint* hinge_constraint_create(HingeConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_HingeConstraint_Create");

<*
Gets the settings.

Jolt: JPH::HingeConstraint::GetConstraintSettings

C: `JPH_HingeConstraint_GetSettings`
*>
extern fn void HingeConstraint.get_settings(HingeConstraint* self, HingeConstraintSettings* settings) @cname("JPH_HingeConstraint_GetSettings");

<*
Get the attachment point for body 1 relative to body 1 COM (transform by Body::GetCenterOfMassTransform to take to world space).

Jolt: JPH::HingeConstraint::GetLocalSpacePoint1

C: `JPH_HingeConstraint_GetLocalSpacePoint1`
*>
extern fn void HingeConstraint.get_local_space_point1(HingeConstraint* self, Vec3* result) @cname("JPH_HingeConstraint_GetLocalSpacePoint1");

<*
Get the attachment point for body 2 relative to body 2 COM (transform by Body::GetCenterOfMassTransform to take to world space).

Jolt: JPH::HingeConstraint::GetLocalSpacePoint2

C: `JPH_HingeConstraint_GetLocalSpacePoint2`
*>
extern fn void HingeConstraint.get_local_space_point2(HingeConstraint* self, Vec3* result) @cname("JPH_HingeConstraint_GetLocalSpacePoint2");

<*
Gets the local space hinge axis.

Jolt: JPH::HingeConstraint::GetLocalSpaceHingeAxis1

C: `JPH_HingeConstraint_GetLocalSpaceHingeAxis1`
*>
extern fn void HingeConstraint.get_local_space_hinge_axis1(HingeConstraint* self, Vec3* result) @cname("JPH_HingeConstraint_GetLocalSpaceHingeAxis1");

<*
Gets the local space hinge axis.

Jolt: JPH::HingeConstraint::GetLocalSpaceHingeAxis2

C: `JPH_HingeConstraint_GetLocalSpaceHingeAxis2`
*>
extern fn void HingeConstraint.get_local_space_hinge_axis2(HingeConstraint* self, Vec3* result) @cname("JPH_HingeConstraint_GetLocalSpaceHingeAxis2");

<*
Gets the local space normal axis.

Jolt: JPH::HingeConstraint::GetLocalSpaceNormalAxis1

C: `JPH_HingeConstraint_GetLocalSpaceNormalAxis1`
*>
extern fn void HingeConstraint.get_local_space_normal_axis1(HingeConstraint* self, Vec3* result) @cname("JPH_HingeConstraint_GetLocalSpaceNormalAxis1");

<*
Gets the local space normal axis.

Jolt: JPH::HingeConstraint::GetLocalSpaceNormalAxis2

C: `JPH_HingeConstraint_GetLocalSpaceNormalAxis2`
*>
extern fn void HingeConstraint.get_local_space_normal_axis2(HingeConstraint* self, Vec3* result) @cname("JPH_HingeConstraint_GetLocalSpaceNormalAxis2");

<*
Get the current rotation angle from the rest position.

Jolt: JPH::HingeConstraint::GetCurrentAngle

C: `JPH_HingeConstraint_GetCurrentAngle`
*>
extern fn float HingeConstraint.get_current_angle(HingeConstraint* self) @cname("JPH_HingeConstraint_GetCurrentAngle");

<*
Sets the max friction torque.

Jolt: JPH::HingeConstraint::SetMaxFrictionTorque

C: `JPH_HingeConstraint_SetMaxFrictionTorque`
*>
extern fn void HingeConstraint.set_max_friction_torque(HingeConstraint* self, float friction_torque) @cname("JPH_HingeConstraint_SetMaxFrictionTorque");

<*
Gets the max friction torque.

Jolt: JPH::HingeConstraint::GetMaxFrictionTorque

C: `JPH_HingeConstraint_GetMaxFrictionTorque`
*>
extern fn float HingeConstraint.get_max_friction_torque(HingeConstraint* self) @cname("JPH_HingeConstraint_GetMaxFrictionTorque");

<*
Sets the motor settings of the hinge constraint.

C: `JPH_HingeConstraint_SetMotorSettings`
*>
extern fn void HingeConstraint.set_motor_settings(HingeConstraint* self, MotorSettings* settings) @cname("JPH_HingeConstraint_SetMotorSettings");

<*
Gets the motor settings.

Jolt: JPH::HingeConstraint::GetMotorSettings

C: `JPH_HingeConstraint_GetMotorSettings`
*>
extern fn void HingeConstraint.get_motor_settings(HingeConstraint* self, MotorSettings* result) @cname("JPH_HingeConstraint_GetMotorSettings");

<*
Sets the motor state.

Jolt: JPH::HingeConstraint::SetMotorState

C: `JPH_HingeConstraint_SetMotorState`
*>
extern fn void HingeConstraint.set_motor_state(HingeConstraint* self, MotorState state) @cname("JPH_HingeConstraint_SetMotorState");

<*
Gets the motor state.

Jolt: JPH::HingeConstraint::GetMotorState

C: `JPH_HingeConstraint_GetMotorState`
*>
extern fn MotorState HingeConstraint.get_motor_state(HingeConstraint* self) @cname("JPH_HingeConstraint_GetMotorState");

<*
rad/s.

Jolt: JPH::HingeConstraint::SetTargetAngularVelocity

C: `JPH_HingeConstraint_SetTargetAngularVelocity`
*>
extern fn void HingeConstraint.set_target_angular_velocity(HingeConstraint* self, float angular_velocity) @cname("JPH_HingeConstraint_SetTargetAngularVelocity");

<*
Gets the target angular velocity.

Jolt: JPH::HingeConstraint::GetTargetAngularVelocity

C: `JPH_HingeConstraint_GetTargetAngularVelocity`
*>
extern fn float HingeConstraint.get_target_angular_velocity(HingeConstraint* self) @cname("JPH_HingeConstraint_GetTargetAngularVelocity");

<*
rad.

Jolt: JPH::HingeConstraint::SetTargetAngle

C: `JPH_HingeConstraint_SetTargetAngle`
*>
extern fn void HingeConstraint.set_target_angle(HingeConstraint* self, float angle) @cname("JPH_HingeConstraint_SetTargetAngle");

<*
Gets the target angle.

Jolt: JPH::HingeConstraint::GetTargetAngle

C: `JPH_HingeConstraint_GetTargetAngle`
*>
extern fn float HingeConstraint.get_target_angle(HingeConstraint* self) @cname("JPH_HingeConstraint_GetTargetAngle");

<*
Update the rotation limits of the hinge, value in radians (see HingeConstraintSettings).

Jolt: JPH::HingeConstraint::SetLimits

C: `JPH_HingeConstraint_SetLimits`
*>
extern fn void HingeConstraint.set_limits(HingeConstraint* self, float in_limits_min, float in_limits_max) @cname("JPH_HingeConstraint_SetLimits");

<*
Gets the limits min.

Jolt: JPH::HingeConstraint::GetLimitsMin

C: `JPH_HingeConstraint_GetLimitsMin`
*>
extern fn float HingeConstraint.get_limits_min(HingeConstraint* self) @cname("JPH_HingeConstraint_GetLimitsMin");

<*
Gets the limits max.

Jolt: JPH::HingeConstraint::GetLimitsMax

C: `JPH_HingeConstraint_GetLimitsMax`
*>
extern fn float HingeConstraint.get_limits_max(HingeConstraint* self) @cname("JPH_HingeConstraint_GetLimitsMax");

<*
Returns true if the hinge has rotation limits enabled.

C: `JPH_HingeConstraint_HasLimits`
*>
extern fn bool HingeConstraint.has_limits(HingeConstraint* self) @cname("JPH_HingeConstraint_HasLimits");

<*
Update the limits spring settings.

Jolt: JPH::HingeConstraint::GetLimitsSpringSettings

C: `JPH_HingeConstraint_GetLimitsSpringSettings`
*>
extern fn void HingeConstraint.get_limits_spring_settings(HingeConstraint* self, SpringSettings* result) @cname("JPH_HingeConstraint_GetLimitsSpringSettings");

<*
Sets the limits spring settings.

Jolt: JPH::HingeConstraint::SetLimitsSpringSettings

C: `JPH_HingeConstraint_SetLimitsSpringSettings`
*>
extern fn void HingeConstraint.set_limits_spring_settings(HingeConstraint* self, SpringSettings* settings) @cname("JPH_HingeConstraint_SetLimitsSpringSettings");

<*
Name: Get Lagrange multiplier from last physics update (the linear/angular impulse applied to satisfy the constraint).

Jolt: JPH::HingeConstraint::GetTotalLambdaPosition

C: `JPH_HingeConstraint_GetTotalLambdaPosition`
*>
extern fn void HingeConstraint.get_total_lambda_position(HingeConstraint* self, Vec3* result) @cname("JPH_HingeConstraint_GetTotalLambdaPosition");

<*
Gets the total lambda rotation.

Jolt: JPH::HingeConstraint::GetTotalLambdaRotation

C: `JPH_HingeConstraint_GetTotalLambdaRotation`
*>
extern fn void HingeConstraint.get_total_lambda_rotation(HingeConstraint* self, float* rotation) @cname("JPH_HingeConstraint_GetTotalLambdaRotation");

<*
Gets the total lambda rotation limits.

Jolt: JPH::HingeConstraint::GetTotalLambdaRotationLimits

C: `JPH_HingeConstraint_GetTotalLambdaRotationLimits`
*>
extern fn float HingeConstraint.get_total_lambda_rotation_limits(HingeConstraint* self) @cname("JPH_HingeConstraint_GetTotalLambdaRotationLimits");

<*
Gets the total lambda motor.

Jolt: JPH::HingeConstraint::GetTotalLambdaMotor

C: `JPH_HingeConstraint_GetTotalLambdaMotor`
*>
extern fn float HingeConstraint.get_total_lambda_motor(HingeConstraint* self) @cname("JPH_HingeConstraint_GetTotalLambdaMotor");

<*
Initializes the SliderConstraintSettings with default values.

C: `JPH_SliderConstraintSettings_Init`
*>
extern fn void SliderConstraintSettings.init(SliderConstraintSettings* self) @cname("JPH_SliderConstraintSettings_Init");

<*
Sets the slider axis.

C: `JPH_SliderConstraintSettings_SetSliderAxis`
*>
extern fn void SliderConstraintSettings.set_slider_axis(SliderConstraintSettings* self, Vec3* axis) @cname("JPH_SliderConstraintSettings_SetSliderAxis");

<*
Construct slider constraint.

Jolt: JPH::SliderConstraint::SliderConstraint (constructor)

C: `JPH_SliderConstraint_Create`
*>
extern fn SliderConstraint* slider_constraint_create(SliderConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_SliderConstraint_Create");

<*
Gets the settings.

Jolt: JPH::SliderConstraint::GetConstraintSettings

C: `JPH_SliderConstraint_GetSettings`
*>
extern fn void SliderConstraint.get_settings(SliderConstraint* self, SliderConstraintSettings* settings) @cname("JPH_SliderConstraint_GetSettings");

<*
Get the current distance from the rest position.

Jolt: JPH::SliderConstraint::GetCurrentPosition

C: `JPH_SliderConstraint_GetCurrentPosition`
*>
extern fn float SliderConstraint.get_current_position(SliderConstraint* self) @cname("JPH_SliderConstraint_GetCurrentPosition");

<*
Friction control.

Jolt: JPH::SliderConstraint::SetMaxFrictionForce

C: `JPH_SliderConstraint_SetMaxFrictionForce`
*>
extern fn void SliderConstraint.set_max_friction_force(SliderConstraint* self, float friction_force) @cname("JPH_SliderConstraint_SetMaxFrictionForce");

<*
Gets the max friction force.

Jolt: JPH::SliderConstraint::GetMaxFrictionForce

C: `JPH_SliderConstraint_GetMaxFrictionForce`
*>
extern fn float SliderConstraint.get_max_friction_force(SliderConstraint* self) @cname("JPH_SliderConstraint_GetMaxFrictionForce");

<*
Sets the motor settings of the slider constraint.

C: `JPH_SliderConstraint_SetMotorSettings`
*>
extern fn void SliderConstraint.set_motor_settings(SliderConstraint* self, MotorSettings* settings) @cname("JPH_SliderConstraint_SetMotorSettings");

<*
Motor settings.

Jolt: JPH::SliderConstraint::GetMotorSettings

C: `JPH_SliderConstraint_GetMotorSettings`
*>
extern fn void SliderConstraint.get_motor_settings(SliderConstraint* self, MotorSettings* result) @cname("JPH_SliderConstraint_GetMotorSettings");

<*
Sets the motor state.

Jolt: JPH::SliderConstraint::SetMotorState

C: `JPH_SliderConstraint_SetMotorState`
*>
extern fn void SliderConstraint.set_motor_state(SliderConstraint* self, MotorState state) @cname("JPH_SliderConstraint_SetMotorState");

<*
Gets the motor state.

Jolt: JPH::SliderConstraint::GetMotorState

C: `JPH_SliderConstraint_GetMotorState`
*>
extern fn MotorState SliderConstraint.get_motor_state(SliderConstraint* self) @cname("JPH_SliderConstraint_GetMotorState");

<*
Sets the target velocity.

Jolt: JPH::SliderConstraint::SetTargetVelocity

C: `JPH_SliderConstraint_SetTargetVelocity`
*>
extern fn void SliderConstraint.set_target_velocity(SliderConstraint* self, float velocity) @cname("JPH_SliderConstraint_SetTargetVelocity");

<*
Gets the target velocity.

Jolt: JPH::SliderConstraint::GetTargetVelocity

C: `JPH_SliderConstraint_GetTargetVelocity`
*>
extern fn float SliderConstraint.get_target_velocity(SliderConstraint* self) @cname("JPH_SliderConstraint_GetTargetVelocity");

<*
Sets the target position.

Jolt: JPH::SliderConstraint::SetTargetPosition

C: `JPH_SliderConstraint_SetTargetPosition`
*>
extern fn void SliderConstraint.set_target_position(SliderConstraint* self, float position) @cname("JPH_SliderConstraint_SetTargetPosition");

<*
Gets the target position.

Jolt: JPH::SliderConstraint::GetTargetPosition

C: `JPH_SliderConstraint_GetTargetPosition`
*>
extern fn float SliderConstraint.get_target_position(SliderConstraint* self) @cname("JPH_SliderConstraint_GetTargetPosition");

<*
Update the limits of the slider constraint (see SliderConstraintSettings).

Jolt: JPH::SliderConstraint::SetLimits

C: `JPH_SliderConstraint_SetLimits`
*>
extern fn void SliderConstraint.set_limits(SliderConstraint* self, float in_limits_min, float in_limits_max) @cname("JPH_SliderConstraint_SetLimits");

<*
Gets the limits min.

Jolt: JPH::SliderConstraint::GetLimitsMin

C: `JPH_SliderConstraint_GetLimitsMin`
*>
extern fn float SliderConstraint.get_limits_min(SliderConstraint* self) @cname("JPH_SliderConstraint_GetLimitsMin");

<*
Gets the limits max.

Jolt: JPH::SliderConstraint::GetLimitsMax

C: `JPH_SliderConstraint_GetLimitsMax`
*>
extern fn float SliderConstraint.get_limits_max(SliderConstraint* self) @cname("JPH_SliderConstraint_GetLimitsMax");

<*
Returns true if the slider has translation limits enabled.

C: `JPH_SliderConstraint_HasLimits`
*>
extern fn bool SliderConstraint.has_limits(SliderConstraint* self) @cname("JPH_SliderConstraint_HasLimits");

<*
Update the limits spring settings.

Jolt: JPH::SliderConstraint::GetLimitsSpringSettings

C: `JPH_SliderConstraint_GetLimitsSpringSettings`
*>
extern fn void SliderConstraint.get_limits_spring_settings(SliderConstraint* self, SpringSettings* result) @cname("JPH_SliderConstraint_GetLimitsSpringSettings");

<*
Sets the limits spring settings.

Jolt: JPH::SliderConstraint::SetLimitsSpringSettings

C: `JPH_SliderConstraint_SetLimitsSpringSettings`
*>
extern fn void SliderConstraint.set_limits_spring_settings(SliderConstraint* self, SpringSettings* settings) @cname("JPH_SliderConstraint_SetLimitsSpringSettings");

<*
Name: Get Lagrange multiplier from last physics update (the linear/angular impulse applied to satisfy the constraint).

Jolt: JPH::SliderConstraint::GetTotalLambdaPosition

C: `JPH_SliderConstraint_GetTotalLambdaPosition`
*>
extern fn void SliderConstraint.get_total_lambda_position(SliderConstraint* self, float* position) @cname("JPH_SliderConstraint_GetTotalLambdaPosition");

<*
Gets the total lambda position limits.

Jolt: JPH::SliderConstraint::GetTotalLambdaPositionLimits

C: `JPH_SliderConstraint_GetTotalLambdaPositionLimits`
*>
extern fn float SliderConstraint.get_total_lambda_position_limits(SliderConstraint* self) @cname("JPH_SliderConstraint_GetTotalLambdaPositionLimits");

<*
Gets the total lambda rotation.

Jolt: JPH::SliderConstraint::GetTotalLambdaRotation

C: `JPH_SliderConstraint_GetTotalLambdaRotation`
*>
extern fn void SliderConstraint.get_total_lambda_rotation(SliderConstraint* self, Vec3* result) @cname("JPH_SliderConstraint_GetTotalLambdaRotation");

<*
Gets the total lambda motor.

Jolt: JPH::SliderConstraint::GetTotalLambdaMotor

C: `JPH_SliderConstraint_GetTotalLambdaMotor`
*>
extern fn float SliderConstraint.get_total_lambda_motor(SliderConstraint* self) @cname("JPH_SliderConstraint_GetTotalLambdaMotor");

<*
Initializes the ConeConstraintSettings with default values.

C: `JPH_ConeConstraintSettings_Init`
*>
extern fn void ConeConstraintSettings.init(ConeConstraintSettings* self) @cname("JPH_ConeConstraintSettings_Init");

<*
Construct cone constraint.

Jolt: JPH::ConeConstraint::ConeConstraint (constructor)

C: `JPH_ConeConstraint_Create`
*>
extern fn ConeConstraint* cone_constraint_create(ConeConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_ConeConstraint_Create");

<*
Gets the settings.

Jolt: JPH::ConeConstraint::GetConstraintSettings

C: `JPH_ConeConstraint_GetSettings`
*>
extern fn void ConeConstraint.get_settings(ConeConstraint* self, ConeConstraintSettings* settings) @cname("JPH_ConeConstraint_GetSettings");

<*
Update maximum angle between body 1 and 2 (see ConeConstraintSettings).

Jolt: JPH::ConeConstraint::SetHalfConeAngle

C: `JPH_ConeConstraint_SetHalfConeAngle`
*>
extern fn void ConeConstraint.set_half_cone_angle(ConeConstraint* self, float half_cone_angle) @cname("JPH_ConeConstraint_SetHalfConeAngle");

<*
Gets the cos half cone angle.

Jolt: JPH::ConeConstraint::GetCosHalfConeAngle

C: `JPH_ConeConstraint_GetCosHalfConeAngle`
*>
extern fn float ConeConstraint.get_cos_half_cone_angle(ConeConstraint* self) @cname("JPH_ConeConstraint_GetCosHalfConeAngle");

<*
Name: Get Lagrange multiplier from last physics update (the linear/angular impulse applied to satisfy the constraint).

Jolt: JPH::ConeConstraint::GetTotalLambdaPosition

C: `JPH_ConeConstraint_GetTotalLambdaPosition`
*>
extern fn void ConeConstraint.get_total_lambda_position(ConeConstraint* self, Vec3* result) @cname("JPH_ConeConstraint_GetTotalLambdaPosition");

<*
Gets the total lambda rotation.

Jolt: JPH::ConeConstraint::GetTotalLambdaRotation

C: `JPH_ConeConstraint_GetTotalLambdaRotation`
*>
extern fn float ConeConstraint.get_total_lambda_rotation(ConeConstraint* self) @cname("JPH_ConeConstraint_GetTotalLambdaRotation");

<*
Initializes the SwingTwistConstraintSettings with default values.

C: `JPH_SwingTwistConstraintSettings_Init`
*>
extern fn void SwingTwistConstraintSettings.init(SwingTwistConstraintSettings* self) @cname("JPH_SwingTwistConstraintSettings_Init");

<*
Construct swing twist constraint.

Jolt: JPH::SwingTwistConstraint::SwingTwistConstraint (constructor)

C: `JPH_SwingTwistConstraint_Create`
*>
extern fn SwingTwistConstraint* swing_twist_constraint_create(SwingTwistConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_SwingTwistConstraint_Create");

<*
Gets the settings.

Jolt: JPH::SwingTwistConstraint::GetConstraintSettings

C: `JPH_SwingTwistConstraint_GetSettings`
*>
extern fn void SwingTwistConstraint.get_settings(SwingTwistConstraint* self, SwingTwistConstraintSettings* settings) @cname("JPH_SwingTwistConstraint_GetSettings");

<*
Name: Constraint limits.

Jolt: JPH::SwingTwistConstraint::GetNormalHalfConeAngle

C: `JPH_SwingTwistConstraint_GetNormalHalfConeAngle`
*>
extern fn float SwingTwistConstraint.get_normal_half_cone_angle(SwingTwistConstraint* self) @cname("JPH_SwingTwistConstraint_GetNormalHalfConeAngle");

<*
Name: Get Lagrange multiplier from last physics update (the linear/angular impulse applied to satisfy the constraint).

Jolt: JPH::SwingTwistConstraint::GetTotalLambdaPosition

C: `JPH_SwingTwistConstraint_GetTotalLambdaPosition`
*>
extern fn void SwingTwistConstraint.get_total_lambda_position(SwingTwistConstraint* self, Vec3* result) @cname("JPH_SwingTwistConstraint_GetTotalLambdaPosition");

<*
Gets the total lambda twist.

Jolt: JPH::SwingTwistConstraint::GetTotalLambdaTwist

C: `JPH_SwingTwistConstraint_GetTotalLambdaTwist`
*>
extern fn float SwingTwistConstraint.get_total_lambda_twist(SwingTwistConstraint* self) @cname("JPH_SwingTwistConstraint_GetTotalLambdaTwist");

<*
Gets the total lambda swing y.

C: `JPH_SwingTwistConstraint_GetTotalLambdaSwingY`
*>
extern fn float SwingTwistConstraint.get_total_lambda_swing_y(SwingTwistConstraint* self) @cname("JPH_SwingTwistConstraint_GetTotalLambdaSwingY");

<*
Gets the total lambda swing z.

C: `JPH_SwingTwistConstraint_GetTotalLambdaSwingZ`
*>
extern fn float SwingTwistConstraint.get_total_lambda_swing_z(SwingTwistConstraint* self) @cname("JPH_SwingTwistConstraint_GetTotalLambdaSwingZ");

<*
Gets the total lambda motor.

C: `JPH_SwingTwistConstraint_GetTotalLambdaMotor`
*>
extern fn void SwingTwistConstraint.get_total_lambda_motor(SwingTwistConstraint* self, Vec3* result) @cname("JPH_SwingTwistConstraint_GetTotalLambdaMotor");

<*
Initializes the SixDOFConstraintSettings with default values.

C: `JPH_SixDOFConstraintSettings_Init`
*>
extern fn void SixDOFConstraintSettings.init(SixDOFConstraintSettings* self) @cname("JPH_SixDOFConstraintSettings_Init");

<*
Marks the given axis as free.

C: `JPH_SixDOFConstraintSettings_MakeFreeAxis`
*>
extern fn void SixDOFConstraintSettings.make_free_axis(SixDOFConstraintSettings* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraintSettings_MakeFreeAxis");

<*
Returns true if the given axis is free.

C: `JPH_SixDOFConstraintSettings_IsFreeAxis`
*>
extern fn bool SixDOFConstraintSettings.is_free_axis(SixDOFConstraintSettings* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraintSettings_IsFreeAxis");

<*
Marks the given axis as fixed.

C: `JPH_SixDOFConstraintSettings_MakeFixedAxis`
*>
extern fn void SixDOFConstraintSettings.make_fixed_axis(SixDOFConstraintSettings* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraintSettings_MakeFixedAxis");

<*
Returns true if the given axis is fixed.

C: `JPH_SixDOFConstraintSettings_IsFixedAxis`
*>
extern fn bool SixDOFConstraintSettings.is_fixed_axis(SixDOFConstraintSettings* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraintSettings_IsFixedAxis");

<*
Sets the limited axis.

C: `JPH_SixDOFConstraintSettings_SetLimitedAxis`
*>
extern fn void SixDOFConstraintSettings.set_limited_axis(SixDOFConstraintSettings* self, SixDOFConstraintAxis axis, float min, float max) @cname("JPH_SixDOFConstraintSettings_SetLimitedAxis");

<*
Construct six DOF constraint.

Jolt: JPH::SixDOFConstraint::SixDOFConstraint (constructor)

C: `JPH_SixDOFConstraint_Create`
*>
extern fn SixDOFConstraint* six_dof_constraint_create(SixDOFConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_SixDOFConstraint_Create");

<*
Gets the settings.

Jolt: JPH::SixDOFConstraint::GetConstraintSettings

C: `JPH_SixDOFConstraint_GetSettings`
*>
extern fn void SixDOFConstraint.get_settings(SixDOFConstraint* self, SixDOFConstraintSettings* settings) @cname("JPH_SixDOFConstraint_GetSettings");

<*
Get constraint Limits.

Jolt: JPH::SixDOFConstraint::GetLimitsMin

C: `JPH_SixDOFConstraint_GetLimitsMin`
*>
extern fn float SixDOFConstraint.get_limits_min(SixDOFConstraint* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_GetLimitsMin");

<*
Gets the limits max.

Jolt: JPH::SixDOFConstraint::GetLimitsMax

C: `JPH_SixDOFConstraint_GetLimitsMax`
*>
extern fn float SixDOFConstraint.get_limits_max(SixDOFConstraint* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_GetLimitsMax");

<*
Name: Get Lagrange multiplier from last physics update (the linear/angular impulse applied to satisfy the constraint).

Jolt: JPH::SixDOFConstraint::GetTotalLambdaPosition

C: `JPH_SixDOFConstraint_GetTotalLambdaPosition`
*>
extern fn void SixDOFConstraint.get_total_lambda_position(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTotalLambdaPosition");

<*
Gets the total lambda rotation.

Jolt: JPH::SixDOFConstraint::GetTotalLambdaRotation

C: `JPH_SixDOFConstraint_GetTotalLambdaRotation`
*>
extern fn void SixDOFConstraint.get_total_lambda_rotation(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTotalLambdaRotation");

<*
Gets the total lambda motor translation.

Jolt: JPH::SixDOFConstraint::GetTotalLambdaMotorTranslation

C: `JPH_SixDOFConstraint_GetTotalLambdaMotorTranslation`
*>
extern fn void SixDOFConstraint.get_total_lambda_motor_translation(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTotalLambdaMotorTranslation");

<*
Gets the total lambda motor rotation.

Jolt: JPH::SixDOFConstraint::GetTotalLambdaMotorRotation

C: `JPH_SixDOFConstraint_GetTotalLambdaMotorRotation`
*>
extern fn void SixDOFConstraint.get_total_lambda_motor_rotation(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTotalLambdaMotorRotation");

<*
Gets the translation limits min.

Jolt: JPH::SixDOFConstraint::GetTranslationLimitsMin

C: `JPH_SixDOFConstraint_GetTranslationLimitsMin`
*>
extern fn void SixDOFConstraint.get_translation_limits_min(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTranslationLimitsMin");

<*
Gets the translation limits max.

Jolt: JPH::SixDOFConstraint::GetTranslationLimitsMax

C: `JPH_SixDOFConstraint_GetTranslationLimitsMax`
*>
extern fn void SixDOFConstraint.get_translation_limits_max(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTranslationLimitsMax");

<*
Gets the rotation limits min.

Jolt: JPH::SixDOFConstraint::GetRotationLimitsMin

C: `JPH_SixDOFConstraint_GetRotationLimitsMin`
*>
extern fn void SixDOFConstraint.get_rotation_limits_min(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetRotationLimitsMin");

<*
Gets the rotation limits max.

Jolt: JPH::SixDOFConstraint::GetRotationLimitsMax

C: `JPH_SixDOFConstraint_GetRotationLimitsMax`
*>
extern fn void SixDOFConstraint.get_rotation_limits_max(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetRotationLimitsMax");

<*
Check which axis are fixed/free.

Jolt: JPH::SixDOFConstraint::IsFixedAxis

C: `JPH_SixDOFConstraint_IsFixedAxis`
*>
extern fn bool SixDOFConstraint.is_fixed_axis(SixDOFConstraint* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_IsFixedAxis");

<*
Returns true if the given axis is free.

C: `JPH_SixDOFConstraint_IsFreeAxis`
*>
extern fn bool SixDOFConstraint.is_free_axis(SixDOFConstraint* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_IsFreeAxis");

<*
Update the limits spring settings.

Jolt: JPH::SixDOFConstraint::GetLimitsSpringSettings

C: `JPH_SixDOFConstraint_GetLimitsSpringSettings`
*>
extern fn void SixDOFConstraint.get_limits_spring_settings(SixDOFConstraint* self, SpringSettings* result, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_GetLimitsSpringSettings");

<*
Sets the limits spring settings.

C: `JPH_SixDOFConstraint_SetLimitsSpringSettings`
*>
extern fn void SixDOFConstraint.set_limits_spring_settings(SixDOFConstraint* self, SpringSettings* settings, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_SetLimitsSpringSettings");

<*
Set the max friction for each axis.

Jolt: JPH::SixDOFConstraint::SetMaxFriction

C: `JPH_SixDOFConstraint_SetMaxFriction`
*>
extern fn void SixDOFConstraint.set_max_friction(SixDOFConstraint* self, SixDOFConstraintAxis axis, float in_friction) @cname("JPH_SixDOFConstraint_SetMaxFriction");

<*
Gets the max friction.

Jolt: JPH::SixDOFConstraint::GetMaxFriction

C: `JPH_SixDOFConstraint_GetMaxFriction`
*>
extern fn float SixDOFConstraint.get_max_friction(SixDOFConstraint* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_GetMaxFriction");

<*
Get rotation of constraint in constraint space.

Jolt: JPH::SixDOFConstraint::GetRotationInConstraintSpace

C: `JPH_SixDOFConstraint_GetRotationInConstraintSpace`
*>
extern fn void SixDOFConstraint.get_rotation_in_constraint_space(SixDOFConstraint* self, Quat* result) @cname("JPH_SixDOFConstraint_GetRotationInConstraintSpace");

<*
Motor settings.

Jolt: JPH::SixDOFConstraint::GetMotorSettings

C: `JPH_SixDOFConstraint_GetMotorSettings`
*>
extern fn void SixDOFConstraint.get_motor_settings(SixDOFConstraint* self, SixDOFConstraintAxis axis, MotorSettings* settings) @cname("JPH_SixDOFConstraint_GetMotorSettings");

<*
Motor controls.
Translation motors work in constraint space of body 1.
Rotation motors work in constraint space of body 2 (!).

Jolt: JPH::SixDOFConstraint::SetMotorState

C: `JPH_SixDOFConstraint_SetMotorState`
*>
extern fn void SixDOFConstraint.set_motor_state(SixDOFConstraint* self, SixDOFConstraintAxis axis, MotorState state) @cname("JPH_SixDOFConstraint_SetMotorState");

<*
Gets the motor state.

Jolt: JPH::SixDOFConstraint::GetMotorState

C: `JPH_SixDOFConstraint_GetMotorState`
*>
extern fn MotorState SixDOFConstraint.get_motor_state(SixDOFConstraint* self, SixDOFConstraintAxis axis) @cname("JPH_SixDOFConstraint_GetMotorState");

<*
Sets the target velocity cs.

Jolt: JPH::SixDOFConstraint::SetTargetVelocityCS

C: `JPH_SixDOFConstraint_SetTargetVelocityCS`
*>
extern fn void SixDOFConstraint.set_target_velocity_cs(SixDOFConstraint* self, Vec3* in_velocity) @cname("JPH_SixDOFConstraint_SetTargetVelocityCS");

<*
Set the target velocity in body 1 constraint space.

Jolt: JPH::SixDOFConstraint::GetTargetVelocityCS

C: `JPH_SixDOFConstraint_GetTargetVelocityCS`
*>
extern fn void SixDOFConstraint.get_target_velocity_cs(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTargetVelocityCS");

<*
Set the target angular velocity in body 2 constraint space (!).

Jolt: JPH::SixDOFConstraint::SetTargetAngularVelocityCS

C: `JPH_SixDOFConstraint_SetTargetAngularVelocityCS`
*>
extern fn void SixDOFConstraint.set_target_angular_velocity_cs(SixDOFConstraint* self, Vec3* in_angular_velocity) @cname("JPH_SixDOFConstraint_SetTargetAngularVelocityCS");

<*
Gets the target angular velocity cs.

Jolt: JPH::SixDOFConstraint::GetTargetAngularVelocityCS

C: `JPH_SixDOFConstraint_GetTargetAngularVelocityCS`
*>
extern fn void SixDOFConstraint.get_target_angular_velocity_cs(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTargetAngularVelocityCS");

<*
Sets the target position cs.

Jolt: JPH::SixDOFConstraint::SetTargetPositionCS

C: `JPH_SixDOFConstraint_SetTargetPositionCS`
*>
extern fn void SixDOFConstraint.set_target_position_cs(SixDOFConstraint* self, Vec3* in_position) @cname("JPH_SixDOFConstraint_SetTargetPositionCS");

<*
Set the target position in body 1 constraint space.

Jolt: JPH::SixDOFConstraint::GetTargetPositionCS

C: `JPH_SixDOFConstraint_GetTargetPositionCS`
*>
extern fn void SixDOFConstraint.get_target_position_cs(SixDOFConstraint* self, Vec3* result) @cname("JPH_SixDOFConstraint_GetTargetPositionCS");

<*
Set the target orientation in body 1 constraint space.

Jolt: JPH::SixDOFConstraint::SetTargetOrientationCS

C: `JPH_SixDOFConstraint_SetTargetOrientationCS`
*>
extern fn void SixDOFConstraint.set_target_orientation_cs(SixDOFConstraint* self, Quat* in_orientation) @cname("JPH_SixDOFConstraint_SetTargetOrientationCS");

<*
Gets the target orientation cs.

Jolt: JPH::SixDOFConstraint::GetTargetOrientationCS

C: `JPH_SixDOFConstraint_GetTargetOrientationCS`
*>
extern fn void SixDOFConstraint.get_target_orientation_cs(SixDOFConstraint* self, Quat* result) @cname("JPH_SixDOFConstraint_GetTargetOrientationCS");

<*
Set the target orientation in body space (R2 = R1 * inOrientation, where R1 and R2 are the world space rotations for body 1 and 2).
Solve: R2 * ConstraintToBody2 = R1 * ConstraintToBody1 * q (see SwingTwistConstraint::GetSwingTwist) and R2 = R1 * inOrientation for q.

Jolt: JPH::SixDOFConstraint::SetTargetOrientationBS

C: `JPH_SixDOFConstraint_SetTargetOrientationBS`
*>
extern fn void SixDOFConstraint.set_target_orientation_bs(SixDOFConstraint* self, Quat* in_orientation) @cname("JPH_SixDOFConstraint_SetTargetOrientationBS");

<*
Initializes the GearConstraintSettings with default values.

C: `JPH_GearConstraintSettings_Init`
*>
extern fn void GearConstraintSettings.init(GearConstraintSettings* self) @cname("JPH_GearConstraintSettings_Init");

<*
Construct gear constraint.

Jolt: JPH::GearConstraint::GearConstraint (constructor)

C: `JPH_GearConstraint_Create`
*>
extern fn GearConstraint* gear_constraint_create(GearConstraintSettings* settings, Body* body1, Body* body2) @cname("JPH_GearConstraint_Create");

<*
Gets the settings.

Jolt: JPH::GearConstraint::GetConstraintSettings

C: `JPH_GearConstraint_GetSettings`
*>
extern fn void GearConstraint.get_settings(GearConstraint* self, GearConstraintSettings* settings) @cname("JPH_GearConstraint_GetSettings");

<*
The constraints that constrain both gears (2 hinges), optional and used to calculate the rotation error and fix numerical drift.

Jolt: JPH::GearConstraint::SetConstraints

C: `JPH_GearConstraint_SetConstraints`
*>
extern fn void GearConstraint.set_constraints(GearConstraint* self, Constraint* gear1, Constraint* gear2) @cname("JPH_GearConstraint_SetConstraints");

<*
Name: Get Lagrange multiplier from last physics update (the angular impulse applied to satisfy the constraint).

Jolt: JPH::GearConstraint::GetTotalLambda

C: `JPH_GearConstraint_GetTotalLambda`
*>
extern fn float GearConstraint.get_total_lambda(GearConstraint* self) @cname("JPH_GearConstraint_GetTotalLambda");
