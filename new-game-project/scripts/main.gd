extends Node2D

const MINIGAME_DIR := "res://Minigame Scenes/"

@export var test_illness_name := ""

@onready var popup = $CupboardPopup
@onready var book = $Book
@onready var symptom_effects = $SymptomEffects

var run_state := "ready"
var current_illness: Dictionary = {}
var cupboard_areas := {}      # container id -> "cabin" or "garden"
var added_ingredients: Array = []
var fixed_ingredients := {}   # container id -> ingredient id
var _minigame_active := false

func _ready() -> void:
	for c: Cupboard in get_tree().get_nodes_in_group("cupboards"):
		cupboard_areas[c.cupboard_id] = "garden" if c.global_position.x >= 480.0 else "cabin"
		if c.fixed_ingredient != "":
			fixed_ingredients[c.cupboard_id] = c.fixed_ingredient
		c.opened.connect(_on_cupboard_opened)
	start_game()

func start_game() -> void:
	current_illness = book.sorted_ailments.pick_random()
	if test_illness_name != "":
		for illness in book.sorted_ailments:
			if illness["name"] == test_illness_name:
				current_illness = illness
				break

	print("Illness: ", current_illness["name"])
	GameState.new_run(cupboard_areas, current_illness["cure"], fixed_ingredients)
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

# ---------- Cupboards + minigames ----------

func _get_minigame_paths() -> Array[String]:
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(MINIGAME_DIR):
		var clean := file.trim_suffix(".remap")
		if clean.ends_with(".tscn"):
			paths.append(MINIGAME_DIR + clean)
	return paths

func _on_cupboard_opened(cupboard: Cupboard) -> void:
	if _minigame_active or run_state != "playing":
		return

	if cupboard.is_open:
		popup.open_for(cupboard)
		return

	var paths := _get_minigame_paths()
	if paths.is_empty():
		cupboard.mark_open()
		popup.open_for(cupboard)
		return

	_minigame_active = true
	var mg = load(paths.pick_random()).instantiate()
	var layer := CanvasLayer.new()
	layer.layer = 15
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	layer.add_child(mg)
	get_tree().paused = true

	var success: bool = await mg.finished
	layer.queue_free()
	_minigame_active = false

	# The run may have ended while the minigame was open
	if run_state != "playing":
		return
	get_tree().paused = false

	if success:
		cupboard.mark_open()
		popup.open_for(cupboard)
	else:
		$HUD.flash("You failed. Try again")

# ---------- Input / cauldron ----------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
		return

	if run_state != "playing" or _minigame_active:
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
		elif event is InputEventMouseButton:
			$HUD.flash("Walk closer to the cauldron", 2.0)

func add_to_cauldron() -> void:
	if GameState.held_item == "":
		$HUD.flash("Bring an ingredient first")
		return

	var ingredient = GameState.use_held_item()
	var recipe: Array = current_illness["cure"]

	if not recipe.has(ingredient) or added_ingredients.has(ingredient):
		$HUD.flash("That ingredient didn't help. Check the book again")
		return

	added_ingredients.append(ingredient)
	$HUD.ingredient_added()
	$HUD.flash("The potion bubbles!", 2.0)
	$Actors/Cauldron/PotionStars.restart()

	if added_ingredients.size() == recipe.size():
		finish_run(true)

# ---------- End of run ----------

func finish_run(won: bool) -> void:
	if run_state != "playing":
		return

	$RunTimer.stop()
	start_symptoms([])
	symptom_effects.offset = Vector2.ZERO

	var title: Label = $ResultUI/ResultPanel/Box/TitleLabel
	var result: Label = $ResultUI/ResultPanel/Box/ResultLabel

	if won:
		run_state = "won"
		title.text = "You're cured!"
		result.text = "The antidote works. You live to brew another day."
	else:
		run_state = "lost"
		title.text = "Game over"
		result.text = "The poison got you before the antidote was ready."

	if book.overlay.visible:
		book.close_book()
	if popup.visible:
		popup.close()

	$ResultUI/ResultPanel.show()
	$ResultUI/ResultPanel/Box/RestartButton.grab_focus()
	get_tree().paused = true

func _on_run_timer_timeout() -> void:
	$HUD/CountdownLabel.text = "0:00"
	finish_run(false)

func _on_restart_button_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()
