extends GridActor
class_name Player

const DIRECTIONS := {
	"move_right": Vector2i.RIGHT,
	"move_left": Vector2i.LEFT,
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
}

func _unhandled_input(event: InputEvent) -> void:
	for action in DIRECTIONS:
		if event.is_action_pressed(action):
			TurnManager.submit(self, DIRECTIONS[action])
			return
	
	if event.is_action_pressed("undo"):
		TurnManager.undo()
		return
