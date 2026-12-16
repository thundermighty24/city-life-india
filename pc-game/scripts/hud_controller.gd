extends CanvasLayer

var stamina_bar: ProgressBar
var stamina_label: Label
var hygiene_bar: ProgressBar
var hygiene_label: Label
var health_bar: ProgressBar
var health_label: Label
var armour_bar: ProgressBar
var armour_label: Label
var weapon_status_label: Label
var minimap_camera: Camera3D
var minimap_player: Node3D
var objective_marker: Label
var minimap_container: SubViewportContainer
var objective_distance_label: Label
var world_clock_label: Label
var weather_label: Label
var cash_label: Label
var minimap_heading: Label
var shop_panel: PanelContainer
var shop_list: VBoxContainer
var shop_title: Label
var shop_mode := "shop"
var shop_category := "food"
var dealership_mode := false
var property_mode := false
var home_terminal: Node
var property_management_terminal: Node
var city_services_terminal: Node
var journal_panel: PanelContainer
var journal_body: Label

func _ready() -> void:
	add_to_group("game_hud")
	_build_stamina_display()
	_build_health_display()
	_build_armour_display()
	_build_weapon_status_display()
	_build_hygiene_display()
	_build_minimap()
	_build_world_clock()
	_build_cash_display()
	_build_mission_journal()
	_apply_graphics_upgrade_theme()

func _apply_graphics_upgrade_theme() -> void:
	var ui_theme := Theme.new()
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.055, 0.07, 0.91)
	panel_style.border_color = Color(0.24, 0.61, 0.64, 0.88)
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel_style.shadow_color = Color(0.0, 0.0, 0.0, 0.28)
	panel_style.shadow_size = 3
	ui_theme.set_stylebox("panel", "PanelContainer", panel_style)
	ui_theme.set_stylebox("panel", "Panel", panel_style)
	var button_normal := StyleBoxFlat.new()
	button_normal.bg_color = Color(0.055, 0.13, 0.16, 0.96)
	button_normal.border_color = Color(0.20, 0.52, 0.57, 0.88)
	button_normal.set_border_width_all(1)
	button_normal.set_corner_radius_all(6)
	var button_hover := StyleBoxFlat.new()
	button_hover.bg_color = Color(0.09, 0.23, 0.26, 0.98)
	button_hover.border_color = Color(0.42, 0.82, 0.77, 1.0)
	button_hover.set_border_width_all(1)
	button_hover.set_corner_radius_all(6)
	var button_pressed := StyleBoxFlat.new()
	button_pressed.bg_color = Color(0.025, 0.085, 0.10, 1.0)
	button_pressed.border_color = Color(0.78, 0.68, 0.39, 1.0)
	button_pressed.set_border_width_all(1)
	button_pressed.set_corner_radius_all(6)
	ui_theme.set_stylebox("normal", "Button", button_normal)
	ui_theme.set_stylebox("hover", "Button", button_hover)
	ui_theme.set_stylebox("pressed", "Button", button_pressed)
	ui_theme.set_stylebox("focus", "Button", button_hover)
	ui_theme.set_color("font_color", "Label", Color(0.88, 0.94, 0.91))
	ui_theme.set_color("font_color", "Button", Color(0.90, 0.96, 0.92))
	ui_theme.set_color("font_hover_color", "Button", Color(1.0, 0.91, 0.65))
	var bar_background := StyleBoxFlat.new()
	bar_background.bg_color = Color(0.025, 0.045, 0.052, 0.96)
	bar_background.set_corner_radius_all(4)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = Color(0.22, 0.72, 0.64, 1.0)
	bar_fill.set_corner_radius_all(4)
	ui_theme.set_stylebox("background", "ProgressBar", bar_background)
	ui_theme.set_stylebox("fill", "ProgressBar", bar_fill)
	var hud_layer := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(hud_layer):
		return
	for control in hud_layer.find_children("*", "Control", true, false):
		(control as Control).theme = ui_theme

func _build_stamina_display() -> void:
	stamina_label = Label.new()
	stamina_label.text = "STAMINA"
	stamina_label.anchor_left = 0.82
	stamina_label.anchor_right = 0.98
	stamina_label.anchor_top = 0.025
	stamina_label.anchor_bottom = 0.055
	stamina_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	stamina_label.add_theme_font_size_override("font_size", 15)
	add_child(stamina_label)
	stamina_bar = ProgressBar.new()
	stamina_bar.anchor_left = 0.82
	stamina_bar.anchor_right = 0.98
	stamina_bar.anchor_top = 0.06
	stamina_bar.anchor_bottom = 0.085
	stamina_bar.offset_left = 0
	stamina_bar.offset_right = 0
	stamina_bar.min_value = 0.0
	stamina_bar.max_value = 100.0
	stamina_bar.value = 100.0
	stamina_bar.show_percentage = false
	add_child(stamina_bar)


func _build_health_display() -> void:
	health_label = Label.new()
	health_label.text = "HEALTH"
	health_label.anchor_left = 0.02
	health_label.anchor_right = 0.18
	health_label.anchor_top = 0.025
	health_label.anchor_bottom = 0.055
	health_label.add_theme_font_size_override("font_size", 13)
	add_child(health_label)
	health_bar = ProgressBar.new()
	health_bar.anchor_left = 0.02
	health_bar.anchor_right = 0.18
	health_bar.anchor_top = 0.06
	health_bar.anchor_bottom = 0.085
	health_bar.min_value = 0.0
	health_bar.max_value = 100.0
	health_bar.value = 100.0
	health_bar.show_percentage = false
	add_child(health_bar)

