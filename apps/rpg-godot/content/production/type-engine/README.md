# Internal type-engine consumers

These are technical consumers of existing assets, not new approved story content. `b1.tres` is a reciprocal map batch with two independent layout/presentation Scenes; `b2.tres` is a two-breath practice station, sharing the original three-breath session module; `b3.tres` references the two existing approved event editions with local composition Scenes.

Use the Content Production editor dock to select a batch, validate, inspect a dependency diagnostic, open its Resource in the Inspector, and preview an entry with an isolated Save profile. The dock invokes the same `tools/content/Invoke-ContentAuthor.ps1` as CLI. Close the native preview window when finished; the bounded helper also expires after 120 seconds. Existing Dialogue Manager remains the dialogue editor.

## Reproduction

1. Run the existing Opening regression suite to create an imported, isolated project.
2. In that project, run `Invoke-ContentAuthor.ps1` with `action=validate-batch` and `source=res://content/production/type-engine/b1.tres`. Use a new evidence directory.
3. Edit or clone native Resources and Scenes. Map profiles select `presentation_scene`; old profiles without it retain the legacy renderer. Finite collisions, interactions, routes and arrivals remain in the profile.
4. Stage scores select `composition_scene`, with role/camera/animation bindings local to that Scene. A `text_id` resolves through Godot translations and optional source-hash-bound local translation/voice records. Changed source invalidates stale local voice/translation; missing locale falls back to the source and silence.
5. Compare an old batch's recorded `frozen_snapshot` to a current batch through `action=compare-batch source=... target=...`. Without a frozen snapshot, comparison reads both batches' current roots and cannot claim historical provenance.
6. Explicit path/arrival migration uses `ContentProductionCompatibility.migrate_copy`: only a fresh `user://content-upgrades/` output is allowed. It preserves the source and Host receipts. Unknown map mappings are refused. Existing Continue also refuses missing/unloadable Scene paths.

The preview station emits an intent and requires a consumer-supplied read model; it does not manufacture Host prerequisites or settle story outcomes. New mainline event approval still belongs to the project's existing Host/route workflow.

Production acceptance records and remaining gaps are in `docs/execution/game-i-type-production-engine/Documentation.md` (repository root). This directory alone is not acceptance evidence.
