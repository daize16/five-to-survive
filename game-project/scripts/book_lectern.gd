extends Area2D

signal clicked

@export var highlight_color := Color(1.3, 1.18, 0.9, 1.0)

@onready var sprite: Sprite2D = $Sprite2D
@onready var hover_label: Label = $HoverLabel
# remember the starting colour so the highlight can be undone
@onready var normal_color := sprite.self_modulate

var _player_near := false
var _is_hovered := false

func _process(_delta: float) -> void:
	# only update when the player walks into or out of range
	var nearby := GameState.player_is_near(global_position)
	if _player_near != nearby:
		_player_near = nearby
		_update_hover()

func _unhandled_input(event: InputEvent) -> void:
	# ignore anything that isn't a left click
	if not (event is InputEventMouseButton and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	# ignore clicks that miss the lectern
	if not sprite.get_rect().has_point(sprite.make_input_local(event).position):
		return

	get_viewport().set_input_as_handled()
	clicked.emit()

# hovering over the lectern

func _on_mouse_entered() -> void:
	_is_hovered = true
	_update_hover()

func _on_mouse_exited() -> void:
	_is_hovered = false
	_update_hover()

func _update_hover() -> void:
	# the name shows when the mouse is over it or the player is close
	hover_label.visible = _is_hovered or _player_near
	hover_label.text = "Book of Common Ailments" + ("\nClick to read" if _player_near else "")

	# only highlight when the player is close and the mouse is over it
	var highlighted := _is_hovered and _player_near
	sprite.self_modulate = normal_color * highlight_color if highlighted else normal_color
	if highlighted:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
	else:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
