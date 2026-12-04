extends Minigame

@onready var flasher = $Light/Sprite2D
@onready var answer_input = $InputText
@onready var submitMessage = $Label
@onready var beep = $Beep
@onready var startLabel = $StartLabel

var word_bank = [
	"ORACLE", "CANDLE", "ZOMBIE", "CREEPY", "SPIDER",
	"SHADOW", "WRAITH", "CURSED", "RIDDLE", "MYSTIC",
	"CIPHER", "SPELLS", "WITCHY"
]

var code_bank = [
	"---/.-./.-/-.-./.-../.", #oracle
	"-.-./.-/-/-.../.-../.", #candle
	"--../---/--/-.../../.", #zombie
	"-.-./.-./././.--./-.--", #creepy
	".../.--./../-.././.-.", #spider
	".../..../.-/-../---/.--", #shadow
	".--/.-./.-/../-/....", #wraith
	"-.-./..-/.-./..././-..", #cursed
	".-./../-../-../.-../.", #riddle
	"--/-.--/.../-/../-.-.", #mystic
	"-.-./../.--./...././.-.", #cipher
	".../.--././.-../.-../...", #spells
	".--/../-/-.-./..../-.--" #witchy
]

var chosen_word
var chosen_morse
var playing = true

# Called when the node enters the scene tree for the first time.
func _start() -> void:
	var randomInt = randi_range(0, code_bank.size()-1)
	print(word_bank[randomInt])
	chosen_word = word_bank[randomInt]
	print(code_bank[randomInt])
	chosen_morse = code_bank[randomInt]
	flashMorse()


func flashMorse():
	while playing == true:
		await startMessage("Loop Starting...")
		await get_tree().create_timer(2).timeout
		startLabel.text = ""
		for letter in chosen_morse:
			if playing == false:
				break
			if letter == '.':
				flasher.modulate = Color(1.8,1.8,1.8)
				beep.play()
				await get_tree().create_timer(0.3).timeout
				beep.stop()
				flasher.modulate = Color(1,1,1,1)
			elif letter == '-':
				flasher.modulate = Color(1.8,1.8,1.8)
				beep.play()
				await get_tree().create_timer(0.8).timeout
				beep.stop()
				flasher.modulate = Color(1,1,1,1)
			else:
				await get_tree().create_timer(1).timeout
			await get_tree().create_timer(0.3).timeout



func _on_button_pressed() -> void:
	var playerAnswer = answer_input.text
	if playerAnswer == chosen_word:
		submitMessage.text = "Correct!"
		playing = false
		win()
	else:
		submitMessage.text = "Wrong!"
		await get_tree().create_timer(1.0).timeout
		submitMessage.text = ""

func startMessage(message):
	startLabel.text = ""

	for letter in message:
		startLabel.text += letter
		await get_tree().create_timer(0.1).timeout


func _on_input_text_text_changed(new_text: String) -> void:
	var filtered_text = ""
	for character in new_text.to_upper():
		if character >= "A" and character <= "Z":
			filtered_text += character
	answer_input.text = filtered_text
	answer_input.caret_column = filtered_text.length()
