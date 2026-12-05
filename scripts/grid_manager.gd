extends Node

var grid_size : Vector2i
var occupied: Dictionary[Vector2i, GridActor] = {}  # Vector2i -> actor
var edges: Dictionary = {}  # Vector3i -> wall object or true
var moved_log: Array[Node] = []

func add_wall(cell: Vector2i, dir: Vector2i, wall: Variant = true) -> void:
	edges[edge_key(cell, dir)] = wall

func has_wall(cell: Vector2i, dir: Vector2i) -> bool:
	return edges.has(edge_key(cell, dir))

func edge_key(cell: Vector2i, dir: Vector2i) -> Vector3i:
	if dir == Vector2i.RIGHT:
		return Vector3i(cell.x, cell.y, 0)
	if dir == Vector2i.LEFT:
		return Vector3i(cell.x - 1, cell.y, 0)
	if dir == Vector2i.DOWN:
		return Vector3i(cell.x, cell.y, 1)
	if dir == Vector2i.UP:
		return Vector3i(cell.x, cell.y - 1, 1)
	push_error("edge_key: what the fuck were you putting as direction cro %s " % dir)
	return Vector3i(-1, -1, -1)

func place_actor(actor: GridActor, cell: Vector2i) -> void:
	occupied[cell] = actor
	actor.cell = cell

func get_actor_at(cell: Vector2i) -> GridActor:
	return occupied.get(cell)

func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < grid_size.x and cell.y < grid_size.y

func lift(actor: GridActor) -> bool:
	if not actor in occupied.values():
		return false
	occupied.erase(actor.cell)
	return true

func place(actor: GridActor, cell: Vector2i) -> bool:
	if not in_bounds(cell) or occupied.has(cell):
		return false
	occupied[cell] = actor
	actor.cell = cell
	return true

func try_move(actor: GridActor, dir: Vector2i) -> bool:
	var from: Vector2i = actor.cell
	var to := from + dir
	
	if not in_bounds(to) or has_wall(from, dir):
		return false
	
	var occupant := get_actor_at(to)
	if occupant != null:
		if not occupant.pushable or occupant.actor_type == actor.actor_type or actor.held:
			return false
		var beyond := to + dir
		if not in_bounds(beyond) or has_wall(to, dir) or get_actor_at(beyond) != null:
			return false
		_relocate(occupant, beyond)
	
	_relocate(actor, to)
	return true

func _relocate(actor: GridActor, cell: Vector2i) -> void:
	occupied.erase(actor.cell)
	occupied[cell] = actor
	actor.cell = cell
	_log(actor)

func _log(actor: GridActor) -> void:
	if not moved_log.has(actor):
		moved_log.append(actor)
