extends Area2D

signal clicked

@onready var sprite: Sprite2D = $Sprite2D
@onready var hover_label: Label = $HoverLabel

var _player_near := false
var _is_hovered := false

func _ready() -> void:
	input_pickable = true
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	hover_label.hide()

func _process(_delta: float) -> void:
	var nearby := GameState.player_is_near(global_position)
	if _player_near != nearby:
		_player_near = nearby
		_update_hover()

func _on_mouse_entered() -> void:
	_is_hovered = true
	_update_hover()

func _on_mouse_exited() -> void:
	_is_hovered = false
	_update_hover()

func _update_hover() -> void:
	hover_label.visible = _is_hovered or _player_near
	hover_label.text = "Reference Book\nClick to read" if _player_near else "Reference Book\nWalk closer"
	if _is_hovered and _player_near:
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)
		sprite.modulate = Color("fff0ce")
	else:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		sprite.modulate = Color.WHITE

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if not sprite.get_rect().has_point(sprite.make_input_local(event).position):
		return

	get_viewport().set_input_as_handled()
	clicked.emit()
