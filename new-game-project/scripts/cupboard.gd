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
@export var require_nearby := false          # true = player must be close to click

var is_open := false
var _player_near := false

@onready var sprite: Sprite2D = $Sprite2D
@onready var prompt: Label = $Prompt
@onready var body_shape: CollisionShape2D = $CollisionShape2D
@onready var zone: Area2D = $InteractArea
@onready var zone_shape: CollisionShape2D = $InteractArea/CollisionShape2D

func _ready() -> void:
	add_to_group("cupboards")
	var size: Vector2 = VARIANTS[variant]["size"]

	# Sprite sits above the origin, which is the cupboard's feet.
	sprite.centered = false
	sprite.position = Vector2(-size.x / 2.0, -size.y)

	# New shapes per instance so different sizes don't share one.
	var solid := RectangleShape2D.new()
	solid.size = Vector2(size.x, FOOT_H)
	body_shape.shape = solid
	body_shape.position = Vector2(0, -FOOT_H / 2.0)

	var area := RectangleShape2D.new()
	area.size = Vector2(size.x + 24, 48)
	zone_shape.shape = area
	zone_shape.position = Vector2.ZERO

	prompt.text = "Click to open"
	prompt.hide()

	_update_sprite()
	zone.body_entered.connect(_on_body_entered)
	zone.body_exited.connect(_on_body_exited)

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.pressed
			and event.button_index == MOUSE_BUTTON_LEFT):
		return
	if require_nearby and not _player_near:
		return
	var click = sprite.make_input_local(event)
	if sprite.get_rect().has_point(click.position):
		get_viewport().set_input_as_handled()
		interact()

func _update_sprite() -> void:
	var path: String = ART % [variant, "open" if is_open else "closed"]
	if ResourceLoader.exists(path):
		sprite.texture = load(path)
	else:
		push_warning("Missing cupboard art: " + path)

func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_near = true
		_show_prompt()

func _show_prompt() -> void:
	var view = get_viewport_rect().grow(-10.0)
	var to_screen = get_global_transform_with_canvas()
	prompt.position = Vector2(-prompt.size.x / 2.0, sprite.position.y - prompt.size.y - 2.0)
	if (to_screen * prompt.position).y < view.position.y:
		prompt.position.y = sprite.position.y + sprite.get_rect().size.y + 2.0

	var screen_rect = to_screen * Rect2(prompt.position, prompt.size)
	var screen_position = screen_rect.position.clamp(view.position, view.end - screen_rect.size)
	prompt.position = to_screen.affine_inverse() * screen_position
	prompt.show()

func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_player_near = false
		prompt.hide()


func interact() -> void:
	opened.emit(self)          # main.gd decides what happens next

func mark_open() -> void:
	is_open = true
	_update_sprite()
