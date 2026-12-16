extends Node
class_name WorldProgressionManager

signal reputation_changed(value: int)
signal world_flag_changed(flag: String, value: bool)
signal discovery_recorded(discovery_id: String)

const SAVE_PATH := "user://city_life_india_world.cfg"
const SAVE_VERSION := 1

var reputation: int = 0
var npc_relationships: Dictionary = {}
var world_flags: Dictionary = {}
var discovered_secrets: Array[String] = []
var owned_properties: Array[String] = []
var owned_vehicles: Array[String] = []
var completed_city_events: Array[String] = []
var player_style: Dictionary = {}
var current_home_id: String = ""
var home_spawn_positions: Dictionary = {}
var home_themes: Dictionary = {}

func _ready() -> void:
	add_to_group("world_progression")
	_load_state()

func add_reputation(amount: int) -> void:
	if amount == 0:
		return
	reputation = maxi(0, reputation + amount)
	reputation_changed.emit(reputation)
	_save_state()

func get_reputation_tier() -> String:
	if reputation >= 500:
		return "CITY ICON"
	if reputation >= 200:
		return "RESPECTED"
	if reputation >= 50:
		return "KNOWN"
	if reputation <= -50:
		return "DISTRUSTED"
	return "UNKNOWN"

func remember_npc(npc_id: String, change: int = 1) -> int:
	if npc_id.strip_edges().is_empty():
		return 0
	var value := int(npc_relationships.get(npc_id, 0)) + change
	value = clampi(value, -100, 100)
	npc_relationships[npc_id] = value
	_save_state()
	return value

func get_npc_relationship(npc_id: String) -> int:
	return int(npc_relationships.get(npc_id, 0))

func set_world_flag(flag: String, value: bool = true) -> void:
	if flag.strip_edges().is_empty():
		return
	world_flags[flag] = value
	world_flag_changed.emit(flag, value)
	_save_state()

func has_world_flag(flag: String) -> bool:
	return bool(world_flags.get(flag, false))

func record_discovery(discovery_id: String) -> bool:
	if discovery_id.strip_edges().is_empty() or discovered_secrets.has(discovery_id):
		return false
	discovered_secrets.append(discovery_id)
	discovery_recorded.emit(discovery_id)
	_save_state()
	return true

func register_owned_property(property_id: String) -> bool:
	return _add_unique(owned_properties, property_id)

func purchase_property(property_id: String, price: int) -> bool:
	if property_id.is_empty() or price < 0 or owned_properties.has(property_id):
		return false
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player) or player.get("cash_balance") == null:
		return false
	if int(player.get("cash_balance")) < price:
		return false
	player.set("cash_balance", int(player.get("cash_balance")) - price)
	if player.has_method("save_now"):
		player.call("save_now")
	owned_properties.append(property_id)
	set_world_flag("property_unlocked_" + property_id, true)
	_save_state()
	return true

func owns_property(property_id: String) -> bool:
	return owned_properties.has(property_id)

func get_owned_properties() -> Array[String]:
	return owned_properties.duplicate()

func set_current_home(property_id: String, spawn_position: Vector3) -> bool:
	if not owns_property(property_id):
		return false
	current_home_id = property_id
	home_spawn_positions[property_id] = [spawn_position.x, spawn_position.y, spawn_position.z]
	_save_state()
	return true

func set_home_theme(property_id: String, theme_id: int) -> void:
	if not owns_property(property_id):
		return
	home_themes[property_id] = clampi(theme_id, 0, 2)
	_save_state()

func get_home_theme(property_id: String) -> int:
	return int(home_themes.get(property_id, 0))

func get_current_home() -> String:
	return current_home_id

func get_home_spawn(property_id: String) -> Vector3:
	var saved: Array = home_spawn_positions.get(property_id, [])
	if saved.size() != 3:
		return Vector3.ZERO
	return Vector3(float(saved[0]), float(saved[1]), float(saved[2]))

func register_owned_vehicle(vehicle_id: String) -> bool:
	return _add_unique(owned_vehicles, vehicle_id)

func purchase_vehicle(vehicle_id: String, price: int) -> bool:
	if vehicle_id.is_empty() or price < 0:
		return false
	if owned_vehicles.has(vehicle_id):
		return false
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player) or player.get("cash_balance") == null:
		return false
	if int(player.get("cash_balance")) < price:
		return false
	player.set("cash_balance", int(player.get("cash_balance")) - price)
	if player.has_method("save_now"):
		player.call("save_now")
	owned_vehicles.append(vehicle_id)
	_save_state()
	return true

func owns_vehicle(vehicle_id: String) -> bool:
	return owned_vehicles.has(vehicle_id)

func get_owned_vehicles() -> Array[String]:
	return owned_vehicles.duplicate()

func record_city_event(event_id: String) -> bool:
	return _add_unique(completed_city_events, event_id)

func set_player_style(style_key: String, style_value: Variant) -> void:
	if style_key.strip_edges().is_empty():
		return
	player_style[style_key] = style_value
	_save_state()

func _add_unique(collection: Array[String], item_id: String) -> bool:
	if item_id.strip_edges().is_empty() or collection.has(item_id):
		return false
	collection.append(item_id)
	_save_state()
	return true

func _load_state() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var version := int(config.get_value("meta", "version", 0))
	if version > SAVE_VERSION:
		push_warning("World progression save is newer than this game build; keeping defaults.")
		return
	reputation = int(config.get_value("player", "reputation", 0))
	npc_relationships = config.get_value("relationships", "npcs", {})
	world_flags = config.get_value("world", "flags", {})
	discovered_secrets.assign(config.get_value("world", "discoveries", []))
	owned_properties.assign(config.get_value("ownership", "properties", []))
	owned_vehicles.assign(config.get_value("ownership", "vehicles", []))
	completed_city_events.assign(config.get_value("events", "completed", []))
	player_style = config.get_value("player", "style", {})
	current_home_id = str(config.get_value("homes", "current_home_id", ""))
	home_spawn_positions = config.get_value("homes", "spawn_positions", {})
	home_themes = config.get_value("homes", "themes", {})

func _save_state() -> void:
	var config := ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	config.set_value("player", "reputation", reputation)
	config.set_value("player", "style", player_style)
	config.set_value("homes", "current_home_id", current_home_id)
	config.set_value("homes", "spawn_positions", home_spawn_positions)
	config.set_value("homes", "themes", home_themes)
	config.set_value("relationships", "npcs", npc_relationships)
	config.set_value("world", "flags", world_flags)
	config.set_value("world", "discoveries", discovered_secrets)
	config.set_value("ownership", "properties", owned_properties)
	config.set_value("ownership", "vehicles", owned_vehicles)
	config.set_value("events", "completed", completed_city_events)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_error("Could not save City Life India world progression: %s" % error)
