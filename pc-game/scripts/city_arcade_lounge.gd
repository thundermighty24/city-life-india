extends Node3D
class_name CityArcadeLounge

@export var lounge_name := "Marina Arcade Lounge"
@export var session_fee := 50
@export var stamina_recovery := 6.0
@export var cooldown_seconds := 180.0

var activity_cooldown := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_lounge()

func _process(delta: float) -> void:
	activity_cooldown = maxf(0.0, activity_cooldown - delta)

func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.72
	if glow:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = 0.7
	return material

func _box(parent: Node3D, size: Vector3, position: Vector3, color: Color, glow: bool = false) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = position
	part.material_override = _material(color, glow)
	parent.add_child(part)

func _build_lounge() -> void:
	_box(self, Vector3(12.0,0.18,8.0), Vector3(0.0,0.09,0.0), Color(0.12,0.13,0.19))
	_box(self, Vector3(12.0,3.8,0.35), Vector3(0.0,1.9,-3.8), Color(0.16,0.18,0.25))
	_box(self, Vector3(0.35,3.8,7.6), Vector3(-5.8,1.9,0.0), Color(0.20,0.18,0.25))
	_box(self, Vector3(0.35,3.8,7.6), Vector3(5.8,1.9,0.0), Color(0.20,0.18,0.25))
	_box(self, Vector3(12.2,0.22,8.2), Vector3(0.0,3.85,0.0), Color(0.12,0.13,0.18))
	for index in range(4):
		var x := -4.0 + float(index) * 2.65
		_box(self, Vector3(1.35,1.9,0.8), Vector3(x,0.95,-2.7), Color(0.28,0.24,0.32))
		_box(self, Vector3(1.12,0.82,0.12), Vector3(x,1.65,-2.22), [Color(0.12,0.72,0.92),Color(0.91,0.24,0.48),Color(0.35,0.88,0.48),Color(0.94,0.64,0.18)][index], true)
		_box(self, Vector3(0.7,0.12,0.3), Vector3(x,0.95,-1.95), Color(0.78,0.72,0.58))
		var joystick := MeshInstance3D.new()
		var joystick_mesh := CylinderMesh.new()
		joystick_mesh.top_radius = 0.07
		joystick_mesh.bottom_radius = 0.07
		joystick_mesh.height = 0.32
		joystick.mesh = joystick_mesh
		joystick.position = Vector3(x - 0.28,1.18,-1.95)
		joystick.material_override = _material(Color(0.82,0.2,0.22))
		add_child(joystick)
	var sign := Label3D.new()
	sign.text = "MARINA ARCADE\nGAMES · FRIENDS · FUN"
	sign.position = Vector3(0.0,3.0,3.85)
	sign.font_size = 28
	sign.outline_size = 8
	sign.modulate = Color(0.88,0.95,1.0)
	add_child(sign)
	var light := OmniLight3D.new()
	light.position = Vector3(0.0,3.2,0.0)
	light.light_color = Color(0.38,0.62,1.0)
	light.light_energy = 1.15
	light.omni_range = 12.0
	add_child(light)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if activity_cooldown > 0.0:
		hud.call("show_message", "The arcade session is cooling down. Come back in a little while.")
		return
	var cash := int(player.get("cash_balance"))
	if cash < session_fee:
		hud.call("show_dialogue", lounge_name, "A game session costs ₹%d. Your wallet has ₹%d." % [session_fee,cash])
		return
	player.set("cash_balance", cash - session_fee)
	var stamina := minf(100.0,float(player.get("sprint_stamina")) + stamina_recovery)
	player.set("sprint_stamina", stamina)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", stamina, false)
	if is_instance_valid(progression):
		progression.call("add_reputation", 2)
		var style: Dictionary = progression.get("player_style")
		style["arcade_sessions_completed"] = int(style.get("arcade_sessions_completed",0)) + 1
		progression.set("player_style",style)
	activity_cooldown = cooldown_seconds
	hud.call("show_dialogue", lounge_name, "Great game! You paid ₹%d, restored %d stamina and earned 2 city reputation. Wallet: ₹%d." % [session_fee,int(stamina_recovery),int(player.get("cash_balance"))])
