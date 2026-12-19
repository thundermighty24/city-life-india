extends Node
class_name StoryMissionManager

# Keep existing values stable: saved games rely on stages 0-7.
enum MissionStage { MEET_MAYA, FIND_LOGBOOK, RETURN_TO_MAYA, COMPLETE, TALK_TO_RAVI, FIND_MANIFEST, RETURN_TO_RAVI, STORY_COMPLETE, MEET_CLERK, FIND_LEDGER, RETURN_TO_RAVI_WITH_LEDGER, FINAL_STORY_COMPLETE, MEET_INSPECTOR, FIND_TRANSFER_ORDER, RETURN_TO_INSPECTOR, MISSION_FOUR_COMPLETE, MEET_LEELA, FIND_ROUTE_NOTE, RETURN_TO_RAFIQ, MISSION_FIVE_COMPLETE, MEET_OLD_TOWN_COURIER, FIND_SEALED_PARCEL, RETURN_TO_LEELA, MISSION_SIX_COMPLETE, MEET_GATE_OFFICER, INSPECT_GATE_TERMINAL, RETURN_TO_GATE_OFFICER, MISSION_SEVEN_COMPLETE, MEET_APPROVAL_CLERK, INSPECT_APPROVAL_LEDGER, RETURN_TO_APPROVAL_CLERK, MISSION_EIGHT_COMPLETE, MEET_SENIOR_ARCHIVIST, INSPECT_SECURITY_REGISTER, RETURN_TO_SENIOR_ARCHIVIST, MISSION_NINE_COMPLETE, MEET_ARCHIVE_CUSTODIAN, INSPECT_TRANSFER_MANIFEST, RETURN_TO_ARCHIVE_CUSTODIAN, MISSION_TEN_COMPLETE, MEET_STOREHOUSE_KEEPER, INSPECT_STOREHOUSE_LEDGER, RETURN_TO_STOREHOUSE_KEEPER, MISSION_ELEVEN_COMPLETE, FIND_FATHERS_RADIO_MESSAGE, RETURN_TO_VIKRAM, MEET_COAST_GUARD, REUNITE_WITH_FATHER, MISSION_TWELVE_COMPLETE }
const SAVE_PATH := "user://city_life_india_save.cfg"
const MAX_SUPPORTED_STAGE := MissionStage.MISSION_TWELVE_COMPLETE
const SAVE_STORE = preload("res://scripts/save_game_store.gd")

# Kept configurable so isolated integrity tests never touch a player's real save.
var save_path: String = SAVE_PATH

var stage: MissionStage = MissionStage.MEET_MAYA
var hud: Node

func _ready() -> void:
	add_to_group("story_manager")
	load_progress()

func register_hud(value: Node) -> void:
	hud = value
	_update_objective()

func get_objective_target() -> Node3D:
	var target_name := ""
	match stage:
		MissionStage.MEET_MAYA, MissionStage.RETURN_TO_MAYA:
			target_name = "Maya"
		MissionStage.FIND_LOGBOOK:
			target_name = "TornHarbourLog"
		MissionStage.COMPLETE, MissionStage.RETURN_TO_RAVI, MissionStage.RETURN_TO_RAVI_WITH_LEDGER:
			target_name = "Ravi"
		MissionStage.TALK_TO_RAVI:
			target_name = "Ravi"
		MissionStage.FIND_MANIFEST:
			target_name = "WarehouseManifest"
		MissionStage.STORY_COMPLETE, MissionStage.MEET_CLERK:
			target_name = "HarbourRecordsClerk"
		MissionStage.FIND_LEDGER:
			target_name = "OldCompanyLedger"
		MissionStage.FINAL_STORY_COMPLETE, MissionStage.MEET_INSPECTOR, MissionStage.RETURN_TO_INSPECTOR:
			target_name = "PortInspector"
		MissionStage.FIND_TRANSFER_ORDER:
			target_name = "PrivateTransferOrder"
		MissionStage.MEET_LEELA:
			target_name = "DrLeela"
		MissionStage.FIND_ROUTE_NOTE:
			target_name = "EastHarbourRouteNote"
		MissionStage.RETURN_TO_RAFIQ:
			target_name = "RafiqTheMechanic"
		MissionStage.MISSION_FIVE_COMPLETE:
			target_name = "RafiqTheMechanic"
		MissionStage.MEET_OLD_TOWN_COURIER:
			target_name = "OldTownCourier"
		MissionStage.FIND_SEALED_PARCEL:
			target_name = "OldTownSealedParcel"
		MissionStage.RETURN_TO_LEELA:
			target_name = "DrLeela"
		MissionStage.MEET_GATE_OFFICER, MissionStage.RETURN_TO_GATE_OFFICER:
			target_name = "HarbourSecurityOfficer"
		MissionStage.INSPECT_GATE_TERMINAL:
			target_name = "RestrictedDockTerminal"
		MissionStage.MEET_APPROVAL_CLERK, MissionStage.RETURN_TO_APPROVAL_CLERK:
			target_name = "PortApprovalClerk"
		MissionStage.INSPECT_APPROVAL_LEDGER:
			target_name = "PortApprovalLedger"
		MissionStage.MEET_SENIOR_ARCHIVIST, MissionStage.RETURN_TO_SENIOR_ARCHIVIST:
			target_name = "SeniorSecurityArchivist"
		MissionStage.INSPECT_SECURITY_REGISTER:
			target_name = "SeniorSecurityRegister"
		MissionStage.MEET_ARCHIVE_CUSTODIAN, MissionStage.RETURN_TO_ARCHIVE_CUSTODIAN:
			target_name = "RestrictedArchiveCustodian"
		MissionStage.INSPECT_TRANSFER_MANIFEST:
			target_name = "RestrictedTransferManifest"
		MissionStage.MISSION_TEN_COMPLETE:
			target_name = "RestrictedArchiveCustodian"
		MissionStage.MEET_STOREHOUSE_KEEPER, MissionStage.RETURN_TO_STOREHOUSE_KEEPER:
			target_name = "SecondaryHarbourStorehouseKeeper"
		MissionStage.INSPECT_STOREHOUSE_LEDGER:
			target_name = "SH06WarehouseLedger"
		MissionStage.MISSION_ELEVEN_COMPLETE, MissionStage.RETURN_TO_VIKRAM:
			target_name = "VikramKurup"
		MissionStage.FIND_FATHERS_RADIO_MESSAGE:
			target_name = "FathersRadioMessage"
		MissionStage.MEET_COAST_GUARD:
			target_name = "HarbourRescueOfficer"
		MissionStage.REUNITE_WITH_FATHER:
			hud.set_objective("STORY 12 · THE WAY HOME\\nReunite with your father at the Old Town shelter.")
		MissionStage.MISSION_TWELVE_COMPLETE:
			hud.set_objective("STORY 12 COMPLETE · THE LAST RADIO CALL\\nThe missing crew is safe. Explore the city and continue your own story.")
			target_name = "FatherRaghavan"
		_:
			return null
	var scene := get_tree().current_scene
	if not is_instance_valid(scene):
		return null
	var target := scene.find_child(target_name, true, false)
	return target as Node3D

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
		_:
			_show_dialogue("Maya", "I'll check the harbour records. Ravi at the market may know who moved that cargo.")

