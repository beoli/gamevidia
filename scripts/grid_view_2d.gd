class_name GridView2D
extends RefCounted

var tile_size := 64.0
var offset := Vector2(0, 0)

func cell_to_position(cell: Vector2i) -> Vector2:
	return (Vector2(cell) + offset) * tile_size

func edge_to_position(key: Vector3i) -> Vector2:
	var base := Vector2(key.x, key.y) * tile_size
	if key.z == 0:
		return base + Vector2(tile_size, tile_size * 0.5)
	return base + Vector2(tile_size * 0.5, tile_size)

func tween_actor(tween: Tween, actor: GridActor, time: float) -> void:
	tween.tween_property(actor.visual, "position",
		cell_to_position(actor.cell), time)
