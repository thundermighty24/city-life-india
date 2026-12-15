extends Node
class_name StoryMissionManager
enum MissionStage { MEET_MAYA, FIND_LOGBOOK, RETURN_TO_MAYA, COMPLETE }
var stage: MissionStage = MissionStage.MEET_MAYA
var hud: Node
func _ready() -> void:
	add_to_group("story_manager")
func register_hud(value: Node) -> void:
	hud = value
	_update_objective()
func interact_with_maya() -> void:
	match stage:
		MissionStage.MEET_MAYA:
			stage = MissionStage.FIND_LOGBOOK
			hud.show_dialogue("Maya", "Your father's boat was found drifting offshore. I found a page from his harbour log near the old pier. Bring it to me.")
			_update_objective()
		MissionStage.FIND_LOGBOOK:
			hud.show_dialogue("Maya", "The missing logbook page should be near the end of the old pier. Look carefully.")
		MissionStage.RETURN_TO_MAYA:
			stage = MissionStage.COMPLETE
			hud.show_dialogue("Maya", "This entry changes everything. Your father recorded a night cargo transfer that never appeared in the official harbour register.")
			_update_objective()
		MissionStage.COMPLETE:
			hud.show_dialogue("Maya", "I'll check the harbour records. Ask around the Marina Quarter for more information.")
func interact_with_logbook() -> void:
	if stage == MissionStage.FIND_LOGBOOK:
		stage = MissionStage.RETURN_TO_MAYA
		hud.show_dialogue("ARJUN", "A torn harbour log page... the entry is dated the night Dad disappeared. I'd better take this to Maya.")
		_update_objective()
	elif stage == MissionStage.MEET_MAYA:
		hud.show_message("You should speak to Maya first.")
	elif stage == MissionStage.RETURN_TO_MAYA:
		hud.show_message("You already have the page. Return to Maya.")
	else:
		hud.show_message("The harbour log clue has been recorded.")
func _update_objective() -> void:
	if not hud:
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
