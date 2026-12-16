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
	return ConfigFile.new()

static func save_config(config: ConfigFile, path: String) -> Error:
	config.set_value("meta", "save_schema_version", SAVE_SCHEMA_VERSION)
	var temporary_path := path + ".tmp"
	var backup_path := path + ".bak"
	var error := config.save(temporary_path)
	if error != OK:
		push_error("Could not write temporary save file: %s" % error)
		return error
	var absolute_path := ProjectSettings.globalize_path(path)
	var absolute_temporary := ProjectSettings.globalize_path(temporary_path)
	var absolute_backup := ProjectSettings.globalize_path(backup_path)
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(backup_path):
			DirAccess.remove_absolute(absolute_backup)
		error = DirAccess.copy_absolute(absolute_path, absolute_backup)
		if error != OK:
			DirAccess.remove_absolute(absolute_temporary)
			push_error("Could not protect the previous save before replacing it: %s" % error)
			return error
		DirAccess.remove_absolute(absolute_path)
	error = DirAccess.rename_absolute(absolute_temporary, absolute_path)
	if error != OK:
		if FileAccess.file_exists(backup_path):
			DirAccess.copy_absolute(absolute_backup, absolute_path)
		push_error("Could not finalize save file: %s" % error)
	return error
