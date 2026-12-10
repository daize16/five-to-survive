extends Control

const INGREDIENTS := ["gravemoss", "well_water", "shattered_mirror", "raven_feather", "belladonna_berries"]

@export var cauldron_texture: Texture2D          # drag your cauldron sprite here (optional)
@export var cauldron_scale := 3.0
@export var ingredient_scale := 2.0
@export var glow_color := Color("5fbf5a")        # sickly green, try a purple for a different mood

var _t := 0.0
var _sprites: Array[Sprite2D] = []
var _bases: Array[Vector2] = []
var _cauldron: Sprite2D
var _bubbles: Array = []                         # each: {pos, speed, size, drift}
var _spawn_timer := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	resized.connect(_layout)

	if cauldron_texture:
		_cauldron = Sprite2D.new()
		_cauldron.texture = cauldron_texture
		_cauldron.scale = Vector2.ONE * cauldron_scale
		add_child(_cauldron)

	for id in INGREDIENTS:
		var s := Sprite2D.new()
		s.texture = IngredientDB.get_texture(id)
		s.scale = Vector2.ONE * ingredient_scale
		add_child(s)
		_sprites.append(s)
	_layout()

func _cauldron_center() -> Vector2:
	return Vector2(size.x * 0.5, size.y * 0.62)

func _layout() -> void:
	var c := _cauldron_center()
	if _cauldron:
		_cauldron.position = c.round()

	# Five ingredients on an arc above the cauldron
	_bases.clear()
	var radius := minf(size.x, size.y) * 0.3
	for i in _sprites.size():
		var a := deg_to_rad(lerpf(215.0, 325.0, float(i) / (_sprites.size() - 1)))
		var p := c + Vector2(cos(a), sin(a)) * radius
		_bases.append(p)
		_sprites[i].position = p.round()

func _process(delta: float) -> void:
	_t += delta

	# Bob each ingredient, slightly out of step
	for i in _sprites.size():
		_sprites[i].position = (_bases[i] + Vector2(0, sin(_t * 1.6 + i * 1.3) * 3.0)).round()

	# Bubbles rise from the cauldron
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = randf_range(0.15, 0.4)
		var c := _cauldron_center()
		_bubbles.append({
			"pos": c + Vector2(randf_range(-22.0, 22.0), -18.0),
			"speed": randf_range(18.0, 34.0),
			"size": [2.0, 3.0, 4.0].pick_random(),
			"drift": randf() * TAU,
		})
	for b in _bubbles:
		b.pos.y -= b.speed * delta
		b.pos.x += sin(_t * 2.0 + b.drift) * 4.0 * delta
	_bubbles = _bubbles.filter(func(b): return b.pos.y > _cauldron_center().y - 110.0)

	queue_redraw()

func _draw() -> void:
	var c := _cauldron_center()
	var pulse := 0.85 + 0.15 * sin(_t * 1.4)

	# Stepped glow behind the cauldron, so the rings stay pixel-chunky
	for i in 7:
		var r := (size.y * 0.42) * (1.0 - float(i) / 7.0) * pulse
		draw_circle(c + Vector2(0, -10), r, Color(glow_color, 0.035))

	# Simple pot if no cauldron sprite was assigned
	if cauldron_texture == null:
		draw_circle(c + Vector2(0, 6), 34, Color("1b1620"))
		draw_rect(Rect2(c + Vector2(-34, -22), Vector2(68, 14)), Color("2b2433"))
		draw_rect(Rect2(c + Vector2(-30, -20), Vector2(60, 6)), glow_color.darkened(0.2))

	# Bubbles
	for b in _bubbles:
		var fade := clampf((b.pos.y - (c.y - 110.0)) / 90.0, 0.0, 1.0)
		var sz: float = b.size
		draw_rect(Rect2((b.pos - Vector2(sz, sz) / 2.0).round(), Vector2(sz, sz)), Color(glow_color.lightened(0.4), fade * 0.9))
