# C01 / M2 — AI-Assisted Asset Production Feasibility (Research-Only)

Status: first-pass process hypothesis, **NOT tested generation or cost measurement**. Date 2026-10-08.

## Goal

Produce a **cohesive playable visual experience** quickly from small reusable assets, allowing future upgrades without recreating the whole game. AI coding is implementation help; multimodal generation is *production input*, not a reason to put a generative model in the player's game loop.

## Proposed sample pipeline (evaluate, not install)

1. **Art direction / character contract:** brief with adult ages, visual identity, clothing palette, silhouette, 2–3 expressions, environment composition, camera and image ratio. Freeze a human-approved master reference for every recurring character.
2. **Source/provenance:** for each generated candidate, record provider/model version, commercial-use policy checked as-of date, prompt/seed/workflow where possible, time and editing effort. Reject rights/likeness/voice-impersonation concerns and cross-scene inconsistent identity.
3. **Still images first:** backgrounds/scene variants, portraits, expressions, props and UI; select/edit/layer in an ordinary graphics tool; keep high-resolution masters separate from game-ready exported formats.
4. **Motion from existing art:** prioritize camera pans, fades, sprite layers, limited skeletal/cutout motion, expression/lighting variations and particle/audio timing. Compare with short dedicated video clips only for climactic transitions; high-quality fully generated multi-scene animation is a separate expensive hypothesis.
5. **Audio:** one licensed/test background loop and subtle ambience/effects; voices only after narrative scope/voice rights and language decisions. Use distinct speaker consent and provider rules for synthetic voice.
6. **Integration:** one repeatable import manifest, source provenance, image/audio bounds and content update procedure after engine chosen. Keep placeholders valid until a visual test demonstrates improvement.

## Mature tools as candidates (do not infer paid rights)

- [ComfyUI](https://github.com/comfy-org/ComfyUI): node/workflow-oriented generation pipeline suitable for reproducible image, audio, video and text experiments. GUI's open source status does **not** grant use rights for every downloaded model or output in every context.
- [Krita](https://krita.org/en/about/license/): painting/image editing, allows commercial creation; check any extension/model separately.
- [Godot Animation](https://docs.godotengine.org/en/stable/tutorials/animation/): cutout/skeletal animation, tween/particles etc. Candidate if native-engine 2D is chosen.
- [Ren'Py ATL](https://www.renpy.org/doc/html/transforms.html): transformations/animated sprites for image-first storytelling if the experience is VN/life sim.
- [Live2D Cubism](https://www.live2d.com/en/cubism/about/): potentially polished 2D characters from layered images; [publication SDK licensing](https://www.live2d.com/en/sdk/license/) and editor tiers must be checked if selected.

## Feasibility experiment once content style & provider are approved

Use **one** fixed adult character design and **one** fixed venue/background; produce:
- character neutral portrait + two distinct emotional expressions;
- the same person in the same outfit at a second angle or lighting variant;
- background day and night variants;
- one small interactive/scene transition using layered art, not entire movie;
- a placeholder music/ambience/sound cue sample with source and rights;
- record time per asset, manual correction, license/provenance completeness, visual match and in-game perceptual benefit.

**Pass only if:** output consistency and presentation are useful without high manual cleanup; all selected assets licensed for proposed commercial/public use; actually imported into the engine when engine exists; no residual secret data. **Unknown:** absolute time, GPU memory, models, paid provider cost, visual quality threshold and rights; none can be stamped PASS today.

## Scope / risk boundaries

Never generate explicit final adult scenes until target provider rights/policies and owner content scope are accepted. Generated content may be draft or rejected; asset ownership/provenance is a real project constraint. Paid tools and API calls need explicit budget consent. Adult content can be authored and pre-generated as a product choice; runtime live-generation is a separate platform gate, particularly for Steam.

The product is not required to use ComfyUI, Krita, Ren'Py, Godot or Live2D. A pipeline test is meaningful only after prototype/player-value needs define the style and format.
