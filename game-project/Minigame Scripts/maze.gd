extends Minigame
 
# Loads nodes from the scene
@onready var goal: Area2D = $Goal
@onready var label: Label = $Label

# Runs win condition when the player reaches the goal
func _on_goal_reached() -> void:
	if label:
		label.text = "Goal Found!"
	win()
