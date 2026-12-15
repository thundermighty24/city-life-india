extends Node3D
class_name BusStopInteractable

@export var route_name: String = "ROUTE 01"
@export var destination: String = "MARINA - CENTRAL"
@export var service_note: String = "Local service · Please wait behind the kerb."

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not hud:
		return
	hud.show_dialogue("Marina Bus Stop", "%s\nDestination: %s\n%s\nThe bus makes a short stop here before continuing its route." % [route_name, destination, service_note])
