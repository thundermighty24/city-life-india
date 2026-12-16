extends Node3D

@export var event_id: String = "marina_onam_celebration"
@export var event_name: String = "Marina Quarter Onam Celebration"

func _ready() -> void:
	add_to_group("story_interactable")
	_build_festival_scene()

func _build_festival_scene() -> void:
	# A colourful pookalam-inspired floor decoration.
	var flower_ring := MeshInstance3D.new()
	var ring_mesh := CylinderMesh.new()
	ring_mesh.top_radius = 1.45
	ring_mesh.bottom_radius = 1.45
	ring_mesh.height = 0.045
	flower_ring.mesh = ring_mesh
	flower_ring.position.y = 0.035
	var flower_material := StandardMaterial3D.new()
	flower_material.albedo_color = Color(0.92, 0.58, 0.12)
	flower_ring.material_override = flower_material
	add_child(flower_ring)
	for i in range(8):
		var petal := MeshInstance3D.new()
		var petal_mesh := SphereMesh.new()
		petal_mesh.radius = 0.38
		petal_mesh.height = 0.12
		petal.mesh = petal_mesh
		petal.scale = Vector3(1.0, 0.45, 1.5)
		var angle := TAU * float(i) / 8.0
		petal.position = Vector3(cos(angle) * 0.78, 0.11, sin(angle) * 0.78)
		var petal_material := StandardMaterial3D.new()
		petal_material.albedo_color = [Color(0.82,0.18,0.12), Color(1.0,0.72,0.12), Color(0.95,0.84,0.55), Color(0.32,0.58,0.25)][i % 4]
		petal.material_override = petal_material
		add_child(petal)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(2.2, 1.6, 0.14)
	board.mesh = board_mesh
	board.position = Vector3(0.0, 1.45, -2.0)
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.34, 0.20, 0.12)
	board.material_override = wood
	add_child(board)
	var title := Label3D.new()
	title.text = "ONAM\nCELEBRATION"
	title.position = Vector3(0.0, 1.45, -2.09)
	title.font_size = 30
	title.outline_size = 6
	title.modulate = Color(1.0, 0.84, 0.42)
	add_child(title)
	for x in [-2.0, 2.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 2.4, -1.6)
		lamp.light_color = Color(1.0, 0.62, 0.24)
		lamp.light_energy = 0.55
		lamp.omni_range = 5.0
		add_child(lamp)

func interact() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression):
		return
	if progression.call("record_city_event", event_id):
		progression.call("add_reputation", 25)
		for npc_id in ["asha_marina", "manu_east_harbour", "fathima_old_town", "anitha_kadal_cafe"]:
			progression.call("remember_npc", npc_id, 8)
		if is_instance_valid(hud):
			hud.call("show_dialogue", "Onam Celebration", "Happy Onam, Arjun! You joined the neighbourhood celebration, admired the pookalam and shared the festive spirit. Your city reputation and neighbour friendships increased.")
	else:
		if is_instance_valid(hud):
			hud.call("show_message", "The Onam celebration is already recorded in your memories. The neighbours are glad you came!")
