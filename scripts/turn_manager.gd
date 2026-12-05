extends Node

var move_time := 0.12
var view: RefCounted

var _intents: Array = []
var _busy := false
var _resolve_queued := false
var _pending_anims := 0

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
		if not _preset.is_empty():
			_debug_characters[_actor_key] = _preset.pop_front()
		else:
			var k := 0
			while str(k) in _debug_characters.values():
				k += 1
			_debug_characters[_actor_key] = str(k)
		return _debug_characters[_actor_key]
	return _empty


func _debugger() -> void:
	print("========== GRID DEBUG ==========")
	for j in range(GridManager.grid_size.y):
		var line := ""
		for i in range(GridManager.grid_size.x):
			line += _show_debug_characters(Vector2i(i, j)) + " "
		print(line)


func submit(actor: Node, dir: Vector2i) -> bool:
	if _busy:
		return false
	_intents = _intents.filter(func(i): return i.actor != actor)
	_intents.append({"actor": actor, "dir": dir})
	_queue_resolve()
	return true


func undo() -> void:
	if _busy or _history.is_empty():
		return
	_restore_snapshot(_history.pop_back())


func pick_up(holder: GridActor, box: GridActor) -> bool:
	if _busy or holder.held != null or _is_lifted(box):
		return false
	if GridManager.occupied.get(box.cell) != box:
		return false

	_push_snapshot()
	if not GridManager.lift(box):
		_history.pop_back()
		return false

	holder.held = box
	_begin_anim()
	var tween := create_tween()
	view.tween_pickup(tween, box, holder, .2)
	tween.finished.connect(_end_anim)
	return true


func drop(holder: GridActor, cell: Vector2i) -> bool:
	if _busy or holder.held == null:
		return false

	var box := holder.held
	_push_snapshot()
	if not GridManager.place(box, cell):
		_history.pop_back()
		return false

	holder.held = null
	_begin_anim()
	var tween := create_tween()
	view.tween_drop(tween, box, cell, .2)
	tween.finished.connect(_end_anim)
	return true


# A lifted box is absent from GridManager at its cell.
func _is_lifted(box: GridActor) -> bool:
	return GridManager.occupied.get(box.cell) != box


func _push_snapshot() -> void:
	var snapshot := {
		"cells": {},   # Vector2i -> GridActor (on-grid only)
		"actors": {},  # GridActor -> state Dictionary (on-grid AND carried)
	}

	for cell in GridManager.occupied:
		var actor: GridActor = GridManager.occupied[cell]
		snapshot["cells"][cell] = actor
		_capture_actor(snapshot, actor)
		if actor.held != null:
			_capture_actor(snapshot, actor.held)  # lifted boxes are not in occupied

	_history.append(snapshot)
	if _history.size() > MAX_HISTORY:
		_history.pop_front()


func _capture_actor(snapshot: Dictionary, actor: GridActor) -> void:
	if snapshot["actors"].has(actor):
		return
	snapshot["actors"][actor] = {
		"cell": actor.cell,
		"held": actor.held,
	}


func _restore_snapshot(snapshot: Dictionary) -> void:
	# 1. Restore logical state.
	GridManager.occupied.clear()
	for actor in snapshot["actors"]:
		var state: Dictionary = snapshot["actors"][actor]
		actor.cell = state["cell"]
		actor.held = state["held"]
	for cell in snapshot["cells"]:
		GridManager.occupied[cell] = snapshot["cells"][cell]

	# 2. Rebuild the holder map from the restored state, then sync visuals.
	var holders := {}  # carried box -> holder
	for actor in snapshot["actors"]:
		if actor.held != null:
			holders[actor.held] = actor

	for actor in snapshot["actors"]:
		if holders.has(actor):
			view.attach_to_holder(actor, holders[actor])
		else:
			view.detach_to_grid(actor)  # reparent to home_parent, then snap to cell

	GridManager.moved_log.clear()
	_intents.clear()


func _move_pair(actor: GridActor, dir: Vector2i) -> bool:
	var box := actor.held
	if box == null:
		return GridManager.try_move(actor, dir)

	# Lifted box: it is off-grid and never goes through try_move.
	# It follows the player visually because it is reparented under the player.
	if _is_lifted(box):
		if not GridManager.try_move(actor, dir):
			return false
		box.cell = actor.cell
		return true

	# Dragged box (on-grid): moves as a 2x1 unit with the player.
	if box.cell + dir == actor.cell:
		# Moving backward: the box enters the player's current cell, so move the player first.
		if not GridManager.try_move(actor, dir):
			return false
		if GridManager.try_move(box, dir):
			return true
		GridManager.try_move(actor, -dir)
		return false

	# Forward or sideways: the box leads.
	if not GridManager.try_move(box, dir):
		return false
	if GridManager.try_move(actor, dir):
		return true
	GridManager.try_move(box, -dir)
	return false


func _queue_resolve() -> void:
	if not _resolve_queued:
		_resolve_queued = true
		call_deferred("_resolve")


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
		if _move_pair(actor, dir):
			successes += 1
		else:
			bumps.append(actor)

	_intents.clear()

	# Nothing moved, so this turn is not undoable.
	if successes == 0:
		_history.pop_back()

	_animate_bumps(bumps, dirs)
	_animate(GridManager.moved_log.duplicate())
	_debugger()


func _animate(results: Array) -> void:
	if results.is_empty():
		return
	_begin_anim()
	var tween := create_tween().set_parallel(true)
	for actor in results:
		view.tween_actor(tween, actor, move_time)
	tween.finished.connect(_end_anim)


func _animate_bumps(bumps: Array[GridActor], dirs: Dictionary) -> void:
	for actor in bumps:
		_begin_anim()
		var tween := create_tween()  # sequential by default
		view.tween_bump(tween, actor, dirs[actor], move_time)
		tween.finished.connect(_end_anim)


# Shared busy lock: _busy stays true until every animation has finished.
func _begin_anim() -> void:
	_pending_anims += 1
	_busy = true


func _end_anim() -> void:
	_pending_anims = maxi(_pending_anims - 1, 0)
	if _pending_anims == 0:
		_busy = false
		# Process any intents that arrived while animating.
		if not _intents.is_empty():
			_queue_resolve()
