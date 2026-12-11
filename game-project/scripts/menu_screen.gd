extends Control

const START_SCREEN := "res://start_screen.tscn"
const CREDITS := "res://credits_screen.tscn"
const CHARS_PER_SECOND := 20.0

@onready var play_button: Button = $PlayButton
@onready var settings_button: Button = $SettingsButton
@onready var settings_menu: Control = $SettingsMenu


func _ready() -> void:
	IntroMusic.play_intro()

# to play game
func _on_play_button_pressed() -> void:
	IntroMusic.menu_click.play_click()
	get_tree().change_scene_to_file(START_SCREEN) 

# view credits
func _on_credits_pressed() -> void:
	IntroMusic.menu_click.play_click()
	get_tree().change_scene_to_file(CREDITS)

# quit game
func _on_quit_game_pressed() -> void:
	get_tree().paused = true
	IntroMusic.menu_click.play_click()
	await IntroMusic.menu_click.click_finished
	get_tree().quit()
