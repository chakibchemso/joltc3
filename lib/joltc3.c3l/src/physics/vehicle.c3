module jolt::physics::vehicle;

import jolt::core;
import jolt::math;
import jolt::physics::body;
import jolt::physics::collision;
import jolt::physics::collision::shape;
import jolt::physics::constraints;

<*
Base class for wheel settings, each VehicleController can implement a derived class of this
*>
typedef WheelSettings = void;

<*
WheelSettings object specifically for WheeledVehicleController
*>
typedef WheelSettingsWV = void;

<*
WheelSettings object specifically for TrackedVehicleController
*>
typedef WheelSettingsTV = void;

<*
Base class for runtime data for a wheel, each VehicleController can implement a derived class of this
*>
typedef Wheel = void;

<*
Wheel object specifically for WheeledVehicleController
*>
typedef WheelWV = void;

<*
Wheel object specifically for TrackedVehicleController
*>
typedef WheelTV = void;

<*
Runtime data for engine
*>
typedef VehicleEngine = void;

<*
Runtime data for transmission
*>
typedef VehicleTransmission = void;

<*
Configuration for the transmission of a vehicle (gear box)
*>
typedef VehicleTransmissionSettings = void;

<*
Class that does collision detection between wheels and ground
*>
typedef VehicleCollisionTester = void;

<*
Collision tester that tests collision using a raycast
*>
typedef VehicleCollisionTesterRay = void;

<*
Collision tester that tests collision using a sphere cast
*>
typedef VehicleCollisionTesterCastSphere = void;

<*
Collision tester that tests collision using a cylinder shape
*>
typedef VehicleCollisionTesterCastCylinder = void;

<*
Constraint that simulates a vehicle
Note: Don't forget to register the constraint as a StepListener with the PhysicsSystem!
When the vehicle drives over very light objects (rubble) you may see the car body dip down. This is a known issue and is an artifact of the iterative solver that Jolt is using.
Basically if a light object is sandwiched between two heavy objects (the static floor and the car body), the light object is not able to transfer enough force from the ground to
the car body to keep the car body up. You can see this effect in the HeavyOnLightTest sample, the boxes on the right have a lot of penetration because they're on top of light objects.
There are a couple of ways to improve this:
1. You can increase the number of velocity steps (global settings PhysicsSettings::mNumVelocitySteps or if you only want to increase it on
the vehicle you can use VehicleConstraintSettings::mNumVelocityStepsOverride). E.g. going from 10 to 30 steps in the HeavyOnLightTest sample makes the penetration a lot less.
The number of position steps can also be increased (the first prevents the body from going down, the second corrects it if the problem did
occur which inevitably happens due to numerical drift). This solution costs CPU cycles.
2. You can reduce the mass difference between the vehicle body and the rubble on the floor (by making the rubble heavier or the car lighter).
3. You could filter out collisions between the vehicle collision test and the rubble completely. This would make the wheels ignore the rubble but would cause the vehicle to drive
through it as if nothing happened. You could create fake wheels (keyframed bodies) that move along with the vehicle and that only collide with rubble (and not the vehicle or the ground).
This would cause the vehicle to push away the rubble without the rubble being able to affect the vehicle (unless it hits the main body of course).
Note that when driving over rubble, you may see the wheel jump up and down quite quickly because one frame a collision is found and the next frame not.
To alleviate this, it may be needed to smooth the motion of the visual mesh for the wheel.
*>
typedef VehicleConstraint = void;

<*
Basic settings object for interface that controls acceleration / deceleration of the vehicle
*>
typedef VehicleControllerSettings = void;

<*
Settings of a vehicle with regular wheels
The properties in this controller are largely based on "Car Physics for Games" by Marco Monster.
See: https://www.asawicki.info/Mirror/Car%20Physics%20for%20Games/Car%20Physics%20for%20Games.html
*>
typedef WheeledVehicleControllerSettings = void;

<*
Settings of a two wheeled motorcycle (adds a spring to balance the motorcycle)
Note: The motor cycle controller is still in development and may need a lot of tweaks/hacks to work properly!
*>
typedef MotorcycleControllerSettings = void;

<*
Settings of a vehicle with tank tracks
Default settings are based around what I could find about the M1 Abrams tank.
Note to avoid issues with very heavy objects vs very light objects the mass of the tank should be a lot lower (say 10x) than that of a real tank. That means that the engine/brake torque is also 10x less.
*>
typedef TrackedVehicleControllerSettings = void;

<*
Runtime controller class
*>
typedef WheeledVehicleController = void;

<*
Runtime controller class
*>
typedef MotorcycleController = void;

<*
Runtime controller class for vehicle with tank tracks
*>
typedef TrackedVehicleController = void;

<*
Runtime data for interface that controls acceleration / deceleration of the vehicle
*>
typedef VehicleController = void;

<*
Runtime data for tank tracks
*>
typedef VehicleTrack = void;

<*
An anti rollbar is a stiff spring that connects two wheels to reduce the amount of roll the vehicle makes in sharp corners
See: https://en.wikipedia.org/wiki/Anti-roll_bar
*>
struct VehicleAntiRollBar
{
	<*
	Index (in mWheels) that represents the left wheel of this anti-rollbar
	*>
	int left_wheel;
	<*
	Index (in mWheels) that represents the right wheel of this anti-rollbar
	*>
	int right_wheel;
	<*
	Stiffness (spring constant in N/m) of anti rollbar, can be 0 to disable the anti-rollbar
	*>
	float stiffness;
}

<*
Configuration for constraint that simulates a wheeled vehicle.
The properties in this constraint are largely based on "Car Physics for Games" by Marco Monster.
See: https://www.asawicki.info/Mirror/Car%20Physics%20for%20Games/Car%20Physics%20for%20Games.html
*>
struct VehicleConstraintSettings
{
	<*
	Base settings shared by all constraints.
	*>
	ConstraintSettings base;
	<*
	Vector indicating the up direction of the vehicle (in local space to the body)
	*>
	Vec3 up;
	<*
	Vector indicating forward direction of the vehicle (in local space to the body)
	*>
	Vec3 forward;
	<*
	Defines the maximum pitch/roll angle (rad), can be used to avoid the car from getting upside down. The vehicle up direction will stay within a cone centered around the up axis with half top angle mMaxPitchRollAngle, set to pi to turn off.
	*>
	float max_pitch_roll_angle;
	<*
	Number of wheels in wheels.
	*>
	uint wheels_count;
	<*
	List of wheels and their properties
	*>
	WheelSettings** wheels;
	<*
	Number of anti-roll bars in anti_roll_bars.
	*>
	uint anti_roll_bars_count;
	<*
	List of anti rollbars and their properties
	*>
	VehicleAntiRollBar* anti_roll_bars;
	<*
	Defines how the vehicle can accelerate / decelerate
	*>
	VehicleControllerSettings* controller;
}

<*
Generic properties for a vehicle engine
*>
struct VehicleEngineSettings
{
	<*
	Max amount of torque (Nm) that the engine can deliver
	*>
	float max_torque;
	<*
	Min amount of revolutions per minute (rpm) the engine can produce without stalling
	*>
	float min_rpm;
	<*
	Max amount of revolutions per minute (rpm) the engine can generate
	*>
	float max_rpm;
	<*
	Y-axis: Curve that describes a ratio of the max torque the engine can produce (0 = 0, 1 = mMaxTorque). X-axis: the fraction of the RPM of the engine (0 = mMinRPM, 1 = mMaxRPM)
	*>
	LinearCurve* normalized_torque;
	<*
	Moment of inertia (kg m^2) of the engine
	*>
	float inertia;
	<*
	Angular damping factor of the wheel: dw/dt = -c * w. Value should be zero or positive and is usually close to 0.
	*>
	float angular_damping;
}

<*
Value struct (C: `JPH_VehicleDifferentialSettings`).
*>
struct VehicleDifferentialSettings
{
	<*
	Index (in mWheels) that represents the left wheel of this differential (can be -1 to indicate no wheel)
	*>
	int left_wheel;
	<*
	Index (in mWheels) that represents the right wheel of this differential (can be -1 to indicate no wheel)
	*>
	int right_wheel;
	<*
	Ratio between rotation speed of gear box and wheels
	*>
	float differential_ratio;
	<*
	Defines how the engine torque is split across the left and right wheel (0 = left, 0.5 = center, 1 = right)
	*>
	float left_right_split;
	<*
	Ratio max / min wheel speed. When this ratio is exceeded, all torque gets distributed to the slowest moving wheel. This allows implementing a limited slip differential. Set to FLT_MAX for an open differential. Value should be > 1.
	*>
	float limited_slip_ratio;
	<*
	How much of the engines torque is applied to this differential (0 = none, 1 = full), make sure the sum of all differentials is 1.
	*>
	float engine_torque_ratio;
}

<*
Generic properties for tank tracks
*>
struct VehicleTrackSettings
{
	<*
	Which wheel on the track is connected to the engine
	*>
	uint driven_wheel;
	<*
	Indices of wheels that are inside this track, should include the driven wheel too
	*>
	uint* wheels;
	<*
	Number of wheels in wheels.
	*>
	uint wheels_count;
	<*
	Moment of inertia (kg m^2) of the track and its wheels as seen on the driven wheel
	*>
	float inertia;
	<*
	Damping factor of track and its wheels: dw/dt = -c * w as seen on the driven wheel
	*>
	float angular_damping;
	<*
	How much torque (Nm) the brakes can apply on the driven wheel
	*>
	float max_brake_torque;
	<*
	Ratio between rotation speed of gear box and driven wheel of track
	*>
	float differential_ratio;
}

<*
How gears are shifted

Jolt: JPH::ETransmissionMode
*>
constset TransmissionMode : int
{
	// Automatically shift gear up and down
	AUTO = 0,
	// Manual gear shift (call SetTransmissionInput)
	MANUAL = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}

<*
On which side of the vehicle the track is located (for steering)

Jolt: JPH::ETrackSide
*>
constset TrackSide : int
{
	LEFT = 0,
	RIGHT = 1,
}

<*
Initializes the VehicleConstraintSettings with default values.

C: `JPH_VehicleConstraintSettings_Init`
*>
extern fn void VehicleConstraintSettings.init(VehicleConstraintSettings* self) @cname("JPH_VehicleConstraintSettings_Init");

<*
Constructor / destructor.

Jolt: JPH::VehicleConstraint::VehicleConstraint (constructor)

C: `JPH_VehicleConstraint_Create`
*>
extern fn VehicleConstraint* vehicle_constraint_create(Body* body, VehicleConstraintSettings* settings) @cname("JPH_VehicleConstraint_Create");

<*
Returns this constraint as a physics step listener.

C: `JPH_VehicleConstraint_AsPhysicsStepListener`
*>
extern fn PhysicsStepListener* VehicleConstraint.as_physics_step_listener(VehicleConstraint* self) @cname("JPH_VehicleConstraint_AsPhysicsStepListener");

<*
Defines the maximum pitch/roll angle (rad), can be used to avoid the car from getting upside down. The vehicle up direction will stay within a cone centered around the up axis with half top angle mMaxPitchRollAngle, set to pi to turn off.

Jolt: JPH::VehicleConstraint::SetMaxPitchRollAngle

C: `JPH_VehicleConstraint_SetMaxPitchRollAngle`
*>
extern fn void VehicleConstraint.set_max_pitch_roll_angle(VehicleConstraint* self, float max_pitch_roll_angle) @cname("JPH_VehicleConstraint_SetMaxPitchRollAngle");

<*
Set the interface that tests collision between wheel and ground.

Jolt: JPH::VehicleConstraint::SetVehicleCollisionTester

C: `JPH_VehicleConstraint_SetVehicleCollisionTester`
*>
extern fn void VehicleConstraint.set_vehicle_collision_tester(VehicleConstraint* self, VehicleCollisionTester* tester) @cname("JPH_VehicleConstraint_SetVehicleCollisionTester");

<*
Override gravity for this vehicle. Note that overriding gravity will set the gravity factor of the vehicle body to 0 and apply gravity in the PhysicsStepListener instead.

Jolt: JPH::VehicleConstraint::OverrideGravity

C: `JPH_VehicleConstraint_OverrideGravity`
*>
extern fn void VehicleConstraint.override_gravity(VehicleConstraint* self, Vec3* value) @cname("JPH_VehicleConstraint_OverrideGravity");

<*
Returns true if the vehicle gravity is currently overridden.

