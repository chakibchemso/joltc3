module jolt::physics::collision::broad_phase;

import jolt::geometry;
import jolt::math;

<*
Alias for `char` (C: `JPH_BroadPhaseLayer`).
*>
alias BroadPhaseLayer = char;

<*
Interface that the application should implement to allow mapping object layers to broadphase layers
*>
typedef BroadPhaseLayerInterface = void;

<*
Class to test if an object can collide with a broadphase layer. Used while finding collision pairs.
*>
typedef ObjectVsBroadPhaseLayerFilter = void;

<*
Filter class for broadphase layers
*>
typedef BroadPhaseLayerFilter = void;

<*
Interface to the broadphase that can perform collision queries. These queries will only test the bounding box of the body to quickly determine a potential set of colliding bodies.
The shapes of the bodies are not tested, if you want this then you should use the NarrowPhaseQuery interface.
*>
typedef BroadPhaseQuery = void;

<*
Callback function type for the should_collide procedure of BroadPhaseLayerFilter_Procs (C: `JPH_BroadPhaseLayerFilter_Procs.ShouldCollide`).
*>
alias BroadPhaseLayerFilter_ProcsShouldCollideFn = fn bool(void* user_data, BroadPhaseLayer layer);
<*
Filter class for broadphase layers
*>
struct BroadPhaseLayerFilter_Procs
{
	<*
	Function to filter out broadphase layers when doing collision query test (return true to allow testing against objects with this layer)
	*>
	BroadPhaseLayerFilter_ProcsShouldCollideFn should_collide;
}

<*
Destroys the BroadPhaseLayerInterface instance.

C: `JPH_BroadPhaseLayerInterface_Destroy`
*>
extern fn void BroadPhaseLayerInterface.destroy(BroadPhaseLayerInterface* self) @cname("JPH_BroadPhaseLayerInterface_Destroy");

<*
BroadPhaseLayerInterface implementation.
This defines a mapping between object and broadphase layers.
This implementation works together with ObjectLayerPairFilterMask and ObjectVsBroadPhaseLayerFilterMask.
A broadphase layer is suitable for an object if its group & inGroupsToInclude is not zero and its group & inGroupsToExclude is zero.
The broadphase layers are iterated from lowest to highest value and the first one that matches is taken. If none match then it takes the last layer.

C: `JPH_BroadPhaseLayerInterfaceMask_Create`
*>
extern fn BroadPhaseLayerInterface* broad_phase_layer_interface_mask_create(uint num_broad_phase_layers) @cname("JPH_BroadPhaseLayerInterfaceMask_Create");

<*
Configures which object layer groups are included in or excluded from the given broad phase layer.

C: `JPH_BroadPhaseLayerInterfaceMask_ConfigureLayer`
*>
extern fn void broad_phase_layer_interface_mask_configure_layer(BroadPhaseLayerInterface* bp_interface, BroadPhaseLayer broad_phase_layer, uint groups_to_include, uint groups_to_exclude) @cname("JPH_BroadPhaseLayerInterfaceMask_ConfigureLayer");

<*
BroadPhaseLayerInterface implementation.
This defines a mapping between object and broadphase layers.
This implementation uses a simple table.

C: `JPH_BroadPhaseLayerInterfaceTable_Create`
*>
extern fn BroadPhaseLayerInterface* broad_phase_layer_interface_table_create(uint num_object_layers, uint num_broad_phase_layers) @cname("JPH_BroadPhaseLayerInterfaceTable_Create");

<*
Maps an object layer to a broad phase layer.

C: `JPH_BroadPhaseLayerInterfaceTable_MapObjectToBroadPhaseLayer`
*>
extern fn void broad_phase_layer_interface_table_map_object_to_broad_phase_layer(BroadPhaseLayerInterface* bp_interface, ObjectLayer object_layer, BroadPhaseLayer broad_phase_layer) @cname("JPH_BroadPhaseLayerInterfaceTable_MapObjectToBroadPhaseLayer");

<*
Destroys the ObjectVsBroadPhaseLayerFilter instance.

C: `JPH_ObjectVsBroadPhaseLayerFilter_Destroy`
*>
extern fn void ObjectVsBroadPhaseLayerFilter.destroy(ObjectVsBroadPhaseLayerFilter* self) @cname("JPH_ObjectVsBroadPhaseLayerFilter_Destroy");

<*
Constructor.

Jolt: JPH::ObjectVsBroadPhaseLayerFilterMask::ObjectVsBroadPhaseLayerFilterMask (constructor)

