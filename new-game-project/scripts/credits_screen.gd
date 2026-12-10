extends Control

const GAME_SCENE := "res://start_screen.tscn"
const MAIN_MENU := "res://menu_screen.tscn"
const CHARS_PER_SECOND := 10.0

const STORY := """Game Developers:
Rosie Levene
Dwaraka Vivekanandan
Philippa Othen

Tools:
Godot Game Engine
Godot Shaders
Pixabay Sound Effects"""

@onready var story: Label = $Credits
@onready var replayButton: Button = $ReplayButton
@onready var menuButton: Button = $MenuButton

var _tween: Tween

func _ready() -> void:
	story.text = STORY
	story.visible_ratio = 0.0          # start with nothing shown
	replayButton.hide()
	menuButton.hide()

	_tween = create_tween()
	_tween.tween_property(story, "visible_ratio", 1.0, STORY.length() / CHARS_PER_SECOND)
	_tween.finished.connect(_show_buttons)

func _show_buttons() -> void:
	replayButton.show()
	menuButton.show()
	replayButton.grab_focus()
	menuButton.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	# Click or press a key to skip the typing
	var pressed: bool = (event is InputEventMouseButton or event is InputEventKey) and event.pressed
	if pressed and story.visible_ratio < 1.0:
		IntroMusic.menu_click.play_click()
		_tween.kill()                  # stop the animation so it can't fire again
		story.visible_ratio = 1.0
		_show_buttons()
		get_viewport().set_input_as_handled()


func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU)


func _on_replay_button_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)
