extends CanvasLayer

# hints shown at the bottom of the screen
const HINT_START  := "You're poisoned! Open the book to find your cure"
const HINT_KIT    := "Use the testing stations to check for heart rate and temperature symptoms"
const HINT_SEARCH := "Search the cabin and garden for the ingredients"
const HINT_LATE_SYMPTOMS := "Some symptoms might not appear until later!"
const HINT_CARRY  := "Click the cauldron to add the ingredient"
const HINT_KEEP   := "Good! Keep going until the potion is complete"

# these times count up from the start of the run
const START_HINT_UNTIL_SECONDS := 20.0
const KIT_HINT_UNTIL_SECONDS := 60.0
# 90 seconds into the run means 3 minutes 30 seconds left
const SEARCH_HINT_UNTIL_SECONDS := 90.0
# the late symptoms hint gets the next 20 seconds
const LATE_SYMPTOMS_HINT_UNTIL_SECONDS := SEARCH_HINT_UNTIL_SECONDS + 20.0

# these bubbles repeat every 45 seconds
# effects like dizziness ask for their own bubbles when they happen
const SYMPTOM_REPEAT_SECONDS := 45.0
# each entry has the time of the first bubble followed by what it says
const TIMED_SYMPTOMS := {
	"Nausea": [45.0, "I feel a bit queasy…"],
	"Overheating": [120.0, "Is it getting hotter in here?"],
	"Elevated Heartbeat": [160.0, "My heart’s racing!"],
}

# these are linked to the countdown timer and speech bubble in the inspector
@export var timer: Timer
@export var bubble: SpeechBubble

@onready var slot: TextureRect = $ItemSlot
@onready var countdown: Label = $CountdownLabel
@onready var hint: Label = $HintLabel

# remember what the player has already done so hints can move on early
var _book_opened := false
var _kit_used := false
var _elapsed_seconds := 0.0
var _brewed_any := false

# track the temporary hint and whether another flash can replace it
var _flash_text := ""
var _flash_locked := false
var _flash_tween: Tween

# stores the next time each timed symptom is due to show a bubble
var _next_symptom_hint := {}

func _ready() -> void:
	# update the item slot whenever the player picks up or uses an ingredient
	GameState.held_changed.connect(_on_held_changed)
	slot.texture = null
	_refresh()

# set up the timed speech bubbles for the illness picked for this run
func set_symptom_hints(symptoms: Array) -> void:
	# clear any old bubble and its schedule before setting up the new ones
	if bubble:
		bubble.clear()
	_next_symptom_hint.clear()

	# only schedule a bubble if the illness actually has that symptom
	for symptom in TIMED_SYMPTOMS:
		if symptoms.has(symptom):
			_next_symptom_hint[symptom] = TIMED_SYMPTOMS[symptom][0]

# countdown and timed hints

func _process(_delta: float) -> void:
	# wait until the run timer is going before updating the countdown and hints
	if timer == null or timer.is_stopped():
		return

	# the timer counts down but the hint times count up
	_elapsed_seconds = timer.wait_time - timer.time_left
	_refresh()

	for symptom in _next_symptom_hint:
		if _elapsed_seconds >= _next_symptom_hint[symptom]:
			say(TIMED_SYMPTOMS[symptom][1])

			# add 45 seconds to the scheduled time even if the bubble can't show
			_next_symptom_hint[symptom] += SYMPTOM_REPEAT_SECONDS

	# round up so the last part of a second still shows as 0:01
	var seconds_left := ceili(timer.time_left)

	# show minutes and the leftover seconds with a leading zero when needed
	countdown.text = "%d:%02d" % [floori(seconds_left / 60.0), seconds_left % 60]

# both timed symptoms and symptoms triggered by an effect use this
func say(text: String) -> void:
	# the speech bubble decides whether it can show the line right now
	if bubble:
		bubble.say(text)

# progress events called by other scripts

func book_opened() -> void:
	# check the next hint straight away when the player opens the book
	_book_opened = true
	_refresh()

func testing_kit_used() -> void:
	# move past the testing station hint once the player has used one
	_kit_used = true
	_refresh()

func ingredient_added() -> void:
	# remember that the player has started brewing so the keep going hint can show
	_brewed_any = true
	_refresh()

func faint_player() -> void:
	# called by the fainting animation when it is time for the player to fall
	$"../Actors/Player".fall_over()

# item slot

func _on_held_changed(id: String) -> void:
	# show the ingredient icon while carrying it and clear the slot when the id is empty
	slot.texture = IngredientDB.get_texture(id) if id != "" else null

	# picking up or putting down an ingredient can change the bottom hint
	_refresh()

# hints at the bottom left of the screen

func _refresh() -> void:
	# only the first matching hint shows so the order here decides what takes priority
	if not PlayerSettings.options["game_hints"]:
		hint.text = ""
	# tell the player where to take the ingredient as soon as they pick it up
	elif GameState.held_item != "":
		hint.text = HINT_CARRY
	# once the ingredient is gone a flash can show again if it still has time left
	elif _flash_text != "":
		hint.text = _flash_text
	# opening the book lets the testing station hint come in before 20 seconds
	elif not _book_opened and _elapsed_seconds < START_HINT_UNTIL_SECONDS:
		hint.text = HINT_START
	# using a testing station lets the search hint come in before one minute
	elif not _kit_used and _elapsed_seconds < KIT_HINT_UNTIL_SECONDS:
		hint.text = HINT_KIT
	elif _elapsed_seconds < SEARCH_HINT_UNTIL_SECONDS:
		hint.text = HINT_SEARCH
	# this is the 20 second window after the search hint ends
	elif _elapsed_seconds < LATE_SYMPTOMS_HINT_UNTIL_SECONDS:
		hint.text = HINT_LATE_SYMPTOMS
	# only show this once the player has added at least one ingredient
	elif _brewed_any:
		hint.text = HINT_KEEP
	else:
		hint.text = ""

func flash(text: String, seconds := 3.0, lock_hint := false) -> void:
	# let a locked flash finish before accepting another one
	if _flash_locked:
		return
	_flash_text = text
	_flash_locked = lock_hint

	# stop the old tween so it cannot clear the new text early
	if _flash_tween:
		_flash_tween.kill()

	# wait for the flash to finish then work out which hint to show next
	_flash_tween = create_tween()
	_flash_tween.tween_interval(seconds)
	_flash_tween.tween_callback(_finish_flash)
	_refresh()

func _finish_flash() -> void:
	# clear the text and let new flashes come through again
	_flash_text = ""
	_flash_locked = false
	_refresh()
