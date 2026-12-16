extends Node3D
class_name AutoRickshawStand

@export var stand_name: String = "Marina Auto Stand"
@export var destination_name: String = "East Harbour"
@export var destination_position: Vector3 = Vector3(78.0, 0.0, 68.0)
@export var fare: int = 25

var trip_cooldown := 0.0

func _ready() -> void:
	add_to_group("story_interactable")

func _process(delta: float) -> void:
	trip_cooldown = maxf(0.0, trip_cooldown - delta)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(player):
		return
	if trip_cooldown > 0.0:
		hud.show_message("The auto driver is returning. Please wait a moment.")
		return
	var cash := int(player.get("cash_balance"))
	if cash < fare:
		hud.show_dialogue(stand_name, "Auto to %s costs ₹%d. Your wallet has ₹%d. Come back when you have enough." % [destination_name, fare, cash])
		return
	player.set("cash_balance", cash - fare)
	player.global_position = destination_position
	if player.has_method("save_now"):
		player.call("save_now")
	trip_cooldown = 8.0
	hud.show_message("Auto ride to %s · ₹%d paid · Balance ₹%d" % [destination_name, fare, cash - fare])
