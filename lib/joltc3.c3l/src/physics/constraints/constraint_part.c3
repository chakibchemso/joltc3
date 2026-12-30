module jolt::physics::constraints::constraint_part;

<*
How the swing limit behaves

Jolt: JPH::ESwingType
*>
constset SwingType : int
{
	// Swing is limited by a cone shape, note that this cone starts to deform for larger swing angles. Cone limits only support limits that are symmetric around 0.
	CONE = 0,
	// Swing is limited by a pyramid shape, note that this pyramid starts to deform for larger swing angles.
	PYRAMID = 1,
	COUNT = 2,
	FORCE32 = 2147483647,
}
