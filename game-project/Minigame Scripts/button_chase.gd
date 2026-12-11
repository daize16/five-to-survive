extends Minigame

# Initialise global variables
var clicksNeeded = 10
var clicksAt = 0

# Load nodes from the scene
@export var buttonOptions: Array[Texture2D] = []
@onready var progressBar = $ProgressBar
@onready var resultLabel = $Label
@onready var buttonToChase = $ColorRect/ButtonChased
@onready var popNoise = $PopNoise

# Randomly picks an image, sets up the progress bar and starts the button moving 
func _start() -> void:
	progressBar.value = 0
	var ingredient_id = GameState.current_ingredient_id
	buttonToChase.texture_normal = load("res://assets/ingredients/" + str(ingredient_id) + ".png")
	buttonToChase.modulate = Color(1.5,1.5,1.5)
	move_button()

# Moves the button once its pressed and checks win condition
func _on_button_chased_pressed() -> void:
	playSound()
	clicksAt += 1
	progressBar.value = float(clicksAt) / clicksNeeded * 100
	if clicksAt < clicksNeeded:
		move_button()
	else:
		resultLabel.text = "Correct!"
		win()

# Plays bubble pop sound for clicking on the button
func playSound():
	popNoise.play(0.1)
	await get_tree().create_timer(0.3).timeout
	popNoise.stop()

# Randomly moves the button 
func move_button() -> void:
	var screen_size = $ColorRect.size
	var button_size = buttonToChase.size
	
	var random_x = randf_range(0, screen_size.x - button_size.x)
	var random_y = randf_range(0, screen_size.y - button_size.y)

	buttonToChase.position = Vector2(random_x, random_y)
