# G08 Formula Practice Trial

`res://scenes/g08/g08_formula_practice_trial.tscn` is a local keyboard-and-mouse rhythm exercise for one Valley formula practice interaction. It carries no campaign state and does not write Save, Canon, XP, items, attributes, or skills.

## GAME-I hook

Use the existing `FRMWorldLevel._practice_formula()` action as the entry point and mount one instance of the trial scene under the Valley UI.

1. Connect `session_completed` once before opening the exercise.
2. In `_practice_formula()`, keep the current Host instruction/exam gates. If the exercise is already active, do not start another one. Otherwise call `begin(campaign.formula_sessions)` and return whether it opened.
3. The player chooses rhythm `steady` or `alternating`, then taps Space for each beat. The four Host sessions progressively require 3, 4, 5, and 6 beats. Choice copy exposes each rhythm's timing tolerance. A miss emits `session_failed`; `R` retries and `1`/`2` switches rhythm. Escape cancels. Neither outcome requests Host progress.
4. On `session_completed(session_index, rhythm_id, timing_offsets_seconds)`, revalidate the formula instruction gate and that `campaign.formula_sessions == session_index`. Call the existing `campaign.add_formula_session()` exactly once. Then call `resolve_host_result(session_index, accepted, campaign.formula_sessions)`, where `accepted` is true only if the Host accepted the increment and the returned count is exactly `session_index + 1`. Keep the existing Host feedback/HUD refresh in this callback.
5. `resolve_host_result()` presents Host-confirmed progress and waits for Enter before returning to the Valley. A rejected or stale Host result leaves the exercise retryable and does not claim the session was recorded.

The trial deliberately does not name or explain the formula, and rhythm choice only changes the local exercise. `session_completed` means that the player completed the input sequence; only the Host callback can turn it into a campaign session.

## Optional precision challenge

Each successfully timed pulse is marked gold when its absolute timing offset is at most 0.06 seconds; valid but less precise pulses remain green. The exercise reports the current attempt's gold pulse count after success or failure and again after Host confirmation. This is an optional practice-quality signal only: it does not change the rhythm's accepted tolerance, Host session acceptance, campaign state, or Save.
