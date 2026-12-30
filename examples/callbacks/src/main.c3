module callbacks;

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

int added_count;
int removed_count;

fn void trace_impl(char* message)
{
	io::printn(message);
}

fn ValidateResult on_contact_validate(void* user_data, Body* body1, Body* body2, RVec3* base_offset, CollideShapeResult* collision_result)
{
	return ValidateResult.ACCEPT_ALL_CONTACTS_FOR_THIS_BODY_PAIR;
}

fn void on_contact_added(void* user_data, Body* body1, Body* body2, ContactManifold* manifold, ContactSettings* settings)
{
	added_count++;
	io::printfn("OnContactAdded: body %d and body %d, points = %d, penetration = %f",
		body1.get_id(), body2.get_id(), manifold.get_point_count(), manifold.get_penetration_depth());
}

fn void on_contact_removed(void* user_data, SubShapeIDPair* sub_shape_pair)
{
	removed_count++;
	io::printfn("OnContactRemoved: body %d and body %d",
		sub_shape_pair.body1_id, sub_shape_pair.body2_id);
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
	settings.max_bodies = 1024;
	settings.num_body_mutexes = 0;
	settings.max_body_pairs = 1024;
	settings.max_contact_constraints = 1024;
	settings.broad_phase_layer_interface = broad_phase_layer_interface_table;
	settings.object_layer_pair_filter = object_layer_pair_filter_table;
	settings.object_vs_broad_phase_layer_filter = object_vs_broad_phase_layer_filter;

	PhysicsSystem* system = physics::physics_system_create(&settings);
	BodyInterface* body_interface = system.get_body_interface();

	ContactListener_Procs contact_procs;
	contact_procs.on_contact_validate = &on_contact_validate;
	contact_procs.on_contact_added = &on_contact_added;
	contact_procs.on_contact_persisted = null;
	contact_procs.on_contact_removed = &on_contact_removed;
	collision::contact_listener_set_procs(&contact_procs);
	ContactListener* contact_listener = collision::contact_listener_create(null);
	system.set_contact_listener(contact_listener);

	Vec3 floor_half_extents = { 10.0f, 1.0f, 10.0f };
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

	system.optimize_broad_phase();

	int step = 0;
	while (step < 240)
	{
		step++;
		system.update(1.0f / 60.0f, 1, temp_allocator, job_system);
		if (body_interface.is_active(sphere_id) == false && step > 60)
		{
			break;
		}
	}

	body_interface.remove_and_destroy_body(sphere_id);
	body_interface.remove_and_destroy_body(floor_id);
	system.update(1.0f / 60.0f, 1, temp_allocator, job_system);

	io::printfn("Simulation finished after %d steps: added = %d, removed = %d", step, added_count, removed_count);

	system.destroy();
	contact_listener.destroy();
	object_layer_pair_filter_table.destroy();
	broad_phase_layer_interface_table.destroy();
	object_vs_broad_phase_layer_filter.destroy();
	job_system.destroy();
	temp_allocator.destroy();
	jolt::unregister_types();
	jolt::destroy_factory();
}