func _build_armour_display() -> void:
	armour_label = Label.new()
	armour_label.text = "ARMOUR · NONE"
	armour_label.anchor_left = 0.02
	armour_label.anchor_right = 0.18
	armour_label.anchor_top = 0.095
	armour_label.anchor_bottom = 0.12
	armour_label.add_theme_font_size_override("font_size", 11)
	add_child(armour_label)
	armour_bar = ProgressBar.new()
	armour_bar.anchor_left = 0.02
	armour_bar.anchor_right = 0.18
	armour_bar.anchor_top = 0.12
	armour_bar.anchor_bottom = 0.145
	armour_bar.min_value = 0.0
	armour_bar.max_value = 70.0
	armour_bar.value = 0.0
	armour_bar.show_percentage = false
	add_child(armour_bar)

func _build_weapon_status_display() -> void:
	weapon_status_label = Label.new()
	weapon_status_label.anchor_left = 0.36
	weapon_status_label.anchor_right = 0.64
	weapon_status_label.anchor_top = 0.91
	weapon_status_label.anchor_bottom = 0.96
	weapon_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weapon_status_label.add_theme_font_size_override("font_size", 16)
	weapon_status_label.add_theme_color_override("font_color", Color(0.96, 0.9, 0.68))
	weapon_status_label.visible = false
	add_child(weapon_status_label)

func set_health(value: float, maximum: float = 100.0) -> void:
	if is_instance_valid(health_bar):
		health_bar.max_value = maxf(1.0, maximum)
		health_bar.value = clampf(value, 0.0, maximum)
		health_label.text = "HEALTH · %d%%" % roundi(value / maxf(maximum, 1.0) * 100.0)

func set_armour(value: float) -> void:
	if is_instance_valid(armour_bar):
		armour_bar.value = clampf(value * 100.0, 0.0, 70.0)
		armour_label.text = "ARMOUR · %d%%" % roundi(value * 100.0)

func set_weapon_status(item_id: String, loaded: int, capacity: int, reserve: int) -> void:
	if not is_instance_valid(weapon_status_label):
		return
	weapon_status_label.visible = not item_id.is_empty()
	if not item_id.is_empty():
		weapon_status_label.text = "%s   ·   %02d / %02d  +  %02d reserve" % [item_id.replace("_", " ").capitalize(), loaded, capacity, reserve]

func _build_hygiene_display() -> void:
	hygiene_label = Label.new()
	hygiene_label.text = "HYGIENE"
	hygiene_label.anchor_left = 0.82
	hygiene_label.anchor_right = 0.98
	hygiene_label.anchor_top = 0.095
	hygiene_label.anchor_bottom = 0.12
	hygiene_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hygiene_label.add_theme_font_size_override("font_size", 12)
	add_child(hygiene_label)
	hygiene_bar = ProgressBar.new()
	hygiene_bar.anchor_left = 0.82
	hygiene_bar.anchor_right = 0.98
	hygiene_bar.anchor_top = 0.12
	hygiene_bar.anchor_bottom = 0.145
	hygiene_bar.min_value = 0.0
	hygiene_bar.max_value = 100.0
	hygiene_bar.value = 100.0
	hygiene_bar.show_percentage = false
	add_child(hygiene_bar)

func _build_minimap() -> void:
	var frame := PanelContainer.new()
	frame.name = "MinimapFrame"
	frame.anchor_left = 1.0
	frame.anchor_right = 1.0
	frame.anchor_top = 0.12
	frame.anchor_bottom = 0.12
	frame.offset_left = -236
	frame.offset_right = -24
	frame.offset_top = 0
	frame.offset_bottom = 172
	add_child(frame)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	frame.add_child(stack)
	var heading := Label.new()
	heading.text = "MARINA QUARTER"
	minimap_heading = heading
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 12)
	stack.add_child(heading)
	minimap_container = SubViewportContainer.new()
	minimap_container.custom_minimum_size = Vector2(208, 140)
	minimap_container.stretch = true
	minimap_container.clip_contents = true
	stack.add_child(minimap_container)
	var map_viewport := SubViewport.new()
	map_viewport.name = "MinimapViewport"
	map_viewport.size = Vector2i(416, 280)
	map_viewport.transparent_bg = false
	map_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	map_viewport.world_3d = get_viewport().world_3d
	minimap_container.add_child(map_viewport)
	minimap_camera = Camera3D.new()
	minimap_camera.name = "MinimapCamera"
	minimap_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	minimap_camera.size = 100.0
	minimap_camera.position = Vector3(0, 65, 0)
	minimap_camera.rotation = Vector3(-PI / 2.0, 0, 0)
	minimap_camera.current = true
	map_viewport.add_child(minimap_camera)
	var marker := Label.new()
	marker.text = "▲"
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.add_theme_color_override("font_color", Color(1.0, 0.82, 0.2))
	marker.add_theme_font_size_override("font_size", 20)
	marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	marker.anchor_left = 0.5
	marker.anchor_right = 0.5
	marker.anchor_top = 0.5
	marker.anchor_bottom = 0.5
	marker.offset_left = -10
	marker.offset_right = 10
	marker.offset_top = -12
	marker.offset_bottom = 12
	minimap_container.add_child(marker)
	objective_marker = Label.new()
	objective_marker.text = "◆"
	objective_marker.add_theme_color_override("font_color", Color(1.0, 0.28, 0.18))
	objective_marker.add_theme_font_size_override("font_size", 18)
	objective_marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	objective_marker.size = Vector2(18, 18)
	objective_marker.visible = false
	minimap_container.add_child(objective_marker)
	objective_distance_label = Label.new()
	objective_distance_label.text = "OBJECTIVE · -- m"
	objective_distance_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	objective_distance_label.add_theme_font_size_override("font_size", 11)
	stack.add_child(objective_distance_label)
	minimap_player = get_tree().get_first_node_in_group("city_player")

	
