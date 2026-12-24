extends Node

@onready var playing_card = preload("res://Prefabs/playing_card.tscn")
@onready var hand = $"../Hand"
@onready var booster = $"../Booster"
@onready var inventory = $"../Inventory"
@onready var card_archive = $"../Card_Archive"
@onready var enemy_hand = $"../Enemy_Hand"
@onready var dealer_manager = $"../Dealer"
@onready var dialog_manager = $"../Dialog_Manager"
@onready var overworld_manager = $"../Overworld_Manager"
@onready var overworld = $"../Overworld" #NEW
@onready var overworld_texture = $"../3D_Overworld"
@onready var dungeon_overworld = $"../Overworld/SubViewport/Dungeon"
@onready var overworld_interface = $"../Overworld_Interface"
@onready var status_screen: Node = $"../User_Interface/Status_Screen"
@onready var player_healthbar: TextureProgressBar = $"../User_Interface/Player_Healthbar"
@onready var enemy_healthbar: ProgressBar = $"../User_Interface/Enemy_Healthbar"
@onready var player_health: Label = $"../User_Interface/Player_Health"
@onready var enemy_health: Label = $"../User_Interface/Enemy_Health"
@onready var player_score_text: Label = $"../User_Interface/Player_Score"
@onready var enemy_score_text: Label = $"../User_Interface/Enemy_Score"
@onready var enemy_name_tag: Label = $"../User_Interface/Enemy_Name_Label"
@onready var card_select_label: Label = $"../User_Interface/Card_Select_Label"
@onready var final_player_score_text: Label = $"../User_Interface/Final_Score_Labels/Final_Player_Score"
@onready var final_enemy_score_text: Label = $"../User_Interface/Final_Score_Labels/Final_Enemy_Score"
@onready var combat_messages_text: Label = $"../User_Interface/Final_Score_Labels/Combat_Messages"
@onready var combat_messages2_text: Label = $"../User_Interface/Final_Score_Labels/Combat_Messages2"
@onready var hit_button = $"../User_Interface/Hit_Button/HIT_Button"
@onready var stand_button = $"../User_Interface/Stand_Button/STAND_Button"
@onready var hit_button_label = $"../User_Interface/Hit_Button/HIT_Button/HIT_Text"
@onready var stand_button_label = $"../User_Interface/Stand_Button/STAND_Button/STAND_Text"
@onready var tripple_button1 = $"../User_Interface/Tripple1_Button_Parent/Tripple_Button1"
@onready var tripple_button2 = $"../User_Interface/Tripple2_Button_Parent/Tripple_Button2"
@onready var tripple_button3 = $"../User_Interface/Tripple3_Button_Parent/Tripple_Button3"
@onready var tripple_button1_label = $"../User_Interface/Tripple1_Button_Parent/Tripple_Text1"
@onready var tripple_button2_label = $"../User_Interface/Tripple2_Button_Parent/Tripple_Text2"
@onready var tripple_button3_label = $"../User_Interface/Tripple3_Button_Parent/Tripple_Text3"
@onready var affection_label: Label = $"../User_Interface/Dealer_Interface/Affection_Label"
@onready var mood_label: Label = $"../User_Interface/Dealer_Interface/Mood_Label"
@onready var crazy_goblin_enemy = preload("res://Prefabs/crazy_goblin.tscn")
@onready var slime_enemy = preload("res://Prefabs/slime.tscn")
@onready var drunkard_enemy = preload("res://Prefabs/drunkard.tscn")
@onready var bonus_text = preload("res://Prefabs/bonus_text.tscn")

@onready var label1 = $"label1"
@onready var label2 = $"label2"
@onready var label3 = $"label3"
@onready var label4 = $"label4"

@onready var temp_text: Label = $"../User_Interface/Status_Screen/temp_label"

var enemy = null
var rand_enemy = null
var hit_input_locked = false #Block Hit Button if True

var game_mode = 1 #0 = Combat | 1 = Overworld
var health = 42
var max_health = 42
var bust_limit = 21
var pot_mood = -1 #Betted Mood Points
var pot_affection = -1 #Betted Affection Points
var mood_level = 1
var affection_level = 1
var turn_state = -1 #Turnstate -1 -> First Enemy Draw | Turnstate 0 -> Normal Enemy Draw | Turnstate 1 -> Player Draw
var begin_fight = false #Wait for Dealer Betting Phase
var delay_timer = 0.5
var card_index = 0
var enemy_card_index = 0
var player_score = 0
var enemy_score = 0
var player_out = false
var enemy_out = false
var called_combat_resolve = false
var curr_damage = 0
var curr_enemy_damage = 0
var curr_damage_multiplier = 1.0
var button_mode = 0
var last_player_card = null
var redraw_used = false
var double_down_active = false
var safe_used = false
var dungeon_generated = false
var archive_open = true

var ultra_card_mode = false
var ultra_cards_remaining = 5

var funny_talk_stacks = 0
var deck = [
	{"value":"2H", "rarity":0, "mutation":0},
	{"value":"2D", "rarity":0, "mutation":0},
	{"value":"2C", "rarity":0, "mutation":0},
	{"value":"2S", "rarity":0, "mutation":0},

	{"value":"3H", "rarity":0, "mutation":0},
	{"value":"3D", "rarity":0, "mutation":0},
	{"value":"3C", "rarity":0, "mutation":0},
	{"value":"3S", "rarity":0, "mutation":0},

	{"value":"4H", "rarity":0, "mutation":0},
	{"value":"4D", "rarity":0, "mutation":0},
	{"value":"4C", "rarity":0, "mutation":0},
	{"value":"4S", "rarity":0, "mutation":0},

	{"value":"5H", "rarity":0, "mutation":0},
	{"value":"5D", "rarity":0, "mutation":0},
	{"value":"5C", "rarity":0, "mutation":0},
	{"value":"5S", "rarity":0, "mutation":0},

	{"value":"6H", "rarity":0, "mutation":0},
	{"value":"6D", "rarity":0, "mutation":0},
	{"value":"6C", "rarity":0, "mutation":0},
	{"value":"6S", "rarity":0, "mutation":0},

	{"value":"7H", "rarity":0, "mutation":0},
	{"value":"7D", "rarity":0, "mutation":0},
	{"value":"7C", "rarity":0, "mutation":0},
	{"value":"7S", "rarity":0, "mutation":0},

	{"value":"8H", "rarity":0, "mutation":0},
	{"value":"8D", "rarity":0, "mutation":0},
	{"value":"8C", "rarity":0, "mutation":0},
	{"value":"8S", "rarity":0, "mutation":0},

	{"value":"9H", "rarity":0, "mutation":0},
	{"value":"9D", "rarity":0, "mutation":0},
	{"value":"9C", "rarity":0, "mutation":0},
	{"value":"9S", "rarity":0, "mutation":0},

	{"value":"10H", "rarity":0, "mutation":0},
	{"value":"10D", "rarity":0, "mutation":0},
	{"value":"10C", "rarity":0, "mutation":0},
	{"value":"10S", "rarity":0, "mutation":0},

	{"value":"JH", "rarity":0, "mutation":0},
	{"value":"JD", "rarity":0, "mutation":0},
	{"value":"JC", "rarity":0, "mutation":0},
	{"value":"JS", "rarity":0, "mutation":0},

	{"value":"QH", "rarity":0, "mutation":0},
	{"value":"QD", "rarity":0, "mutation":0},
	{"value":"QC", "rarity":0, "mutation":0},
	{"value":"QS", "rarity":0, "mutation":0},

	{"value":"KH", "rarity":0, "mutation":0},
	{"value":"KD", "rarity":0, "mutation":0},
	{"value":"KC", "rarity":0, "mutation":0},
	{"value":"KS", "rarity":0, "mutation":0},

	{"value":"AH", "rarity":0, "mutation":0},
	{"value":"AD", "rarity":0, "mutation":0},
	{"value":"AC", "rarity":0, "mutation":0},
	{"value":"AS", "rarity":0, "mutation":0}
]
var combat_deck = deck.duplicate(true)
var selected_card = {
	"value": "",
	"rarity": 0,
	"mutation": 0
}

