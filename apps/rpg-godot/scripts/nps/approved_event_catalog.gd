class_name NPSApprovedEventCatalog
extends RefCounted
## Author-owned event definitions. No Stage or Agent can supply a reward plan.
## Reviewed story-only identities are data; effect execution remains in Host.
static var _story_flags: Dictionary = _load_story_flags()

static func _load_story_flags() -> Dictionary:
    # Keep a detached, read-only Host snapshot. Mutating a loaded presentation
    # or the cached Resource later must never rewrite active outcome authority.
    var source = load("res://resources/story/approved_story_events.tres")
    var snapshot: Dictionary = {}
    if source != null and source.has_method("validation_error") and source.validation_error().is_empty():
        snapshot = source.story_flags.duplicate(true)
    snapshot.make_read_only()
    return snapshot
const MIST_FERRY := "mist_ferry_entrance"
const FRM_DEPARTURE := "frm_event_departure_from_home"
const FRM_ADMISSION := "frm_event_qixuan_admission_trial"
const FRM_FORMULA_ASSESSMENT := "frm_event_formula_assessment"
const FRM_FIRST_LAYER_RECOVERY := "frm_event_first_layer_recovery"
const FRM_BOTTLE_SEALED := "frm_event_mysterious_bottle_sealed"
const FRM_BOTTLE_GREEN_LIQUID := "frm_event_mysterious_bottle_green_liquid"
const FRM_LI_STREAM_AID := "frm_event_li_stream_aid"
const FRM_MO_TRANSFER_AFTERMATH := "frm_event_mo_transfer_aftermath"
const FRM_LI_CHANG_TREATMENT := "frm_event_li_chang_treatment"
const FRM_WIND_ART_TRAINING := "frm_event_wind_art_training"
const FRM_CAIXIA_RAID := "frm_event_caixia_raid"
const FRM_RETURN_HOME := "frm_event_frm_return_home"
const CANON_SCOPE := "authored_story"
const CANON_VERSION := 1
const DEBUG_SCOPE := "debug_fixture"
# Explicitly authorized un-rewarded native test identities. No unknown generic
# event can silently create a Canon/Quest outcome in a production build.
const DEBUG_ONLY_EVENT_IDS := [
    "nps_debug_preview", "test_nps_legacy_e2e", "event-c1",
    "event-c2", "c1-story", "story"
]

static func allows_unrewarded(event_id: String) -> bool:
    return OS.is_debug_build() and event_id in DEBUG_ONLY_EVENT_IDS


static func get_definition(event_id: String) -> Dictionary:
    var story_flag: String = _story_flags.get(event_id, "")
    if not story_flag.is_empty():
        return _story_flag_definition(event_id, story_flag)
    if event_id != MIST_FERRY:
        return {}
    return {
        "event_id": MIST_FERRY,
        "contract_scope": CANON_SCOPE,
        "contract_version": CANON_VERSION,
        "skip_policy": "skip_and_resolve",
        "allowed_effects": {"inspect_seal": "inspect", "personal_reply": "personal_response"},
        "mandatory": ["inspect_seal", "personal_reply"],
        "business_plan": {
            "player_id": 1,
            "quest_id": "mist_ferry_intro",
            "experience": 25,
            "item_path": "res://items/quest/old_seal.tres",
            "item_quantity": 1,
            "npc_id": "lin_tinglan",
            "response_checkpoint": "personal_reply"
        }
    }

## A story-only event commits one author-approved chapter flag atomically with
## its NPS receipt. It does not grant player items, XP or private NPC state.
static func _story_flag_definition(event_id: String, flag_id: String) -> Dictionary:
    return {
        "event_id": event_id,
        "contract_scope": CANON_SCOPE,
        "contract_version": CANON_VERSION,
        "skip_policy": "skip_and_resolve",
        "allowed_effects": {},
        "mandatory": [],
        "outcome_type": "story_flag",
        "business_plan": {"story_flag": flag_id}
    }

static func is_author_approved(event_id: String, plan: Dictionary) -> bool:
    var definition := get_definition(event_id)
    return not definition.is_empty() and definition.get("business_plan") == plan

## Critical: even a correctly named event may not omit its mandatory plan.
static func check_activation_contract(activation: Dictionary) -> String:
    var shape_error := activation_shape_error(activation)
    if not shape_error.is_empty():
        return shape_error
    var event_id: String = str(activation.get("event_id", ""))
    var definition: Dictionary = get_definition(event_id)
    if not definition.is_empty():
        if activation.get("contract_scope") != CANON_SCOPE or activation.get("contract_version") != CANON_VERSION:
            return "author_contract_migration_required"
        for key in ["event_id", "allowed_effects", "mandatory", "skip_policy", "business_plan"]:
            if not activation.has(key) or activation[key] != definition[key]:
                return "author_contract_migration_required"
        # A previously saved "success" without the actual author effects is not
        # valid just because the old ledger used to accept empty business_plan.
        if activation.get("status") == "committed":
            var receipt: Dictionary = activation.get("outcome", {})
            if not receipt.has("business_effects") or receipt.get("status") != "committed":
                return "author_committed_effects_missing"
        return ""
    if not allows_unrewarded(event_id):
        return "unknown_event"
    if activation.get("contract_scope") != DEBUG_SCOPE or activation.get("contract_version") != 0:
        return "debug_contract_migration_required"
    if not (activation.get("business_plan", {}) as Dictionary).is_empty():
        return "unapproved_reward"
    return ""

## Validate persisted containers before any typed assignment or Dictionary call.
## Missing historical fields still follow the existing migration checks above.
static func activation_shape_error(activation: Dictionary) -> String:
    for key in ["allowed_effects", "business_plan", "checkpoints", "outcome"]:
        if activation.has(key) and not activation[key] is Dictionary:
            return "activation_invalid"
    if activation.has("mandatory") and not activation["mandatory"] is Array:
        return "activation_invalid"
    for key in ["version", "contract_version"]:
        if activation.has(key) and not activation[key] is int:
            return "activation_invalid"
    var checkpoints: Dictionary = activation.get("checkpoints", {})
    for value: Variant in checkpoints.values():
        if not value is Dictionary:
            return "activation_invalid"
    var outcome: Dictionary = activation.get("outcome", {})
    if outcome.has("business_effects") and not outcome["business_effects"] is Dictionary:
        return "activation_invalid"
    return ""
