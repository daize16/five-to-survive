extends Minigame

@onready var goal: Area2D = $Goal
@onready var label: Label = get_node_or_null("Label")

func _start() -> void:
	goal.reached.connect(_on_reached)

func _on_reached() -> void:
	if label:
		label.text = "Won!"
	win()