var active_cards = []
var archived_cards = []

const MAX_HAND_SIZE = 4

func _ready() -> void:
	randomize()

	#Switch to Overworld View
	if game_mode == 1:
		call_deferred("_init_ui")
	else:
		spawn_new_enemy()
	
	player_healthbar.max_value = health #Set Maximum Healthbar
	player_health.text = str(health) + "/" + str(max_health) + " HP"
	
	#Remove Placeholder Texts
	combat_messages_text.text = ""
	combat_messages2_text.text = ""
	card_select_label.text = ""
	player_score_text.text = ""
	enemy_score_text.text = ""
	
func _process(delta: float) -> void:
	label1.text = "boring " + str(Global.player_boring_stat)
	label2.text = "funny " + str(Global.player_funny_stat)
	label3.text = "lucky " + str(Global.player_lucky_stat)
	label4.text = "unlucky " + str(Global.player_unlucky_stat)
	
	if hit_input_locked:
		return
		
	if begin_fight:	
		#Enemys First Draw
		if turn_state == -1:
			spawn_enemy_playing_card(400 + 25 * enemy_card_index, 90)
			enemy_card_index += 1
			turn_state = 1
		
		#Enemys Turn
		if turn_state == 0 && !enemy_out && button_mode == 0:
			delay_timer -= delta
			if delay_timer < 0:
				spawn_enemy_playing_card(400 + 25 * enemy_card_index, 90)
				enemy_card_index += 1
				turn_state = 1
				delay_timer = 0.5
				
		# Enemy keeps going when Player is out
		if player_out && !enemy_out:
			player_score_text.add_theme_color_override("font_color", Color(1, 0, 0))
			turn_state = 0

		# Player keeps going when Enemy is out
		if (turn_state == 1 || enemy_out) && !player_out:
			if enemy_out:
				enemy_score_text.add_theme_color_override("font_color", Color(1, 0, 0))
				
			turn_state = 1
			
			# Activate Stand Button again
			if card_index > 0 && player_score <= bust_limit:
				stand_button.disabled = false

		# Damage Calculating Phase
		if player_out && enemy_out:
			delay_timer -= delta

			if delay_timer < 0 && !called_combat_resolve:
				called_combat_resolve = true
				resolve_combat()
				
func resolve_combat():
	await setup_result_screen()
	
	#DIALOG: Dealer checks if Player was playing too safe
	if enemy_score <= 10 and player_score <= 12:
		dialog_manager.dialog.text = dialog_manager._random_disappointed_line()
	
	#Affection Level 0 Debuff: 19 is Bust
	if affection_level == 0 and player_score == 19:
		combat_messages_text.text = "Bad Affection! 19 counts as 22!"
		await get_tree().create_timer(2).timeout
		player_score = 22
		
	#Affection Level 4 Bonus: Tie deals 5 damage to Enemy
	if affection_level >= 4 and player_score == enemy_score:
		combat_messages_text.text = "Good Affection! Tie deals 5 Damage to enemy!"
		combat_messages2_text.text = ""
		await get_tree().create_timer(1).timeout
		
		curr_enemy_damage += 5
		await show_enemy_final_damage()
		pot_mood = -1
		pot_affection = -1
		status_screen._update_betting_status()
		await payout_bet("player")
		
		reset_game_round()
		return
		
	if player_score == enemy_score and affection_level < 4:
		show_calculation_message("It's a tie!", 5.0)
		
		pot_mood = -1
		pot_affection = -1
		status_screen._update_betting_status()
		await payout_bet("none")
		
		reset_game_round()
		return
	
	#PLAYER WINS
	if (player_score > enemy_score && player_score <= bust_limit) || (enemy_score > 21 && player_score <= bust_limit):
		#Add Lucky Stat
		if player_score <= 12:
			Global.player_lucky_stat += 3
		
		await show_player_damage()
		if player_score == bust_limit:
			await show_player_crit()
		#if enemy_score > 21:
			#await show_enemy_bust_protection()
		
		await show_enemy_final_damage()
		await payout_bet("player")
	#ENEMY WINS
	if (enemy_score > player_score && enemy_score <= 21) || (player_score > bust_limit && enemy_score <= 21):
		# Add Unlucky Stat
		if player_score >= 18 && player_score <= bust_limit:
			Global.player_unlucky_stat += 4
		if enemy_score == 21:
			Global.player_unlucky_stat += 3
		
		await show_enemy_damage()
		#Mood Level 0 Debuff: Enemy always Crits
		if mood_level == 0 or enemy_score == 21:
			await show_enemy_crit()
		if player_score > bust_limit:
			await show_bust_protection()			
		await show_final_damage()
		await payout_bet("enemy")
		
	#Check if Player died
	if health <= 0:
		get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
		
	#Check if Enemy died
	if enemy.health <= 0:
		#spawn_new_enemy()
		return_to_overworld()
	
	reset_game_round()
		
func _on_hit_button_pressed() -> void:
	if hit_input_locked:
		return
		
	if button_mode == 0:
		#Draw Card
		if turn_state == 1 && !player_out:
			spawn_playing_card(218 + 25 * card_index, 142)
			card_index += 1
			
			if player_score <= bust_limit:
				stand_button.disabled = false
			
			#Double Down Check
			if double_down_active:
				player_out = true
			
			turn_state = 0
	elif button_mode == 1:
		choose_ace_value(1)
		
