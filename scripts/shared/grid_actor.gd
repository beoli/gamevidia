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
