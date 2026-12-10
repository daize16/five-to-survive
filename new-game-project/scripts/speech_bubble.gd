class_name SpeechBubble
extends Node2D

@export var offset := Vector2(0, -24)
@export var debug_test := false          # tick once to force a test bubble after 1 second

@onready var label: Label = $Label

var _target: Node2D
var _tween: Tween
var _persistent := ""

func _ready() -> void:
	_target = get_parent() as Node2D
	top_level = true                     # ignores the player's rotation (fainting)
	z_as_relative = false
	z_index = 100                        # always above Y-sorted props
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()
	if debug_test:
		await get_tree().create_timer(1.0).timeout
		say("Test bubble", 4.0)

func _process(_delta: float) -> void:
	if visible and _target:
		global_position = (_target.global_position).round()

func say(text: String, seconds := 3.0) -> void:
	_display(text)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_interval(seconds)
	_tween.tween_callback(_restore)

func set_persistent(text: String) -> void:
	_persistent = text
	if _tween and _tween.is_valid():
		return
	_restore()

func clear_temporary() -> void:
	if _tween:
		_tween.kill()
	_restore()

func _restore() -> void:
	if _persistent != "":
		_display(_persistent)
	else:
		hide()

func _display(text: String) -> void:
	label.text = text
	label.reset_size()
	var s := label.get_combined_minimum_size()
	label.size = s
	label.position = Vector2(-s.x / 2.0, -s.y).round()
	global_position = (_target.global_position).round()
	show()
	print("bubble: '", text, "' at ", global_position, " size ", s)
