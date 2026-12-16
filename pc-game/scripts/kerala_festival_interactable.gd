extends Node3D

@export var event_id: String = "kerala_seasonal_festival"
@export var festival_name: String = "Kerala Festival"
@export var welcome_line: String = "Celebrate Kerala's culture with your neighbours."
@export var reward_reputation: int = 18
@export var relationship_reward: int = 5
@export var display_style: String = "vishu"

func _ready() -> void:
	add_to_group("story_interactable")
	_build_festival_display()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = _material(color)
	add_child(item)

func _build_festival_display() -> void:
	if display_style == "vishu":
		# Vishukkani arrangement: brass-toned tray, fruit, flowers and a lamp.
		_box(Vector3(2.8, 0.14, 1.7), Vector3(0, 0.78, 0), Color(0.63, 0.43, 0.13))
		_box(Vector3(2.4, 0.08, 1.35), Vector3(0, 0.9, 0), Color(0.88, 0.70, 0.29))
		for i in range(7):
			var fruit := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.19
			sphere.height = 0.36
			fruit.mesh = sphere
			fruit.position = Vector3(-0.9 + float(i % 4) * 0.58, 1.12, -0.35 + float(i / 4) * 0.55)
			fruit.material_override = _material([Color(0.92,0.66,0.12), Color(0.84,0.28,0.12), Color(0.38,0.66,0.22)][i % 3])
			add_child(fruit)
		for i in range(5):
			var flower := MeshInstance3D.new()
			var petal := SphereMesh.new()
			petal.radius = 0.24
			petal.height = 0.10
			flower.mesh = petal
			flower.position = Vector3(-1.1 + float(i) * 0.55, 1.08, 0.52)
			flower.material_override = _material(Color(0.98, 0.72, 0.12))
			add_child(flower)
	else:
		# A festive Pooram gateway with traditional parasol colours and percussion drums.
		_box(Vector3(5.0, 0.22, 0.35), Vector3(0, 3.2, -1.0), Color(0.56, 0.22, 0.12))
		for x in [-2.25, 2.25]:
			_box(Vector3(0.28, 3.2, 0.3), Vector3(x, 1.6, -1.0), Color(0.58, 0.34, 0.16))
		for i in range(7):
			var parasol := MeshInstance3D.new()
			var cone := CylinderMesh.new()
			cone.top_radius = 0.05
			cone.bottom_radius = 0.62
			cone.height = 0.42
			parasol.mesh = cone
			parasol.position = Vector3(-2.0 + float(i) * 0.66, 2.65, -0.65)
			parasol.material_override = _material([Color(0.76,0.16,0.12), Color(0.94,0.68,0.12), Color(0.18,0.43,0.28), Color(0.22,0.38,0.66)][i % 4])
			add_child(parasol)
		for x in [-1.1, 0.0, 1.1]:
			var drum := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.34
			cylinder.bottom_radius = 0.34
			cylinder.height = 0.55
			drum.mesh = cylinder
			drum.position = Vector3(x, 0.45, 0.75)
			drum.material_override = _material(Color(0.55, 0.30, 0.14))
			add_child(drum)
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(3.8, 1.2, 0.16)
	board.mesh = board_mesh
	board.position = Vector3(0, 2.05, -1.55)
	board.material_override = _material(Color(0.26, 0.19, 0.13))
	add_child(board)
	var title := Label3D.new()
	title.text = festival_name.to_upper()
	title.position = Vector3(0, 2.05, -1.66)
	title.font_size = 28
	title.outline_size = 7
	title.modulate = Color(1.0, 0.86, 0.50)
	add_child(title)
	for x in [-2.5, 2.5]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 2.1, -0.9)
		lamp.light_color = Color(1.0, 0.68, 0.32)
		lamp.light_energy = 0.65
		lamp.omni_range = 6.0
		add_child(lamp)

func interact() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression):
		return
	if progression.call("record_city_event", event_id):
		progression.call("add_reputation", reward_reputation)
		for npc_id in ["asha_marina", "manu_east_harbour", "fathima_old_town", "anitha_kadal_cafe"]:
			progression.call("remember_npc", npc_id, relationship_reward)
		if is_instance_valid(hud):
			hud.call("show_dialogue", festival_name, welcome_line + "\n\nYou joined the celebration, explored the decorations and shared the festive spirit with your neighbours. City reputation and friendships increased.")
	else:
		if is_instance_valid(hud):
			hud.call("show_message", "This festival memory is already saved. Your neighbours are happy you celebrated with them!")