func interact_with_ravi() -> void:
	match stage:
		MissionStage.COMPLETE:
			stage = MissionStage.TALK_TO_RAVI
			_save_progress()
			_show_dialogue("Ravi", "Your father's boat wasn't the only thing moving that night. A warehouse manifest went missing. I saw a copy near the fish market storehouse.")
			_update_objective()
		MissionStage.TALK_TO_RAVI:
			stage = MissionStage.FIND_MANIFEST
			_save_progress()
			_show_dialogue("Ravi", "Check the storehouse desk. The manifest should list the night cargo consignment.")
			_update_objective()
		MissionStage.FIND_MANIFEST:
			_show_dialogue("Ravi", "Find that manifest at the storehouse. It may tell us who signed for the cargo.")
		MissionStage.RETURN_TO_RAVI:
			stage = MissionStage.STORY_COMPLETE
			_save_progress()
			_show_dialogue("Ravi", "This signature belongs to a company that officially shut down years ago. Someone is hiding the real cargo trail.")
			_update_objective()
		MissionStage.STORY_COMPLETE:
			stage = MissionStage.MEET_CLERK
			_save_progress()
			_show_dialogue("Ravi", "There is one person who might know why that company still appears in the records: the harbour records clerk. Ask for the old company ledger.")
			_update_objective()
		MissionStage.MEET_CLERK, MissionStage.FIND_LEDGER:
			_show_dialogue("Ravi", "The harbour records clerk handles the old company files. See if they can locate the ledger.")
		MissionStage.RETURN_TO_RAVI_WITH_LEDGER:
			stage = MissionStage.FINAL_STORY_COMPLETE
			_save_progress()
			_show_dialogue("Ravi", "This ledger proves the company never truly disappeared. Its accounts continued under a different port code. Your father was following the money. We need to find who changed those records.")
			_update_objective()
		MissionStage.FINAL_STORY_COMPLETE:
			stage = MissionStage.MEET_INSPECTOR
			_save_progress()
			_show_dialogue("Ravi", "The port-code change was approved by someone inside the security chain. Find the port inspector near the container yard. They may know who authorised it.")
			_update_objective()
		_:
			_show_dialogue("Ravi", "I don't know anything else. Ask Maya about the harbour log first.")

func interact_with_inspector() -> void:
	match stage:
		MissionStage.MEET_INSPECTOR:
			stage = MissionStage.FIND_TRANSFER_ORDER
			_save_progress()
			_show_dialogue("Port Inspector", "The old code was reactivated through a private transfer request. The original authorisation is filed in the container yard office. Find the transfer order.")
			_update_objective()
		MissionStage.FIND_TRANSFER_ORDER:
			_show_dialogue("Port Inspector", "Look in the container yard office for the original transfer order. It should carry the authorising signature.")
		MissionStage.RETURN_TO_INSPECTOR:
			stage = MissionStage.MISSION_FOUR_COMPLETE
			_save_progress()
			_show_dialogue("Port Inspector", "This authorisation carries the initials V.K. and a security clearance stamp. That is not a routine clerk's approval. Someone with senior port access signed it.")
			_update_objective()
		MissionStage.MISSION_FOUR_COMPLETE:
			_show_dialogue("Port Inspector", "The initials V.K. are our strongest lead. I cannot identify the signer from this copy alone.")
		_:
			_show_dialogue("Port Inspector", "I handle container-yard compliance. If you are following an old cargo code, speak to Ravi.")

