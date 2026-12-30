module hello_world;

import jolt;
import jolt::core;
import jolt::math;
import jolt::physics;
import jolt::physics::body;
import jolt::physics::collision;
import jolt::physics::collision::broad_phase;
import jolt::physics::collision::shape;
import std::io;

const ObjectLayer NON_MOVING = 0;
const ObjectLayer MOVING = 1;
const BroadPhaseLayer BROAD_PHASE_NON_MOVING = 0;
const BroadPhaseLayer BROAD_PHASE_MOVING = 1;

fn void trace_impl(char* message)
{
	io::printn(message);
}

fn void main()
{
	jolt::register_default_allocator();
	jolt::create_factory();
	jolt::register_types();
	jolt::set_trace_handler(&trace_impl);

	TempAllocator* temp_allocator = core::temp_allocator_create_default();
	JobSystem* job_system = core::job_system_thread_pool_create(null);

	ObjectLayerPairFilter* object_layer_pair_filter_table = collision::object_layer_pair_filter_table_create(2);
	collision::object_layer_pair_filter_table_enable_collision(object_layer_pair_filter_table, NON_MOVING, MOVING);
	collision::object_layer_pair_filter_table_enable_collision(object_layer_pair_filter_table, MOVING, NON_MOVING);

	BroadPhaseLayerInterface* broad_phase_layer_interface_table = broad_phase::broad_phase_layer_interface_table_create(2, 2);
	broad_phase::broad_phase_layer_interface_table_map_object_to_broad_phase_layer(broad_phase_layer_interface_table, NON_MOVING, BROAD_PHASE_NON_MOVING);
	broad_phase::broad_phase_layer_interface_table_map_object_to_broad_phase_layer(broad_phase_layer_interface_table, MOVING, BROAD_PHASE_MOVING);

	ObjectVsBroadPhaseLayerFilter* object_vs_broad_phase_layer_filter = broad_phase::object_vs_broad_phase_layer_filter_table_create(
		broad_phase_layer_interface_table, 2, object_layer_pair_filter_table, 2);

	PhysicsSystemSettings settings = {};
	settings.max_bodies = 65536;
	settings.num_body_mutexes = 0;
	settings.max_body_pairs = 65536;
	settings.max_contact_constraints = 65536;
	settings.broad_phase_layer_interface = broad_phase_layer_interface_table;
	settings.object_layer_pair_filter = object_layer_pair_filter_table;
	settings.object_vs_broad_phase_layer_filter = object_vs_broad_phase_layer_filter;

	PhysicsSystem* system = physics::physics_system_create(&settings);
	BodyInterface* body_interface = system.get_body_interface();

	Vec3 floor_half_extents = { 100.0f, 1.0f, 100.0f };
	BoxShape* floor_shape = shape::box_shape_create(&floor_half_extents, jolt::DEFAULT_CONVEX_RADIUS);
	RVec3 floor_position = { 0.0f, -1.0f, 0.0f };
	BodyCreationSettings* floor_settings = body::body_creation_settings_create3(
		(Shape*)floor_shape, &floor_position, null, MotionType.STATIC, NON_MOVING);
	BodyID floor_id = body_interface.create_and_add_body(floor_settings, Activation.DONT_ACTIVATE);
	floor_settings.destroy();

	SphereShape* sphere_shape = shape::sphere_shape_create(0.5f);
	RVec3 sphere_position = { 0.0f, 2.0f, 0.0f };
	BodyCreationSettings* sphere_settings = body::body_creation_settings_create3(
		(Shape*)sphere_shape, &sphere_position, null, MotionType.DYNAMIC, MOVING);
	BodyID sphere_id = body_interface.create_and_add_body(sphere_settings, Activation.ACTIVATE);
	sphere_settings.destroy();

	Vec3 sphere_linear_velocity = { 0.0f, -5.0f, 0.0f };
	body_interface.set_linear_velocity(sphere_id, &sphere_linear_velocity);

	system.optimize_broad_phase();

	int step = 0;
	while (body_interface.is_active(sphere_id))
	{
		step++;
		RVec3 position;
		Vec3 velocity;
		body_interface.get_center_of_mass_position(sphere_id, &position);
		body_interface.get_linear_velocity(sphere_id, &velocity);
		io::printfn("Step %d: Position = (%f, %f, %f), Velocity = (%f, %f, %f)",
			step, position.x, position.y, position.z, velocity.x, velocity.y, velocity.z);
		system.update(1.0f / 60.0f, 1, temp_allocator, job_system);
	}

	body_interface.remove_and_destroy_body(sphere_id);
	body_interface.remove_and_destroy_body(floor_id);

	system.destroy();
	object_layer_pair_filter_table.destroy();
	broad_phase_layer_interface_table.destroy();
	object_vs_broad_phase_layer_filter.destroy();
	job_system.destroy();
	temp_allocator.destroy();
	jolt::unregister_types();
	jolt::destroy_factory();
}
