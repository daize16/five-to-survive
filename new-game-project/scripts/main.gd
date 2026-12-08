extends Node2D

const MINIGAME_DIR := "res://Minigame Scenes/"

@export var test_illness_name := ""
@export var cauldron_sparkle_start_seconds := 0.09
@export var cauldron_smoke_start_seconds := 0.23

@onready var popup = $CupboardPopup
@onready var book = $Book
@onready var symptom_effects = $SymptomEffects

var run_state := "ready"
var current_illness: Dictionary = {}
var added_ingredients: Array = []
var _minigame_active := false

func _ready() -> void:
	for c: Cupboard in get_tree().get_nodes_in_group("cupboards"):
		c.opened.connect(_on_cupboard_opened)
	$Actors/BookLectern.clicked.connect(_on_book_clicked)
	# handle ingredient clicks reported by the cupboard popup
	popup.ingredient_selected.connect(_on_ingredient_selected)
	start_game()

func start_game() -> void:
	current_illness = book.sorted_ailments.pick_random()
	if test_illness_name != "":
		for illness in book.sorted_ailments:
			if illness["name"] == test_illness_name:
				current_illness = illness
				break

	print("Illness: ", current_illness["name"])
	GameState.new_run(get_tree().get_nodes_in_group("cupboards"), _get_minigame_paths())
	start_symptoms(current_illness["symptoms"])
	added_ingredients.clear()
	run_state = "playing"
	$RunTimer.start()
	$GameStartSound.play()

func start_symptoms(symptoms: Array) -> void:
	symptom_effects.shakiness_enabled = symptoms.has("Shakiness")
	$HUD/NauseaTint.visible = symptoms.has("Nausea")
	symptom_effects.freezing_enabled = symptoms.has("Freezing")
	# Testing kit results
	GameState.lowtemp = symptoms.has("Freezing")
	GameState.hightemp = symptoms.has("Overheating")
	GameState.racingHeart = symptoms.has("Elevated Heartbeat")
	symptom_effects.fainting_enabled = symptoms.has("Fainting")
	symptom_effects.dizziness_enabled = symptoms.has("Dizziness")
	symptom_effects.twitching_enabled = symptoms.has("Twitching")
	symptom_effects.set_hearing_voices(symptoms.has("Hearing Voices"))
	
# ---------- Cupboards + minigames ----------

func _get_minigame_paths() -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(MINIGAME_DIR):
		var clean := file.trim_suffix(".remap")
		if clean == "temperature.tscn" or clean == "heartbeat.tscn":
			continue
		if clean.ends_with(".tscn"):
			paths.append(MINIGAME_DIR + clean)
	return paths

func _on_cupboard_opened(cupboard: Cupboard) -> void:
	var location_name := cupboard.interaction_name
	if location_name == "":
		location_name = cupboard.variant.replace("_", " ")
	if not _can_interact(cupboard.global_position, location_name):
		return

	# the thermometer and stethoscope still start their tests directly.
	if cupboard.minigame_scene != null:
		await _play_minigame(cupboard.minigame_scene)
		return

	# show the ingredients as soon as the cupboard is opened
	if not cupboard.is_open:
		cupboard.mark_open()
		if cupboard.opening_sound != null:
			cupboard.opening_sound.play(cupboard.opening_sound_start_seconds)
	popup.open_for(cupboard)


func _on_ingredient_selected(cupboard: Cupboard, ingredient_id: String) -> void:
	if run_state != "playing" or _minigame_active:
		return

	# check the player's hand before starting a minigame
	if GameState.held_item != "":
		popup.name_label.text = "Your hands are full."
		return

	# well water and spider silk items skip the minigame and go straight to pickup
	if ingredient_id not in GameState.FREE_PICKUPS:
		# read the assignment saved at the start of the run
		var game_path: String = GameState.ingredient_minigames.get(ingredient_id, "")
		if game_path == "":
			push_error("Missing minigame for " + ingredient_id)
			return

		# hide the popup while keeping the world paused
		popup.hide()
		var won := await _play_minigame(load(game_path))

		# the main timer can expire while the minigame is open
		if run_state != "playing":
			return

		# esc or a loss puts you back in the cupboard, the ingredient is
		# still there so clicking it again looks up the same minigame
		if not won:
			popup.open_for(cupboard)
			return

	# minigame win or a free pickup moves the ingredient into the player's hand
	if GameState.take_item(cupboard.cupboard_id, ingredient_id):
		popup.close()
	else:
		popup.open_for(cupboard)


