# TITLE02 B dusk backdrop — internal trial provenance

Status: `ART_PROVISIONAL / INTERNAL_DEBUG_TRIAL`. This copy is for private project testing only. It is not a final art selection, runtime approval, or public distribution license.

## Candidate copy

- File: `title02_b_dusk_640x360_v01.png`
- Dimensions / encoding: 640 × 360, RGB PNG, 373,332 bytes
- SHA-256: `18ce85d5693ecbb53239882927936f3aa4beec8fb18dcaa33ada1230e1a12c97`
- Source batch: `UI-TITLE-BACKDROP-DOT01`
- Derived-output library ID: `PRIVATE_LIBRARY_ID`
- Original library file ID: `PRIVATE_LIBRARY_ID`
- Original source SHA-256: `f69544a62a85df537b8c4520d11ee293f6f8d4758451cbdde1d3e38807381ad9`
- Source lineage: PR #109 source commit `339cb6eef982bc6f9a67e9e253a5f991e874c346`; handoff blob `a7da9f95232b414d1210393394a1d1923ad7efaa`.

The checked-in PNG is an exact copy of the derived 640 × 360 candidate. The recorded derivation uses center aspect-fill from the 2688 × 1536 RGB source, crop `[0, 12, 2688, 1524]`, LANCZOS resampling, and no color transform, repaint, or lettering. The immutable original remains in the source library.

## Intended consumer and limits

`res://scenes/menus/start_screen.tscn` may load this candidate only in a Godot debug build when either `OPENING_ART_TRIAL=1` or the existing independent `FRM_UI_INK_ART_TRIAL=1` opt-in is set. The title continues to use its native menu, Save/Continue status, confirmation, settings, and input controls. A missing or hash-mismatched image falls back to the existing procedural village backdrop.

The image has a quiet rural dusk setting without people, weapons, cultivation imagery, or chapter-specific events. It can be evaluated as an opening-title mood backdrop; it does not assert that the depicted house or stream is a canonical location. A favorable private preview does not grant final aesthetic approval or release rights. The debug-only gate must remain in place unless the rights holder and Owner separately approve a broader use.