func _build_cash_display() -> void:
	cash_label = Label.new()
	cash_label.name = "CashBalance"
	cash_label.anchor_left = 0.82
	cash_label.anchor_right = 0.98
	cash_label.anchor_top = 0.095
	cash_label.anchor_bottom = 0.135
	cash_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	cash_label.add_theme_font_size_override("font_size", 18)
	cash_label.add_theme_color_override("font_color", Color(0.72, 1.0, 0.72))
	add_child(cash_label)

func _build_world_clock() -> void:
	world_clock_label = Label.new()
	world_clock_label.name = "WorldClock"
	world_clock_label.anchor_left = 0.5
	world_clock_label.anchor_right = 0.5
	world_clock_label.anchor_top = 0.025
	world_clock_label.anchor_bottom = 0.075
	world_clock_label.offset_left = -90
	world_clock_label.offset_right = 90
	world_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	world_clock_label.add_theme_font_size_override("font_size", 22)
	world_clock_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.68))
	add_child(world_clock_label)
	weather_label = Label.new()
	weather_label.name = "WeatherStatus"
	weather_label.anchor_left = 0.5
	weather_label.anchor_right = 0.5
	weather_label.anchor_top = 0.075
	weather_label.anchor_bottom = 0.11
	weather_label.offset_left = -170
	weather_label.offset_right = 170
	weather_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weather_label.add_theme_font_size_override("font_size", 11)
	weather_label.add_theme_color_override("font_color", Color(0.78, 0.88, 0.93))
	add_child(weather_label)

func _process(_delta: float) -> void:
	var active_world := get_tree().current_scene
	if is_instance_valid(weather_label) and is_instance_valid(active_world) and active_world.has_method("get_weather_text"):
		weather_label.text = active_world.call("get_weather_text")
	if is_instance_valid(world_clock_label):
		var world := get_tree().current_scene
		if world and world.has_method("get_world_clock_text"):
			world_clock_label.text = world.get_world_clock_text()
	var player_for_cash := get_tree().get_first_node_in_group("city_player")
	if is_instance_valid(cash_label) and is_instance_valid(player_for_cash):
		cash_label.text = "₹ %d" % int(player_for_cash.cash_balance)
	if not is_instance_valid(minimap_player):
		minimap_player = get_tree().get_first_node_in_group("city_player")
	if is_instance_valid(minimap_player) and is_instance_valid(minimap_camera):
		if is_instance_valid(minimap_heading):
			var player_position: Vector3 = minimap_player.global_position
			minimap_heading.text = "EAST HARBOUR" if player_position.x > 70.0 and player_position.z > 55.0 else "MARINA QUARTER"
		minimap_camera.global_position = Vector3(minimap_player.global_position.x, 65.0, minimap_player.global_position.z)
		minimap_camera.rotation.y = minimap_player.global_rotation.y
	_update_objective_marker()

func _update_objective_marker() -> void:
	if not is_instance_valid(objective_marker) or not is_instance_valid(minimap_player):
		return
	var manager := get_tree().get_first_node_in_group("story_manager")
	var target: Node3D
	var courier := get_tree().get_first_node_in_group("courier_dispatcher")
	if is_instance_valid(courier) and courier.has_method("get_side_job_target"):
		target = courier.call("get_side_job_target") as Node3D
	if not is_instance_valid(target):
		if not manager or not manager.has_method("get_objective_target"):
			objective_marker.visible = false
			objective_distance_label.text = "NO ACTIVE OBJECTIVE"
			return
		target = manager.get_objective_target()
	if not is_instance_valid(target):
		objective_marker.visible = false
		objective_distance_label.text = "NO ACTIVE OBJECTIVE"
		return
	var relative := target.global_position - minimap_player.global_position
	var horizontal_distance := Vector2(relative.x, relative.z).length()
	objective_distance_label.text = "OBJECTIVE · %d m" % roundi(horizontal_distance)
	var angle := -minimap_player.global_rotation.y
	var local_x := relative.x * cos(angle) - relative.z * sin(angle)
	var local_z := relative.x * sin(angle) + relative.z * cos(angle)
	var map_width := 208.0
	var map_height := 140.0
	var px := map_width * 0.5 + local_x / 100.0 * 416.0 * 0.5
	var py := map_height * 0.5 + local_z / 100.0 * 280.0 * 0.5
	# Keep the objective visible at the minimap edge when it is outside the view.
	var map_center := Vector2(map_width * 0.5, map_height * 0.5)
	var marker_offset := Vector2(px, py) - map_center
	var edge_limit := Vector2(map_width * 0.5 - 12.0, map_height * 0.5 - 12.0)
	var scale_x := absf(marker_offset.x) / maxf(edge_limit.x, 1.0)
	var scale_y := absf(marker_offset.y) / maxf(edge_limit.y, 1.0)
	var edge_scale := maxf(1.0, maxf(scale_x, scale_y))
	var marker_position := map_center + marker_offset / edge_scale
	objective_marker.position = marker_position - Vector2(9.0, 9.0)
	objective_marker.rotation = atan2(marker_offset.y, marker_offset.x) + PI * 0.5
	objective_marker.visible = true

func set_stamina(value: float, sprinting: bool) -> void:
	if not is_instance_valid(stamina_bar):
		return
	stamina_bar.value = clampf(value, 0.0, 100.0)
	stamina_bar.visible = sprinting or value < 99.5
	stamina_label.visible = stamina_bar.visible


func set_hygiene(value: float) -> void:
	if is_instance_valid(hygiene_bar):
		hygiene_bar.value = clampf(value, 0.0, 100.0)
		hygiene_bar.visible = value < 99.5
		hygiene_label.visible = hygiene_bar.visible

