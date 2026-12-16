# What an hour bought in the harbour

The [dispatch board](side_missions.md) is a set of playable experiments in Godot.
Use the Windows launcher or `node tools/dev/field.mjs play <id>`. The original
[concepts](campaign_modes.md) set a composition and a player decision for each.
All gameplay captures come from the corresponding Godot scenes.

## How to read the comparison

Each group had an hour of concurrent work. The first group split the lead's time
between Missing Minutes and the shared tools. The fourth member worked on boss
animation. The later groups used three game specialists and a shared integration
pass. Everyone started with RTAI, the Express Blue assets and a concept frame.
The work included game design, implementation, art and testing. Rendering,
integration and further checks could overlap the next group. This measures the
result of a team session with shared tools. Budget separately for production,
playtesting, accessibility, localization, persistent progression and integration
with a particular district.

The 2026-12-16 captures use Godot 4.7.2 on Windows, D3D12, RTX Spark N1X at
1280 × 800. The recorded pilots use normal controls and know their routes in advance.
The durations describe the recorded routes. A first playthrough may take substantially
longer. The faster headless checks and the movies use a fixed clock.
Timing comes from a separate windowed run capped at 60 fps with VSync
disabled. It includes stalls during play.
The gallery shows peak times by second and the full interval count for each run.

## Live runs

The nine automated pilots cover **10 minutes and 8 seconds** of play. Across the direct
runs, **170 of 36,429 intervals** took 25 ms or longer. The averages cluster
around 60 fps. Longer intervals still interrupt motion. The most severe was
100.640 ms in Air Mail. Rewire had the most frequent intervals over 25 ms.

| Hour | ID | Pilot | Seconds | Mean fps | P95 ms | P99 ms | Peak ms | At least 25 ms |
| --- | --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 02 | Relay Run | 68.75 | 60.014 | 19.272 | 23.260 | 26.927 | 7 / 4119 |
| 1 | 04 | Last Exit | 66.73 | 60.013 | 19.504 | 24.272 | 31.513 | 34 / 3998 |
| 1 | 05 | Missing Minutes | 69.47 | 60.027 | 19.197 | 22.907 | 28.776 | 8 / 4164 |
| 2 | 01 | Shift Change | 70.03 | 59.984 | 19.702 | 23.068 | 87.687 | 3 / 4194 |
| 2 | 03 | Cloudbreak | 66.85 | 59.998 | 19.594 | 24.440 | 64.366 | 30 / 4003 |
| 2 | 10 | Air Mail | 66.32 | 59.950 | 19.915 | 23.209 | 100.640 | 8 / 3970 |
| 3 | 06 | Silent Manifest | 63.20 | 60.019 | 18.687 | 20.931 | 55.035 | 5 / 3785 |
| 3 | 07 | Switchyard | 64.33 | 60.028 | 19.439 | 24.134 | 43.081 | 24 / 3856 |
| 3 | 09 | Rewire | 72.45 | 60.009 | 19.962 | 26.238 | 34.238 | 51 / 4340 |

## What the frame times mean

The direct runs above include everything between the first and last rendered
frames of each route. They exclude loading the scene. The **Board start**
comparison opens the same mission after the actual board has drawn 270 frames.
Both runs use the same commands and the same cap. The board and game are timed
separately. The 120 fps pass uses the same board path and physics clock. A higher
cap leaves less waiting in each frame and gives another way to check how often
the renderer fits inside 1/60 of a second. The last column counts individual
rendered intervals within that budget in the 120 fps run.

| ID | Board peak ms | Play mean fps | Play P99 ms | Play peak ms | 120 cap mean fps | 120 cap P99 ms | 120 cap peak ms | Within 16.67 ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 02 | 96.553 | 60.025 | 22.539 | 25.562 | 120.025 | 16.549 | 21.538 | 99.05% |
| 04 | 82.777 | 60.016 | 23.635 | 30.756 | 119.918 | 16.569 | 31.216 | 99.06% |
| 05 | 17.967 | 60.028 | 23.584 | 26.640 | 120.027 | 17.615 | 22.731 | 98.52% |
| 01 | 106.975 | 60.027 | 22.645 | 25.158 | 120.028 | 15.988 | 19.911 | 99.27% |
| 03 | 88.229 | 60.029 | 23.433 | 27.318 | 120.025 | 16.647 | 23.284 | 99.01% |
| 10 | 104.874 | 60.027 | 23.406 | 25.279 | 120.028 | 17.139 | 19.958 | 98.75% |
| 06 | 19.915 | 60.023 | 21.275 | 23.591 | 120.029 | 15.286 | 18.589 | 99.72% |
| 07 | 19.245 | 60.022 | 22.968 | 31.190 | 120.001 | 17.372 | 26.053 | 98.66% |
| 09 | 18.774 | 60.014 | 25.088 | 33.794 | 119.629 | 19.001 | 28.834 | 97.33% |

Some launches showed a single long frame near the 106th render. In a separate
control with no game scene, a blank window also produced an 87 ms interval in
that range. On several board launches it happened in the menu before a game
was loaded. This locates a startup problem shared by different scenes. It
does not identify the cause. Other spikes happened later during play. Jobs
ran on a shared development machine with other Godot imports, test scenes and
tool checks active. These numbers include that contention. A stable 60 fps
on a target device still needs an isolated test there.

Use the gallery's Live runs table to compare the rows. The repeat switch also
shows any additional measurements with the same mission result. These include
exploratory reruns with the project's VSync setting for some first-hour games.

