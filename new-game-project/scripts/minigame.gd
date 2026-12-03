class_name Minigame
extends Control

signal finished(success: bool)

@export var time_limit := 12.0      # 0 = no limit. Editable per minigame in the Inspector
var _done := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if time_limit > 0.0:
		get_tree().create_timer(time_limit).timeout.connect(lose)
	_start()

# Each minigame overrides this instead of _ready()
func _start() -> void:
	pass

func win(delay := 0.6) -> void:
	if _done:
		return
	_done = true
	await get_tree().create_timer(delay).timeout
	finished.emit(true)

func lose() -> void:
	if _done:
		return
	_done = true
	finished.emit(false)
