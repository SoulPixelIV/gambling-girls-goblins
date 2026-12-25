extends Node3D

@onready var game_manager = get_parent().get_parent().get_parent().get_node("Game_Manager")
@onready var dealer_manager = $"../../../Dealer"
@onready var tile_parent = $Tiles
@export var tile_scene: PackedScene
@export var event_tile_scene: PackedScene
@export var combat_tile_scene: PackedScene
@export var danger_tile_scene: PackedScene
@export var exit_tile_scene: PackedScene
@export var heal_tile_scene: PackedScene
@export var player_scene: PackedScene
@onready var affection_label: Label = $"../../../User_Interface/Dealer_Interface/Affection_Label"
@onready var mood_label: Label = $"../../../User_Interface/Dealer_Interface/Mood_Label"
@onready var enemy_instance = preload("res://Prefabs/Overworld_Dungeon/enemy.tscn")
@onready var bonus_text = preload("res://Prefabs/bonus_text.tscn")

@export var grid_width = 16 #16
@export var grid_height = 8 #8
@export var spacing = 3.5 #3.5
@export var tile_count = 10 #5

var player_instance: Node3D
var player_grid_position: Vector2i

var occupied_positions: Array[Vector2i] = [] #Save all positions
var event_positions: Array[Vector2i] = []
var combat_positions: Array[Vector2i] = []
var danger_positions: Array[Vector2i] = []
var exit_positions: Array[Vector2i] = []
var heal_positions: Array[Vector2i] = []

var room_count = 5
var room_paths: Array[String] = [
	"res://Rooms/room_test.txt",
	"res://Rooms/room_test2.txt",
	"res://Rooms/room_test3.txt",
	"res://Rooms/room_test4.txt",
	"res://Rooms/room_test5.txt"
]
var nodes_decay_count = 0

func _ready():
	generate_dungeon()

func load_room(path: String) -> Dictionary:
	var positions: Array[Vector2i] = []
	var events: Array[Vector2i] = []
	var combat: Array[Vector2i] = []
	var danger: Array[Vector2i] = []
	var exit: Array[Vector2i] = []
	var heal: Array[Vector2i] = []
	var file = FileAccess.open(path, FileAccess.READ)

	if file == null:
		return {}

	var y = 0

	while not file.eof_reached():
		var line = file.get_line()
		for x in range(line.length()):
			var pos = Vector2i(x, y)
			if line[x] == "#":
				positions.append(pos)
			elif line[x] == "!":
				positions.append(pos)
				events.append(pos)
			elif line[x] == "X":
				positions.append(pos)
				combat.append(pos)
			elif line[x] == "Y":
				positions.append(pos)
				danger.append(pos)
			elif line[x] == "E":
				positions.append(pos)
				exit.append(pos)
			elif line[x] == "H":
				positions.append(pos)
				heal.append(pos)
		y += 1

	file.close()

	return {
		"positions": positions,
		"events": events,
		"combat": combat,
		"danger": danger,
		"exit": exit,
		"heal": heal,
	}

func get_all_grid_positions() -> Array[Vector2i]:
	var positions: Array[Vector2i] = []
	for x in range(grid_width):
		for z in range(grid_height):
			positions.append(Vector2i(x, z))

	return positions

func can_place_room(
	room_positions: Array[Vector2i],
	offset: Vector2i,
	require_connection: bool
) -> bool:
	var touches_existing_room = false

	for pos in room_positions:
		var world_pos = pos + offset
		# Liegt das Tile innerhalb des Dungeons?
		if world_pos.x < 0 or world_pos.x >= grid_width:
			return false

		if world_pos.y < 0 or world_pos.y >= grid_height:
			return false

		# Überschneidet sich das Tile mit einem anderen Raum?
		if occupied_positions.has(world_pos):
			return false

		# Prüfen, ob ein bestehendes Tile direkt daneben liegt
		var directions = [
			Vector2i.UP,
			Vector2i.DOWN,
			Vector2i.LEFT,
			Vector2i.RIGHT
		]

		for direction in directions:
			var neighbor = world_pos + direction
			if occupied_positions.has(neighbor):
				touches_existing_room = true

	if require_connection and not touches_existing_room:
		return false

	return true