C: `JPH_VehicleConstraint_IsGravityOverridden`
*>
extern fn bool VehicleConstraint.is_gravity_overridden(VehicleConstraint* self) @cname("JPH_VehicleConstraint_IsGravityOverridden");

<*
Gravity override value, replaces PhysicsSystem::GetGravity() when mIsGravityOverridden is true.

Jolt: JPH::VehicleConstraint::mGravityOverride (field)

C: `JPH_VehicleConstraint_GetGravityOverride`
*>
extern fn void VehicleConstraint.get_gravity_override(VehicleConstraint* self, Vec3* result) @cname("JPH_VehicleConstraint_GetGravityOverride");

<*
Note that resetting the gravity override will restore the gravity factor of the vehicle body to 1.

Jolt: JPH::VehicleConstraint::ResetGravityOverride

C: `JPH_VehicleConstraint_ResetGravityOverride`
*>
extern fn void VehicleConstraint.reset_gravity_override(VehicleConstraint* self) @cname("JPH_VehicleConstraint_ResetGravityOverride");

<*
Get the local space forward vector of the vehicle.

Jolt: JPH::VehicleConstraint::GetLocalForward

C: `JPH_VehicleConstraint_GetLocalForward`
*>
extern fn void VehicleConstraint.get_local_forward(VehicleConstraint* self, Vec3* result) @cname("JPH_VehicleConstraint_GetLocalForward");

<*
Get the local space up vector of the vehicle.

Jolt: JPH::VehicleConstraint::GetLocalUp

C: `JPH_VehicleConstraint_GetLocalUp`
*>
extern fn void VehicleConstraint.get_local_up(VehicleConstraint* self, Vec3* result) @cname("JPH_VehicleConstraint_GetLocalUp");

<*
Vector indicating the world space up direction (used to limit vehicle pitch/roll), calculated every frame by inverting gravity.

Jolt: JPH::VehicleConstraint::GetWorldUp

C: `JPH_VehicleConstraint_GetWorldUp`
*>
extern fn void VehicleConstraint.get_world_up(VehicleConstraint* self, Vec3* result) @cname("JPH_VehicleConstraint_GetWorldUp");

<*
Access to the vehicle body.

Jolt: JPH::VehicleConstraint::GetVehicleBody

C: `JPH_VehicleConstraint_GetVehicleBody`
*>
extern fn Body* VehicleConstraint.get_vehicle_body(VehicleConstraint* self) @cname("JPH_VehicleConstraint_GetVehicleBody");

<*
Access to the vehicle controller interface (determines acceleration / deceleration).

Jolt: JPH::VehicleConstraint::GetController

C: `JPH_VehicleConstraint_GetController`
*>
extern fn VehicleController* VehicleConstraint.get_controller(VehicleConstraint* self) @cname("JPH_VehicleConstraint_GetController");

<*
Get the state of the wheels.

Jolt: JPH::VehicleConstraint::GetWheels

C: `JPH_VehicleConstraint_GetWheelsCount`
*>
extern fn uint VehicleConstraint.get_wheels_count(VehicleConstraint* self) @cname("JPH_VehicleConstraint_GetWheelsCount");

<*
Get the state of a wheel.

Jolt: JPH::VehicleConstraint::GetWheel

C: `JPH_VehicleConstraint_GetWheel`
*>
extern fn Wheel* VehicleConstraint.get_wheel(VehicleConstraint* self, uint index) @cname("JPH_VehicleConstraint_GetWheel");

<*
Get the basis vectors for the wheel in local space to the vehicle body (note: basis does not rotate when the wheel rotates around its axis)
Param inWheel: Wheel to fetch basis for
Param outForward: Forward vector for the wheel
Param outUp: Up vector for the wheel
Param outRight: Right vector for the wheel.

Jolt: JPH::VehicleConstraint::GetWheelLocalBasis

C: `JPH_VehicleConstraint_GetWheelLocalBasis`
*>
extern fn void VehicleConstraint.get_wheel_local_basis(VehicleConstraint* self, Wheel* wheel, Vec3* out_forward, Vec3* out_up, Vec3* out_right) @cname("JPH_VehicleConstraint_GetWheelLocalBasis");

<*
Get the transform of a wheel in local space to the vehicle body, returns a matrix that transforms a cylinder aligned with the Y axis in body space (not COM space)
Param inWheelIndex: Index of the wheel to fetch
Param inWheelRight: Unit vector that indicates right in model space of the wheel (so if you only have 1 wheel model, you probably want to specify the opposite direction for the left and right wheels)
Param inWheelUp: Unit vector that indicates up in model space of the wheel.

Jolt: JPH::VehicleConstraint::GetWheelLocalTransform

C: `JPH_VehicleConstraint_GetWheelLocalTransform`
*>
extern fn void VehicleConstraint.get_wheel_local_transform(VehicleConstraint* self, uint wheel_index, Vec3* wheel_right, Vec3* wheel_up, Mat4* result) @cname("JPH_VehicleConstraint_GetWheelLocalTransform");

<*
Get the transform of a wheel in world space, returns a matrix that transforms a cylinder aligned with the Y axis in world space
Param inWheelIndex: Index of the wheel to fetch
Param inWheelRight: Unit vector that indicates right in model space of the wheel (so if you only have 1 wheel model, you probably want to specify the opposite direction for the left and right wheels)
Param inWheelUp: Unit vector that indicates up in model space of the wheel.

Jolt: JPH::VehicleConstraint::GetWheelWorldTransform

C: `JPH_VehicleConstraint_GetWheelWorldTransform`
*>
extern fn void VehicleConstraint.get_wheel_world_transform(VehicleConstraint* self, uint wheel_index, Vec3* wheel_right, Vec3* wheel_up, RMat4* result) @cname("JPH_VehicleConstraint_GetWheelWorldTransform");

<*
Base class for wheel settings, each VehicleController can implement a derived class of this.

Jolt: JPH::WheelSettings::WheelSettings (constructor)

C: `JPH_WheelSettings_Create`
*>
extern fn WheelSettings* wheel_settings_create() @cname("JPH_WheelSettings_Create");

<*
Destroys the WheelSettings instance.

Jolt: JPH::WheelSettings::Release

C: `JPH_WheelSettings_Destroy`
*>
extern fn void WheelSettings.destroy(WheelSettings* self) @cname("JPH_WheelSettings_Destroy");

<*
Attachment point of wheel suspension in local space of the body.

Jolt: JPH::WheelSettings::mPosition (field)

C: `JPH_WheelSettings_GetPosition`
*>
extern fn void WheelSettings.get_position(WheelSettings* self, Vec3* result) @cname("JPH_WheelSettings_GetPosition");

<*
Attachment point of wheel suspension in local space of the body.

Jolt: JPH::WheelSettings::mPosition (field)

C: `JPH_WheelSettings_SetPosition`
*>
extern fn void WheelSettings.set_position(WheelSettings* self, Vec3* value) @cname("JPH_WheelSettings_SetPosition");

<*
Where tire forces (suspension and traction) are applied, in local space of the body. A good default is the center of the wheel in its neutral pose. See mEnableSuspensionForcePoint.

Jolt: JPH::WheelSettings::mSuspensionForcePoint (field)

C: `JPH_WheelSettings_GetSuspensionForcePoint`
*>
extern fn void WheelSettings.get_suspension_force_point(WheelSettings* self, Vec3* result) @cname("JPH_WheelSettings_GetSuspensionForcePoint");

<*
Where tire forces (suspension and traction) are applied, in local space of the body. A good default is the center of the wheel in its neutral pose. See mEnableSuspensionForcePoint.

Jolt: JPH::WheelSettings::mSuspensionForcePoint (field)

C: `JPH_WheelSettings_SetSuspensionForcePoint`
*>
extern fn void WheelSettings.set_suspension_force_point(WheelSettings* self, Vec3* value) @cname("JPH_WheelSettings_SetSuspensionForcePoint");

<*
Direction of the suspension in local space of the body, should point down.

Jolt: JPH::WheelSettings::mSuspensionDirection (field)

C: `JPH_WheelSettings_GetSuspensionDirection`
*>
extern fn void WheelSettings.get_suspension_direction(WheelSettings* self, Vec3* result) @cname("JPH_WheelSettings_GetSuspensionDirection");

<*
Direction of the suspension in local space of the body, should point down.

Jolt: JPH::WheelSettings::mSuspensionDirection (field)

C: `JPH_WheelSettings_SetSuspensionDirection`
*>
extern fn void WheelSettings.set_suspension_direction(WheelSettings* self, Vec3* value) @cname("JPH_WheelSettings_SetSuspensionDirection");

<*
Direction of the steering axis in local space of the body, should point up (e.g. for a bike would be -mSuspensionDirection).

Jolt: JPH::WheelSettings::mSteeringAxis (field)

C: `JPH_WheelSettings_GetSteeringAxis`
*>
extern fn void WheelSettings.get_steering_axis(WheelSettings* self, Vec3* result) @cname("JPH_WheelSettings_GetSteeringAxis");

<*
Direction of the steering axis in local space of the body, should point up (e.g. for a bike would be -mSuspensionDirection).

Jolt: JPH::WheelSettings::mSteeringAxis (field)

C: `JPH_WheelSettings_SetSteeringAxis`
*>
extern fn void WheelSettings.set_steering_axis(WheelSettings* self, Vec3* value) @cname("JPH_WheelSettings_SetSteeringAxis");

<*
Up direction when the wheel is in the neutral steering position (usually VehicleConstraintSettings::mUp but can be used to give the wheel camber or for a bike would be -mSuspensionDirection).

Jolt: JPH::WheelSettings::mWheelUp (field)

C: `JPH_WheelSettings_GetWheelUp`
*>
extern fn void WheelSettings.get_wheel_up(WheelSettings* self, Vec3* result) @cname("JPH_WheelSettings_GetWheelUp");

<*
Up direction when the wheel is in the neutral steering position (usually VehicleConstraintSettings::mUp but can be used to give the wheel camber or for a bike would be -mSuspensionDirection).

Jolt: JPH::WheelSettings::mWheelUp (field)

C: `JPH_WheelSettings_SetWheelUp`
*>
extern fn void WheelSettings.set_wheel_up(WheelSettings* self, Vec3* value) @cname("JPH_WheelSettings_SetWheelUp");

<*
Forward direction when the wheel is in the neutral steering position (usually VehicleConstraintSettings::mForward but can be used to give the wheel toe, does not need to be perpendicular to mWheelUp).

Jolt: JPH::WheelSettings::mWheelForward (field)

C: `JPH_WheelSettings_GetWheelForward`
*>
extern fn void WheelSettings.get_wheel_forward(WheelSettings* self, Vec3* result) @cname("JPH_WheelSettings_GetWheelForward");

<*
Forward direction when the wheel is in the neutral steering position (usually VehicleConstraintSettings::mForward but can be used to give the wheel toe, does not need to be perpendicular to mWheelUp).

Jolt: JPH::WheelSettings::mWheelForward (field)

C: `JPH_WheelSettings_SetWheelForward`
*>
extern fn void WheelSettings.set_wheel_forward(WheelSettings* self, Vec3* value) @cname("JPH_WheelSettings_SetWheelForward");

<*
How long the suspension is in max raised position relative to the attachment point (m).

Jolt: JPH::WheelSettings::mSuspensionMinLength (field)

C: `JPH_WheelSettings_GetSuspensionMinLength`
*>
extern fn float WheelSettings.get_suspension_min_length(WheelSettings* self) @cname("JPH_WheelSettings_GetSuspensionMinLength");

<*
How long the suspension is in max raised position relative to the attachment point (m).

Jolt: JPH::WheelSettings::mSuspensionMinLength (field)

C: `JPH_WheelSettings_SetSuspensionMinLength`
*>
extern fn void WheelSettings.set_suspension_min_length(WheelSettings* self, float value) @cname("JPH_WheelSettings_SetSuspensionMinLength");

<*
How long the suspension is in max droop position relative to the attachment point (m).

Jolt: JPH::WheelSettings::mSuspensionMaxLength (field)

C: `JPH_WheelSettings_GetSuspensionMaxLength`
*>
extern fn float WheelSettings.get_suspension_max_length(WheelSettings* self) @cname("JPH_WheelSettings_GetSuspensionMaxLength");

<*
How long the suspension is in max droop position relative to the attachment point (m).

Jolt: JPH::WheelSettings::mSuspensionMaxLength (field)

