extends Control

# paths point to scene nodes marked as unique
@onready var master_volume_slider: HSlider = %MasterVolumeSlider
@onready var volume_percent: Label = %VolumePercent

# each key names a setting, and each value is its CheckButton.
@onready var toggle_buttons: Dictionary[String, CheckButton] = {
	"skip_word_scrambles": %SkipWordScrambles,
	"key_and_drawer_labels": %KeyAndDrawerLabels,
	"intense_shaking": %IntenseShaking,
	"visibility_aids": %VisibilityAids,
	"game_hints": %GameHints,
	"symptom_hints": %SymptomHints,
}

func _ready() -> void:
	for setting_name in toggle_buttons:
		var button: CheckButton = toggle_buttons[setting_name]
		# sends the new on/off value first. bind adds the setting name after it.
		button.toggled.connect(_on_option_toggled.bind(setting_name))

	# Show the current choices when the menu loads.
	_refresh_settings()

func open() -> void:
	IntroMusic.menu_click.play_click()
	show()
	# Start keyboard navigation at the first control in the menu.
	master_volume_slider.grab_focus()

func _input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed("ui_cancel"):
		# Consume Esc here so it can't also skip the story.
		get_viewport().set_input_as_handled()
		IntroMusic.menu_click.play_click()
		hide()

func _on_master_volume_changed(value: float) -> void:
	# The slider sends a percentage. The settings script applies it to the audio.
	volume_percent.text = str(roundi(value)) + "%"
	PlayerSettings.set_master_volume(value)

func _on_restore_defaults_pressed() -> void:
	IntroMusic.menu_click.play_click()
	PlayerSettings.restore_defaults()
	# Redraw every control from the values that were just reset.
	_refresh_settings()

func _refresh_settings() -> void:
	#copy the current settings into the menu without sending change signals
	var current_volume: float = PlayerSettings.master_volume
	master_volume_slider.set_value_no_signal(current_volume)
	volume_percent.text = str(roundi(current_volume)) + "%"

	for setting_name in toggle_buttons:
		var button: CheckButton = toggle_buttons[setting_name]
		var is_on: bool = PlayerSettings.options[setting_name]
		button.set_pressed_no_signal(is_on)
		_update_switch_label(setting_name, is_on)

func _on_option_toggled(enabled: bool, option: String) -> void:
	#keep the on/off label and the players current choice in sync
	_update_switch_label(option, enabled)
	PlayerSettings.set_option(enabled, option)

func _update_switch_label(option: String, enabled: bool) -> void:
	#switch and its state label are siblings in same row
	var state: Label = toggle_buttons[option].get_parent().get_node("State")
	state.text = "On" if enabled else "Off"


func _on_back_pressed() -> void:
	# Consume Esc here so it can't also skip the story.
	get_viewport().set_input_as_handled()
	IntroMusic.menu_click.play_click()
	hide()
