class_name GridView3D
extends RefCounted

var tile_size := 1.2
var world_offset := Vector2(-4, -4)

func cell_to_position(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + world_offset.x + tile_size/2, 0.0, cell.y + world_offset.y + tile_size/2) * tile_size

func edge_to_position(key: Vector3i) -> Vector3:
	var center := cell_to_position(Vector2i(key.x, key.y))
	var half := tile_size * 0.5
	if key.z == 0:
		# Edge on the east side of the cell
		return center + Vector3(half, 0.0, 0.0)
	# Edge on the south side of the cell
	return center + Vector3(0.0, 0.0, half)

func tween_actor(tween: Tween, actor: GridActor, time: float) -> void:
	tween.tween_property(actor.visual, "position", cell_to_position(actor.cell), time)

func tween_actor_snap(actor: GridActor) -> void:
	actor.visual.position = cell_to_position(actor.cell)

func tween_bump(tween: Tween, actor: GridActor, dir: Vector2i, time: float) -> void:
	var origin = cell_to_position(actor.cell)
	var target = cell_to_position(actor.cell + dir)
	var nudge = origin.lerp(target, 0.25)  # move a quarter of the way, then return

	tween.tween_property(actor.visual, "position", nudge, time * 0.5)
	tween.tween_property(actor.visual, "position", origin, time * 0.5)
