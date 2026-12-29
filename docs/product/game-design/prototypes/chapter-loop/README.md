# Chapter-loop interaction prototype

Status: **PROTO_NON_CANON / DESIGN VALIDATION ONLY**. This is a browser interaction prototype for the complete product restart, not the Godot game, a source-adapted chapter, or action-combat acceptance.

Open `index.html` in a browser, or serve this directory with an existing local static server. Save data is browser-origin-specific; changing host/port/browser does not transfer a slot. The prototype never accesses the game's save directory. Use buttons or arrow keys between nodes, Enter for the focused action, and Escape for the menu.

## Observed scope — 2026-10-29

The in-app browser exercised opening → unmet advancement explanation → unprepared challenge failure → investigation/conversation/practice → prepared success → voluntary chapter closure → Save → close tab → fresh tab Continue → read-only replay. Recovered visible values were health 2/3, practice 1/2, reward 1, both investigation and conversation flags, closed chapter. The simulated corrupt slot recovered from its backup. A subsequent normal save reported revision 3 and one reward receipt.

- `evidence/01-continue-field.png`: fresh-tab Continue, before the closed-goal copy adjustment.
- `evidence/02-recovered-field.png`: damaged-slot recovery; original retained.
- `evidence/03-closed-goal-recovery-save.png`: revised closed-state instructions and successful save after recovery.
- `node save-regression.cjs`: passed malformed/future slot retention, archive failure preventing overwrite, backup revision preservation, and replay save refusal.
- `node --check app.js`: passed.

The storage review found that invalid slots could previously be overwritten. The fix archives the raw original before writing a new slot, and aborts if that archive cannot be written. Escape handling was also moved before the focused-control filter; it was exercised from a focused menu button.

**Limits:** Closing a tab is not exiting a Windows game process. This is not a blind human usability study, a timed pacing acceptance, a Godot save migration check, or a combat-feel test. Narrative and visual placeholders are explicitly non-canonical. No image candidate has been applied to this prototype or the runtime. Original-record byte preservation is covered by the targeted storage test; browser observations alone do not prove storage internals.

## Next consumer

Use the observed interaction problems and the source-audited opening module's beat cards to specify actual Godot scenes. Do not copy this prototype's independent state object into the game: existing Host remains the canonical writer. Mature Save/NPS/scene components must be checked against those beat cards before reuse.
