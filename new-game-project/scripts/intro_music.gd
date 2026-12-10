extends AudioStreamPlayer

@export var fade_seconds := 1.0

@onready var full_volume := volume_linear

var fade: Tween

func play_intro() -> void:
	# Returning to the menu cancels any fade that is still running.
	if fade:
		fade.kill()
		fade = null
	volume_linear = full_volume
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