func interact_with_transfer_order() -> void:
	if stage == MissionStage.FIND_TRANSFER_ORDER:
		stage = MissionStage.RETURN_TO_INSPECTOR
		_save_progress()
		_show_dialogue("ARJUN", "A private transfer order with a senior security clearance stamp. The initials V.K. appear beside the authorisation.")
		_update_objective()
	elif stage < MissionStage.FIND_TRANSFER_ORDER:
		_show_message("Speak to the port inspector before searching the container yard office.")
	elif stage == MissionStage.RETURN_TO_INSPECTOR:
		_show_message("You have the transfer order. Take it to the port inspector.")
	else:
		_show_message("The transfer order has been recorded.")

func interact_with_clerk() -> void:
	match stage:
		MissionStage.MEET_CLERK:
			stage = MissionStage.FIND_LEDGER
			_save_progress()
			_show_dialogue("Harbour Clerk", "That company file was archived years ago. There is an old ledger in the records annex. The shelf label is Port Accounts — 09.")
			_update_objective()
		MissionStage.FIND_LEDGER:
			_show_dialogue("Harbour Clerk", "The old ledger should be in the records annex, under Port Accounts — 09. Please don't remove any other files.")
		_:
			_show_dialogue("Harbour Clerk", "The records are being reorganised. If you need an old company file, speak to Ravi first.")

func interact_with_ledger() -> void:
	if stage == MissionStage.FIND_LEDGER:
		stage = MissionStage.RETURN_TO_RAVI_WITH_LEDGER
		_save_progress()
		_show_dialogue("ARJUN", "The old company ledger lists payments after the company supposedly closed. Ravi needs to see this.")
		_update_objective()
	elif stage < MissionStage.FIND_LEDGER:
		_show_message("Speak to the harbour records clerk before searching the annex.")
	elif stage == MissionStage.RETURN_TO_RAVI_WITH_LEDGER:
		_show_message("You have the ledger. Take it to Ravi at the fish market.")
	else:
		_show_message("The old company ledger has been recorded.")

func interact_with_manifest() -> void:
	if stage == MissionStage.FIND_MANIFEST:
		stage = MissionStage.RETURN_TO_RAVI
		_save_progress()
		_show_dialogue("ARJUN", "A warehouse manifest with a suspicious company signature. Ravi needs to see this.")
		_update_objective()
	elif stage < MissionStage.FIND_MANIFEST:
		_show_message("Speak to Ravi before searching the storehouse.")
	elif stage == MissionStage.RETURN_TO_RAVI:
		_show_message("You already found the manifest. Take it to Ravi.")
	else:
		_show_message("The warehouse manifest has been recorded.")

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


func interact_with_leela() -> void:
	match stage:
		MissionStage.RETURN_TO_LEELA:
			stage = MissionStage.MISSION_SIX_COMPLETE
			_save_progress()
			_show_dialogue("Dr. Leela", "This access tag belongs to the restricted dock gate. The receipt carries the same V.K. initials. Someone is using medical deliveries to move items past harbour security.")
			_update_objective()
		MissionStage.MISSION_SIX_COMPLETE:
			stage = MissionStage.MEET_GATE_OFFICER
			_save_progress()
			_show_dialogue("Dr. Leela", "The access tag is registered to Gate 03, a restricted entrance beyond the ferry depot. Speak with the harbour security officer there and ask them to verify its last scan.")
			_update_objective()
		MissionStage.MEET_GATE_OFFICER, MissionStage.INSPECT_GATE_TERMINAL:
			_show_dialogue("Dr. Leela", "The tag points to Gate 03 beyond the ferry depot. Ask the officer to check its access terminal.")
		MissionStage.MEET_LEELA:
			stage = MissionStage.FIND_ROUTE_NOTE
			_save_progress()
			_show_dialogue("Dr. Leela", "A delivery rider brought an injured dock worker here. He was carrying a route slip marked with the same old port code. It fell near the East Harbour bus shelter. Can you find it?")
			_update_objective()
		MissionStage.FIND_ROUTE_NOTE:
			_show_dialogue("Dr. Leela", "Please look near the East Harbour bus shelter for the delivery route slip.")
		_:
			_show_dialogue("Dr. Leela", "I hope the harbour workers are finally safe.")

func interact_with_rafiq() -> void:
	match stage:
		MissionStage.RETURN_TO_RAFIQ:
			stage = MissionStage.MISSION_FIVE_COMPLETE
			_save_progress()
			_show_dialogue("Rafiq the Mechanic", "This route slip matches a delivery van I repaired last week. The driver was told to avoid the main harbour gate. Someone is moving cargo through the old town.")
			_update_objective()
		MissionStage.MISSION_FIVE_COMPLETE:
			stage = MissionStage.MEET_OLD_TOWN_COURIER
			_save_progress()
			_show_dialogue("Rafiq the Mechanic", "A courier named Imran used the back lane yesterday. Find him near the old ferry depot. He may know where the delivery ended.")
			_update_objective()
		_:
			_show_dialogue("Rafiq the Mechanic", "I keep the neighbourhood vans running. Ask around if you're following a suspicious delivery.")

