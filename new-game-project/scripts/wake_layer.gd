extends CanvasLayer

signal finished

@onready var lid_top: ColorRect = $Root/EyelidTop
@onready var lid_bottom: ColorRect = $Root/EyelidBottom

var _tween: Tween
var _done := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS    # runs while the game is paused
	hide()

func play() -> void:
	show()
	_set_openness(0.0)                          # starts fully black, matching the text screen
	_tween = create_tween()
	_tween.tween_interval(0.6)
	_tween.tween_method(_set_openness, 0.0, 0.25, 1.0).set_trans(Tween.TRANS_SINE)
	_tween.tween_method(_set_openness, 0.25, 0.04, 0.35)      # blink shut
	_tween.tween_method(_set_openness, 0.04, 0.6, 1.2).set_trans(Tween.TRANS_SINE)
	_tween.tween_method(_set_openness, 0.6, 0.3, 0.3)         # half blink
	_tween.tween_method(_set_openness, 0.3, 1.0, 1.4).set_trans(Tween.TRANS_SINE)
	await _tween.finished
	_finish()

func _finish() -> void:
	if _done:
		return
	_done = true
	if _tween:
		_tween.kill()
	hide()
	finished.emit()

func _set_openness(k: float) -> void:
	var vp := get_viewport().get_visible_rect().size
	var half := vp.y / 2.0
	lid_top.size = Vector2(vp.x, half + 2.0)
	lid_bottom.size = Vector2(vp.x, half + 2.0)
	lid_top.position = Vector2(0, -half * k)
	lid_bottom.position = Vector2(0, half + half * k - 2.0)

# Click or press a key to open the eyes straight away
func _unhandled_input(event: InputEvent) -> void:
	if not visible or _done:
		return
	if (event is InputEventMouseButton or event is InputEventKey) and event.pressed:
		get_viewport().set_input_as_handled()
		_finish()
