# Silent Manifest · stealth

The player can use a loud lift or take the duct, steal two records in either
order, then cross a working pier. At the final terminal a normal interaction
diverts the crew for 504 ticks. Holding Dash for the last 29 ticks also sends
the nearest porter to the compressor. That buys one fewer observer permanently
and only 283 ticks of reduced sight. Releasing Dash before completion spares
the porter. Moving cancels the interaction. The patrol can still catch Rivet
during either diversion. Both paths use the same departure crane.

## What to change for another job

The scripts live under `project/dev/field/silent/`. Keep the logical roof separate
from the geometry that dresses it.

* Author entry points, cover footprints, stations and closed walks in `sectors.gd`.
  Index each roof once. A stack affects both the path grid and the line of sight.
  Check the walkable paths from **both** entrances to every mandatory objective.
* `warden.gd` owns one observer. `watch.gd` owns suspicion, the 162-tick alert
  and a 63-tick escape behind cover. The third report closes the docks. Preserve
  a way for a player who broke sight to make progress.
* `dispatch.gd` takes one snapshot of a confirmed sighting at 0.56 certainty.
  A nearby free colleague can investigate that point. The message expires after
  163 ticks and never follows Rivet. A second decoy within 2.64 m sends at most
  one available porter. The first call can pull a whole group. The UI shows
  where the message went. Each new floor forgets the previous floor's facts.
* `recall.gd` owns consent, selection and the 42-tick impact clock. Replace
  `press.gd` freely. The camera checks the deck for an unobstructed angle and
  gives control back on movement or survey. Reduced motion skips the cut-in.
  The outcome report identifies the choice without assigning a reward.

## Evidence and limits

Run `node tools/dev/field.mjs play 06`. Check the moving observer before and
after a chime. Reuse an audible spot, move behind a container while a call is
active and watch the colleague arrive at the old location. Run
`node tools/tests/run_unit.mjs --select=test_studio_silent,test_field_crossing`
for both choices, isolation, memory, expiry and a late cancellation. The
automatic minute is a clean route. It does not measure how often a new player
recognizes suspicion, finds the duct or sacrifices the porter.

[Game AI Pro on perception and awareness](https://www.gameaipro.com/GameAIPro2/GameAIPro2_Chapter28_Modeling_Perception_and_Awareness_in_Tom_Clancy%27s_Splinter_Cell_Blacklist.pdf)
informed the separation of sight, sound and social knowledge. The transferable
question from [Klei's stealth design session](https://www.gdcvault.com/play/1021920/Designing-Procedural-Stealth-for-Invisible)
is which information a player needs to plan around an uncertain patrol.
Here the physical cue, dispatch text and point on the deck carry that information.
All distances and durations above are local tuning choices.