func show_message(value: String) -> void:
	$Message.text = value
	$Message.visible = true

func show_dialogue(who: String, line: String) -> void:
	$DialoguePanel/Dialogue.text = who + "  ·  " + line
	$DialoguePanel.visible = true

func set_objective(value: String) -> void:
	$Panel/VBoxContainer/Objective.text = value
	_refresh_mission_journal()

func set_vehicle_speed(value: float) -> void:
	$Speedometer.visible = value >= 0.0
	if value >= 0.0:
		$Speedometer.text = "SPEED  %03d km/h" % roundi(value)


func open_city_services(terminal: Node) -> void:
	city_services_terminal = terminal
	property_mode = false
	shop_mode = "city_services"
	dealership_mode = false
	_build_inventory_panel_if_needed()
	shop_title.text = "CITY SERVICES · UTILITIES & INSURANCE"
	shop_panel.visible = true
	_refresh_city_services()

func _refresh_city_services() -> void:
	if not is_instance_valid(shop_list) or not is_instance_valid(city_services_terminal):
		return
	for child in shop_list.get_children():
		child.queue_free()
	var owned: Array[String] = city_services_terminal.call("get_owned_properties")
	var intro := Label.new()
	intro.text = "Manage household electricity, water, internet and optional home insurance. All charges are in-game currency."
	shop_list.add_child(intro)
	var bill_label := Label.new()
	bill_label.text = "ELECTRICITY ₹80  ·  WATER ₹45  ·  INTERNET ₹60\nTOTAL HOUSEHOLD BILL ₹%d\n%s" % [int(city_services_terminal.call("get_utility_bill")), str(city_services_terminal.call("get_utility_status"))]
	shop_list.add_child(bill_label)
	var pay := Button.new()
	pay.text = "PAY HOUSEHOLD UTILITIES"
	pay.pressed.connect(_pay_city_utilities)
	shop_list.add_child(pay)
	var separator := HSeparator.new()
	shop_list.add_child(separator)
	var insurance_heading := Label.new()
	insurance_heading.text = "HOME INSURANCE · PREMIUM ₹1,200 PER PROPERTY"
	shop_list.add_child(insurance_heading)
	if owned.is_empty():
		var empty := Label.new()
		empty.text = "Purchase a home at Marina Estates to activate utilities and insurance."
		shop_list.add_child(empty)
	for property_id in owned:
		var row := HBoxContainer.new()
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var heading := Label.new()
		heading.text = property_id.replace("_", " ").capitalize()
		details.add_child(heading)
		var status := Label.new()
		status.text = str(city_services_terminal.call("get_insurance_status", property_id))
		details.add_child(status)
		row.add_child(details)
		var insure := Button.new()
		var insured := str(city_services_terminal.call("get_insurance_status", property_id)) == "INSURED"
		insure.text = "POLICY ACTIVE" if insured else "INSURE · ₹1,200"
		insure.disabled = insured
		if not insured:
			insure.pressed.connect(_insure_city_home.bind(property_id))
		row.add_child(insure)
		var claim := Button.new()
		claim.text = "CLAIM ₹500"
		claim.disabled = not insured
		claim.pressed.connect(_claim_city_home_support.bind(property_id))
		row.add_child(claim)
		shop_list.add_child(row)

func _pay_city_utilities() -> void:
	if is_instance_valid(city_services_terminal):
		city_services_terminal.call("pay_utility_bill")
		_refresh_city_services()

func _insure_city_home(property_id: String) -> void:
	if is_instance_valid(city_services_terminal):
		city_services_terminal.call("insure_property", property_id)
		_refresh_city_services()

func _claim_city_home_support(property_id: String) -> void:
	if is_instance_valid(city_services_terminal):
		city_services_terminal.call("claim_insurance_support", property_id)
		_refresh_city_services()

func open_property_management(terminal: Node) -> void:
	property_management_terminal = terminal
	property_mode = false
	shop_mode = "property_management"
	dealership_mode = false
	_build_inventory_panel_if_needed()
	shop_title.text = "MARINA ESTATES · PORTFOLIO MANAGEMENT"
	shop_panel.visible = true
	_refresh_property_management()

func _refresh_property_management() -> void:
	if not is_instance_valid(shop_list):
		return
	for child in shop_list.get_children():
		child.queue_free()
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression):
		return
	var owned: Array[String] = progression.call("get_owned_properties")
	var intro := Label.new()
	intro.text = "Upgrade owned homes to double their rental income. Rent can be collected once every 10 minutes."
	shop_list.add_child(intro)
	var catalog: Array[Dictionary] = [
		{"id":"marina_room", "name":"Marina Quarter Starter Apartment", "rent":350, "cost":2500},
		{"id":"east_harbour_flat", "name":"East Harbour Waterfront Flat", "rent":650, "cost":4500},
		{"id":"old_town_house", "name":"Old Town Family House", "rent":900, "cost":7000}
	]
	var upgrades: Dictionary = progression.get("player_style").get("property_upgrades", {})
	for property in catalog:
		var property_id := str(property["id"])
		if not owned.has(property_id):
			continue
		var row := HBoxContainer.new()
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var heading := Label.new()
		heading.text = str(property["name"])
		details.add_child(heading)
		var upgraded := bool(upgrades.get(property_id, false))
		var income := int(property["rent"]) * (2 if upgraded else 1)
		var description := Label.new()
		description.text = "Rental income: ₹%d per collection · %s" % [income, "Premium upgrade installed" if upgraded else "Upgrade doubles rent"]
		details.add_child(description)
		row.add_child(details)
		var upgrade := Button.new()
		upgrade.text = "UPGRADED" if upgraded else "UPGRADE · ₹%d" % int(property["cost"])
		upgrade.disabled = upgraded
		if not upgraded and is_instance_valid(property_management_terminal):
			upgrade.pressed.connect(_upgrade_managed_property.bind(property_id))
		row.add_child(upgrade)
		shop_list.add_child(row)
	var collect := Button.new()
	collect.text = "COLLECT RENT"
	collect.pressed.connect(_collect_managed_rent)
	shop_list.add_child(collect)

