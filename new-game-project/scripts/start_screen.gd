extends Control

const GAME_SCENE := "res://main.tscn"  

const STORY := """You wake up in a witch's cabin.

You have been poisoned.

Look in the cupboards in the cabin, and in the garden, for the ingredients to brew an antidote.

Find them all before time runs out."""

@onready var story: Label = $Story
@onready var play_button: Button = $PlayButton

func _ready() -> void:
	$Title.text = "Five to Survive"
	story.text = STORY
	story.visible_ratio = 70.0
	play_button.hide()
	play_button.pressed.connect(_start_game)

	# Typewriter effect: about 40 characters per second
	var tween := create_tween()
	tween.tween_property(story, "visible_ratio", 1.0, STORY.length() / 40.0)
	tween.finished.connect(_show_button)

func _show_button() -> void:
	play_button.show()
	play_button.grab_focus()

func _unhandled_input(event: InputEvent) -> void:
	# Click or press a key to skip the typing
	var skip: bool = event is InputEventMouseButton and event.pressed \
			or event is InputEventKey and event.pressed
	if skip and story.visible_ratio < 1.0:
		story.visible_ratio = 1.0
		_show_button()
		get_viewport().set_input_as_handled()

func _start_game() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)
