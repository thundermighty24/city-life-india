extends Node3D
class_name MarinaCarWash

const WASH_PRICE := 50
var cooldown := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	set_process(true)

func _process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(vehicle):
		return
	if cooldown > 0.0:
		if is_instance_valid(hud) and hud.has_method("show_message"):
			hud.call("show_message", "The wash bay is busy. Please wait.")
		return
	var dirt := float(vehicle.get("dirt_level"))
	if dirt < 2.0:
		if is_instance_valid(hud) and hud.has_method("show_message"):
			hud.call("show_message", "Your vehicle is already clean.")
		return
	if int(player.get("cash_balance")) < WASH_PRICE:
		if is_instance_valid(hud) and hud.has_method("show_message"):
			hud.call("show_message", "A complete wash costs ₹50.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) - WASH_PRICE)
	vehicle.call("wash_vehicle")
	if player.has_method("save_now"):
		player.call("save_now")
	cooldown = 45.0
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		progression.call("add_reputation", 1)
		progression.call("set_player_style", "vehicle_washes_completed", int(progression.get("player_style").get("vehicle_washes_completed", 0)) + 1)
	if is_instance_valid(hud):
		if hud.has_method("show_message"):
			hud.call("show_message", "Vehicle washed and polished · ₹50 paid.")
		if hud.has_method("show_dialogue"):
			hud.call("show_dialogue", "Marina Shine Car Wash", "A fresh wash brings back your vehicle's showroom finish. Safe travels!")
