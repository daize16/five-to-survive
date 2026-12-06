extends Minigame

@onready var buttons =  $GridContainer.get_children()
@onready var click = $Click
@onready var incorrectInput = $IncorrectInput

var checkingSame = false;
var curMatch;
var count: int = 0;
var showing_wrong_pair := false

# Called when the node enters the scene tree for the first time.
func _start() -> void:
	for i in range(buttons.size()):
		buttons[i].set_meta("image_id", (i / 2))
		buttons[i].set_meta("matched", false)
	
	buttons.shuffle()

	for button in buttons:
		$GridContainer.remove_child(button)
		$GridContainer.add_child(button)



func checkMatch(newMatch):
	if _done or showing_wrong_pair or newMatch.disabled:
		return

	if checkingSame == false:
		curMatch = newMatch
		curMatch.modulate = Color(1.4, 1.4, 1.4)
		checkingSame = true
	elif newMatch == curMatch:
		curMatch.modulate = Color(1,1,1)
		checkingSame = false
		curMatch = null
	else:
		var curImageID = curMatch.get_meta("image_id")
		var newImageID = newMatch.get_meta("image_id")
		if curImageID == newImageID:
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
			$Label.text = "Won"
			win()
		curMatch = null
		checkingSame = false

func playClickSound():
	click.play()
	await get_tree().create_timer(0.3).timeout
	click.stop()

func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()

func _on_button_1_pressed() -> void:
	checkMatch($GridContainer/Button1)

func _on_button_2_pressed() -> void:
	checkMatch($GridContainer/Button2)

func _on_button_3_pressed() -> void:
	checkMatch($GridContainer/Button3)

func _on_button_4_pressed() -> void:
	checkMatch($GridContainer/Button4)

func _on_button_5_pressed() -> void:
	checkMatch($GridContainer/Button5)

func _on_button_6_pressed() -> void:
	checkMatch($GridContainer/Button6)

func _on_button_7_pressed() -> void:
	checkMatch($GridContainer/Button7)

func _on_button_8_pressed() -> void:
	checkMatch($GridContainer/Button8)

func _on_button_9_pressed() -> void:
	checkMatch($GridContainer/Button9)

func _on_button_10_pressed() -> void:
	checkMatch($GridContainer/Button10)

func _on_button_11_pressed() -> void:
	checkMatch($GridContainer/Button11)

func _on_button_12_pressed() -> void:
	checkMatch($GridContainer/Button12)

func _on_button_13_pressed() -> void:
	checkMatch($GridContainer/Button13)

func _on_button_14_pressed() -> void:
	checkMatch($GridContainer/Button14)

func _on_button_15_pressed() -> void:
	checkMatch($GridContainer/Button15)

func _on_button_16_pressed() -> void:
	checkMatch($GridContainer/Button16)
