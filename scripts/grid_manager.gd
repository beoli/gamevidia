extends Node

const TILE_SIZE := 32
var grid_size := Vector2i(20, 8)
var occupied: Dictionary[Vector2i, Variant] = {}  # Vector2i -> actor

var _preset = ["X", "#", "■"] # presets before it becomes integers (DO NOT USE INTEGERS FOR THIS ONE)
var _debug_characters: Dictionary[Variant, String] = {} # actor -> String

func _show_debug_characters(cell: Vector2i) -> String:
	var _empty = "."
	if occupied.has(cell):
		var _actor_key = occupied[cell]
		if _debug_characters.has(_actor_key):
			return _debug_characters[_actor_key]
		else:
			if not _preset.is_empty():
				_debug_characters[_actor_key] = _preset.pop_front()
			else:
				var k := 0
				while str(k) in _debug_characters.values():
					k += 1
				_debug_characters[_actor_key] = str(k)
			return _debug_characters[_actor_key]
	else:
		return _empty

func _debugger() -> void:
	print("========== GRID DEBUG ==========")
	for j in range(grid_size.y):
		var line := ""
		for i in range(grid_size.x):
			line = line + _show_debug_characters(Vector2i(i, j)) + " "
		print(line)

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
	_debugger()
	return true