func _on_stand_button_pressed() -> void:
	if hit_input_locked:
		return
		
	if game_mode == 2:
		if health <= max_health - 20:
			health += 20
		else:
			health = max_health
	else:
		if button_mode == 0:
			if card_index > 0 && !player_out && player_score <= bust_limit:
				# Stand nur einmal pro Runde möglich
				stand_button.disabled = true
				hit_button.disabled = true
				player_out = true
				
				#Add Boring Stat
				if player_score <= 10:
					Global.player_boring_stat += 6
					#Update Dialog
					await dialog_manager.type_text(dialog_manager._random_disappointed_line())
				elif player_score <= 13:
					Global.player_boring_stat += 4
					#Update Dialog
					await dialog_manager.type_text(dialog_manager._random_disappointed_line())
				
				player_out = true
				player_score_text.add_theme_color_override("font_color", Color(1, 0, 0))
		elif button_mode == 1:
			choose_ace_value(11)
	
func choose_ace_value(value):
	player_score += value
	player_score_text.text = str(player_score)
	
	if player_score == bust_limit:
		Global.player_lucky_stat += 3

	# Ass-Modus verlassen
	button_mode = 0
	hit_button_label.text = "HIT"
	stand_button_label.text = "STAND"

	# Bust check
	if player_score > bust_limit:
		#await apply_player_burn_damage()
		player_out = true

	# Enemy Turn starten
	turn_state = 0
	
func choose_seven_value(value):
	player_score += value
	player_score_text.text = str(player_score)
	
	if player_score == bust_limit:
		Global.player_lucky_stat += 3

	button_mode = 0
	dialog_manager.dialog_mode = 1
	dialog_manager._check_dialog_mode() #Update Dialog Mode

	if player_score > bust_limit:
		#await apply_player_burn_damage()
		player_out = true

	#Enemy Turn starten
	turn_state = 0
		
func spawn_playing_card(x, y):
	if combat_deck.size() > 0:
		#Remove Oldest Card if already at 5 Cards
		if active_cards.size() >= MAX_HAND_SIZE:
			var oldest_card = active_cards.pop_front()

			archived_cards.append({
				"value": oldest_card.value,
				"rarity": oldest_card.rarity,
				"mutation": oldest_card.mutation
			})
			oldest_card.queue_free()
	
		var rand_card_index = randi_range(0, combat_deck.size() - 1) #Select Random Card from Deck
		var card_instance = playing_card.instantiate()
		card_instance.card_played.connect(_on_card_played) #Receive Card Value from Instantiated Card
		
		#Give Created Card Value
		var card_data = combat_deck[rand_card_index]

		card_instance.value = card_data.value
		card_instance.rarity = card_data.rarity
		card_instance.mutation = card_data.mutation
		
		card_instance.is_player_card = true
		card_instance.game_manager = self
		combat_deck.remove_at(rand_card_index) #Remove Card from Deck
		hand.add_child(card_instance)
		card_instance.position = Vector2.ZERO
		
		#Save newest Card
		active_cards.append(card_instance)
		update_hand_positions()
		
		last_player_card = card_instance
		
		update_card_archive()
		
func update_hand_positions():
	var start_x = 132.0
	var start_y = 168.0

	var min_spacing = 20.0
	var max_spacing = 65.0

	var card_count = active_cards.size()
	var spacing_reduction = (MAX_HAND_SIZE - card_count) * 11.0
	var current_min_spacing = min_spacing + spacing_reduction

	for i in range(card_count):
		var card = active_cards[i]

		if is_instance_valid(card):
			var x_position = start_x

			for j in range(i):
				var progress = float(j) / max(1, card_count - 1)

				var spacing = lerp(
					current_min_spacing,
					max_spacing,
					progress
				)

				x_position += spacing

			card.position = Vector2(x_position, start_y)
		
func spawn_enemy_playing_card(x, y):
	if enemy != null:
		if enemy.deck.size() > 0:
			var rand_card_index2 = randi_range(0, enemy.deck.size() - 1) #Select Random Card from Deck
			var enemy_card_instance = playing_card.instantiate()
			enemy_card_instance.card_played.connect(_on_card_played_enemy) #Receive Card Value from Instantiated Card
			
			#Give Created Card Value
			enemy_card_instance.value = enemy.deck[rand_card_index2]
			
			enemy_card_instance.game_manager = self
			enemy.deck.remove_at(rand_card_index2) #Remove Card from Deck
			enemy_hand.add_child(enemy_card_instance)
			enemy_card_instance.position = Vector2(x, y)
			
func spawn_booster_cards():
	var card_instances = []
	
	for i in range(3):
		var rand_card_index = randi_range(0, deck.size() - 1) #Select Random Card from Deck
		
		var card = playing_card.instantiate()
		
		#Give Created Card Value
		var card_data = deck[rand_card_index]

		card.value = card_data.value
		card.rarity = card_data.rarity
		card.mutation = card_data.mutation
		
		card.game_manager = self
		
		card_instances.append(card)
		
		booster.add_child(card)
		card.is_booster_card = true

		var roll = randf()
		if roll < 0.02:
			card.rarity = 2
		elif roll < 0.20:
			card.rarity = 1
		else:
			card.rarity = 0
		card.mutation = randi_range(1, 4)
		card.position = Vector2(245 + i * 128, 130)
			
func spawn_card_inventory():
	#Spawn Selected Card
	var selec_card = playing_card.instantiate()

	if ultra_card_mode:
		var random_index = randi_range(0, deck.size() - 1)
		var random_card = deck[random_index]
	
		selec_card.value = random_card.value
		selec_card.rarity = 1
		selec_card.mutation = randi_range(1, 4)
		
		Global.holding_card_value = selec_card.value
		Global.holding_card_rarity = selec_card.rarity
		Global.holding_card_mutation = selec_card.mutation
		
		ultra_cards_remaining -= 1
	else:
		selec_card.value = selected_card.value
		selec_card.rarity = selected_card.rarity
		selec_card.mutation = selected_card.mutation

	selec_card.game_manager = self
	selec_card.is_selected_card = true

	selec_card.position = Vector2(570, 303)
	selec_card.scale = Vector2(0.4, 0.4)

	inventory.add_child(selec_card)
	
	#Spawn Inventory
	for child in booster.get_children():
		if child is CanvasItem:
			child.hide()

	var cards_per_row = 13
	var start_x = 146
	var start_y = 40
	var spacing_x = 38
	var spacing_y = 55

	for i in range(deck.size()):
		var card = playing_card.instantiate()

		var card_data = deck[i]

		card.value = card_data.value
		card.rarity = card_data.rarity
		card.mutation = card_data.mutation

		card.game_manager = self
		card.is_booster_card = false
		card.is_inventory_card = true

		var row = i / cards_per_row
		var col = i % cards_per_row

		card.position = Vector2(
			start_x + col * spacing_x,
			start_y + row * spacing_y
		)

		inventory.add_child(card)
			
