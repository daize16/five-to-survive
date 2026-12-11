extends Sprite2D

@export var highlight_color := Color(1.3, 1.18, 0.9, 1.0)
@export var pulse_speed := 1.5

@onready var normal_color := self_modulate
@onready var smoke: Node = $PotionSmoke
@onready var smoke_sound: AudioStreamPlayer2D = $SmokeSound

# how long the cauldron has been glowing for
var _glow_time := 0.0

func _ready() -> void:
	# keep the smoke going and play its sound
	smoke.one_shot = false
	smoke.emitting = true
	smoke_sound.play()

# slow glow pulse on the cauldron
func _process(delta: float) -> void:
	_glow_time += delta
	# sin goes from -1 to 1 so change it to 0 to 1
	var glow_amount := remap(sin(_glow_time * pulse_speed), -1.0, 1.0, 0.0, 1.0)
	# fade between the normal colour and the highlight colour
	self_modulate = normal_color.lerp(normal_color * highlight_color, glow_amount)
