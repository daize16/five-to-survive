extends Minigame
@export var lockImages: Array[Texture2D] = []
@export var keyImages: Array[Texture2D] = []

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


var correctKeyID

# Called when the node enters the scene tree for the first time.
func _start() -> void:
	drawer1.hide()
	drawer2.hide()
	drawer3.hide()
	correctKeyID = randi_range(0, lockImages.size()-1)
	lockDisplay.texture = lockImages[correctKeyID]
	
	
	keys.append_array($OpenDrawers/Drawer1.get_children())
	keys.append_array($OpenDrawers/Drawer2.get_children())
	keys.append_array($OpenDrawers/Drawer3.get_children())
	
	var shuffledIDs = range(keyImages.size())
	shuffledIDs.shuffle()
	for i in range(keys.size()):
		var id = shuffledIDs[i]
		keys[i].texture_normal = keyImages[id]
		keys[i].set_meta("id", id)
	


func _on_top_drawer_pressed() -> void:
	playDrawerSound()
	topDrawer.modulate = Color(1.4,1.4,1.4)
	middleDrawer.modulate = Color(1,1,1)
	bottomDrawer.modulate = Color(1,1,1)
	drawer1.show()
	drawer2.hide()
	drawer3.hide()

func _on_middle_drawer_pressed() -> void:
	playDrawerSound()
	topDrawer.modulate = Color(1,1,1)
	middleDrawer.modulate = Color(1.4,1.4,1.4)
	bottomDrawer.modulate = Color(1,1,1)
	drawer1.hide()
	drawer2.show()
	drawer3.hide() 

func _on_bottom_drawer_pressed() -> void:
	playDrawerSound()
	topDrawer.modulate = Color(1,1,1)
	middleDrawer.modulate = Color(1,1,1)
	bottomDrawer.modulate = Color(1.4,1.4,1.4)
	drawer1.hide()
	drawer2.hide()
	drawer3.show()

func key_pressed(key):
	if _done or key.disabled:
		return

	if key.get_meta("id") == correctKeyID:
		playKeySound()
		winLabel.text = "Correct!"
		win()
	else:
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

func set_buttons_disabled(disabled: bool) -> void:
	for button in keys + [topDrawer, middleDrawer, bottomDrawer]:
		button.disabled = disabled

func playDrawerSound():
	drawerOpen.play()
	await get_tree().create_timer(0.7).timeout
	drawerOpen.stop()

func playKeySound():
	keyClick.play()
	await get_tree().create_timer(0.5).timeout
	keyClick.stop()

func playIncorrectSound():
	incorrectInput.play()
	await get_tree().create_timer(0.3).timeout
	incorrectInput.stop()

func _on_key_1_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key1)

func _on_key_2_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key2)

func _on_key_3_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key3)

func _on_key_4_pressed() -> void:
	key_pressed($OpenDrawers/Drawer1/Key4)

func _on_key_5_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key5)

func _on_key_6_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key6)

func _on_key_7_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key7)

func _on_key_8_pressed() -> void:
	key_pressed($OpenDrawers/Drawer2/Key8)

func _on_key_9_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key9)

func _on_key_10_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key10)

func _on_key_11_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key11)
	
func _on_key_12_pressed() -> void:
	key_pressed($OpenDrawers/Drawer3/Key12)
