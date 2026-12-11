extends Area2D

signal reached

# Loads nodes from the scene
@export var player: Node2D

# Detects when the player reaches the goal
func _on_body_entered(body: Node2D) -> void:
	if body == player:
		player.hide()
		reached.emit()
