extends Sprite2D

@export var highlight_color := Color(1.3, 1.18, 0.9, 1.0)
@export var pulse_speed := 1.5

@onready var normal_color := self_modulate
@onready var smoke: Node = $PotionSmoke
@onready var smoke_sound: AudioStreamPlayer2D = $SmokeSound

var _t := 0.0

# smoke emitted and smoke sound played 
func _ready() -> void:
	smoke.one_shot = false
	smoke.emitting = true
	smoke_sound.play()

# slow glow pulse on the cauldron
func _process(delta: float) -> void:
	_t += delta
	var k := (sin(_t * pulse_speed) + 1.0) * 0.5
	self_modulate = normal_color.lerp(normal_color * highlight_color, k)