func spawn_fthedealer_card():
	var rand_card_index = randi_range(0, deck.size() - 1) #Select Random Card from Deck
	
	var card = playing_card.instantiate()
	
	#Give Created Card Value
	var card_data = deck[rand_card_index]

	Global.fthedealer_card = card_data.value
	card.value = card_data.value
	card.rarity = card_data.rarity
	card.mutation = card_data.mutation
	
	card.game_manager = self
	
	booster.add_child(card)
	card.is_fthedealer_card = true

	card.position = Vector2(265, 120)

func spawn_fthedealer_card2():
	var card_data

	while true:
		var rand_card_index = randi_range(0, deck.size() - 1)
		card_data = deck[rand_card_index]

		if card_data.value != Global.fthedealer_card:
			break

	var card = playing_card.instantiate()

	Global.fthedealer_card2 = card_data.value
	card.value = card_data.value
	card.rarity = card_data.rarity
	card.mutation = card_data.mutation

	card.game_manager = self

	booster.add_child(card)
	card.is_fthedealer_card = true
	card.position = Vector2(435, 120)

func remove_fthedealer_cards():
	for child in booster.get_children():
		if child.is_fthedealer_card:
			child.queue_free()

func get_card_value(card: String) -> int:
	var rank = card.substr(0, card.length() - 1) # Entfernt H, D, C oder S

	match rank:
		"J":
			return 11
		"Q":
			return 12
		"K":
			return 13
		"A":
			return 14
		_:
			return int(rank)

func compare_fthedealer_card() -> bool:
	var value1 = get_card_value(Global.fthedealer_card)
	var value2 = get_card_value(Global.fthedealer_card2)
	
	#Player chose HIGHER
	if Global.decision_hi_lo_eq == 0:
		return value1 < value2
	#Player chose LOWER
	elif Global.decision_hi_lo_eq == 1:
		return value1 > value2
	#Player chose EQUAL
	elif Global.decision_hi_lo_eq == 2:
		return value1 == value2

	return false

func _on_card_played(value, card_id):
	if card_id.begins_with("A") or (card_id.begins_with("Q") and affection_level >= 3):
		button_mode = 1
	elif value == 7 and affection_level >= 2:
		button_mode = 2
	else:
		var previous_score = player_score
		
		player_score += value
		player_score_text.text = str(player_score)

		#Add Lucky Stat
		if player_score == bust_limit:
			Global.player_lucky_stat += 3

		#Check if Player is over 21
		if player_score > bust_limit:
			stand_button.disabled = true
			hit_button.disabled = true
			
			#Affection Level 5 Bonus: Occasionally redraw last Card on Bust
			if affection_level >= 5 and !redraw_used:
				var rng = RandomNumberGenerator.new()
				rng.randomize()

				if rng.randf() < 0.25:
					combat_messages_text.text = "Good Affection! You redraw the last card!"
					await get_tree().create_timer(2.5).timeout
					combat_messages_text.text = ""

					redraw_used = true

					if last_player_card != null:
						last_player_card.queue_free()

					player_score -= value
					player_score_text.text = str(player_score)

					spawn_playing_card(218 + 25 * (card_index - 1), 142)
					return

			#await apply_player_burn_damage()
			player_out = true
			
		#Add Funny Stat
		if previous_score == 17:
			Global.player_funny_stat += 1
			#Update Dialog
			await dialog_manager.type_text(dialog_manager._random_funny_line())
		elif previous_score == 18:
			Global.player_funny_stat += 2
			#Update Dialog
			await dialog_manager.type_text(dialog_manager._random_funny_line())
		elif previous_score == 19:
			Global.player_funny_stat += 3
			#Update Dialog
			await dialog_manager.type_text(dialog_manager._random_funny_line())
		elif previous_score == 20:
			Global.player_funny_stat += 6
			#Update Dialog
			await dialog_manager.type_text(dialog_manager._random_funny_line())
		
	#Change Button Texts
	if button_mode == 0:
		hit_button_label.text = "HIT"
		stand_button_label.text = "STAND"
	if button_mode == 1:
		hit_button_label.text = "Count as 1"
		stand_button_label.text = "Count as 11"
	if button_mode == 2:
		dialog_manager.dialog_mode = 2
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		tripple_button1_label.text = "Count as 6"
		tripple_button2_label.text = "Count as 7"	
		tripple_button3_label.text = "Count as 8"	
	
func _on_card_played_enemy(value, card_id):
	if card_id.begins_with("A"):
		if enemy_score + 11 > 21:
			enemy_score += 1
		else:
			enemy_score += 11
		enemy_score_text.text = str(enemy_score)
	else:
		enemy_score += value
		enemy_score_text.text = str(enemy_score)
	
	#Check if Enemy is over 21
	if enemy_score > 21:
		#await apply_enemy_burn_damage()
		enemy_out = true
		enemy_score_text.add_theme_color_override("font_color", Color(1, 0, 0))
	else:
		# Check if Enemy wants to stand
		var rng = RandomNumberGenerator.new()
		rng.randomize()

		if enemy_score >= enemy.stand_on:
			enemy_out = true
			enemy_score_text.add_theme_color_override("font_color", Color(1, 0, 0))
		elif rng.randf() < enemy.stand_chance:
			enemy_out = true
			enemy_score_text.add_theme_color_override("font_color", Color(1, 0, 0))

	# Enemy card has been fully resolved -> Player's turn
	turn_state = 1

func setup_result_screen():
	player_score_text.text = ""
	enemy_score_text.text = ""

	#Delete All Playing Cards
	for hand_child in hand.get_children():
		hand_child.queue_free()
	for enemy_hand_child in enemy_hand.get_children():
		enemy_hand_child.queue_free()
	
	#Clear References
	active_cards.clear()
	last_player_card = null

func calculate_player_damage_multiplier() -> float:
	var multiplier = 1.0
	
	# Mood Level 2: +50% Player Damage
	if mood_level >= 2:
		multiplier *= 1.5
	
	# Funny Talk: Increase Multiplier
	if funny_talk_stacks > 0:
		for i in range(funny_talk_stacks):
			multiplier += 0.5
	
	return multiplier
		
func show_self_damage():
	#Mood Level 4 Bonus: No Self Damage on Bust
	if mood_level >= 4:
		combat_messages_text.text = "Good Mood! No Self Damage from Bust!"
		combat_messages2_text.text = ""
		await get_tree().create_timer(2).timeout
		combat_messages_text.text = ""
		return
	
	var calc_self_damage = player_score - bust_limit
	curr_damage += calc_self_damage
	combat_messages_text.text = "You receive %d Self Damage!" % calc_self_damage
	combat_messages2_text.text = "Total Self Damage: %d" % curr_damage
	await get_tree().create_timer(2).timeout
	
