# Last Delivery

Last Delivery is an opt-in RTAI boss experiment. The existing [Servo fight](servo.md), story progression and save data remain in place. All four treatments play the same encounter. [Express Blue](express_blue.md) is the default and visual reference. The [3D boss workshop](boss3d.md) explains how to build a new boss.

## Play

Run `node tools/dev/servo3d.mjs` from the repository root with the usual Godot and native prerequisites. The standalone launcher caps the window at 60 fps to match the combat and camera update rate. Alternatively open **3D boss workshop** on the RTAI test menu. Use the boss button to switch between Servo and Kiln. Hover a row or use the directional controls to preview the actual rooftop. Click or confirm to start. After the opening exchanges the control strip clears. Pause or change input devices to see it again. The optional timing prompt includes the active binding. Pause for Training settings. Impact areas and Timing prompts are independent and both start off.

| Action | Keyboard and mouse | Default Xbox layout |
| --- | --- | --- |
| Move relative to the camera | WASD or arrows | Left stick |
| Chain strikes | Hold left mouse or F | X or RT |
| Counter | Right mouse | LT |
| Dodge | Shift or Ctrl | B |
| Jump | Space | L3 |
| Use a charged ghost | E | A |
| Pause, restart or switch rooftop | Esc or P | Start |

The help strip follows the input map. After the fight, confirm retries and pause returns to the style picker.

## First run

1. **Catch the first parcel from above.** Counter as the parcel reaches Rivet. A successful catch starts the fight with 32 ghost charge. A miss is safe. You can move during the camera turn.
2. **Track the courier.** The single parcel follows Rivet until 30 simulation steps before impact. Counter to send it back or move clear after the courier commits. When three couriers spread out, leave their line. Only a single parcel can be returned.
3. **Jump the rotor.** Watch for a disc turning flat. The far arm lifts as the low arm winds up. Dodge through a hit at the last instant to earn a stronger strike. Step out early if you need room.
4. **Break the rack.** Strikes and counters build strain. When the rack buckles, damage doubles. At full charge, fire Ohm at range or jump within five metres and trigger Tonnage for a heavier slam. Taps during the first six steps of takeoff are buffered.
5. **Watch Servo at half hull.** The wings open, boxes scatter and the second phase begins. Tells and recovery windows shorten. In the last collapse detached cargo follows visual trajectories with deck contact. Loose parts cause no damage.

**Against Kiln**, jump the wave and counter the rush. Step back when the presses open.
When the furnace lights up, leave the lane and hit its side during the jet.
See the [move list](combat3d.md#two-different-jobs) for exact contact and dodge windows.

## Compare the treatments

| Choice | What is running | Where to look |
| --- | --- | --- |
| 01 Carbon Sunset | Worn paint, tapered sun reflections, spinning rotor blur and layered freight lifts | The silhouette of the drone crossing the sun during the camera turn |
| 02 Night Dispatch | Boot spray, rotor wash, lamp reflections and industrial gantries | The reflection moves with the raised tools and their exhaust |
| 09 Express Blue | Enamel shading, airport apron, moving tram and rotor strokes | The tight reveal opens up for the first attack |
| 10 Last Edition | Inked portraits, etched shadows, spinning discs and a low-angle industrial skyline | Watch the page open, then return a parcel for hand-drawn lettering |

Signal Lost was retired after the first cycle. Concept numbers stay stable so the four surviving treatments still match the original pitch. Last Edition renders its opening portraits once, then releases the two small viewports before the perspective change.

Last Edition follows the warm paper, printed smoke and orange scan of concept 10. Its camera follows the two fighters and yields to gameplay as the first attack locks. Lettering uses pen paths for the English effects and falls back to translated type for unrecognised glyphs. Night Dispatch is a useful stress test for effects competing with gameplay cues. The concept images establish composition and atmosphere. Each live arena uses a reusable set of articulated rigid meshes, a real camera, collision marks tied to the simulation, and distant scenery with limited parallax. Small details, skyline depth and line quality differ from the still illustrations.

### Last Edition art notes

- Look at the opening, turn, reveal and counter in the [workshop](boss3d.md) together.
  During the reveal the camera follows the line between Rivet and the boss. The close angle
  eases out if the player moves too far or the camera nears the wall.
- Keep the warm stock and near-black hatch consistent on the deck, steel, sky and fighters.
  Save saturated orange for hostile marks and mint for Rivet. The page pass sits behind
  the HUD. The two opening panels sample the live meshes, including child parts such as Kiln's eye.
- [The lettering sheet](../../project/dev/servo3d/edition/sheet.gd) uses pairs of digits for
  pen coordinates in a six-by-nine box. A slash lifts the pen. One transparent viewport
  draws all five words at double size during the opening. Hits then move and scale one
  rectangle. Rebuilding the outlines and round joins during combat caused measurable hitches.
- After changing the pen paths, inspect **Counter**, **Stagger**, **Phase two**, **Air slam**
  and **Finish** on both rigs. Run `node tools/dev/boss3d.mjs bench` to check frame pacing.

## Reproduce the review

Run these from the checkout root. The movie arguments are optional. Omitting them still runs the pilot and captures PNGs.

```powershell
node tools/dev/servo3d.mjs compare compare.avi
node tools/dev/servo3d.mjs duel duel.avi
node tools/dev/servo3d.mjs night night.avi
node tools/dev/servo3d.mjs express express.avi
node tools/dev/servo3d.mjs edition edition.avi
node tools/tests/run_unit.mjs --select=test_delivery_duel,test_delivery_timing,test_menu_fit,test_test_mode_launch,test_menu_pad_walk
```

The comparison runs the first 900 fixed frames of each treatment in order. Each full take follows one treatment to frame 2820. The `duel` argument selects Carbon Sunset. All runs use a 60 Hz scripted pilot with the same commands as the player. A movie capture does not measure live frame rate.

Local review files live under `build/servo3d/`. The comparison writes fourteen images per treatment to `reel/`. Every full take writes to the same `frame_*.png` names. Copy them between runs to preserve the different treatments. Run `node tools/dev/boss3d.mjs study` to build the combat and behaviour gallery at `build/boss3d/index.html`. Regenerate the shared style comparison at `build/boss3d/review/index.html` with `node tools/dev/boss3d.mjs review`. The HTML, concept masters, performance samples and encoded videos are local review outputs outside source control.

## Implementation and limits

- `project/dev/boss3d/duel_stage_3d.gd` mounts the selected presentation, input, HUD and audio. The live opening uses existing RTAI sprites and the same positions as the rigged mesh pass. A stage switch frees its environment.
- `duel_state_3d.gd` and `duel_fighter_3d.gd` model a circular floor and jump height on fixed steps. The seven contact rules in `duel_threat_3d.gd` share poses with the warning and attack animations. Mesh contact is visual. Servo can momentarily obscure Rivet at close range. The feet can slide during fast lateral reversals.
- Tuning lives in `project/data/tables/boss3d.json`. This study stays in the developer build. It has no campaign rewards, save migration or replay format changes. Scripted checks establish deterministic outcomes. Human difficulty and controller comfort still need playtesting.
- Blender sources are `tools/art/servo3d.py` and `tools/art/servo3d_express.py`. The game loads the baked GLBs and sky textures directly. The study prompts and feasibility notes are in [the ten-image manifest](../../art_src/servo3d.manifest.json). Asset records are in the [kit](../../art_src/servo3d_kit.manifest.json), [night](../../art_src/servo3d_night.manifest.json) and [airport](../../art_src/servo3d_express.manifest.json) manifests.
