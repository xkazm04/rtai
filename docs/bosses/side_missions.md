# RTAI side mission board

Choose **Side missions** on the developer test menu or run `node tools/dev/field.mjs`.
Use Esc or Start to pause, resume, retry or return to the board. The board remembers
which job you picked when you return. Each launch creates a fresh scene.
On a win, **Next** offers the next uncleared mission and wraps around the board.
Retry and Choose a mission remain available. Cleared stamps last until you
leave the side mission board.
These are developer prototypes. No campaign flags, inventory, saves or unlocks change.
[The missing shipment](campaign_modes.md) describes the possible future connections.

Read the [three-hour playtest report](side_mission_results.md) for timings,
alternate routes and known limits. The comparisons use automated play.

The [subengine library](engines/README.md) explains the reusable parts,
the attempt lifecycle and the decisions that the campaign still owns.
Open `build/studio/index.html` for the [two-hour follow-up](engines/studio_results.md), or see the
[recording and replay workflow](engines/studio.md) to reproduce it.
Use Language on the board or pause card to switch the dialogue overlay.
The selection lasts for this board session. Automated takes use the uncensored lines.

## Dispatches

| ID | Mission | What to try |
| --- | --- | --- |
| 01 | Shift Change | Get through the gate. Trade a signed favour for access or prove the forgery. Check the seal, the scale and the tram. Two false statements cost the pass. Get all three logs and a willing witness to go public. |
| 02 | Relay Run | Stay on the train. Tag 18 carriers and keep a lock on the relay as it comes home. Spend three cells to drop a tall gate or slide past it. Red takes two hits. Mint repairs Rivet. |
| 03 | Cloudbreak | Defeat Daystar or complete three Links with each ally to free the manta. Ripping off a collector gives the acting party member a different benefit and ends the rescue. For a tougher fight, pick Flare with left or right before the first move. |
| 04 | Last Exit | Chase the truck to within 25 m or recover 24 gold parcels before crossing the line. Try the ramps on the left and the sidings on the right. |
| 05 | Missing Minutes | Inspect the clock, find the ticket and question Pip. Repair the recorder, identify the matching gate and correct the departure stamp. A wrong answer leaves a way back. The severed hand, ticket and notice board establish the porter's identity. |
| 06 | Silent Manifest | Infiltrate three harbour decks and escape with both records. Break sight behind cargo, distract the guards, and choose the lift or the vent. The final relay can divert the patrol or scrap one porter. |
| 07 | Switchyard | Catch the departing plane. Swing over the presses or ride the trains to collect five freight seals. Spend three cells to jump again in midair. A hard drop produces a higher rebound. |
| 09 | Rewire | Beat the dealer in a café duel. Watch the next attack to decide whether to defend or strike. For an alternate win, draft the Vault Key and reflect attacks to open three locks. An optional trade removes the oldest discard for three hull and grants one extra energy this hand. |
| 10 | Air Mail | Fly three districts of eight rings and clear the final gate before time runs out. Aim for the centre to build a streak or risk the gold route for extra speed. A violet gate offers a passenger. Cash out at the next ring or risk a double fare on a roll. |

The numbering follows the [concept catalogue](../../art_src/campaign_modes.manifest.json).
ID 08, Dockstrike, remains a concept. The board only offers installed playable scenes.

## Controls

| ID | Keyboard and mouse | Controller |
| --- | --- | --- |
| 01 | Click a destination or use WASD. Click a portrait or press Tab to change leader. E or Enter confirms, right click backs out. | Left stick to move, A to confirm or hold, B to back out, bumpers to change leaders |
| 02 | W/S speed, A/D sidestep, mouse aim, hold left click to tag or pull, right click to release a gate, Space jump, E rewind on mint, R recenter | Sticks move and aim, RT tags, LT opens a gate, B jumps, A rewinds, right-stick click recentres |
| 03 | Point and click or use W/S or arrows and E or Enter. Confirm again when the timing rings meet, even on the enemy turn. | D-pad to select and A to confirm or time a move |
| 04 | W or Up accelerates, S or Down brakes, A/D or arrows steer. Hold Space to drift, release to boost | Left stick, RT/A gas, LT/X brake, hold and release B for drift |
| 05 | Left click to inspect. Arrows or WASD move the lens, Enter confirms. Page Up/Down cycle targets. Inspect collected evidence again or choose Hint | Left stick moves the lens, A confirms, bumpers cycle targets |
| 06 | Click to move or operate, or use WASD and E. F throws a chime, right click aims it. Space dashes. Hold Dash through the relay to scrap a porter, release early to spare him. Hold Tab to survey. | Left stick to move, A to operate, X for a chime, B to dash and hold RB to survey |
| 07 | Move with A/D or arrows. Jump with Space, E, W or Up. Hold left click or F to ride a crane until it throws you. | Left stick or D-pad to move, A or B to jump, RT or X to hold a crane |
| 09 | Select with A/D, arrows or the mouse. Click or press E, Enter or Space to play, then time a second tap. Up shows the deck and the Red-eye option before the first play. Down selects End Turn, or toggles the optional trade at a draft. | D-pad to select, A to play or time a move, Up to inspect the deck, Down to end or toggle a trade |
| 10 | W climbs, S dives, A/D banks. Arrows also steer. Hold left click or E to boost. Space or right click assists braking and steering. Press F on mint to roll. | Left stick or D-pad to steer, RT/A for boost, LT/B for braking assist, X to roll |

## Reproduce a run

Use the usual Godot, native and asset prerequisites. Run commands from the repository root.
Use the two-digit ID. The example below covers the investigation.