func _upgrade_managed_property(property_id: String) -> void:
	if not is_instance_valid(property_management_terminal):
		return
	if property_management_terminal.call("upgrade_property", property_id):
		_refresh_property_management()
	else:
		show_message("Upgrade unavailable. Check your wallet or property ownership.")

func _collect_managed_rent() -> void:
	if is_instance_valid(property_management_terminal):
		property_management_terminal.call("collect_rent")
		_refresh_property_management()

func open_property_office() -> void:
	shop_mode = "property"
	property_mode = true
	dealership_mode = false
	_build_inventory_panel_if_needed()
	shop_title.text = "MARINA ESTATES · PROPERTY OFFICE"
	shop_panel.visible = true
	_refresh_shop_panel()

func open_garage() -> void:
	property_mode = false
	shop_mode = "garage"
	dealership_mode = false
	_build_inventory_panel_if_needed()
	shop_title.text = "RAFIQ AUTO WORKS · GARAGE"
	shop_panel.visible = true
	_refresh_shop_panel()

func open_shop(category: String = "food", market_title: String = "MARINA MARKET · SHOP") -> void:
	property_mode = false
	shop_mode = "shop"
	shop_category = category
	_build_inventory_panel_if_needed()
	shop_title.text = market_title
	shop_panel.visible = true
	_refresh_shop_panel()

func toggle_inventory() -> void:
	shop_mode = "inventory"
	_build_inventory_panel_if_needed()
	shop_title.text = "YOUR INVENTORY"
	shop_panel.visible = not shop_panel.visible
	if shop_panel.visible:
		_refresh_shop_panel()

func close_shop() -> void:
	if is_instance_valid(shop_panel):
		shop_panel.visible = false

func _build_inventory_panel_if_needed() -> void:
	if is_instance_valid(shop_panel):
		return
	shop_panel = PanelContainer.new()
	shop_panel.name = "ShopInventoryPanel"
	shop_panel.anchor_left = 0.5
	shop_panel.anchor_right = 0.5
	shop_panel.anchor_top = 0.5
	shop_panel.anchor_bottom = 0.5
	shop_panel.offset_left = -330
	shop_panel.offset_right = 330
	shop_panel.offset_top = -280
	shop_panel.offset_bottom = 280
	shop_panel.visible = false
	add_child(shop_panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	shop_panel.add_child(outer)
	var header := HBoxContainer.new()
	outer.add_child(header)
	shop_title = Label.new()
	shop_title.add_theme_font_size_override("font_size", 22)
	shop_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(shop_title)
	var close_button := Button.new()
	close_button.text = "CLOSE  [Esc]"
	close_button.pressed.connect(close_shop)
	header.add_child(close_button)
	var categories := HBoxContainer.new()
	categories.name = "ShopCategories"
	outer.add_child(categories)
	for category in ["food", "supplies", "equipment", "armor", "ammunition", "weapon", "clothing", "vehicle_upgrade", "vehicles"]:
		var category_button := Button.new()
		category_button.text = category.replace("_", " ").capitalize()
		category_button.pressed.connect(_select_shop_category.bind(category))
		categories.add_child(category_button)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(610, 390)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	outer.add_child(scroll)
	shop_list = VBoxContainer.new()
	shop_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(shop_list)

func _select_shop_category(category: String) -> void:
	property_mode = false
	shop_category = category
	dealership_mode = category == "vehicles"
	if dealership_mode:
		shop_title.text = "CITY MOTORS · DEALERSHIP"
	else:
		shop_title.text = "MARINA MARKET · SHOP"
	_refresh_shop_panel()

func _refresh_shop_panel() -> void:
	if not is_instance_valid(shop_list):
		return
	for child in shop_list.get_children():
		child.queue_free()
	if shop_mode == "property":
		_refresh_property_office()
		return
	var manager := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(manager):
		var missing := Label.new()
		missing.text = "Shop services are unavailable."
		shop_list.add_child(missing)
		return
	if shop_mode == "home":
		_refresh_home_customizer()
		return
	if shop_mode == "garage":
		_refresh_garage()
		return
	if shop_mode == "inventory":
		var catalogue: Array = manager.get_catalog()
		var owned_count := 0
		for item in catalogue:
			var amount := int(item.get("owned", 0))
			if amount <= 0:
				continue
			owned_count += 1
			var line := HBoxContainer.new()
			var name_label := Label.new()
			name_label.text = "%s  × %d" % [str(item.get("name", "Item")), amount]
			name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			line.add_child(name_label)
			var category_label := Label.new()
			category_label.text = str(item.get("category", "")).replace("_", " ").capitalize()
			line.add_child(category_label)
			if str(item.get("category", "")) in ["weapon", "clothing", "equipment", "armor"]:
				var equip_button := Button.new()
				var category := str(item.get("category", ""))
				equip_button.text = "EQUIPPED" if manager.get_equipped_item(category) == str(item.get("id", "")) else "EQUIP"
				equip_button.disabled = manager.get_equipped_item(category) == str(item.get("id", ""))
				equip_button.pressed.connect(_equip_inventory_item.bind(str(item.get("id", ""))))
				line.add_child(equip_button)
			if str(item.get("category", "")) in ["food", "supplies"]:
				var use_button := Button.new()
				use_button.text = "USE"
				use_button.pressed.connect(_consume_inventory_item.bind(str(item.get("id", ""))))
				line.add_child(use_button)
			shop_list.add_child(line)
		if owned_count == 0:
			var empty_label := Label.new()
			empty_label.text = "Your inventory is empty. Visit a shop to get started."
			shop_list.add_child(empty_label)
		return
	if dealership_mode:
		_refresh_dealership()
		return
	for item in manager.get_catalog(shop_category):
		var line := HBoxContainer.new()
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_label := Label.new()
		name_label.text = str(item.get("name", "Item"))
		name_label.add_theme_font_size_override("font_size", 16)
		details.add_child(name_label)
		var info := Label.new()
		info.text = "₹%d  ·  Owned: %d" % [int(item.get("price", 0)), int(item.get("owned", 0))]
		details.add_child(info)
		line.add_child(details)
		var buy_button := Button.new()
		buy_button.text = "BUY"
		buy_button.pressed.connect(_purchase_shop_item.bind(str(item.get("id", ""))))
		line.add_child(buy_button)
		shop_list.add_child(line)

func _purchase_shop_item(item_id: String) -> void:
	var manager := get_tree().get_first_node_in_group("world_inventory")
	if is_instance_valid(manager):
		manager.purchase(item_id, 1)
		_refresh_shop_panel()

func _consume_inventory_item(item_id: String) -> void:
	var manager := get_tree().get_first_node_in_group("world_inventory")
	if is_instance_valid(manager):
		if manager.use_item(item_id):
			show_message("Used %s." % item_id.replace("_", " "))
		_refresh_shop_panel()


func _equip_inventory_item(item_id: String) -> void:
	var manager := get_tree().get_first_node_in_group("world_inventory")
	if is_instance_valid(manager) and manager.equip_item(item_id):
		_refresh_shop_panel()

func _refresh_dealership() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression):
		return
	var vehicles := [
		{"id":"marina_sedan","name":"Marina Sedan","price":0,"description":"Your starter coastal sedan."},
		{"id":"east_harbour_hatch","name":"Harbour Hatch","price":18000,"description":"Compact and nimble for busy streets."},
		{"id":"coastal_utility","name":"Coastal Utility","price":32000,"description":"A practical utility vehicle for longer trips."}
	]
	for vehicle in vehicles:
		var row := HBoxContainer.new()
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_label := Label.new()
		name_label.text = str(vehicle.name)
		name_label.add_theme_font_size_override("font_size", 16)
		details.add_child(name_label)
		var info := Label.new()
		info.text = "%s  ·  ₹%d" % [str(vehicle.description), int(vehicle.price)]
		details.add_child(info)
		row.add_child(details)
		var button := Button.new()
		var owned: bool = bool(progression.call("owns_vehicle", str(vehicle.id)))
		button.text = "OWNED" if owned else "BUY"
		button.disabled = owned
		if not owned:
			button.pressed.connect(_purchase_vehicle.bind(str(vehicle.id), int(vehicle.price)))
		row.add_child(button)
		shop_list.add_child(row)

