class_name Minigame
extends Control

signal finished(success: bool)

@export var time_limit := 0     # 0 = no limit. Editable per minigame in the Inspector

# marks if a minigame needs the player to type an answer
@export var uses_typing := false
@export var needs_2d_physics := false

var _done := false
@onready var close_button: Button = preload("res://minigame_close_button.tscn").instantiate()

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(close_button)
	close_button.pressed.connect(lose)

	if time_limit > 0.0:
		get_tree().create_timer(time_limit).timeout.connect(lose)
	_start()

func _input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return

	# esc should still close the game while playe is typing an answer
	var close_shortcut = close_button.shortcut
	if close_shortcut and close_shortcut.matches_event(event):
		get_viewport().set_input_as_handled()
		lose()

# Each minigame overrides this instead of _ready()
func _start() -> void:
	pass

func win(delay := 0.6) -> void:
	if _done:
		return
	_done = true
	close_button.disabled = true
	await get_tree().create_timer(delay).timeout
	finished.emit(true)

func lose() -> void:
	if _done:
		return
	_done = true
	close_button.disabled = true
	finished.emit(false)
