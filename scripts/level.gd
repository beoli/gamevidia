extends Node3D

@export var tile_size := 1.0
@export var grid_size := Vector2i(8, 8)
@export var wall_height := 1.0
@export var wall_thickness := 0.1

@export var player_scene: PackedScene
@export var box_scene: PackedScene

@onready var actors_root: Node3D = $Actors

const PLAYER_START := Vector2i(1, 1)
const PUSH_BLOCKS := [Vector2i(3, 3), Vector2i(4, 3), Vector2i(6, 7)]

# Each entry is [cell, direction]. The edge is resolved by GridManager.edge_key.
const WALLS := [
	#[Vector2i(2, 1), Vector2i.RIGHT],
	#[Vector2i(2, 1), Vector2i.DOWN],
	#[Vector2i(5, 4), Vector2i.UP],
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
	for entry in WALLS:
		GridManager.add_wall(entry[0], entry[1])

	for key in GridManager.edges:
		_spawn_wall_mesh(key)

func _spawn_wall_mesh(key: Vector3i) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box := BoxMesh.new()

	# the almighty claude decided to fucking add the direction of the walls as the z axis
	# z = 0 for east, z = 1 for south 
	if key.z == 0:
		box.size = Vector3(wall_thickness, wall_height, tile_size)
	else:
		box.size = Vector3(tile_size, wall_height, wall_thickness)

	mesh_instance.mesh = box
	add_child(mesh_instance)

	var pos := view.edge_to_position(key)
	pos.y = wall_height * 0.5
	mesh_instance.position = pos

func _spawn_actors() -> void:
	player = player_scene.instantiate() as GridActor
	actors_root.add_child(player)
	GridManager.place_actor(player, PLAYER_START)
	view.tween_actor_snap(player)

	for cell in PUSH_BLOCKS:
		var block := box_scene.instantiate() as GridActor
		actors_root.add_child(block)
		GridManager.place_actor(block, cell)
		view.tween_actor_snap(block)
