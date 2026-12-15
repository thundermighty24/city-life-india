extends CanvasLayer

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
