extends Minigame

# Initialise global variables
var word_bank = [
	"WITCH", "ORACLE", "CANDLE", "ZOMBIE", "CREEPY", 
	"SPIDERWEB", "GRAVEYARD", "GARGOYLE", "TEARS", "AILMENTS", 
	"CAULDRON", "POTION", "CRYPT", "GHOST", "MIDNIGHT"]
var chosen_word = ""
var scrambled_word = ""

# Load nodes from the scene
@onready var word = $Background/Word
@onready var submitMessage = $Background/Label
@onready var answer_input = $Background/InputText
@onready var keyboardClick = $KeyboardClick
@onready var buttonPress = $ButtonPress

# Picks an anagram
func _start() -> void:
	var ingredient_id = GameState.current_ingredient_id
	if GameState.anagrams_by_ingredient.has(ingredient_id):
		chosen_word = GameState.anagrams_by_ingredient[ingredient_id][0]
		scrambled_word = GameState.anagrams_by_ingredient[ingredient_id][1]
	else:
		chosen_word = word_bank.pick_random()
		scrambled_word = scramble_word(chosen_word)
		GameState.anagrams_by_ingredient[ingredient_id] = [chosen_word, scrambled_word]
	word.text = scrambled_word

# Registers the Enter Button to submit
func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_ENTER):
		_on_button_pressed()

# Creates the anagram 
func scramble_word(word: String) -> String:
	var letters = Array(word.split("", false))
	letters.shuffle()
	return "".join(letters)

# Checks the user's inputted answer
func _on_button_pressed() -> void:
	playButtonSound()
	if _done:
		return
	var playerAnswer = answer_input.text
	if playerAnswer == chosen_word:
		# Runs win condition
		submitMessage.text = "Correct!"
		win()
	else:
		# Resets the input box and displays incorrect message
		submitMessage.text = "Wrong!"
		answer_input.text = ""
		await get_tree().create_timer(1.0).timeout
		submitMessage.text = ""

# Validation on User Input + Capitalising the display
func _on_input_text_text_changed(new_text: String) -> void:
	var filtered_text = ""
	for character in new_text.to_upper():
		if character >= "A" and character <= "Z":
			playKeyboardSound()
			filtered_text += character
	answer_input.text = filtered_text
	answer_input.caret_column = filtered_text.length()

# Plays click sound for entering a letter from the keyboard
func playKeyboardSound():
	keyboardClick.play(0.1)
	await get_tree().create_timer(0.3).timeout
	keyboardClick.stop()

# Plays press sound for pressing the submit button
func playButtonSound():
	buttonPress.play(0.75)
	await get_tree().create_timer(0.3).timeout
	buttonPress.stop()