func interact_with_route_note() -> void:
	if stage == MissionStage.FIND_ROUTE_NOTE:
		stage = MissionStage.RETURN_TO_RAFIQ
		_save_progress()
		_show_dialogue("ARJUN", "A delivery route slip with the old port code and a handwritten detour through East Harbour. Rafiq should recognise the vehicle reference.")
		_update_objective()
	elif stage < MissionStage.FIND_ROUTE_NOTE:
		_show_message("Speak to Dr. Leela before searching for the route slip.")
	elif stage == MissionStage.RETURN_TO_RAFIQ:
		_show_message("You found the route slip. Take it to Rafiq at his garage.")
	else:
		_show_message("The delivery route slip has been recorded.")

func interact_with_old_town_courier() -> void:
	match stage:
		MissionStage.MEET_OLD_TOWN_COURIER:
			stage = MissionStage.FIND_SEALED_PARCEL
			_save_progress()
			_show_dialogue("Imran the Courier", "I was paid to leave a sealed parcel at the old ferry depot. The delivery code matches the route slip Rafiq found. I hid it behind the depot loading crates.")
			_update_objective()
		MissionStage.FIND_SEALED_PARCEL:
			_show_dialogue("Imran the Courier", "The sealed parcel is behind the loading crates at the old ferry depot. Please be careful — I was told not to open it.")
		_:
			_show_dialogue("Imran the Courier", "I only handle local deliveries. I don't want trouble with the harbour people.")

func interact_with_sealed_parcel() -> void:
	if stage == MissionStage.FIND_SEALED_PARCEL:
		stage = MissionStage.RETURN_TO_LEELA
		_save_progress()
		_show_dialogue("ARJUN", "The parcel contains a dock access tag and a receipt marked V.K. Dr. Leela should know what this means.")
		_update_objective()
	elif stage < MissionStage.FIND_SEALED_PARCEL:
		_show_message("Speak to the courier before searching the depot.")
	elif stage == MissionStage.RETURN_TO_LEELA:
		_show_message("You found the sealed parcel. Take its contents to Dr. Leela.")
	else:
		_show_message("The depot parcel has been recorded.")

func interact_with_gate_officer() -> void:
	match stage:
		MissionStage.MEET_GATE_OFFICER:
			stage = MissionStage.INSPECT_GATE_TERMINAL
			_save_progress()
			_show_dialogue("Officer Dev", "Gate 03 logged that tag last night. The terminal still has the scan record, but the access history is locked. Inspect the terminal and bring me the record reference.")
			_update_objective()
		MissionStage.INSPECT_GATE_TERMINAL:
			_show_dialogue("Officer Dev", "The gate terminal is beside the security booth. Check the scan history and bring me its record reference.")
		MissionStage.RETURN_TO_GATE_OFFICER:
			stage = MissionStage.MISSION_SEVEN_COMPLETE
			_save_progress()
			_show_dialogue("Officer Dev", "That scan was authorised using a supervisor override. The record identifies the approval desk, not the person. Someone inside port security is protecting this operation.")
			_update_objective()
		MissionStage.MISSION_SEVEN_COMPLETE:
			stage = MissionStage.MEET_APPROVAL_CLERK
			_save_progress()
			_show_dialogue("Officer Dev", "The scan is confirmed. Ask Kavya Nair at the Port Security Approval Desk to trace G03-SV-118.")
			_update_objective()
		MissionStage.MEET_APPROVAL_CLERK, MissionStage.INSPECT_APPROVAL_LEDGER:
			_show_dialogue("Officer Dev", "Kavya Nair handles the approval records. Ask her to trace G03-SV-118.")
		_:
			_show_dialogue("Officer Dev", "Gate 03 is restricted. Please keep clear unless you have authorisation.")

func interact_with_gate_terminal() -> void:
	if stage == MissionStage.INSPECT_GATE_TERMINAL:
		stage = MissionStage.RETURN_TO_GATE_OFFICER
		_save_progress()
		_show_dialogue("ARJUN", "The terminal shows a Gate 03 scan approved by a supervisor override. The record reference is G03-SV-118. Officer Dev should verify it.")
		_update_objective()
	elif stage < MissionStage.INSPECT_GATE_TERMINAL:
		_show_message("Speak with Officer Dev before using the restricted gate terminal.")
	elif stage == MissionStage.RETURN_TO_GATE_OFFICER:
		_show_message("You have the scan reference. Return to Officer Dev.")
	else:
		_show_message("The Gate 03 scan record has been logged.")

func interact_with_approval_clerk() -> void:
	match stage:
		MissionStage.MEET_APPROVAL_CLERK:
			stage = MissionStage.INSPECT_APPROVAL_LEDGER
			_save_progress()
			_show_dialogue("Kavya Nair", "G03-SV-118 was entered manually. Check the approval ledger on the back desk for the authorisation trace.")
			_update_objective()
		MissionStage.INSPECT_APPROVAL_LEDGER:
			_show_dialogue("Kavya Nair", "Look for G03-SV-118 in the approval ledger on the back desk.")
		MissionStage.RETURN_TO_APPROVAL_CLERK:
			stage = MissionStage.MISSION_EIGHT_COMPLETE
			_save_progress()
			_show_dialogue("Kavya Nair", "The audit trace routes the override through the senior security office. The approving initials are V.K. — the same initials on the old transfer order.")
			_update_objective()
		MissionStage.MISSION_EIGHT_COMPLETE:
			stage = MissionStage.MEET_SENIOR_ARCHIVIST
			_save_progress()
			_show_dialogue("Kavya Nair", "The initials V.K. belong to a senior security signatory. The personnel register is held in the Senior Security Office. Speak to Nisha Thomas in records.")
			_update_objective()
		MissionStage.MEET_SENIOR_ARCHIVIST, MissionStage.INSPECT_SECURITY_REGISTER:
			_show_dialogue("Kavya Nair", "Nisha Thomas in the Senior Security Office can verify who used the V.K. approval credentials.")
		_:
			_show_dialogue("Kavya Nair", "I manage port security approvals. Do you have a scan reference?")

