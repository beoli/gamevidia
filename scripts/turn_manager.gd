# TurnManager.gd (Autoload)
extends Node

signal move_resolved(moved: Array, bumped: Array, dirs: Dictionary)
signal box_lifted(holder: GridActor, box: GridActor)
signal box_dropped(holder: GridActor, box: GridActor, cell: Vector2i)
signal undo_applied(state: Dictionary)

var _intents: Array = []
var _busy := false
var _resolve_queued := false
var _undo := UndoStack.new()

# Called by TurnPresenter whenever its animation count changes.
func set_busy(value: bool) -> void:
	_busy = value
	if not _busy and not _intents.is_empty():
		_queue_resolve()

func submit(actor: GridActor, dir: Vector2i) -> bool:
	if _busy:
		return false
	_intents = _intents.filter(func(i): return i.actor != actor)
	_intents.append({"actor": actor, "dir": dir})
	_queue_resolve()
	return true

func undo() -> void:
	if _busy:
		return
	var state := _undo.undo()
	if state.is_empty():
		return
	_intents.clear()
	undo_applied.emit(state)

func pick_up(holder: GridActor, box: GridActor) -> bool:
	if _busy or holder.held != null or GridManager.is_lifted(box):
		return false
	var before := _undo.snapshot()
	if not GridManager.lift(box):
		return false
	_undo.commit(before)
	holder.carry(box)
	box_lifted.emit(holder, box)
	return true

func drop(holder: GridActor, cell: Vector2i) -> bool:
	if _busy or holder.held == null:
		return false
	var box := holder.held
	var before := _undo.snapshot()
	if not GridManager.place(box, cell):
		return false
	_undo.commit(before)
	holder.release()
	box_dropped.emit(holder, box, cell)
	return true

func _queue_resolve() -> void:
	if not _resolve_queued:
		_resolve_queued = true
		call_deferred("_resolve")

func _resolve() -> void:
	_resolve_queued = false
	if _busy or _intents.is_empty():
		return

	var before := _undo.snapshot()
	GridManager.moved_log.clear()

	var bumps: Array = []
	var dirs := {}
	var successes := 0

	for intent in _intents:
		var actor: GridActor = intent.actor
		var dir: Vector2i = intent.dir
		dirs[actor] = dir
		if GridManager.move_pair(actor, dir):
			successes += 1
		else:
			bumps.append(actor)

	_intents.clear()

	if successes > 0:
		_undo.commit(before)  # only turns that moved something are undoable

	move_resolved.emit(GridManager.moved_log.duplicate(), bumps, dirs)
