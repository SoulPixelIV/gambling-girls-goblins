
extends Node3D

@export var tile_scene: PackedScene
@export var player_scene: PackedScene

@export var grid_width = 8
@export var grid_height = 4
@export var spacing = 2.2
@export var tile_count = 8

var player_instance: Node3D
var player_grid_position: Vector2i
var occupied_positions: Array[Vector2i] = [] #Save all positions

func _ready():
	generate_grid()

func _input(event):
	if event.is_action_pressed("ui_up"):
		move_player(Vector2i.UP)

	elif event.is_action_pressed("ui_down"):
		move_player(Vector2i.DOWN)

	elif event.is_action_pressed("ui_left"):
		move_player(Vector2i.LEFT)

	elif event.is_action_pressed("ui_right"):
		move_player(Vector2i.RIGHT)


func move_player(direction: Vector2i):
	var target_position = player_grid_position + direction

	#Does tile in direction exist?
	if not occupied_positions.has(target_position):
		return

	player_grid_position = target_position
	player_instance.position = Vector3(
		target_position.x * spacing,
		0.8,
		target_position.y * spacing
	)

func get_all_grid_positions() -> Array[Vector2i]:
	var positions: Array[Vector2i] = []
	for x in range(grid_width):
		for z in range(grid_height):
			positions.append(Vector2i(x, z))

	return positions

func generate_grid():
	var all_positions = get_all_grid_positions()
	occupied_positions.clear()

	var start_position = Vector2i(
		grid_width / 2,
		grid_height / 2
	)

	occupied_positions.append(start_position)

	while occupied_positions.size() < min(tile_count, all_positions.size()):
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

	#Create Tiles
	for pos in occupied_positions:
		var tile = tile_scene.instantiate() as Node3D
		add_child(tile)

		tile.position = Vector3(
			pos.x * spacing,
			0,
			pos.y * spacing
		)

	#Spawn Player
	if occupied_positions.size() > 0:
		player_grid_position = occupied_positions.pick_random()
		player_instance = player_scene.instantiate() as Node3D
		add_child(player_instance)

		player_instance.position = Vector3(
			player_grid_position.x * spacing,
			0.8,
			player_grid_position.y * spacing
		)
