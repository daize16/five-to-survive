extends Control

const GAME_SCENE := "res://start_screen.tscn"
const MAIN_MENU := "res://menu_screen.tscn"
const CHARS_PER_SECOND := 10.0

const CREDITS := """Game Developers:
Rosie Levene
Dwaraka Vivekanandan
Philippa Othen

Tools:
Godot Game Engine
Godot Shaders
Pixabay Sound Effects"""

@export var typewriter_start_seconds := 0.0

@onready var credits: Label = $Credits
@onready var replayButton: Button = $ReplayButton
@onready var menuButton: Button = $MenuButton
@onready var typewriter: AudioStreamPlayer = $Typewriter

var _done := false
var _tween: Tween

func _ready() -> void:
	get_tree().paused = false
	typewriter.play(typewriter_start_seconds)
	credits.text = CREDITS
	credits.visible_ratio = 0.0 # start with nothing shown
	replayButton.hide()
	menuButton.hide()

	_tween = create_tween()
	_tween.tween_property(credits, "visible_ratio", 1.0, CREDITS.length() / CHARS_PER_SECOND)
	_tween.finished.connect(_show_buttons)
	await _tween.finished
	_go()

func _go() -> void:
	_done = true
	typewriter.stop()
	
func _show_buttons() -> void:
	replayButton.show()
	menuButton.show()
	replayButton.grab_focus()
	menuButton.grab_focus()

func _on_menu_button_pressed() -> void:
	get_tree().change_scene_to_file(MAIN_MENU)


func _on_replay_button_pressed() -> void:
	get_tree().change_scene_to_file(GAME_SCENE)
