extends Minigame

@onready var exit: Area2D = $Maze/Exit
@onready var label: Label = $Label

func _start() -> void:
	exit.reached.connect(_on_reached)

func _on_reached() -> void:
	label.text = "Won!"
	win()
