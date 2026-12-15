extends CanvasLayer

var stamina_bar: ProgressBar
var stamina_label: Label

func _ready() -> void:
	add_to_group("game_hud")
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