## Hour one

**02 · Relay Run.** The player has to track moving cargo with the mouse or right
stick while steering and jumping. Rewinding on the mint band prepares a stronger
pulse. The recorded route tags 34 carriers, opens three gates and jumps nine times.
The sky, skyline and first-person gloves carry most of the composition. The rail
corridor limits where the player can go. Try saving cells by changing lanes before
a gate. Check the last lock at full pace. An early unlock now lowers the final gate
so it cannot hide the core. Physical mouse sensitivity and stick comfort need
human testing.

**04 · Last Exit.** The truck and loose manifest provide competing objectives.
The filmed run takes the sidings and satisfies both. Separate mapped-input tests
won the pursuit with only 17 parcels and won the manifest with a gap just over
25 m. Try releasing a drift as the track straightens. The banked road, chassis,
moving traffic and boost jets all use the same path. The most useful next test
is whether a new driver can recognise both win conditions before the fork.

**05 · Missing Minutes.** The painted office lets one room carry the full
investigation. Godot places the dial hands, highlights, evidence, close-ups and
conversation over the [illustration](../../art_src/field_minutes.manifest.json).
It is a fixed view. The recorded solution uses 38 interactions. A separate
test with 198 mapped navigation and confirmation inputs found six clues in a
different order and recovered from five errors. Try collecting the cog first
and asking Pip about the clock before fixing the recorder. Check whether a
new player understands why the stamp is wrong without the Hint button.

## Hour two

**01 · Shift Change.** Choose who speaks and where to send the crew. Spending a
favour skips part of the investigation. The long route proves a forgery through
three hands-on checks. The recorded crew walked 89 metres and changed leaders
three times. Mouse and keyboard simulations exercised the dialogue and the
workstations separately. In 384 branching cases the crew got through the
east gate 160 times and the west gate 128 times. The other 96 correctly
denied entry. Try getting warned once, then switching negotiators.
Check whether the tradeoff of taking a debt is clear. A lasting consequence
would need a connection to campaign state.

**03 · Cloudbreak.** Two different victories share a turn queue. Three Links per
crew member free Daystar while leaving it alive. Striking can win outright.
The recorded party chose 28 commands including five covers. Turns wait for a
decision. The timed second tap changes the result. Test how readily a new
player recognises which ally to protect and how a successful Link changes the
order. For a demanding rematch, select Flare before the first move and
protect the character with the most charge from Siphon.

**10 · Air Mail.** The delivery path divides 24 rings into three districts.
The pilot made every centre and took all six gold forks. Try completing a run
with ordinary turns and braking assist before committing to the faster line.
Precision rolls create a second goal for a return trip. See how the moving
camera affects depth judgements on the approach to a split. After the last gold
fork, brake briefly or bank right early if the final gate feels out of reach.

## Hour three

**06 · Silent Manifest.** The lift gets Rivet upstairs fast and draws a guard.
A duct lets a careful player slip through quietly. The pilot crosses three
decks, walks 109 m, throws four chimes and brings back two records. An alternate
test using simulated mouse and keyboard events took the duct, picked up the waybill first and
finished in 50.22 seconds without an alarm. A separate mapped controller
route took 54.73 seconds and also avoided all alarms. The recovery test
broke sight after a report and escaped in 59.92 seconds. Try making a guard
investigate the far side of the stack and changing direction behind cover. Watch for
moments when a click on a high crate could be mistaken for an order to walk
onto the floor behind it.

**07 · Switchyard.** There are several ways across the water. Stay high
for springs and crane throws. Drop onto the train for a riskier route.
The filmed crossing uses 23 jumps, five springs and 11 swings. It covers
243 m without losing a heart. Try missing a platform to find the last
checkpoint and spending three cells on an air jump to recover. Each fresh
train seal restores one missing heart or up to three cells. The alternative
controller route collected all five seals in 66.68 seconds. On 160 charged
jumps buffered shortly before landing the original controls spent all
three cells every time. The new landing check saved them in all 160.

The first direct run averaged **34.194 fps** with 792 of 2,266 intervals
at least 25 ms. A second run from the board averaged 46.717 fps. A short
probe of the slow part showed that drawing tiny spray circles was expensive
even when the water was offscreen. We skipped hidden spray, drew the tiny
droplets as quads and cached HUD work. Draw calls in that probe fell from
982 to 242. The agent's subsequent full crossing averaged 60.028 fps with
three intervals of 25 ms or longer. The position and action trace matched for
all 3,860 ticks. Across 95 pairs of captures the proportion of RGB pixels
that changed averaged 0.035%. The integrated run, including hitches, is
in the table above.

**09 · Rewire.** The next move is visible so the player can weigh damage
against a block, a reflection or a repair. Open the deck before the first
move to choose the Red-eye rematch. The first unused card carries over, the
dealer hits harder and the timing window shrinks. In eight turns the pilot played
17 cards, drafted three and won on nine health. The Vault Key offers a
different win condition. Try drafting it after turn two and breaking all
three locks. A second test won the night game that way in 38.1 seconds,
with the dealer still on 56 health. Watch whether the timing bonus makes
players rush a decision that has no time limit. Replaying all 55 pilot
decisions via mouse, keyboard, pad and mixed input events reproduced the
state of all 4,347 ticks on all four paths. These were synthetic events. Physical pad feel still needs a
player test.
