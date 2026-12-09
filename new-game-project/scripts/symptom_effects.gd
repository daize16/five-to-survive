extends Camera2D

@export var shakiness_enabled := false
@export var max_shake := 2.0
@export_range(0.0, 300.0, 1.0) var shake_start_seconds := 45.0
@export var minigame_layer: CanvasLayer
@export_range(0.05, 1.0, 0.05) var freezing_slow_speed := 0.35
@export_range(0.1, 30.0, 0.1) var freezing_end_gap := 4.0

@export_group("Hearing Voices", "voices_")
@export var voices_early_gap := Vector2(18.0, 24.0)
@export var voices_late_gap := Vector2(5.0, 8.0)
@export_range(0.1, 10.0, 0.1) var voices_early_duration := 1.2
@export_range(0.1, 10.0, 0.1) var voices_late_duration := 2.4

# 1.0 is full strength, typing games temporarily set this to 0.3 for easier typing
var shake_multiplier := 1.0

var freezing_enabled := false
var fainting_enabled := false
var _has_fainted := false
var twitching_enabled := false
var hallucinations_enabled := false

@onready var twitch_timer: Timer = $TwitchTimer
@onready var freezing_gap_timer: Timer = $FreezingGapTimer
@onready var freezing_slow_timer: Timer = $FreezingSlowTimer
@onready var freezing_start_gap := freezing_gap_timer.wait_time
@onready var run_timer: Timer = $"../RunTimer"
@onready var cupboard_popup: CanvasLayer = $"../CupboardPopup"
@onready var nausea_tint: ColorRect = $"../HUD/SymptomOverlay/NauseaTint"
@onready var fainting_blackout: ColorRect = $"../HUD/SymptomOverlay/FaintingBlackout"
@onready var fainting_blur: ColorRect = $"../HUD/SymptomOverlay/FaintingBlur"
@onready var fainting_animation: AnimationPlayer = $"../HUD/FaintingAnimation"
@onready var fainting_timer: Timer = $FaintingTimer
var dizziness_enabled := false
@onready var dizziness_timer: Timer = $DizzinessTimer
@onready var hearing_voices_timer: Timer = $HearingVoicesTimer
@onready var hearing_voices_sound: AudioStreamPlayer = $HearingVoicesSound
@onready var ghost = $"../HUD/SymptomOverlay/Ghost"

func _process(_delta: float) -> void:
	var progress = 1.0 - run_timer.time_left / run_timer.wait_time
	var intensity = symptom_intensity(progress) #general variable i made to scale the effects customised over time!
	ghost.update_hallucinations(hallucinations_enabled, intensity)
	if nausea_tint.visible:
		nausea_tint.color.a = intensity * 0.28

	if not fainting_enabled or intensity <= 0.0:
		_has_fainted = false
		fainting_timer.stop()
		fainting_animation.stop()
		fainting_blackout.color.a = 0.0
		fainting_blur.hide()
	elif fainting_timer.is_stopped() and not fainting_animation.is_playing():
		var gap = randf_range(12.0, 18.0) - intensity * 6.0
		# Keep the first spell early, then leave more time between spells.
		if _has_fainted:
			gap *= 1.25
		fainting_timer.start(gap)

	if not twitching_enabled or intensity <= 0.0:
		twitch_timer.stop()
	elif twitch_timer.is_stopped():
		var gap = randf_range(4.0, 7.0) - intensity * 2.0
		twitch_timer.start(gap)

	var snowflakes = get_node_or_null("../HUD/SymptomOverlay/FreezingSnowflakes")
	if snowflakes != null:
		snowflakes.update_freezing(freezing_enabled, intensity)

	var movement_multiplier = 1.0
	if freezing_enabled:
		movement_multiplier = 1.0 - intensity * 0.20
		if not freezing_slow_timer.is_stopped():
			movement_multiplier = minf(movement_multiplier, freezing_slow_speed)
		elif freezing_gap_timer.is_stopped():
			freezing_gap_timer.start(lerpf(freezing_start_gap, freezing_end_gap, intensity))
	else:
		freezing_gap_timer.stop()
		freezing_slow_timer.stop()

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
	var seconds_since_start := run_timer.wait_time - run_timer.time_left

	if shakiness_enabled and seconds_since_start >= shake_start_seconds:
		var seconds_to_ramp_up := maxf(run_timer.wait_time - shake_start_seconds, 1.0)
		var shake_progress := clampf((seconds_since_start - shake_start_seconds) / seconds_to_ramp_up, 0.0, 1.0)
		# Start at 10% strength and build gradually to the usual maximum.
		var strength := lerpf(max_shake * 0.1, max_shake, shake_progress * shake_progress)
		# Choose either the original random shake or a softer horizontal sway.
		if PlayerSettings.options["intense_shaking"]:
			shake_offset = Vector2(
				randf_range(-strength, strength),
				randf_range(-strength, strength)
			)
		else:
			# TAU is one full cycle the sway completes every four seconds
			var sway_angle := seconds_since_start * TAU / 4.0
			var max_sway_distance := minf(strength, 1.5)
			shake_offset.x = sin(sway_angle) * max_sway_distance

	# scale the final movement so both intense shaking and gentle sway are reduced
	shake_offset *= shake_multiplier
	offset = shake_offset
	cupboard_popup.offset = -shake_offset
	# The minigame is on its own layer, so give it the same motion as the room.
	minigame_layer.offset = -shake_offset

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
		_has_fainted = true
		fainting_animation.play("fainting")


func _on_freezing_gap_timer_timeout() -> void:
	if freezing_enabled:
		freezing_slow_timer.start()
		$"../HUD".flash("I'm... so... cold", freezing_slow_timer.wait_time)


func _on_dizziness_timer_timeout() -> void:
	var player = $"../Actors/Player"
	if not dizziness_enabled:
		player.controls_reversed = false
		return

	player.controls_reversed = not player.controls_reversed
	$"../HUD".show_dizziness()
	if player.controls_reversed:
		dizziness_timer.start(3.0)


func set_hearing_voices(enabled: bool) -> void:
	hearing_voices_timer.stop()
	hearing_voices_sound.stop()
	$"../HUD".set_hearing_voices_hint(false)
	if enabled:
		hearing_voices_timer.start(randf_range(voices_early_gap.x, voices_early_gap.y))


func _on_hearing_voices_timer_timeout() -> void:
	var progress := 1.0 - run_timer.time_left / run_timer.wait_time
	var intensity := symptom_intensity(progress)

	# use the same timer for the whisper and the gap before the next one
	if hearing_voices_sound.playing:
		hearing_voices_sound.stop()
		$"../HUD".set_hearing_voices_hint(false)
		var gap := voices_early_gap.lerp(voices_late_gap, intensity)
		hearing_voices_timer.start(randf_range(gap.x, gap.y))
	else:
		var last_start := maxf(0.0, hearing_voices_sound.stream.get_length() - 0.05)
		hearing_voices_sound.play(randf_range(0.0, last_start))
		$"../HUD".set_hearing_voices_hint(true)
		hearing_voices_timer.start(lerpf(voices_early_duration, voices_late_duration, intensity))


func _on_twitch_timer_timeout() -> void:
	if twitching_enabled:
		$"../Actors/Player/TwitchAnimation".play("twitch")
