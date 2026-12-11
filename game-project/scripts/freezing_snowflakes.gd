extends Control

@export var snowflake_scene: PackedScene
#time between snowflakes showing up based on testing feedback iterations
@export var slow_interval := 4.5
@export var fast_interval := 0.8

var spawn_interval := 4.5

@onready var timer: Timer = $SpawnTimer

#snowflakes show up on screen, intensifying over time, when player has freezing symptom
#(along with slowed movement speed) 

func update_freezing(active: bool, intensity: float) -> void:
	# colder = flakes show up more often
	var range_size = slow_interval - fast_interval
	spawn_interval = slow_interval - range_size * intensity

	if active == visible:
		return

	visible = active
	if active:
		# Show the first flake immediately, then use the normal spawn interval.
		_on_spawn_timer_timeout()
	else:
		timer.stop()
		clear_flakes()


#remove snowflakes
func clear_flakes() -> void:
	for child in get_children():
		if child is TextureRect:
			child.queue_free()


func _on_spawn_timer_timeout() -> void:
	var flake = snowflake_scene.instantiate()

	# make sure whole flake on screen
	var max_x = max(0, size.x - flake.size.x)
	var max_y = max(0, size.y - flake.size.y)
	flake.position = Vector2(randf_range(0, max_x), randf_range(0, max_y)).round()

	add_child(flake)
	timer.start(spawn_interval)