func interact_with_approval_ledger() -> void:
	if stage == MissionStage.INSPECT_APPROVAL_LEDGER:
		stage = MissionStage.RETURN_TO_APPROVAL_CLERK
		_save_progress()
		_show_dialogue("ARJUN", "The audit trail for G03-SV-118 routes the override through the senior security office. The initials are V.K. I should take this to Kavya.")
		_update_objective()
	elif stage < MissionStage.INSPECT_APPROVAL_LEDGER:
		_show_message("Speak to Kavya Nair before accessing the restricted approval ledger.")
	elif stage == MissionStage.RETURN_TO_APPROVAL_CLERK:
		_show_message("You have the audit trace. Return it to Kavya Nair.")
	else:
		_show_message("The approval ledger trace has been recorded.")

func interact_with_senior_archivist() -> void:
	match stage:
		MissionStage.MEET_SENIOR_ARCHIVIST:
			stage = MissionStage.INSPECT_SECURITY_REGISTER
			_save_progress()
			_show_dialogue("Nisha Thomas", "I maintain the senior security personnel register. The V.K. credential was used after office hours. Check the secure register terminal for the assigned officer and access window.")
			_update_objective()
		MissionStage.INSPECT_SECURITY_REGISTER:
			_show_dialogue("Nisha Thomas", "The secure personnel register terminal is in the records room. Search the V.K. credential entry.")
		MissionStage.RETURN_TO_SENIOR_ARCHIVIST:
			stage = MissionStage.MISSION_NINE_COMPLETE
			_save_progress()
			_show_dialogue("Nisha Thomas", "The register confirms V.K. is Deputy Director Vikram Krishnan. His credential opened the restricted archive on the night of the transfer. This is no longer just a missing cargo case.")
			_update_objective()
		MissionStage.MISSION_NINE_COMPLETE:
			stage = MissionStage.MEET_ARCHIVE_CUSTODIAN
			_save_progress()
			_show_dialogue("Nisha Thomas", "The restricted archive has a separate paper trail. Speak to Joseph Mathew, the archive custodian, and verify the transfer manifest. He works in the old records block.")
			_update_objective()
		_:
			_show_dialogue("Nisha Thomas", "I maintain the senior security personnel register. What record are you looking for?")

func interact_with_security_register() -> void:
	if stage == MissionStage.INSPECT_SECURITY_REGISTER:
		stage = MissionStage.RETURN_TO_SENIOR_ARCHIVIST
		_save_progress()
		_show_dialogue("ARJUN", "The register identifies V.K. as Deputy Director Vikram Krishnan. His credential accessed the restricted archive on the night of the transfer. I need Nisha to verify this entry.")
		_update_objective()
	elif stage < MissionStage.INSPECT_SECURITY_REGISTER:
		_show_message("Speak with Nisha Thomas before accessing the secure personnel register.")
	elif stage == MissionStage.RETURN_TO_SENIOR_ARCHIVIST:
		_show_message("You have the personnel record. Return to Nisha Thomas.")
	else:
		_show_message("The V.K. personnel record has been logged.")

func interact_with_archive_custodian() -> void:
	match stage:
		MissionStage.MEET_ARCHIVE_CUSTODIAN:
			stage = MissionStage.INSPECT_TRANSFER_MANIFEST
			_save_progress()
			_show_dialogue("Joseph Mathew", "I maintain the restricted archive. The manifest for the night transfer was filed separately from the personnel register. Inspect the terminal inside; the dispatch destination is recorded there.")
			_update_objective()
		MissionStage.INSPECT_TRANSFER_MANIFEST:
			_show_dialogue("Joseph Mathew", "The transfer manifest terminal is inside the archive. Look for the entry dated the night of Gate 03 scan G03-SV-118.")
		MissionStage.RETURN_TO_ARCHIVE_CUSTODIAN:
			stage = MissionStage.MISSION_TEN_COMPLETE
			_save_progress()
			_show_dialogue("Joseph Mathew", "That manifest confirms the cargo was diverted to Secondary Harbour Storehouse 6 under dispatch code SH-06. The destination was deliberately omitted from the public register. Keep this copy safe.")
			_update_objective()
		MissionStage.MISSION_TEN_COMPLETE:
			stage = MissionStage.MEET_STOREHOUSE_KEEPER
			_save_progress()
			_show_dialogue("Joseph Mathew", "The record points to Secondary Harbour Storehouse 6. Its night supervisor kept a separate loading ledger. Find the storehouse keeper along the service road.")
			_update_objective()
		_:
			_show_dialogue("Joseph Mathew", "I look after the restricted archive records. What do you need to verify?")

