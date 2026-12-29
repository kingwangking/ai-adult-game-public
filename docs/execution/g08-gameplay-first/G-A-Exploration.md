# G-A Exploration Package

## Player-facing design

Each existing FRM map through CH0099 gets a map-local traversal layer with two connected routes between the map's arrival and onward edges. Short approach trails lead from those routes to the existing Host targets and two environmental survey points. Players can choose a longer scenic line, follow a direct trail, and use the landmarks and caution markers to read the space. Small drawn stones have matching static collision shapes. Caution markers communicate slippery, steep, or thorny terrain; they do not add damage or change authored outcomes.

Routes, widths, obstacle dimensions, marker positions, and their neutral descriptive copy are `GAMEPLAY_ADAPTATION`. The package introduces no new chapter beats, NPC actions, inventory/XP rewards, campaign flags, or Canon outcomes.

## Ownership and integration seam

`FRMExplorationMap` is a standalone child scene. It reads the parent `map_id` and `targets`, appends discovery targets through the existing local target format, and refreshes `FRMMapArt` landmarks. It does not edit a save or campaign resource. Host integration owns the durable fact and connects the typed `discovery_requested(map_id, discovery_id)` signal.

On map entry, the Host should call `set_discovered_ids(discovery_ids: Array)` with facts already accepted for this map. On a request, the Host validates and persists its own fact, then calls `resolve_discovery_request(map_id, discovery_id, accepted)`; acceptance marks the marker locally, while rejection clears the pending request so the player can try again. This lets a returned scene redraw known discoveries without making the map component an authority.

Attach `res://scenes/levels/frm_exploration_map.tscn` under each compatible `FRMWorldLevel` (or once in a shared FRM base owned by the Integrator). No global router, save schema, campaign state, or NPS source needs to change.

## Verification

`tests/frm/world/frm_exploration_runner.tscn` checks all ten existing FRM map IDs and their currently authored content at or before CH0099, including connected alternate routes, reachable existing and survey targets, distinct interaction prompts, obstacle shape/geometry correspondence, request/Host-resolution behavior, and a real Valley → Peak → Valley return with a test Host adapter restoring a map-local discovery fact. It uses no source beyond CH0099.
