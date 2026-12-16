extends Node3D
class_name CityFitnessFacility

@export_enum("gym", "pool") var facility_type := "gym"
@export var facility_name := "Marina Community Fitness Centre"
@export var session_fee := 40
@export var stamina_recovery := 16.0
@export var hygiene_recovery := 0.0
@export var cooldown_seconds := 180.0

var _available := true

func _ready() -> void:
	add_to_group("story_interactable")
	_build_facility()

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

func _build_facility() -> void:
	var accent := Color(0.16,0.38,0.34) if facility_type == "gym" else Color(0.12,0.38,0.58)
	_box(self, Vector3(10.0,0.35,7.0), Vector3(0.0,0.18,0.0), Color(0.34,0.34,0.31))
	if facility_type == "gym":
		# Dumbbell stations, exercise benches and a small training frame.
		for x in [-3.0,0.0,3.0]:
			_box(self, Vector3(1.7,0.25,0.7), Vector3(x,0.8,-1.5), Color(0.18,0.2,0.21))
			_box(self, Vector3(0.18,1.2,0.18), Vector3(x-0.65,1.0,1.5), accent)
			_box(self, Vector3(0.18,1.2,0.18), Vector3(x+0.65,1.0,1.5), accent)
			_box(self, Vector3(1.5,0.16,0.16), Vector3(x,1.55,1.5), accent)
		_box(self, Vector3(0.45,0.18,1.2), Vector3(-3.0,0.65,-3.0), Color(0.08,0.09,0.1))
		_box(self, Vector3(0.45,0.18,1.2), Vector3(3.0,0.65,-3.0), Color(0.08,0.09,0.1))
	else:
		# Shallow blue pool with tiled edge and lane dividers.
		_box(self, Vector3(8.0,0.25,5.0), Vector3(0.0,0.42,0.0), Color(0.12,0.43,0.64))
		for x in [-2.0,0.0,2.0]:
			_box(self, Vector3(0.07,0.04,4.6), Vector3(x,0.57,0.0), Color(0.92,0.9,0.78))
		for x in [-4.4,4.4]:
			_box(self, Vector3(0.45,0.45,6.0), Vector3(x,0.42,0.0), Color(0.76,0.77,0.71))
	var sign := Label3D.new()
	sign.text = "%s\nSESSION ₹%d" % [facility_name.to_upper(), session_fee]
	sign.position = Vector3(0.0,3.0,-3.1)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(0.93,0.96,0.9)
	add_child(sign)
	var canopy := MeshInstance3D.new()
	var canopy_mesh := BoxMesh.new()
	canopy_mesh.size = Vector3(10.5,0.18,7.5)
	canopy.mesh = canopy_mesh
	canopy.position.y = 2.6
	canopy.material_override = _material(accent)
	add_child(canopy)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if not _available:
		hud.call("show_message", "Your next session will be available in a few minutes.")
		return
	var cash := int(player.get("cash_balance"))
	if cash < session_fee:
		hud.call("show_dialogue", facility_name, "A session costs ₹%d. Your current wallet has ₹%d. Visit when you have enough cash." % [session_fee,cash])
		return
	player.set("cash_balance",cash-session_fee)
	var stamina := minf(100.0,float(player.get("sprint_stamina"))+stamina_recovery)
	player.set("sprint_stamina",stamina)
	if hygiene_recovery > 0.0:
		player.set("hygiene",minf(100.0,float(player.get("hygiene"))+hygiene_recovery))
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina",stamina,false)
	if hud.has_method("set_hygiene"):
		hud.call("set_hygiene",float(player.get("hygiene")),false)
	if is_instance_valid(progression):
		progression.call("add_reputation",2)
		var count_key := "gym_sessions_completed" if facility_type == "gym" else "swimming_sessions_completed"
		var count := int(progression.get("player_style").get(count_key,0))+1
		progression.call("set_player_style",count_key,count)
		hud.call("show_dialogue",facility_name,"Session complete! Fee paid: ₹%d. Stamina +%d. %s sessions completed: %d." % [session_fee,int(stamina_recovery),facility_type.capitalize(),count])
	else:
		hud.call("show_message","Session complete. Fee paid: ₹%d." % session_fee)
	_available = false
	await get_tree().create_timer(cooldown_seconds).timeout
	_available = true
