extends SceneTree

const SAVE_STORE = preload("res://scripts/save_game_store.gd")
const TEST_PATH := "user://city_save_store_integrity_test.cfg"

func _initialize() -> void:
	call_deferred("_run_check")

func _run_check() -> void:
	var absolute_path := ProjectSettings.globalize_path(TEST_PATH)
	var backup_path := ProjectSettings.globalize_path(TEST_PATH + ".bak")
	var temporary_path := ProjectSettings.globalize_path(TEST_PATH + ".tmp")
	_cleanup_test_files()

	var first := ConfigFile.new()
	first.set_value("player", "cash_balance", 725)
	var first_error := SAVE_STORE.save_config(first, TEST_PATH)
	if first_error != OK:
		_fail("Initial save failed: %s" % first_error)
		return

	var second := ConfigFile.new()
	second.set_value("player", "cash_balance", 910)
	var second_error := SAVE_STORE.save_config(second, TEST_PATH)
	if second_error != OK:
		_fail("Second save failed: %s" % second_error)
		return

	if not FileAccess.file_exists(TEST_PATH + ".bak"):
		_fail("A backup was not created before replacing the primary save.")
		return

	var corrupt := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	if corrupt == null:
		_fail("Could not open the primary save for corruption simulation.")
		return
	corrupt.store_string("[player\ncash_balance = 910")
	corrupt.close()

	var damaged_primary := ConfigFile.new()
	var damaged_error := damaged_primary.load(TEST_PATH)
	if damaged_error == OK:
		_fail("Corruption simulation did not produce an unreadable ConfigFile.")
		return

	var backup_verification := ConfigFile.new()
	var backup_error := backup_verification.load(TEST_PATH + ".bak")
	if backup_error != OK or int(backup_verification.get_value("player", "cash_balance", -1)) != 725:
		_fail("The backup file itself was not readable after primary corruption (error %s)." % backup_error)
		return

	var recovered := SAVE_STORE.load_config(TEST_PATH)
	var recovered_cash := int(recovered.get_value("player", "cash_balance", -1))
	if recovered_cash != 725:
		_fail("Backup recovery returned %d instead of the previous saved value 725." % recovered_cash)
		return

	# A recovered backup must remain usable as the basis for the next save.
	recovered.set_value("player", "cash_balance", 880)
	var recovery_save_error := SAVE_STORE.save_config(recovered, TEST_PATH)
	if recovery_save_error != OK:
		_fail("Saving after backup recovery failed: %s." % recovery_save_error)
		return
	var recovered_primary := ConfigFile.new()
	if recovered_primary.load(TEST_PATH) != OK or int(recovered_primary.get_value("player", "cash_balance", -1)) != 880:
		_fail("The new primary save was not readable after recovery.")
		return
	var preserved_backup := ConfigFile.new()
	if preserved_backup.load(TEST_PATH + ".bak") != OK or int(preserved_backup.get_value("player", "cash_balance", -1)) != 725:
		_fail("The known-good backup was overwritten by the corrupted primary during recovery.")
		return

	# Once the primary is healthy again, normal backup rotation should resume.
	recovered_primary.set_value("player", "cash_balance", 940)
	var subsequent_save_error := SAVE_STORE.save_config(recovered_primary, TEST_PATH)
	if subsequent_save_error != OK:
		_fail("A second post-recovery save failed: %s." % subsequent_save_error)
		return
	var rotated_backup := ConfigFile.new()
	if rotated_backup.load(TEST_PATH + ".bak") != OK or int(rotated_backup.get_value("player", "cash_balance", -1)) != 880:
		_fail("A healthy primary save did not rotate into the backup on the next save.")
		return

	_cleanup_test_files()
	print("SAVE STORE INTEGRITY CHECK PASSED: backup recovery, post-recovery saving and normal backup rotation all work.")
	quit(0)

func _fail(reason: String) -> void:
	push_error("SAVE STORE INTEGRITY CHECK FAILED: " + reason)
	_cleanup_test_files()
	quit(1)

func _cleanup_test_files() -> void:
	for path in [TEST_PATH, TEST_PATH + ".bak", TEST_PATH + ".tmp"]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
