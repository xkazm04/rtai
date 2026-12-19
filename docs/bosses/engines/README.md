# Subengine library

Choose the decision the player should make before picking a camera. These are
Godot development scenes. They share a host and a timing contract. Their
internal mechanics, controls and playtest pilots can change independently.
They have no authority over campaign progress, saves, money or quest rewards.

| Player decision | Playable reference | Reusable starting point |
| --- | --- | --- |
| Is a friend’s signature worth a mob contract? | [01 · Shift Change](shift.md) | Companion trust, evidence, specialist jobs and competing offers |
| How long can I keep the line clear? | [02 · Relay Run](relay.md) | Moving targets, mechanical hands and hit feedback |
| When do I risk the next timing window? | [03 · Cloudbreak](cloud.md) | Command order, party roles and timed reactions |
| Hold the racing line or clear the street? | [04 · Last Exit](exit.md) | Steering, drift, traffic reactions and a second win condition |
| Who was the baggage clerk covering for? | [05 · Missing Minutes](minutes.md) | Clue graph, physical inventory and optional corroboration |
| What did the patrol actually see? | [06 · Silent Manifest](silent.md) | Two-action turns, patrols, cover and overwatch |
| Can I reach the emergency door and still get the crew out? | [07 · Switchyard](switchyard.md) | Moving platforms, release timing and persistent rescues |
| Can I leave the barricades to secure a pump before the tanks arrive? | [08 · Dockstrike](dock.md) | Formation movement, cover, production, contested income and artillery |
| What should I spend this hand on? | [09 · Rewire](rewire.md) | Hex movement, ranged and melee cards, forecasts and drafts |
| Can I break the firing line and still hold the target? | [10 · Blackout Overpass](mail.md) | Flight, independent aim, attack timing and a squadron leader |
| Which part of the body tells me to act? | [Boss workshop](boss.md) | Servo and Kiln share a separate combat host and swappable styles |

## Start from a clean checkout

With Git LFS assets present and the pinned Godot installed, run
`node tools/dev/field.mjs play` for the ten missions or
`node tools/dev/boss3d.mjs play` for the boss workshop. Append a two-digit
mission id to the first command to go straight to that job. For a quick
headless run, use `node tools/dev/field.mjs check 08`.

The [17 December review](revisions.md) describes the original exercise.
Its movies, editorial marks and HTML pages are disposable local outputs.
If you still have that set, open `build/round/index.html` and use
`node tools/dev/round.mjs --check` to verify it. For a new campaign job,
start with fresh runs using the commands below.

The earlier review, `build/review/index.html`, includes nine missions, Servo
and Kiln, plus Dockstrike as a concept. The two reviews keep separate notes.
Export them from **Notes** before moving the page or changing browsers.

Run `node tools/dev/roundup.mjs --render` with FFmpeg and ffprobe to build the
earlier one-minute reel and report. Run without flags to refresh just the page and
launchers, or use `--check` to verify the local output against the source
passes. The report links directly to the existing media and receipts under
`build/{genres,studio,boss3d,after,pick,light}`. Keep these directories together.
A fresh checkout has the generator and design notes only.

## Selected missions

The [four selected concepts](selected_missions.md) link the original directions M09, F10, A02 and L05 to the playable missions, evidence and capture workflow.

[Lighting for a moving camera](lighting.md) covers the second pass on Shift Change, Blackout Overpass and Last Exit, including the playable comparisons and HUD-free 1080p recordings.

See [weapon handling across cameras](weapon_handling.md) for the shared arm solver,
contact timing, weapon-specific boss replies and the December 17 review.

See the [studio playtest](studio_results.md) for measured runs, alternate endings,
recording locations and the questions that still need a human playtest.

## Mount a mission

