extends Sprite2D

@export var speed := 1.4
@export var min_alpha := 0.55
@export var max_alpha := 1.0
@export var pulse_size := 0.06       # how much it swells

var _t := 0.0
var _base_scale: Vector2

func _ready() -> void:
	_base_scale = scale

func _process(delta: float) -> void:
	_t += delta
	var k := (sin(_t * speed) + 1.0) * 0.5          # 0..1
	modulate.a = lerpf(min_alpha, max_alpha, k)
	scale = _base_scale * (1.0 + pulse_size * k)
