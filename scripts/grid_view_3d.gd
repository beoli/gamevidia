class_name GridView3D
extends RefCounted

var tile_size := 1.0
var offset := Vector2(0.5, 0.5)

func cell_to_position(cell: Vector2i) -> Vector3:
	return Vector3(cell.x + offset.x, 0.0, cell.y + offset.y) * tile_size

func edge_to_position(key: Vector3i) -> Vector3:
	var base := Vector3(key.x, 0.0, key.y) * tile_size
	if key.z == 0:
		return base + Vector3(tile_size, 0.0, tile_size * 0.5)
	return base + Vector3(tile_size * 0.5, 0.0, tile_size)

func tween_actor(tween: Tween, actor: GridActor, time: float) -> void:
	tween.tween_property(actor.visual, "position",
		cell_to_position(actor.cell), time)

func tween_actor_snap(actor: GridActor) -> void:
	actor.visual.position = cell_to_position(actor.cell)
