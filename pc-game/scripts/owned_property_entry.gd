extends Node3D

@export var property_id: String = "marina_room"
@export var display_name: String = "Marina Quarter home"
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
	if not is_exit:
		var home_progression := get_tree().get_first_node_in_group("world_progression")
		if is_instance_valid(home_progression):
			home_progression.call("set_current_home", property_id, destination_position)
	player.global_position = return_position if is_exit else destination_position
	player.velocity = Vector3.ZERO
	if player.has_method("save_now"):
		player.call("save_now")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		if is_exit:
			hud.show_message("You stepped outside %s." % display_name)
		else:
			hud.show_message("Welcome home to %s. Your home location has been saved. Press E at the exit to leave." % display_name)
