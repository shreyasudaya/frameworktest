# Habitat Explorer

A Godot 4 third-person exploration and combat prototype in an original Africa-inspired landscape, loosely inspired by 200,000-250,000 years ago. The composite map is not a historical reconstruction.

## Status
Playable prototype, not a finished or AAA-ready game. Traversal, three habitats, observation, placeholder wildlife, spirits, defensive predators, spear attacks and comic-style rendering exist. Art, animation, AI, balance, performance, content and production systems remain early. No reliable percentage is possible without a defined scope.

The player uses a skinned Quaternius mannequin with procedural attire and hair, not a finished custom teen. Sword animation substitutes for spear motion. Fauna and trees remain primitive; imported animal models are not integrated. The recent hair change is not visually verified.

## Run and controls
Open project.godot in Godot 4.4.1, let imports finish, then press F5. World and props are generated at runtime, so the editor viewport is sparse. The compatibility renderer is used and rendering is capped at 30 fps.

WASD moves relative to camera; mouse looks; Shift runs; Space jumps; E observes; F is light spear attack; R is heavy; Q dodges. Escape releases the mouse; click to recapture. Close the game window to quit. Spirits pursue nearby; predators are passive until struck. Health is restored on respawn.

## Project map
scenes/main.tscn assembles the world and player. scripts/world.gd generates terrain, habitat props and encounters; height_at(x,z) is the ground-height contract. scripts/player.gd owns movement, camera and jump timing. scripts/explorer_rig.gd builds the mannequin, attire, animation tree and hand socket; explorer_visual.gd is the older visual.

scripts/combat.gd owns attack timing, sampled hit volumes, blocking rays, dodge and player health. combat_actor.gd supplies targets and hurtboxes. interaction.gd and wildlife.gd handle observation and wildlife. comic_style.gd, the shaders and undergrowth.gd provide the stylized look.

## Verification and known issues
From the project directory run: godot --headless --path . --script res://combat_smoke.gd

On 2026-12-24 with Godot 4.4.1 this reported "FAIL: hit and threat response" and "Combat smoke failures: 1". The test predates the latest sampled-hit implementation; investigate both test and gameplay before treating combat as verified. A prior manual playtest showed movement, attacks, dodge, health loss and respawn, but is not broad QA.

## Next steps
First reproduce and resolve the failing combat test, then cover active windows, occlusion, facing, hit deduplication, dodge and threat response. Test terrain, camera clipping, slopes, animation alignment and respawn. Replace the mannequin and substitute clips with an authored character and spear animation; refine hair, fauna and trees. Add navigation and enemy states; profile on target hardware.

For production, define a vertical slice and acceptance criteria, then add remappable input, controller support, save/load, audio, localization, settings, content pipeline, export presets, CI and cross-platform QA. Validate ecology and period with specialists. These are roadmap items, not implemented features.

## Assets and repository
See assets/ASSET_NOTES.md for sources and integration status. UAL1_Standard.glb and its included license are required by the current player. Animal models are exploratory, not used by the game. Keep source assets and Godot .import/.uid metadata; .godot cache, logs and temporary probes are ignored. No project-wide license has been selected for original work; third-party assets retain their own terms.
