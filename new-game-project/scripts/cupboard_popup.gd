extends CanvasLayer
# tell Main which ingredient was clicked and where it is
signal ingredient_selected(cupboard: Cupboard, ingredient_id: String)

const SCALE := 2                         # popup art and ingredients are shown at x2
const POPUP_ART := "res://assets/cupboards/cupboard_%s_popup.png"

@onready var stage: Control = $Stage
@onready var name_label: Label = $NameLabel
@onready var hint: Label = $Hint

var _cupboard: Cupboard

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func open_for(cupboard: Cupboard) -> void:
	_cupboard = cupboard
	_rebuild()
	show()
	get_tree().paused = true             # freezes the player while it's open

func close() -> void:
	hide()
	get_tree().paused = false

func _rebuild() -> void:
	for child in stage.get_children():
		child.queue_free()
	name_label.text = ""

	var vp: Vector2 = get_viewport().get_visible_rect().size
	var art := _cupboard.drawer_popup
	if art == null:
		art = load(POPUP_ART % _cupboard.variant)
	var art_size := Vector2(art.get_size()) * SCALE

	# Centre the open cupboard on screen
	stage.size = art_size
	stage.position = ((vp - art_size) / 2.0).round()

	var bg := TextureRect.new()
	bg.texture = art
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	bg.size = art_size
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(bg)

	# Labels under the cupboard
	name_label.size = Vector2(vp.x - 16.0, 24.0)
	var label_y = minf(stage.position.y + art_size.y + 4.0, vp.y - name_label.size.y - 8.0)
	name_label.position = Vector2(8.0, label_y)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.size = Vector2(vp.x, 16)
	hint.position = Vector2(0, vp.y - 20)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Place this cupboard's ingredients into its shelf slots
	var ingredient_ids: Array = GameState.contents[_cupboard.cupboard_id]
	var slots := _cupboard.ingredient_slots()

	for i in mini(ingredient_ids.size(), slots.size()):
		var ingredient_id: String = ingredient_ids[i]
		var btn := TextureButton.new()
		btn.texture_normal = IngredientDB.get_texture(ingredient_id)
		btn.ignore_texture_size = true
		btn.stretch_mode = TextureButton.STRETCH_SCALE
		btn.custom_minimum_size = Vector2(16, 16) * SCALE
		btn.size = Vector2(16, 16) * SCALE
		btn.position = slots[i] * SCALE
		btn.pressed.connect(_on_item_pressed.bind(ingredient_id))
		btn.mouse_entered.connect(func():
			btn.modulate = Color(1.3, 1.3, 1.3)
			name_label.text = IngredientDB.display_name(ingredient_id))
		btn.mouse_exited.connect(func():
			btn.modulate = Color.WHITE
			name_label.text = "")
		stage.add_child(btn)


func _on_item_pressed(ingredient_id: String) -> void:
	ingredient_selected.emit(_cupboard, ingredient_id)
