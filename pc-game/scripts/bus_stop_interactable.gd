extends Node3D
class_name BusStopInteractable

@export var route_name: String = "ROUTE 01"
@export var destination: String = "MARINA - CENTRAL"
@export var service_note: String = "Local service · Please wait behind the kerb."
@export var arrival_board_name: String = "MarinaBusArrivalBoard"
@export var route_stops: String = "Marina Central → East Harbour → Marina Central"
@export var single_fare: int = 10
@export var bus_node_name: String = "MarinaCityBus"
const APPROACHING_RANGE := 65.0
const STOP_RANGE := 20.0

var refresh_elapsed := 0.0
var arrival_status := "Checking service..."

func _ready() -> void:
	add_to_group("story_interactable")
	_update_arrival_status()

func _process(delta: float) -> void:
	refresh_elapsed += delta
	if refresh_elapsed >= 1.0:
		refresh_elapsed = 0.0
		_update_arrival_status()

func _find_bus() -> Node3D:
	var scene := get_tree().current_scene
	if not is_instance_valid(scene):
		return null
	return scene.find_child(bus_node_name, true, false) as Node3D

func _update_arrival_status() -> void:
	var bus := _find_bus()
	if not is_instance_valid(bus):
		arrival_status = "SERVICE STARTING"
	else:
		var distance := global_position.distance_to(bus.global_position)
		var dwell := float(bus.get("stop_dwell_remaining"))
		if distance <= STOP_RANGE and dwell > 0.1:
			arrival_status = "BUS AT STOP · BOARDING"
		elif distance <= APPROACHING_RANGE:
			var speed := maxf(1.0, float(bus.get("cruise_speed")))
			var eta_seconds := maxi(1, ceili(maxf(0.0, distance - STOP_RANGE) / speed))
			arrival_status = "BUS APPROACHING · ~%d SEC" % eta_seconds
		else:
			arrival_status = "ROUTE ACTIVE · BUS ON CIRCUIT"
	var scene := get_tree().current_scene
	var board := scene.find_child(arrival_board_name, true, false) as Label3D if is_instance_valid(scene) else null
	if is_instance_valid(board):
		board.text = "%s  ·  %s\n%s" % [route_name, destination, arrival_status]

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(player):
		return
	if bool(player.get("is_on_city_bus")):
		hud.show_dialogue(route_name + " Bus Stop", "You're already travelling on this bus. Press E when it stops to get off.")
		return
	var bus := _find_bus()
	if is_instance_valid(bus) and bus.has_method("is_at_stop") and bus.call("is_at_stop"):
		var bus_to_stop := Vector2(bus.global_position.x - global_position.x, bus.global_position.z - global_position.z).length()
		if bus_to_stop <= 19.0 and bus.has_method("board_player") and bus.call("board_player", player):
			hud.show_message("Boarded %s · %s · ₹%d fare. Press E at a stop to get off." % [route_name, destination, single_fare])
			return
	var boarding_note := "You need ₹%d for a one-way ride. The fare is charged only when you board." % single_fare
	if int(player.get("cash_balance")) < single_fare:
		boarding_note = "Your wallet is short of the ₹%d bus fare. Visit a shop or earn some money first." % single_fare
	hud.show_dialogue(route_name + " Bus Stop", "%s\nDestination: %s\nRoute: %s\nFare: ₹%d one way\nLive service: %s\n%s\n%s\nWait for the bus to arrive and open its doors, then press E to board." % [route_name, destination, route_stops, single_fare, arrival_status, service_note, boarding_note])
