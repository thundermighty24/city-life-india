extends Node3D
class_name HarbourFerryTerminal

@export var terminal_name: String = "Marina Ferry Pier"
@export var destination_name: String = "East Harbour Ferry Pier"
@export var destination_position: Vector3 = Vector3(78.0, 0.0, 68.0)
@export var one_way_fare: int = 40
@export var cooldown_seconds: float = 6.0

var cooldown_remaining := 0.0

func _ready() -> void:
	add_to_group("story_interactable")

func _process(delta: float) -> void:
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(player):
		return
	if bool(player.get("is_on_city_bus")):
		hud.show_dialogue(terminal_name, "Please leave the city bus before boarding the harbour ferry.")
		return
	if cooldown_remaining > 0.0:
		hud.show_message("The ferry crew is preparing the next departure. Please wait.")
		return
	var balance := int(player.get("cash_balance"))
	if balance < one_way_fare:
		hud.show_dialogue(terminal_name, "The one-way ferry fare to %s is ₹%d. Your wallet has ₹%d." % [destination_name, one_way_fare, balance])
		return
	player.set("cash_balance", balance - one_way_fare)
	player.global_position = destination_position
	if player.has_method("save_now"):
		player.call("save_now")
	cooldown_remaining = cooldown_seconds
	hud.show_message("Harbour ferry to %s · ₹%d paid · Balance ₹%d" % [destination_name, one_way_fare, balance - one_way_fare])
