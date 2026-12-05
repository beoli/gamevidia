class_name TurnPresenter
extends Node

signal busy_changed(is_busy: bool)

var view := GridView3D.new()
var move_time := 0.12
var pickup_time := 0.2
var drop_time := 0.2

var _pending := 0

func _ready() -> void:
	TurnManager.move_resolved.connect(_on_move_resolved)
	TurnManager.box_lifted.connect(_on_box_lifted)
	TurnManager.box_dropped.connect(_on_box_dropped)
	TurnManager.undo_applied.connect(_on_undo_applied)
	busy_changed.connect(TurnManager.set_busy)

func _begin_anim() -> void:
	_pending += 1
	if _pending == 1:
		busy_changed.emit(true)

func _end_anim() -> void:
	_pending = maxi(_pending - 1, 0)
	if _pending == 0:
		busy_changed.emit(false)

func _on_move_resolved(moved: Array, bumped: Array, dirs: Dictionary) -> void:
	if not moved.is_empty():
		_begin_anim()
		var tween := create_tween().set_parallel(true)
		for actor in moved:
			view.tween_actor(tween, actor, move_time)
		tween.finished.connect(_end_anim)

	for actor in bumped:
		_begin_anim()
		var tween := create_tween()  # sequential
		view.tween_bump(tween, actor, dirs[actor], move_time)
		tween.finished.connect(_end_anim)

func _on_box_lifted(holder: GridActor, box: GridActor) -> void:
	_begin_anim()
	var tween := create_tween()
	view.tween_pickup(tween, box, holder, pickup_time)
	tween.finished.connect(_end_anim)

func _on_box_dropped(_holder: GridActor, box: GridActor, cell: Vector2i) -> void:
	_begin_anim()
	var tween := create_tween()
	view.tween_drop(tween, box, cell, drop_time)
	tween.finished.connect(_end_anim)

func _on_undo_applied(state: Dictionary) -> void:
	_sync_views(state)

# Rebuilds visual parenting from a restored logical state. Snaps, no tweens.
func _sync_views(state: Dictionary) -> void:
	# Logical state is already restored, so put every actor back on the grid first.
	for actor in state["actors"]:
		view.detach_to_grid(actor)

	# Then only lifted boxes follow their holder.
	for actor in state["actors"]:
		var box: GridActor = actor.held
		if box != null and GridManager.is_lifted(box):
			view.attach_to_holder(box, actor)
