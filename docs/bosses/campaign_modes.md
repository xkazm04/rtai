# The missing shipment

**Godot campaign proposal.** All ten frames are concept art. The linked 2D systems exist.
The [side mission board](side_missions.md) hosts playable experiments. The branching story,
persistent rewards and transitions below are proposed. Dockstrike remains concept art.

Open `build/genres/index.html` locally. With all ten original PNGs in `build/genres/`,
run `node tools/dev/genre_gallery.mjs` from the repo root to rebuild it. The
[art manifest](../../art_src/campaign_modes.manifest.json) records the prompts, hashes and
possible connections. All ten borrow Express Blue from the
[boss style library](./styles/README.md). The gallery has its own numbering.

## Give Rivet one job

The ledger says a parcel left the coastal terminal before the clerk stamped it in.
Start in the 2D city with the foreman or the baggage clerk. Return after each scene.
Show the result before the next choice. A gate slides open or a contact calls in a favour.

| Mode | Decision to put on screen | What changes back at the terminal |
| --- | --- | --- |
| 01 Shift Change (party cRPG) | Ask the nurse for evidence or the tug for a favour. | Show the seal for a pass or enter in debt. |
| 02 Relay Run (first-person shooter) | Track the courier drone between moving parcels on the sorter train. | Recover the relay intact or divert the courier to the highway. |
| 03 Cloudbreak (command JRPG) | Read the solar manta's next move and time a three-bot Link on the carrier wing. | Save the plane or bring back a damaged guidance chip. |
| 04 Last Exit (arcade driving) | Break off on a banked turn for a falling parcel or stay on the truck. | Find the manifest or locate the truck's last stop. |
| 05 Missing Minutes (point-and-click mystery) | Fit the bent cog to the office clock. Which record lies? | Expose the forged seal or learn the patrol changeover time. |
| 06 Silent Manifest (tactical stealth) | Wait behind the crates or cross to the service hatch as the patrol turns. | Open the gate quietly or escape onto the cranes. |
| 07 Switchyard (precision platformer) | Release the tether over the moving hoist. Pick a landing. | Board the mail flight or drop into the sorter train. |
| 08 Dockstrike (real-time strategy) | Split a repair crew at the bridge as the barges arrive. | Reopen the port or arrange a temporary crossing. |
| 09 Rewire (deckbuilder) | Read the sorter's intent. Spend the last energy on a link or save a routine. | Recover a flight key or recruit a helper for the carrier. |
| 10 Air Mail (arcade flight) | Bank through the harbour gates or skip a risky ring to make the delivery. | Bring home a receipt or open a claim. |

**Two routes through the gallery**

- **Paper trail** · 05 → 01 → 06 → 08 → 10. Show the forged seal, slip through the yard,
  reopen the bridge and fly the parcel home.
- **Missed connection** · 01 → 06 → 07 → 02 → 03 → 09 → 10. When spotted, flee
  across the cranes. Catch the train, recover the relay, then salvage and trade the
  carrier's damaged chip for a flight key.

File the receipt in 2D to finish. After a missed delivery, settle at 05 with a manifest
or a guarantee from 01. Let players skip a difficult control scheme by sending the crew
for a favour. Show the cost first.

Keep the same parcel seal, striped collar, yellow cranes and mint interaction cues wherever
the camera goes. Give each view only the information needed for its decision.

## How to hand over control

1. **Keep one quest beat open.** [QuestRunner](../../project/features/quest/quest_runner.gd)
   advances linearly. Register a terminal objective in [QuestRules](../../project/features/quest/quest_rules.gd)
   and [its table](../../project/data/tables/quest_rules.json). Read job progress through
   [QuestWorld](../../project/features/quest/quest_world.gd). Stay `RUNNING` until the desk
   accepts delivery or settles a claim. Let the quest pay once.
2. **Give boot the handoff.** At a tick boundary, suspend the parent world, live input and
   autosave polling in [Quest1Game](../../project/boot/quest1_game.gd). Checkpoint the pending
   visit. Mount a feature scene under the same host. Give it input, camera, HUD
   and audio. Resolve outcomes on fixed 60 Hz ticks, independent of rendering and physics.
3. **Pause the active scene.** Route focus loss, pause, restart and quit through one shell.
   Resume only the active clock. On exit, restore the pointer, camera and existing session
   at the return marker. Wait for held controls to clear. Cancel spends nothing.

## What crosses the boundary

- **Rules.** Add a versioned JSON table and schema under `project/data/`. Key each row by a
  stable ID like `missing_minutes`. List outcomes, prerequisites, markers and localisation
  keys. Boot maps IDs to known scenes. Runtime needs no gallery files.
- **Visit.** Send `visit_id` (run, beat, visit count), `mode_id`, a seed drawn from a named RNG stream
  and copies of party, item and available ghost IDs. Accept only the pending `visit_id`
  and an allowed `outcome_id`. Consume it on the next city tick. Apply its effects once.
- **Ownership.** [CampaignState](../../project/features/campaign/campaign_state.gd) currently
  banks cash. Keep companions, evidence, debts and the parcel in the job checkpoint. Keep
  boosts, repair queues and card energy local. Check [GhostLocks](../../project/features/souls/ghost_locks.gd)
  before offering ghost routines. Always supply a basic deck that can win unaided.
- **Continue.** [Quest1Session](../../project/boot/collect_call/quest1_session.gd) replays
  inputs and checks a state hash. Record visits and outcomes by tick in the city tape and
  checkpoint. Replay headlessly without mounting scenes or banking rewards. Save the active
  visit's seed, local inputs, tick and hash too. Rotate saves on entry, return and quit.
  Flush on quit. Extend [CheckpointSlot](../../project/features/save/checkpoint_slot.gd) checks
  to cap replay work. Budget 256 KB per slot. Older saves migrate with no active visit.

## What to build first

1. **05 → 01.** Find the cog, expose the forgery, quit, continue and use the evidence at
   the gate. Try mouse and pad. Ask players what changed and where to go next.
2. **06 → 07.** Escape after detection. Check that held confirm never triggers a jump,
   pause freezes both clocks and reduced motion survives the camera change.
3. **Before adding more modes**, interrupt a save on either side of a return and inject a
   duplicate outcome. Finish from each recovery. Expect one stamp, one payout and the
   same final state hash.
