extends Minigame

# Initialise global variables
var checkingSame = false;
var curMatch;
var count: int = 0;
var showing_wrong_pair := false

# Loads nodes from the scene
@onready var buttons =  $GridContainer.get_children()
@onready var click = $Click
@onready var incorrectInput = $IncorrectInput


# Sets up the game and randomly arranges the images
func _start() -> void:
	for i in range(buttons.size()):
		buttons[i].set_meta("image_id", (i / 2))
		buttons[i].set_meta("matched", false)
	
	buttons.shuffle()

	for button in buttons:
		$GridContainer.remove_child(button)
		$GridContainer.add_child(button)
	
	# Scale the grid from its centre so the larger cards stay centred.
	if PlayerSettings.options["visibility_aids"]:
		$GridContainer.pivot_offset = $GridContainer.size / 2
		$GridContainer.scale = Vector2(1.5, 1.5)

# Checks whether two images match
func checkMatch(newMatch):
	if _done or showing_wrong_pair or newMatch.disabled:
		return
	
	if checkingSame == false: 
		# Selects the image to check
		curMatch = newMatch
		curMatch.modulate = Color(1.4, 1.4, 1.4)
		checkingSame = true
	elif newMatch == curMatch:
		# Deselects the image if its been pressed twice
		curMatch.modulate = Color(1,1,1)
		checkingSame = false
		curMatch = null
	else:
		var curImageID = curMatch.get_meta("image_id")
		var newImageID = newMatch.get_meta("image_id")
		if curImageID == newImageID:
			# Hides and disables two matching images
			playClickSound()
			curMatch.modulate = Color.TRANSPARENT
			newMatch.modulate = Color.TRANSPARENT
			curMatch.set_meta("matched", true)
			newMatch.set_meta("matched", true)
			curMatch.disabled = true
			newMatch.disabled = true
			count += 1
		else:
			# Wait for this pair to reset before accepting another click.
			showing_wrong_pair = true
			playIncorrectSound()
			$Label.text = "Wrong!"
			newMatch.disabled = true
			curMatch.disabled = true
			await get_tree().create_timer(1).timeout
			newMatch.disabled = false
			curMatch.disabled = false
			$Label.text = ""
			curMatch.modulate = Color(1, 1, 1)
			showing_wrong_pair = false
		if count == 8:
			# Runs winning condition
			$Label.text = "Correct!"
			win()
		curMatch = null
		checkingSame = false

# Plays click sound for swapping two images
func playClickSound():
	click.play()
	await get_tree().create_timer(0.3).timeout
	click.stop()

# Plays incorrect sound for an incorrect match
func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()


# Runs when button 1 is clicked on
func _on_button_1_pressed() -> void:
	checkMatch($GridContainer/Button1)

# Runs when button 2 is clicked on
func _on_button_2_pressed() -> void:
	checkMatch($GridContainer/Button2)

# Runs when button 3 is clicked on
func _on_button_3_pressed() -> void:
	checkMatch($GridContainer/Button3)

# Runs when button 4 is clicked on
func _on_button_4_pressed() -> void:
	checkMatch($GridContainer/Button4)

# Runs when button 5 is clicked on
func _on_button_5_pressed() -> void:
	checkMatch($GridContainer/Button5)

# Runs when button 6 is clicked on
func _on_button_6_pressed() -> void:
	checkMatch($GridContainer/Button6)

# Runs when button 7 is clicked on
func _on_button_7_pressed() -> void:
	checkMatch($GridContainer/Button7)

# Runs when button 8 is clicked on
func _on_button_8_pressed() -> void:
	checkMatch($GridContainer/Button8)

# Runs when button 9 is clicked on
func _on_button_9_pressed() -> void:
	checkMatch($GridContainer/Button9)

# Runs when button 10 is clicked on
func _on_button_10_pressed() -> void:
	checkMatch($GridContainer/Button10)

# Runs when button 11 is clicked on
func _on_button_11_pressed() -> void:
	checkMatch($GridContainer/Button11)

# Runs when button 12 is clicked on
func _on_button_12_pressed() -> void:
	checkMatch($GridContainer/Button12)

# Runs when button 13 is clicked on
func _on_button_13_pressed() -> void:
	checkMatch($GridContainer/Button13)

# Runs when button 14 is clicked on
func _on_button_14_pressed() -> void:
	checkMatch($GridContainer/Button14)

# Runs when button 15 is clicked on
func _on_button_15_pressed() -> void:
	checkMatch($GridContainer/Button15)

# Runs when button 16 is clicked on
func _on_button_16_pressed() -> void:
	checkMatch($GridContainer/Button16)
