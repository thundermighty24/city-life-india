extends Node3D

@export var garage_name := "Rafiq Auto Works"

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("open_garage"):
		hud.open_garage()
		hud.show_message("Welcome to %s. Tune your vehicle and save your upgrades here." % garage_name)