func generate_dungeon():
	occupied_positions.clear()
	event_positions.clear()

	var start_position = Vector2i(
		grid_width / 2,
		grid_height / 2
	)

	occupied_positions.append(start_position)
	var first_path = room_paths.pick_random()
	var first_room_data = load_room(first_path)
	var first_room: Array[Vector2i] = first_room_data["positions"]

	# Größe des ersten Raums bestimmen
	var max_x = 0
	var max_y = 0

	for pos in first_room:
		max_x = max(max_x, pos.x)
		max_y = max(max_y, pos.y)

	# Ersten Raum ungefähr in der Mitte platzieren
	var first_offset = Vector2i(
		(grid_width - max_x - 1) / 2,
		(grid_height - max_y - 1) / 2
	)
	
	#Tiles
	for pos in first_room:
		occupied_positions.append(pos + first_offset)
	#Event Tiles
	for pos in first_room_data["events"]:
		event_positions.append(pos + first_offset)
	#Combat Tiles
	for pos in first_room_data["combat"]:
		combat_positions.append(pos + first_offset)
	#Danger Tiles
	for pos in first_room_data["danger"]:
		danger_positions.append(pos + first_offset)
	#Exit Tiles
	for pos in first_room_data["exit"]:
		exit_positions.append(pos + first_offset)
	#Heal Tiles
	for pos in first_room_data["heal"]:
		heal_positions.append(pos + first_offset)

	# Weitere Räume platzieren
	for i in range(room_count - 1):
		var possible_placements: Array[Dictionary] = []

		# Alle Raumdateien durchprobieren
		for path in room_paths:
			var room_data = load_room(path)
			var room: Array[Vector2i] = room_data["positions"]

			if room.is_empty():
				continue

			# Mögliche Positionen im Dungeon überprüfen
			for x in range(grid_width):
				for y in range(grid_height):

					var offset = Vector2i(x, y)

					if can_place_room(room, offset, true):
						possible_placements.append({
							"room": room,
							"events": room_data["events"],
							"combat": room_data["combat"],
							"danger": room_data["danger"],
							"exit": room_data["exit"],
							"heal": room_data["heal"],
							"offset": offset
						})

		# Keine passende Position gefunden
		if possible_placements.is_empty():
			print("Keine weitere Raumplatzierung möglich.")
			break

		# Zufällige gültige Platzierung auswählen
		var placement = possible_placements.pick_random()

		var selected_room: Array[Vector2i] = placement["room"]
		var selected_offset: Vector2i = placement["offset"]

		#Tiles
		for pos in selected_room:
			var world_pos = pos + selected_offset
			occupied_positions.append(world_pos)
		#Event Tiles
		for pos in placement["events"]:
			event_positions.append(pos + selected_offset)
		#Combat Tiles
		for pos in placement["combat"]:
			occupied_positions.append(pos + selected_offset)
		#Danger Tiles
		for pos in placement["danger"]:
			danger_positions.append(pos + selected_offset)
		#Exit Tiles
		for pos in placement["exit"]:
			exit_positions.append(pos + selected_offset)
		#Heal Tiles
		for pos in placement["heal"]:
			heal_positions.append(pos + selected_offset)
			
	# Exit Room
	var exit_room = load_room("res://Rooms/room_test_exit.txt")
	var exit_room_positions: Array[Vector2i] = exit_room["positions"]

	var possible_exit_placements: Array[Vector2i] = []

	for x in range(-10, grid_width + 10):
		for y in range(-10, grid_height + 10):
			var offset = Vector2i(x, y)

			if can_place_room(exit_room_positions, offset, true):
				possible_exit_placements.append(offset)

	if not possible_exit_placements.is_empty():
		var exit_offset = possible_exit_placements.pick_random()
		for pos in exit_room["positions"]:
			occupied_positions.append(pos + exit_offset)
		for pos in exit_room["exit"]:
			exit_positions.append(pos + exit_offset)

	spawn_tiles()
	spawn_player()
	
func reset_dungeon():
	for child in tile_parent.get_children():
		child.queue_free()
		
	player_instance = null
	
	occupied_positions.clear()
	event_positions.clear()
	combat_positions.clear()
	danger_positions.clear()
	exit_positions.clear()
	heal_positions.clear()

	generate_dungeon()
	
func spawn_tiles():
	for pos in occupied_positions:
		var scene = tile_scene

		if event_positions.has(pos):
			scene = event_tile_scene
		if combat_positions.has(pos):
			scene = tile_scene
			spawn_enemy()
		if danger_positions.has(pos):
			scene = danger_tile_scene
		if exit_positions.has(pos):
			scene = exit_tile_scene
		if heal_positions.has(pos):
			scene = heal_tile_scene

		var tile = scene.instantiate() as Node3D
		tile_parent.add_child(tile)

		tile.set_meta("grid_position", pos)
		tile.position = Vector3(
			pos.x * spacing,
			0,
			pos.y * spacing
		)

func spawn_player():
	if occupied_positions.is_empty():
		return

	player_grid_position = occupied_positions.pick_random()

	player_instance = player_scene.instantiate() as Node3D
	tile_parent.add_child(player_instance)

	player_instance.position = Vector3(
		player_grid_position.x * spacing,
		0.8,
		player_grid_position.y * spacing
	)
	
func spawn_enemy():
	var enemy_grid_position = occupied_positions.pick_random()

	var enemy_inst = enemy_instance.instantiate()
	tile_parent.add_child(enemy_inst)

	enemy_inst.position = Vector3(
		enemy_grid_position.x * spacing,
		0.8,
		enemy_grid_position.y * spacing
	)	