func _purchase_vehicle(vehicle_id: String, price: int) -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression) and progression.call("purchase_vehicle", vehicle_id, price):
		var scene := get_tree().current_scene
		var spawned := false
		if is_instance_valid(scene) and scene.has_method("spawn_owned_vehicle"):
			spawned = bool(scene.call("spawn_owned_vehicle", vehicle_id))
		show_message("Vehicle purchased and added to your city garage." if spawned else "Vehicle purchased. Use the garage to spawn it.")
	else:
		show_message("Vehicle purchase unavailable. Check your balance or ownership.")
	_refresh_shop_panel()

func _spawn_owned_vehicle_from_garage(vehicle_id: String) -> void:
	var scene := get_tree().current_scene
	if is_instance_valid(scene) and scene.has_method("spawn_owned_vehicle") and bool(scene.call("spawn_owned_vehicle", vehicle_id)):
		show_message("%s is available in the city." % vehicle_id.replace("_", " ").capitalize())
	else:
		show_message("This vehicle is not owned yet. Visit City Motors first.")
	_refresh_shop_panel()

func _refresh_garage() -> void:
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var garage_heading := Label.new()
	garage_heading.text = "YOUR GARAGE · OWNERSHIP & VEHICLE ACCESS"
	garage_heading.add_theme_font_size_override("font_size", 18)
	shop_list.add_child(garage_heading)
	if is_instance_valid(progression):
		var owned_vehicles: Array[String] = progression.call("get_owned_vehicles")
		var scene := get_tree().current_scene
		for vehicle_id in owned_vehicles:
			var row := HBoxContainer.new()
			var record := Label.new()
			record.text = "✓  %s%s" % [vehicle_id.replace("_", " ").capitalize(), " · STARTER" if vehicle_id == "marina_sedan" else " · OWNED"]
			record.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(record)
			var spawned := vehicle_id == "marina_sedan"
			if is_instance_valid(scene):
				spawned = spawned or is_instance_valid(scene.find_child("OwnedVehicle_" + vehicle_id, true, false))
			var access := Button.new()
			access.text = "IN CITY" if spawned else "SPAWN / DRIVE"
			access.disabled = spawned or vehicle_id not in ["east_harbour_hatch", "coastal_utility"]
			if not access.disabled:
				access.pressed.connect(_spawn_owned_vehicle_from_garage.bind(vehicle_id))
			row.add_child(access)
			shop_list.add_child(row)
		var style: Dictionary = progression.get("player_style")
		var plate := str(style.get("vehicle_registration_plate", "Not registered"))
		var registration := Label.new()
		registration.text = "Registration: %s" % plate
		shop_list.add_child(registration)
	if not is_instance_valid(vehicle):
		var missing := Label.new()
		missing.text = "No vehicle nearby. Spawn an owned car above or visit City Motors."
		shop_list.add_child(missing)
		return
	var condition := Label.new()
	condition.text = "Current vehicle · Fuel %.0f%% · Exterior condition %.0f%%" % [float(vehicle.get("fuel_level")), 100.0 - float(vehicle.get("dirt_level"))]
	shop_list.add_child(condition)
	var divider := HSeparator.new()
	shop_list.add_child(divider)
	var intro := Label.new()
	intro.text = "Rafiq Auto Works · Tune and maintain your current vehicle. Upgrades persist between sessions."
	shop_list.add_child(intro)
	var upgrades := [
		{"id":"engine","name":"Engine tune","price":4500,"detail":"Higher top speed and acceleration."},
		{"id":"handling","name":"Handling package","price":3200,"detail":"Sharper steering response."},
		{"id":"brakes","name":"Performance brakes","price":2800,"detail":"Stronger braking force."}
	]
	for item in upgrades:
		var levels: Dictionary = vehicle.get("upgrade_levels")
		var level := int(levels.get(str(item.id), 0))
		var row := HBoxContainer.new()
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var name_label := Label.new()
		name_label.text = "%s · LEVEL %d/3" % [str(item.name), level]
		details.add_child(name_label)
		var detail_label := Label.new()
		detail_label.text = "%s · ₹%d" % [str(item.detail), int(item.price)]
		details.add_child(detail_label)
		row.add_child(details)
		var buy := Button.new()
		buy.text = "MAXED" if level >= 3 else "UPGRADE"
		buy.disabled = level >= 3
		buy.pressed.connect(_purchase_garage_upgrade.bind(str(item.id), int(item.price)))
		row.add_child(buy)
		shop_list.add_child(row)
	var paint_row := HBoxContainer.new()
	var paint_info := Label.new()
	paint_info.text = "Body paint · six coastal colours"
	paint_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	paint_row.add_child(paint_info)
	var paint_button := Button.new()
	paint_button.text = "CHANGE PAINT"
	paint_button.pressed.connect(vehicle.cycle_paint)
	paint_row.add_child(paint_button)
	shop_list.add_child(paint_row)

