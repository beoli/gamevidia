extends Node3D

@export var tile_size := 1.0
@export var grid_size := Vector2i(8, 8)

@export var actor_scenes: Dictionary[GridActor.ActorTypes, PackedScene] = {}

@export var wall_scene: PackedScene

@onready var actors_root: Node3D = $Actors

const STARTING_ACTORS := [
	[GridActor.ActorTypes.PLAYER, Vector2i(1, 1)],
	[GridActor.ActorTypes.BOX, Vector2i(3, 3)],
	[GridActor.ActorTypes.BOX, Vector2i(4, 3)],
	[GridActor.ActorTypes.BOX, Vector2i(6, 6)],
	[GridActor.ActorTypes.WALL, Vector2i(1,2)]
]

const WALLS := [
	[Vector2i(2, 1), Vector2i.RIGHT],
	[Vector2i(2, 1), Vector2i.DOWN],
	[Vector2i(5, 4), Vector2i.UP],
]

var view := GridView3D.new()
var player: GridActor

func _ready() -> void:
	# Reset autoload state so reloading the level starts clean.
	GridManager.occupied.clear()
	GridManager.edges.clear()
	GridManager.moved_log.clear()

	GridManager.grid_size = grid_size
	view.tile_size = tile_size
	TurnManager.view = view

	_build_walls()
	_spawn_actors()
	TurnManager._debugger()
	print(GridManager.occupied)

func _build_walls() -> void:
	assert(wall_scene != null, "Assign wall_scene in the Inspector")

	for entry in WALLS:
		GridManager.add_wall(entry[0], entry[1])

	for key in GridManager.edges:
		var wall := wall_scene.instantiate() as Node3D
		add_child(wall)
		wall.setup(key, view)

func _spawn_actors() -> void:
	for entry in STARTING_ACTORS:
		var actor := _spawn_actor(entry[0], entry[1])
		if entry[0] == GridActor.ActorTypes.PLAYER:
			player = actor

func _spawn_actor(type: GridActor.ActorTypes, cell: Vector2i) -> GridActor:
	assert(actor_scenes.has(type), "No scene assigned for actor type %s" % type)

	var actor := actor_scenes[type].instantiate() as GridActor
	actor.actor_type = type
	actor.cell = cell
	actors_root.add_child(actor)  # Visual is @onready, so add to the tree first

	GridManager.place_actor(actor, cell)
	view.tween_actor_snap(actor)
	return actor
