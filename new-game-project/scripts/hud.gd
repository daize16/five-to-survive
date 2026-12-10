extends CanvasLayer

# Hints shown at the bottom of the screen
const HINT_START  := "You're poisoned! Open the book to find your cure"
const HINT_KIT    := "Try the testing kit to find out what illness you have"
const HINT_SEARCH := "Search the cabin and garden for the ingredients"
const HINT_CARRY  := "Click the cauldron to add the ingredient"
const HINT_KEEP   := "Good! Keep going until the potion is complete"

const START_HINT_SECONDS := 30.0       # the opening hint disappears after this long
const KIT_HINT_AFTER_SECONDS := 10.0   # the kit hint appears after this long (and once the book is opened)

@onready var slot: TextureRect = $ItemSlot
@onready var countdown: Label = $CountdownLabel
@onready var hint: Label = $HintLabel
@onready var timer := get_node_or_null("../RunTimer") as Timer
@onready var bubble := get_node_or_null("../Actors/Player/SpeechBubble")

var _book_opened := false
var _kit_hint_due := false
var _kit_used := false
var _start_hint_expired := false
var _brewed_any := false
var _showing_brew_result := false
var _flash_tween: Tween

func _ready() -> void:
	GameState.held_changed.connect(_on_held_changed)
	slot.texture = null
	_refresh()

# ---------- Bottom hints ----------

func _refresh() -> void:
	# Brew results can't be overridden while showing, so the player has time to read them
	# (e.g. if they double click the cauldron)
	if _showing_brew_result:
		return

	if GameState.held_item != "":
		hint.text = HINT_CARRY
	elif not _book_opened:
		hint.text = "" if _start_hint_expired else HINT_START
	elif _kit_hint_due and not _kit_used:
		hint.text = HINT_KIT
	elif not _brewed_any:
		hint.text = HINT_SEARCH
	else:
		hint.text = HINT_KEEP

func flash(text: String, seconds := 3.0, brew_result := false) -> void:
	if _showing_brew_result and not brew_result:
		return
	_showing_brew_result = brew_result
	hint.text = text
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_interval(seconds)
	_flash_tween.tween_callback(_finish_flash)

func _finish_flash() -> void:
	_showing_brew_result = false
	_refresh()

# ---------- Symptoms: speech bubble above the player ----------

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

# ---------- Progress events (called from other scripts) ----------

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

# ---------- Item slot ----------

func _on_held_changed(id: String) -> void:
	slot.texture = IngredientDB.get_texture(id) if id != "" else null
	if bubble:
		bubble.clear_temporary()       # picking something up dismisses the dizzy message
	_refresh()

# ---------- Countdown + timed hints ----------

func _process(_delta: float) -> void:
	if timer == null or timer.is_stopped():
		return

	var elapsed := timer.wait_time - timer.time_left

	if not _start_hint_expired and elapsed >= START_HINT_SECONDS:
		_start_hint_expired = true
		_refresh()

	if not _kit_hint_due and elapsed >= KIT_HINT_AFTER_SECONDS:
		_kit_hint_due = true
		_refresh()

	var seconds_left := ceili(timer.time_left)
	countdown.text = "%d:%02d" % [floori(seconds_left / 60.0), seconds_left % 60]
