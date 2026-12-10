class_name SpeechBubble
extends Node2D

@export var offset := Vector2(0, -24)
@export var debug_test := false          # tick once to force a test bubble after 1 second

@onready var label: Label = $Label

var _target: Node2D
var _tween: Tween
var _pending: Array[String] = []
var _active_line := ""

func _ready() -> void:
	_target = get_parent() as Node2D
	top_level = true                     # ignores the player's rotation (fainting)
	z_as_relative = false
	z_index = 100                        # always above Y-sorted props
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hide()
	if debug_test:
		await get_tree().create_timer(1.0).timeout
		say("Test bubble")

func _process(_delta: float) -> void:
	# A clue queued during a menu starts when the cabin is visible again.
	if _active_line == "" and _tween == null and not _pending.is_empty():
		_show_next()
	if visible:
		_position_bubble()

# Give each line time to be read when two symptoms happen together.
func say(text: String) -> void:
	_pending.append(text)

# Show a line tied to an active effect and save any interrupted clue for later.
func set_active_line(text: String) -> void:
	_active_line = text
	if text == "":
		hide()
		return
	if _tween:
		_pending.push_front(label.text)
		_tween.kill()
		_tween = null
	_display(text)

func clear() -> void:
	_active_line = ""
	_pending.clear()
	if _tween:
		_tween.kill()
		_tween = null
	hide()

func _show_next() -> void:
	_display(_pending.pop_front())
	_tween = create_tween()
	_tween.tween_interval(2.5)
	_tween.tween_callback(func() -> void:
		_tween = null
		hide()
	)

func _display(text: String) -> void:
	# Fit the label to the whole line, including the speech texture's padding.
	label.text = text
	label.size = label.get_combined_minimum_size()
	label.position = Vector2(-label.size.x / 2.0, -label.size.y).round()
	_position_bubble()
	show()

func _position_bubble() -> void:
	# Follow the player, then nudge the whole bubble inside the screen.
	global_position = (_target.global_position + offset).round()
	var bounds := label.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, label.size)
	var screen := get_viewport_rect().grow(-6.0)
	var safe_position := bounds.position.clamp(screen.position, screen.end - bounds.size)
	var canvas := get_canvas_transform()
	global_position = canvas.affine_inverse() * (canvas * global_position + safe_position - bounds.position)
