extends Node3D

@export_enum("shopping", "cinema", "family_outing") var activity_type: String = "shopping"
@export var activity_name: String = "Coastal Style Boutique"
@export var price: int = 450
@export var inventory_item_id: String = "outfit_market_day"
@export var event_id: String = "city_mall_activity"
@export var cooldown_seconds: float = 180.0

var activity_cooldown: Timer

func _ready() -> void:
	add_to_group("story_interactable")
	activity_cooldown = Timer.new()
	activity_cooldown.one_shot = true
	activity_cooldown.wait_time = cooldown_seconds
	add_child(activity_cooldown)
	_build_activity_marker()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)

func _build_activity_marker() -> void:
	var accent := Color(0.72, 0.36, 0.16)
	var subtitle := "SHOP & EQUIP" 
	if activity_type == "cinema":
		accent = Color(0.18, 0.35, 0.62)
		subtitle = "MOVIE TICKETS"
	elif activity_type == "family_outing":
		accent = Color(0.20, 0.48, 0.34)
		subtitle = "FAMILY TIME"
	_box(Vector3(2.2, 0.85, 1.5), Vector3(0, 0.43, 0), Color(0.22, 0.20, 0.18))
	_box(Vector3(2.3, 0.12, 1.6), Vector3(0, 0.92, 0), accent)
	var sign := Label3D.new()
	sign.text = activity_name.to_upper() + "\\n" + subtitle
	sign.position = Vector3(0, 1.55, -0.12)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(1.0, 0.94, 0.78)
	add_child(sign)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(progression):
		return
	if activity_type == "shopping":
		var inventory := get_tree().get_first_node_in_group("world_inventory")
		if not is_instance_valid(inventory):
			return
		if inventory.call("purchase", inventory_item_id, 1):
			inventory.call("equip_item", inventory_item_id)
			progression.call("add_reputation", 2)
		return
	if activity_type == "cinema":
		if activity_cooldown.time_left > 0.0:
			if is_instance_valid(hud):
				hud.call("show_message", "The next movie show starts soon. Enjoy the mall while you wait.")
			return
		if int(player.get("cash_balance")) < price:
			if is_instance_valid(hud):
				hud.call("show_message", "Cinema tickets cost ₹%d. Check your wallet and come back." % price)
			return
		player.set("cash_balance", int(player.get("cash_balance")) - price)
		if player.has_method("save_now"):
			player.call("save_now")
		activity_cooldown.start()
		progression.call("add_reputation", 3)
		var stamina := minf(100.0, float(player.get("sprint_stamina")) + 8.0)
		player.set("sprint_stamina", stamina)
		if is_instance_valid(hud):
			hud.call("set_stamina", stamina, false)
			hud.call("show_dialogue", "Harbour Screens", "The movie was a hit! You enjoyed a relaxing cinema break.\n\nTicket: ₹%d · +3 city reputation." % price)
		return
	if activity_type == "family_outing":
		if not progression.call("record_city_event", event_id):
			if is_instance_valid(hud):
				hud.call("show_message", "Your family outing memory is already saved. Plan another day out soon!")
			return
		if int(player.get("cash_balance")) < price:
			# Roll back the event marker so the player can try again after saving money.
			progression.completed_city_events.erase(event_id)
			progression.call("_save_state")
			if is_instance_valid(hud):
				hud.call("show_message", "A family day at the mall costs ₹%d. Save up and come back." % price)
			return
		player.set("cash_balance", int(player.get("cash_balance")) - price)
		if player.has_method("save_now"):
			player.call("save_now")
		for npc_id in ["asha_marina", "manu_east_harbour", "fathima_old_town"]:
			progression.call("remember_npc", npc_id, 4)
		progression.call("add_reputation", 12)
		var rested := minf(100.0, float(player.get("sprint_stamina")) + 12.0)
		player.set("sprint_stamina", rested)
		if is_instance_valid(hud):
			hud.call("set_stamina", rested, false)
			hud.call("show_dialogue", "City Centre", "A lovely family day out! You shared a meal, explored the shops and made another happy memory together.\n\nFamily outing: ₹%d · +12 reputation · Neighbour bonds improved." % price)
