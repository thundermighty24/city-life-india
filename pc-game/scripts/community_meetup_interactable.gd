extends Node3D

@export var event_id: String = "ferry_view_community_meetup"
@export var event_name: String = "Ferry View Community Meet-up"

func _ready() -> void:
	add_to_group("story_interactable")
	_build_notice_board()

func _build_notice_board() -> void:
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(1.8, 1.35, 0.12)
	board.mesh = board_mesh
	board.position = Vector3(0.0, 1.25, 0.0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.38, 0.24, 0.15)
	board.material_override = wood
	add_child(board)
	var title := Label3D.new()
	title.text = "COMMUNITY\nMEET-UP"
	title.position = Vector3(0.0, 1.25, -0.08)
	title.font_size = 28
	title.outline_size = 6
	title.modulate = Color(1.0, 0.9, 0.65)
	add_child(title)

func interact() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression):
		return
	if progression.call("record_city_event", event_id):
		progression.call("add_reputation", 15)
		for npc_id in ["asha_marina", "manu_east_harbour", "fathima_old_town", "anitha_kadal_cafe"]:
			progression.call("remember_npc", npc_id, 5)
		if is_instance_valid(hud):
			hud.call("show_message", "You joined the Ferry View community meet-up. Neighbour friendships grew and city reputation increased!")
	else:
		if is_instance_valid(hud):
			hud.call("show_message", "You've already attended this community meet-up. The neighbours are happy to see you again.")
