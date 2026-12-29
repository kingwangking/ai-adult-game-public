# R2R Character Comparison Harness

This is a small, opt-in evaluation harness for two **original fictional adults**. It does not attach a model to the shipped game, read or write Host state, save game state, or import the novel adaptation. Both characters answer the same four questions in a two-point timeline; each keeps a separate conversation history.

## Scope and evidence boundary

- Fixture: `../../tests/agents/fixtures/r2r_original_adult_npcs.json`.
- Harness: `character_eval.py`, Python standard library only.
- Automated tests: `../../tests/agents/test_r2r_character_eval.py`.
- Test HTTP server responses are transport-contract fakes. They are **not** model evaluation evidence.
- The client accepts only plain HTTP loopback URLs, disables inherited proxies, and rejects all redirects, including redirects to another loopback URL. A loopback URL only proves that the client talks to a local process; it does **not** prove that process uses local weights. Verify executable, model path, license and runtime provenance separately.
- Never point this harness at a cloud gateway, unless the owner explicitly authorizes that service and its cost. Do not put keys, raw model output or model weights in Git.
- Raw transcripts are optional and accepted only outside the repository. The printed report contains per-turn status, timing and response hashes, not generated dialogue.

The fixture's characters are 36 and 31 years old, with non-explicit dialogue only. Its town, event, names and evidence are original test material. The story facts, personal observations and timepoint availability are distinct; the prompt includes only public facts available by that time and the selected character's own available knowledge.

## GAME-C isolated consumer contract (proposal for GAME-I)

`ScopedNpcModelAdapter` is an importable, dialogue-only boundary for a caller that already owns the current game state. The caller passes a v1 context object containing `contract_version`, `world`, `story_timepoint` (`id` and ordered `sequence`), `current_character`, `visible_public_facts`, and `this_character_only_knowledge`. Each fact includes a `claim_id`, `summary`, `source`, `confidence`, and `available_at_sequence`; private knowledge also names its `owner_character_id`.

The adapter drops unrecognized context fields, removes future-dated facts and conversation turns, and rejects a private fact owned by a different NPC before sending a request. Rewinding also discards stored turns beyond that timepoint so they cannot reappear when the timeline advances again. Use an opaque per-conversation ID; history is process memory only, isolated by conversation, world and character, bounded to eight prompt messages and 32 stored exchanges per scope. At most 128 scopes are retained, with least-recently-used eviction. Valid attempts refresh an existing scope's LRU position even when transport fails; failed responses are never saved as exchanges, and a failed request for a new scope does not create a retained scope. `clear_history()` forgets one normalized world/NPC scope; `clear_session()` forgets every scope for a normalized conversation ID. No Host state is queried or written, and no transcript is persisted by the adapter.

`respond(context, player_text, conversation_id)` returns a small result envelope with `status`, `reason_code`, `transport_status`, `model_origin_status`, `output_kind`, `effect_scope`, `host_authority`, `text`, and `duration_ms`. A completed transport means only that a shape-valid text response arrived. `model_origin_status` remains `unverified_by_transport`; all generated text, including a character's suggestion, is read-only untrusted dialogue. It cannot establish a Host fact, perform an action, or direct a reward. Invalid scope/input returns the explicit fallback without a request; network or response failures return the fallback and are not added to memory.

This is a GAME-C proposal, not a shared game DTO or approval to connect a provider to Host. GAME-I owns any mapping from its read-only Host context and any in-game consumer wiring.

## Integration boundary with GAME-I

The current GAME-I player-facing consumer is `apps/rpg-godot/scripts/nps/frm_campaign_host_bridge.gd`. It calls `FRMScopedAgentAdapter.respond_with_local_fake()` with `FRMDeterministicFakeProvider`, so the current path is synchronous, deterministic and offline; the nearby player UI is in `apps/rpg-godot/scripts/ui/player_rpg_ui.gd`. The adapter already exposes an async-provider seam in `apps/rpg-godot/scripts/agents/frm_scoped_agent_adapter.gd`: `begin_request()` creates a bounded pending request, `receive_provider_result()` validates a completion, `expire_request()` / `expire_due_requests()` enforce deadlines, and `set_player_opt_in(false)` cancels pending work. A future async provider would own its timer and call these APIs; live inference is not implemented by the current consumer.

The contracts are not directly interchangeable. GAME-C requires an adult NPC with numeric `age_years >= 18` and returns plain read-only dialogue. GAME-I's `FRMMoDafuObservation.project()` preserves chapter-bounded claim IDs and age provenance, including Mo's CH0005 “over sixty, exact age unstated” claim, his CH0030 self-report of 37, and Han's child context (age 14 at CH0030); its output contract also supports presentation-only proposals that require Host validation. Do not infer an adult age, discard the player-age/content constraints, or widen either claim set to force a mapping. The Python harness remains a development-time comparison tool; it must not become a Godot runtime dependency.

## Run contract tests

Use an installed Python 3 interpreter; no package installation is needed:

```powershell
& 'C:\Users\LOCAL_USER\miniconda3\python.exe' -B -m unittest apps.rpg-godot.tests.agents.test_r2r_character_eval -v
```

The test suite exercises fixture validation, scoped context normalization, private/future-knowledge filtering, NPC/session history isolation and cleanup, timeline rewind, per-scope exchange bounds and cross-session LRU eviction, loopback restrictions, typed result status and failure fallback. A fake HTTP server is used only to verify request/response behavior; it does not run a model.

## Run against a separately verified local model server

First start a local model server using the user's already installed and authorized runtime and verify its model provenance. Then set the server URL and model ID in the process environment. An optional local API key may be provided as `R2R_INFERENCE_API_KEY`; the harness never prints it. Do not set these to a hosted relay or the historical `DeepSeekLocalService` gateway and call it local inference.

```powershell
$env:R2R_INFERENCE_BASE_URL = 'http://127.0.0.1:1234/v1'
$env:R2R_INFERENCE_MODEL = '<verified-local-model-id>'
& 'C:\Users\LOCAL_USER\miniconda3\python.exe' apps/rpg-godot/tools/r2r/character_eval.py `
  --transcript-dir 'D:\Dev\Repos\_verification\r2r-character-transcripts'
```

The command runs eight model turns: four questions for each NPC, including an identical opening question, source follow-up, later-timepoint knowledge question and rumor challenge. It returns exit code `0` if at least one inference succeeded, `3` if all turns used the explicit offline fallback, and `2` for invalid fixture/configuration. Record actual model/runtime provenance and inspect the local transcripts before making any quality claim. A successful HTTP response alone does not establish character quality, world accuracy or product READY.

## Observed results

The initial transport-contract baseline recorded **8/8 tests** at source baseline `d3088b8ac361295d26b6275356283dea275ff7e7` on Python 3.13.5. These tests use an ephemeral fake HTTP server and are not model inference evidence.

After transport hardening, the Python standard-library suite passed **12/12 tests**. The added local fake-server cases cover redirect rejection, ignored environment proxies, malformed response shapes, offline fallback and interrupt propagation. They do not call a real inference endpoint or establish model quality.

Real model inference and response-quality review remain **NOT_RUN**. `QwenLocalService` is unverified, and the `DeepSeekLocalService` gateway is not authorized for this task. No inference endpoint was invoked. Verify an already installed, authorized runtime and its model provenance before any future model run.
