extends CanvasLayer
class_name CityPauseMenu

const SAVE_PATH := "user://city_life_india_save.cfg"
const SAVE_STORE = preload("res://scripts/save_game_store.gd")
var root_panel: PanelContainer
var backdrop_overlay: ColorRect
var main_buttons: VBoxContainer
var settings_panel: PanelContainer
var sensitivity_slider: HSlider
var volume_slider: HSlider

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 20
	_build_ui()
	_load_settings()
	_set_paused(false)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()
		get_viewport().set_input_as_handled()

func _toggle_pause() -> void:
	if settings_panel.visible:
		settings_panel.visible = false
		root_panel.visible = true
		backdrop_overlay.visible = true
		return
	_set_paused(not get_tree().paused)

func _set_paused(value: bool) -> void:
	get_tree().paused = value
	root_panel.visible = value
	backdrop_overlay.visible = value
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _build_ui() -> void:
	backdrop_overlay = ColorRect.new()
	backdrop_overlay.color = Color(0.015, 0.025, 0.035, 0.78)
	backdrop_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop_overlay.visible = false
	add_child(backdrop_overlay)
	root_panel = PanelContainer.new()
	root_panel.set_anchors_preset(Control.PRESET_CENTER)
	root_panel.position = Vector2(-220, -220)
	root_panel.custom_minimum_size = Vector2(440, 440)
	backdrop_overlay.add_child(root_panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	root_panel.add_child(layout)
	var heading := Label.new()
	heading.text = "CITY LIFE INDIA"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 28)
	layout.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "GAME PAUSED  ·  MARINA QUARTER"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	main_buttons = VBoxContainer.new()
	main_buttons.add_theme_constant_override("separation", 8)
	layout.add_child(main_buttons)
	_add_button(main_buttons, "RESUME", _resume)
	_add_button(main_buttons, "SAVE GAME", _save_game)
	_add_button(main_buttons, "SETTINGS", _open_settings)
	_add_button(main_buttons, "QUIT TO DESKTOP", _quit_game)
	settings_panel = PanelContainer.new()
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.position = Vector2(-240, -180)
	settings_panel.custom_minimum_size = Vector2(480, 360)
	settings_panel.visible = false
	backdrop_overlay.add_child(settings_panel)
	var settings_layout := VBoxContainer.new()
	settings_layout.add_theme_constant_override("separation", 14)
	settings_panel.add_child(settings_layout)
	var settings_title := Label.new()
	settings_title.text = "SETTINGS"
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings_title.add_theme_font_size_override("font_size", 24)
	settings_layout.add_child(settings_title)
	var sensitivity_label := Label.new()
	sensitivity_label.text = "Mouse sensitivity"
	settings_layout.add_child(sensitivity_label)
	sensitivity_slider = HSlider.new()
	sensitivity_slider.min_value = 0.0008
	sensitivity_slider.max_value = 0.006
	sensitivity_slider.step = 0.0001
	sensitivity_slider.value = 0.0022
	settings_layout.add_child(sensitivity_slider)
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	var volume_label := Label.new()
	volume_label.text = "Master volume"
	settings_layout.add_child(volume_label)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = 1.0
	settings_layout.add_child(volume_slider)
	volume_slider.value_changed.connect(_on_volume_changed)
	_add_button(settings_layout, "BACK", _close_settings)

func _add_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(0, 48)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(button)
	button.pressed.connect(callback)

func _resume() -> void:
	_set_paused(false)

func _open_settings() -> void:
	root_panel.visible = false
	backdrop_overlay.visible = true
	settings_panel.visible = true

func _close_settings() -> void:
	settings_panel.visible = false
	root_panel.visible = true
	backdrop_overlay.visible = true
	_save_settings()

func _save_game() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	if player and player.has_method("save_now"):
		player.save_now()
	for vehicle in get_tree().get_nodes_in_group("city_vehicle"):
		if vehicle.has_method("save_now"):
			vehicle.save_now()
	var story := get_tree().get_first_node_in_group("story_manager")
	if story and story.has_method("save_now"):
		story.save_now()
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud:
		hud.show_message("Game saved on this PC.")
	_set_paused(false)

func _quit_game() -> void:
	_save_settings()
	_save_game()
	get_tree().quit()

func _on_sensitivity_changed(value: float) -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	if player:
		player.mouse_sensitivity = value
	for vehicle in get_tree().get_nodes_in_group("city_vehicle"):
		vehicle.mouse_sensitivity = value
	_save_settings()

func _on_volume_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(value, 0.001)))
		AudioServer.set_bus_mute(bus, is_zero_approx(value))
	_save_settings()

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		sensitivity_slider.value = float(config.get_value("settings", "mouse_sensitivity", 0.0022))
		volume_slider.value = float(config.get_value("settings", "master_volume", 1.0))
	_on_sensitivity_changed(sensitivity_slider.value)
	_on_volume_changed(volume_slider.value)

func _save_settings() -> void:
	var config := SAVE_STORE.load_config(SAVE_PATH)
	config.set_value("settings", "mouse_sensitivity", sensitivity_slider.value)
	config.set_value("settings", "master_volume", volume_slider.value)
	SAVE_STORE.save_config(config, SAVE_PATH)
