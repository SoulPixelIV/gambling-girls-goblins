extends TextureRect

@onready var dungeon_viewport = $"../Overworld/SubViewport"
@onready var dungeon = $"../Overworld/SubViewport/Dungeon"
var hovered_tile = null

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func _gui_input(event):
	if event is InputEventMouseMotion:
		var hit = raycast_tile(event.position)

		if not hit.is_empty():
			var collider = hit["collider"]
			var tile = collider.get_parent()

			var grid_position = tile.get_meta("grid_position")

			if dungeon.is_valid_move(grid_position):
				if tile != hovered_tile:
					if hovered_tile != null:
						hovered_tile.set_highlight(false)

					hovered_tile = tile
					hovered_tile.set_highlight(true)
			else:
				if hovered_tile != null:
					hovered_tile.set_highlight(false)
					hovered_tile = null
		else:
			if hovered_tile != null:
				hovered_tile.set_highlight(false)
				hovered_tile = null
	#MOUSE CLICK
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			var hit = raycast_tile(event.position)

			if not hit.is_empty():
				var collider = hit["collider"]
				var tile = collider.get_parent()

				var grid_position = tile.get_meta("grid_position")

				if dungeon.is_valid_move(grid_position):
					dungeon.move_player(grid_position)
				
func raycast_tile(local_mouse_position: Vector2) -> Dictionary:
	var camera = dungeon_viewport.get_camera_3d()

	# Mausposition auf SubViewport umrechnen
	var normalized_position = local_mouse_position / size
	var viewport_position = normalized_position * Vector2(dungeon_viewport.size)

	# 3D-Strahl durch die Kamera erzeugen
	var ray_origin = camera.project_ray_origin(viewport_position)
	var ray_direction = camera.project_ray_normal(viewport_position)

	var query = PhysicsRayQueryParameters3D.create(
		ray_origin,
		ray_origin + ray_direction * 1000.0
	)

	query.collision_mask = 1

	#Check collision
	var world = camera.get_world_3d()
	var space_state = world.direct_space_state

	return space_state.intersect_ray(query)