func _play_minigame(scene: PackedScene) -> bool:
	# a cupboard popup already pauses the world. A testing station doesn't.
	var was_paused := get_tree().paused
	_minigame_active = true

	# minigame above the world and let it run while paused
	var layer := CanvasLayer.new()
	layer.layer = 15
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)

	var game := scene.instantiate() as Minigame
	get_tree().paused = true
	layer.add_child(game)

	# minigame sends true for a win and false for a loss or esc
	var won: bool = await game.finished
	layer.queue_free()
	_minigame_active = false

	if run_state == "playing":
		get_tree().paused = was_paused
	return won


# ---------- Input / cauldron ----------

func _can_interact(location: Vector2, location_name: String) -> bool:
	if run_state != "playing" or _minigame_active:
		return false

	if GameState.player_is_near(location):
		$HUD.clear_dizziness()
		return true

	$HUD.flash("Walk closer to the " + location_name, 2.0)
	return false

func _on_book_clicked() -> void:
	if _can_interact($Actors/BookLectern.global_position, "book"):
		book.open_book()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
		return

	if not (event is InputEventMouseButton and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT):
		return

	var cauldron = $Actors/Cauldron
	var click = cauldron.make_input_local(event)
	if not cauldron.is_pixel_opaque(click.position):
		return

	get_viewport().set_input_as_handled()
	if _can_interact(cauldron.global_position, "cauldron"):
		add_to_cauldron()

func add_to_cauldron() -> void:
	if GameState.held_item == "":
		$HUD.flash("Bring an ingredient first")
		$Actors/Cauldron/SmokeSound.play(cauldron_smoke_start_seconds)
		return

	var ingredient = GameState.use_held_item()
	var recipe: Array = current_illness["cure"]

	if not recipe.has(ingredient) or added_ingredients.has(ingredient):
		$HUD.flash("That ingredient didn't help. Check the book again", 4.0, true)
		$Actors/Cauldron/SmokeSound.play(cauldron_smoke_start_seconds)
		return

	added_ingredients.append(ingredient)
	$HUD.ingredient_added()
	$HUD.flash("The potion bubbles!", 4.0, true)
	$Actors/Cauldron/PotionStars.restart()
	$Actors/Cauldron/SparkleSound.play(cauldron_sparkle_start_seconds)

	if added_ingredients.size() == recipe.size():
		finish_run(true)

# ---------- End of run ----------

func finish_run(won: bool) -> void:
	if run_state != "playing":
		return

	$RunTimer.stop()
	$GameStartSound.stop()
	start_symptoms([])
	symptom_effects.offset = Vector2.ZERO

	var title: Label = $ResultUI/ResultPanel/Box/TitleLabel
	var result: Label = $ResultUI/ResultPanel/Box/ResultLabel

	if won:
		run_state = "won"
		title.text = "You're cured!"
		result.text = "The antidote works. You live to brew another day."
		$ResultUI/WinSound.play()
	else:
		run_state = "lost"
		title.text = "Game over"
		result.text = "The poison got you before the antidote was ready."
		$ResultUI/LoseSound.play()

	if book.overlay.visible:
		book.close_book()
	if popup.visible:
		popup.close()

	$ResultUI.show()
	$ResultUI/ResultPanel/Box/RestartButton.grab_focus()
	get_tree().paused = true

func _on_run_timer_timeout() -> void:
	$HUD/CountdownLabel.text = "0:00"
	finish_run(false)

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_credits_button_pressed() -> void:
	get_tree().change_scene_to_file("res://credits_screen.tscn")
