extends Control

const GAME_SCENE := "res://main.tscn"
const CHARS_PER_SECOND := 20.0

const STORY := """You have been poisoned.

Identify your poison from the list in the book.

Look in the cupboards in the cabin, and in the garden, for the ingredients to brew an antidote.

Find them all before time runs out."""

@onready var story: Label = $Story
@onready var play_button: Button = $PlayButton
@onready var settings_button: Button = $SettingsButton
@onready var settings_menu: Control = $SettingsMenu

var _tween: Tween

func _ready() -> void:
	story.text = STORY
	story.visible_ratio = 0.0          # start with nothing shown
	play_button.hide()
	play_button.pressed.connect(_start_game)

	_tween = create_tween()
	_tween.tween_property(story, "visible_ratio", 1.0, STORY.length() / CHARS_PER_SECOND)
	_tween.finished.connect(_show_button)

func _show_button() -> void:
	play_button.show()
	# the intro can finish while Settings is open, leave focus in the menu
	if not settings_menu.visible:
		play_button.grab_focus()

func _on_settings_visibility_changed() -> void:
	# only settings controls respond while the menu is open
	play_button.disabled = settings_menu.visible
	settings_button.disabled = settings_menu.visible
	if not settings_menu.visible:
		#return keyboard focus to the button that opened the menu
		settings_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	#menu input doesn't skip the text behind it
	if settings_menu.visible:
		return

	# click or press a key to skip the typing
	var pressed: bool = (event is InputEventMouseButton or event is InputEventKey) and event.pressed
	if pressed and story.visible_ratio < 1.0:
		_tween.kill()                  # stop the animation so it can't fire again
		story.visible_ratio = 1.0
		_show_button()
		get_viewport().set_input_as_handled()

func _start_game() -> void:
	IntroMusic.stop()
	get_tree().change_scene_to_file(GAME_SCENE)
	