func show_enemy_self_damage():
	var calc_enemy_self_damage = enemy_score - 21
	curr_enemy_damage += calc_enemy_self_damage
	var damage_message = "Enemy receives %d Self Damage!" % calc_enemy_self_damage
	show_calculation_message(damage_message, 5.0)
	
	var damage_message2 = "Total Damage: %d" % curr_enemy_damage
	show_damage_message(damage_message2, 5.0)
	
	await get_tree().create_timer(2).timeout
	
func show_enemy_damage():
	var calc_enemy_damage = 0
	
	# Enemy bust = 0 damage
	if enemy_score > 21:
		calc_enemy_damage = 0
	else:
		if player_score > bust_limit:
			calc_enemy_damage = enemy_score
		else:
			calc_enemy_damage = enemy_score - player_score 
			
		#FUNNY TALK ROOM EFFECT
		if funny_talk_stacks > 0:
			for i in range(funny_talk_stacks):
				calc_enemy_damage = int(calc_enemy_damage * 1.2)
			
		#Mood Level 3 Bonus: Player receives half Damage
		if mood_level >= 3:
			calc_enemy_damage = int(calc_enemy_damage / 2)
		
	#Mood Level 5 Bonus: Occasionally shields from Enemy Attack
	if mood_level >= 5:
		var rng = RandomNumberGenerator.new()
		rng.randomize()
		if rng.randf() < 0.3:
			combat_messages_text.text = "Good Mood! Enemy Attack was completly shielded!"
			combat_messages2_text.text = ""
			await get_tree().create_timer(2).timeout
			combat_messages_text.text = ""
			return
	
	curr_damage += calc_enemy_damage
	combat_messages_text.text = "You receive %d Damage from the Enemy!" % calc_enemy_damage
	combat_messages2_text.text = "Total Self Damage: %d" % curr_damage
	await get_tree().create_timer(2).timeout
	
func show_player_damage():
	var calc_player_damage = 0
	
	if enemy_score > 21:
		calc_player_damage = player_score
	else:
		calc_player_damage = player_score - enemy_score
		
	# Calculate current damage multiplier
	curr_damage_multiplier = calculate_player_damage_multiplier()
	
	# Apply multiplier
	calc_player_damage = int(calc_player_damage * curr_damage_multiplier)
	
	curr_enemy_damage += calc_player_damage
	
	combat_messages_text.text = "Enemy receives %d Damage from the Player!" % calc_player_damage
	combat_messages2_text.text = "Total Damage: %d" % curr_enemy_damage
	
	await get_tree().create_timer(2).timeout
	
func show_enemy_crit():
	curr_damage = curr_damage * 2
	if mood_level == 0:
		combat_messages_text.text = "Bad Mood! Enemy deals twice the Damage"
	else:
		combat_messages_text.text = "Enemy deals twice the Damage (Crit Bonus)"
	combat_messages2_text.text = "Total Self Damage: %d" % curr_damage
	await get_tree().create_timer(2).timeout
	
func show_player_crit():
	curr_enemy_damage = curr_enemy_damage * 2
	combat_messages_text.text = "Player deals twice the Damage (Crit Bonus)"
	combat_messages2_text.text = "Total Damage: %d" % curr_enemy_damage
	await get_tree().create_timer(2).timeout
	
func show_bust_protection():
	curr_damage = curr_damage / 2
	combat_messages_text.text = "Player receives half the Damage (Bust Protection)"
	combat_messages2_text.text = "Total Self Damage: %d" % curr_damage
	await get_tree().create_timer(2).timeout
	
func show_enemy_bust_protection():
	curr_enemy_damage = curr_enemy_damage / 2
	combat_messages_text.text = "Enemy receives half the Damage (Bust Protection)"
	combat_messages2_text.text = "Total Damage: %d" % curr_enemy_damage
	await get_tree().create_timer(2).timeout
	
func apply_player_burn_damage():
	hit_input_locked = true
	
	player_score_text.add_theme_color_override("font_color", Color(1, 0, 0))
	
	# Mood Level 4 Bonus
	if mood_level >= 4:
		combat_messages_text.text = "Good Mood! No Self Damage from Bust!"
		await get_tree().create_timer(2).timeout
		combat_messages_text.text = ""
		hit_input_locked = false
		return

	var burn_damage = player_score - bust_limit

	health -= burn_damage
	health = max(health, 0) #Health doesn't fall below 0

	player_healthbar.value = health
	player_health.text = str(health) + "/" + str(max_health) + " HP"

	combat_messages_text.text = "Burn! You take %d damage!" % burn_damage
	combat_messages2_text.text = ""

	await get_tree().create_timer(1).timeout
	combat_messages_text.text = ""
	combat_messages2_text.text = ""

	if health <= 0:
		get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
		
	hit_input_locked = false
	
func apply_enemy_burn_damage():
	enemy_score_text.add_theme_color_override("font_color", Color(1, 0, 0))
	
	var burn_damage = enemy_score - 21

	enemy.health -= burn_damage
	enemy.health = max(enemy.health, 0) #Enemy Health doesn't fall below 0

	enemy_healthbar.value = enemy.health
	enemy_health.text = str(enemy.health)

	combat_messages_text.text = "Burn! Enemy takes %d damage!" % burn_damage
	combat_messages2_text.text = ""

	await get_tree().create_timer(1).timeout
	combat_messages_text.text = ""
	combat_messages2_text.text = ""
	
func show_final_damage():
	combat_messages_text.text = ""
	var damage_message = "You take %d Damage!" % curr_damage
	show_damage_message(damage_message, 5.0)
	
	health -= curr_damage
	health = max(health, 0) #Health doesn't fall below 0
	player_healthbar.value = health
	player_health.text = str(health) + "/" + str(max_health) + " HP"
	curr_damage = 0
	await get_tree().create_timer(1.5).timeout
	
func show_damage_message(message: String, duration: float = 2.0) -> void:
	combat_messages2_text.text = message
	await get_tree().create_timer(duration).timeout
	# Nur löschen, wenn noch dieselbe Message angezeigt wird
	if combat_messages2_text.text == message:
		combat_messages2_text.text = ""
		
func show_calculation_message(message: String, duration: float = 2.0) -> void:
	combat_messages_text.text = message
	await get_tree().create_timer(duration).timeout
	# Nur löschen, wenn noch dieselbe Message angezeigt wird
	if combat_messages_text.text == message:
		combat_messages_text.text = ""
	
