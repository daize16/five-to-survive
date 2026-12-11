extends Camera2D

# These times count up from the start of the run
# Twitching starts at 15 seconds but its bubble can only show from 40 seconds
const DIZZINESS_START_SECONDS := 90.0
const HEARING_VOICES_START_SECONDS := 85.0
const HALLUCINATIONS_START_SECONDS := 10.0
const TWITCH_START_SECONDS := 15.0
const TWITCH_HINT_START_SECONDS := 40.0
const FREEZING_HINT_START_SECONDS := 20.0
const TWITCH_NORMAL_PACE_SECONDS := 120.0
const NAUSEA_MIN_ALPHA := 0.06 # Keeps a bit of a green tint visible from the start

# Freezing slow speed is a multiplier so 0.35 means 35% of normal speed
@export var shakiness_enabled := false
@export var max_shake := 2.0
@export_range(0.0, 300.0, 1.0) var shake_start_seconds := 5.0
@export var minigame_layer: CanvasLayer
@export_range(0.05, 1.0, 0.05) var freezing_slow_speed := 0.35
@export_range(0.1, 30.0, 0.1) var freezing_end_gap := 4.0


# Each gap range gives the shortest and longest wait before another whisper
# As symptoms get stronger the waits get shorter and the whispers last longer
@export_group("Hearing Voices", "voices_")
@export var voices_early_gap := Vector2(18.0, 24.0)
@export var voices_late_gap := Vector2(5.0, 8.0)
@export_range(0.1, 10.0, 0.1) var voices_early_duration := 1.2
@export_range(0.1, 10.0, 0.1) var voices_late_duration := 2.4

# 1.0 is full strength, typing games temporarily set this to 0.3 for easier typing
var shake_multiplier := 1.0

# The main scene sets these flags from the current illness
var freezing_enabled := false
var fainting_enabled := false
var _has_fainted := false # Separates the first fainting delay from the later gaps
var twitching_enabled := false
var hallucinations_enabled := false

@onready var twitch_timer: Timer = $TwitchTimer
@onready var freezing_gap_timer: Timer = $FreezingGapTimer
@onready var freezing_slow_timer: Timer = $FreezingSlowTimer
@onready var freezing_start_gap := freezing_gap_timer.wait_time #Saves the starting gap before timer is changed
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
@onready var snowflakes = get_node_or_null("../HUD/SymptomOverlay/FreezingSnowflakes")
@onready var player_node = get_node_or_null("../Actors/Player")
@onready var speech_bubble: SpeechBubble = $"../Actors/Player/SpeechBubble"

#Freezing symtpom
func set_freezing(enabled: bool) -> void:
	freezing_enabled = enabled
	if enabled:
		# Start the first slowdown straight away using the same function as later slowdowns
		_on_freezing_gap_timer_timeout()
	else:
		# Cancel the wait for the next slowdown
		freezing_gap_timer.stop()
		if not freezing_slow_timer.is_stopped():
			# End the current slowdown and clear its bubble
			freezing_slow_timer.stop()
			_on_freezing_slow_timer_timeout()

