class_name GridActor
extends Node

enum ActorTypes { NONE, PLAYER, BOX, WALL }

var cell: Vector2i
var actor_type: ActorTypes # this is lowk only used for the debugger
var pushable := false
