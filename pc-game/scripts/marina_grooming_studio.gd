extends Node3D
class_name MarinaGroomingStudio

@export var studio_name := "Marina Grooming Studio"
@export var session_fee := 120
@export var hygiene_recovery := 10.0
@export var cooldown_seconds := 180.0

var session_cooldown := 0.0
var hairstyles: Array[String] = ["Coastal Classic", "Textured Waves", "Modern Taper", "Curly Volume"]

func _ready() -> void:
	add_to_group("story_interactable")
	_build_studio()

func _process(delta: float) -> void:
	session_cooldown = maxf(0.0, session_cooldown - delta)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material

func _box(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = position
	part.material_override = _material(color)
	parent.add_child(part)

func _build_studio() -> void:
	_box(self, Vector3(8.0,0.16,6.0), Vector3(0.0,0.08,0.0), Color(0.35,0.34,0.31))
	_box(self, Vector3(8.0,3.2,0.25), Vector3(0.0,1.6,-2.85), Color(0.72,0.68,0.59))
	_box(self, Vector3(0.25,3.2,5.7), Vector3(-3.85,1.6,0.0), Color(0.62,0.68,0.66))
	_box(self, Vector3(0.25,3.2,5.7), Vector3(3.85,1.6,0.0), Color(0.62,0.68,0.66))
	for x in [-2.2,2.2]:
		_box(self, Vector3(1.4,1.0,1.0), Vector3(x,0.5,-1.25), Color(0.18,0.19,0.20))
		_box(self, Vector3(1.3,1.2,0.12), Vector3(x,1.35,-1.75), Color(0.24,0.36,0.38))
		var mirror := MeshInstance3D.new()
		var mirror_mesh := PlaneMesh.new()
		mirror_mesh.size = Vector2(1.05,1.05)
		mirror.mesh = mirror_mesh
		mirror.position = Vector3(x,1.55,-1.66)
		mirror.material_override = _material(Color(0.42,0.64,0.68))
		add_child(mirror)
	_box(self, Vector3(2.4,1.0,0.8), Vector3(0.0,0.5,1.2), Color(0.39,0.25,0.16))
	var sign := Label3D.new()
	sign.text = "MARINA GROOMING STUDIO\nHAIRCUTS · STYLE · CARE"
	sign.position = Vector3(0.0,2.75,2.85)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(1.0,0.9,0.74)
	add_child(sign)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0.0,3.0,0.0)
	lamp.light_color = Color(1.0,0.82,0.65)
	lamp.light_energy = 0.8
	lamp.omni_range = 10.0
	add_child(lamp)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(player) or not is_instance_valid(hud) or not is_instance_valid(progression):
		return
	if session_cooldown > 0.0:
		hud.call("show_message", "The grooming chair is being prepared. Please come back shortly.")
		return
	var cash := int(player.get("cash_balance"))
	if cash < session_fee:
		hud.call("show_dialogue", studio_name, "A grooming session costs ₹%d. Your wallet has ₹%d." % [session_fee,cash])
		return
	var style: Dictionary = progression.get("player_style")
	var current_style := str(style.get("hair_style", "Coastal Classic"))
	var next_index := (hairstyles.find(current_style) + 1) % hairstyles.size()
	var chosen_style := hairstyles[next_index]
	player.set("cash_balance", cash - session_fee)
	var hygiene := minf(100.0,float(player.get("hygiene")) + hygiene_recovery)
	player.set("hygiene", hygiene)
	progression.call("set_player_style", "hair_style", chosen_style)
	progression.call("add_reputation", 2)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_hygiene"):
		hud.call("set_hygiene", hygiene)
	session_cooldown = cooldown_seconds
	hud.call("show_dialogue", studio_name, "Fresh look! Your saved hairstyle is now %s. You paid ₹%d and improved hygiene by %d. Wallet: ₹%d." % [chosen_style,session_fee,int(hygiene_recovery),int(player.get("cash_balance"))])