func payout_bet(state):
	if state == "player":
		if pot_mood != -1:
			dealer_manager.mood += pot_mood
			#combat_messages_text.text = "Dealer's Mood went up by " + str(pot_mood)
			show_stat_numbers(pot_mood, 0)
			pot_mood = -1		
			#await get_tree().create_timer(2).timeout
		if pot_affection != -1:
			dealer_manager.affection += pot_affection
			#combat_messages_text.text = "Dealer's Affection went up by " + str(pot_affection)
			show_stat_numbers(0, pot_affection)
			pot_affection = -1			
			#await get_tree().create_timer(2).timeout
	elif state == "enemy":
		if pot_mood != -1:
			dealer_manager.mood -= pot_mood
			#combat_messages_text.text = "Dealer's Mood went down by " + str(pot_mood)
			show_stat_numbers(-pot_mood, 0)
			pot_mood = -1
			#await get_tree().create_timer(2).timeout
		if pot_affection != -1:
			dealer_manager.affection -= pot_affection
			#combat_messages_text.text = "Dealer's Affection went down by " + str(pot_affection)
			show_stat_numbers(0, -pot_affection)
			pot_affection = -1
			#await get_tree().create_timer(2).timeout
	elif state == "none":
		#combat_messages_text.text = "No one wins the bet!"
		#await get_tree().create_timer(2).timeout
		#combat_messages_text.text = ""
		return
		
	dealer_manager._update_dealer_stats()
	status_screen._update_betting_status()
	
func show_enemy_final_damage():
	combat_messages_text.text = ""
	var damage_message = "Total Damage: %d" % curr_enemy_damage
	show_damage_message(damage_message, 5.0)
	
	Global.damage_count += curr_enemy_damage
	
	enemy.health -= curr_enemy_damage
	enemy.health = max(enemy.health, 0) #Enemy Health doesn't fall below 0
	enemy_healthbar.value = enemy.health
	enemy_health.text = str(enemy.health)
	curr_enemy_damage = 0
	await get_tree().create_timer(0.5).timeout

func reset_game_round():
	turn_state = -1
	delay_timer = 0.5
	card_index = 0
	enemy_card_index = 0
	player_score = 0
	enemy_score = 0
	player_out = false
	enemy_out = false
	called_combat_resolve = false
	curr_damage = 0
	curr_enemy_damage = 0
	stand_button.disabled = false
	hit_button.disabled = false
	
	#Reset Deck
	_reset_combat_deck()
	
	enemy.reset_deck()
	#combat_messages_text.text = ""
	#combat_messages2_text.text = ""
	player_score_text.add_theme_color_override("font_color", Color(1, 1, 1))
	enemy_score_text.add_theme_color_override("font_color", Color(1, 1, 1))
	dialog_manager.dialog_mode = 0
	dialog_manager._check_dialog_mode() #Update Dialog Mode
	begin_fight = false
	redraw_used = false
	last_player_card = null
	double_down_active = false
	safe_used = false

func return_to_overworld():
	turn_state = -1
	delay_timer = 0.5
	card_index = 0
	enemy_card_index = 0
	player_score = 0
	enemy_score = 0
	player_out = false
	enemy_out = false
	called_combat_resolve = false
	curr_damage = 0
	curr_enemy_damage = 0
	stand_button.disabled = false
	hit_button.disabled = false
	
	_reset_combat_deck()
	
	if enemy != null:
		enemy.reset_deck()
	combat_messages_text.text = ""
	combat_messages2_text.text = ""
	dialog_manager.dialog_speechbubble.hide()
	dialog_manager.bonus_field.hide()
	dialog_manager.dealer_name.hide()
	player_score_text.add_theme_color_override("font_color", Color(1, 1, 1))
	enemy_score_text.add_theme_color_override("font_color", Color(1, 1, 1))
	begin_fight = false
	redraw_used = false
	last_player_card = null
	double_down_active = false
	safe_used = false
	
	game_mode = 1
	
	#Clear archived cards
	archived_cards.clear()
	for child in card_archive.get_children():
		child.queue_free()
		
	#Hide Bonus Icons
	status_screen._hide_active_icons()
	
	_switch_game_mode(1)

func update_card_archive():
	#Hide Cards if deactive
	if !archive_open:
		card_archive.hide()
		return
	
	#Remove old cards
	for child in card_archive.get_children():
		child.queue_free()

	var cards_per_row = 99
	var start_x = 85
	var start_y = 230
	var spacing_x = 14
	var spacing_y = 55

	for i in range(archived_cards.size()):
		var card_instance = playing_card.instantiate()
		var card_data = archived_cards[i]

		card_instance.value = card_data["value"]
		card_instance.rarity = card_data["rarity"]
		card_instance.mutation = card_data["mutation"]

		card_instance.game_manager = self
		card_instance.is_archive_card = true

		var row = int(i / cards_per_row)
		var col = i % cards_per_row

		card_instance.position = Vector2(
			start_x + col * spacing_x,
			start_y + row * spacing_y
		)

		card_archive.add_child(card_instance)

func spawn_new_enemy():
	if enemy != null:
		enemy.queue_free()

	#Spawn Random Enemy
	var rng = RandomNumberGenerator.new()
	rng.randomize()

	if rng.randf() < 0.33:
		rand_enemy = crazy_goblin_enemy
		enemy_name_tag.text = "Crazy Goblin"
	elif rng.randf() < 0.44:
		rand_enemy = slime_enemy
		enemy_name_tag.text = "Slime"
	else:
		rand_enemy = drunkard_enemy
		enemy_name_tag.text = "Drunkard"

	enemy = rand_enemy.instantiate()
	add_child(enemy)
	enemy.position = Vector2(530, 130)
	enemy.scale = Vector2(2, 2)

	#Update UI
	enemy_healthbar.max_value = enemy.health
	enemy_healthbar.value = enemy.health
	enemy_health.text = str(enemy.health)

func _on_tripple_button_1_pressed() -> void:
	if hit_input_locked:
		return
		
	if !dialog_manager.dialog_finished && button_mode != 2:
		return
		
	tripple_button1.disabled = true
	tripple_button2.disabled = true
	tripple_button3.disabled = true
		
	if game_mode == 2:
		if health <= max_health - 20:
			health += 20
		else:
			health = max_health
		
		player_healthbar.value = health
		player_health.text = str(health) + "/" + str(max_health) + " HP"
		
		#Add Boring Stat
		Global.player_boring_stat += 3
		#Update Dialog
		#await dialog_manager.type_text(dialog_manager._random_disappointed_line())
		
		_switch_game_mode(3)
	elif game_mode == 7:
		#HIGHER AND SPAWN CARD
		Global.decision_hi_lo_eq = 0
		_switch_game_mode(8)
	elif button_mode == 2:
			choose_seven_value(6)

