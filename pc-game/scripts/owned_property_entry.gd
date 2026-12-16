extends Node3D

@export var property_id: String = "marina_room"
@export var destination_position: Vector3 = Vector3.ZERO
@export var return_position: Vector3 = Vector3.ZERO
@export var is_exit: bool = false

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player):
		return
	if not is_exit:
		var progression := get_tree().get_first_node_in_group("world_progression")
		if not is_instance_valid(progression) or not progression.call("owns_property", property_id):
			var hud_locked := get_tree().get_first_node_in_group("game_hud")
			if is_instance_valid(hud_locked):
				hud_locked.show_message("This home is privately owned. Purchase it at Marina Estates to receive the keys.")
			return
	player.global_position = return_position if is_exit else destination_position
	player.velocity = Vector3.ZERO
	if player.has_method("save_now"):
		player.call("save_now")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		if is_exit:
			hud.show_message("You stepped outside your Marina Quarter home.")
		else:
			hud.show_message("Welcome home, Arjun. Your apartment is yours. Press E at the exit to leave.")
