extends CharacterBody3D

const MOVE_TIME := 0.12
const START_CELL := Vector2i(2, 2)

var cell := Vector2i.ZERO
var is_moving := false

func _ready() -> void:
	cell = START_CELL
	GridManager.register(self, cell)
	var positionXY := GridManager.cell_to_world(cell)
	position = Vector3(positionXY.x, positionXY.y, position.z)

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
		return # animate move