C: `JPH_WheelSettings_SetSuspensionMaxLength`
*>
extern fn void WheelSettings.set_suspension_max_length(WheelSettings* self, float value) @cname("JPH_WheelSettings_SetSuspensionMaxLength");

<*
The natural length (m) of the suspension spring is defined as mSuspensionMaxLength + mSuspensionPreloadLength. Can be used to preload the suspension as the spring is compressed by mSuspensionPreloadLength when the suspension is in max droop position. Note that this means when the vehicle touches the ground there is a discontinuity so it will also make the vehicle more bouncy as we're updating with discrete time steps.

Jolt: JPH::WheelSettings::mSuspensionPreloadLength (field)

C: `JPH_WheelSettings_GetSuspensionPreloadLength`
*>
extern fn float WheelSettings.get_suspension_preload_length(WheelSettings* self) @cname("JPH_WheelSettings_GetSuspensionPreloadLength");

<*
The natural length (m) of the suspension spring is defined as mSuspensionMaxLength + mSuspensionPreloadLength. Can be used to preload the suspension as the spring is compressed by mSuspensionPreloadLength when the suspension is in max droop position. Note that this means when the vehicle touches the ground there is a discontinuity so it will also make the vehicle more bouncy as we're updating with discrete time steps.

Jolt: JPH::WheelSettings::mSuspensionPreloadLength (field)

C: `JPH_WheelSettings_SetSuspensionPreloadLength`
*>
extern fn void WheelSettings.set_suspension_preload_length(WheelSettings* self, float value) @cname("JPH_WheelSettings_SetSuspensionPreloadLength");

<*
Settings for the suspension spring.

Jolt: JPH::WheelSettings::mSuspensionSpring (field)

C: `JPH_WheelSettings_GetSuspensionSpring`
*>
extern fn void WheelSettings.get_suspension_spring(WheelSettings* self, SpringSettings* result) @cname("JPH_WheelSettings_GetSuspensionSpring");

<*
Settings for the suspension spring.

Jolt: JPH::WheelSettings::mSuspensionSpring (field)

C: `JPH_WheelSettings_SetSuspensionSpring`
*>
extern fn void WheelSettings.set_suspension_spring(WheelSettings* self, SpringSettings* spring_settings) @cname("JPH_WheelSettings_SetSuspensionSpring");

<*
Radius of the wheel (m).

Jolt: JPH::WheelSettings::mRadius (field)

C: `JPH_WheelSettings_GetRadius`
*>
extern fn float WheelSettings.get_radius(WheelSettings* self) @cname("JPH_WheelSettings_GetRadius");

<*
Radius of the wheel (m).

Jolt: JPH::WheelSettings::mRadius (field)

C: `JPH_WheelSettings_SetRadius`
*>
extern fn void WheelSettings.set_radius(WheelSettings* self, float value) @cname("JPH_WheelSettings_SetRadius");

<*
Width of the wheel (m).

Jolt: JPH::WheelSettings::mWidth (field)

C: `JPH_WheelSettings_GetWidth`
*>
extern fn float WheelSettings.get_width(WheelSettings* self) @cname("JPH_WheelSettings_GetWidth");

<*
Width of the wheel (m).

Jolt: JPH::WheelSettings::mWidth (field)

C: `JPH_WheelSettings_SetWidth`
*>
extern fn void WheelSettings.set_width(WheelSettings* self, float value) @cname("JPH_WheelSettings_SetWidth");

<*
Enables mSuspensionForcePoint, if disabled, the forces are applied at the collision contact point. This leads to a more accurate simulation when interacting with dynamic objects but makes the vehicle less stable. When setting this to true, all forces will be applied to a fixed point on the vehicle body.

Jolt: JPH::WheelSettings::mEnableSuspensionForcePoint (field)

C: `JPH_WheelSettings_GetEnableSuspensionForcePoint`
*>
extern fn bool WheelSettings.get_enable_suspension_force_point(WheelSettings* self) @cname("JPH_WheelSettings_GetEnableSuspensionForcePoint");

<*
Enables mSuspensionForcePoint, if disabled, the forces are applied at the collision contact point. This leads to a more accurate simulation when interacting with dynamic objects but makes the vehicle less stable. When setting this to true, all forces will be applied to a fixed point on the vehicle body.

Jolt: JPH::WheelSettings::mEnableSuspensionForcePoint (field)

C: `JPH_WheelSettings_SetEnableSuspensionForcePoint`
*>
extern fn void WheelSettings.set_enable_suspension_force_point(WheelSettings* self, bool value) @cname("JPH_WheelSettings_SetEnableSuspensionForcePoint");

<*
Constructor / destructor.

Jolt: JPH::Wheel::Wheel (constructor)

C: `JPH_Wheel_Create`
*>
extern fn Wheel* wheel_create(WheelSettings* settings) @cname("JPH_Wheel_Create");

<*
Destroys the Wheel instance.

C: `JPH_Wheel_Destroy`
*>
extern fn void Wheel.destroy(Wheel* self) @cname("JPH_Wheel_Destroy");

<*
Get settings for the wheel.

Jolt: JPH::Wheel::GetSettings

C: `JPH_Wheel_GetSettings`
*>
extern fn WheelSettings* Wheel.get_settings(Wheel* self) @cname("JPH_Wheel_GetSettings");

<*
Get the angular velocity (rad/s) for this wheel, note that positive means the wheel is rotating such that the car moves forward.

Jolt: JPH::Wheel::GetAngularVelocity

C: `JPH_Wheel_GetAngularVelocity`
*>
extern fn float Wheel.get_angular_velocity(Wheel* self) @cname("JPH_Wheel_GetAngularVelocity");

<*
Update the angular velocity (rad/s).

Jolt: JPH::Wheel::SetAngularVelocity

C: `JPH_Wheel_SetAngularVelocity`
*>
extern fn void Wheel.set_angular_velocity(Wheel* self, float value) @cname("JPH_Wheel_SetAngularVelocity");

<*
Get the current rotation angle of the wheel in radians [0, 2 pi].

Jolt: JPH::Wheel::GetRotationAngle

C: `JPH_Wheel_GetRotationAngle`
*>
extern fn float Wheel.get_rotation_angle(Wheel* self) @cname("JPH_Wheel_GetRotationAngle");

<*
Set the current rotation angle of the wheel in radians [0, 2 pi].

Jolt: JPH::Wheel::SetRotationAngle

C: `JPH_Wheel_SetRotationAngle`
*>
extern fn void Wheel.set_rotation_angle(Wheel* self, float value) @cname("JPH_Wheel_SetRotationAngle");

<*
Get the current steer angle of the wheel in radians [-pi, pi], positive is to the left.

Jolt: JPH::Wheel::GetSteerAngle

C: `JPH_Wheel_GetSteerAngle`
*>
extern fn float Wheel.get_steer_angle(Wheel* self) @cname("JPH_Wheel_GetSteerAngle");

<*
Set the current steer angle of the wheel in radians [-pi, pi].

Jolt: JPH::Wheel::SetSteerAngle

C: `JPH_Wheel_SetSteerAngle`
*>
extern fn void Wheel.set_steer_angle(Wheel* self, float value) @cname("JPH_Wheel_SetSteerAngle");

<*
Returns true if the wheel is touching an object.

Jolt: JPH::Wheel::HasContact

C: `JPH_Wheel_HasContact`
*>
extern fn bool Wheel.has_contact(Wheel* self) @cname("JPH_Wheel_HasContact");

<*
Returns the body ID of the body that this wheel is touching.

Jolt: JPH::Wheel::GetContactBodyID

C: `JPH_Wheel_GetContactBodyID`
*>
extern fn BodyID Wheel.get_contact_body_id(Wheel* self) @cname("JPH_Wheel_GetContactBodyID");

<*
Returns the sub shape ID where we're contacting the body.

Jolt: JPH::Wheel::GetContactSubShapeID

C: `JPH_Wheel_GetContactSubShapeID`
*>
extern fn SubShapeID Wheel.get_contact_sub_shape_id(Wheel* self) @cname("JPH_Wheel_GetContactSubShapeID");

<*
Returns the current contact position in world space (note by the time you call this the vehicle has moved).

Jolt: JPH::Wheel::GetContactPosition

C: `JPH_Wheel_GetContactPosition`
*>
extern fn void Wheel.get_contact_position(Wheel* self, RVec3* result) @cname("JPH_Wheel_GetContactPosition");

<*
Velocity of the contact point (m / s, not relative to the wheel but in world space).

Jolt: JPH::Wheel::GetContactPointVelocity

C: `JPH_Wheel_GetContactPointVelocity`
*>
extern fn void Wheel.get_contact_point_velocity(Wheel* self, Vec3* result) @cname("JPH_Wheel_GetContactPointVelocity");

<*
Returns the current contact normal in world space (note by the time you call this the vehicle has moved).

Jolt: JPH::Wheel::GetContactNormal

C: `JPH_Wheel_GetContactNormal`
*>
extern fn void Wheel.get_contact_normal(Wheel* self, Vec3* result) @cname("JPH_Wheel_GetContactNormal");

<*
Returns longitudinal direction (direction along the wheel relative to floor) in world space (note by the time you call this the vehicle has moved).

Jolt: JPH::Wheel::GetContactLongitudinal

C: `JPH_Wheel_GetContactLongitudinal`
*>
extern fn void Wheel.get_contact_longitudinal(Wheel* self, Vec3* result) @cname("JPH_Wheel_GetContactLongitudinal");

<*
Returns lateral direction (sideways direction) in world space (note by the time you call this the vehicle has moved).

Jolt: JPH::Wheel::GetContactLateral

C: `JPH_Wheel_GetContactLateral`
*>
extern fn void Wheel.get_contact_lateral(Wheel* self, Vec3* result) @cname("JPH_Wheel_GetContactLateral");

<*
Get the length of the suspension for a wheel (m) relative to the suspension attachment point (hard point).

Jolt: JPH::Wheel::GetSuspensionLength

C: `JPH_Wheel_GetSuspensionLength`
*>
extern fn float Wheel.get_suspension_length(Wheel* self) @cname("JPH_Wheel_GetSuspensionLength");

<*
Get the total impulse (N s) that was applied by the suspension.

Jolt: JPH::Wheel::GetSuspensionLambda

C: `JPH_Wheel_GetSuspensionLambda`
*>
extern fn float Wheel.get_suspension_lambda(Wheel* self) @cname("JPH_Wheel_GetSuspensionLambda");

<*
Get total impulse (N s) applied along the forward direction of the wheel.

Jolt: JPH::Wheel::GetLongitudinalLambda

C: `JPH_Wheel_GetLongitudinalLambda`
*>
extern fn float Wheel.get_longitudinal_lambda(Wheel* self) @cname("JPH_Wheel_GetLongitudinalLambda");

<*
Get total impulse (N s) applied along the sideways direction of the wheel.

Jolt: JPH::Wheel::GetLateralLambda

C: `JPH_Wheel_GetLateralLambda`
*>
extern fn float Wheel.get_lateral_lambda(Wheel* self) @cname("JPH_Wheel_GetLateralLambda");

<*
Check if the suspension hit its upper limit.

Jolt: JPH::Wheel::HasHitHardPoint

C: `JPH_Wheel_HasHitHardPoint`
*>
extern fn bool Wheel.has_hit_hard_point(Wheel* self) @cname("JPH_Wheel_HasHitHardPoint");

<*
Initializes the VehicleAntiRollBar with default values.

C: `JPH_VehicleAntiRollBar_Init`
*>
extern fn void VehicleAntiRollBar.init(VehicleAntiRollBar* self) @cname("JPH_VehicleAntiRollBar_Init");

<*
Initializes the VehicleEngineSettings with default values.

C: `JPH_VehicleEngineSettings_Init`
*>
extern fn void VehicleEngineSettings.init(VehicleEngineSettings* self) @cname("JPH_VehicleEngineSettings_Init");

<*
Clamp the RPM between min and max RPM.

Jolt: JPH::VehicleEngine::ClampRPM

C: `JPH_VehicleEngine_ClampRPM`
*>
extern fn void VehicleEngine.clamp_rpm(VehicleEngine* self) @cname("JPH_VehicleEngine_ClampRPM");

<*
Current rotation speed of engine in rounds per minute.

Jolt: JPH::VehicleEngine::GetCurrentRPM

C: `JPH_VehicleEngine_GetCurrentRPM`
*>
extern fn float VehicleEngine.get_current_rpm(VehicleEngine* self) @cname("JPH_VehicleEngine_GetCurrentRPM");

<*
Update rotation speed of engine in rounds per minute.

