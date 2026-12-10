extends AudioStreamPlayer

signal click_started
signal click_finished

@export var start_seconds := 0.0

func _ready() -> void:
	get_tree().node_added.connect(_connect_button)

func _connect_button(node: Node) -> void:
	# Marked buttons with the menu_click group in the editor.
	if not node.is_in_group("menu_click"):
		return
	if node is BaseButton:
		node.pressed.connect(play_click)
	elif node is Slider:
		node.drag_started.connect(play_click)

func play_click() -> void:
	click_started.emit()
	play(start_seconds)
	$StopTimer.start()

func _on_stop_timer_timeout() -> void:
	stop()
	click_finished.emit()
