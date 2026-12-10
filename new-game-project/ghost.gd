extends Sprite2D

# Hallucinations become active after 15 seconds, so the first ghost appears at about 20.
const FIRST_APPEARANCE_DELAY := 5.0

#time between ghost appearences + durations (ramps up during the game)
#values chosen by iterating on them during testing
@export var early_gap := 18.0
@export var late_gap := 5.0
@export var early_duration := 2.0
@export var late_duration := 5.0
# Skip the quiet intro so the whisper is audible during early, short crossings.
@export var ghost_sound_start_seconds := 1.3

@onready var appearance_timer: Timer = $AppearanceTimer
@onready var ghost_sound: AudioStreamPlayer2D = $GhostSound
@onready var ghost_sound_volume := ghost_sound.volume_linear

var _active := false
var _intensity := 0.0
var _drift: Tween

#controlling whether ghost should be showing or not and for how long
func update_hallucinations(enabled: bool, intensity: float) -> void:
	_intensity = clampf(intensity, 0.0, 1.0)
	var should_be_active := enabled and _intensity > 0.0

	if should_be_active == _active:
		return

	_active = should_be_active

	if _active:
		appearance_timer.start(FIRST_APPEARANCE_DELAY)
	else:
		appearance_timer.stop()
		ghost_sound.stop()
		if _drift != null:
			_drift.kill()
			_drift = null
		hide()


#choose gap between ghost appearence using timer
func _schedule_appearance() -> void:
	var gap := lerpf(early_gap, late_gap, _intensity)
	appearance_timer.start(gap * randf_range(0.8, 1.2))


#when it is time for ghost to appear, this function is called
func _on_appearance_timer_timeout() -> void:
	var screen := get_viewport_rect().size

	#pick a direction and two heights once per appearance
	#it will float between them
	var start_x := screen.x * 0.12
	var end_x := screen.x * 0.88
	if randf() < 0.5:
		start_x = screen.x * 0.88
		end_x = screen.x * 0.12

	position = Vector2(start_x, randf_range(screen.y * 0.2, screen.y * 0.8))
	var destination := Vector2(end_x, randf_range(screen.y * 0.2, screen.y * 0.8))

	#calculate how long ghost shows before it disappears off again fading out
	var duration := lerpf(early_duration, late_duration, _intensity)
	var fade_time := minf(0.35, duration / 2.0)
	var peak_opacity := 0.55
	
	#controls how see through the ghost is (invisible so it can fade in)
	modulate.a = 0.0
	show()

	# The sound is a child of the ghost, so it follows the same path.
	ghost_sound.volume_linear = 0.0
	ghost_sound.play(ghost_sound_start_seconds)

	#movement, fade in and delayed fade out share one timeline
	#a tween changes the value slowly over time
	_drift = create_tween().set_parallel(true)
	_drift.tween_property(self, "position", destination, duration)
	_drift.tween_property(self, "modulate:a", peak_opacity, fade_time)
	_drift.tween_property(self, "modulate:a", 0.0, fade_time)\
		.from(peak_opacity).set_delay(duration - fade_time)
	# Fade the whisper in and out with the sprite.
	_drift.tween_property(ghost_sound, "volume_linear", ghost_sound_volume, fade_time)
	_drift.tween_property(ghost_sound, "volume_linear", 0.0, fade_time)\
		.from(ghost_sound_volume).set_delay(duration - fade_time)
	_drift.finished.connect(_finish_appearance)

#hide ghost after an appearance
func _finish_appearance() -> void:
	ghost_sound.stop()
	hide()
	_drift = null
	_schedule_appearance()
