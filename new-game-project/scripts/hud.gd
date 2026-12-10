extends CanvasLayer

# hints shown at the bottom of the screen
const HINT_START  := "You're poisoned! Open the book to find your cure"
const HINT_KIT    := "Use the testing stations to check for heart rate and temperature symptoms"
const HINT_SEARCH := "Search the cabin and garden for the ingredients"
const HINT_CARRY  := "Click the cauldron to add the ingredient"
const HINT_KEEP   := "Good! Keep going until the potion is complete"

const START_HINT_UNTIL_SECONDS := 20.0
const KIT_HINT_UNTIL_SECONDS := 60.0
const SEARCH_HINT_UNTIL_SECONDS := 60.0
const SEARCH_HINT_DURATION_SECONDS := 6.0

# Only these bubbles repeat on the run clock. The others follow their effects.
const SYMPTOM_REPEAT_SECONDS := 45.0
const TIMED_SYMPTOMS := {
	"Nausea": [150.0, "I feel a bit queasy…"],
	"Overheating": [170.0, "Is it getting hotter in here?"],
	"Elevated Heartbeat": [210.0, "My heart’s racing!"],
	"Freezing": [210.0, "I’m… so cold…"],
}

@onready var slot: TextureRect = $ItemSlot
@onready var countdown: Label = $CountdownLabel
@onready var hint: Label = $HintLabel
@export var timer: Timer
@export var bubble: SpeechBubble

var _book_opened := false
var _kit_used := false
var _elapsed_seconds := 0.0
var _search_hint_until := -1.0
var _brewed_any := false
var _flash_text := ""
var _flash_locked := false
var _flash_tween: Tween
var _next_symptom_hint := {}

func _ready() -> void:
	GameState.held_changed.connect(_on_held_changed)
	slot.texture = null
	_refresh()

# bottom hints

func _refresh() -> void:
	if GameState.held_item != "":
		hint.text = HINT_CARRY
	elif _flash_text != "":
		hint.text = _flash_text
	elif not _book_opened and _elapsed_seconds < START_HINT_UNTIL_SECONDS:
		hint.text = HINT_START
	elif not _kit_used and _elapsed_seconds < KIT_HINT_UNTIL_SECONDS:
		hint.text = HINT_KIT
	elif _brewed_any:
		hint.text = HINT_KEEP
	elif _elapsed_seconds < SEARCH_HINT_UNTIL_SECONDS:
		# Start the six-second window when the search hint first appears.
		if _search_hint_until < 0.0:
			_search_hint_until = _elapsed_seconds + SEARCH_HINT_DURATION_SECONDS
		hint.text = HINT_SEARCH if _elapsed_seconds < _search_hint_until else ""
	else:
		hint.text = ""

func flash(text: String, seconds := 3.0, lock_hint := false) -> void:
	if _flash_locked:
		return
	_flash_text = text
	_flash_locked = lock_hint
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_interval(seconds)
	_flash_tween.tween_callback(_finish_flash)
	_refresh()

func _finish_flash() -> void:
	_flash_text = ""
	_flash_locked = false
	_refresh()

# Set up only the timed clues belonging to this illness and clear old bubbles.
func set_symptom_hints(symptoms: Array) -> void:
	if bubble:
		bubble.clear()
	_next_symptom_hint.clear()
	for symptom in TIMED_SYMPTOMS:
		if symptoms.has(symptom):
			_next_symptom_hint[symptom] = TIMED_SYMPTOMS[symptom][0]

# Used by both the timed clues and the effects that trigger their own clues.
func say(text: String) -> void:
	if bubble:
		bubble.say(text)

# progress events called by other scripts

func book_opened() -> void:
	_book_opened = true
	_refresh()

func testing_kit_used() -> void:
	_kit_used = true
	_refresh()

func ingredient_added() -> void:
	_brewed_any = true
	_refresh()

func faint_player() -> void:
	$"../Actors/Player".fall_over()

# item slot

func _on_held_changed(id: String) -> void:
	slot.texture = IngredientDB.get_texture(id) if id != "" else null
	_refresh()

# countdown and timed hints 

func _process(_delta: float) -> void:
	if timer == null or timer.is_stopped():
		return

	_elapsed_seconds = timer.wait_time - timer.time_left
	_refresh()

	# Advance each clue from its scheduled time so the 45-second interval stays fixed.
	for symptom in _next_symptom_hint:
		if _elapsed_seconds >= _next_symptom_hint[symptom]:
			say(TIMED_SYMPTOMS[symptom][1])
			_next_symptom_hint[symptom] += SYMPTOM_REPEAT_SECONDS

	var seconds_left := ceili(timer.time_left)
	countdown.text = "%d:%02d" % [floori(seconds_left / 60.0), seconds_left % 60]