func move_player(target_position: Vector2i):
	if target_position == player_grid_position:
		return

	player_grid_position = target_position
	player_instance.position = Vector3(
		target_position.x * spacing,
		0.8,
		target_position.y * spacing
	)
	
	nodes_decay_count += 1
	if nodes_decay_count >= 5:
		decrease_dealer_stats()
		nodes_decay_count = 0
	
	################ EVENT TILE ##################
	if event_positions.has(player_grid_position):
		#Remove Event Tile
		for child in tile_parent.get_children():
			if child is Node3D and child.position == Vector3(
				player_grid_position.x * spacing, 0, player_grid_position.y * spacing
			):
				child.queue_free()

		#Spawn Tile
		var new_tile = tile_scene.instantiate() as Node3D
		tile_parent.add_child(new_tile)

		new_tile.position = Vector3(
			player_grid_position.x * spacing,
			0,
			player_grid_position.y * spacing
		)
		new_tile.set_meta("grid_position", player_grid_position)

		event_positions.erase(player_grid_position)
		game_manager._switch_game_mode(10)
	###############################################
	################ COMBAT TILE ##################
	if combat_positions.has(player_grid_position):
		#Remove Combat Tile
		for child in tile_parent.get_children():
			if child is Node3D and child.position == Vector3(
				player_grid_position.x * spacing, 0, player_grid_position.y * spacing
			):
				child.queue_free()

		#Spawn Tile
		var new_tile = tile_scene.instantiate() as Node3D
		tile_parent.add_child(new_tile)

		new_tile.position = Vector3(
			player_grid_position.x * spacing,
			0,
			player_grid_position.y * spacing
		)
		new_tile.set_meta("grid_position", player_grid_position)

		combat_positions.erase(player_grid_position)
		game_manager._switch_game_mode(0)
		Global.enemy_count += 1
	###############################################
	################ DANGER TILE ##################
	if danger_positions.has(player_grid_position):
		#Remove Danger Tile
		for child in tile_parent.get_children():
			if child is Node3D and child.position == Vector3(
				player_grid_position.x * spacing, 0, player_grid_position.y * spacing
			):
				child.queue_free()

		#Spawn Tile
		var new_tile = tile_scene.instantiate() as Node3D
		tile_parent.add_child(new_tile)

		new_tile.position = Vector3(
			player_grid_position.x * spacing,
			0,
			player_grid_position.y * spacing
		)
		new_tile.set_meta("grid_position", player_grid_position)

		danger_positions.erase(player_grid_position)
		game_manager._switch_game_mode(9)
	###############################################
	################ EXIT TILE ##################
	if exit_positions.has(player_grid_position):
		reset_dungeon()
		Global.layer_count += 1
	###############################################
	################ HEAL TILE ##################
	if heal_positions.has(player_grid_position):
		#Remove Heal Tile
		for child in tile_parent.get_children():
			if child is Node3D and child.position == Vector3(
				player_grid_position.x * spacing, 0, player_grid_position.y * spacing
			):
				child.queue_free()

		#Spawn Tile
		var new_tile = tile_scene.instantiate() as Node3D
		tile_parent.add_child(new_tile)

		new_tile.position = Vector3(
			player_grid_position.x * spacing,
			0,
			player_grid_position.y * spacing
		)
		new_tile.set_meta("grid_position", player_grid_position)

		heal_positions.erase(player_grid_position)
		game_manager._switch_game_mode(2)
	###############################################

func is_valid_move(target_position: Vector2i) -> bool:
	var difference = target_position - player_grid_position

	if abs(difference.x) + abs(difference.y) != 1:
		return false

	if not occupied_positions.has(target_position):
		return false

	return true

func decrease_dealer_stats():
	dealer_manager.mood = max(dealer_manager.mood - 1, 0)
	dealer_manager.affection = max(dealer_manager.affection - 1, 0)
	
	var bonus_text_popup = bonus_text.instantiate()
	var bonus_text_popup2 = bonus_text.instantiate()
	bonus_text_popup.mutation = 999
	bonus_text_popup.rarity = 999
	bonus_text_popup2.mutation = 999
	bonus_text_popup2.rarity = 999
	
	affection_label.add_child(bonus_text_popup)
	mood_label.add_child(bonus_text_popup2)
	
	bonus_text_popup.position = Vector2(36, 110)
	bonus_text_popup.label.text = "-1"
	bonus_text_popup.label.add_theme_color_override("font_color", Color.INDIAN_RED)
	bonus_text_popup2.position = Vector2(3, 110)
	bonus_text_popup2.label.text = "-1"
	bonus_text_popup2.label.add_theme_color_override("font_color", Color.INDIAN_RED)
	
	dealer_manager._update_dealer_stats()
