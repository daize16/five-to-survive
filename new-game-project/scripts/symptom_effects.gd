extends Camera2D

@export var shakiness_enabled := false
@export var max_shake := 5.0
@export var start_at := 0.2
@export_range(0.05, 1.0, 0.05) var sloth_speed := 0.35
@export_range(0.1, 30.0, 0.1) var sloth_end_gap := 4.0
var sloth_enabled := false
var freezing_enabled := false
var fainting_enabled := false
var twitching_enabled := false
var weakness_enabled := false

@onready var twitch_timer: Timer = $TwitchTimer
@onready var sloth_gap_timer: Timer = $SlothGapTimer
@onready var sloth_slow_timer: Timer = $SlothSlowTimer
@onready var sloth_start_gap := sloth_gap_timer.wait_time
@onready var run_timer: Timer = $"../RunTimer"
@onready var cupboard_popup: CanvasLayer = $"../CupboardPopup"
@onready var nausea_tint: ColorRect = $"../HUD/NauseaTint"
@onready var blindness_tint: ColorRect = $"../HUD/BlindnessTint"
@onready var fainting_blackout: ColorRect = $"../HUD/FaintingBlackout"
@onready var fainting_blur: ColorRect = $"../HUD/FaintingBlur"
@onready var fainting_animation: AnimationPlayer = $"../HUD/FaintingAnimation"
@onready var fainting_timer: Timer = $FaintingTimer
var dizziness_enabled := false
@onready var dizziness_timer: Timer = $DizzinessTimer

func _process(_delta: float) -> void:
	var progress = 1.0 - run_timer.time_left / run_timer.wait_time
	var intensity = symptom_intensity(progress) #general variable i made to scale the effects customised over time!
	if nausea_tint.visible:
		nausea_tint.color.a = intensity * 0.28
	if blindness_tint.visible:
		var blindness_material = blindness_tint.material as ShaderMaterial
		blindness_material.set_shader_parameter("intensity", intensity * 0.95)
		blindness_material.set_shader_parameter("radius", 0.65 - intensity * 0.40)

	if not fainting_enabled or intensity <= 0.0:
		fainting_timer.stop()
		fainting_animation.stop()
		fainting_blackout.color.a = 0.0
		fainting_blur.hide()
	elif fainting_timer.is_stopped() and not fainting_animation.is_playing():
		var gap = randf_range(12.0, 18.0) - intensity * 6.0
		fainting_timer.start(gap)

	if not twitching_enabled or intensity <= 0.0:
		twitch_timer.stop()
	elif twitch_timer.is_stopped():
		var gap = randf_range(4.0, 7.0) - intensity * 2.0
		twitch_timer.start(gap)

	var snowflakes = get_node_or_null("../HUD/FreezingSnowflakes")
	if snowflakes != null:
		snowflakes.update_freezing(freezing_enabled, intensity)

	var movement_multiplier = 1.0
	if freezing_enabled:
		movement_multiplier = 1.0 - intensity * 0.20

	if not sloth_enabled:
		sloth_gap_timer.stop()
		sloth_slow_timer.stop()
	elif not sloth_slow_timer.is_stopped():
		movement_multiplier = sloth_speed
	elif sloth_gap_timer.is_stopped():
		var gap = sloth_start_gap - (sloth_start_gap - sloth_end_gap) * intensity
		sloth_gap_timer.start(gap)
		
	if weakness_enabled and GameState.held_item != "":
		movement_multiplier = movement_multiplier * 0.65

	var player = get_node_or_null("../Actors/Player")
	if player != null:
		player.symptom_speed_multiplier = movement_multiplier
		if not dizziness_enabled:
			dizziness_timer.stop()
			player.controls_reversed = false
		elif dizziness_timer.is_stopped():
			var waiting_time = run_timer.time_left - run_timer.wait_time / 2.0
			if progress >= 0.5:
				waiting_time = randf_range(12.0, 18.0) - intensity * 6.0
			dizziness_timer.start(waiting_time)

	var shake_offset := Vector2.ZERO

	if shakiness_enabled:
		var shake_progress = maxf(progress - start_at, 0.0) / (1.0 - start_at)
		var gentle_shake = 0.22 * sqrt(shake_progress)
		var late_shake = 0.78 * pow(shake_progress, 5.0)
		var strength = (gentle_shake + late_shake) * max_shake
		shake_offset = Vector2(
			randf_range(-strength, strength),
			randf_range(-strength, strength)
		)

	offset = shake_offset
	cupboard_popup.offset = -shake_offset

func symptom_intensity(progress: float) -> float:
	# returns a general value to use for all symtpoms
	var seconds = progress * 300.0

	if seconds < 15.0:
		return 0.0
	if seconds < 30.0:
		var part = (seconds - 15.0) / 15.0
		return part * 0.25
	if seconds < 240.0:
		var part = (seconds - 30.0) / 210.0
		return 0.25 + part * 0.25

	var last_minute = (seconds - 240.0) / 60.0
	return 0.50 + last_minute * 0.50

func _on_fainting_timer_timeout() -> void:
	if fainting_enabled:
		fainting_animation.play("fainting")


func _on_sloth_gap_timer_timeout() -> void:
	if sloth_enabled:
		sloth_slow_timer.start()


func _on_dizziness_timer_timeout() -> void:
	var player = $"../Actors/Player"
	if not dizziness_enabled or player.controls_reversed:
		player.controls_reversed = false
	else:
		player.controls_reversed = true
		dizziness_timer.start(3.0) #maybe i will change this length after testing
	


func _on_twitch_timer_timeout() -> void:
	if twitching_enabled:
		$"../Actors/Player/TwitchAnimation".play("twitch")
