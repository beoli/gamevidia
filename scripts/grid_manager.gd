extends Node

const TILE_SIZE := 32
var grid_size := Vector2i(20, 15)
var occupied: Dictionary = {}  # Vector2i -> actor

func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE_SIZE) + Vector2.ONE * TILE_SIZE / 2.0

func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < grid_size.x and cell.y < grid_size.y

func register(actor: Node, cell: Vector2i) -> void:
	occupied[cell] = actor

func try_move(actor: Node, dir: Vector2i) -> bool:
	var target: Vector2i = actor.cell + dir
	if not is_in_bounds(target) or occupied.has(target):
		return false
	occupied.erase(actor.cell)
	occupied[target] = actor
	actor.cell = target
	return true
