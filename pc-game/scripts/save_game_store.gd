extends RefCounted
class_name CitySaveStore

const SAVE_SCHEMA_VERSION := 2

static func load_config(path: String) -> ConfigFile:
	var config := ConfigFile.new()
	var error := config.load(path)
	if error == OK:
		return config
	var backup := ConfigFile.new()
	if backup.load(path + ".bak") == OK:
		push_warning("Primary save could not be read; recovered the previous backup.")
		return backup
	push_warning("No readable primary or backup save was found; using safe defaults.")
	return ConfigFile.new()

static func save_config(config: ConfigFile, path: String) -> Error:
	config.set_value("meta", "save_schema_version", SAVE_SCHEMA_VERSION)
	var temporary_path := path + ".tmp"
	var backup_path := path + ".bak"
	var error := config.save(temporary_path)
	if error != OK:
		push_error("Could not write temporary save file: %s" % error)
		return error

	if FileAccess.file_exists(path):
		var previous_bytes := FileAccess.get_file_as_bytes(path)
		if previous_bytes.is_empty():
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))
			push_error("Could not read the previous save before replacing it.")
			return ERR_FILE_CANT_READ
		var backup_file := FileAccess.open(backup_path, FileAccess.WRITE)
		if backup_file == null:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))
			push_error("Could not open the save backup for writing.")
			return ERR_FILE_CANT_WRITE
		backup_file.store_buffer(previous_bytes)
		backup_file.close()
		var backup_check := ConfigFile.new()
		if backup_check.load(backup_path) != OK:
			DirAccess.remove_absolute(ProjectSettings.globalize_path(temporary_path))
			push_error("The previous save backup failed verification; original save was left untouched.")
			return ERR_FILE_CORRUPT

	var absolute_path := ProjectSettings.globalize_path(path)
	var absolute_temporary := ProjectSettings.globalize_path(temporary_path)
	var error_remove := OK
	if FileAccess.file_exists(path):
		error_remove = DirAccess.remove_absolute(absolute_path)
		if error_remove != OK:
			DirAccess.remove_absolute(absolute_temporary)
			push_error("Could not replace the old save file: %s" % error_remove)
			return error_remove
	error = DirAccess.rename_absolute(absolute_temporary, absolute_path)
	if error != OK:
		if FileAccess.file_exists(backup_path):
			var backup_bytes := FileAccess.get_file_as_bytes(backup_path)
			var restore_file := FileAccess.open(path, FileAccess.WRITE)
			if restore_file != null:
				restore_file.store_buffer(backup_bytes)
				restore_file.close()
		push_error("Could not finalize save file: %s" % error)
	return error