func interact_with_storehouse_keeper() -> void:
	match stage:
		MissionStage.MEET_STOREHOUSE_KEEPER:
			stage = MissionStage.INSPECT_STOREHOUSE_LEDGER
			_save_progress()
			_show_dialogue("Storehouse Keeper", "The public register says those containers were empty. My night ledger says otherwise. The dispatch sheet was signed by Vikram Kurup. The original loading record is inside the warehouse.")
			_update_objective()
		MissionStage.INSPECT_STOREHOUSE_LEDGER:
			_show_dialogue("Storehouse Keeper", "The loading ledger is inside the SH-06 warehouse. Check the pages marked NIGHT SHIFT.")
		MissionStage.RETURN_TO_STOREHOUSE_KEEPER:
			stage = MissionStage.MISSION_ELEVEN_COMPLETE
			_save_progress()
			_show_dialogue("Storehouse Keeper", "That is my handwriting. Vikram ordered the manifest changed after your father's crew refused to move the unregistered cargo. Find him and ask for the original radio log.")
			_update_objective()
		_:
			_show_dialogue("Storehouse Keeper", "SH-06 was meant to be a temporary depot. I wish I had asked more questions that night.")

func interact_with_storehouse_ledger() -> void:
	if stage == MissionStage.INSPECT_STOREHOUSE_LEDGER:
		stage = MissionStage.RETURN_TO_STOREHOUSE_KEEPER
		_save_progress()
		_show_dialogue("ARJUN", "The SH-06 ledger records my father's boat, the sealed cargo and Vikram Kurup's override. The warehouse copy proves the public manifest was altered.")
		_update_objective()
	elif stage < MissionStage.INSPECT_STOREHOUSE_LEDGER:
		_show_message("Speak with the SH-06 storehouse keeper before opening the night loading ledger.")
	else:
		_show_message("The SH-06 loading ledger has already been recorded.")

func interact_with_vikram() -> void:
	match stage:
		MissionStage.MISSION_ELEVEN_COMPLETE:
			stage = MissionStage.FIND_FATHERS_RADIO_MESSAGE
			_save_progress()
			_show_dialogue("Vikram Kurup", "I signed the override. Your father refused to carry the sealed cargo and hid the radio log before he disappeared. I kept the recording. It is in the dispatch office.")
			_update_objective()
		MissionStage.FIND_FATHERS_RADIO_MESSAGE:
			_show_dialogue("Vikram Kurup", "The original radio log is in the dispatch office. It contains the last confirmed location of your father's crew.")
		MissionStage.RETURN_TO_VIKRAM:
			stage = MissionStage.MEET_COAST_GUARD
			_save_progress()
			_show_dialogue("Vikram Kurup", "The recording is genuine. I have signed a statement and handed over the dispatch records. The Harbour Rescue Officer can confirm where your father was taken.")
			_update_objective()
		_:
			_show_dialogue("Vikram Kurup", "I have no further statement without the original radio log.")

func interact_with_fathers_radio_message() -> void:
	if stage == MissionStage.FIND_FATHERS_RADIO_MESSAGE:
		stage = MissionStage.RETURN_TO_VIKRAM
		_save_progress()
		_show_dialogue("RADIO LOG", "Raghavan: 'Arjun, if this reaches you, the crew is safe. We refused the unregistered cargo and took the rescue launch to the Old Town coast-guard shelter. Tell your mother I am coming home.'")
		_update_objective()
	elif stage < MissionStage.FIND_FATHERS_RADIO_MESSAGE:
		_show_message("Vikram must authorise access to this dispatch recording.")
	else:
		_show_message("The original family radio recording has been recorded.")

func interact_with_coast_guard() -> void:
	if stage == MissionStage.MEET_COAST_GUARD:
		stage = MissionStage.REUNITE_WITH_FATHER
		_save_progress()
		_show_dialogue("Harbour Rescue Officer", "Your father and the crew were brought here after they abandoned the diverted cargo run. They are safe. Raghavan is waiting at the shelter beside the Old Town ferry square.")
		_update_objective()
	elif stage == MissionStage.REUNITE_WITH_FATHER:
		_show_dialogue("Harbour Rescue Officer", "Your father is at the shelter. Take your time; the whole crew has been waiting to see you.")

func interact_with_father() -> void:
	if stage == MissionStage.REUNITE_WITH_FATHER:
		stage = MissionStage.MISSION_TWELVE_COMPLETE
		_save_progress()
		var progression := get_tree().get_first_node_in_group("world_progression")
		if is_instance_valid(progression) and progression.has_method("set_world_flag"):
			progression.call("set_world_flag", "story_complete", true)
		if is_instance_valid(progression) and progression.has_method("record_city_event"):
			progression.call("record_city_event", "return_to_the_coast_story")
		_show_dialogue("Raghavan Menon", "Arjun, you found us. The sea kept us apart, but the truth brought you here. The cargo was never worth a life. Let the records speak now. We can finally go home.")
		_update_objective()
	elif stage == MissionStage.MISSION_TWELVE_COMPLETE:
		_show_dialogue("Raghavan Menon", "We have a second chance, son. Let's make this city a better place for everyone.")
	else:
		_show_dialogue("Raghavan Menon", "The coast has many stories. One day, I will tell you the whole voyage.")