func _on_tripple_button_2_pressed() -> void:
	if hit_input_locked:
		return
		
	if !dialog_manager.dialog_finished && game_mode != 9 && game_mode != 10 && button_mode != 2:
		return
		
	tripple_button1.disabled = true
	tripple_button2.disabled = true
	tripple_button3.disabled = true
		
	if game_mode == 2:
		_switch_game_mode(4)
	elif game_mode == 3:
		return_to_overworld()
	#Leaving Inventory Screen
	elif game_mode == 6:
		if ultra_card_mode: #Repeat until no more Ultra Cards needed
			if ultra_cards_remaining > 0:
				_switch_game_mode(5)
			else:
				return_to_overworld()
		else:
			return_to_overworld()
	elif game_mode == 7:
		#LOWER AND SPAWN CARD
		Global.decision_hi_lo_eq = 1
		_switch_game_mode(8)
	elif game_mode == 8:
		#RECEIVE HEALING AND RANDOM CARD
		if compare_fthedealer_card():
			#Add Lucky Stat
			Global.player_lucky_stat += 3
			
			if health <= max_health - 20:
				health += 20
			else:
				health = max_health
			
			player_healthbar.value = health
			player_health.text = str(health) + "/" + str(max_health) + " HP"
			
			remove_fthedealer_cards()
			_switch_game_mode(4)
			
			combat_messages_text.text = "You recovered 20 HP!"
			combat_messages_text.z_index = 100
			await get_tree().create_timer(2).timeout
			combat_messages_text.text = ""
		else:
			#Add Unlucky Stat
			Global.player_unlucky_stat += 3
			remove_fthedealer_cards()
			_switch_game_mode(1)
	elif game_mode == 9:
		return_to_overworld()
	elif game_mode == 10:
		var highest_stat = max(
		Global.player_boring_stat,
		Global.player_funny_stat,
		Global.player_unlucky_stat,
		Global.player_lucky_stat
		)

		if highest_stat == Global.player_boring_stat \
		and Global.player_boring_stat > Global.player_funny_stat \
		and Global.player_boring_stat > Global.player_unlucky_stat \
		and Global.player_boring_stat > Global.player_lucky_stat:
			# Boring = 3 Rare Cards
			_switch_game_mode(5)
		else:
			# Funny / Unlucky / Lucky = Back to Overworld
			return_to_overworld()
	elif button_mode == 2:
		choose_seven_value(7)

func _on_tripple_button_3_pressed() -> void:
	if hit_input_locked:
		return
		
	if !dialog_manager.dialog_finished && button_mode != 2:
		return
		
	tripple_button1.disabled = true
	tripple_button2.disabled = true
	tripple_button3.disabled = true
		
	if game_mode == 2:
		#Add Funny Stat
		Global.player_funny_stat += 1
		#Update Dialog
		#await dialog_manager.type_text(dialog_manager._random_funny_line())
		_switch_game_mode(7)
	elif game_mode == 7:
		#HIGHER AND SPAWN CARD
		Global.decision_hi_lo_eq = 2
		_switch_game_mode(8)
	elif button_mode == 2:
		choose_seven_value(8)

func _on_double_button_pressed() -> void:
	if hit_input_locked:
		return
		
	if turn_state == 1 and !player_out and !enemy_out and !double_down_active and !safe_used:
		if card_index > 0:
			double_down_active = true
			
			# Einsatz verdoppeln
			if pot_mood != -1:
				pot_mood *= 2
			if pot_affection != -1:
				pot_affection *= 2
				
			#Update Dialog
			await dialog_manager.type_text_user(dialog_manager._random_doubledown_user_line())
			if randf() < 0.50:
				await dialog_manager.type_text(dialog_manager._random_nervous_line())
			
			status_screen._update_betting_status()
			combat_messages_text.text = "Double Down! Bet doubled, you draw only one more card!"
			await get_tree().create_timer(2).timeout
			combat_messages_text.text = ""
			
			#Add Funny Stat
			#Global.player_funny_stat += 4
			#Update Dialog
			await dialog_manager.type_text(dialog_manager._random_funny_line())

func _on_safe_button_pressed() -> void:
	if hit_input_locked:
		return
		
	if !safe_used and !player_out and !double_down_active:
		if card_index > 0:
			safe_used = true	
			#Reduce Bet
			if pot_mood > 0:
				pot_mood = int(pot_mood / 2)
			if pot_affection > 0:
				pot_affection = int(pot_affection / 2)
				
			#Update Dialog
			await dialog_manager.type_text(dialog_manager._random_disappointed_line())
				
			status_screen._update_betting_status()
			combat_messages_text.text = "Safe! Bet halfed."
			await get_tree().create_timer(2).timeout
			combat_messages_text.text = ""
			
			#Add Boring Stat
			Global.player_boring_stat += 5

func _on_archive_toggle_pressed() -> void:
	archive_open = !archive_open
	
	if archive_open:
		card_archive.show()
		update_card_archive()
	else:
		card_archive.hide()

func show_stat_numbers(moodAmount: int, affectionAmount: int) -> void:
	if moodAmount > 0:
		var bonus_text_popup = bonus_text.instantiate()
		bonus_text_popup.mutation = 999
		bonus_text_popup.rarity = 999
		
		affection_label.add_child(bonus_text_popup)
		
		bonus_text_popup.position = Vector2(-30, 110)
		bonus_text_popup.label.text = "+" + str(moodAmount)
		bonus_text_popup.label.add_theme_color_override("font_color", Color.GREEN)
	if affectionAmount > 0:
		var bonus_text_popup = bonus_text.instantiate()
		bonus_text_popup.mutation = 999
		bonus_text_popup.rarity = 999
		
		affection_label.add_child(bonus_text_popup)
		
		bonus_text_popup.position = Vector2(36, 110)
		bonus_text_popup.label.text = "+" + str(affectionAmount)
		bonus_text_popup.label.add_theme_color_override("font_color", Color.GREEN)
	if moodAmount < 0:
		var bonus_text_popup = bonus_text.instantiate()
		bonus_text_popup.mutation = 999
		bonus_text_popup.rarity = 999
		
		affection_label.add_child(bonus_text_popup)
		
		bonus_text_popup.position = Vector2(-30, 110)
		bonus_text_popup.label.text = str(moodAmount)
		bonus_text_popup.label.add_theme_color_override("font_color", Color.RED)
	if affectionAmount < 0:
		var bonus_text_popup = bonus_text.instantiate()
		bonus_text_popup.mutation = 999
		bonus_text_popup.rarity = 999
		
		affection_label.add_child(bonus_text_popup)
		
		bonus_text_popup.position = Vector2(36, 110)
		bonus_text_popup.label.text = str(affectionAmount)
		bonus_text_popup.label.add_theme_color_override("font_color", Color.RED)

