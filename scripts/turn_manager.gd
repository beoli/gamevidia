extends Node

var move_time := 0.12
var view: RefCounted

var _intents: Array = []
var _busy := false
var _resolve_queued := false

var _history: Array[Dictionary] = []
const MAX_HISTORY := 100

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

func undo() -> void:
	if _busy or _history.is_empty():
		return

	var snapshot: Dictionary = _history.pop_back()
	_restore_snapshot(snapshot)

func _push_snapshot() -> void:
	var snapshot := {}
	for cell in GridManager.occupied:
		snapshot[cell] = GridManager.occupied[cell]
	_history.append(snapshot)

	if _history.size() > MAX_HISTORY:
		_history.pop_front()

func _restore_snapshot(snapshot: Dictionary) -> void:
	GridManager.occupied.clear()
	for cell in snapshot:
		var actor: GridActor = snapshot[cell]
		GridManager.occupied[cell] = actor
		actor.cell = cell
		view.tween_actor_snap(actor)

	GridManager.moved_log.clear()
	_intents.clear()

func _resolve() -> void:
	_resolve_queued = false
	if _busy or _intents.is_empty():
		return

	_push_snapshot()
	GridManager.moved_log.clear()

	var bumps: Array[GridActor] = []
	var dirs := {}
	var successes := 0

	for intent in _intents:
		var actor: GridActor = intent.actor
		var dir: Vector2i = intent.dir
		dirs[actor] = dir

		if GridManager.try_move(actor, dir):
			successes += 1
		else:
			bumps.append(actor)

	_intents.clear()

	# Nothing moved, so this turn shouldn't be undoable.
	if successes == 0:
		_history.pop_back()

	_animate_bumps(bumps, dirs)
	_animate(GridManager.moved_log.duplicate())
	_debugger()

func _animate(results: Array) -> void:
	if results.is_empty():
		return
	
	_busy = true
	var tween := create_tween().set_parallel(true)
	for actor in results:
		view.tween_actor(tween, actor, move_time)
	tween.finished.connect(func(): _busy = false)

func _animate_bumps(bumps: Array[GridActor], dirs: Dictionary) -> void:
	if bumps.is_empty():
		return
	
	_busy = true
	var remaining := [bumps.size()]
	for actor in bumps:
		var tween := create_tween()  # sequential by default
		view.tween_bump(tween, actor, dirs[actor], move_time)
		tween.finished.connect(func():
			remaining[0] -= 1
			if remaining[0] == 0:
				_busy = false
		)
