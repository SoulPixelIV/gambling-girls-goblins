extends Node3D

@onready var mesh = $MeshInstance3D

func set_highlight(active: bool):
	if active:
		mesh.material_override = preload("res://Materials/tile_highlight.tres")
	else:
		mesh.material_override = null
