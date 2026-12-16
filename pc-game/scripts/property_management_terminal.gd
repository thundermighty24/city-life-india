extends Node3D

const RENT_INTERVAL_SECONDS := 600
const PROPERTY_PORTFOLIO: Array[Dictionary] = [
	{"id":"marina_room", "name":"Marina Quarter Starter Apartment", "rent":350, "upgrade_cost":2500},
	{"id":"east_harbour_flat", "name":"East Harbour Waterfront Flat", "rent":650, "upgrade_cost":4500},
	{"id":"old_town_house", "name":"Old Town Family House", "rent":900, "upgrade_cost":7000}
]

func _ready() -> void:
	add_to_group("story_interactable")
	_build_management_desk()

func _build_management_desk() -> void:
	var counter := MeshInstance3D.new()
	var counter_mesh := BoxMesh.new()
	counter_mesh.size = Vector3(3.8, 1.0, 1.2)
	counter.mesh = counter_mesh
	counter.position = Vector3(0.0, 0.5, 0.0)
	counter.material_override = _material(Color(0.28, 0.20, 0.14))
	add_child(counter)
	var top := MeshInstance3D.new()
	var top_mesh := BoxMesh.new()
	top_mesh.size = Vector3(4.0, 0.14, 1.35)
	top.mesh = top_mesh
	top.position = Vector3(0.0, 1.06, 0.0)
	top.material_override = _material(Color(0.68, 0.57, 0.39))
	add_child(top)
	var sign := Label3D.new()
	sign.text = "MARINA ESTATES\nPROPERTY MANAGEMENT"
	sign.position = Vector3(0.0, 2.25, -0.72)
	sign.font_size = 24
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.9, 0.68)
	add_child(sign)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("open_property_management"):
		hud.call("open_property_management", self)

func collect_rent() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(player):
		return
	var owned: Array[String] = progression.call("get_owned_properties")
	if owned.is_empty():
		if is_instance_valid(hud):
			hud.show_message("Purchase a property before collecting rental income.")
		return
	var now := int(Time.get_unix_time_from_system())
	var player_style: Dictionary = progression.get("player_style")
	var last_claim := int(player_style.get("property_rent_last_claim", 0))
	if now - last_claim < RENT_INTERVAL_SECONDS:
		var remaining := RENT_INTERVAL_SECONDS - (now - last_claim)
		if is_instance_valid(hud):
			hud.show_message("Rent collection available in %d min %02d sec." % [remaining / 60, remaining % 60])
		return
	var total_rent := 0
	var portfolio_lines: Array[String] = []
	var upgrades: Dictionary = player_style.get("property_upgrades", {})
	for property in PROPERTY_PORTFOLIO:
		var property_id := str(property["id"])
		if not owned.has(property_id):
			continue
		var upgraded := bool(upgrades.get(property_id, false))
		var income := int(property["rent"]) * (2 if upgraded else 1)
		total_rent += income
		portfolio_lines.append("%s: ₹%d%s" % [str(property["name"]), income, " · upgraded" if upgraded else ""])
	if total_rent <= 0:
		return
	player.set("cash_balance", int(player.get("cash_balance")) + total_rent)
	if player.has_method("save_now"):
		player.call("save_now")
	progression.call("set_player_style", "property_rent_last_claim", now)
	progression.call("add_reputation", 5)
	progression.call("remember_npc", "marina_estates_manager", 2)
	if is_instance_valid(hud):
		hud.show_dialogue("PROPERTY MANAGER", "Rent collected successfully!\n%s\nPortfolio income: ₹%d. Your next collection is available in 10 minutes." % ["\n".join(portfolio_lines), total_rent])
		hud.show_message("Rental income +₹%d · Wallet ₹%d" % [total_rent, int(player.get("cash_balance"))])

func upgrade_property(property_id: String) -> bool:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(progression) or not is_instance_valid(player):
		return false
	var property: Dictionary = {}
	for entry in PROPERTY_PORTFOLIO:
		if str(entry["id"]) == property_id:
			property = entry
			break
	if property.is_empty() or not progression.call("owns_property", property_id):
		return false
	var upgrades: Dictionary = progression.get("player_style").get("property_upgrades", {})
	if bool(upgrades.get(property_id, false)):
		return false
	var cost := int(property["upgrade_cost"])
	if int(player.get("cash_balance")) < cost:
		return false
	player.set("cash_balance", int(player.get("cash_balance")) - cost)
	if player.has_method("save_now"):
		player.call("save_now")
	upgrades[property_id] = true
	progression.call("set_player_style", "property_upgrades", upgrades)
	progression.call("add_reputation", 3)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("%s upgraded! Rental income from this property is now doubled." % str(property["name"]))
	return true
