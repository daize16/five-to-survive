extends Minigame

# Initialise global variables
@export var lockImages: Array[Texture2D] = []
@export var keyImages: Array[Texture2D] = []
# Each colour has these three shapes in this order in the Inspector arrays.
const SHAPES := ["circle", "heart", "square"]
var correctKeyID
var colourOrder = ["blue", "blue", "blue", "brown", "brown", "brown", "gold", "gold","gold", "green", "green", "green"]

# Loads nodes from the scene
@onready var keys: Array = []
@onready var lockDisplay = $LockImage
@onready var drawer1 = $OpenDrawers/Drawer1
@onready var drawer2 = $OpenDrawers/Drawer2
@onready var drawer3 = $OpenDrawers/Drawer3
@onready var winLabel = $WinOutput
@onready var topDrawer = $Chest/TopDrawer
@onready var middleDrawer = $Chest/MiddleDrawer
@onready var bottomDrawer = $Chest/BottomDrawer
@onready var keyClick = $KeyClick
@onready var drawerOpen = $DrawerOpen
@onready var incorrectInput = $IncorrectInput

# Sets up the minigame
func _start() -> void:
	drawer1.hide()
	drawer2.hide()
	drawer3.hide()
	correctKeyID = randi_range(0, lockImages.size()-1)
	lockDisplay.texture = lockImages[correctKeyID]
	# One setting controls the text on the keys, lock, and drawers.
	var show_labels: bool = PlayerSettings.options["key_and_drawer_labels"]
	var lock_label: Label = $LockImage/Label
	lock_label.text = _key_label(correctKeyID)
	lock_label.visible = show_labels
	$Chest/TopDrawer/Label.visible = show_labels
	$Chest/MiddleDrawer/Label.visible = show_labels
	$Chest/BottomDrawer/Label.visible = show_labels
	
	# Records all the keys
	keys.append_array($OpenDrawers/Drawer1.get_children())
	keys.append_array($OpenDrawers/Drawer2.get_children())
	keys.append_array($OpenDrawers/Drawer3.get_children())
	
	
	# Randomly assign the key images to the buttons
	var shuffledIDs = range(keyImages.size())
	shuffledIDs.shuffle()
	for i in range(keys.size()):
		var id = shuffledIDs[i]
		keys[i].texture_normal = keyImages[id]
		keys[i].set_meta("id", id)
		# Use the shuffled key ID so the text matches the image on this button.
		var label: Label = keys[i].get_node("Label")
		label.text = _key_label(id)
		label.visible = show_labels

func _key_label(id: int) -> String:
	# Each colour covers three IDs. The remainder selects the shape within that group.
	return "%s %s" % [colourOrder[id], SHAPES[id % SHAPES.size()]]


# Opens the top drawer and closes the other drawers
func _on_top_drawer_pressed() -> void:
	playDrawerSound()
	topDrawer.modulate = Color(1.4,1.4,1.4)
	middleDrawer.modulate = Color(1,1,1)
	bottomDrawer.modulate = Color(1,1,1)
	drawer1.show()
	drawer2.hide()
	drawer3.hide()

# Opens the middle drawer and closes the other drawers
func _on_middle_drawer_pressed() -> void:
	playDrawerSound()
	topDrawer.modulate = Color(1,1,1)
	middleDrawer.modulate = Color(1.4,1.4,1.4)
	bottomDrawer.modulate = Color(1,1,1)
	drawer1.hide()
	drawer2.show()
	drawer3.hide() 

# Opens the bottom drawer and closes the other drawers
func _on_bottom_drawer_pressed() -> void:
	playDrawerSound()
	topDrawer.modulate = Color(1,1,1)
	middleDrawer.modulate = Color(1,1,1)
	bottomDrawer.modulate = Color(1.4,1.4,1.4)
	drawer1.hide()
	drawer2.hide()
	drawer3.show()

# Checks whether the selected key matches the lock
func key_pressed(key):
	if _done or key.disabled:
		return

	if key.get_meta("id") == correctKeyID:
		# Runs win condition
		playKeySound()
		winLabel.text = "Correct!"
		win()
	else:
		# Runs incorrect condition + deactivates buttons for time penalty
		playIncorrectSound()
		winLabel.text = "Incorrect! Time Penalty"
		set_buttons_disabled(true)
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "3"
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "2"
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "1"
		await get_tree().create_timer(1.0).timeout
		winLabel.text = "Go!"
		set_buttons_disabled(false)
		await get_tree().create_timer(0.5).timeout
		if winLabel.text == "Go!":
			winLabel.text = ""

# Disables all the buttons
func set_buttons_disabled(disabled: bool) -> void:
	for button in keys + [topDrawer, middleDrawer, bottomDrawer]:
		button.disabled = disabled

# Plays opening drawer sound when any drawer is opened
func playDrawerSound():
	drawerOpen.play()
	await get_tree().create_timer(0.7).timeout
	drawerOpen.stop()

# Plays unlocking sound when the correct key is picked
func playKeySound():
	keyClick.play()
	await get_tree().create_timer(0.5).timeout
	keyClick.stop()

# Plays incorrect sound when the incorrect key is picked
func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()

# Runs when key 1 is clicked on
func _on_key_1_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key1)

# Runs when key 2 is clicked on
func _on_key_2_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key2)

# Runs when key 3 is clicked on
func _on_key_3_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key3)

# Runs when key 4 is clicked on
func _on_key_4_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key4)

# Runs when key 5 is clicked on
func _on_key_5_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key5)

# Runs when key 6 is clicked on
func _on_key_6_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key6)

# Runs when key 7 is clicked on
func _on_key_7_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key7)

# Runs when key 8 is clicked on
func _on_key_8_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key8)

# Runs when key 9 is clicked on
func _on_key_9_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key9)

# Runs when key 10 is clicked on
func _on_key_10_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key10)

# Runs when key 11 is clicked on
func _on_key_11_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key11)

# Runs when key 12 is clicked on
func _on_key_12_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key12)
