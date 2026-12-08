class_name Cupboard
extends StaticBody2D

signal opened(cupboard: Cupboard)

const ART := "res://assets/cupboards/cupboard_%s_%s.png"
const FOOT_H := 12.0

const VARIANTS := {
	"cabinet":    {"size": Vector2(32, 32), "slots": [Vector2(14, 12), Vector2(50, 12), Vector2(32, 36)]},
	"dresser":  {"size": Vector2(32, 32), "slots": [Vector2(8, 18), Vector2(31, 18), Vector2(54, 18)]},
	"wardrobe":   {"size": Vector2(32, 48), "slots": [Vector2(50, 20), Vector2(50, 48), Vector2(18, 72)]},
	"bush": {"size": Vector2(32, 32), "slots": [Vector2(10, 30), Vector2(32, 30), Vector2(54, 30)]},
	"berry_bush": {"size": Vector2(32, 32), "slots": [Vector2(10, 30), Vector2(32, 30), Vector2(54, 30)]},
	"hedge":  {"size": Vector2(48, 32), "slots": [Vector2(10, 30), Vector2(32, 30), Vector2(54, 30)]},
	"grave": {"size": Vector2(32, 32), "slots": [Vector2(32, 30), Vector2(10, 30), Vector2(54, 30)]},
	"well":  {"size": Vector2(32, 32), "slots": [Vector2(32, 30), Vector2(10, 30), Vector2(54, 30)]},
}

@export_enum("cabinet", "dresser", "wardrobe", "bush", "berry_bush", "hedge", "grave", "well") var variant: String = "cabinet"
@export var cupboard_id := "cupboard_1"      # must be unique per cupboard
@export var fixed_ingredient := ""           # always inside this container, and nowhere else
@export_enum("inside", "outside") var ingredient_area: String = "inside" #dropdown for inspecotr
@export var interaction_name := ""
@export var minigame_scene: PackedScene
@export var drawer_popup: Texture2D
@export var drawer_hitbox := Rect2(-16, -32, 32, 32)
@export var drawer_slot := Vector2(32, 30)

@export var opening_sound: AudioStreamPlayer2D
@export var opening_sound_start_seconds := 0.0
@export var highlight_color := Color(1.3, 1.18, 0.9, 1.0)

var is_open := false

@onready var sprite := get_node_or_null("Sprite2D") as Sprite2D
@onready var flame := get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
@onready var highlight_sprite: CanvasItem = sprite if sprite != null else flame
@onready var normal_color := highlight_sprite.self_modulate
@onready var prompt := get_node_or_null("Prompt") as Label
@onready var body_shape: CollisionShape2D = $CollisionShape2D

func _ready() -> void:
	add_to_group("cupboards")
	if drawer_popup != null:
		return

	var size: Vector2 = VARIANTS[variant]["size"]

	# Sprite sits above the origin, which is the cupboard's feet.
	sprite.centered = false
	sprite.position = Vector2(-size.x / 2.0, -size.y)

	# New shapes per instance so different sizes don't share one.
	var solid := RectangleShape2D.new()
	solid.size = Vector2(size.x, FOOT_H)
	body_shape.shape = solid
	body_shape.position = Vector2(0, -FOOT_H / 2.0)

	prompt.text = "Click to open"
	prompt.hide()

	_update_sprite()

func _process(_delta: float) -> void:
	var nearby := GameState.player_is_near(global_position)
	var hovered := _is_point_over(get_local_mouse_position())
	# highlight when player is near/hovering mouse over
	highlight_sprite.self_modulate = normal_color * highlight_color if nearby and hovered else normal_color
	if prompt == null:
		return

	if minigame_scene != null and drawer_popup != null:
		prompt.visible = nearby or hovered
		if prompt.visible:
			prompt.text = interaction_name.capitalize() + ("\nClick to test" if nearby else "")
		return

	if nearby:
		if not prompt.visible:
			_show_prompt()
	else:
		prompt.hide()

func _is_point_over(local_point: Vector2) -> bool:
	if drawer_popup != null:
		return drawer_hitbox.has_point(local_point)
	return sprite.get_rect().has_point(sprite.transform.affine_inverse() * local_point)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if not _is_point_over(make_input_local(event).position):
		return

	get_viewport().set_input_as_handled()
	interact()

func ingredient_slots() -> Array:
	if drawer_popup != null:
		return [drawer_slot]
	return VARIANTS[variant]["slots"]

func _update_sprite() -> void:
	if drawer_popup != null:
		if flame != null:
			flame.play("open" if is_open else "closed")
		return

	var path: String = ART % [variant, "open" if is_open else "closed"]
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
	else:
		push_warning("Missing cupboard art: " + path)

func _show_prompt() -> void:
	var view = get_viewport_rect().grow(-10.0)
	var to_screen = get_global_transform_with_canvas()
	var sprite_rect := sprite.get_rect()
	prompt.position = sprite.position + Vector2(
		sprite_rect.get_center().x - prompt.size.x / 2.0,
		sprite_rect.position.y - prompt.size.y - 2.0
	)
	if (to_screen * prompt.position).y < view.position.y:
		prompt.position.y = sprite.position.y + sprite_rect.end.y + 2.0

	var screen_rect = to_screen * Rect2(prompt.position, prompt.size)
	var screen_position = screen_rect.position.clamp(view.position, view.end - screen_rect.size)
	prompt.position = to_screen.affine_inverse() * screen_position
	prompt.show()

func interact() -> void:
	opened.emit(self)          # main.gd decides what happens next

func mark_open() -> void:
	is_open = true
	_update_sprite()
