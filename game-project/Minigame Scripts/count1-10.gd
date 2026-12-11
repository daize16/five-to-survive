extends Minigame

# Initialise global variables
var numArray: Array = ["1","2","3","4","5","6","7","8","9","10"]
var count: int = 1
var buttons: Array

# Loads nodes from the scene
@onready var winLabel = $Label
@onready var buttonPress = $ButtonPress
@onready var incorrectInput = $IncorrectInput

# Shuffles the order of the buttons
func _start() -> void:
	buttons = $GridContainer.get_children()
	numArray.shuffle()
	for x in range(0, buttons.size()):
		buttons[x].text = numArray[x]
	
	# Enlarge the buttons and their background around their own centres.
	if PlayerSettings.options["visibility_aids"]:
		$GridContainer.pivot_offset = $GridContainer.size / 2
		$ColorRect.pivot_offset = $ColorRect.size / 2
		$GridContainer.scale = Vector2(1.75, 1.75)
		$ColorRect.scale = Vector2(1.4, 1.4)
		
# Checks the players input order is correct
func check_button(curButton):
	# Ensures the function won't run if already completed
	if _done or curButton.disabled:
		return

	playButtonSound()
	
	if curButton.text == str(count):
		# Increases the next number to be clicked
		count += 1
		curButton.modulate = Color(0.0, 0.57, 0.121, 1.0)
		curButton.disabled = true
	else:
		# Resets the board
		count = 1
		playIncorrectSound()
		curButton.modulate = Color(0.841, 0.0, 0.0, 1.0)
		await get_tree().create_timer(1.0).timeout
		for button in buttons:
			button.modulate = Color.WHITE
			button.disabled = false
	if count == 11:
		# Runs the win condition
		winLabel.text = "Correct!"
		win()

# Plays button press sound for clicking on a button
func playButtonSound():
	buttonPress.play(0.75)
	await get_tree().create_timer(0.3).timeout
	buttonPress.stop()

# Plays negative sound for clicking the wrong button
func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()

# Run when button 1 is pressed
func _on_button_1_pressed() -> void:
	check_button(buttons[0])

# Run when button 2 is pressed
func _on_button_2_pressed() -> void:
	check_button(buttons[1])

# Run when button 3 is pressed
func _on_button_3_pressed() -> void:
	check_button(buttons[2])

# Run when button 4 is pressed
func _on_button_4_pressed() -> void:
	check_button(buttons[3])

# Run when button 5 is pressed
func _on_button_5_pressed() -> void:
	check_button(buttons[4])

# Run when button 6 is pressed
func _on_button_6_pressed() -> void:
	check_button(buttons[5])

# Run when button 7 is pressed
func _on_button_7_pressed() -> void:
	check_button(buttons[6])

# Run when button 8 is pressed
func _on_button_8_pressed() -> void:
	check_button(buttons[7])

# Run when button 9 is pressed
func _on_button_9_pressed() -> void:
	check_button(buttons[8])

# Run when button 10 is pressed
func _on_button_10_pressed() -> void:
	check_button(buttons[9])
