class_name GridActor
extends Node

enum ActorTypes { NONE, PLAYER, BOX, WALL }

@export var actor_type: ActorTypes = ActorTypes.NONE
@export var pushable := false

var cell := Vector2i.ZERO
var held: GridActor = null

@onready var visual: Node3D = $Visual
var home_parent: Node = null

func _ready() -> void:
	home_parent = visual.get_parent()

func carry(box: GridActor) -> void:
	assert(box != null, "carry() needs a box")
	assert(held == null, "'%s' is already carrying something" % name)
	held = box

func release() -> GridActor:
	var box := held
	held = null
	return box
