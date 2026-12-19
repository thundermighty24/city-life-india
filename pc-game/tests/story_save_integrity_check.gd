extends SceneTree

const STORY_MANAGER_SCRIPT = preload("res://scripts/story_mission_manager.gd")
const SAVE_STORE = preload("res://scripts/save_game_store.gd")
const TEST_SAVE_PATH := "user://story_save_integrity_test.cfg"
const FINAL_STORY_STAGE := 48

func _initialize() -> void:
	call_deferred("_run_check")

func _run_check() -> void:
	_cleanup_test_files()

	var manager := STORY_MANAGER_SCRIPT.new() as Node
	manager.set("save_path", TEST_SAVE_PATH)
	root.add_child(manager)
	if int(manager.get("stage")) != 0:
		_fail("A missing test save must start at the first story stage.", manager)
		return

	manager.set("stage", FINAL_STORY_STAGE)
	manager.call("save_now")
	var reloaded_manager := STORY_MANAGER_SCRIPT.new() as Node
	reloaded_manager.set("save_path", TEST_SAVE_PATH)
	root.add_child(reloaded_manager)
	if int(reloaded_manager.get("stage")) != FINAL_STORY_STAGE:
		_fail("The final story stage (%d) must survive save/reload; got %d." % [FINAL_STORY_STAGE, int(reloaded_manager.get("stage"))], manager, reloaded_manager)
		return

	var invalid_save := ConfigFile.new()
	invalid_save.set_value("story", "stage", FINAL_STORY_STAGE + 100)
	if invalid_save.save(TEST_SAVE_PATH) != OK:
		_fail("Could not write the out-of-range story-stage fixture.", manager, reloaded_manager)
		return
	reloaded_manager.call("load_progress")
	if int(reloaded_manager.get("stage")) != 0:
		_fail("An unsupported future stage must safely reset to the first story stage.", manager, reloaded_manager)
		return

	invalid_save.set_value("story", "stage", -1)
	if invalid_save.save(TEST_SAVE_PATH) != OK:
		_fail("Could not write the negative story-stage fixture.", manager, reloaded_manager)
		return
	reloaded_manager.call("load_progress")
	if int(reloaded_manager.get("stage")) != 0:
		_fail("A negative story stage must safely reset to the first story stage.", manager, reloaded_manager)
		return

	manager.queue_free()
	reloaded_manager.queue_free()
	_cleanup_test_files()
	print("STORY SAVE INTEGRITY CHECK PASSED: final chapter progress restores, and invalid stages are rejected.")
	quit(0)

func _fail(reason: String, first: Node = null, second: Node = null) -> void:
	push_error("STORY SAVE INTEGRITY CHECK FAILED: " + reason)
	if is_instance_valid(first):
		first.queue_free()
	if is_instance_valid(second):
		second.queue_free()
	_cleanup_test_files()
	quit(1)

func _cleanup_test_files() -> void:
	for path in [TEST_SAVE_PATH, TEST_SAVE_PATH + ".bak", TEST_SAVE_PATH + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