func interact_with_transfer_manifest() -> void:
	if stage == MissionStage.INSPECT_TRANSFER_MANIFEST:
		stage = MissionStage.RETURN_TO_ARCHIVE_CUSTODIAN
		_save_progress()
		_show_dialogue("ARJUN", "The restricted manifest lists Secondary Harbour Storehouse 6 and dispatch code SH-06. The cargo was diverted, not lost. I need Joseph to authenticate this record.")
		_update_objective()
	elif stage < MissionStage.INSPECT_TRANSFER_MANIFEST:
		_show_message("Speak with Joseph Mathew before accessing the restricted transfer manifest.")
	elif stage == MissionStage.RETURN_TO_ARCHIVE_CUSTODIAN:
		_show_message("You have the transfer manifest. Return to Joseph Mathew.")
	else:
		_show_message("The restricted transfer manifest has been recorded.")

func load_progress() -> void:
	var config := SAVE_STORE.load_config(save_path)
	var saved_stage := int(config.get_value("story", "stage", MissionStage.MEET_MAYA))
	if saved_stage < MissionStage.MEET_MAYA or saved_stage > MAX_SUPPORTED_STAGE:
		push_warning("Story save stage was outside the supported range; restarting the current story from its first stage.")
		saved_stage = MissionStage.MEET_MAYA
	stage = saved_stage as MissionStage

func save_now() -> void:
	_save_progress()