func _process(_delta: float) -> void:
	# The timer counts down but symptom start times count up from zero
	# Dividing by the total time gives progress from 0 to 1
	var seconds_since_start := run_timer.wait_time - run_timer.time_left
	var progress := seconds_since_start / run_timer.wait_time
	var intensity = symptom_intensity(progress) #General variable made to scale ALL the effects same amount as each other over time

	# Start hallucinations 10 seconds into gameplay
	var show_hallucinations := hallucinations_enabled and not run_timer.is_stopped() and seconds_since_start >= HALLUCINATIONS_START_SECONDS
	ghost.update_hallucinations(show_hallucinations, intensity)

	#Green nausea tint on screen for nausea symptom
	if nausea_tint.visible:
		# Keep the tint at least 6% opaque until the intensity makes it stronger
		nausea_tint.color.a = maxf(NAUSEA_MIN_ALPHA, intensity * 0.28)

	# Clear the blackout and blur as well as stopping the timer and animation
	# This matters if fainting gets turned off while the screen is still dark
	if not fainting_enabled:
		_has_fainted = false
		fainting_timer.stop()
		fainting_animation.stop()
		fainting_blackout.color.a = 0.0
		fainting_blur.hide()
	elif fainting_timer.is_stopped() and not fainting_animation.is_playing():
		# Wait 28 to 34 seconds before the first animation
		# The animation starts fading 2 seconds in so the first fade begins at 30 to 36 seconds
		# After the player recovers wait 35 to 50 seconds before starting another animation
		var gap := randf_range(35.0, 50.0) if _has_fainted else randf_range(28.0, 34.0)
		fainting_timer.start(gap)

	# Start the first twitch once the player can see it, the timer handles repeats
	if not twitching_enabled:
		twitch_timer.stop()
	elif seconds_since_start >= TWITCH_START_SECONDS and twitch_timer.is_stopped() and not run_timer.is_stopped() and not get_tree().paused:
		# The timeout function starts the timer for each twitch after this one
		_on_twitch_timer_timeout()

	# Pass the current intensity to the snowflakes
	if snowflakes != null:
		snowflakes.update_freezing(freezing_enabled, intensity)

	# Use normal walking speed unless freezing is active
	var movement_multiplier = 1.0
	if freezing_enabled:
		# The general slowdown grows from normal speed to 80% of normal speed
		movement_multiplier = 1.0 - intensity * 0.20
		if not freezing_slow_timer.is_stopped():
			# Use the stronger slowdown while the short timer is running
			movement_multiplier = minf(movement_multiplier, freezing_slow_speed)
		elif freezing_gap_timer.is_stopped():
			# After the short slowdown ends start the wait for the next one
			# Lerp moves from the starting gap towards the shorter end gap as intensity increases
			freezing_gap_timer.start(lerpf(freezing_start_gap, freezing_end_gap, intensity))

	#Player controls are switched direction for dizziness symptom
	if player_node != null:
		player_node.symptom_speed_multiplier = movement_multiplier
		if not dizziness_enabled:
			dizziness_timer.stop()
			player_node.controls_reversed = false
		elif dizziness_timer.is_stopped():
			# The first reversal is 90 seconds into the run which is 3:30 on the countdown
			# If the start time has already passed then reverse the controls straight away.
			var wait := DIZZINESS_START_SECONDS - seconds_since_start
			if wait <= 0.0:
				_on_dizziness_timer_timeout()
			else:
				dizziness_timer.start(wait)

	# Start at zero so the camera returns to normal when shaking is turned off
	var shake_offset := Vector2.ZERO

	if shakiness_enabled and seconds_since_start >= shake_start_seconds:
		var seconds_to_ramp_up := maxf(run_timer.wait_time - shake_start_seconds, 1.0)
		var shake_progress := clampf((seconds_since_start - shake_start_seconds) / seconds_to_ramp_up, 0.0, 1.0)
		# Start at 10% strength and square progress so the shake builds more slowly at first
		var strength := lerpf(max_shake * 0.1, max_shake, shake_progress * shake_progress)
		if PlayerSettings.options["intense_shaking"]:
			# Pick a new offset in both directions each frame to make the camera jitter
			shake_offset = Vector2(
				randf_range(-strength, strength),
				randf_range(-strength, strength)
			)
		else:
			# TAU is one full cycle so dividing the time by 4 gives one smooth sway every 4 seconds
			var sway_angle := seconds_since_start * TAU / 4.0
			var max_sway_distance := minf(strength, 1.5)
			shake_offset.x = sin(sway_angle) * max_sway_distance

	# Scale the final movement so both intense shaking and gentle sway are reduced
	shake_offset *= shake_multiplier
	offset = shake_offset
	# Moving the camera right makes the room look like it moves left
	# Move the separate canvas layers the same way as the room
	cupboard_popup.offset = -shake_offset
	minigame_layer.offset = -shake_offset

