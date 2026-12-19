extends Node3D
class_name MarinaFuelStation

const PRICE_PER_UNIT := 3
const MAX_FUEL := 100.0

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(vehicle):
		return
	var current := float(vehicle.get("fuel_level"))
	var needed := MAX_FUEL - current
	if needed < 0.5:
		if is_instance_valid(hud) and hud.has_method("show_message"):
			hud.call("show_message", "Your vehicle's tank is already full.")
		return
	var units := minf(needed, floor(float(player.get("cash_balance")) / float(PRICE_PER_UNIT)))
	if units < 1.0:
		if is_instance_valid(hud) and hud.has_method("show_message"):
			hud.call("show_message", "Fuel costs ₹3 per unit. Your wallet needs more money.")
		return
	var cost := int(units) * PRICE_PER_UNIT
	player.set("cash_balance", int(player.get("cash_balance")) - cost)
	var added := float(vehicle.call("refuel", units))
	if player.has_method("save_now"):
		player.call("save_now")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", "Fuel added: %.0f units · ₹%d · Tank %.0f%%" % [added, cost, float(vehicle.get("fuel_level"))])
	if is_instance_valid(hud) and hud.has_method("show_dialogue"):
		hud.call("show_dialogue", "Marina Fuel & Charge", "Thanks for stopping by. Fuel is ₹3 per unit. Your vehicle is ready to go.")
