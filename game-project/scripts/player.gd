extends CharacterBody2D

@export var speed: float = 100.0

#walks slower in pond
@export var pond_area: Area2D

# footsteps change where the floorboards meet the grass
@export var garden_start_x := 336.0
@export_range(0.05, 1.0, 0.01) var footstep_fade_seconds := 0.16

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var feet_detector: Area2D = $FeetDetector

@onready var wood_steps: AudioStreamPlayer2D = $WoodSteps
@onready var grass_steps: AudioStreamPlayer2D = $GrassSteps
@onready var pond_steps: AudioStreamPlayer2D = $PondSteps

#fading footsteps volume
@onready var wood_volume := wood_steps.volume_linear
@onready var grass_volume := grass_steps.volume_linear
@onready var pond_volume := pond_steps.volume_linear

var screen_size: Vector2
var facing := "right"
var symptom_speed_multiplier := 1.0
var controls_reversed := false:
	set(reversed):
		if controls_reversed == reversed:
			return
		controls_reversed = reversed
		# The dizziness bubble lasts exactly as long as the reversed controls.
		$SpeechBubble.set_active_line(SpeechBubble.ActiveHint.DIZZINESS, "I feel so dizzy!" if reversed else "")


func _ready() -> void:
	add_to_group("player")
	screen_size = get_viewport_rect().size


func _physics_process(delta: float) -> void:
	if not $GetUpTimer.is_stopped():
		update_footsteps(false, delta)
		return

	var direction := Input.get_vector("walk_left", "walk_right", "walk_up", "walk_down")
	if controls_reversed:
		direction = direction * -1

	if direction != Vector2.ZERO:
		if abs(direction.x) >= abs(direction.y):
			facing = "right" if direction.x > 0 else "left"
		else:
			facing = "down" if direction.y > 0 else "up"
		sprite.play("walk_" + facing)
	else:
		sprite.stop()

	var on_pond := pond_area != null and pond_area.overlaps_area(feet_detector)
	var terrain_multiplier := 0.3 if on_pond else 1.0
	velocity = direction * speed * symptom_speed_multiplier * terrain_multiplier
	move_and_slide()

	position = position.clamp(Vector2.ZERO, screen_size)

	# keep playing while a movement key is held even against a wall
	var movement_held := (
		Input.is_action_pressed("walk_left")
		or Input.is_action_pressed("walk_right")
		or Input.is_action_pressed("walk_up")
		or Input.is_action_pressed("walk_down")
	)
	update_footsteps(movement_held, delta, on_pond)


func fall_over() -> void:
	sprite.stop()
	sprite.rotation_degrees = 90
	velocity = Vector2.ZERO
	$GetUpTimer.start()


func get_up() -> void:
	sprite.rotation_degrees = 0
	$GetUpTimer.stop()


func update_footsteps(movement_held: bool, delta: float, on_pond := false) -> void:
	#the grass starts at x=336, different sounds for walking on floorboards vs grass
	var on_grass := global_position.x >= garden_start_x
	update_step_loop(wood_steps, movement_held and not on_grass, wood_volume, 0.0, delta)
	update_step_loop(grass_steps, movement_held and on_grass, grass_volume, 0.0, delta)
	update_step_loop(pond_steps, movement_held and on_pond, pond_volume, 0.0, delta)


func update_step_loop(
	sound: AudioStreamPlayer2D, wanted: bool, full_volume: float, loop_start: float, delta: float
) -> void:
	if wanted and not sound.playing:
		# start quietly at a random point inside this sound loop
		var last_start := maxf(0.0, sound.stream.get_length() - 0.05)
		sound.volume_linear = 0.0
		sound.play(randf_range(minf(loop_start, last_start), last_start))

	if not sound.playing:
		return

	# fade toward the full volume while walking or silence otherwise
	var target_volume := full_volume if wanted else 0.0
	var volume_change := full_volume * delta / footstep_fade_seconds
	sound.volume_linear = move_toward(sound.volume_linear, target_volume, volume_change)

	if not wanted and is_zero_approx(sound.volume_linear):
		sound.stop()