Jolt: JPH::VehicleEngine::SetCurrentRPM

C: `JPH_VehicleEngine_SetCurrentRPM`
*>
extern fn void VehicleEngine.set_current_rpm(VehicleEngine* self, float rpm) @cname("JPH_VehicleEngine_SetCurrentRPM");

<*
Get current angular velocity of the engine in radians / second.

Jolt: JPH::VehicleEngine::GetAngularVelocity

C: `JPH_VehicleEngine_GetAngularVelocity`
*>
extern fn float VehicleEngine.get_angular_velocity(VehicleEngine* self) @cname("JPH_VehicleEngine_GetAngularVelocity");

<*
Get the amount of torque (N m) that the engine can supply
Param inAcceleration: How much the gas pedal is pressed [0, 1].

Jolt: JPH::VehicleEngine::GetTorque

C: `JPH_VehicleEngine_GetTorque`
*>
extern fn float VehicleEngine.get_torque(VehicleEngine* self, float acceleration) @cname("JPH_VehicleEngine_GetTorque");

<*
Apply a torque to the engine rotation speed
Param inTorque: Torque in N m
Param inDeltaTime: Delta time in seconds.

Jolt: JPH::VehicleEngine::ApplyTorque

C: `JPH_VehicleEngine_ApplyTorque`
*>
extern fn void VehicleEngine.apply_torque(VehicleEngine* self, float torque, float delta_time) @cname("JPH_VehicleEngine_ApplyTorque");

<*
Update the engine RPM for damping
Param inDeltaTime: Delta time in seconds.

Jolt: JPH::VehicleEngine::ApplyDamping

C: `JPH_VehicleEngine_ApplyDamping`
*>
extern fn void VehicleEngine.apply_damping(VehicleEngine* self, float delta_time) @cname("JPH_VehicleEngine_ApplyDamping");

<*
If the engine is idle we allow the vehicle to sleep.

Jolt: JPH::VehicleEngine::AllowSleep

C: `JPH_VehicleEngine_AllowSleep`
*>
extern fn bool VehicleEngine.allow_sleep(VehicleEngine* self) @cname("JPH_VehicleEngine_AllowSleep");

<*
Initializes the VehicleDifferentialSettings with default values.

C: `JPH_VehicleDifferentialSettings_Init`
*>
extern fn void VehicleDifferentialSettings.init(VehicleDifferentialSettings* self) @cname("JPH_VehicleDifferentialSettings_Init");

<*
Configuration for the transmission of a vehicle (gear box).

C: `JPH_VehicleTransmissionSettings_Create`
*>
extern fn VehicleTransmissionSettings* vehicle_transmission_settings_create() @cname("JPH_VehicleTransmissionSettings_Create");

<*
Destroys the VehicleTransmissionSettings instance.

