extends Node3D
class_name ClinicServiceInteractable

@export var service_name := "East Harbour Community Clinic"
@export var consultation_fee := 60
@export var hygiene_recovery := 100.0
@export var stamina_recovery := 20.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_clinic_counter()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _build_clinic_counter() -> void:
	var counter := MeshInstance3D.new()
	var counter_mesh := BoxMesh.new()
	counter_mesh.size = Vector3(3.2, 1.0, 0.9)
	counter.mesh = counter_mesh
	counter.position = Vector3(0.0, 0.5, -2.6)
	counter.material_override = _material(Color(0.78, 0.81, 0.77))
	add_child(counter)
	var top := MeshInstance3D.new()
	var top_mesh := BoxMesh.new()
	top_mesh.size = Vector3(3.35, 0.12, 1.0)
	top.mesh = top_mesh
	top.position = Vector3(0.0, 1.06, -2.6)
	top.material_override = _material(Color(0.18, 0.42, 0.38))
	add_child(top)
	var sign := Label3D.new()
	sign.text = "COMMUNITY CLINIC\nCONSULTATION · ₹%d" % consultation_fee
	sign.position = Vector3(0.0, 2.0, -3.0)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(0.94, 1.0, 0.94)
	add_child(sign)
	var medical_cross := MeshInstance3D.new()
	var cross_mesh := BoxMesh.new()
	cross_mesh.size = Vector3(0.22, 0.9, 0.12)
	medical_cross.mesh = cross_mesh
	medical_cross.position = Vector3(-1.5, 1.8, -2.95)
	medical_cross.material_override = _material(Color(0.78, 0.16, 0.14))
	add_child(medical_cross)
	var cross_bar := MeshInstance3D.new()
	var bar_mesh := BoxMesh.new()
	bar_mesh.size = Vector3(0.9, 0.22, 0.12)
	cross_bar.mesh = bar_mesh
	cross_bar.position = Vector3(-1.5, 1.8, -2.95)
	cross_bar.material_override = medical_cross.material_override
	add_child(cross_bar)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if float(player.get("hygiene")) >= 99.5 and float(player.get("sprint_stamina")) >= 99.5:
		hud.call("show_dialogue", service_name, "You are feeling well and rested. The clinic team is here if you need help later.")
		return
	if int(player.get("cash_balance")) < consultation_fee:
		hud.call("show_dialogue", service_name, "A check-up and refresh costs ₹%d. Please return when you have enough cash." % consultation_fee)
		return
	player.set("cash_balance", int(player.get("cash_balance")) - consultation_fee)
	var hygiene_value := minf(100.0, float(player.get("hygiene")) + hygiene_recovery)
	var stamina_value := minf(100.0, float(player.get("sprint_stamina")) + stamina_recovery)
	player.set("hygiene", hygiene_value)
	player.set("sprint_stamina", stamina_value)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_hygiene"):
		hud.call("set_hygiene", hygiene_value)
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", stamina_value, false)
	hud.call("show_dialogue", service_name, "Your check-up is complete. Take care and enjoy the neighbourhood!\n\nFee: ₹%d · Hygiene restored · Stamina refreshed." % consultation_fee)
