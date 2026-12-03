extends CanvasLayer

const HINT_START  := "You're poisoned! Open the book to find your cure"
const HINT_SEARCH := "Search the cabin and garden for the ingredients"
const HINT_CARRY  := "Carry it to the cauldron. Press E or click it"
const HINT_KEEP   := "Good! Keep going until the potion is complete"

@onready var slot: TextureRect = $ItemSlot
@onready var countdown: Label = $CountdownLabel
@onready var hint: Label = $HintLabel
@onready var timer := get_node_or_null("../RunTimer") as Timer

var _book_opened := false
var _brewed_any := false
var _flash_tween: Tween

func _ready() -> void:
	GameState.held_changed.connect(_on_held_changed)
	slot.texture = null
	_refresh()

# What the hint says when no temporary message is showing
func _refresh() -> void:
	if GameState.held_item != "":
		hint.text = HINT_CARRY
	elif not _book_opened:
		hint.text = HINT_START
	elif not _brewed_any:
		hint.text = HINT_SEARCH
	else:
		hint.text = HINT_KEEP

func _on_held_changed(id: String) -> void:
	slot.texture = IngredientDB.get_texture(id) if id != "" else null
	_refresh()

# Temporary message, then back to the normal hint
func flash(text: String, seconds := 3.0) -> void:
	hint.text = text
	if _flash_tween:
		_flash_tween.kill()
	_flash_tween = create_tween()
	_flash_tween.tween_interval(seconds)
	_flash_tween.tween_callback(_refresh)

# Progress events, called from other scripts
func book_opened() -> void:
	_book_opened = true
	_refresh()

func ingredient_added() -> void:
	_brewed_any = true
	_refresh()

func _process(_delta: float) -> void:
	if timer == null or timer.is_stopped():
		return
	var seconds_left := ceili(timer.time_left)
	countdown.text = "%d:%02d" % [floori(seconds_left / 60.0), seconds_left % 60]
