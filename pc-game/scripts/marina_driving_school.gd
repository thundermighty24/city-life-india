extends Node3D
class_name MarinaDrivingSchool

@export_enum("desk", "checkpoint") var role := "desk"
@export_range(0, 3, 1) var checkpoint_index := 0
@export var checkpoint_name := "Practice Gate"
const LESSON_FEE := 100
const PASS_SPEED_LIMIT := 12.0
var feedback_timer := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	set_process(true)
	_build_marker()

func _process(delta: float) -> void:
	if role != "checkpoint":
		return
	feedback_timer = maxf(0.0, feedback_timer - delta)
	var progression := get_tree().get_first_node_in_group("world_progression")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(vehicle) or not is_instance_valid(hud):
		return
	var style: Dictionary = progression.get("player_style")
	if not bool(style.get("driving_test_active", false)) or int(style.get("driving_test_stage", 0)) != checkpoint_index:
		return
	if not is_instance_valid(vehicle.get("driver")):
		return
	var distance := Vector2(vehicle.global_position.x - global_position.x, vehicle.global_position.z - global_position.z).length()
	if distance > 9.0:
		return
	var speed_kmh := absf(float(vehicle.get("speed"))) * 3.6
	if speed_kmh > PASS_SPEED_LIMIT:
		if feedback_timer <= 0.0:
			hud.call("show_message", "Slow below 12 km/h at %s to pass." % checkpoint_name)
			feedback_timer = 2.5
		return
	progression.call("set_player_style", "driving_test_stage", checkpoint_index + 1)
	hud.call("show_message", "Checkpoint %d/3 passed · %s" % [checkpoint_index + 1, checkpoint_name])
	if checkpoint_index == 2:
		hud.call("show_message", "All checkpoints passed. Return to Marina Driving School for your licence.")

func _build_marker() -> void:
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.12
	pole_mesh.bottom_radius = 0.16
	pole_mesh.height = 2.2
	pole.mesh = pole_mesh
	pole.position.y = 1.1
	var pole_mat := StandardMaterial3D.new()
	pole_mat.albedo_color = Color(0.08, 0.42, 0.48) if role == "desk" else Color(0.88, 0.58, 0.12)
	pole_mat.emission_enabled = true
	pole_mat.emission = pole_mat.albedo_color * 0.35
	pole.material_override = pole_mat
	add_child(pole)
	var sign := Label3D.new()
	sign.text = ("MARINA DRIVING SCHOOL" if role == "desk" else "CHECKPOINT %d\n%s" % [checkpoint_index + 1, checkpoint_name]).to_upper()
	sign.position = Vector3(0.0, 2.5, 0.0)
	sign.font_size = 18
	sign.outline_size = 6
	sign.modulate = Color(1.0, 0.92, 0.68)
	add_child(sign)
	for x in [-0.65, 0.65]:
		var cone := MeshInstance3D.new()
		var cone_mesh := CylinderMesh.new()
		cone_mesh.top_radius = 0.0
		cone_mesh.bottom_radius = 0.28
		cone_mesh.height = 0.65
		cone.mesh = cone_mesh
		cone.position = Vector3(x, 0.32, 0.0)
		cone.material_override = pole_mat
		add_child(cone)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(progression):
		return
	var style: Dictionary = progression.get("player_style")
	if role == "desk":
		_handle_desk(hud, player, progression, style)
	else:
		_handle_checkpoint(hud, vehicle, progression, style)

func _handle_desk(hud: Node, player: Node, progression: Node, style: Dictionary) -> void:
	if bool(style.get("driving_license", false)):
		hud.show_dialogue("Marina Driving School", "Your city driving licence is already issued. Drive safely and follow road signs.")
		return
	if bool(style.get("driving_test_active", false)):
		var stage := int(style.get("driving_test_stage", 0))
		if stage >= 3:
			progression.call("set_player_style", "driving_license", true)
			progression.call("set_player_style", "driving_test_active", false)
			progression.call("add_reputation", 8)
			progression.call("record_city_event", "marina_driving_license")
			hud.show_dialogue("Driving Test Passed", "Congratulations! Your Marina City driving licence is approved. You earned +8 reputation.")
		else:
			hud.show_message("Complete checkpoint %d of 3, then return here." % (stage + 1))
		return
	if int(player.get("cash_balance")) < LESSON_FEE:
		hud.show_message("The driving test registration costs ₹100.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) - LESSON_FEE)
	if player.has_method("save_now"):
		player.call("save_now")
	progression.call("set_player_style", "driving_test_active", true)
	progression.call("set_player_style", "driving_test_stage", 0)
	hud.show_dialogue("Marina Driving School", "Registration accepted · ₹100. Take your car and drive through all three checkpoints in order. Keep your speed below 12 km/h at each checkpoint, then return here to receive your licence.")
	