func _init_ui():
	_switch_game_mode(1)

func _switch_game_mode(mode) -> void:
	###COMBAT###
	if mode == 0:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		enemy_healthbar.show()
		player_health.show()
		enemy_health.show()
		enemy_name_tag.show()
		dialog_manager.bonus_field.show()
		status_screen._update_betting_status() #Show Bonus Icons
	
		dialog_manager.dialog_mode = 0
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		overworld_texture.hide()
		
		########## MOVE TO OWN FUNCTION #########################
		spawn_new_enemy()
		
		player_healthbar.max_value = max_health #Set Maximum Healthbar
		player_health.text = str(health) + "/" + str(max_health) + " HP"
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		#########################################################
		
		game_mode = 0
		
	###OVERWORLD###
	if mode == 1:
		dialog_manager.ui_abort = true
		
		dialog_manager.reset_ui()
		
		enemy_healthbar.hide()
		enemy_health.hide()
		enemy_name_tag.hide()
	
		dialog_manager.dialog_mode = 3
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Show Overworld
		overworld.process_mode = Node.PROCESS_MODE_INHERIT
		overworld.show()
		overworld_texture.show()

		game_mode = 1
		
		if enemy != null:
			enemy.queue_free()
			
		dialog_manager.dialog_mode = 3
		
	###HEAL ROOM###
	if mode == 2:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		player_health.show()
		
		dialog_manager.dialog_mode = 4
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		overworld_texture.hide()
		
		player_healthbar.max_value = max_health #Set Maximum Healthbar
		player_health.text = str(health) + "/" + str(max_health) + " HP"
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		
		game_mode = 2
		
	###!EXIT! HEAL ROOM###
	if mode == 3:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		player_health.show()
		
		dialog_manager.dialog_mode = 5
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		
		player_healthbar.max_value = max_health #Set Maximum Healthbar
		player_health.text = str(health) + "/" + str(max_health) + " HP"
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		
		game_mode = 3
		
	###CARD SELECTION###
	if mode == 4:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		player_health.show()
		
		dialog_manager.dialog_mode = 6
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		
		spawn_booster_cards()
		
		game_mode = 4
		
	###CARD INVENTORY###
	if mode == 5:
		dialog_manager.ui_abort = false
		#player_healthbar.hide()
		#player_health.hide()
		
		dialog_manager.dialog_mode = 12
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		card_select_label.text = "Replace a Card in your Deck"
		
		spawn_card_inventory()
		
		game_mode = 5
		
	###LEAVING CARD INVENTORY###
	if mode == 6:
		dialog_manager.ui_abort = false
		#player_healthbar.hide()
		#player_health.hide()
		
		_reset_combat_deck()
		
		dialog_manager.dialog_mode = 7
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		card_select_label.text = ""
		
		game_mode = 6
		
	###GAMBLE ROOM###
	if mode == 7:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		player_health.show()
		
		dialog_manager.dialog_mode = 8
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		
		spawn_fthedealer_card()
		
		game_mode = 7
		
	###GAMBLE ROOM SECOND CARD###
	if mode == 8:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		player_health.show()
		
		spawn_fthedealer_card2()
		
		dialog_manager.dialog_mode = 9
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		
		game_mode = 8
		
	###DANGEER ROOM###
	if mode == 9:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		player_health.show()
		
		dialog_manager.dialog_mode = 10
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld_manager.process_mode = Node.PROCESS_MODE_DISABLED
		overworld_manager.hide()
		overworld_interface.hide()
		overworld_texture.hide()
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		
		#Random Damage
		var damage = randi_range(0, 8)

		health -= damage
		health = max(health, 0)

		player_healthbar.value = health
		player_health.text = str(health) + "/" + str(max_health) + " HP"
		
		#Add Unlucky Stat
		if damage > 5:
			Global.player_unlucky_stat += 3
			
		#Add Lucky Stat
		if damage <= 2:
			Global.player_lucky_stat += 2

		combat_messages_text.text = "You received %d damage!" % damage

		if health <= 0:
			get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
		
		game_mode = 9
		
	###TALK ROOM###
	if mode == 10:
		dialog_manager.ui_abort = false
		player_healthbar.show()
		player_health.show()
		
		dialog_manager.dialog_mode = 11
		dialog_manager._check_dialog_mode() #Update Dialog Mode
		
		#Hide Overworld
		overworld.process_mode = Node.PROCESS_MODE_DISABLED
		overworld.hide()
		overworld_texture.hide()
		
		#Remove Placeholder Texts
		combat_messages_text.text = ""
		combat_messages2_text.text = ""
		
		game_mode = 10
		
		# No Stat
		if Global.player_boring_stat <= 3 \
		and Global.player_funny_stat <= 3 \
		and Global.player_unlucky_stat <= 3 \
		and Global.player_lucky_stat <= 3:
			combat_messages_text.text = ""
			return
		
		var highest_stat = max(
			Global.player_boring_stat,
			Global.player_funny_stat,
			Global.player_unlucky_stat,
			Global.player_lucky_stat
		)
		
		if highest_stat == Global.player_boring_stat:
			max_health -= 6
			if health > max_health:
				health = max_health
			player_healthbar.max_value = max_health
			player_healthbar.value = health
			player_health.text = str(health) + "/" + str(max_health) + " HP"
			combat_messages_text.text = "You lose 6 Max HP but receive 3 [Rare] Cards"
			
			ultra_card_mode = true
			ultra_cards_remaining = 3
			
			Global.player_boring_stat -= 3
			
			#await get_tree().create_timer(5).timeout
			#_switch_game_mode(5)

		elif highest_stat == Global.player_funny_stat:
			funny_talk_stacks += 1
			combat_messages_text.text = "Player Damage Multiplicator increases by +0.5"
			Global.player_funny_stat -= 3

		elif highest_stat == Global.player_unlucky_stat:
			health += 7
			if health > max_health:
				health = max_health
			player_healthbar.value = health
			player_health.text = str(health) + "/" + str(max_health) + " HP"
			combat_messages_text.text = "You heal 7 HP"
			Global.player_unlucky_stat -= 3

		elif highest_stat == Global.player_lucky_stat:
			combat_messages_text.text = "Deciding either Event Node or Danger Node"
			await get_tree().create_timer(6).timeout
			if randf() < 0.5:
				# 50% Heal Node
				_switch_game_mode(2)
			else:
				# 50% Danger Node
				_switch_game_mode(9)
			Global.player_lucky_stat -= 3

###### ALWAYS CALL AFTER DECK IS BEING CHANGED ######
func _reset_combat_deck():
	combat_deck = deck.duplicate(true)