func _purchase_garage_upgrade(upgrade_id: String, price: int) -> void:
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(vehicle) or not is_instance_valid(player):
		show_message("Garage service unavailable.")
		return
	var levels: Dictionary = vehicle.get("upgrade_levels")
	if int(levels.get(upgrade_id, 0)) >= 3:
		show_message("This upgrade is already at maximum level.")
		return
	if int(player.get("cash_balance")) < price:
		show_message("Not enough cash for this garage upgrade.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) - price)
	if player.has_method("save_now"):
		player.call("save_now")
	vehicle.apply_upgrade(upgrade_id)
	show_message("%s upgraded. New performance saved." % upgrade_id.capitalize())
	_refresh_shop_panel()

func _refresh_property_office() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression):
		return
	var intro := Label.new()
	intro.text = "Buy a home in the city. Ownership is saved to your profile."
	shop_list.add_child(intro)
	var properties := [
		{"id":"marina_room","name":"Marina Quarter · Starter Apartment","price":12000,"description":"A modest first home near the market."},
		{"id":"east_harbour_flat","name":"East Harbour · Waterfront Flat","price":28000,"description":"A compact flat overlooking the working harbour."},
		{"id":"old_town_house","name":"Old Town · Family House","price":45000,"description":"A larger home in a quieter neighbourhood."}
	]
	for property in properties:
		var row := HBoxContainer.new()
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var heading := Label.new()
		heading.text = str(property.name)
		heading.add_theme_font_size_override("font_size", 16)
		details.add_child(heading)
		var description := Label.new()
		description.text = "%s · ₹%d" % [str(property.description), int(property.price)]
		details.add_child(description)
		row.add_child(details)
		var buy := Button.new()
		var owned: bool = bool(progression.call("owns_property", str(property.id)))
		buy.text = "OWNED" if owned else "BUY HOME"
		buy.disabled = owned
		if not owned:
			buy.pressed.connect(_purchase_property.bind(str(property.id), int(property.price)))
		row.add_child(buy)
		shop_list.add_child(row)

func _purchase_property(property_id: String, price: int) -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression) and progression.call("purchase_property", property_id, price):
		show_message("Home purchased! Your property ownership has been saved.")
	else:
		show_message("Purchase unavailable. Check your balance or ownership.")
	_refresh_shop_panel()


func open_home_customizer(terminal: Node) -> void:
	home_terminal = terminal
	property_mode = false
	shop_mode = "home"
	dealership_mode = false
	_build_inventory_panel_if_needed()
	shop_title.text = "HOME INTERIOR · PERSONALISE"
	shop_panel.visible = true
	_refresh_home_customizer()

func _refresh_home_customizer() -> void:
	if not is_instance_valid(shop_list):
		return
	for child in shop_list.get_children():
		child.queue_free()
	var intro := Label.new()
	intro.text = "Choose a look for your home. Your choice is saved to your profile."
	shop_list.add_child(intro)
	var spawn_row := HBoxContainer.new()
	var spawn_info := Label.new()
	spawn_info.text = "Make this property your next game starting location."
	spawn_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spawn_row.add_child(spawn_info)
	var spawn_button := Button.new()
	spawn_button.text = "SET AS HOME"
	spawn_button.pressed.connect(_set_home_spawn)
	spawn_row.add_child(spawn_button)
	shop_list.add_child(spawn_row)
	var themes := [
		{"id":0,"name":"Coastal Calm","detail":"Sea-glass blue and soft sand"},
		{"id":1,"name":"Kerala Warmth","detail":"Earthy timber and warm cream"},
		{"id":2,"name":"Modern Minimal","detail":"Cool slate and clean neutral tones"}
	]
	for theme in themes:
		var row := HBoxContainer.new()
		var details := VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var heading := Label.new()
		heading.text = str(theme.name)
		details.add_child(heading)
		var description := Label.new()
		description.text = str(theme.detail)
		details.add_child(description)
		row.add_child(details)
		var choose := Button.new()
		choose.text = "APPLY STYLE"
		choose.pressed.connect(_apply_home_theme.bind(int(theme.id)))
		row.add_child(choose)
		shop_list.add_child(row)

