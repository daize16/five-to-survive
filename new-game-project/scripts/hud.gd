extends CanvasLayer

# hints shown at the bottom of the screen
const HINT_START  := "You're poisoned! Open the book to find your cure"
const HINT_KIT    := "Try the testing stations to check for heartrate and temperature symptoms"
const HINT_SEARCH := "Search the cabin and garden for the ingredients"
const HINT_CARRY  := "Click the cauldron to add the ingredient"
const HINT_KEEP   := "Good! Keep going until the potion is complete"

const START_HINT_UNTIL_SECONDS := 20.0
const KIT_HINT_UNTIL_SECONDS := 35.0
const SEARCH_HINT_UNTIL_SECONDS := 60.0

@onready var slot: TextureRect = $ItemSlot
@onready var countdown: Label = $CountdownLabel
@onready var hint: Label = $HintLabel
@export var timer: Timer
@export var bubble: SpeechBubble

var _book_opened := false
var _kit_used := false
var _elapsed_seconds := 0.0
var _brewed_any := false
var _flash_text := ""
var _flash_locked := false
var _flash_tween: Tween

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
		hint.text = HINT_SEARCH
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

# symptom hints appear in speech bubble above the player

func show_dizziness() -> void:
	if bubble:
		bubble.say("I'm feeling dizzy", 3.0)

func clear_dizziness() -> void: 
	if bubble:
		bubble.clear_temporary()

func set_hearing_voices_hint(active: bool) -> void:
	if bubble:
		bubble.set_persistent("Am I hearing something?" if active else "")
		
func say(text: String, seconds := 3.0) -> void:
	if bubble:
		bubble.say(text, seconds)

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
	if bubble:
		bubble.clear_temporary()       # picking something up dismisses the dizzy message
	_refresh()

# countdown and timed hints 

func _process(_delta: float) -> void:
	if timer == null or timer.is_stopped():
		return

	_elapsed_seconds = timer.wait_time - timer.time_left
	_refresh()

	var seconds_left := ceili(timer.time_left)
	countdown.text = "%d:%02d" % [floori(seconds_left / 60.0), seconds_left % 60]
