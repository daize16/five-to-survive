extends Sprite2D

@export var highlight_color := Color(1.3, 1.18, 0.9, 1.0)
@export var pulse_speed := 1.5
@export var sparkle_gap := Vector2(1.5, 3.0)   # seconds between sparkle bursts

@onready var normal_color := self_modulate
@onready var smoke: Node = $PotionSmoke
@onready var smoke_sound: AudioStreamPlayer2D = $SmokeSound

var _t := 0.0

func _ready() -> void:
	smoke.one_shot = false
	smoke.emitting = true
	smoke_sound.play()

# Slow glow pulse on the cauldron itself
func _process(delta: float) -> void:
	_t += delta
	var k := (sin(_t * pulse_speed) + 1.0) * 0.5
	self_modulate = normal_color.lerp(normal_color * highlight_color, k)
