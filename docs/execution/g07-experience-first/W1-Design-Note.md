# G07-W1 tiny implementation note — 2026-10-18

## Player experience decision

Use the existing `playground_02` level as the chapter's map and wrap it in a small inherited scene. The player enters through the existing title menu, fights the existing patrol enemy with the existing player attack, then reaches an in-world interaction area beside the existing NPC. That interaction starts the author-approved NPS stages and returns control to the same level after the existing Host transaction.

## Boundaries

- Keep the original `PlayerEntity`, `Enemy1`, `GameCamera2D`, `NPSConductor`, `DataManager` and `SaveFileManager` authoritative.
- Add only a chapter flow script, an `Area2D` trigger, and a light HUD for the objective, combat health, experience, quest/item feedback and save/return actions.
- Do not add a save format, combat system, quest service, media framework, model provider or new runtime dependency.
- Treat the chapter and its character as temporary original sample content. Lin Tinglan is explicitly 27; no commercial novel, real-person likeness or voice is used.

## Acceptance limits

Automated native Godot checks cover the Host contract, event flow, rewards, menu path configuration and save/reload. A successful automated run does not establish a Windows human playthrough or Owner experience verdict. The latter remains pending in this W1 candidate.