func _save_progress() -> void:
	var config := SAVE_STORE.load_config(save_path)
	config.set_value("story", "stage", int(stage))
	SAVE_STORE.save_config(config, save_path)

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
			hud.set_objective("STORY 01 COMPLETE · THE MISSING ENTRY\nNew lead: find Ravi near the fish market.")
		MissionStage.TALK_TO_RAVI:
			hud.set_objective("STORY 02 · THE PAPER TRAIL\nSpeak with Ravi near the fish market to learn about the missing cargo manifest.")
		MissionStage.FIND_MANIFEST:
			hud.set_objective("STORY 02 · THE PAPER TRAIL\nSearch the fish market storehouse for the missing cargo manifest.")
		MissionStage.RETURN_TO_RAVI:
			hud.set_objective("STORY 02 · THE PAPER TRAIL\nTake the warehouse manifest back to Ravi.")
		MissionStage.STORY_COMPLETE:
			hud.set_objective("STORY 02 COMPLETE · THE PAPER TRAIL\nA mysterious company is linked to the cargo transfer.")
		MissionStage.MEET_CLERK:
			hud.set_objective("STORY 03 · THE OLD COMPANY LEDGER\nFind the harbour records clerk and ask about the archived company file.")
		MissionStage.FIND_LEDGER:
			hud.set_objective("STORY 03 · THE OLD COMPANY LEDGER\nSearch the records annex for Port Accounts — 09.")
		MissionStage.RETURN_TO_RAVI_WITH_LEDGER:
			hud.set_objective("STORY 03 · THE OLD COMPANY LEDGER\nTake the old company ledger back to Ravi at the fish market.")
		MissionStage.FINAL_STORY_COMPLETE:
			hud.set_objective("STORY 03 COMPLETE · THE OLD COMPANY LEDGER\nThe company survived under a different port code. Find out who changed the records.")
		MissionStage.MEET_INSPECTOR:
			hud.set_objective("STORY 04 · THE PRIVATE TRANSFER\nFind the port inspector near the container yard.")
		MissionStage.FIND_TRANSFER_ORDER:
			hud.set_objective("STORY 04 · THE PRIVATE TRANSFER\nSearch the container yard office for the transfer order.")
		MissionStage.RETURN_TO_INSPECTOR:
			hud.set_objective("STORY 04 · THE PRIVATE TRANSFER\nTake the transfer order to the port inspector.")
		MissionStage.MISSION_FOUR_COMPLETE:
			hud.set_objective("STORY 04 COMPLETE · THE PRIVATE TRANSFER\nThe initials V.K. point to someone with senior port access.")
		MissionStage.MEET_LEELA:
			hud.set_objective("STORY 05 · THE EAST HARBOUR ROUTE\nSpeak with Dr. Leela at the East Harbour Clinic.")
		MissionStage.FIND_ROUTE_NOTE:
			hud.set_objective("STORY 05 · THE EAST HARBOUR ROUTE\nFind the delivery route slip near the bus shelter.")
		MissionStage.RETURN_TO_RAFIQ:
			hud.set_objective("STORY 05 · THE EAST HARBOUR ROUTE\nTake the route slip to Rafiq at his garage.")
		MissionStage.MISSION_FIVE_COMPLETE:
			hud.set_objective("STORY 05 COMPLETE · THE EAST HARBOUR ROUTE\nA suspicious delivery route leads through the old town.")
		MissionStage.MEET_OLD_TOWN_COURIER:
			hud.set_objective("STORY 06 · THE OLD TOWN DELIVERY TRAIL\nFind Imran the courier near the old ferry depot.")
		MissionStage.FIND_SEALED_PARCEL:
			hud.set_objective("STORY 06 · THE OLD TOWN DELIVERY TRAIL\nSearch behind the depot loading crates for the sealed parcel.")
		MissionStage.RETURN_TO_LEELA:
			hud.set_objective("STORY 06 · THE OLD TOWN DELIVERY TRAIL\nTake the dock access tag and receipt to Dr. Leela.")
		MissionStage.MISSION_SIX_COMPLETE:
			hud.set_objective("STORY 06 COMPLETE · THE OLD TOWN DELIVERY TRAIL\nThe V.K. trail now reaches the restricted dock access system.")
		MissionStage.MEET_GATE_OFFICER:
			hud.set_objective("STORY 07 · GATE 03\nFind Officer Dev at the restricted dock entrance.")
		MissionStage.INSPECT_GATE_TERMINAL:
			hud.set_objective("STORY 07 · GATE 03\nInspect the Gate 03 security terminal.")
		MissionStage.RETURN_TO_GATE_OFFICER:
			hud.set_objective("STORY 07 · GATE 03\nTake the scan reference back to Officer Dev.")
		MissionStage.MISSION_SEVEN_COMPLETE:
			hud.set_objective("STORY 07 COMPLETE · GATE 03\nA supervisor override links the scan to the port security approval desk.")
		MissionStage.MEET_APPROVAL_CLERK:
			hud.set_objective("STORY 08 · PORT SECURITY APPROVAL DESK\nFind Kavya Nair and ask about G03-SV-118.")
		MissionStage.INSPECT_APPROVAL_LEDGER:
			hud.set_objective("STORY 08 · PORT SECURITY APPROVAL DESK\nEnter the office and inspect the approval ledger.")
		MissionStage.RETURN_TO_APPROVAL_CLERK:
			hud.set_objective("STORY 08 · PORT SECURITY APPROVAL DESK\nTake the audit trace back to Kavya Nair.")
		MissionStage.MISSION_EIGHT_COMPLETE:
			hud.set_objective("STORY 08 COMPLETE · PORT SECURITY APPROVAL DESK\nThe V.K. initials connect the override to the senior security office.")
		MissionStage.MEET_SENIOR_ARCHIVIST:
			hud.set_objective("STORY 09 · THE SENIOR SECURITY OFFICE\nFind Nisha Thomas in the records office.")
		MissionStage.INSPECT_SECURITY_REGISTER:
			hud.set_objective("STORY 09 · THE SENIOR SECURITY OFFICE\nInspect the secure personnel register terminal.")
		MissionStage.RETURN_TO_SENIOR_ARCHIVIST:
			hud.set_objective("STORY 09 · THE SENIOR SECURITY OFFICE\nTake the V.K. access record back to Nisha.")
		MissionStage.MISSION_NINE_COMPLETE, MissionStage.MEET_ARCHIVE_CUSTODIAN:
			hud.set_objective("STORY 10 · THE RESTRICTED ARCHIVE\nFind Joseph Mathew at the old records block.")
		MissionStage.INSPECT_TRANSFER_MANIFEST:
			hud.set_objective("STORY 10 · THE RESTRICTED ARCHIVE\nEnter the archive and inspect the night-transfer manifest.")
		MissionStage.RETURN_TO_ARCHIVE_CUSTODIAN:
			hud.set_objective("STORY 10 · THE RESTRICTED ARCHIVE\nTake the verified transfer manifest back to Joseph Mathew.")
		MissionStage.MISSION_TEN_COMPLETE:
			hud.set_objective("STORY 10 COMPLETE · THE RESTRICTED ARCHIVE\nReturn to Joseph Mathew to follow the SH-06 lead.")
		MissionStage.MEET_STOREHOUSE_KEEPER:
			hud.set_objective("STORY 11 · THE SH-06 NIGHT LEDGER\nFind the Secondary Harbour Storehouse 6 keeper.")
		MissionStage.INSPECT_STOREHOUSE_LEDGER:
			hud.set_objective("STORY 11 · THE SH-06 NIGHT LEDGER\nEnter the warehouse and inspect the original night loading ledger.")
		MissionStage.RETURN_TO_STOREHOUSE_KEEPER:
			hud.set_objective("STORY 11 · THE SH-06 NIGHT LEDGER\nTake the verified warehouse ledger back to the keeper.")
		MissionStage.MISSION_ELEVEN_COMPLETE:
			hud.set_objective("STORY 11 COMPLETE · THE SH-06 NIGHT LEDGER\nConfront Vikram Kurup and ask for the original radio log.")
		MissionStage.FIND_FATHERS_RADIO_MESSAGE:
			hud.set_objective("STORY 12 · THE LAST RADIO CALL\nSearch the dispatch office for your father's original radio recording.")
		MissionStage.RETURN_TO_VIKRAM:
			hud.set_objective("STORY 12 · THE LAST RADIO CALL\nTake the radio recording back to Vikram Kurup.")
		MissionStage.MEET_COAST_GUARD:
			hud.set_objective("STORY 12 · THE WAY HOME\nFind the Harbour Rescue Officer at the Old Town shelter.")
		MissionStage.REUNITE_WITH_FATHER:
			hud.set_objective("STORY 12 · THE WAY HOME\nMeet your father at the coast-guard shelter beside Old Town ferry square.")
		MissionStage.MISSION_TWELVE_COMPLETE:
			hud.set_objective("STORY COMPLETE · RETURN TO THE COAST\nThe cargo trail is exposed and Arjun's family is reunited. Explore the city and build your own future.")
