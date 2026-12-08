extends Sprite2D

@export var highlight_color := Color(1.3, 1.18, 0.9, 1.0)

@onready var normal_color := self_modulate
@onready var inventory: CenterContainer = $CauldronInventory
@onready var slots: HBoxContainer = $CauldronInventory/Contents/Slots

func _process(_delta: float) -> void:
	var nearby := GameState.player_is_near(global_position)
	var hovered := is_pixel_opaque(get_local_mouse_position())
	var highlighted := nearby and hovered

	# highlight when player is near/hovering mouse over
	self_modulate = normal_color * highlight_color if highlighted else normal_color
	inventory.visible = highlighted

func fill_ingredient_slot(slot_index: int, ingredient_id: String) -> void:
	var slot := slots.get_child(slot_index)
	var icon: TextureRect = slot.get_node("Icon")
	icon.texture = IngredientDB.get_texture(ingredient_id)