C: `JPH_ObjectVsBroadPhaseLayerFilterMask_Create`
*>
extern fn ObjectVsBroadPhaseLayerFilter* object_vs_broad_phase_layer_filter_mask_create(BroadPhaseLayerInterface* broad_phase_layer_interface) @cname("JPH_ObjectVsBroadPhaseLayerFilterMask_Create");

<*
Construct the table
Param inBroadPhaseLayerInterface: The broad phase layer interface that maps object layers to broad phase layers
Param inNumBroadPhaseLayers: Number of broad phase layers
Param inObjectLayerPairFilter: The object layer pair filter that determines which object layers can collide
Param inNumObjectLayers: Number of object layers.

Jolt: JPH::ObjectVsBroadPhaseLayerFilterTable::ObjectVsBroadPhaseLayerFilterTable (constructor)

C: `JPH_ObjectVsBroadPhaseLayerFilterTable_Create`
*>
extern fn ObjectVsBroadPhaseLayerFilter* object_vs_broad_phase_layer_filter_table_create(BroadPhaseLayerInterface* broad_phase_layer_interface, uint num_broad_phase_layers, ObjectLayerPairFilter* object_layer_pair_filter, uint num_object_layers) @cname("JPH_ObjectVsBroadPhaseLayerFilterTable_Create");

<*
Cast a ray and add any hits to ioCollector.

Jolt: JPH::BroadPhaseQuery::CastRay

C: `JPH_BroadPhaseQuery_CastRay`
*>
extern fn bool BroadPhaseQuery.cast_ray(BroadPhaseQuery* self, Vec3* origin, Vec3* direction, RayCastBodyCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter) @cname("JPH_BroadPhaseQuery_CastRay");

<*
Cast a ray and add any hits to ioCollector.

Jolt: JPH::BroadPhaseQuery::CastRay

C: `JPH_BroadPhaseQuery_CastRay2`
*>
extern fn bool BroadPhaseQuery.cast_ray2(BroadPhaseQuery* self, Vec3* origin, Vec3* direction, CollisionCollectorType collector_type, RayCastBodyResultCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter) @cname("JPH_BroadPhaseQuery_CastRay2");

<*
Get bodies intersecting with inBox and any hits to ioCollector.

Jolt: JPH::BroadPhaseQuery::CollideAABox

C: `JPH_BroadPhaseQuery_CollideAABox`
*>
extern fn bool BroadPhaseQuery.collide_aa_box(BroadPhaseQuery* self, AABox* box, CollideShapeBodyCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter) @cname("JPH_BroadPhaseQuery_CollideAABox");

<*
Get bodies intersecting with a sphere and any hits to ioCollector.

Jolt: JPH::BroadPhaseQuery::CollideSphere

C: `JPH_BroadPhaseQuery_CollideSphere`
*>
extern fn bool BroadPhaseQuery.collide_sphere(BroadPhaseQuery* self, Vec3* center, float radius, CollideShapeBodyCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter) @cname("JPH_BroadPhaseQuery_CollideSphere");

<*
Get bodies intersecting with a point and any hits to ioCollector.

Jolt: JPH::BroadPhaseQuery::CollidePoint

C: `JPH_BroadPhaseQuery_CollidePoint`
*>
extern fn bool BroadPhaseQuery.collide_point(BroadPhaseQuery* self, Vec3* point, CollideShapeBodyCollectorCallback callback, void* user_data, BroadPhaseLayerFilter* broad_phase_layer_filter, ObjectLayerFilter* object_layer_filter) @cname("JPH_BroadPhaseQuery_CollidePoint");

<*
Sets the C callback procedures used by broad phase layer filters.

C: `JPH_BroadPhaseLayerFilter_SetProcs`
*>
extern fn void broad_phase_layer_filter_set_procs(BroadPhaseLayerFilter_Procs* procs) @cname("JPH_BroadPhaseLayerFilter_SetProcs");

<*
Filter class for broadphase layers.

C: `JPH_BroadPhaseLayerFilter_Create`
*>
extern fn BroadPhaseLayerFilter* broad_phase_layer_filter_create(void* user_data) @cname("JPH_BroadPhaseLayerFilter_Create");

<*
Destroys the BroadPhaseLayerFilter instance.

C: `JPH_BroadPhaseLayerFilter_Destroy`
*>
extern fn void BroadPhaseLayerFilter.destroy(BroadPhaseLayerFilter* self) @cname("JPH_BroadPhaseLayerFilter_Destroy");
