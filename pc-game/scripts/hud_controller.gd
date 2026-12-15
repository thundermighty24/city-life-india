extends CanvasLayer

var stamina_bar: ProgressBar
var stamina_label: Label
var minimap_camera: Camera3D
var minimap_player: Node3D
var objective_marker: Label
var minimap_container: SubViewportContainer
var objective_distance_label: Label
var world_clock_label: Label
var cash_label: Label
var minimap_heading: Label

func _ready() -> void:
	add_to_group("game_hud")
	_build_stamina_display()
	_build_minimap()
	_build_world_clock()
	_build_cash_display()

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

func _process(_delta: float) -> void:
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

func show_message(value: String) -> void:
	$Message.text = value
	$Message.visible = true

func show_dialogue(who: String, line: String) -> void:
	$DialoguePanel/Dialogue.text = who + "  ·  " + line
	$DialoguePanel.visible = true

func set_objective(value: String) -> void:
	$Panel/VBoxContainer/Objective.text = value

func set_vehicle_speed(value: float) -> void:
	$Speedometer.visible = value >= 0.0
	if value >= 0.0:
		$Speedometer.text = "SPEED  %03d km/h" % roundi(value)
