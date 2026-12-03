extends Area2D

signal reached

@export var player: Node2D

func _on_body_entered(body: Node2D) -> void:
	if body == player:
		player.hide()
		reached.emit()
