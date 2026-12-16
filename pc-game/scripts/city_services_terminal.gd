extends Node3D

const UTILITY_INTERVAL := 1800
const ELECTRICITY_CHARGE := 80
const WATER_CHARGE := 45
const INTERNET_CHARGE := 60
const INSURANCE_PREMIUM := 1200
const INSURANCE_SUPPORT := 500
const INSURANCE_CLAIM_INTERVAL := 3600

func _ready() -> void:
	add_to_group("story_interactable")
	_build_service_kiosk()

func _build_service_kiosk() -> void:
	var kiosk := MeshInstance3D.new()
	var kiosk_mesh := BoxMesh.new()
	kiosk_mesh.size = Vector3(3.4, 1.15, 1.3)
	kiosk.mesh = kiosk_mesh
	kiosk.position = Vector3(0.0, 0.58, 0.0)
	kiosk.material_override = _material(Color(0.18, 0.34, 0.39))
	add_child(kiosk)
	var top := MeshInstance3D.new()
	var top_mesh := BoxMesh.new()
	top_mesh.size = Vector3(3.55, 0.12, 1.4)
	top.mesh = top_mesh
	top.position = Vector3(0.0, 1.2, 0.0)
	top.material_override = _material(Color(0.75, 0.68, 0.52))
	add_child(top)
	var sign := Label3D.new()
	sign.text = "CITY SERVICES\nUTILITIES · HOME INSURANCE"
	sign.position = Vector3(0.0, 2.35, -0.72)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(0.94, 0.96, 0.88)
	add_child(sign)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("open_city_services"):
		hud.call("open_city_services", self)

func get_owned_properties() -> Array[String]:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression):
		return []
	return progression.call("get_owned_properties")

func get_utility_bill() -> int:
	var owned := get_owned_properties()
	if owned.is_empty():
		return 0
	return ELECTRICITY_CHARGE + WATER_CHARGE + INTERNET_CHARGE

func get_utility_status() -> String:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression):
		return "Service unavailable."
	if get_owned_properties().is_empty():
		return "Purchase a home to activate household utilities."
	var style: Dictionary = progression.get("player_style")
	var last_paid := int(style.get("utilities_last_paid", 0))
	if last_paid <= 0:
		return "First household bill is ready."
	var remaining := UTILITY_INTERVAL - (int(Time.get_unix_time_from_system()) - last_paid)
	if remaining <= 0:
		return "Your household utility bill is due."
	return "Next utility bill in %d min." % ceili(float(remaining) / 60.0)

func pay_utility_bill() -> bool:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(player):
		return false
	if get_owned_properties().is_empty():
		if is_instance_valid(hud):
			hud.show_message("You need an owned home before activating household utilities.")
		return false
	var now := int(Time.get_unix_time_from_system())
	var style: Dictionary = progression.get("player_style")
	var last_paid := int(style.get("utilities_last_paid", 0))
	if last_paid > 0 and now - last_paid < UTILITY_INTERVAL:
		if is_instance_valid(hud):
			hud.show_message("Your utilities are already paid. " + get_utility_status())
		return false
	var total := get_utility_bill()
	if int(player.get("cash_balance")) < total:
		if is_instance_valid(hud):
			hud.show_message("Utility bill is ₹%d. Your wallet has ₹%d." % [total, int(player.get("cash_balance"))])
		return false
	player.set("cash_balance", int(player.get("cash_balance")) - total)
	if player.has_method("save_now"):
		player.call("save_now")
	progression.call("set_player_style", "utilities_last_paid", now)
	progression.call("add_reputation", 1)
	if is_instance_valid(hud):
		hud.show_message("Electricity ₹%d · Water ₹%d · Internet ₹%d. Paid ₹%d." % [ELECTRICITY_CHARGE, WATER_CHARGE, INTERNET_CHARGE, total])
	return true

func get_insurance_status(property_id: String) -> String:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression):
		return "Unavailable"
	var policies: Dictionary = progression.get("player_style").get("home_insurance", {})
	return "INSURED" if bool(policies.get(property_id, false)) else "NOT INSURED"

func insure_property(property_id: String) -> bool:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(player):
		return false
	if not get_owned_properties().has(property_id):
		return false
	var style: Dictionary = progression.get("player_style")
	var policies: Dictionary = style.get("home_insurance", {})
	if bool(policies.get(property_id, false)):
		return false
	if int(player.get("cash_balance")) < INSURANCE_PREMIUM:
		if is_instance_valid(hud):
			hud.show_message("Home insurance costs ₹%d. Check your wallet." % INSURANCE_PREMIUM)
		return false
	player.set("cash_balance", int(player.get("cash_balance")) - INSURANCE_PREMIUM)
	if player.has_method("save_now"):
		player.call("save_now")
	policies[property_id] = true
	progression.call("set_player_style", "home_insurance", policies)
	progression.call("add_reputation", 2)
	if is_instance_valid(hud):
		hud.show_message("Home insurance activated for ₹%d. Your policy is saved." % INSURANCE_PREMIUM)
	return true

func claim_insurance_support(property_id: String) -> bool:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(player):
		return false
	var style: Dictionary = progression.get("player_style")
	var policies: Dictionary = style.get("home_insurance", {})
	if not bool(policies.get(property_id, false)):
		return false
	var claims: Dictionary = style.get("home_insurance_claims", {})
	if bool(claims.get(property_id, false)):
		if is_instance_valid(hud):
			hud.show_message("The one-time maintenance support for this property has already been used.")
		return false
	claims[property_id] = true
	player.set("cash_balance", int(player.get("cash_balance")) + INSURANCE_SUPPORT)
	if player.has_method("save_now"):
		player.call("save_now")
	progression.call("set_player_style", "home_insurance_claims", claims)
	progression.call("add_reputation", 1)
	if is_instance_valid(hud):
		hud.show_message("Insurance maintenance support credited: ₹%d." % INSURANCE_SUPPORT)
	return true
