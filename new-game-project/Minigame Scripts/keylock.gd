extends Control

@export var lockImages: Array[Texture2D] = []
@export var keyImages: Array[Texture2D] = []

@onready var keys: Array = []
@onready var lockDisplay = $LockImage
@onready var drawer1 = $OpenDrawers/Drawer1
@onready var drawer2 = $OpenDrawers/Drawer2
@onready var drawer3 = $OpenDrawers/Drawer3

var correctKeyID

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	drawer1.hide()
	drawer2.hide()
	drawer3.hide()
	var correctKeyID = randi_range(0, lockImages.size()-1)
	lockDisplay.texture = lockImages[correctKeyID]
	print(correctKeyID)
	
	keys.append_array($OpenDrawers/Drawer1.get_children())
	keys.append_array($OpenDrawers/Drawer2.get_children())
	keys.append_array($OpenDrawers/Drawer3.get_children())
	
	for i in range(keyImages.size()):
		keyImages[i].set_meta("id", (i))
		lockImages[i].set_meta("id", (i))
	
	keys.shuffle()
	var counter = 1
	
	for i in range(keys.size()):
		keys[i].texture_normal = keyImages[i]
	


func _on_top_drawer_pressed() -> void:
	print("show drawer 1")
	drawer1.show()
	drawer2.hide()
	drawer3.hide()


func _on_middle_drawer_pressed() -> void:
	print("show drawer 2")
	drawer1.hide()
	drawer2.show()
	drawer3.hide() 

func _on_bottom_drawer_pressed() -> void:
	print("show drawer 3")
	drawer1.hide()
	drawer1.hide()
	drawer3.show()
