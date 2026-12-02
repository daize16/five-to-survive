extends Node2D

@export var test_illness_name := ""

@onready var popup = $CupboardPopup
@onready var book = $Book
@onready var symptom_effects = $SymptomEffects

var run_state := "ready"
var current_illness: Dictionary = {}
var cupboard_areas := {}      # container id -> "cabin" or "garden"
var added_ingredients: Array = []

func _ready() -> void:
	for c: Cupboard in get_tree().get_nodes_in_group("cupboards"):
		# The garden starts at x = 480, to the right of the cabin
		cupboard_areas[c.cupboard_id] = "garden" if c.global_position.x >= 480.0 else "cabin"
		c.opened.connect(popup.open_for)
	start_game()

func start_game() -> void:
	current_illness = book.sorted_ailments.pick_random()
	if test_illness_name != "":
		for illness in book.sorted_ailments:
			if illness["name"] == test_illness_name:
				current_illness = illness
				break

	print("Illness: ", current_illness["name"])
	GameState.new_run(cupboard_areas, current_illness["cure"])
	start_symptoms(current_illness["symptoms"])
	added_ingredients.clear()
	run_state = "playing"
	$RunTimer.start()

func start_symptoms(symptoms: Array) -> void:
	symptom_effects.shakiness_enabled = symptoms.has("Shakiness")
	$HUD/NauseaTint.visible = symptoms.has("Nausea")
	$HUD/BlindnessTint.visible = symptoms.has("Blindness")
	symptom_effects.sloth_enabled = symptoms.has("Sloth")
	symptom_effects.freezing_enabled = symptoms.has("Freezing")
	symptom_effects.fainting_enabled = symptoms.has("Fainting")
	symptom_effects.dizziness_enabled = symptoms.has("Dizziness")
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
		return

	if run_state != "playing":
		return

	var interact_pressed := event.is_action_pressed("interact")
	if interact_pressed and $Actors/BookLectern.try_read_book():
		get_viewport().set_input_as_handled()
		return

	var use_cauldron := interact_pressed
	if event is InputEventMouseButton and event.pressed \
			and event.button_index == MOUSE_BUTTON_LEFT:
		var cauldron = $Actors/Cauldron
		var click = cauldron.make_input_local(event)
		use_cauldron = cauldron.is_pixel_opaque(click.position)

	if use_cauldron:
		if $Actors/CauldronArea.overlaps_body($Actors/Player):
			get_viewport().set_input_as_handled()
			add_to_cauldron()
		elif event is InputEventMouseButton and $BrewMessageTimer.is_stopped():
			$HUD/BrewLabel.text = "Walk closer to the cauldron."

func add_to_cauldron() -> void:
	var brew_label = $HUD/BrewLabel

	if GameState.held_item == "":
		if $BrewMessageTimer.is_stopped():
			brew_label.text = "Bring an ingredient first."
		return

	var ingredient = GameState.use_held_item()
	var recipe: Array = current_illness["cure"]
	$BrewMessageTimer.start()

	if not recipe.has(ingredient) or added_ingredients.has(ingredient):
		brew_label.text = "That ingredient didn't help..."
		return

	added_ingredients.append(ingredient)
	brew_label.text = "The potion bubbles!"
	$Actors/Cauldron/PotionStars.restart()

	if added_ingredients.size() == recipe.size():
		finish_run(true)

func finish_run(won: bool) -> void:
	if run_state != "playing":
		return

	$RunTimer.stop()
	start_symptoms([])
	symptom_effects.offset = Vector2.ZERO

	var result_label = $ResultUI/ResultPanel/ResultLabel
	if won:
		run_state = "won"
		result_label.text = "You made the antidote!"
	else:
		run_state = "lost"
		result_label.text = "Time ran out :("

	if book.overlay.visible:
		book.close_book()
	if popup.visible:
		popup.close()

	$ResultUI/ResultPanel.show()
	get_tree().paused = true

func _on_run_timer_timeout() -> void:
	$HUD/CountdownLabel.text = "0:00"
	finish_run(false)

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_brew_message_timer_timeout() -> void:
	$HUD/BrewLabel.text = ""
