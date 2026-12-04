@tool
extends Node2D

@export var use_mouse_light: bool = true
@export_range(0.1, 200.0, 0.1, "or_greater") var light_height: float = 50.0

@onready var sprite: Sprite2D = $Sprite2D

func _process(_delta: float) -> void:
	if use_mouse_light:
		var mouse_position := sprite.get_local_mouse_position()
		sprite.material .set_shader_parameter("light_position", Vector3(mouse_position.x, mouse_position.y, light_height))
