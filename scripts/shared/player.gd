extends CharacterBody3D

const TILE_SIZE = 2.0 # Match your GridMap Cell Size
const MOVE_TIME = 0.3 # Seconds per tile step
const GRAVITY = 20.0
const JUMP_SPEED = 8.0

@onready var ray: RayCast3D = $RayCast3D

var is_moving = false

func _physics_process(delta):
	# Gravity & Jump (works while grid-snapping)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif Input.is_key_pressed(KEY_SPACE):
		velocity.y = JUMP_SPEED
	else:
		velocity.y = 0

	move_and_slide()

	if is_moving:
		return

	# Read single-axis WASD input (prevents diagonal off-grid movement)
	var input_dir = Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		input_dir = Vector3.FORWARD
	elif Input.is_key_pressed(KEY_S):
		input_dir = Vector3.BACK
	elif Input.is_key_pressed(KEY_A):
		input_dir = Vector3.LEFT
	elif Input.is_key_pressed(KEY_D):
		input_dir = Vector3.RIGHT

	if input_dir != Vector3.ZERO:
		try_move(input_dir)

func try_move(dir: Vector3):
	# Check for walls one tile ahead
	ray.target_position = dir * TILE_SIZE
	ray.force_raycast_update()
	if ray.is_colliding():
		return

	is_moving = true
	var target_x = global_position.x + dir.x * TILE_SIZE
	var target_z = global_position.z + dir.z * TILE_SIZE

	var tween = create_tween()
	tween.tween_property(self, "global_position:x", target_x, MOVE_TIME).set_trans(Tween.TRANS_SINE)
	tween.parallel().tween_property(self, "global_position:z", target_z, MOVE_TIME).set_trans(Tween.TRANS_SINE)
	await tween.finished
	is_moving = false
