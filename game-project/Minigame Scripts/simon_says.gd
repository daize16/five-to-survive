extends Minigame

# Initialise global variables
var simonSaysOrder = [0,0,0,0]
var round = 1
var butPress = 0

# Loads nodes from the scene
@onready var button1 = $GridContainer/Button1 
@onready var button2 = $GridContainer/Button2
@onready var button3 = $GridContainer/Button3 
@onready var button4 = $GridContainer/Button4 
@onready var label = $FeedbackLabel
@onready var yellowBeep = $YellowBeep
@onready var blueBeep = $BlueBeep
@onready var greenBeep = $GreenBeep
@onready var redBeep = $RedBeep
@onready var incorrectInput = $IncorrectInput

# Selects sequence and deactivates the buttons
func _start() -> void:
	disableButtons()
	for x in range(0,4):
		simonSaysOrder[x] = randi_range(1,4)
	playRound()

# Displays the sequence by lighting up the buttons
func playRound():
	if round == 5:
		# Runs win condition
		label.text = "Correct!"
		win()
		return
	await get_tree().create_timer(0.5).timeout
	for x in range(0, round):
		await get_tree().create_timer(0.5).timeout
		disableButtons()
		var curButton = whichBut(x)
		curButton.modulate = Color(2, 2, 2, 1)
		# Show the symbol for the same time as the colour in the sequence.
		if PlayerSettings.options["visibility_aids"]:
			flashIcon(curButton, 0.6)
		await get_tree().create_timer(0.6).timeout
		curButton.modulate = Color(1,1,1,1)

		
	# Allows the player to click the buttons now that the sequence is over
	enableButtons()

# Checks that the player has clicked the correct button
func checkBut(butNum):
	if simonSaysOrder[butPress] == butNum:
		# Runs correct condition
		butPress += 1
		if round == butPress:
			round += 1
			butPress = 0
			await playRound()
	else:
		# Resets round counter and displays incorrect message
		playIncorrectSound()
		disableButtons()
		label.text = "Incorrect!"
		await get_tree().create_timer(1.0).timeout
		label.text = ""
		round = 1
		butPress = 0
		await playRound()

# Determines which button is being played in the order and plays the correct sound
func whichBut(index):
	if simonSaysOrder[index] == 1:
		playGreenSound()
		return button1
	elif simonSaysOrder[index] == 2:
		playBlueSound()
		return button2
	elif simonSaysOrder[index] == 3:
		playYellowSound()
		return button3
	else:
		playRedSound()
		return button4

# Turns off all the buttons while the sequence is being shown
func disableButtons():
	button1.disabled = true
	button2.disabled = true
	button3.disabled = true
	button4.disabled = true

# Turns on all the buttons once the sequence has been shown
func enableButtons():
	button1.disabled = false
	button2.disabled = false
	button3.disabled = false
	button4.disabled = false

func flashIcon(button, time):
	button.get_child(0).show()
	await get_tree().create_timer(time).timeout
	button.get_child(0).hide()
	
# Runs when button 1 is clicked on
# Each button also flashes its symbol briefly when the player presses it.
func _on_button_1_pressed() -> void:
	if PlayerSettings.options["visibility_aids"]:
		flashIcon(button1, 0.3)
	playGreenSound()
	checkBut(1)

# Runs when button 2 is clicked on
func _on_button_2_pressed() -> void:
	if PlayerSettings.options["visibility_aids"]:
		flashIcon(button2, 0.3)
	playBlueSound()
	checkBut(2)

# Runs when button 3 is clicked on
func _on_button_3_pressed() -> void:
	if PlayerSettings.options["visibility_aids"]:
		flashIcon(button3, 0.3)
	playYellowSound()
	checkBut(3)

# Runs when button 4 is clicked on
func _on_button_4_pressed() -> void:
	if PlayerSettings.options["visibility_aids"]:
		flashIcon(button4, 0.3)
	playRedSound()
	checkBut(4)

# Plays beep sound for when the yellow button is clicked on
func playYellowSound():
	yellowBeep.play()
	await get_tree().create_timer(0.1).timeout
	yellowBeep.stop()

# Plays beep sound for when the blue button is clicked on
func playBlueSound():
	blueBeep.play()
	await get_tree().create_timer(0.1).timeout
	blueBeep.stop()

# Plays beep sound for when the green button is clicked on
func playGreenSound():
	greenBeep.play()
	await get_tree().create_timer(0.1).timeout
	greenBeep.stop()

# Plays beep sound for when the red button is clicked on
func playRedSound():
	redBeep.play()
	await get_tree().create_timer(0.1).timeout
	redBeep.stop()

# Plays incorrect sound for an incorrect button press
func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()
