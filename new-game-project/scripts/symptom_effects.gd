extends Camera2D

const DIZZINESS_START_SECONDS := 90.0
const HEARING_VOICES_START_SECONDS := 85.0
const TWITCH_START_SECONDS := 15.0
const TWITCH_HINT_START_SECONDS := 40.0
const TWITCH_NORMAL_PACE_SECONDS := 120.0
const NAUSEA_MIN_ALPHA := 0.06

@export var shakiness_enabled := false
@export var max_shake := 2.0
@export_range(0.0, 300.0, 1.0) var shake_start_seconds := 5.0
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
var hallucinations_start_seconds := 0.0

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
@onready var speech_bubble: SpeechBubble = $"../Actors/Player/SpeechBubble"

func set_freezing(enabled: bool) -> void:
	freezing_enabled = enabled
	if enabled:
		_on_freezing_gap_timer_timeout()
	else:
		freezing_gap_timer.stop()
		if not freezing_slow_timer.is_stopped():
			freezing_slow_timer.stop()
			_on_freezing_slow_timer_timeout()

func _process(_delta: float) -> void:
	var seconds_since_start := run_timer.wait_time - run_timer.time_left
	var progress := seconds_since_start / run_timer.wait_time
	var intensity = symptom_intensity(progress) #general variable i made to scale the effects customised over time!
	ghost.update_hallucinations(hallucinations_enabled and seconds_since_start >= hallucinations_start_seconds, intensity)
	if nausea_tint.visible:
		# Start with a visible tint and let the usual intensity catch up.
		nausea_tint.color.a = maxf(NAUSEA_MIN_ALPHA, intensity * 0.28)

	if not fainting_enabled:
		_has_fainted = false
		fainting_timer.stop()
		fainting_animation.stop()
		fainting_blackout.color.a = 0.0
		fainting_blur.hide()
	elif fainting_timer.is_stopped() and not fainting_animation.is_playing():
		# The two-second lead-in puts the first fade at 0:30–0:36.
		var gap := randf_range(35.0, 50.0) if _has_fainted else randf_range(28.0, 34.0)
		fainting_timer.start(gap)

	# Start the first twitch once the player can see it. The timer handles repeats.
	if not twitching_enabled:
		twitch_timer.stop()
	elif seconds_since_start >= TWITCH_START_SECONDS and twitch_timer.is_stopped() and not run_timer.is_stopped() and not get_tree().paused:
		_on_twitch_timer_timeout()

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
	var player = get_node_or_null("../Actors/Player")
	if player != null:
		player.symptom_speed_multiplier = movement_multiplier
		if not dizziness_enabled:
			dizziness_timer.stop()
			player.controls_reversed = false
		elif dizziness_timer.is_stopped():
			# Start the first spell with 3:30 left, then use the usual random gaps.
			var wait := DIZZINESS_START_SECONDS - seconds_since_start
			if wait <= 0.0:
				_on_dizziness_timer_timeout()
			else:
				dizziness_timer.start(wait)

	var shake_offset := Vector2.ZERO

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
		speech_bubble.set_active_line("I’m… so cold…")


func _on_freezing_slow_timer_timeout() -> void:
	speech_bubble.set_active_line("")


func _on_dizziness_timer_timeout() -> void:
	var player = $"../Actors/Player"
	if not dizziness_enabled:
		player.controls_reversed = false
		return

	player.controls_reversed = not player.controls_reversed
	# The player updates the dizziness bubble when the controls change.
	if player.controls_reversed:
		dizziness_timer.start(3.0)
	else:
		var progress := 1.0 - run_timer.time_left / run_timer.wait_time
		dizziness_timer.start(randf_range(12.0, 18.0) - symptom_intensity(progress) * 6.0)


func set_hearing_voices(enabled: bool) -> void:
	hearing_voices_timer.stop()
	hearing_voices_sound.stop()
	if enabled:
		hearing_voices_timer.start(HEARING_VOICES_START_SECONDS)


func _on_hearing_voices_timer_timeout() -> void:
	var progress := 1.0 - run_timer.time_left / run_timer.wait_time
	var intensity := symptom_intensity(progress)

	# use the same timer for the whisper and the gap before the next one
	if hearing_voices_sound.playing:
		hearing_voices_sound.stop()
		var gap := voices_early_gap.lerp(voices_late_gap, intensity)
		hearing_voices_timer.start(randf_range(gap.x, gap.y))
	else:
		# Pick a start point with enough audio left for the whole whisper.
		var duration := lerpf(voices_early_duration, voices_late_duration, intensity)
		var last_start := maxf(0.0, hearing_voices_sound.stream.get_length() - duration - 0.05)
		hearing_voices_sound.play(randf_range(0.0, last_start))
		$"../HUD".say("Am I hearing things?")
		hearing_voices_timer.start(duration)


func _on_twitch_timer_timeout() -> void:
	if twitching_enabled:
		$"../Actors/Player/TwitchAnimation".play("twitch")
		var elapsed := run_timer.wait_time - run_timer.time_left
		if elapsed >= TWITCH_HINT_START_SECONDS:
			$"../HUD".say("I can't stop twitching!")
		# Give early twitches more breathing room, then return to the usual gap.
		var early_gap := 10.0 * maxf(0.0, 1.0 - elapsed / TWITCH_NORMAL_PACE_SECONDS)
		var progress := elapsed / run_timer.wait_time
		twitch_timer.start(randf_range(4.0, 7.0) - symptom_intensity(progress) * 2.0 + early_gap)
