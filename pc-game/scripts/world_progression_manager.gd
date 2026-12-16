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
	var saved_reputation: Variant = config.get_value("player", "reputation", 0)
	reputation = int(saved_reputation) if typeof(saved_reputation) in [TYPE_INT, TYPE_FLOAT] else 0
	var saved_relationships: Variant = config.get_value("relationships", "npcs", {})
	npc_relationships = saved_relationships if saved_relationships is Dictionary else {}
	var saved_flags: Variant = config.get_value("world", "flags", {})
	world_flags = saved_flags if saved_flags is Dictionary else {}
	discovered_secrets = _clean_string_array(config.get_value("world", "discoveries", []))
	owned_properties = _clean_string_array(config.get_value("ownership", "properties", []))
	owned_vehicles = _clean_string_array(config.get_value("ownership", "vehicles", []))
	completed_city_events = _clean_string_array(config.get_value("events", "completed", []))
	var saved_style: Variant = config.get_value("player", "style", {})
	player_style = saved_style if saved_style is Dictionary else {}
	var saved_home_id: Variant = config.get_value("homes", "current_home_id", "")
	current_home_id = str(saved_home_id) if saved_home_id is String else ""
	var saved_spawns: Variant = config.get_value("homes", "spawn_positions", {})
	home_spawn_positions = saved_spawns if saved_spawns is Dictionary else {}
	var saved_themes: Variant = config.get_value("homes", "themes", {})
	home_themes = saved_themes if saved_themes is Dictionary else {}
	_sanitize_progression_state()

func _clean_string_array(value: Variant) -> Array[String]:
	var cleaned: Array[String] = []
	if not value is Array:
		return cleaned
	for entry in value:
		if not entry is String:
			continue
		var item_id: String = str(entry).strip_edges()
		if not item_id.is_empty() and not cleaned.has(item_id):
			cleaned.append(item_id)
	return cleaned

func _sanitize_progression_state() -> void:
	reputation = clampi(reputation, 0, 10000)

	var cleaned_relationships: Dictionary = {}
	if npc_relationships is Dictionary:
		for raw_npc_id in npc_relationships:
			var npc_id: String = str(raw_npc_id).strip_edges()
			var raw_value: Variant = npc_relationships[raw_npc_id]
			if npc_id.is_empty() or typeof(raw_value) not in [TYPE_INT, TYPE_FLOAT]:
				continue
			cleaned_relationships[npc_id] = clampi(int(raw_value), -100, 100)
	npc_relationships = cleaned_relationships

	var cleaned_flags: Dictionary = {}
	if world_flags is Dictionary:
		for raw_flag in world_flags:
			var flag: String = str(raw_flag).strip_edges()
			var raw_value: Variant = world_flags[raw_flag]
			if not flag.is_empty() and typeof(raw_value) == TYPE_BOOL:
				cleaned_flags[flag] = raw_value
	world_flags = cleaned_flags

	discovered_secrets = _clean_string_array(discovered_secrets)
	owned_properties = _clean_string_array(owned_properties)
	owned_vehicles = _clean_string_array(owned_vehicles)
	completed_city_events = _clean_string_array(completed_city_events)

	var cleaned_style: Dictionary = {}
	if player_style is Dictionary:
		for raw_key in player_style:
			var style_key: String = str(raw_key).strip_edges()
			var style_value: Variant = player_style[raw_key]
			if style_key.is_empty():
				continue
			if typeof(style_value) in [TYPE_BOOL, TYPE_INT, TYPE_FLOAT, TYPE_STRING]:
				cleaned_style[style_key] = style_value
	player_style = cleaned_style

	var cleaned_spawns: Dictionary = {}
	if home_spawn_positions is Dictionary:
		for raw_home_id in home_spawn_positions:
			var home_id: String = str(raw_home_id).strip_edges()
			var raw_position: Variant = home_spawn_positions[raw_home_id]
			if home_id.is_empty() or not raw_position is Array or raw_position.size() != 3:
				continue
			var valid_position := true
			var coordinates: Array[float] = []
			for component in raw_position:
				if typeof(component) not in [TYPE_INT, TYPE_FLOAT]:
					valid_position = false
					break
				var coordinate := float(component)
				if not (absf(coordinate) <= 2000.0):
					valid_position = false
					break
				coordinates.append(coordinate)
			if valid_position and coordinates.size() == 3:
				cleaned_spawns[home_id] = coordinates
	home_spawn_positions = cleaned_spawns

	var cleaned_themes: Dictionary = {}
	if home_themes is Dictionary:
		for raw_home_id in home_themes:
			var home_id := str(raw_home_id).strip_edges()
			var raw_theme: Variant = home_themes[raw_home_id]
			if home_id.is_empty() or typeof(raw_theme) not in [TYPE_INT, TYPE_FLOAT]:
				continue
			cleaned_themes[home_id] = clampi(int(raw_theme), 0, 2)
	home_themes = cleaned_themes

	if not current_home_id.is_empty() and not owned_properties.has(current_home_id):
		current_home_id = ""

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
