extends Node

# this autoload stays alive when a run restarts and quitting the game clears it
const DEFAULT_MASTER_VOLUME := 50.0

const DEFAULT_OPTIONS: Dictionary[String, bool] = {
	"visibility_aids": false,
	"skip_word_scrambles": false,
	"key_and_drawer_labels": false,
	"intense_shaking": true,
	"game_hints": true,
	"symptom_hints": true,
}

#copy the defaults so changes during play don't alter the reset values
var master_volume := DEFAULT_MASTER_VOLUME
var options: Dictionary[String, bool] = DEFAULT_OPTIONS.duplicate()

func _ready() -> void:
	#do the default volume when the game launches
	_apply_master_volume()

func set_option(enabled: bool, option: String) -> void:
	#minigames read the current choice from options when they start
	options[option] = enabled

func set_master_volume(percent: float) -> void:
	# keep the value in the same 0–100 range as the slider
	master_volume = clampf(percent, 0.0, 100.0)
	_apply_master_volume()

func restore_defaults() -> void:
	options = DEFAULT_OPTIONS.duplicate()
	set_master_volume(DEFAULT_MASTER_VOLUME)

func _apply_master_volume() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	#0 mutes the bus and oher percentages map to a gain between 0 and 1
	AudioServer.set_bus_mute(master_bus, master_volume == 0.0)
	if master_volume > 0.0:
		AudioServer.set_bus_volume_linear(master_bus, master_volume / 100.0)
