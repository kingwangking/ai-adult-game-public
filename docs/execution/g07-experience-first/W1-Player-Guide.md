# 《霁雨渡·无字的信》 — 操作说明

This is a temporary original sample chapter built on the existing Godot 2D RPG map. Lin Tinglan is 27. This slice uses existing placeholder RPG sprites and NPS media stages; it does not claim final AGI-produced art, music, voice or commercial-ready asset rights.

## Start and play

1. Launch the Godot project and choose **New game** on the title screen. Use **Continue** after saving and returning to the title.
2. Use the **direction keys** to move. The blue introductory enemy starts immediately to the right of the player. The top-left HUD shows its **3/3** health in the objective; player health is on the following status line.
3. Face right toward the nearby enemy and tap **A** about every 0.7 seconds. Three successful melee hits defeat this stationary introductory encounter. Defeat it before the story trigger accepts the chapter interaction.
4. Go to the green placeholder NPC just above/left of the starting player, marked by the gold **林听澜 · E 交谈** label below her, and press **E**. The W1 chapter disables the inherited demo-map exits so walking west cannot discard the chapter route.
5. Inspect the seal on the letter, advance through the sound, comic and motion stages, then choose a personal response. The stages pause the world. If a required clue is missing, the Host keeps the event pending and shows recovery controls.
6. After the Host commit, control returns to the same map. The HUD shows **+25 experience**, **旧钟朱印 ×1**, completed quest state and Lin Tinglan's personal response. Reopening a completed scene permits read-only replay and cannot grant the reward again.

## Save and resume

- Choose **保存进度** to write the native RPG save and keep exploring.
- Choose **保存并回标题**, then **Continue**, to reopen the saved chapter through the normal menu.

The current custom W1 keybinds are directional arrows, **A** for attack and **E** for interaction. The inherited demo also retains its other original actions.
