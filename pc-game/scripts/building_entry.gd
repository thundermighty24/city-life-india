extends Node3D
class_name BuildingEntry

@export var display_name: String = "Building"
@export var destination_position: Vector3 = Vector3.ZERO
@export var return_position: Vector3 = Vector3.ZERO
@export var is_exit: bool = false

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player):
		return
	player.global_position = destination_position if not is_exit else return_position
	player.velocity = Vector3.ZERO
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		if is_exit:
			hud.show_message("You stepped outside " + display_name + ".")
		else:
			hud.show_message("Entered " + display_name + " · Press E at the exit to leave.")
