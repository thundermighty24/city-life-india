extends SceneTree

const WORLD_BOOTSTRAP = preload("res://scripts/world_bootstrap.gd")


func _initialize() -> void:
	call_deferred("_run_check")


func _run_check() -> void:
	var world := WORLD_BOOTSTRAP.new() as Node3D
	world.set("weather_state", "clear")
	world.set("world_clock_hours", 8.0)
	var market_peak := float(world.call("get_pedestrian_activity_multiplier", "market"))
	var commuter_peak := float(world.call("get_pedestrian_activity_multiplier", "commuter"))
	var resident_day := float(world.call("get_pedestrian_activity_multiplier", "residential"))
	var traffic_rush := float(world.call("get_ambient_traffic_speed_multiplier"))

	world.set("world_clock_hours", 12.0)
	var traffic_midday := float(world.call("get_ambient_traffic_speed_multiplier"))
	var market_midday := float(world.call("get_pedestrian_activity_multiplier", "market"))

	world.set("world_clock_hours", 23.5)
	var market_night := float(world.call("get_pedestrian_activity_multiplier", "market"))
	var commuter_night := float(world.call("get_pedestrian_activity_multiplier", "commuter"))
	var resident_night := float(world.call("get_pedestrian_activity_multiplier", "residential"))

	world.set("world_clock_hours", 18.0)
	var evening_peak := float(world.call("get_pedestrian_activity_multiplier", "evening"))
	world.set("weather_state", "rain")
	var traffic_rain := float(world.call("get_ambient_traffic_speed_multiplier"))
	var pedestrian_rain := float(world.call("get_pedestrian_activity_multiplier", "evening"))

	world.set("weather_state", "overcast")
	var traffic_overcast := float(world.call("get_ambient_traffic_speed_multiplier"))

	var checks_passed := (
		market_peak > market_night
		and market_midday > market_night
		and commuter_peak > commuter_night
		and resident_day > resident_night
		and evening_peak > pedestrian_rain
		and traffic_rush < traffic_midday
		and traffic_rain < traffic_midday
		and traffic_overcast < traffic_midday
	)
	var observed := {
		"market_peak": market_peak,
		"market_night": market_night,
		"commuter_peak": commuter_peak,
		"commuter_night": commuter_night,
		"resident_day": resident_day,
		"resident_night": resident_night,
		"evening_peak": evening_peak,
		"traffic_rush": traffic_rush,
		"traffic_midday": traffic_midday,
		"traffic_rain": traffic_rain,
		"traffic_overcast": traffic_overcast,
		"pedestrian_rain": pedestrian_rain
	}
	for profile in ["all_day", "market", "commuter", "evening", "residential", "unknown"]:
		world.set("weather_state", "clear")
		var multiplier := float(world.call("get_pedestrian_activity_multiplier", profile))
		if multiplier < 0.2 or multiplier > 1.0:
			checks_passed = false
	if not checks_passed:
		push_error("LIVING CITY INTEGRITY CHECK FAILED: schedule or weather response was outside its expected relationship. Observed: %s" % [str(observed)])
		world.free()
		quit(1)
		return

	world.free()
	print("LIVING CITY INTEGRITY CHECK PASSED: daypart pedestrian routines, rush-hour traffic and monsoon/overcast speed response are active.")
	quit(0)
