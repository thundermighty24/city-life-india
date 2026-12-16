extends Node3D
class_name CityWorkContract

@export_enum("board", "worksite") var point_role := "board"
@export var contract_id := "market_restock"
@export var display_name := "Market Restocking"
@export var reward := 180
@export var work_description := "Move fresh stock from the supply crates to the market counter."

const CONTRACTS := [
	{"id":"market_restock","name":"Market Restocking","reward":180,"description":"Restock the Marina market stalls before the afternoon rush.","site":"Marina Market Store Room"},
	{"id":"harbour_crates","name":"Harbour Cargo Handling","reward":230,"description":"Sort and stack the morning harbour cargo for the fish auction.","site":"Harbour Cargo Yard"},
	{"id":"neighbourhood_supplies","name":"Neighbourhood Supply Run","reward":210,"description":"Prepare essential supply bundles for East Harbour residents.","site":"East Harbour Supply Point"}
]

func _ready() -> void:
	add_to_group("story_interactable")
	if point_role == "board":
		add_to_group("city_work_board")
	_build_visuals()

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = at
	mesh.material_override = _mat(color)
	add_child(mesh)

func _build_visuals() -> void:
	if point_role == "board":
		_box(Vector3(2.8, 1.5, 0.35), Vector3(0, 1.15, 0), Color(0.34, 0.24, 0.16))
		_box(Vector3(3.0, 0.16, 0.48), Vector3(0, 1.95, 0), Color(0.58, 0.38, 0.2))
		var sign := Label3D.new()
		sign.text = "CITY WORK BOARD\\nLOCAL JOBS · PAID CONTRACTS"
		sign.position = Vector3(0, 2.65, -0.24)
		sign.font_size = 22
		sign.outline_size = 6
		sign.modulate = Color(1.0, 0.88, 0.58)
		add_child(sign)
	else:
		_box(Vector3(2.4, 0.7, 1.5), Vector3(0, 0.35, 0), Color(0.43, 0.29, 0.17))
		_box(Vector3(2.5, 0.12, 1.6), Vector3(0, 0.76, 0), Color(0.72, 0.62, 0.42))
		for index in range(3):
			_box(Vector3(0.55, 0.45, 0.55), Vector3(-0.65 + float(index) * 0.65, 1.04, 0), [Color(0.55,0.35,0.18),Color(0.16,0.38,0.42),Color(0.62,0.58,0.42)][index])
		var marker := Label3D.new()
		marker.text = display_name.to_upper()
		marker.position = Vector3(0, 1.85, 0)
		marker.font_size = 19
		marker.outline_size = 5
		marker.modulate = Color(1.0, 0.9, 0.68)
		add_child(marker)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(progression):
		return
	var style: Dictionary = progression.get("player_style")
	if point_role == "board":
		var active_id := str(style.get("active_city_contract", ""))
		if not active_id.is_empty():
			var active: Dictionary = _contract_for(active_id)
			if not active.is_empty():
				hud.show_dialogue("City Work Board", "You already accepted %s. Complete the task at %s before taking another contract." % [str(active["name"]), str(active["site"])])
				return
		var completed := int(style.get("city_contracts_completed", 0))
		var contract: Dictionary = CONTRACTS[posmod(completed, CONTRACTS.size())]
		progression.call("set_player_style", "active_city_contract", str(contract["id"]))
		hud.call("set_objective", "CITY JOB: " + str(contract["description"]))
		hud.show_dialogue("City Work Board", "New paid contract: %s. %s Visit %s and interact with the marked work point. Payment: ₹%d." % [str(contract["name"]), str(contract["description"]), str(contract["site"]), int(contract["reward"])])
		return
	var current_id := str(style.get("active_city_contract", ""))
	if current_id.is_empty() or current_id != contract_id:
		hud.show_dialogue(display_name, "This work point is currently not assigned to you. Accept the matching contract at the City Work Board first.")
		return
	var matched: Dictionary = _contract_for(current_id)
	if matched.is_empty():
		return
	var new_balance := int(player.get("cash_balance")) + int(matched["reward"])
	player.set("cash_balance", new_balance)
	if player.has_method("save_now"):
		player.call("save_now")
	progression.call("set_player_style", "active_city_contract", "")
	var total := int(style.get("city_contracts_completed", 0)) + 1
	progression.call("set_player_style", "city_contracts_completed", total)
	progression.call("add_reputation", 4)
	progression.call("remember_npc", "city_employment_coordinator", 2)
	var milestone := ""
	if total == 5 or total == 10:
		progression.call("set_world_flag", "city_work_milestone_%d" % total, true)
		milestone = " Career milestone reached: %d contracts completed!" % total
	hud.call("set_objective", "Explore the city or visit the City Work Board for another contract.")
	hud.show_dialogue(display_name, "%s completed! Payment: ₹%d. Wallet balance: ₹%d. Total city contracts: %d.%s" % [str(matched["name"]), int(matched["reward"]), new_balance, total, milestone])

func _contract_for(id: String) -> Dictionary:
	for contract in CONTRACTS:
		if str(contract["id"]) == id:
			return contract
	return {}
