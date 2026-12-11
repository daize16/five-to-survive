extends Minigame

# Initialise global variables
var thorns: Array
var visibleThorns: int
var count = 0

# Load nodes from the scene
@onready var thorn1 = $Node2D/Thorn1
@onready var thorn2 = $Node2D/Thorn2
@onready var thorn3 = $Node2D/Thorn3
@onready var thorn4 = $Node2D/Thorn4
@onready var thorn5 = $Node2D/Thorn5
@onready var thorn6 = $Node2D/Thorn6
@onready var thorn7 = $Node2D/Thorn7
@onready var thorn8 = $Node2D/Thorn8
@onready var thorn9 = $Node2D/Thorn9
@onready var thorn10 = $Node2D/Thorn10
@onready var thorn11 = $Node2D/Thorn11
@onready var thorn12 = $Node2D/Thorn12
@onready var label = $Label
@onready var thornPrick = $ThornPrick

# Randomly select between 8 and 10 thorns to display
func _start() -> void:
	thorns = [thorn1, thorn2, thorn3, thorn4, thorn5, thorn6, thorn7, thorn8, thorn9, thorn10, thorn11, thorn12]
	visibleThorns = randi_range(8,10)
	
	thorns.shuffle()
	for x in range(thorns.size()):
		var curThorn = thorns[x]
		if x > visibleThorns:
			curThorn.hide()
	
	# Scaling the Area2D enlarges both the thorn sprite and its click area.
	if PlayerSettings.options["visibility_aids"]:
		for thorn in thorns:
			thorn.scale = Vector2(1.5, 1.5)

# Removing the thorn once they've been clicked on
func removeThorn(event, thorn):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			playSound()
			thorn.hide()
			count += 1
	# Checks whether the player has removed all the thorns
	if count > visibleThorns:
		label.text = "Won!"
		win()

# Plays twig breaking sound for removing a thorn
func playSound():
	thornPrick.play(0.8)
	await get_tree().create_timer(0.2).timeout
	thornPrick.stop()

# Run when thorn 1 is pressed
func _on_thorn_1_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn1)

# Run when thorn 2 is pressed
func _on_thorn_2_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn2)

# Run when thorn 3 is pressed
func _on_thorn_3_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn3)

# Run when thorn 4 is pressed
func _on_thorn_4_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn4)

# Run when thorn 5 is pressed
func _on_thorn_5_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn5)

# Run when thorn 6 is pressed
func _on_thorn_6_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn6)

# Run when thorn 7 is pressed
func _on_thorn_7_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn7)

# Run when thorn 8 is pressed
func _on_thorn_8_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn8)

# Run when thorn 9 is pressed
func _on_thorn_9_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn9)

# Run when thorn 10 is pressed
func _on_thorn_10_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn10)

# Run when thorn 11 is pressed
func _on_thorn_11_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn11)

# Run when thorn 12 is pressed
func _on_thorn_12_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	removeThorn(event, thorn12)

# Run when thorn 1 is hovered over
func _on_thorn_1_mouse_entered() -> void:
	thorn1.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 1 no longer hovered over
func _on_thorn_1_mouse_exited() -> void:
	thorn1.modulate = Color(1, 1, 1)

# Run when thorn 2 is hovered over
func _on_thorn_2_mouse_entered() -> void:
	thorn2.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 2 no longer hovered over
func _on_thorn_2_mouse_exited() -> void:
	thorn2.modulate = Color(1, 1, 1)

# Run when thorn 3 is hovered over
func _on_thorn_3_mouse_entered() -> void:
	thorn3.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 3 no longer hovered over
func _on_thorn_3_mouse_exited() -> void:
	thorn3.modulate = Color(1, 1, 1)

# Run when thorn 4 is hovered over
func _on_thorn_4_mouse_entered() -> void:
	thorn4.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 4 no longer hovered over
func _on_thorn_4_mouse_exited() -> void:
	thorn4.modulate = Color(1, 1, 1)

# Run when thorn 5 is hovered over
func _on_thorn_5_mouse_entered() -> void:
	thorn5.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 5 no longer hovered over
func _on_thorn_5_mouse_exited() -> void:
	thorn5.modulate = Color(1, 1, 1)

# Run when thorn 6 is hovered over
func _on_thorn_6_mouse_entered() -> void:
	thorn6.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 6 no longer hovered over
func _on_thorn_6_mouse_exited() -> void:
	thorn6.modulate = Color(1, 1, 1)

# Run when thorn 7 is hovered over
func _on_thorn_7_mouse_entered() -> void:
	thorn7.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 7 no longer hovered over
func _on_thorn_7_mouse_exited() -> void:
	thorn7.modulate = Color(1, 1, 1)

# Run when thorn 8 is hovered over
func _on_thorn_8_mouse_entered() -> void:
	thorn8.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 8 no longer hovered over
func _on_thorn_8_mouse_exited() -> void:
	thorn8.modulate = Color(1, 1, 1)

# Run when thorn 9 is hovered over
func _on_thorn_9_mouse_entered() -> void:
	thorn9.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 9 no longer hovered over
func _on_thorn_9_mouse_exited() -> void:
	thorn9.modulate = Color(1, 1, 1)

# Run when thorn 10 is hovered over
func _on_thorn_10_mouse_entered() -> void:
	thorn10.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 10 no longer hovered over
func _on_thorn_10_mouse_exited() -> void:
	thorn10.modulate = Color(1, 1, 1)

# Run when thorn 11 is hovered over
func _on_thorn_11_mouse_entered() -> void:
	thorn11.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 11 no longer hovered over
func _on_thorn_11_mouse_exited() -> void:
	thorn11.modulate = Color(1, 1, 1)

# Run when thorn 12 is hovered over
func _on_thorn_12_mouse_entered() -> void:
	thorn12.modulate = Color(1.5, 1.5, 1.2)

# Run when thorn 12 no longer hovered over
func _on_thorn_12_mouse_exited() -> void:
	thorn12.modulate = Color(1, 1, 1)
