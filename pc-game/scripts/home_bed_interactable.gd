extends Node3D

@export var property_id: String = "marina_room"
@export var property_name: String = "your home"
@export var spawn_position: Vector3 = Vector3.ZERO

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression) or not progression.call("owns_property", property_id):
		return
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player):
		return
	player.set("sprint_stamina", 100.0)
	progression.call("set_current_home", property_id, spawn_position)
	var world := get_tree().current_scene
	if is_instance_valid(world) and world.has_method("sleep_until_morning"):
		world.call("sleep_until_morning")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("Good morning! You rested at %s. Stamina restored and the city is now at 7:00 AM." % property_name)
	if player.has_method("save_now"):
		player.call("save_now")
