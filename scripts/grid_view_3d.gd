class_name GridView3D
extends RefCounted

var tile_size := 1.2
var lift_height := 1.2
var world_offset := Vector2(-4, -4)

func cell_to_position(cell: Vector2i) -> Vector3:
	return Vector3(
		cell.x + world_offset.x + tile_size * 0.5, 
		0.0, 
		cell.y + world_offset.y + tile_size * 0.5
		) * tile_size

func edge_to_position(key: Vector3i) -> Vector3:
	var center := cell_to_position(Vector2i(key.x, key.y))
	var half := tile_size * 0.5
	if key.z == 0:
		return center + Vector3(half, 0.0, 0.0)  # east edge
	return center + Vector3(0.0, 0.0, half)      

func tween_actor(tween: Tween, actor: GridActor, time: float) -> void:
	tween.tween_property(actor.visual, "position", cell_to_position(actor.cell), time)

func tween_actor_snap(actor: GridActor) -> void:
	if actor.visual.get_parent() != actor.home_parent:
		return  # carried by a holder; position is managed by attach_to_holder()
	actor.visual.position = cell_to_position(actor.cell)

func tween_bump(tween: Tween, actor: GridActor, dir: Vector2i, time: float) -> void:
	var origin := cell_to_position(actor.cell)
	var target := cell_to_position(actor.cell + dir)
	var nudge := origin.lerp(target, 0.25)
	tween.tween_property(actor.visual, "position", nudge, time * 0.5)
	tween.tween_property(actor.visual, "position", origin, time * 0.5)

func tween_pickup(tween: Tween, box: GridActor, holder: GridActor, time: float) -> void:
	var lifted := holder.visual.global_position + Vector3.UP * lift_height
	tween.tween_property(box.visual, "global_position", lifted, time)
	tween.tween_callback(func(): attach_to_holder(box, holder))

func tween_drop(tween: Tween, box: GridActor, cell: Vector2i, time: float) -> void:
	tween.tween_callback(func(): detach_to_grid_keep_transform(box))
	tween.tween_property(box.visual, "position", cell_to_position(cell), time)

func attach_to_holder(box: GridActor, holder: GridActor) -> void:
	var lifted := holder.visual.global_position + Vector3.UP * lift_height
	box.visual.reparent(holder.visual, true)
	box.visual.global_position = lifted

func detach_to_grid(actor: GridActor) -> void:
	if actor.visual.get_parent() != actor.home_parent:
		actor.visual.reparent(actor.home_parent, true)
	actor.visual.position = cell_to_position(actor.cell)

func detach_to_grid_keep_transform(actor: GridActor) -> void:
	assert(actor.home_parent != null, "home_parent is null for '%s'" % actor.name)
	if actor.visual.get_parent() != actor.home_parent:
		actor.visual.reparent(actor.home_parent, true)
