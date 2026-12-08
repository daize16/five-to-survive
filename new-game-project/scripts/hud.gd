extends CanvasLayer

#hints to display at bottom of screen
const HINT_START  := "You're poisoned! Open the book to find your cure"
const HINT_SEARCH := "Search the cabin and garden for the ingredients"
const HINT_CARRY  := "Click the cauldron to add the ingredient"
const HINT_KEEP   := "Good! Keep going until the potion is complete"
const START_HINT_SECONDS := 30.0

@onready var slot: TextureRect = $ItemSlot
@onready var countdown: Label = $CountdownLabel
@onready var hint: Label = $HintLabel
@onready var timer := get_node_or_null("../RunTimer") as Timer

var _book_opened := false
var _start_hint_expired := false
var _brewed_any := false
var _flash_tween: Tween #waht
var _showing_brew_result := false
var _showing_dizziness := false
var _hearing_voices := false

func _ready() -> void:
	GameState.held_changed.connect(_on_held_changed)
	slot.texture = null
	_refresh()

func _refresh() -> void:
	#these messages can't be overriden while they're showing
	#important that the user has time to read them
	#eg. preventing if they double click on cauldron 
	if _showing_brew_result or _showing_dizziness:
		return

	if _hearing_voices:
		hint.text = "Am I hearing something?"
	elif GameState.held_item != "":
		hint.text = HINT_CARRY
	elif not _book_opened:
		hint.text = "" if _start_hint_expired else HINT_START
	elif not _brewed_any:
		hint.text = HINT_SEARCH
	else:
		hint.text = HINT_KEEP

func _on_held_changed(id: String) -> void:
	slot.texture = IngredientDB.get_texture(id) if id != "" else null
	if _showing_dizziness:
		clear_dizziness()
	else:
		_refresh()

func flash(text: String, seconds := 3.0, brew_result := false) -> void:
	if _showing_brew_result and not brew_result:
		return

	_showing_brew_result = brew_result
	_showing_dizziness = false
	_start_flash(text, seconds)

func show_dizziness() -> void:
	_showing_brew_result = false
	_showing_dizziness = true
	_start_flash("I'm feeling dizzy", 3.0)

func clear_dizziness() -> void:
	if _showing_dizziness:
		_flash_tween.kill()
		_finish_flash()

func set_hearing_voices_hint(active: bool) -> void:
	_hearing_voices = active
	_refresh()

func _start_flash(text: String, seconds: float) -> void:
	hint.text = text
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_interval(seconds)
	_flash_tween.tween_callback(_finish_flash)

func _finish_flash() -> void:
	_showing_brew_result = false
	_showing_dizziness = false
	_refresh()

func book_opened() -> void:
	_book_opened = true
	_refresh()

func ingredient_added() -> void:
	_brewed_any = true
	_refresh()

func faint_player() -> void:
	$"../Actors/Player".fall_over()

func _process(_delta: float) -> void:
	if timer == null or timer.is_stopped():
		return
	if not _start_hint_expired and timer.wait_time - timer.time_left >= START_HINT_SECONDS:
		_start_hint_expired = true
		if hint.text == HINT_START:
			_refresh()

	var seconds_left := ceili(timer.time_left)
	countdown.text = "%d:%02d" % [floori(seconds_left / 60.0), seconds_left % 60]