[Godot's scene organization guidance](https://docs.godotengine.org/en/stable/tutorials/best_practices/scene_organization.html)
informs the direction of ownership here. The composition root supplies
dependencies and owns scene lifetime. A mission does not find its parent,
traverse into another mode, read a campaign save or allocate global rewards.

1. Choose a checked-in job from `project/dev/field/roster.gd`. Only its allowlisted
   path goes to the scene loader. Create a fresh instance of the scene and a
   fresh `FieldSession` from `project/dev/field/session.gd` for every attempt.
2. Call `begin(id, adapter, pilot, context)` **before** adding the scene to
   the tree. Check the returned boolean. A nonempty context requires a typed
   `configure(context: Dictionary) -> bool` on the adapter. This is an extension
   point for a future authored scenario. None of the current jobs needs a
   quest id to run. Validate supported fields in that job. Use plain values,
   arrays and dictionaries only. No path, node or resource from a save.
3. The root script declares `var outcome: StringName`, initially empty,
   `advance(pilot: bool) -> void` and `report() -> Dictionary`. The optional
   `set_pilot(active: bool)` can disable hardware capture before mounting.
   Each call to `FieldSession.advance` is one simulation tick. Only the host
   advances it. The field host owns pause, focus loss and restart. Live and
   automated input should both construct the same domain command.
4. Subscribe to `settled` on the session or `mission_finished` on the field
   host. The receipt contains `schema` (`gtai.field_result/1`), `id`,
   `outcome`, `ticks` and the domain-specific `mission` report. The attempt
   seals once. Further calls cannot pay out or advance a second time.
   `win` and `loss` are played endings. `cancelled` means the caller stopped
   early or removed the adapter. `invalid` means a broken outcome contract.
   The diagnostic recorder can also time out independently of game logic.
5. The caller cancels an abandoned session and removes the scene. The adapter
   restores viewport, audio and input changes it made. The field host scopes
   the uncensored language switch to the board. Automated captures use the
   stronger variant. Steam surfaces and campaign preferences are unchanged.

The adapter boundary is exercised by `test_field_session.gd`, the board walk
and the chained tour. A future release needs an explicit production adapter,
scenario validation, save policy and authored outcomes. Keep the current
development host out of release exports.

## What survives a change of genre

Keep the rules of the attempt in the host and the rules of the fight, race
or puzzle in the job. A customer of the session only needs to know which
attempt ended and what it reported. These are the boundaries worth testing.

| Failure to provoke | Invariant to keep | Test to start with |
| --- | --- | --- |
| A scoring callback advances again, cancels or queues the scene for deletion | One outer tick. A cancellation during scoring or reporting wins over the pending score. Publish one copied result. | [Attempt and host](../../../project/tests/unit/test_field_session.gd) |
| A listener opens another job before the old update returns | Compare the actual session object after the call. A retry can reuse the same mission id. Only the current board can take focus or present results. | [Board](../../../project/tests/unit/test_field_board.gd) and [tour](../../../project/dev/field/tour.gd) |
| A car slides along a barrier and a second hit moves it back into traffic | Check the final positions after all corrections. Also check the path across the tick for a narrow target that ends outside the hull. | [Clearance](../../../project/tests/unit/test_exit_clearance.gd) and [contacts](../../../project/tests/unit/test_exit_contacts.gd) |
| A sword hits the intended pose in one recording | Exercise distance, lateral motion and height separately. Record the blade position at the damage tick and retain the misses. | [Reach](../../../project/tests/unit/test_servo_reach.gd) and [weapon handling](weapon_handling.md) |
| A movie looks smooth while play stutters | Match mission counters and active ticks across separate play and capture runs. Measure intervals during play. Compare picture quality at corresponding simulation ticks. | [Review checks](../../../tools/dev/round_evidence.test.mjs) |

The single-result guarantee ends at the lifetime of the attempt. A future
quest that grants rewards across save and load must persist its own attempt
identity and reward decision. A mission id alone would suppress a legitimate
replay. A fresh runtime object alone would pay twice after loading a save.

## Keep Rivet recognizable across cameras

Open [Rivet across cameras](../../../tools/dev/studio_rivet.html) with the second
studio snapshot on disk to compare each scene with the original references.

Use the [dialogue portrait](../../../project/features/characters/art/d5/portraits/rivet_neutral.png)
and [bust card](../../../project/features/characters/art/view/p55/rivet_bust_card.png)
as identity references. The neutral face has two warm lights separated by a
gap inside a dark lens. The ivory crown, round ear housings, paired cables
and red collar make the back and profile recognizable. Change the lighting,
outlines and pose with the genre.

- For a close 3D camera, reuse [RivetShell3D](../../../project/dev/boss3d/rivet_shell.gd).
  Build the helmet once around its +Z pivot. Keep sockets fixed when tilting
  the head. [The boss kit](../../../project/dev/boss3d/duel_kit_3d.gd) shows how
  the same parts can accept multiple materials. Check the rear silhouette
  against both a bright sky and dark buildings.
- For a small side view, simplify the seams before merging the eye lights.
  In first person, use the existing bust on the shell meter and repeat the
  ivory panels and joint colours on the moving arms. Keep contact and a
  quick return to idle readable when reduced motion disables camera kick.
- For an illustrated conversation, compare the [expression sheet](../../../project/dev/field/shift/rivet_faces.png)
  with the neutral portrait at the actual on-screen size. The
  [art record](../../../art_src/studio_rivet.manifest.json) lists references
  and provenance. Treat the shipped images as the source for future variants.

## Rehearse a new job

- Register the id in the roster, developer job list, board copy and tool tests.
  Keep the domain state testable without mounting the art. Provide a real
  loss or recoverable mistake and a different route through the same inputs.
- Run `node tools/dev/field.mjs check 01` with that id, then `walk` and
  `tour` without an id for lifecycle coverage. A fast pilot proves reachability.
  A device probe checks input. A blind human run is still needed for feel.
- Use `review`, `bench` and `film` with an id in separate passes. Review
  takes marked ticks. Benchmark measures delivered frame intervals. Movie
  Maker fixes the recording rate. Never infer live FPS from a video file.
- The [review workflow](studio.md) keeps the earlier build available for
  comparison. Rebuild editorial marks after every change of route or duration.
