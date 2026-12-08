extends Control

const GAME_SCENE := "res://main.tscn"
const CHARS_PER_SECOND := 10.0

const STORY := """Game Developers:
Rosie Levene
Dwaraka Vivekanandan
Philippa Othen

Tools:
Godot Game Engine
Pixabay Sound Effects"""

@onready var story: Label = $Credits
@onready var replayButton: Button = $ReplayButton

var _tween: Tween

func _ready() -> void:
	story.text = STORY
	story.visible_ratio = 0.0          # start with nothing shown
	replayButton.hide()
	replayButton.pressed.connect(_start_game)

	_tween = create_tween()
	_tween.tween_property(story, "visible_ratio", 1.0, STORY.length() / CHARS_PER_SECOND)
	_tween.finished.connect(_show_button)

func _show_button() -> void:
	replayButton.show()
	replayButton.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	# Click or press a key to skip the typing
	var pressed: bool = (event is InputEventMouseButton or event is InputEventKey) and event.pressed
	if pressed and story.visible_ratio < 1.0:
		_tween.kill()                  # stop the animation so it can't fire again
		story.visible_ratio = 1.0
		_show_button()
		get_viewport().set_input_as_handled()

func _start_game() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)
