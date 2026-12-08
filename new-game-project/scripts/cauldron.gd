extends Sprite2D

@export var highlight_color := Color(1.3, 1.18, 0.9, 1.0)

@onready var normal_color := self_modulate

func _process(_delta: float) -> void:
	var nearby := GameState.player_is_near(global_position)
	var hovered := is_pixel_opaque(get_local_mouse_position())
	# highlight when player is near/hovering mouse over
	self_modulate = normal_color * highlight_color if nearby and hovered else normal_color