func symptom_intensity(progress: float) -> float:
	# Turn the fraction of the run back into seconds using the five minute run length
	var seconds = progress * 300.0

	# Keep the shared intensity at zero for the first 15 seconds
	if seconds < 15.0:
		return 0.0
	if seconds < 30.0:
		# Part goes from 0 to 1 over 15 seconds so intensity goes from 0 to 0.25
		var part = (seconds - 15.0) / 15.0
		return part * 0.25
	if seconds < 240.0:
		# Spread the next 0.25 across 210 seconds so the middle of the run builds more slowly
		var part = (seconds - 30.0) / 210.0
		return 0.25 + part * 0.25

	# Go from half intensity to full intensity in the last minute
	var last_minute = (seconds - 240.0) / 60.0
	return 0.50 + last_minute * 0.50

func _on_fainting_timer_timeout() -> void:
	if fainting_enabled:
		# Use the longer wait after this faint and let the animation handle the blackout and fall
		_has_fainted = true
		fainting_animation.play("fainting")


func _on_freezing_gap_timer_timeout() -> void:
	if freezing_enabled:
		freezing_slow_timer.start()
		# Let the player feel the early slowdowns before giving the text clue
		var elapsed := run_timer.wait_time - run_timer.time_left
		if not run_timer.is_stopped() and elapsed >= FREEZING_HINT_START_SECONDS:
			speech_bubble.set_active_line(SpeechBubble.ActiveHint.FREEZING, "I’m… so cold…")


func _on_freezing_slow_timer_timeout() -> void:
	# Clear the cold bubble as soon as the stronger slowdown ends
	speech_bubble.set_active_line(SpeechBubble.ActiveHint.FREEZING, "")


func _on_dizziness_timer_timeout() -> void:
	if player_node == null:
		return
	if not dizziness_enabled:
		player_node.controls_reversed = false
		return

	# Changing controls_reversed also shows or clears the bubble in player.gd
	player_node.controls_reversed = not player_node.controls_reversed
	if player_node.controls_reversed:
		# The next timeout restores normal controls after 3 seconds
		dizziness_timer.start(3.0)
	else:
		# Once the controls are normal pick a random wait and shorten it as intensity increases
		var progress := 1.0 - run_timer.time_left / run_timer.wait_time
		dizziness_timer.start(randf_range(12.0, 18.0) - symptom_intensity(progress) * 6.0)


func set_hearing_voices(enabled: bool) -> void:
	# Clear the old timer and audio before setting up the first whisper
	hearing_voices_timer.stop()
	hearing_voices_sound.stop()
	if enabled:
		hearing_voices_timer.start(HEARING_VOICES_START_SECONDS)


func _on_hearing_voices_timer_timeout() -> void:
	var progress := 1.0 - run_timer.time_left / run_timer.wait_time
	var intensity := symptom_intensity(progress)

	# Use the same timer for the whisper and the gap before the next one
	if hearing_voices_sound.playing:
		# End this whisper and pick a wait between the current min and max
		hearing_voices_sound.stop()
		var gap := voices_early_gap.lerp(voices_late_gap, intensity)
		hearing_voices_timer.start(randf_range(gap.x, gap.y))
	else:
		# Play from a random point so the player hears different parts of the recording
		# Leave enough audio for the whole whisper and a small buffer
		var duration := lerpf(voices_early_duration, voices_late_duration, intensity)
		var last_start := maxf(0.0, hearing_voices_sound.stream.get_length() - duration - 0.05)
		hearing_voices_sound.play(randf_range(0.0, last_start))
		$"../HUD".say("Am I hearing things?")
		hearing_voices_timer.start(duration)


func _on_twitch_timer_timeout() -> void:
	if twitching_enabled:
		$"../Actors/Player/TwitchAnimation".play("twitch")
		var elapsed := run_timer.wait_time - run_timer.time_left
		# Let the player see early twitches before giving them the text clue
		if elapsed >= TWITCH_HINT_START_SECONDS:
			$"../HUD".say("I can't stop twitching!")
		# Add extra time between early twitches so they are less frequent at the start
		# The extra time reaches zero after 2 minutes and intensity still shortens the normal gap
		var early_gap := 10.0 * maxf(0.0, 1.0 - elapsed / TWITCH_NORMAL_PACE_SECONDS)
		var progress := elapsed / run_timer.wait_time
		twitch_timer.start(randf_range(4.0, 7.0) - symptom_intensity(progress) * 2.0 + early_gap)
