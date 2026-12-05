extends Node

const PRINT_DEBUG := false

var _preset = ["X", "#", "■"] # presets before it becomes integers (DO NOT USE INTEGERS FOR THIS ONE)
var _debug_characters: Dictionary[GridActor.ActorTypes, String] = {} # actor -> String


func _show_debug_characters(cell: Vector2i) -> String:
	var _empty = "."
	if GridManager.occupied.has(cell):
		var _actor_key = GridManager.occupied[cell].actor_type
		if _debug_characters.has(_actor_key):
			return _debug_characters[_actor_key]
		if not _preset.is_empty():
			_debug_characters[_actor_key] = _preset.pop_front()
		else:
			var k := 0
			while str(k) in _debug_characters.values():
				k += 1
			_debug_characters[_actor_key] = str(k)
		return _debug_characters[_actor_key]
	return _empty


func debug() -> void:
	if PRINT_DEBUG: return
	print("========== GRID DEBUG ==========")
	for j in range(GridManager.grid_size.y):
		var line := ""
		for i in range(GridManager.grid_size.x):
			line += _show_debug_characters(Vector2i(i, j)) + " "
		print(line)
