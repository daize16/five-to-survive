extends AudioStreamPlayer

@export var fade_seconds := 1.0
@export_range(0.0, 1.0) var click_music_volume := 0.5

@onready var full_volume := volume_linear
@onready var menu_click = $MenuClick

var fade: Tween

func play_intro() -> void:
	# Returning to the menu cancels any fade that is still running.
	if fade:
		fade.kill()
		fade = null
	volume_linear = full_volume * click_music_volume if menu_click.playing else full_volume
	if not playing:
		play()

func fade_out() -> void:
	if not playing or fade:
		return

	fade = create_tween()
	fade.tween_property(self, "volume_linear", 0.0, fade_seconds)
	fade.tween_callback(_finish_fade)

func _finish_fade() -> void:
	stop()
	volume_linear = full_volume
	fade = null

func _on_menu_click_started() -> void:
	if playing and fade == null:
		volume_linear = full_volume * click_music_volume

func _on_menu_click_finished() -> void:
	if playing and fade == null:
		volume_linear = full_volume
