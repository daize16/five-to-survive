
extends Control

const GAME_SCENE := "res://main.tscn"
const CHARS_PER_SECOND := 20.0
const HOLD_AFTER_TEXT := 2.0

const STORY := """You wake up alone in an abandoned cabin. You have been poisoned.

Identify your poison from the list in the book.

Look in the cupboards in the cabin, and in the garden, for the ingredients to brew an antidote.

You have five minutes to survive."""

@onready var story: Label = $Story

var _tween: Tween
var _done := false

func _ready() -> void:
	story.text = STORY
	story.visible_ratio = 0.0
	_run()

func _run() -> void:
	_tween = create_tween()
	_tween.tween_property(story, "visible_ratio", 1.0, STORY.length() / CHARS_PER_SECOND)
	_tween.tween_interval(HOLD_AFTER_TEXT)
	_tween.tween_property(story, "modulate:a", 0.0, 0.8)
	await _tween.finished
	_go()

func _go() -> void:
	_done = true
	GameState.play_wake_intro = true        # tells main.tscn to open the eyes
	get_tree().change_scene_to_file(GAME_SCENE)

# Click or press a key to skip
func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if (event is InputEventMouseButton or event is InputEventKey) and event.pressed:
		get_viewport().set_input_as_handled()
		_tween.kill()
		_go()

func _start_game() -> void:
	IntroMusic.stop()
	get_tree().change_scene_to_file(GAME_SCENE)