```powershell
node tools/dev/field.mjs play 05
node tools/dev/field.mjs check 05
node tools/dev/field.mjs review 05
node tools/dev/field.mjs bench 05
node tools/dev/field.mjs bench-board 05
node tools/dev/field.mjs bench-120 05
node tools/dev/field.mjs film 05
node tools/dev/field.mjs walk
node tools/dev/field.mjs tour
node tools/dev/field.mjs page
```

After recording all nine films, run `node tools/dev/field_reel.mjs` with FFmpeg
and ffprobe installed, then rebuild the page. The 60-second reel uses two
200-frame excerpts at original speed per mission. Timings on its lower band
describe the full routes. Update the [cut list](../../tools/dev/field_reel.mjs)
after significant changes to a route. The page hides a reel older than its films.

Open `build/field/index.html` in a browser. Use the arrow keys to step between
captures or select Compare for the concept beside a rendered frame. In that
view, choose **Slide to compare** and drag the divider to study either image
at full size. Choose Side by side to return. For video, choose Playthrough. The filmstrip jumps to a selected moment in the movie. **Try this**
shows additional screenshots from control tests. Use the arrows to follow an
alternate choice or learn a timed input. Return to Game for the original frame.
Those examples are optional. The gallery reads complete PNG sets from
`build/field/tips/<id>/` in [caption order](../../tools/dev/field_tips.mjs).
In the boss workshop, Motion loops the chosen attack at half speed. Read the move
lets you predict seven attacks using the unassisted wind-ups. Open Run details
to inspect the slowest live frame in each second. Move the pointer across the
chart for an individual sample. Movie capture uses a fixed clock, so a spike
in the live chart will not be visible in the movie.

Run the Windows launcher next to the page if your browser blocks
command files. Original art lives under `build/genres/`. If those local concept
files are absent, captured gameplay and the launcher still work. The
[workshop](boss3d.md) supplies the optional boss comparison. Its Previous view
uses an archived review at `build/field/boss-previous/review/` when available.

- **Check** accelerates human-equivalent commands headlessly. A winning run
  must last at least 3,600 simulation ticks. The verifier times out after 10,800.
  A faster human can still win normally. A careful player can take longer.
- **Review** writes selected rendered PNGs. For specific frames, set
  `RTAI_FIELD_TICKS` to a comma-separated list of positive tick numbers.
- **Bench** plays at the normal clock in a window capped at 60 fps. It records
  consecutive frame completion intervals from the start of play to the result.
  The mean is frame count divided by elapsed time. P95 and P99 use nearest rank.
  Inspect slow frames separately. A 60 fps average can contain missed deadlines.
  Repeat with the GPU clear if another lane is capturing. The bench disables
  VSync to avoid background-window throttling.
- **Bench-board** opens the normal board for 270 rendered frames and starts
  the same pilot in that process. Under `build/field/warm/<id>/`, `board.json`
  records menu intervals in microseconds and `bench.json` records play. Inspect
  this run alongside the direct launch in the page's repeat rows. The game
  measurements omit the transition while the scene loads in both cases.
- **Bench-120** takes the same route through the board with a 120 fps render cap.
  Results go under `build/field/fast/<id>/`. The simulation stays at 60 ticks per
  second. Compare the 99th percentile with 16.67 ms to judge rendering headroom
  without the waits imposed by the 60 fps cap. A few longer intervals can still
  disrupt play. The repeat rows include those peak times.
- **Film** uses the Godot Movie Maker clock and records the result screen after
  the terminal tick. That extra 1.5 s is outside the measured play time.
  FFmpeg and ffprobe produce and check the H.264/AAC copy beside the AVI.
- **Walk** uses mapped directional, confirm and pause events to open every
  installed job. It checks pause, pointer and viewport restoration, restart,
  teardown, return and focus. See `build/field/board.png` and the
  pause cards. It exercises the real scenes with pilot control disabled.
- **Tour** takes the pilots through the same Next prompts in a single process.
  It checks each win, duration, selection, scene teardown and the final board.
  It captures `tour-<id>.png` and `tour-cleared.png`. The pilots run faster than
  real time to catch integration errors between missions.
- **Page** reads completed runs from `build/field/<id>/`. Pass a number from 1
  to 3 to also write the first snapshot for that hour. The snapshot copies
  the captured media into its own history folder. Previous snapshots are
  linked in the footer. Launchers always open the current build.
  Gameplay, timings and movie evidence are collected in separate passes.
  The live timings and movie only appear if resolution, mission report and
  finish tick agree with the rendered review.

## Adapter contract

Register the folder in [the roster](../../project/dev/field/roster.gd), add the
English name and genre, and update the CLI catalogue and review page.
Keep `game.tscn`, scripts and assets within the mission folder. The host installs
player actions, applies preferences, mounts input and owns the 60 Hz tick.
A Node, Control or Node3D root works. Implement the following small interface.

```gdscript
var outcome: StringName = &""

func advance(pilot: bool) -> void:
    var command: Command = bot.choose(state) if pilot else controls.read()
    state.step(command)
    view.present(state)
    outcome = state.result()
```

Return an empty name during play and `&"win"` or `&"loss"` when done. An optional
`set_pilot(enabled: bool)` runs before scene entry. Use it to avoid capturing
the mouse when unattended. An optional `report() -> Dictionary` returns JSON-safe
mission facts. Both pilot and player should go through the same simulation,
hit tests, costs and win conditions. Restore viewport overrides on exit. Keep
the scene self-contained so a retry cannot inherit controls, audio or state.
The [host](../../project/dev/field/host.gd) deliberately lives under dev until a
campaign team selects a prototype and defines the handoff contract.

The hour measures elapsed implementation effort per lane. It includes a shared
launcher, capture tools and existing RTAI assets. It excludes the earlier concept
art round. Pilot duration measures one reproducible route. Human play times will vary.
