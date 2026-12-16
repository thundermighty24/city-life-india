extends Node3D
class_name MarinaLaundryService

@export var service_name := "Marina Wash & Fold"
@export var wash_fee := 45
@export var hygiene_recovery := 22.0
@export var cooldown_seconds := 240.0

var service_cooldown := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_laundry()

func _process(delta: float) -> void:
	service_cooldown = maxf(0.0, service_cooldown - delta)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.84
	return material

func _box(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = position
	part.material_override = _material(color)
	parent.add_child(part)

func _build_laundry() -> void:
	_box(self, Vector3(9.0,0.16,6.0), Vector3(0.0,0.08,0.0), Color(0.42,0.43,0.39))
	_box(self, Vector3(9.0,3.4,0.25), Vector3(0.0,1.7,-2.85), Color(0.73,0.70,0.61))
	_box(self, Vector3(0.25,3.4,5.7), Vector3(-4.35,1.7,0.0), Color(0.63,0.72,0.70))
	_box(self, Vector3(0.25,3.4,5.7), Vector3(4.35,1.7,0.0), Color(0.63,0.72,0.70))
	for x in [-2.7,0.0,2.7]:
		_box(self, Vector3(1.75,1.5,1.2), Vector3(x,0.75,-1.45), Color(0.78,0.80,0.78))
		var door := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.43
		cylinder.bottom_radius = 0.43
		cylinder.height = 0.12
		door.mesh = cylinder
		door.rotation_degrees.x = 90.0
		door.position = Vector3(x,0.76,-0.81)
		door.material_override = _material(Color(0.22,0.43,0.50))
		add_child(door)
	_box(self, Vector3(2.0,1.0,0.8), Vector3(0.0,0.5,1.3), Color(0.43,0.28,0.17))
	var sign := Label3D.new()
	sign.text = "MARINA WASH & FOLD\nCLEAN CLOTHES · FRESH START"
	sign.position = Vector3(0.0,2.9,2.85)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(0.95,0.97,0.91)
	add_child(sign)
	var light := OmniLight3D.new()
	light.position = Vector3(0.0,3.0,0.0)
	light.light_color = Color(0.72,0.88,1.0)
	light.light_energy = 0.75
	light.omni_range = 10.0
	add_child(light)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if service_cooldown > 0.0:
		hud.call("show_message", "Your laundry is being washed. Please return in a little while.")
		return
	var cash := int(player.get("cash_balance"))
	if cash < wash_fee:
		hud.call("show_dialogue", service_name, "A wash-and-fold service costs ₹%d. Your wallet has ₹%d." % [wash_fee,cash])
		return
	player.set("cash_balance", cash - wash_fee)
	var hygiene := minf(100.0,float(player.get("hygiene")) + hygiene_recovery)
	player.set("hygiene", hygiene)
	if player.has_method("save_now"):
		player.call("save_now")
	if is_instance_valid(progression):
		progression.call("add_reputation", 1)
		var style: Dictionary = progression.get("player_style")
		style["laundry_services_used"] = int(style.get("laundry_services_used",0)) + 1
		progression.set("player_style",style)
	if hud.has_method("set_hygiene"):
		hud.call("set_hygiene", hygiene)
	service_cooldown = cooldown_seconds
	hud.call("show_dialogue", service_name, "Fresh and clean! You paid ₹%d, hygiene improved by %d and your wallet now has ₹%d." % [wash_fee,int(hygiene_recovery),int(player.get("cash_balance"))])
