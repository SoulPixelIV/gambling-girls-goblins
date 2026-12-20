extends Node3D

var hover_speed := 2.0
var hover_height := 0.3
var start_position_y := 0.0
var time := 0.0

func _ready() -> void:
	start_position_y = position.y

func _process(delta: float) -> void:
	time += delta

	position.y = start_position_y + sin(time * hover_speed) * hover_height

	rotation.y += delta
