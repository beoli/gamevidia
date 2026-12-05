extends Node3D

func setup(key: Vector3i, view: GridView3D) -> void:
	# Type 0 is an east edge, so the wall runs along Z.
	# Type 1 is a south edge, so the wall runs along X.
	if key.z == 0:
		self.rotation_degrees = Vector3(0,90,0)
	else:
		self.rotation_degrees = Vector3(0,0,0)

	position = view.edge_to_position(key)
