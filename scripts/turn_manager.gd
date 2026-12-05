extends Node

var move_time := 0.12
var view: RefCounted

var _intents: Array = []
var _busy := false
var _resolve_queued := false

var _preset = ["X", "#", "■"] # presets before it becomes integers (DO NOT USE INTEGERS FOR THIS ONE)
var _debug_characters: Dictionary[GridActor.ActorTypes, String] = {} # actor -> String

func _show_debug_characters(cell: Vector2i) -> String:
	var _empty = "."
	if GridManager.occupied.has(cell):
		var _actor_key = GridManager.occupied[cell].actor_type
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
	for j in range(GridManager.grid_size.y):
		var line := ""
		for i in range(GridManager.grid_size.x):
			line = line + _show_debug_characters(Vector2i(i, j)) + " "
		print(line)

func submit(actor: Node, dir: Vector2i) -> bool:
	if _busy:
		return false
	_intents = _intents.filter(func(i): return i.actor != actor)
	_intents.append({"actor": actor, "dir": dir})

	if not _resolve_queued:
		_resolve_queued = true
		call_deferred("_resolve")
	return true

func _resolve() -> void:
	_resolve_queued = false
	if _intents.is_empty():
		return

	GridManager.moved_log.clear()
	
	for intent in _intents:
		GridManager.try_move(intent.actor, intent.dir)

	_intents.clear()
	_animate(GridManager.moved_log.duplicate())
	_debugger()
	print(GridManager.occupied)

func _animate(results: Array) -> void:
	if results.is_empty():
		return
	
	_busy = true
	var tween := create_tween().set_parallel(true)
	for actor in results:
		view.tween_actor(tween, actor, move_time)
	tween.finished.connect(func(): _busy = false)
