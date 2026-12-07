extends Minigame

var simonSaysOrder = [0,0,0,0]
var round = 1
var butPress = 0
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

# Called when the node enters the scene tree for the first time.
func _start() -> void:
	disableButtons()
	for x in range(0,4):
		simonSaysOrder[x] = randi_range(1,4)
	playRound()
	
	
	
func playRound():
	if round == 5:
		label.text = "Won!"
		win()
		return
	await get_tree().create_timer(0.5).timeout
	for x in range(0, round):
		await get_tree().create_timer(0.5).timeout
		disableButtons()
		var curButton = whichBut(x)
		curButton.modulate = Color(2, 2, 2, 1)
		await get_tree().create_timer(0.6).timeout
		curButton.modulate = Color(1,1,1,1)
	enableButtons()


func checkBut(butNum):
	if simonSaysOrder[butPress] == butNum:
		butPress += 1
		if round == butPress:
			round += 1
			butPress = 0
			await playRound()
	else:
		playIncorrectSound()
		disableButtons()
		label.text = "Incorrect!"
		await get_tree().create_timer(1.0).timeout
		label.text = ""
		round = 1
		butPress = 0
		await playRound()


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

func disableButtons():
	button1.disabled = true
	button2.disabled = true
	button3.disabled = true
	button4.disabled = true

func enableButtons():
	button1.disabled = false
	button2.disabled = false
	button3.disabled = false
	button4.disabled = false

func _on_button_1_pressed() -> void:
	playGreenSound()
	checkBut(1)


func _on_button_2_pressed() -> void:
	playBlueSound()
	checkBut(2)


func _on_button_3_pressed() -> void:
	playYellowSound()
	checkBut(3)


func _on_button_4_pressed() -> void:
	playRedSound()
	checkBut(4)


func playYellowSound():
	yellowBeep.play()
	await get_tree().create_timer(0.1).timeout
	yellowBeep.stop()

func playBlueSound():
	blueBeep.play()
	await get_tree().create_timer(0.1).timeout
	blueBeep.stop()

func playGreenSound():
	greenBeep.play()
	await get_tree().create_timer(0.1).timeout
	greenBeep.stop()

func playRedSound():
	redBeep.play()
	await get_tree().create_timer(0.1).timeout
	redBeep.stop()

func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()
