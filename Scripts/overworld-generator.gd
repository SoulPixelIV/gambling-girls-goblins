
extends Node3D

@export var tile_scene: PackedScene

@export var grid_width = 8
@export var grid_height = 4
@export var spacing = 2.2

@export var tile_count = 8


func _ready():
	generate_grid()

func get_all_grid_positions() -> Array[Vector2i]:
	var positions: Array[Vector2i] = []

	for x in range(grid_width):
		for z in range(grid_height):
			positions.append(Vector2i(x, z))

	return positions

func generate_grid():
	var all_positions = get_all_grid_positions()
	var occupied_positions: Array[Vector2i] = []

	# Startposition
	var start_position = Vector2i(
		grid_width / 2,
		grid_height / 2
	)

	occupied_positions.append(start_position)

	while occupied_positions.size() < min(tile_count, all_positions.size()):

		# Zufälliges bestehendes Feld auswählen
		var current_position = occupied_positions.pick_random()

		var directions = [
			Vector2i.UP,
			Vector2i.DOWN,
			Vector2i.LEFT,
			Vector2i.RIGHT
		]

		directions.shuffle()

		for direction in directions:

			var next_position = current_position + direction

			if not all_positions.has(next_position):
				continue

			if occupied_positions.has(next_position):
				continue

			occupied_positions.append(next_position)
			break

	# Plattformen erzeugen
	for pos in occupied_positions:

		var tile = tile_scene.instantiate() as Node3D
		add_child(tile)

		tile.position = Vector3(
			pos.x * spacing,
			0,
			pos.y * spacing
		)
