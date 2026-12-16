extends Node3D

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("open_property_office"):
		hud.open_property_office()
		hud.show_message("Welcome to Marina Estates. Browse available homes and purchase your first property.")
