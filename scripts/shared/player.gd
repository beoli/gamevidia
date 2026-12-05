extends CharacterBody3D

const MOVE_TIME := 0.12
const START_CELL := Vector2i(2, 2)

var cell := Vector2i.ZERO
var is_moving := false

var facing : Vector2i

func _ready() -> void:
	cell = START_CELL
	GridManager.register(self, cell)
	var positionXY := GridManager.cell_to_world(cell)
	position = Vector3(positionXY.x, position.y, positionXY.y)

func _unhandled_input(event: InputEvent) -> void:
	if is_moving:
		return
	var dir := Vector2i.ZERO
	if event.is_action_pressed("move_right"):
		dir = Vector2i.RIGHT
	elif event.is_action_pressed("move_left"):
		dir = Vector2i.LEFT
	elif event.is_action_pressed("move_down"):
		dir = Vector2i.DOWN
	elif event.is_action_pressed("move_up"):
		dir = Vector2i.UP
	else:
		return
	get_viewport().set_input_as_handled()
	if GridManager.try_move(self, dir):
		_animate_to_cell()

func _animate_to_cell() -> void:
	is_moving = true
	var tween := create_tween()
	tween.tween_property(self, "position", Vector3(GridManager.cell_to_world(cell).x, position.y, GridManager.cell_to_world(cell).y), MOVE_TIME)
	tween.finished.connect(func(): is_moving = false)
