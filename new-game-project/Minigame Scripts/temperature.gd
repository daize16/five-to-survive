extends Minigame

# Initialise global variables
var hightemp: bool
var lowtemp: bool
var target_temperature: float
var temp_options: Array

# Loads nodes from the scene
@onready var thermometer = $Node2D/AnimatedSprite2D
@onready var winLabel = $WinLabel
@onready var label = $Label
@onready var incorrectInput = $IncorrectInput

# Randomly selects a temperature and renders the thermometer increasing
func _start() -> void:
	hightemp = GameState.hightemp
	lowtemp = GameState.lowtemp
	randomize()
	# Selects temperature based on whether the user has high/low temp
	if hightemp:
		target_temperature = randi_range(38, 42) / 2.0
	elif lowtemp:
		target_temperature = randi_range(4, 14) / 2.0
	else:
		target_temperature = randi_range(29, 37) / 2.0
	temp_options = [target_temperature]
	
	while temp_options.size() < 4:
		var new_temp = randi_range(24, 42) / 2.0
		if new_temp not in temp_options:
			temp_options.append(new_temp)
	
	var buttons = $GridContainer.get_children()
	temp_options.shuffle()
	
	#Selects 4 distinct temperatures to be options for the player to guess
	for x in range(0,4):
		buttons[x].text = str(temp_options[x]) + "°C"
		buttons[x].disabled = true
	
	if lowtemp and not hightemp:
		# Plays slower thermometer if low temp
		thermometer.play("temp_low")
		var target_frame = int((target_temperature) * 2)
		while thermometer.frame < target_frame:
			await get_tree().process_frame
		thermometer.pause()
	else:
		thermometer.play("temp_always")
		await thermometer.animation_finished
		
		thermometer.play("temp_dep")
		
		var target_frame = int((target_temperature - 12) * 2)
		
		while thermometer.frame < target_frame:
			await get_tree().process_frame
		
		thermometer.pause()
	
	# Allows buttons to be pressed
	for button in buttons:
		button.disabled = false

# Checks the selected temperature is correct
func checkAnswer(button):
	if _done or button.disabled:
		return
	if button.text == str(target_temperature) + "°C":
		# Runs win condition
		winLabel.text = "Correct"
		if lowtemp:
			label.text = "You have a low temperature!"
		elif hightemp:
			label.text = "You have a high temperature!"
		else:
			label.text = "Your temperature is normal!"
		win(1.0)
	else:
		# Plays time penalty and resets the thermometer
		playIncorrectSound()
		var buttons = $GridContainer.get_children()
		for option in buttons:
			option.disabled = true
		winLabel.text = "Incorrect! Time Penalty"
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "3"
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "2"
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "1"
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "Go!"
		await get_tree().create_timer(0.5).timeout
		winLabel.text = ""
		for option in buttons:
			option.disabled = false

# Runs when button 1 is clicked on
func _on_button_1_pressed() -> void:
	checkAnswer($GridContainer/Button1)

# Runs when button 2 is clicked on
func _on_button_2_pressed() -> void:
	checkAnswer($GridContainer/Button2)

# Runs when button 3 is clicked on
func _on_button_3_pressed() -> void:
	checkAnswer($GridContainer/Button3)

# Runs when button 4 is clicked on
func _on_button_4_pressed() -> void:
	checkAnswer($GridContainer/Button4)

# Plays incorrect sound for an incorrect answer given
func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()
