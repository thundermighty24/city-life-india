extends Node3D
class_name MarinaVehicleService

const SERVICE_PRICE := 90
const SERVICE_COOLDOWN := 300.0
var cooldown := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	set_process(true)

func _process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player):
		return
	if cooldown > 0.0:
		if is_instance_valid(hud) and hud.has_method("show_message"):
			hud.show_message("The mechanic is finishing another vehicle. Please wait.")
		return
	var progression := get_tree().get_first_node_in_group("world_progression")
	var style: Dictionary = progression.get("player_style") if is_instance_valid(progression) else {}
	var repairs := int(style.get("vehicle_services_used", 0))
	if int(player.get("cash_balance")) < SERVICE_PRICE:
		if is_instance_valid(hud) and hud.has_method("show_message"):
			hud.show_message("Marina Auto Care: a full service costs ₹90.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) - SERVICE_PRICE)
	if player.has_method("save_now"):
		player.call("save_now")
	if is_instance_valid(progression):
		progression.call("set_player_style", "vehicle_services_used", repairs + 1)
		progression.call("add_reputation", 2)
		progression.call("record_city_event", "marina_vehicle_service")
	cooldown = SERVICE_COOLDOWN
	if is_instance_valid(hud):
		if hud.has_method("show_message"):
			hud.show_message("Vehicle serviced · ₹90 paid · +2 city reputation")
		if hud.has_method("show_dialogue"):
			hud.show_dialogue("Marina Auto Care", "The mechanic checks the tyres, cleans the vehicle and completes a quick service. Your vehicle is ready for the road.")
