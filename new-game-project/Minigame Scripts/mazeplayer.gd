extends CharacterBody2D


@export var speed: float = 75.0
const JUMP_VELOCITY = -400.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
var last_direction: String = "walk_right"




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
		if direction.x < 0:#
			flyColl()
			last_direction = "fly_up_left"
		elif direction.x > 0:
			flyColl()
			last_direction = "fly_up_right"
		sprite.play(last_direction)
	elif direction.x < 0:
		walkColl()
		last_direction = "walk_left"
		sprite.play(last_direction)
	elif direction.x > 0:
		walkColl()
		last_direction = "walk_right"
		sprite.play(last_direction)
	else:
		sprite.stop()
	
	velocity = direction * speed
	move_and_slide()
	
	if get_slide_collision_count() > 0:
		print(get_slide_collision(0).get_collider())

func flyColl():
	$WalkCollision.disabled = true
	$FlyCollision.disabled = false
	$FallCollision.disabled = true
	
func fallColl():
	$WalkCollision.disabled = true
	$FlyCollision.disabled = true
	$FallCollision.disabled = false

func walkColl():
	$WalkCollision.disabled = false
	$FlyCollision.disabled = true
	$FallCollision.disabled = true
