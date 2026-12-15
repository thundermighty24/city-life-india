extends Node
class_name StoryMissionManager

enum MissionStage { MEET_MAYA, FIND_LOGBOOK, RETURN_TO_MAYA, COMPLETE }
const SAVE_PATH := "user://city_life_india_save.cfg"

var stage: MissionStage = MissionStage.MEET_MAYA
var hud: Node

func _ready() -> void:
	add_to_group("story_manager")
	load_progress()

func register_hud(value: Node) -> void:
	hud = value
	_update_objective()

func interact_with_maya() -> void:
	match stage:
		MissionStage.MEET_MAYA:
			stage = MissionStage.FIND_LOGBOOK
			_save_progress()
			_show_dialogue("Maya", "Your father's boat was found drifting offshore. I found a page from his harbour log near the old pier. Bring it to me.")
			_update_objective()
		MissionStage.FIND_LOGBOOK:
			_show_dialogue("Maya", "The missing logbook page should be near the end of the old pier. Look carefully.")
		MissionStage.RETURN_TO_MAYA:
			stage = MissionStage.COMPLETE
			_save_progress()
			_show_dialogue("Maya", "This entry changes everything. Your father recorded a night cargo transfer that never appeared in the official harbour register.")
			_update_objective()
		MissionStage.COMPLETE:
			_show_dialogue("Maya", "I'll check the harbour records. Ask around the Marina Quarter for more information.")

func interact_with_logbook() -> void:
	if stage == MissionStage.FIND_LOGBOOK:
		stage = MissionStage.RETURN_TO_MAYA
		_save_progress()
		_show_dialogue("ARJUN", "A torn harbour log page... the entry is dated the night Dad disappeared. I'd better take this to Maya.")
		_update_objective()
	elif stage == MissionStage.MEET_MAYA:
		_show_message("You should speak to Maya first.")
	elif stage == MissionStage.RETURN_TO_MAYA:
		_show_message("You already have the page. Return to Maya.")
	else:
		_show_message("The harbour log clue has been recorded.")

func load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var saved_stage := int(config.get_value("story", "stage", MissionStage.MEET_MAYA))
	stage = clampi(saved_stage, MissionStage.MEET_MAYA, MissionStage.COMPLETE) as MissionStage

func save_now() -> void:
	_save_progress()

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("story", "stage", int(stage))
	config.save(SAVE_PATH)

func _show_dialogue(who: String, line: String) -> void:
	if is_instance_valid(hud):
		hud.show_dialogue(who, line)

func _show_message(line: String) -> void:
	if is_instance_valid(hud):
		hud.show_message(line)

func _update_objective() -> void:
	if not is_instance_valid(hud):
		return
	match stage:
		MissionStage.MEET_MAYA:
			hud.set_objective("STORY 01 · RETURN TO THE COAST\nFind Maya near the harbour office.")
		MissionStage.FIND_LOGBOOK:
			hud.set_objective("STORY 01 · THE MISSING ENTRY\nSearch the old pier for the torn harbour log page.")
		MissionStage.RETURN_TO_MAYA:
			hud.set_objective("STORY 01 · THE MISSING ENTRY\nTake the harbour log page back to Maya.")
		MissionStage.COMPLETE:
			hud.set_objective("STORY 01 COMPLETE · THE MISSING ENTRY\nNew lead unlocked: ask around the Marina Quarter.")
