class_name GridActor
extends Node

@onready var visual: Node = get_node("Visual")

@export var pushable := false
@export var actor_type := ActorTypes.NONE

enum ActorTypes { NONE, PLAYER, BOX, WALL }
var cell: Vector2i