func _apply_home_theme(theme_id: int) -> void:
	if not is_instance_valid(home_terminal):
		show_message("Home customisation point is unavailable.")
		return
	home_terminal.call("apply_theme", theme_id)
	show_message("Home style updated and saved.")
	_refresh_home_customizer()


func _set_home_spawn() -> void:
	if not is_instance_valid(home_terminal):
		return
	home_terminal.call("set_as_home")
	show_message("Home starting location saved. It will be used when you next start the game.")

func _build_mission_journal() -> void:
	var journal_button := Button.new()
	journal_button.name = "MissionJournalButton"
	journal_button.text = "JOURNAL  [J]"
	journal_button.anchor_left = 0.02
	journal_button.anchor_right = 0.02
	journal_button.anchor_top = 0.17
	journal_button.anchor_bottom = 0.17
	journal_button.offset_right = 142
	journal_button.offset_bottom = 34
	journal_button.pressed.connect(toggle_mission_journal)
	add_child(journal_button)
	journal_panel = PanelContainer.new()
	journal_panel.name = "MissionJournalPanel"
	journal_panel.anchor_left = 0.5
	journal_panel.anchor_right = 0.5
	journal_panel.anchor_top = 0.5
	journal_panel.anchor_bottom = 0.5
	journal_panel.offset_left = -245
	journal_panel.offset_right = 245
	journal_panel.offset_top = -170
	journal_panel.offset_bottom = 170
	journal_panel.visible = false
	add_child(journal_panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	journal_panel.add_child(content)
	var heading := Label.new()
	heading.text = "CITY LIFE INDIA  ·  MISSION JOURNAL"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 20)
	content.add_child(heading)
	var divider := HSeparator.new()
	content.add_child(divider)
	journal_body = Label.new()
	journal_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_body.add_theme_font_size_override("font_size", 16)
	content.add_child(journal_body)
	var close_button := Button.new()
	close_button.text = "CLOSE  [J / ESC]"
	close_button.pressed.connect(toggle_mission_journal)
	content.add_child(close_button)
	_refresh_mission_journal()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_J:
		toggle_mission_journal()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and is_instance_valid(journal_panel) and journal_panel.visible:
		toggle_mission_journal()
		get_viewport().set_input_as_handled()

func toggle_mission_journal() -> void:
	if not is_instance_valid(journal_panel):
		return
	journal_panel.visible = not journal_panel.visible
	if journal_panel.visible:
		_refresh_mission_journal()

func _refresh_mission_journal() -> void:
	if not is_instance_valid(journal_body):
		return
	var objective_label := get_node_or_null("Panel/VBoxContainer/Objective")
	var objective_text := "No active story objective. Explore the city and speak with its residents."
	if is_instance_valid(objective_label) and objective_label is Label and not objective_label.text.is_empty():
		objective_text = objective_label.text
	var manager := get_tree().get_first_node_in_group("story_manager")
	var current_stage := 0
	if is_instance_valid(manager):
		current_stage = int(manager.get("stage"))
	var objective_lines := objective_text.split("\n")
	var objective_heading := str(objective_lines[0]) if not objective_lines.is_empty() else "CURRENT OBJECTIVE"
	var objective_detail := objective_text.replace(objective_heading, "").strip_edges()
	var campaign_record := _build_campaign_record(current_stage)
	journal_body.text = "CITY STORY  ·  CAMPAIGN RECORD\n\n" + objective_heading + "\n" + objective_detail + "\n\n" + campaign_record + "\n\nMission progress is saved automatically. Follow the red objective marker on the minimap to find your next destination."

func _build_campaign_record(current_stage: int) -> String:
	var missions: Array[Dictionary] = [
		{"title":"01  THE MISSING ENTRY", "complete":3, "start":0},
		{"title":"02  THE PAPER TRAIL", "complete":7, "start":4},
		{"title":"03  THE OLD COMPANY LEDGER", "complete":11, "start":8},
		{"title":"04  THE PRIVATE TRANSFER", "complete":15, "start":12},
		{"title":"05  THE EAST HARBOUR ROUTE", "complete":19, "start":16},
		{"title":"06  THE OLD TOWN DELIVERY TRAIL", "complete":23, "start":20},
		{"title":"07  GATE 03", "complete":27, "start":24},
		{"title":"08  PORT SECURITY APPROVAL DESK", "complete":31, "start":28},
		{"title":"09  THE SENIOR SECURITY OFFICE", "complete":35, "start":32},
		{"title":"10  THE RESTRICTED ARCHIVE", "complete":39, "start":36}
	]
	var lines: PackedStringArray = ["MISSION HISTORY"]
	for mission in missions:
		var start_stage := int(mission["start"])
		var completion_stage := int(mission["complete"])
		var status := "LOCKED"
		if current_stage >= completion_stage:
			status = "COMPLETED"
		elif current_stage >= start_stage:
			status = "IN PROGRESS"
		lines.append("✓  " + str(mission["title"]) + "  ·  " + status if status == "COMPLETED" else ("›  " + str(mission["title"]) + "  ·  " + status if status == "IN PROGRESS" else "—  " + str(mission["title"]) + "  ·  " + status))
	return "\n".join(lines)

