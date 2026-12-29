class_name NPSGameplaySettlement
extends RefCounted
## Pure staged changes to ORIGINAL SaveFileManager models, no separate Save store.
## The caller atomically persists staged activation, player and world via SAME save.
## Neither Stage/Conductor nor AI-proposed text is an approved award source.

static func stage(owner: SaveFileManager, activation_id: String, activation: Dictionary) -> Dictionary:
    var plan: Dictionary = activation.get("business_plan", {})
    if plan.is_empty():
        return {"ok": true, "players": owner.player_data, "world": owner.game_data, "applied": false}
    if not NPSApprovedEventCatalog.is_author_approved(str(activation.get("event_id", "")), plan):
        return {"ok": false, "code": "unapproved_reward"}
    var definition: Dictionary = NPSApprovedEventCatalog.get_definition(str(activation.get("event_id", "")))
    if definition.get("outcome_type", "") == "story_flag":
        return _stage_story_flag(owner, activation_id, definition, plan)
    var player_id: int = int(plan.get("player_id", 0))
    var old_player: DataPlayer = owner.player_data.get(player_id)
    if old_player == null:
        return {"ok": false, "code": "player_data_missing"}
    var quest_id: String = str(plan.get("quest_id", ""))
    var npc_id: String = str(plan.get("npc_id", ""))
    var checkpoint_id: String = str(plan.get("response_checkpoint", ""))
    var amount: int = int(plan.get("experience", 0))
    var quantity: int = int(plan.get("item_quantity", 0))
    if quest_id.is_empty() or npc_id.is_empty() or amount <= 0 or amount > 100000 or quantity <= 0 or quantity > 100:
        return {"ok": false, "code": "invalid_author_plan"}
    var checkpoint: Dictionary = (activation.get("checkpoints", {}) as Dictionary).get(checkpoint_id, {})
    if checkpoint.get("status") != "applied" or checkpoint.get("effect_type") != "personal_response":
        return {"ok": false, "code": "personal_response_required"}
    var response: String = str(checkpoint.get("value", ""))
    if response not in ["ask", "keep", "silent"]:
        return {"ok": false, "code": "response_not_allowed"}
    var old_world: DataGame = owner.game_data
    var new_world: DataGame = old_world.duplicate(true) as DataGame if old_world != null else DataGame.new()
    if new_world.quest_state.has(quest_id):
        return {"ok": false, "code": "quest_already_completed"}
    var new_player: DataPlayer = old_player.duplicate(true) as DataPlayer
    if new_player.experience < 0 or new_player.experience > 1000000000:
        return {"ok": false, "code": "invalid_current_experience"}
    var loaded: Resource = load(str(plan.get("item_path", "")))
    if not loaded is DataItem:
        return {"ok": false, "code": "invalid_author_item"}
    var item: DataItem = loaded as DataItem
    new_player.experience += amount
    var contents: Array[ContentItem] = new_player.inventory.duplicate(true)
    var found: bool = false
    for entry: ContentItem in contents:
        if entry.item != null and entry.item.resource_path == item.resource_path:
            entry.quantity += quantity
            found = true
            break
    if not found:
        var new_content := ContentItem.new()
        new_content.item = item
        new_content.quantity = quantity
        contents.append(new_content)
    new_player.inventory = contents
    new_world.quest_state[quest_id] = {"status": "completed", "activation_id": activation_id}
    new_world.npc_personal_state[npc_id] = {"last_response": response, "activation_id": activation_id}
    var staged_players: Dictionary[int, DataPlayer] = owner.player_data.duplicate(true)
    staged_players[player_id] = new_player
    return {"ok": true, "players": staged_players, "world": new_world, "applied": true,
        "effects": {"quest_id": quest_id, "experience": amount, "item_id": item.resource_path,
        "item_quantity": quantity, "npc_id": npc_id, "personal_response": response}}

static func _stage_story_flag(owner: SaveFileManager, activation_id: String,
        definition: Dictionary, plan: Dictionary) -> Dictionary:
    var allowed_effects: Dictionary = definition.get("allowed_effects", {})
    var mandatory: Array = definition.get("mandatory", [])
    if not allowed_effects.is_empty() or not mandatory.is_empty():
        return {"ok": false, "code": "story_flag_contract_invalid"}
    var flag_id := str(plan.get("story_flag", ""))
    if flag_id.is_empty():
        return {"ok": false, "code": "story_flag_missing"}
    var old_world: DataGame = owner.game_data
    var new_world: DataGame = old_world.duplicate(true) as DataGame if old_world != null else DataGame.new()
    if new_world.quest_state.has(flag_id):
        return {"ok": false, "code": "story_flag_already_set"}
    new_world.quest_state[flag_id] = {"status": "completed", "activation_id": activation_id}
    return {"ok": true, "players": owner.player_data, "world": new_world,
        "applied": true, "effects": {"story_flag": flag_id, "status": "completed"}}
