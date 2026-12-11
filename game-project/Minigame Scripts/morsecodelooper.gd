extends Minigame

# Instantiate global variables
var chosen_word
var chosen_morse
var playing = true
const MORSE_WORDS := {
	"EERIE": "././.-./../.",
	"EVILS": "./...-/../.-../...",
	"GHOST": "--./..../---/.../-",
	"GHOUL": "--./..../---/..-/.-..",
	"GLOOM": "--./.-../---/---/--",
	"GRAVE": "--./.-./.-/...-/.",
	"SCARY": ".../-.-./.-/.-./-.--",
	"SLIMY": ".../.-../../--/-.--",
	"SPELL": ".../.--././.-../.-..",
	"TEARS": "-/./.-/.-./...",
	"TOMBS": "-/---/--/-.../...",
	"TROLL": "-/.-./---/.-../.-..",
	"WEIRD": ".--/./../.-./-..",
	"WINGS": ".--/../-./--./...",
	"WITCH": ".--/../-/-.-./....",
	"WORMS": ".--/---/.-./--/..."
}

# Loads nodes from the scene
@onready var flasher = $Light/Sprite2D
@onready var answer_input = $InputText
@onready var submitMessage = $Label
@onready var beep = $Beep
@onready var startLabel = $StartLabel
@onready var incorrectInput = $IncorrectInput

# Picks a random word from the word list and starts the flashing loop
func _start() -> void:
	var ingredient_id = GameState.current_ingredient_id
	if GameState.morsecode.has(ingredient_id):
		chosen_word = GameState.morsecode[ingredient_id][0]
		chosen_morse = GameState.morsecode[ingredient_id][1]
	else:
		chosen_word = MORSE_WORDS.keys().pick_random()
		chosen_morse = MORSE_WORDS[chosen_word]
		GameState.morsecode[ingredient_id] = [chosen_word, chosen_morse]
		
	flashMorse()

# Lights up the button/plays a beep in the pattern of the morse code
func flashMorse():
	while playing == true:
		await startMessage("Loop Starting...")
		await get_tree().create_timer(2).timeout
		startLabel.text = ""
		for letter in chosen_morse:
			if playing == false:
				break
			if letter == '.':
				# Displays a dot
				flasher.modulate = Color(1.8,1.8,1.8)
				beep.play()
				await get_tree().create_timer(0.3).timeout
				beep.stop()
				flasher.modulate = Color(1,1,1,1)
			elif letter == '-':
				# Displays a dash
				flasher.modulate = Color(1.8,1.8,1.8)
				beep.play()
				await get_tree().create_timer(0.8).timeout
				beep.stop()
				flasher.modulate = Color(1,1,1,1)
			else:
				# Waits if there is a '/'
				await get_tree().create_timer(2).timeout
			await get_tree().create_timer(0.3).timeout


# Checks the user's inputted answer
func _on_button_pressed() -> void:
	if _done:
		return

	var playerAnswer = answer_input.text
	if playerAnswer == chosen_word:
		# Runs win condition
		submitMessage.text = "Correct!"
		playing = false
		beep.stop()
		incorrectInput.stop()
		win()
	else:
		# Resets the input box and displays incorrect message 
		playIncorrectSound()
		submitMessage.text = "Incorrect! Time Penalty"
		$Button.disabled = true
		await get_tree().create_timer(1.0).timeout
		submitMessage.text = "3"
		await get_tree().create_timer(1.0).timeout
		submitMessage.text = "2"
		await get_tree().create_timer(1.0).timeout
		submitMessage.text = "1"
		await get_tree().create_timer(1.0).timeout
		submitMessage.text = "Go!"
		await get_tree().create_timer(0.5).timeout
		$Button.disabled = false
		answer_input.text = ""
		submitMessage.text = ""


# Registers the Enter Button to submit
func _process(_delta: float) -> void:
	
	if Input.is_key_pressed(KEY_ENTER):
		_on_button_pressed()

# Warns the user that the loop is starting
func startMessage(message):
	startLabel.text = ""

	for letter in message:
		startLabel.text += letter
		await get_tree().create_timer(0.1).timeout

# Validation on User Input + Capitalising the display
func _on_input_text_text_changed(new_text: String) -> void:
	var filtered_text = ""
	for character in new_text.to_upper():
		if character >= "A" and character <= "Z":
			filtered_text += character
	answer_input.text = filtered_text
	answer_input.caret_column = filtered_text.length()


# Plays incorrect sound when the incorrect key is picked
func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()
