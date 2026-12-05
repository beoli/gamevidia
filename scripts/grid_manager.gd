extends Node

const TILE_SIZE := 2
var grid_size := Vector2i(20, 8)
var occupied: Dictionary[Vector2i, Variant] = {}  # Vector2i -> actor
var edges: Dictionary = {}  # Vector3i -> wall object or true
var moved_log: Array[Node] = []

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
		var line2 := ""
		for i in range(grid_size.x):
			var spacer_x := " "
			if is_edge_blocked(Vector2i(i, j), Vector2i.RIGHT):
				spacer_x = "|"
			line = line + _show_debug_characters(Vector2i(i, j)) + " " + spacer_x + " "
		for i in range(grid_size.x):
			var spacer_y := " "
			if is_edge_blocked(Vector2i(i, j), Vector2i.DOWN):
				spacer_y = "-"
			line2 = line2 + spacer_y + "   "
		
		print(line)
		print(line2)

func cell_to_world(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE_SIZE) + Vector2.ONE * TILE_SIZE / 2.0

func is_in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < grid_size.x and cell.y < grid_size.y

func register(actor: Node, cell: Vector2i) -> void:
	occupied[cell] = actor

func edge_key(cell: Vector2i, dir: Vector2i) -> Vector3i:
	if dir == Vector2i.RIGHT:
		return Vector3i(cell.x, cell.y, 0)
	if dir == Vector2i.LEFT:
		return Vector3i(cell.x - 1, cell.y, 0)
	if dir == Vector2i.DOWN:
		return Vector3i(cell.x, cell.y, 1)
	return Vector3i(cell.x, cell.y - 1, 1)

func add_wall(cell: Vector2i, dir: Vector2i, wall: Variant = true) -> void:
	edges[edge_key(cell, dir)] = wall

func is_edge_blocked(cell: Vector2i, dir: Vector2i) -> bool:
	return edges.has(edge_key(cell, dir))

func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < grid_size.x and cell.y < grid_size.y

func try_move(actor: Node, dir: Vector2i) -> bool:
	var from: Vector2i = actor.cell
	var to := from + dir
	if not in_bounds(to) or is_edge_blocked(from, dir):
		return false
	if occupied.has(to):
		var other: Node = occupied[to]
		if not other.pushable or not try_move(other, dir):
			return false
	var target: Vector2i = actor.cell + dir
	if not is_in_bounds(target) or occupied.has(target):
		return false
	occupied.erase(from)
	occupied[to] = actor
	actor.cell = to
	moved_log.append(actor)
	_debugger()
	return true
