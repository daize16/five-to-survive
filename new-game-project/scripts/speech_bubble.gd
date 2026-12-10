class_name SpeechBubble
extends Node2D

const BUBBLE_SECONDS := 3.0
const COOLDOWN_MS := 10_000

enum ActiveHint { FREEZING, DIZZINESS }

@export var offset := Vector2(0, -24)
@export var debug_test := false          # tick once to force a test bubble after 1 second

@onready var label: Label = $Label

var _target: Node2D
var _tween: Tween
var _active_lines: Dictionary[ActiveHint, String] = {}
var next_bubble_at := 0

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
	if visible:
		if PlayerSettings.options["symptom_hints"]:
			_position_bubble()
		else:
			clear()

func say(message: String) -> void:
	var now := Time.get_ticks_msec()
	if not PlayerSettings.options["symptom_hints"] or message == "" or not can_process() or visible or now < next_bubble_at:
		return

	_display(message)
	next_bubble_at = now + COOLDOWN_MS
	_tween = create_tween()
	_tween.tween_interval(BUBBLE_SECONDS)
	_tween.tween_callback(func() -> void:
		_tween = null
		hide()
	)

func set_active_line(hint: ActiveHint, message: String) -> void:
	if not PlayerSettings.options["symptom_hints"]:
		clear()
		return

	if message == "":
		_active_lines.erase(hint)
	else:
		_active_lines[hint] = message

	# Keep the controls warning visible if both effects are active.
	var active_message: String = _active_lines.get(ActiveHint.DIZZINESS, _active_lines.get(ActiveHint.FREEZING, ""))
	if active_message == "":
		if _tween == null:
			hide()
		return
	if visible and _tween == null and label.text == active_message:
		return

	# Show the episode immediately, even during a regular bubble's cooldown.
	if _tween:
		_tween.kill()
		_tween = null
	_display(active_message)
	next_bubble_at = Time.get_ticks_msec() + COOLDOWN_MS

func clear() -> void:
	next_bubble_at = 0
	_active_lines.clear()
	if _tween:
		_tween.kill()
		_tween = null
	hide()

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
