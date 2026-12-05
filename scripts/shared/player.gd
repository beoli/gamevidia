extends GridActor
class_name Player

const DIRECTIONS := {
	"move_right": Vector2i.RIGHT,
	"move_left": Vector2i.LEFT,
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
}

const DOUBLE_TAP_MS := 200

var facing := Vector2i.DOWN
var _grab_timer: Timer


func _ready() -> void:
	super._ready()
	_grab_timer = Timer.new()
	_grab_timer.one_shot = true
	_grab_timer.wait_time = DOUBLE_TAP_MS / 1000.0
	add_child(_grab_timer)
	_grab_timer.timeout.connect(_on_single_tap)


func _unhandled_input(event: InputEvent) -> void:
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			TurnManager.submit(self, DIRECTIONS[action])
			if held == null or _is_lifted():
				facing = DIRECTIONS[action]
			return

	if event.is_action_pressed("undo"):
		TurnManager.undo()
		return

	if event.is_action_pressed("grab") and not event.is_echo():
		if _grab_timer.is_stopped():
			_grab_timer.start()
		else:
			_grab_timer.stop()
			_on_double_tap()


# True when held is off the grid (lifted), false when it's dragged on the grid.
func _is_lifted() -> bool:
	return held != null and GridManager.get_actor_at(held.cell) != held


func _on_single_tap() -> void:
	if held != null:
		# Release a dragged box. A lifted box is only released by double tap.
		if not _is_lifted():
			held = null
		return

	var box: GridActor = GridManager.get_actor_at(cell + facing)
	if box != null and box.actor_type == GridActor.ActorTypes.BOX:
		held = box


func _on_double_tap() -> void:
	var target := cell + facing
	if held != null and _is_lifted():
		_try_drop(target)
	else:
		_try_pick_up(target)


func _try_pick_up(target: Vector2i) -> void:
	var box: GridActor = held if held != null else GridManager.get_actor_at(target)
	if box == null or box.actor_type != GridActor.ActorTypes.BOX:
		return
	if TurnManager.pick_up(self, box):
		held = box


func _try_drop(target: Vector2i) -> void:
	if GridManager.has_wall(cell, facing):
		return
	if TurnManager.drop(self, target):
		held = null
