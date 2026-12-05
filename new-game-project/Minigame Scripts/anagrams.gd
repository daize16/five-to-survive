extends Minigame


var word_bank = [
	"WITCH", "ORACLE", "CANDLE", "ZOMBIE", "CREEPY", 
	"SPIDERWEB", "GRAVEYARD", "GARGOYLE", "TEARS", "AILMENTS", 
	"CAULDRON", "POTION", "CRYPT", "GHOST", "MIDNIGHT"]
var chosen_word = ""
var scrambled_word = ""

@onready var label = $ColorRect/Word
@onready var submitMessage = $ColorRect/Label
@onready var answer_input = $ColorRect/InputText
@onready var keyboardClick = $KeyboardClick
@onready var buttonPress = $ButtonPress

# Called when the node enters the scene tree for the first time.
func _start() -> void:
	chosen_word = word_bank.pick_random()
	scrambled_word = scramble_word(chosen_word)
	label.text = scrambled_word

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_ENTER):
		_on_button_pressed()

func scramble_word(word: String) -> String:
	var letters = Array(word.split("", false))
	letters.shuffle()
	return "".join(letters)

func _on_button_pressed() -> void:
	playButtonSound()
	if _done:
		return
	var playerAnswer = answer_input.text
	if playerAnswer.to_upper() == chosen_word:
		submitMessage.text = "Correct!"
		win()
	else:
		submitMessage.text = "Wrong!"
		answer_input.text = ""
		await get_tree().create_timer(1.0).timeout
		submitMessage.text = ""

func _on_input_text_text_changed(new_text: String) -> void:
	playKeyboardSound()
	var filtered_text = ""
	for character in new_text.to_upper():
		if character >= "A" and character <= "Z":
			filtered_text += character
	answer_input.text = filtered_text
	answer_input.caret_column = filtered_text.length()

func playKeyboardSound():
	keyboardClick.play(0.1)
	await get_tree().create_timer(0.3).timeout
	keyboardClick.stop()


func playButtonSound():
	buttonPress.play(0.75)
	await get_tree().create_timer(0.3).timeout
	buttonPress.stop()
