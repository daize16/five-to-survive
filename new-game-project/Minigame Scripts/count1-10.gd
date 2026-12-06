extends Minigame
var numArray: Array = ["1","2","3","4","5","6","7","8","9","10"]
var count: int = 1
var buttons: Array
var resetting_buttons := false
@onready var winLabel = $Label
@onready var buttonPress = $ButtonPress
@onready var incorrectInput = $IncorrectInput

# Called when the node enters the scene tree for the first time.
func _start() -> void:
	buttons = $GridContainer.get_children()
	numArray.shuffle()
	for x in range(0, buttons.size()):
		buttons[x].text = numArray[x]


func check_button(curButton):
	if _done or resetting_buttons or curButton.disabled:
		return

	playButtonSound()
	if curButton.text == str(count):
		count += 1
		curButton.modulate = Color(0.0, 0.57, 0.121, 1.0)
		curButton.disabled = true
	else:
		# Ignore clicks until the wrong answer has been shown and the board resets.
		resetting_buttons = true
		count = 1
		playIncorrectSound()
		curButton.modulate = Color(0.841, 0.0, 0.0, 1.0)
		await get_tree().create_timer(1.0).timeout
		for button in buttons:
			button.modulate = Color.WHITE
			button.disabled = false
		resetting_buttons = false

	if count == 11:
		winLabel.text = "Won!"
		win()

func playButtonSound():
	buttonPress.play(0.75)
	await get_tree().create_timer(0.3).timeout
	buttonPress.stop()

func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()

func _on_button_1_pressed() -> void:
	check_button(buttons[0])

func _on_button_2_pressed() -> void:
	check_button(buttons[1])

func _on_button_3_pressed() -> void:
	check_button(buttons[2])

func _on_button_4_pressed() -> void:
	check_button(buttons[3])

func _on_button_5_pressed() -> void:
	check_button(buttons[4])

func _on_button_6_pressed() -> void:
	check_button(buttons[5])

func _on_button_7_pressed() -> void:
	check_button(buttons[6])

func _on_button_8_pressed() -> void:
	check_button(buttons[7])

func _on_button_9_pressed() -> void:
	check_button(buttons[8])

func _on_button_10_pressed() -> void:
	check_button(buttons[9])