C: `JPH_VehicleTransmissionSettings_Destroy`
*>
extern fn void VehicleTransmissionSettings.destroy(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_Destroy");

<*
How to switch gears.

Jolt: JPH::VehicleTransmissionSettings::mMode (field)

C: `JPH_VehicleTransmissionSettings_GetMode`
*>
extern fn TransmissionMode VehicleTransmissionSettings.get_mode(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetMode");

<*
How to switch gears.

Jolt: JPH::VehicleTransmissionSettings::mMode (field)

C: `JPH_VehicleTransmissionSettings_SetMode`
*>
extern fn void VehicleTransmissionSettings.set_mode(VehicleTransmissionSettings* self, TransmissionMode value) @cname("JPH_VehicleTransmissionSettings_SetMode");

<*
Gets the gear ratio count.

C: `JPH_VehicleTransmissionSettings_GetGearRatioCount`
*>
extern fn uint VehicleTransmissionSettings.get_gear_ratio_count(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetGearRatioCount");

<*
Gets the gear ratio.

C: `JPH_VehicleTransmissionSettings_GetGearRatio`
*>
extern fn float VehicleTransmissionSettings.get_gear_ratio(VehicleTransmissionSettings* self, uint index) @cname("JPH_VehicleTransmissionSettings_GetGearRatio");

<*
Sets the gear ratio.

C: `JPH_VehicleTransmissionSettings_SetGearRatio`
*>
extern fn void VehicleTransmissionSettings.set_gear_ratio(VehicleTransmissionSettings* self, uint index, float value) @cname("JPH_VehicleTransmissionSettings_SetGearRatio");

<*
Ratio in rotation rate between engine and gear box, first element is 1st gear, 2nd element 2nd gear etc.

Jolt: JPH::VehicleTransmissionSettings::mGearRatios (field)

C: `JPH_VehicleTransmissionSettings_GetGearRatios`
*>
extern fn float* VehicleTransmissionSettings.get_gear_ratios(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetGearRatios");

<*
Ratio in rotation rate between engine and gear box, first element is 1st gear, 2nd element 2nd gear etc.

Jolt: JPH::VehicleTransmissionSettings::mGearRatios (field)

C: `JPH_VehicleTransmissionSettings_SetGearRatios`
*>
extern fn void VehicleTransmissionSettings.set_gear_ratios(VehicleTransmissionSettings* self, float* values, uint count) @cname("JPH_VehicleTransmissionSettings_SetGearRatios");

<*
Gets the reverse gear ratio count.

C: `JPH_VehicleTransmissionSettings_GetReverseGearRatioCount`
*>
extern fn uint VehicleTransmissionSettings.get_reverse_gear_ratio_count(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetReverseGearRatioCount");

<*
Gets the reverse gear ratio.

C: `JPH_VehicleTransmissionSettings_GetReverseGearRatio`
*>
extern fn float VehicleTransmissionSettings.get_reverse_gear_ratio(VehicleTransmissionSettings* self, uint index) @cname("JPH_VehicleTransmissionSettings_GetReverseGearRatio");

<*
Sets the reverse gear ratio.

C: `JPH_VehicleTransmissionSettings_SetReverseGearRatio`
*>
extern fn void VehicleTransmissionSettings.set_reverse_gear_ratio(VehicleTransmissionSettings* self, uint index, float value) @cname("JPH_VehicleTransmissionSettings_SetReverseGearRatio");

<*
Ratio in rotation rate between engine and gear box when driving in reverse.

Jolt: JPH::VehicleTransmissionSettings::mReverseGearRatios (field)

C: `JPH_VehicleTransmissionSettings_GetReverseGearRatios`
*>
extern fn float* VehicleTransmissionSettings.get_reverse_gear_ratios(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetReverseGearRatios");

<*
Ratio in rotation rate between engine and gear box when driving in reverse.

Jolt: JPH::VehicleTransmissionSettings::mReverseGearRatios (field)

C: `JPH_VehicleTransmissionSettings_SetReverseGearRatios`
*>
extern fn void VehicleTransmissionSettings.set_reverse_gear_ratios(VehicleTransmissionSettings* self, float* values, uint count) @cname("JPH_VehicleTransmissionSettings_SetReverseGearRatios");

<*
How long it takes to switch gears (s), only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mSwitchTime (field)

C: `JPH_VehicleTransmissionSettings_GetSwitchTime`
*>
extern fn float VehicleTransmissionSettings.get_switch_time(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetSwitchTime");

<*
How long it takes to switch gears (s), only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mSwitchTime (field)

C: `JPH_VehicleTransmissionSettings_SetSwitchTime`
*>
extern fn void VehicleTransmissionSettings.set_switch_time(VehicleTransmissionSettings* self, float value) @cname("JPH_VehicleTransmissionSettings_SetSwitchTime");

<*
How long it takes to release the clutch (go to full friction), only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mClutchReleaseTime (field)

C: `JPH_VehicleTransmissionSettings_GetClutchReleaseTime`
*>
extern fn float VehicleTransmissionSettings.get_clutch_release_time(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetClutchReleaseTime");

<*
How long it takes to release the clutch (go to full friction), only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mClutchReleaseTime (field)

C: `JPH_VehicleTransmissionSettings_SetClutchReleaseTime`
*>
extern fn void VehicleTransmissionSettings.set_clutch_release_time(VehicleTransmissionSettings* self, float value) @cname("JPH_VehicleTransmissionSettings_SetClutchReleaseTime");

<*
How long to wait after releasing the clutch before another switch is attempted (s), only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mSwitchLatency (field)

C: `JPH_VehicleTransmissionSettings_GetSwitchLatency`
*>
extern fn float VehicleTransmissionSettings.get_switch_latency(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetSwitchLatency");

<*
How long to wait after releasing the clutch before another switch is attempted (s), only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mSwitchLatency (field)

C: `JPH_VehicleTransmissionSettings_SetSwitchLatency`
*>
extern fn void VehicleTransmissionSettings.set_switch_latency(VehicleTransmissionSettings* self, float value) @cname("JPH_VehicleTransmissionSettings_SetSwitchLatency");

<*
If RPM of engine is bigger then this we will shift a gear up, only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mShiftUpRPM (field)

C: `JPH_VehicleTransmissionSettings_GetShiftUpRPM`
*>
extern fn float VehicleTransmissionSettings.get_shift_up_rpm(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetShiftUpRPM");

<*
If RPM of engine is bigger then this we will shift a gear up, only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mShiftUpRPM (field)

C: `JPH_VehicleTransmissionSettings_SetShiftUpRPM`
*>
extern fn void VehicleTransmissionSettings.set_shift_up_rpm(VehicleTransmissionSettings* self, float value) @cname("JPH_VehicleTransmissionSettings_SetShiftUpRPM");

<*
If RPM of engine is smaller then this we will shift a gear down, only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mShiftDownRPM (field)

C: `JPH_VehicleTransmissionSettings_GetShiftDownRPM`
*>
extern fn float VehicleTransmissionSettings.get_shift_down_rpm(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetShiftDownRPM");

<*
If RPM of engine is smaller then this we will shift a gear down, only used in auto mode.

Jolt: JPH::VehicleTransmissionSettings::mShiftDownRPM (field)

C: `JPH_VehicleTransmissionSettings_SetShiftDownRPM`
*>
extern fn void VehicleTransmissionSettings.set_shift_down_rpm(VehicleTransmissionSettings* self, float value) @cname("JPH_VehicleTransmissionSettings_SetShiftDownRPM");

<*
Strength of the clutch when fully engaged. Total torque a clutch applies is Torque = ClutchStrength * (Velocity Engine - Avg Velocity Wheels At Clutch) (units: k m^2 s^-1).

Jolt: JPH::VehicleTransmissionSettings::mClutchStrength (field)

C: `JPH_VehicleTransmissionSettings_GetClutchStrength`
*>
extern fn float VehicleTransmissionSettings.get_clutch_strength(VehicleTransmissionSettings* self) @cname("JPH_VehicleTransmissionSettings_GetClutchStrength");

<*
Strength of the clutch when fully engaged. Total torque a clutch applies is Torque = ClutchStrength * (Velocity Engine - Avg Velocity Wheels At Clutch) (units: k m^2 s^-1).

Jolt: JPH::VehicleTransmissionSettings::mClutchStrength (field)

C: `JPH_VehicleTransmissionSettings_SetClutchStrength`
*>
extern fn void VehicleTransmissionSettings.set_clutch_strength(VehicleTransmissionSettings* self, float value) @cname("JPH_VehicleTransmissionSettings_SetClutchStrength");

<*
Sets the transmission mode.

C: `JPH_VehicleTransmission_SetMode`
*>
extern fn void VehicleTransmission.set_mode(VehicleTransmission* self, TransmissionMode mode) @cname("JPH_VehicleTransmission_SetMode");

<*
Set input from driver regarding the transmission (only relevant when transmission is set to manual mode)
Param inCurrentGear: Current gear, -1 = reverse, 0 = neutral, 1 = 1st gear etc.
Param inClutchFriction: Value between 0 and 1 indicating how much friction the clutch gives (0 = no friction, 1 = full friction).

Jolt: JPH::VehicleTransmission::Set

C: `JPH_VehicleTransmission_Set`
*>
extern fn void VehicleTransmission.set(VehicleTransmission* self, int current_gear, float clutch_friction) @cname("JPH_VehicleTransmission_Set");

<*
Update the current gear and clutch friction if the transmission is in auto mode
Param inDeltaTime: Time step delta time in s
Param inCurrentRPM: Current RPM for engine
Param inForwardInput: Hint if the user wants to drive forward (> 0) or backwards (< 0)
Param inCanShiftUp: Indicates if we want to allow the transmission to shift up (e.g. pass false if wheels are slipping).

Jolt: JPH::VehicleTransmission::Update

C: `JPH_VehicleTransmission_Update`
*>
extern fn void VehicleTransmission.update(VehicleTransmission* self, float delta_time, float current_rpm, float forward_input, bool can_shift_up) @cname("JPH_VehicleTransmission_Update");

<*
Current gear, -1 = reverse, 0 = neutral, 1 = 1st gear etc.

Jolt: JPH::VehicleTransmission::GetCurrentGear

C: `JPH_VehicleTransmission_GetCurrentGear`
*>
extern fn int VehicleTransmission.get_current_gear(VehicleTransmission* self) @cname("JPH_VehicleTransmission_GetCurrentGear");

<*
Value between 0 and 1 indicating how much friction the clutch gives (0 = no friction, 1 = full friction).

Jolt: JPH::VehicleTransmission::GetClutchFriction

C: `JPH_VehicleTransmission_GetClutchFriction`
*>
extern fn float VehicleTransmission.get_clutch_friction(VehicleTransmission* self) @cname("JPH_VehicleTransmission_GetClutchFriction");

<*
If the auto box is currently switching gears.

Jolt: JPH::VehicleTransmission::IsSwitchingGear

C: `JPH_VehicleTransmission_IsSwitchingGear`
*>
extern fn bool VehicleTransmission.is_switching_gear(VehicleTransmission* self) @cname("JPH_VehicleTransmission_IsSwitchingGear");

<*
Return the transmission ratio based on the current gear (ratio between engine and differential).

Jolt: JPH::VehicleTransmission::GetCurrentRatio

C: `JPH_VehicleTransmission_GetCurrentRatio`
*>
extern fn float VehicleTransmission.get_current_ratio(VehicleTransmission* self) @cname("JPH_VehicleTransmission_GetCurrentRatio");

<*
Only allow sleeping when the transmission is idle.

Jolt: JPH::VehicleTransmission::AllowSleep

C: `JPH_VehicleTransmission_AllowSleep`
*>
extern fn bool VehicleTransmission.allow_sleep(VehicleTransmission* self) @cname("JPH_VehicleTransmission_AllowSleep");

<*
Destroys the VehicleCollisionTester instance.

C: `JPH_VehicleCollisionTester_Destroy`
*>
extern fn void VehicleCollisionTester.destroy(VehicleCollisionTester* self) @cname("JPH_VehicleCollisionTester_Destroy");

<*
The object layer the wheel belongs to. This is used to determine which objects the wheel can collide with. Works as BodyCreationSettings::mObjectLayer.
Used only when the ObjectLayerFilter is not overridden.

Jolt: JPH::VehicleCollisionTester::GetObjectLayer

C: `JPH_VehicleCollisionTester_GetObjectLayer`
*>
extern fn ObjectLayer VehicleCollisionTester.get_object_layer(VehicleCollisionTester* self) @cname("JPH_VehicleCollisionTester_GetObjectLayer");

<*
Sets the object layer.

Jolt: JPH::VehicleCollisionTester::SetObjectLayer

C: `JPH_VehicleCollisionTester_SetObjectLayer`
*>
extern fn void VehicleCollisionTester.set_object_layer(VehicleCollisionTester* self, ObjectLayer value) @cname("JPH_VehicleCollisionTester_SetObjectLayer");

<*
Constructor
Param inObjectLayer: The object layer the wheel belongs to. This is used to determine which objects the wheel can collide with. Works as BodyCreationSettings::mObjectLayer.
Param inUp: World space up vector, used to avoid colliding with vertical walls.
Param inMaxSlopeAngle: Max angle (rad) that is considered for colliding wheels. This is to avoid colliding with vertical walls.

Jolt: JPH::VehicleCollisionTesterRay::VehicleCollisionTesterRay (constructor)

C: `JPH_VehicleCollisionTesterRay_Create`
*>
extern fn VehicleCollisionTesterRay* vehicle_collision_tester_ray_create(ObjectLayer layer, Vec3* up, float max_slope_angle) @cname("JPH_VehicleCollisionTesterRay_Create");

<*
Constructor
Param inObjectLayer: The object layer the wheel belongs to. This is used to determine which objects the wheel can collide with. Works as BodyCreationSettings::mObjectLayer.
Param inUp: World space up vector, used to avoid colliding with vertical walls.
Param inRadius: Radius of sphere
Param inMaxSlopeAngle: Max angle (rad) that is considered for colliding wheels. This is to avoid colliding with vertical walls.

Jolt: JPH::VehicleCollisionTesterCastSphere::VehicleCollisionTesterCastSphere (constructor)

C: `JPH_VehicleCollisionTesterCastSphere_Create`
*>
extern fn VehicleCollisionTesterCastSphere* vehicle_collision_tester_cast_sphere_create(ObjectLayer layer, float radius, Vec3* up, float max_slope_angle) @cname("JPH_VehicleCollisionTesterCastSphere_Create");

<*
Constructor
Param inObjectLayer: The object layer the wheel belongs to. This is used to determine which objects the wheel can collide with. Works as BodyCreationSettings::mObjectLayer.
Param inConvexRadiusFraction: Fraction of half the wheel width (or wheel radius if it is smaller) that is used as the convex radius.

Jolt: JPH::VehicleCollisionTesterCastCylinder::VehicleCollisionTesterCastCylinder (constructor)

C: `JPH_VehicleCollisionTesterCastCylinder_Create`
*>
extern fn VehicleCollisionTesterCastCylinder* vehicle_collision_tester_cast_cylinder_create(ObjectLayer layer, float convex_radius_fraction) @cname("JPH_VehicleCollisionTesterCastCylinder_Create");

<*
Destroys the VehicleControllerSettings instance.

Jolt: JPH::VehicleControllerSettings::Release

C: `JPH_VehicleControllerSettings_Destroy`
*>
extern fn void VehicleControllerSettings.destroy(VehicleControllerSettings* self) @cname("JPH_VehicleControllerSettings_Destroy");

<*
Access the vehicle constraint that this controller is part of.

Jolt: JPH::VehicleController::GetConstraint

C: `JPH_VehicleController_GetConstraint`
*>
extern fn VehicleConstraint* VehicleController.get_constraint(VehicleController* self) @cname("JPH_VehicleController_GetConstraint");

<*
Constructor.

Jolt: JPH::WheelSettingsWV::WheelSettingsWV (constructor)

C: `JPH_WheelSettingsWV_Create`
*>
extern fn WheelSettingsWV* wheel_settings_wv_create() @cname("JPH_WheelSettingsWV_Create");

<*
Moment of inertia (kg m^2), for a cylinder this would be 0.5 * M * R^2 which is 0.9 for a wheel with a mass of 20 kg and radius 0.3 m.

Jolt: JPH::WheelSettingsWV::mInertia (field)

C: `JPH_WheelSettingsWV_GetInertia`
*>
extern fn float WheelSettingsWV.get_inertia(WheelSettingsWV* self) @cname("JPH_WheelSettingsWV_GetInertia");

<*
Moment of inertia (kg m^2), for a cylinder this would be 0.5 * M * R^2 which is 0.9 for a wheel with a mass of 20 kg and radius 0.3 m.

Jolt: JPH::WheelSettingsWV::mInertia (field)

C: `JPH_WheelSettingsWV_SetInertia`
*>
extern fn void WheelSettingsWV.set_inertia(WheelSettingsWV* self, float value) @cname("JPH_WheelSettingsWV_SetInertia");

<*
Angular damping factor of the wheel: dw/dt = -c * w. Value should be zero or positive and is usually close to 0.

Jolt: JPH::WheelSettingsWV::mAngularDamping (field)

C: `JPH_WheelSettingsWV_GetAngularDamping`
*>
extern fn float WheelSettingsWV.get_angular_damping(WheelSettingsWV* self) @cname("JPH_WheelSettingsWV_GetAngularDamping");

<*
Angular damping factor of the wheel: dw/dt = -c * w. Value should be zero or positive and is usually close to 0.

Jolt: JPH::WheelSettingsWV::mAngularDamping (field)

C: `JPH_WheelSettingsWV_SetAngularDamping`
*>
extern fn void WheelSettingsWV.set_angular_damping(WheelSettingsWV* self, float value) @cname("JPH_WheelSettingsWV_SetAngularDamping");

<*
How much this wheel can steer (radians).

Jolt: JPH::WheelSettingsWV::mMaxSteerAngle (field)

C: `JPH_WheelSettingsWV_GetMaxSteerAngle`
*>
extern fn float WheelSettingsWV.get_max_steer_angle(WheelSettingsWV* self) @cname("JPH_WheelSettingsWV_GetMaxSteerAngle");

<*
How much this wheel can steer (radians).

Jolt: JPH::WheelSettingsWV::mMaxSteerAngle (field)

C: `JPH_WheelSettingsWV_SetMaxSteerAngle`
*>
extern fn void WheelSettingsWV.set_max_steer_angle(WheelSettingsWV* self, float value) @cname("JPH_WheelSettingsWV_SetMaxSteerAngle");

<*
On the Y-axis: friction in the forward direction of the tire. Friction is normally between 0 (no friction) and 1 (full friction) although friction can be a little bit higher than 1 because of the profile of a tire. On the X-axis: the slip ratio (fraction) defined as (omega_wheel * r_wheel - v_longitudinal) / |v_longitudinal|. You can see slip ratio as the amount the wheel is spinning relative to the floor: 0 means the wheel has full traction and is rolling perfectly in sync with the ground, 1 is for example when the wheel is locked and sliding over the ground.

Jolt: JPH::WheelSettingsWV::mLongitudinalFriction (field)

C: `JPH_WheelSettingsWV_GetLongitudinalFriction`
*>
extern fn LinearCurve* WheelSettingsWV.get_longitudinal_friction(WheelSettingsWV* self) @cname("JPH_WheelSettingsWV_GetLongitudinalFriction");

<*
On the Y-axis: friction in the forward direction of the tire. Friction is normally between 0 (no friction) and 1 (full friction) although friction can be a little bit higher than 1 because of the profile of a tire. On the X-axis: the slip ratio (fraction) defined as (omega_wheel * r_wheel - v_longitudinal) / |v_longitudinal|. You can see slip ratio as the amount the wheel is spinning relative to the floor: 0 means the wheel has full traction and is rolling perfectly in sync with the ground, 1 is for example when the wheel is locked and sliding over the ground.

Jolt: JPH::WheelSettingsWV::mLongitudinalFriction (field)

C: `JPH_WheelSettingsWV_SetLongitudinalFriction`
*>
extern fn void WheelSettingsWV.set_longitudinal_friction(WheelSettingsWV* self, LinearCurve* value) @cname("JPH_WheelSettingsWV_SetLongitudinalFriction");

<*
On the Y-axis: friction in the sideways direction of the tire. Friction is normally between 0 (no friction) and 1 (full friction) although friction can be a little bit higher than 1 because of the profile of a tire. On the X-axis: the slip angle (degrees) defined as angle between relative contact velocity and tire direction.

Jolt: JPH::WheelSettingsWV::mLateralFriction (field)

C: `JPH_WheelSettingsWV_GetLateralFriction`
*>
extern fn LinearCurve* WheelSettingsWV.get_lateral_friction(WheelSettingsWV* self) @cname("JPH_WheelSettingsWV_GetLateralFriction");

<*
On the Y-axis: friction in the sideways direction of the tire. Friction is normally between 0 (no friction) and 1 (full friction) although friction can be a little bit higher than 1 because of the profile of a tire. On the X-axis: the slip angle (degrees) defined as angle between relative contact velocity and tire direction.

Jolt: JPH::WheelSettingsWV::mLateralFriction (field)

C: `JPH_WheelSettingsWV_SetLateralFriction`
*>
extern fn void WheelSettingsWV.set_lateral_friction(WheelSettingsWV* self, LinearCurve* value) @cname("JPH_WheelSettingsWV_SetLateralFriction");

<*
How much torque (Nm) the brakes can apply to this wheel.

Jolt: JPH::WheelSettingsWV::mMaxBrakeTorque (field)

C: `JPH_WheelSettingsWV_GetMaxBrakeTorque`
*>
extern fn float WheelSettingsWV.get_max_brake_torque(WheelSettingsWV* self) @cname("JPH_WheelSettingsWV_GetMaxBrakeTorque");

<*
How much torque (Nm) the brakes can apply to this wheel.

Jolt: JPH::WheelSettingsWV::mMaxBrakeTorque (field)

C: `JPH_WheelSettingsWV_SetMaxBrakeTorque`
*>
extern fn void WheelSettingsWV.set_max_brake_torque(WheelSettingsWV* self, float value) @cname("JPH_WheelSettingsWV_SetMaxBrakeTorque");

<*
How much torque (Nm) the hand brake can apply to this wheel (usually only applied to the rear wheels).

Jolt: JPH::WheelSettingsWV::mMaxHandBrakeTorque (field)

C: `JPH_WheelSettingsWV_GetMaxHandBrakeTorque`
*>
extern fn float WheelSettingsWV.get_max_hand_brake_torque(WheelSettingsWV* self) @cname("JPH_WheelSettingsWV_GetMaxHandBrakeTorque");

<*
How much torque (Nm) the hand brake can apply to this wheel (usually only applied to the rear wheels).

Jolt: JPH::WheelSettingsWV::mMaxHandBrakeTorque (field)

C: `JPH_WheelSettingsWV_SetMaxHandBrakeTorque`
*>
extern fn void WheelSettingsWV.set_max_hand_brake_torque(WheelSettingsWV* self, float value) @cname("JPH_WheelSettingsWV_SetMaxHandBrakeTorque");

<*
Constructor.

Jolt: JPH::WheelWV::WheelWV (constructor)

C: `JPH_WheelWV_Create`
*>
extern fn WheelWV* wheel_wv_create(WheelSettingsWV* settings) @cname("JPH_WheelWV_Create");

<*
Override GetSettings and cast to the correct class.

Jolt: JPH::WheelWV::GetSettings

C: `JPH_WheelWV_GetSettings`
*>
extern fn WheelSettingsWV* WheelWV.get_settings(WheelWV* self) @cname("JPH_WheelWV_GetSettings");

<*
Apply a torque (N m) to the wheel for a particular delta time.

Jolt: JPH::WheelWV::ApplyTorque

C: `JPH_WheelWV_ApplyTorque`
*>
extern fn void WheelWV.apply_torque(WheelWV* self, float torque, float delta_time) @cname("JPH_WheelWV_ApplyTorque");

<*
Settings of a vehicle with regular wheels
The properties in this controller are largely based on "Car Physics for Games" by Marco Monster.
See: https://www.asawicki.info/Mirror/Car%20Physics%20for%20Games/Car%20Physics%20for%20Games.html.

C: `JPH_WheeledVehicleControllerSettings_Create`
*>
extern fn WheeledVehicleControllerSettings* wheeled_vehicle_controller_settings_create() @cname("JPH_WheeledVehicleControllerSettings_Create");

<*
The properties of the engine.

Jolt: JPH::WheeledVehicleControllerSettings::mEngine (field)

C: `JPH_WheeledVehicleControllerSettings_GetEngine`
*>
extern fn void WheeledVehicleControllerSettings.get_engine(WheeledVehicleControllerSettings* self, VehicleEngineSettings* result) @cname("JPH_WheeledVehicleControllerSettings_GetEngine");

<*
The properties of the engine.

Jolt: JPH::WheeledVehicleControllerSettings::mEngine (field)

C: `JPH_WheeledVehicleControllerSettings_SetEngine`
*>
extern fn void WheeledVehicleControllerSettings.set_engine(WheeledVehicleControllerSettings* self, VehicleEngineSettings* value) @cname("JPH_WheeledVehicleControllerSettings_SetEngine");

<*
The properties of the transmission (aka gear box).

Jolt: JPH::WheeledVehicleControllerSettings::mTransmission (field)

C: `JPH_WheeledVehicleControllerSettings_GetTransmission`
*>
extern fn VehicleTransmissionSettings* WheeledVehicleControllerSettings.get_transmission(WheeledVehicleControllerSettings* self) @cname("JPH_WheeledVehicleControllerSettings_GetTransmission");

<*
The properties of the transmission (aka gear box).

Jolt: JPH::WheeledVehicleControllerSettings::mTransmission (field)

C: `JPH_WheeledVehicleControllerSettings_SetTransmission`
*>
extern fn void WheeledVehicleControllerSettings.set_transmission(WheeledVehicleControllerSettings* self, VehicleTransmissionSettings* value) @cname("JPH_WheeledVehicleControllerSettings_SetTransmission");

<*
Gets the differentials count.

C: `JPH_WheeledVehicleControllerSettings_GetDifferentialsCount`
*>
extern fn uint WheeledVehicleControllerSettings.get_differentials_count(WheeledVehicleControllerSettings* self) @cname("JPH_WheeledVehicleControllerSettings_GetDifferentialsCount");

<*
Sets the differentials count.

C: `JPH_WheeledVehicleControllerSettings_SetDifferentialsCount`
*>
extern fn void WheeledVehicleControllerSettings.set_differentials_count(WheeledVehicleControllerSettings* self, uint count) @cname("JPH_WheeledVehicleControllerSettings_SetDifferentialsCount");

<*
Gets the differential.

C: `JPH_WheeledVehicleControllerSettings_GetDifferential`
*>
extern fn void WheeledVehicleControllerSettings.get_differential(WheeledVehicleControllerSettings* self, uint index, VehicleDifferentialSettings* result) @cname("JPH_WheeledVehicleControllerSettings_GetDifferential");

<*
Sets the differential.

C: `JPH_WheeledVehicleControllerSettings_SetDifferential`
*>
extern fn void WheeledVehicleControllerSettings.set_differential(WheeledVehicleControllerSettings* self, uint index, VehicleDifferentialSettings* value) @cname("JPH_WheeledVehicleControllerSettings_SetDifferential");

<*
List of differentials and their properties.

Jolt: JPH::WheeledVehicleControllerSettings::mDifferentials (field)

C: `JPH_WheeledVehicleControllerSettings_SetDifferentials`
*>
extern fn void WheeledVehicleControllerSettings.set_differentials(WheeledVehicleControllerSettings* self, VehicleDifferentialSettings* values, uint count) @cname("JPH_WheeledVehicleControllerSettings_SetDifferentials");

<*
Adds a differential to the controller settings.

C: `JPH_WheeledVehicleControllerSettings_AddDifferential`
*>
extern fn void WheeledVehicleControllerSettings.add_differential(WheeledVehicleControllerSettings* self, int left_wheel, int right_wheel) @cname("JPH_WheeledVehicleControllerSettings_AddDifferential");

<*
Ratio max / min average wheel speed of each differential (measured at the clutch). When the ratio is exceeded all torque gets distributed to the differential with the minimal average velocity. This allows implementing a limited slip differential between differentials. Set to FLT_MAX for an open differential. Value should be > 1.

Jolt: JPH::WheeledVehicleControllerSettings::mDifferentialLimitedSlipRatio (field)

C: `JPH_WheeledVehicleControllerSettings_GetDifferentialLimitedSlipRatio`
*>
extern fn float WheeledVehicleControllerSettings.get_differential_limited_slip_ratio(WheeledVehicleControllerSettings* self) @cname("JPH_WheeledVehicleControllerSettings_GetDifferentialLimitedSlipRatio");

<*
Ratio max / min average wheel speed of each differential (measured at the clutch). When the ratio is exceeded all torque gets distributed to the differential with the minimal average velocity. This allows implementing a limited slip differential between differentials. Set to FLT_MAX for an open differential. Value should be > 1.

Jolt: JPH::WheeledVehicleControllerSettings::mDifferentialLimitedSlipRatio (field)

C: `JPH_WheeledVehicleControllerSettings_SetDifferentialLimitedSlipRatio`
*>
extern fn void WheeledVehicleControllerSettings.set_differential_limited_slip_ratio(WheeledVehicleControllerSettings* self, float value) @cname("JPH_WheeledVehicleControllerSettings_SetDifferentialLimitedSlipRatio");

<*
Set input from driver
Param inForward: Value between -1 and 1 for auto transmission and value between 0 and 1 indicating desired driving direction and amount the gas pedal is pressed
Param inRight: Value between -1 and 1 indicating desired steering angle (1 = right)
Param inBrake: Value between 0 and 1 indicating how strong the brake pedal is pressed
Param inHandBrake: Value between 0 and 1 indicating how strong the hand brake is pulled.

Jolt: JPH::WheeledVehicleController::SetDriverInput

C: `JPH_WheeledVehicleController_SetDriverInput`
*>
extern fn void WheeledVehicleController.set_driver_input(WheeledVehicleController* self, float forward, float right, float brake, float hand_brake) @cname("JPH_WheeledVehicleController_SetDriverInput");

<*
Value between -1 and 1 for auto transmission and value between 0 and 1 indicating desired driving direction and amount the gas pedal is pressed.

Jolt: JPH::WheeledVehicleController::SetForwardInput

C: `JPH_WheeledVehicleController_SetForwardInput`
*>
extern fn void WheeledVehicleController.set_forward_input(WheeledVehicleController* self, float forward) @cname("JPH_WheeledVehicleController_SetForwardInput");

<*
Value between -1 and 1 for auto transmission and value between 0 and 1 indicating desired driving direction and amount the gas pedal is pressed.

Jolt: JPH::WheeledVehicleController::mForwardInput (field)

C: `JPH_WheeledVehicleController_GetForwardInput`
*>
extern fn float WheeledVehicleController.get_forward_input(WheeledVehicleController* self) @cname("JPH_WheeledVehicleController_GetForwardInput");

<*
Value between -1 and 1 indicating desired steering angle (1 = right).

Jolt: JPH::WheeledVehicleController::SetRightInput

C: `JPH_WheeledVehicleController_SetRightInput`
*>
extern fn void WheeledVehicleController.set_right_input(WheeledVehicleController* self, float right_ratio) @cname("JPH_WheeledVehicleController_SetRightInput");

<*
Value between -1 and 1 indicating desired steering angle.

Jolt: JPH::WheeledVehicleController::mRightInput (field)

C: `JPH_WheeledVehicleController_GetRightInput`
*>
extern fn float WheeledVehicleController.get_right_input(WheeledVehicleController* self) @cname("JPH_WheeledVehicleController_GetRightInput");

<*
Value between 0 and 1 indicating how strong the brake pedal is pressed.

Jolt: JPH::WheeledVehicleController::SetBrakeInput

C: `JPH_WheeledVehicleController_SetBrakeInput`
*>
extern fn void WheeledVehicleController.set_brake_input(WheeledVehicleController* self, float brake_input) @cname("JPH_WheeledVehicleController_SetBrakeInput");

<*
Value between 0 and 1 indicating how strong the brake pedal is pressed.

Jolt: JPH::WheeledVehicleController::mBrakeInput (field)

C: `JPH_WheeledVehicleController_GetBrakeInput`
*>
extern fn float WheeledVehicleController.get_brake_input(WheeledVehicleController* self) @cname("JPH_WheeledVehicleController_GetBrakeInput");

<*
Value between 0 and 1 indicating how strong the hand brake is pulled.

Jolt: JPH::WheeledVehicleController::SetHandBrakeInput

C: `JPH_WheeledVehicleController_SetHandBrakeInput`
*>
extern fn void WheeledVehicleController.set_hand_brake_input(WheeledVehicleController* self, float hand_brake_input) @cname("JPH_WheeledVehicleController_SetHandBrakeInput");

<*
Value between 0 and 1 indicating how strong the hand brake is pulled.

Jolt: JPH::WheeledVehicleController::mHandBrakeInput (field)

C: `JPH_WheeledVehicleController_GetHandBrakeInput`
*>
extern fn float WheeledVehicleController.get_hand_brake_input(WheeledVehicleController* self) @cname("JPH_WheeledVehicleController_GetHandBrakeInput");

<*
Get the average wheel speed of all driven wheels (measured at the clutch).

Jolt: JPH::WheeledVehicleController::GetWheelSpeedAtClutch

C: `JPH_WheeledVehicleController_GetWheelSpeedAtClutch`
*>
extern fn float WheeledVehicleController.get_wheel_speed_at_clutch(WheeledVehicleController* self) @cname("JPH_WheeledVehicleController_GetWheelSpeedAtClutch");

<*
Calculate max tire impulses by combining friction, slip, and suspension impulse. Note that the actual applied impulse may be lower (e.g. when the vehicle is stationary on a horizontal surface the actual impulse applied will be 0).

Jolt: JPH::WheeledVehicleController::TireMaxImpulseCallback (field)

C: `JPH_WheeledVehicleController_SetTireMaxImpulseCallback`
*>
extern fn void WheeledVehicleController.set_tire_max_impulse_callback(WheeledVehicleController* self, TireMaxImpulseCallback tire_max_impulse_callback, void* user_data) @cname("JPH_WheeledVehicleController_SetTireMaxImpulseCallback");

<*
Get current engine state.

Jolt: JPH::WheeledVehicleController::GetEngine

C: `JPH_WheeledVehicleController_GetEngine`
*>
extern fn VehicleEngine* WheeledVehicleController.get_engine(WheeledVehicleController* self) @cname("JPH_WheeledVehicleController_GetEngine");

<*
Get current transmission state.

Jolt: JPH::WheeledVehicleController::GetTransmission

C: `JPH_WheeledVehicleController_GetTransmission`
*>
extern fn VehicleTransmission* WheeledVehicleController.get_transmission(WheeledVehicleController* self) @cname("JPH_WheeledVehicleController_GetTransmission");

<*
Initializes the VehicleTrackSettings with default values.

C: `JPH_VehicleTrackSettings_Init`
*>
extern fn void VehicleTrackSettings.init(VehicleTrackSettings* self) @cname("JPH_VehicleTrackSettings_Init");

<*
Angular velocity of the driven wheel, will determine the speed of the entire track.

Jolt: JPH::VehicleTrack::mAngularVelocity (field)

C: `JPH_VehicleTrack_GetAngularVelocity`
*>
extern fn float VehicleTrack.get_angular_velocity(VehicleTrack* self) @cname("JPH_VehicleTrack_GetAngularVelocity");

<*
Angular velocity of the driven wheel, will determine the speed of the entire track.

Jolt: JPH::VehicleTrack::mAngularVelocity (field)

C: `JPH_VehicleTrack_SetAngularVelocity`
*>
extern fn void VehicleTrack.set_angular_velocity(VehicleTrack* self, float velocity) @cname("JPH_VehicleTrack_SetAngularVelocity");

<*
Gets the driven wheel.

C: `JPH_VehicleTrack_GetDrivenWheel`
*>
extern fn uint VehicleTrack.get_driven_wheel(VehicleTrack* self) @cname("JPH_VehicleTrack_GetDrivenWheel");

<*
Gets the inertia.

C: `JPH_VehicleTrack_GetInertia`
*>
extern fn float VehicleTrack.get_inertia(VehicleTrack* self) @cname("JPH_VehicleTrack_GetInertia");

<*
Gets the angular damping.

C: `JPH_VehicleTrack_GetAngularDamping`
*>
extern fn float VehicleTrack.get_angular_damping(VehicleTrack* self) @cname("JPH_VehicleTrack_GetAngularDamping");

<*
Gets the max brake torque.

C: `JPH_VehicleTrack_GetMaxBrakeTorque`
*>
extern fn float VehicleTrack.get_max_brake_torque(VehicleTrack* self) @cname("JPH_VehicleTrack_GetMaxBrakeTorque");

<*
Gets the differential ratio.

C: `JPH_VehicleTrack_GetDifferentialRatio`
*>
extern fn float VehicleTrack.get_differential_ratio(VehicleTrack* self) @cname("JPH_VehicleTrack_GetDifferentialRatio");

<*
Returns the track for the given track side.

C: `JPH_TrackedVehicleController_GetTrack`
*>
extern fn VehicleTrack* TrackedVehicleController.get_track(TrackedVehicleController* self, TrackSide side) @cname("JPH_TrackedVehicleController_GetTrack");

<*
WheelSettings object specifically for TrackedVehicleController.

Jolt: JPH::WheelSettingsTV::WheelSettingsTV (constructor)

C: `JPH_WheelSettingsTV_Create`
*>
extern fn WheelSettingsTV* wheel_settings_tv_create() @cname("JPH_WheelSettingsTV_Create");

<*
Friction in forward direction of tire.

Jolt: JPH::WheelSettingsTV::mLongitudinalFriction (field)

C: `JPH_WheelSettingsTV_GetLongitudinalFriction`
*>
extern fn float WheelSettingsTV.get_longitudinal_friction(WheelSettingsTV* self) @cname("JPH_WheelSettingsTV_GetLongitudinalFriction");

<*
Friction in forward direction of tire.

Jolt: JPH::WheelSettingsTV::mLongitudinalFriction (field)

C: `JPH_WheelSettingsTV_SetLongitudinalFriction`
*>
extern fn void WheelSettingsTV.set_longitudinal_friction(WheelSettingsTV* self, float value) @cname("JPH_WheelSettingsTV_SetLongitudinalFriction");

<*
Friction in sideways direction of tire.

Jolt: JPH::WheelSettingsTV::mLateralFriction (field)

C: `JPH_WheelSettingsTV_GetLateralFriction`
*>
extern fn float WheelSettingsTV.get_lateral_friction(WheelSettingsTV* self) @cname("JPH_WheelSettingsTV_GetLateralFriction");

<*
Friction in sideways direction of tire.

Jolt: JPH::WheelSettingsTV::mLateralFriction (field)

C: `JPH_WheelSettingsTV_SetLateralFriction`
*>
extern fn void WheelSettingsTV.set_lateral_friction(WheelSettingsTV* self, float value) @cname("JPH_WheelSettingsTV_SetLateralFriction");

<*
Constructor.

Jolt: JPH::WheelTV::WheelTV (constructor)

C: `JPH_WheelTV_Create`
*>
extern fn WheelTV* wheel_tv_create(WheelSettingsTV* settings) @cname("JPH_WheelTV_Create");

<*
Override GetSettings and cast to the correct class.

Jolt: JPH::WheelTV::GetSettings

C: `JPH_WheelTV_GetSettings`
*>
extern fn WheelSettingsTV* WheelTV.get_settings(WheelTV* self) @cname("JPH_WheelTV_GetSettings");

<*
Settings of a vehicle with tank tracks
Default settings are based around what I could find about the M1 Abrams tank.
Note to avoid issues with very heavy objects vs very light objects the mass of the tank should be a lot lower (say 10x) than that of a real tank. That means that the engine/brake torque is also 10x less.

Jolt: JPH::TrackedVehicleControllerSettings::TrackedVehicleControllerSettings (constructor)

C: `JPH_TrackedVehicleControllerSettings_Create`
*>
extern fn TrackedVehicleControllerSettings* tracked_vehicle_controller_settings_create() @cname("JPH_TrackedVehicleControllerSettings_Create");

<*
The properties of the engine.

Jolt: JPH::TrackedVehicleControllerSettings::mEngine (field)

C: `JPH_TrackedVehicleControllerSettings_GetEngine`
*>
extern fn void TrackedVehicleControllerSettings.get_engine(TrackedVehicleControllerSettings* self, VehicleEngineSettings* result) @cname("JPH_TrackedVehicleControllerSettings_GetEngine");

<*
The properties of the engine.

Jolt: JPH::TrackedVehicleControllerSettings::mEngine (field)

C: `JPH_TrackedVehicleControllerSettings_SetEngine`
*>
extern fn void TrackedVehicleControllerSettings.set_engine(TrackedVehicleControllerSettings* self, VehicleEngineSettings* value) @cname("JPH_TrackedVehicleControllerSettings_SetEngine");

<*
The properties of the transmission (aka gear box).

Jolt: JPH::TrackedVehicleControllerSettings::mTransmission (field)

C: `JPH_TrackedVehicleControllerSettings_GetTransmission`
*>
extern fn VehicleTransmissionSettings* TrackedVehicleControllerSettings.get_transmission(TrackedVehicleControllerSettings* self) @cname("JPH_TrackedVehicleControllerSettings_GetTransmission");

<*
The properties of the transmission (aka gear box).

Jolt: JPH::TrackedVehicleControllerSettings::mTransmission (field)

C: `JPH_TrackedVehicleControllerSettings_SetTransmission`
*>
extern fn void TrackedVehicleControllerSettings.set_transmission(TrackedVehicleControllerSettings* self, VehicleTransmissionSettings* value) @cname("JPH_TrackedVehicleControllerSettings_SetTransmission");

<*
Sets the track.

C: `JPH_TrackedVehicleControllerSettings_SetTrack`
*>
extern fn void TrackedVehicleControllerSettings.set_track(TrackedVehicleControllerSettings* self, uint index, VehicleTrackSettings* track) @cname("JPH_TrackedVehicleControllerSettings_SetTrack");

<*
Set input from driver
Param inForward: Value between -1 and 1 for auto transmission and value between 0 and 1 indicating desired driving direction and amount the gas pedal is pressed
Param inLeftRatio: Value between -1 and 1 indicating an extra multiplier to the rotation rate of the left track (used for steering)
Param inRightRatio: Value between -1 and 1 indicating an extra multiplier to the rotation rate of the right track (used for steering)
Param inBrake: Value between 0 and 1 indicating how strong the brake pedal is pressed.

Jolt: JPH::TrackedVehicleController::SetDriverInput

C: `JPH_TrackedVehicleController_SetDriverInput`
*>
extern fn void TrackedVehicleController.set_driver_input(TrackedVehicleController* self, float forward, float left_ratio, float right_ratio, float brake) @cname("JPH_TrackedVehicleController_SetDriverInput");

<*
Value between -1 and 1 for auto transmission and value between 0 and 1 indicating desired driving direction and amount the gas pedal is pressed.

Jolt: JPH::TrackedVehicleController::mForwardInput (field)

C: `JPH_TrackedVehicleController_GetForwardInput`
*>
extern fn float TrackedVehicleController.get_forward_input(TrackedVehicleController* self) @cname("JPH_TrackedVehicleController_GetForwardInput");

<*
Value between -1 and 1 for auto transmission and value between 0 and 1 indicating desired driving direction and amount the gas pedal is pressed.

Jolt: JPH::TrackedVehicleController::SetForwardInput

C: `JPH_TrackedVehicleController_SetForwardInput`
*>
extern fn void TrackedVehicleController.set_forward_input(TrackedVehicleController* self, float value) @cname("JPH_TrackedVehicleController_SetForwardInput");

<*
Value between -1 and 1 indicating an extra multiplier to the rotation rate of the left track (used for steering).

Jolt: JPH::TrackedVehicleController::mLeftRatio (field)

C: `JPH_TrackedVehicleController_GetLeftRatio`
*>
extern fn float TrackedVehicleController.get_left_ratio(TrackedVehicleController* self) @cname("JPH_TrackedVehicleController_GetLeftRatio");

<*
Value between -1 and 1 indicating an extra multiplier to the rotation rate of the left track (used for steering).

Jolt: JPH::TrackedVehicleController::SetLeftRatio

C: `JPH_TrackedVehicleController_SetLeftRatio`
*>
extern fn void TrackedVehicleController.set_left_ratio(TrackedVehicleController* self, float value) @cname("JPH_TrackedVehicleController_SetLeftRatio");

<*
Value between -1 and 1 indicating an extra multiplier to the rotation rate of the right track (used for steering).

Jolt: JPH::TrackedVehicleController::mRightRatio (field)

C: `JPH_TrackedVehicleController_GetRightRatio`
*>
extern fn float TrackedVehicleController.get_right_ratio(TrackedVehicleController* self) @cname("JPH_TrackedVehicleController_GetRightRatio");

<*
Value between -1 and 1 indicating an extra multiplier to the rotation rate of the right track (used for steering).

Jolt: JPH::TrackedVehicleController::SetRightRatio

C: `JPH_TrackedVehicleController_SetRightRatio`
*>
extern fn void TrackedVehicleController.set_right_ratio(TrackedVehicleController* self, float value) @cname("JPH_TrackedVehicleController_SetRightRatio");

<*
Value between 0 and 1 indicating how strong the brake pedal is pressed.

Jolt: JPH::TrackedVehicleController::mBrakeInput (field)

C: `JPH_TrackedVehicleController_GetBrakeInput`
*>
extern fn float TrackedVehicleController.get_brake_input(TrackedVehicleController* self) @cname("JPH_TrackedVehicleController_GetBrakeInput");

<*
Value between 0 and 1 indicating how strong the brake pedal is pressed.

Jolt: JPH::TrackedVehicleController::SetBrakeInput

C: `JPH_TrackedVehicleController_SetBrakeInput`
*>
extern fn void TrackedVehicleController.set_brake_input(TrackedVehicleController* self, float value) @cname("JPH_TrackedVehicleController_SetBrakeInput");

<*
Get current engine state.

Jolt: JPH::TrackedVehicleController::GetEngine

C: `JPH_TrackedVehicleController_GetEngine`
*>
extern fn VehicleEngine* TrackedVehicleController.get_engine(TrackedVehicleController* self) @cname("JPH_TrackedVehicleController_GetEngine");

<*
Get current transmission state.

Jolt: JPH::TrackedVehicleController::GetTransmission

C: `JPH_TrackedVehicleController_GetTransmission`
*>
extern fn VehicleTransmission* TrackedVehicleController.get_transmission(TrackedVehicleController* self) @cname("JPH_TrackedVehicleController_GetTransmission");

<*
Settings of a two wheeled motorcycle (adds a spring to balance the motorcycle)
Note: The motor cycle controller is still in development and may need a lot of tweaks/hacks to work properly!.

Jolt: JPH::MotorcycleControllerSettings::MotorcycleControllerSettings (constructor)

C: `JPH_MotorcycleControllerSettings_Create`
*>
extern fn MotorcycleControllerSettings* motorcycle_controller_settings_create() @cname("JPH_MotorcycleControllerSettings_Create");

<*
How far we're willing to make the bike lean over in turns (in radians).

Jolt: JPH::MotorcycleControllerSettings::mMaxLeanAngle (field)

C: `JPH_MotorcycleControllerSettings_GetMaxLeanAngle`
*>
extern fn float MotorcycleControllerSettings.get_max_lean_angle(MotorcycleControllerSettings* self) @cname("JPH_MotorcycleControllerSettings_GetMaxLeanAngle");

<*
How far we're willing to make the bike lean over in turns (in radians).

Jolt: JPH::MotorcycleControllerSettings::mMaxLeanAngle (field)

C: `JPH_MotorcycleControllerSettings_SetMaxLeanAngle`
*>
extern fn void MotorcycleControllerSettings.set_max_lean_angle(MotorcycleControllerSettings* self, float value) @cname("JPH_MotorcycleControllerSettings_SetMaxLeanAngle");

<*
Spring constant for the lean spring.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringConstant (field)

C: `JPH_MotorcycleControllerSettings_GetLeanSpringConstant`
*>
extern fn float MotorcycleControllerSettings.get_lean_spring_constant(MotorcycleControllerSettings* self) @cname("JPH_MotorcycleControllerSettings_GetLeanSpringConstant");

<*
Spring constant for the lean spring.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringConstant (field)

C: `JPH_MotorcycleControllerSettings_SetLeanSpringConstant`
*>
extern fn void MotorcycleControllerSettings.set_lean_spring_constant(MotorcycleControllerSettings* self, float value) @cname("JPH_MotorcycleControllerSettings_SetLeanSpringConstant");

<*
Spring damping constant for the lean spring.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringDamping (field)

C: `JPH_MotorcycleControllerSettings_GetLeanSpringDamping`
*>
extern fn float MotorcycleControllerSettings.get_lean_spring_damping(MotorcycleControllerSettings* self) @cname("JPH_MotorcycleControllerSettings_GetLeanSpringDamping");

<*
Spring damping constant for the lean spring.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringDamping (field)

C: `JPH_MotorcycleControllerSettings_SetLeanSpringDamping`
*>
extern fn void MotorcycleControllerSettings.set_lean_spring_damping(MotorcycleControllerSettings* self, float value) @cname("JPH_MotorcycleControllerSettings_SetLeanSpringDamping");

<*
The lean spring applies an additional force equal to this coefficient * Integral(delta angle, 0, t), this effectively makes the lean spring a PID controller.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringIntegrationCoefficient (field)

C: `JPH_MotorcycleControllerSettings_GetLeanSpringIntegrationCoefficient`
*>
extern fn float MotorcycleControllerSettings.get_lean_spring_integration_coefficient(MotorcycleControllerSettings* self) @cname("JPH_MotorcycleControllerSettings_GetLeanSpringIntegrationCoefficient");

<*
The lean spring applies an additional force equal to this coefficient * Integral(delta angle, 0, t), this effectively makes the lean spring a PID controller.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringIntegrationCoefficient (field)

C: `JPH_MotorcycleControllerSettings_SetLeanSpringIntegrationCoefficient`
*>
extern fn void MotorcycleControllerSettings.set_lean_spring_integration_coefficient(MotorcycleControllerSettings* self, float value) @cname("JPH_MotorcycleControllerSettings_SetLeanSpringIntegrationCoefficient");

<*
How much to decay the angle integral when the wheels are not touching the floor: new_value = e^(-decay * t) * initial_value.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringIntegrationCoefficientDecay (field)

C: `JPH_MotorcycleControllerSettings_GetLeanSpringIntegrationCoefficientDecay`
*>
extern fn float MotorcycleControllerSettings.get_lean_spring_integration_coefficient_decay(MotorcycleControllerSettings* self) @cname("JPH_MotorcycleControllerSettings_GetLeanSpringIntegrationCoefficientDecay");

<*
How much to decay the angle integral when the wheels are not touching the floor: new_value = e^(-decay * t) * initial_value.

Jolt: JPH::MotorcycleControllerSettings::mLeanSpringIntegrationCoefficientDecay (field)

C: `JPH_MotorcycleControllerSettings_SetLeanSpringIntegrationCoefficientDecay`
*>
extern fn void MotorcycleControllerSettings.set_lean_spring_integration_coefficient_decay(MotorcycleControllerSettings* self, float value) @cname("JPH_MotorcycleControllerSettings_SetLeanSpringIntegrationCoefficientDecay");

<*
How much to smooth the lean angle (0 = no smoothing, 1 = lean angle never changes)
Note that this is frame rate dependent because the formula is: smoothing_factor * previous + (1 - smoothing_factor) * current.

Jolt: JPH::MotorcycleControllerSettings::mLeanSmoothingFactor (field)

C: `JPH_MotorcycleControllerSettings_GetLeanSmoothingFactor`
*>
extern fn float MotorcycleControllerSettings.get_lean_smoothing_factor(MotorcycleControllerSettings* self) @cname("JPH_MotorcycleControllerSettings_GetLeanSmoothingFactor");

<*
How much to smooth the lean angle (0 = no smoothing, 1 = lean angle never changes)
Note that this is frame rate dependent because the formula is: smoothing_factor * previous + (1 - smoothing_factor) * current.

Jolt: JPH::MotorcycleControllerSettings::mLeanSmoothingFactor (field)

C: `JPH_MotorcycleControllerSettings_SetLeanSmoothingFactor`
*>
extern fn void MotorcycleControllerSettings.set_lean_smoothing_factor(MotorcycleControllerSettings* self, float value) @cname("JPH_MotorcycleControllerSettings_SetLeanSmoothingFactor");

<*
Get the distance between the front and back wheels.

Jolt: JPH::MotorcycleController::GetWheelBase

C: `JPH_MotorcycleController_GetWheelBase`
*>
extern fn float MotorcycleController.get_wheel_base(MotorcycleController* self) @cname("JPH_MotorcycleController_GetWheelBase");

<*
Check if the lean spring is enabled.

Jolt: JPH::MotorcycleController::IsLeanControllerEnabled

C: `JPH_MotorcycleController_IsLeanControllerEnabled`
*>
extern fn bool MotorcycleController.is_lean_controller_enabled(MotorcycleController* self) @cname("JPH_MotorcycleController_IsLeanControllerEnabled");

<*
Enable or disable the lean spring. This allows you to temporarily disable the lean spring to allow the motorcycle to fall over.

Jolt: JPH::MotorcycleController::EnableLeanController

C: `JPH_MotorcycleController_EnableLeanController`
*>
extern fn void MotorcycleController.enable_lean_controller(MotorcycleController* self, bool value) @cname("JPH_MotorcycleController_EnableLeanController");

<*
Returns true if the lean steering limit is enabled.

C: `JPH_MotorcycleController_IsLeanSteeringLimitEnabled`
*>
extern fn bool MotorcycleController.is_lean_steering_limit_enabled(MotorcycleController* self) @cname("JPH_MotorcycleController_IsLeanSteeringLimitEnabled");

<*
Enable or disable the lean steering limit. When enabled (default) the steering angle is limited based on the vehicle speed to prevent steering that would cause an inertial force that causes the motorcycle to topple over.

Jolt: JPH::MotorcycleController::EnableLeanSteeringLimit

C: `JPH_MotorcycleController_EnableLeanSteeringLimit`
*>
extern fn void MotorcycleController.enable_lean_steering_limit(MotorcycleController* self, bool value) @cname("JPH_MotorcycleController_EnableLeanSteeringLimit");

<*
Gets the lean spring constant.

Jolt: JPH::MotorcycleController::GetLeanSpringConstant

C: `JPH_MotorcycleController_GetLeanSpringConstant`
*>
extern fn float MotorcycleController.get_lean_spring_constant(MotorcycleController* self) @cname("JPH_MotorcycleController_GetLeanSpringConstant");

<*
Spring constant for the lean spring.

Jolt: JPH::MotorcycleController::SetLeanSpringConstant

C: `JPH_MotorcycleController_SetLeanSpringConstant`
*>
extern fn void MotorcycleController.set_lean_spring_constant(MotorcycleController* self, float value) @cname("JPH_MotorcycleController_SetLeanSpringConstant");

<*
Gets the lean spring damping.

Jolt: JPH::MotorcycleController::GetLeanSpringDamping

C: `JPH_MotorcycleController_GetLeanSpringDamping`
*>
extern fn float MotorcycleController.get_lean_spring_damping(MotorcycleController* self) @cname("JPH_MotorcycleController_GetLeanSpringDamping");

<*
Spring damping constant for the lean spring.

Jolt: JPH::MotorcycleController::SetLeanSpringDamping

C: `JPH_MotorcycleController_SetLeanSpringDamping`
*>
extern fn void MotorcycleController.set_lean_spring_damping(MotorcycleController* self, float value) @cname("JPH_MotorcycleController_SetLeanSpringDamping");

<*
Gets the lean spring integration coefficient.

Jolt: JPH::MotorcycleController::GetLeanSpringIntegrationCoefficient

C: `JPH_MotorcycleController_GetLeanSpringIntegrationCoefficient`
*>
extern fn float MotorcycleController.get_lean_spring_integration_coefficient(MotorcycleController* self) @cname("JPH_MotorcycleController_GetLeanSpringIntegrationCoefficient");

<*
The lean spring applies an additional force equal to this coefficient * Integral(delta angle, 0, t), this effectively makes the lean spring a PID controller.

Jolt: JPH::MotorcycleController::SetLeanSpringIntegrationCoefficient

C: `JPH_MotorcycleController_SetLeanSpringIntegrationCoefficient`
*>
extern fn void MotorcycleController.set_lean_spring_integration_coefficient(MotorcycleController* self, float value) @cname("JPH_MotorcycleController_SetLeanSpringIntegrationCoefficient");

<*
Gets the lean spring integration coefficient decay.

Jolt: JPH::MotorcycleController::GetLeanSpringIntegrationCoefficientDecay

C: `JPH_MotorcycleController_GetLeanSpringIntegrationCoefficientDecay`
*>
extern fn float MotorcycleController.get_lean_spring_integration_coefficient_decay(MotorcycleController* self) @cname("JPH_MotorcycleController_GetLeanSpringIntegrationCoefficientDecay");

<*
How much to decay the angle integral when the wheels are not touching the floor: new_value = e^(-decay * t) * initial_value.

Jolt: JPH::MotorcycleController::SetLeanSpringIntegrationCoefficientDecay

C: `JPH_MotorcycleController_SetLeanSpringIntegrationCoefficientDecay`
*>
extern fn void MotorcycleController.set_lean_spring_integration_coefficient_decay(MotorcycleController* self, float value) @cname("JPH_MotorcycleController_SetLeanSpringIntegrationCoefficientDecay");

<*
Gets the lean smoothing factor.

Jolt: JPH::MotorcycleController::GetLeanSmoothingFactor

C: `JPH_MotorcycleController_GetLeanSmoothingFactor`
*>
extern fn float MotorcycleController.get_lean_smoothing_factor(MotorcycleController* self) @cname("JPH_MotorcycleController_GetLeanSmoothingFactor");

<*
How much to smooth the lean angle (0 = no smoothing, 1 = lean angle never changes)
Note that this is frame rate dependent because the formula is: smoothing_factor * previous + (1 - smoothing_factor) * current.

Jolt: JPH::MotorcycleController::SetLeanSmoothingFactor

C: `JPH_MotorcycleController_SetLeanSmoothingFactor`
*>
extern fn void MotorcycleController.set_lean_smoothing_factor(MotorcycleController* self, float value) @cname("JPH_MotorcycleController_SetLeanSmoothingFactor");
