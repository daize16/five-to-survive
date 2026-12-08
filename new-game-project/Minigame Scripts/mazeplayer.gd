extends CharacterBody2D

# Initialise global variables
@export var speed: float = 75.0
const JUMP_VELOCITY = -400.0
var last_direction: String = "walk_right"

# Load nodes from the scene
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


# Describes the movement and character animations
func _physics_process(delta: float) -> void:
	var direction = Input.get_vector(
		"walk_left",
		"walk_right",
		"walk_up",
		"walk_down"
	)
	
	if direction.y > 0:
		# Falling: use the previous horizontal direction
		if last_direction == "walk_left" or last_direction == "fly_up_left":
			fallColl()
			sprite.play("fall_down_left")
		else:
			fallColl()
			sprite.play("fall_down_right")
	elif direction.y < 0:
		# Flying upwards
		if direction.x < 0:
			flyColl()
			last_direction = "fly_up_left"
		elif direction.x > 0:
			flyColl()
			last_direction = "fly_up_right"
		sprite.play(last_direction)
	elif direction.x < 0:
		# Walkimg left
		walkColl()
		last_direction = "walk_left"
		sprite.play(last_direction)
	elif direction.x > 0:
		# Walking Right
		walkColl()
		last_direction = "walk_right"
		sprite.play(last_direction)
	else:
		# No movement
		sprite.stop()

	velocity = direction * speed
	move_and_slide()
	
	if get_slide_collision_count() > 0:
		print(get_slide_collision(0).get_collider())

# Changes character collision to fit the flying animation
func flyColl():
	$WalkCollision.disabled = true
	$FlyCollision.disabled = false
	$FallCollision.disabled = true

# Changes character collision to fit the falling animation
func fallColl():
	$WalkCollision.disabled = true
	$FlyCollision.disabled = true
	$FallCollision.disabled = false

# Changes character collision to fit the walking animation
func walkColl():
	$WalkCollision.disabled = false
	$FlyCollision.disabled = true
	$FallCollision.disabled = true
