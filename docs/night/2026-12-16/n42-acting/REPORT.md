# N42 C · Read the living cast

> This report describes the pre-promotion tests. [Night 42 now ships by default](../N42_INTEGRATION.md). Use `--n42=off` to compare with the earlier profile.

16 December 2026 · n42-acting · base 61cede7fc · C8 at d41153cf7 · tooling at 7e21928f5

**The experiment remains off by default. Human recognition is pending.**
For an unspoiled trial, open only `M/review-moving/review.html` before reading further.
`M/` means `C:/Users/kazda/kiro/gtai/build/n42-masters/acting/`. This is a local evidence archive outside git.
`A/` means `C:/Users/kazda/kiro/gtai/build/n42-masters/motion/`.
`F/` means `C:/Users/kazda/kiro/gtai/build/n42-masters/finales/`.

## Recommendation

Keep the held officer and the earlier release corrections behind `--acting-n42=on`. Evaluate the first step with contact enabled. In particular, compare the still patrol at studio frame 425 and the thug at 435–436. The patrol now waits with both boots under the hips. The thug's hand still snaps forward on contact. In the pilot, both agent reviewers confused the contractor's path with the gunner's. Keep the existing recognition waivers open.

| Final check | Observed result |
| --- | --- |
| [Release timing](#final-studio-matrix) | 62 of 62 contractor and 62 of 62 gunner drawings aligned with the action tick. |
| [Living to falling](#final-studio-matrix) | All 351 staged transfers retained the drawing. Overhead bodies moved up to 9.84 px on the first frame. |
| [Residual movement](#where-the-arm-still-snaps) | At 55° the side reach still moves the cuff about 70 px in one tick. |
| [Small display](#small-display-check-on-the-final-version) | The warning lights in both views. The 55° diagonal cue loses color contrast at 640 × 360. |
| [Recognition](#current-human-panel) | Zero human results. The contractor and gunner were the hardest to separate on anonymous paths in the first agent pilot. |

## Watch first

For the guided viewing order use `M/read/index.html`. Its first button opens the blind panel. The second opens the 2024-frame film at normal speed in `M/read/acting.mp4` with the full camera first and twelve paired crops. Left is earlier. Right uses the revision named above that crop. Native source links in each chapter retain the framing and timeline. Keep the archive together to navigate it offline. Playback, seeking, both source windows and the blind link passed a local Chrome check.

The masters are ordinary-speed H.264, 1280 × 720, 60 Hz and 32 px/m. Frame numbers are zero-based. Time in the arena can differ from session time during holds. The tick fields and actor IDs in the observer take precedence over a start offset.

| Watch | What to look for |
| --- | --- |
| `M/{clean,latest}/claw6.mp4` | Unscripted rain, expert seed 6 from session tick 10900, 6 s. Thug 69 clears its neighbors in wave 7. The old reach at frame 138 precedes contact by 24 ticks. At frame 162 the new hand opens on arena tick 11061, closes at 164 and withdraws at 167. |
| `M/{clean,blend1}/mixed6.mp4` | Same expert run from 8830, 19 s. Compare the gunner at frame 557 and watch the sentry and newer machines nearby. |
| `M/{clean,standing}/wall1.mp4` | Average seed 1 from 3500, 14 s. Contractor 49 is partly hidden by the van. Contractor 42 can act again after a flinch. |
| `M/{clean,blend1}/rain11.mp4` | First three waves of the shared average seed 11, rain. The complete 3748 encoded frames match on the observed gameplay fields and camera, digest prefix bb0852c5. |
| `M/{clean,blend1}/brace9.mp4` | Scripted player input, real street and enemy responses. Officers 15 and 24 lose the ambulance at tick 1550, frame 145. Existing brace poses own the cover. Watch the separate releases at 159 and 163. |
| `M/{clean,joint}/lab55.mp4`, `M/{clean,joint}/lab70.mp4` | Staged all-cast marks, eight directions, dark pavement and daylight. Compare the grounded step at frame 559, the contractor at 682 and the frontal reach at 1156. Inspect the remaining lateral jump around 436. |

## Comparison design

Promoted main was 61cede7fc. The first probe at 54fe0bd35 adds a studio and observer with no runtime change. Controls use the ordinary launch profile. A temporary copy of the director's post-draw observer supplied the natural traces, including pre-roll. Pair reports start at the encoded window and end on the final movie frame. The adapter in `tools/acting_n42/pair.py` compares actor state, camera and timeline, omitting visual records, with a stricter whole-record comparison for idle and boss waves. Its release audit checks the designated painted cell at the recorded shot tick for a card whose pivot lies within the safe screen area. This allows for the camera, but a vehicle or another actor can still obscure the card. The digest covers fields observed by this probe. Replay determinism remains a separate integration check.

`--acting-n42=shape` changes the body's proportions and resting line. `--acting-n42=timing` changes the sequence of drawings and the timing of the weight shift. `--acting-n42=on` combines the two. The first four-way comparison used the same studio and exact street window, with neither contact nor AI changes. Here `clean`, `silhouette`, `timing` and `blend1` refer to the first study. The later `joint` capture uses preview e34573d3f with contact, acting and finales enabled. AI is off in this studio comparison.

| Study | Human distance 55° / 70° | Robot distance 55° / 70° | Patrol pixels from act to recovery 55° / 70° | Mixed street releases on tick, contractor / gunner |
| --- | --- | --- | --- | --- |
| Clean | .466 / .396 | .624 / .647 | 0 / 0 | 0 of 15 / 0 of 5 |
| Shape | .521 / .428 | .634 / .651 | 0 / 0 | 0 of 15 / 0 of 5 |
| Timing | .464 / .404 | .628 / .651 | 327 / 307.5 | 15 of 15 / 5 of 5 |
| Both, first pass | .522 / .430 | .637 / .653 | 181 / 160 | 15 of 15 / 5 of 5 |
| Joint studio | .507 / .438 | .614 / .621 | 273.5 / 188 | Separate natural test below |
| C7 studio with A and D | .507 / .439 | .614 / .621 | 194.5 / 165 | Separate natural test below |

The shape-only study still painted a release away from its tick on 149 contractor and 12 gunner samples. Timing and the combined study cut both counts to zero in the same 1140 frames, digest prefix 44b0d7df. Timing alone barely changed the two human outlines. I kept both. The later grounded robot poses narrowed the measured separation of the two machines, especially at 70°. This is a residual risk for review.

The geometry ruler in `tools/acting_n42/measure.py` samples the live cell and transform at screen pixel centers, alpha ≥128, omitting particles, shaders, shadows and extra props. After aligning centers at the same scale, distance is one minus intersection over union. Each entry above averages the nine pose medians across eight headings. For the patrol, count changed silhouette pixels between local frames 76 and 81 and take the median over headings. A shifted outline can increase the count. Neither statistic measures identification. Source summaries are `M/{clean,silhouette,timing,blend1,joint,c7}/lab{55,70}-wide.json` and `M/{clean,silhouette,timing,blend1}/mixed6-pair.json`. Geometry includes the runner's extra trace sample on drain. No pose median uses it.

A final boundary check found that the original geometry probe clipped part of the thug's reach at 55°. The hand reaches 125 px sideways. The first probe extended only 100 px either side of the actor. In the clean take it clipped 162 frames, including ten of the sampled poses. I widened the measurement to 144 px each side, made it reject a silhouette at the edge and repeated the comparisons. The clean machine distance changed from .621 to .624, and the first combined distance from .634 to .637. The movies and panel used their own bounds. The table uses the corrected geometry. See `M/rise/ruler/bounds.json` for the diagnostic.

## Performance choices

The guard in `project/features/arena/street_performance.gd` runs only on ordinary active Gauntlet waves. It yields to a broken stance, a close strike, a hidden actor and the equipped cover drawing. Existing boss waves and their adds, named variants, the warden and the stationary sentry keep their own presentation. A living pose restores its source before the next rig update. On death it leaves the exact visible drawing for the reaction owner. Identity follows the fighter through the near and far representations.

- The officer stays tall and narrow. The contractor carries the shoulders farther over a wider base. The mobile machines contrast forward weight with an upright chassis. The support metadata from contact supplies the local pivot when present. The flat view uses existing hat and workwear parts and opposes head, shoulder and pelvis rotation. Release restores shared parts on reuse.
- A true stop can use the authored resting drawing after four still ticks. Waiting against a wall also loads the pose. Seed 1 actor 49 actually pushed against a parked vehicle for 317 ticks from 3679. A visual change cannot release that route. The decision fix belongs to B.
- The second studio wind-up is interrupted at local frame 121. The original thug replayed the cancelled strike at 129 across all eight directions. Requiring evidence of a completed swing stopped it. A new action can also end a previous flinch. On the wall take, contractor releases improved from 0/4 through 3/4 to 4/4 after restoring the new action by tick 3563. See `M/{blend1,standing}/wall1-pair.json` and `M/standing/lab55-pair.json`.
- Registration keeps the contractor's shoulder aligned across the resting and action drawings. Narrowing a transparent cell margin removes a neighboring sliver without changing the source cell. The thug folds the hand for the last three ticks in profile, then opens on contact. Its frontal reach uses the midpoint of the shoes behind the claw. The final waiting stance settles onto the boot independently of the fold.

## Movement checks

`tools/acting_n42/steps.py` projects the centroid of the upper 15–50% of occupied height after subtracting the actor's ground motion. This measures sudden changes in the painted mass. Hands moving across a body can move that centroid with no torso travel. The windows are repeated eight times at each pitch. For the contractor and both machines the first step is measured at local frames 18–24 and the first step after a hit at 139–145.

| Largest upper shift, px | Clean 55° / 70° | C4 alone 55° / 70° | Joint 55° / 70° |
| --- | --- | --- | --- |
| Contractor cue, frames 91–106 | 18.4 / 9.1 | 5.1 / 5.2 | 5.1 / 5.2 |
| Contractor first step | 25.2 / 31.9 | 28.2 / 29.4 | 9.9 / 8.1 |
| Contractor leaving the hit | 39.1 / 26.4 | 40.4 / 26.8 | 11.8 / 10.3 |
| Thug first step | 45.0 / 52.9 | 30.9 / 24.0 | 9.2 / 5.6 |
| Thug arm sweep, frames 70–87 | 36.9 / 18.0 | 61.6 / 28.9 | 30.6 / 17.6 |
| Gunner first step | 27.2 / 27.3 | 21.5 / 26.6 | 11.6 / 10.4 |
| Patrol leaving the hit | 10.8 / 20.4 | 10.5 / 20.6 | 4.8 / 4.5 |

The large first-step gains came with A's contact solver. **The 55° contractor step regressed with C4 alone**, especially frame 682 on leaving the hit. The old support marks misplaced the working boot. Use the combined comparison for the shared recommendation and the C-only numbers above for the risk of testing the flags separately.

The thug arm was visibly worse through C4. A matched comparison against `M/solver9/lab55.mp4` isolated the failure even with contact. Folding earlier reduced the 61.6 px peak to 30.6 at frame 616. The cost is a newly visible 24.1 px move at frame 973. At 70° that earlier move is now the largest in the arc, 17.6 px. A first attempt to register the waiting foot also moved the next first step from 9.2 to 13.0 px at 55° and from 5.6 to 8.9 px at 70°. Keeping the rest separate from the fold brought both back. See `M/{clean,register,solver9,solver10,joint}/lab{55,70}-upper.json`.

## Last living frame

The tests use `project/dev/cast/acting_lab.gd` and `project/dev/cast/acting_trace.gd` with the actual arena damage path and a post-draw observer. Studio positions, headings, cues, interruptions and lethal ticks are scripted. This study checks transfer. D's street runs own the evidence for which reactions occur naturally.

The nine last living samples are idle 14, walk 34, lock 74, act 76, recover 81, interrupted cue 120, hit 123, leaving the hit 139 and first step 144. The lethal event is one frame later in each separate film. The interrupted-cue cut tests the drawing just before the interruption. The first attempt used the real street curb map while the studio was elsewhere, which pulled the dead pose thousands of pixels away. I excluded those early takes and gave only the lethal studio a matching road. The valid controls are in `M/prior/`.

- `M/joint/transitions.csv` checks all 13 actors in each of 27 movies. All 351 changed owners once, had an event count of 0, 1, 1 around the cut and retained the visible drawing. The 234 tilted cards also retained the exact basis, origin, source cell, mirror, offset and any cropped region. D checked six further side cases including the mirrored crop at both pitches, for example `F/region/contractor-right-55.png`.
- The flat view retained 36 one-card prints and 81 multi-part sets by sheet, frame, mirror and offset. Flat bodies already move on the first reaction frame. Their transforms need separate review. The extra instrumentation used by `tools/acting_n42/handoff.py` is archived in `M/joint/instrumentation/`.
- **The first flat idle transfer exposed four detached feet.** During frames 1–8 and 1–17 the left and right machine soles started a return from the old rig origin, up to 3412 px from their host in this isolated studio. The same defect occurs in the unchanged baseline and the first flat revision. Counting visible nodes missed it. The audit now flags an endpoint more than three metres from its simulated mark as well as a missing hand or foot.
- At ae17a80c4 the first flat pose seats both feet on the new world mark. The first prototype posed the hands a frame before receiving the current action. Moving this setup after the rig feed fixed the first print. Across `M/{clean,ready}/top.mp4` the count of endpoints beyond 96 px fell from 100 to zero with matching gameplay and camera over 1440 frames. `M/ready/idle0.mp4` is the C-only replacement for that transfer.

## Direction and contact

A second look at the wall encounter revealed a false turn. On the first fresh action after the flinch, the swaying head selected columns 3, 2, 3 and 2 even though the actor kept facing left. At 23d0faf14 the renewed action uses the fighter's current direction. The visible hand can move, but no longer turns the full body a whole octant. In `M/{standing,facing}/wall1.mp4`, frames 69–72, the new sequence holds column 2. `M/{standing,facing}/wall1.json.actors.flicker.json` audits the whole observed run including pre-roll. In 360 contractor action ticks in view, four heading mismatches and two one-frame reversals fell to zero. `M/facing/wall1-pair.json` confirms all four releases aligned in the 840-frame movie with no extra release drawing. A stationary officer also now preserves any support already chosen by the contact solver.

## Coverage by group

- **Nine established.** Patrol, contractor, thug and gunner received distinct acting changes. Riot police, SWAT, rocket troopers and shield robots keep their specialist drawings and use the shared timing where supported. The stationary sentry keeps its own sweep and cue. The flat spawn fix includes it. The studio and lethal matrix include all nine. See the wave 6 sentry in `M/clean/mixed6.mp4` and the wave 9 shield carrier in `M/clean/shield9.mp4`, greedy expert seed 1 from 11940. The quest warden stayed in its own context.
- **Four newer machines.** In expert seed 6 with the promoted flags, wave 2 contains pouncers 26 and 27, wave 3 winch 39, wave 4 lobber 49 and wave 6 pouncers 66 and 68 with snapper 67. `M/clean/mixed6-roster.json` uses pre-roll as well as the film. `M/clean/without.mp4` is the isolated nine-kind control. The four remain a separate group pending their open checks. Deployment and register entries are unchanged.

## Independent review

Open `M/review-moving/review.html` locally and distribute that file by itself. A panel presents 12 shuffled clips, one example of each of the four roles in each of three formats. Two sets alternate pitch and direction. Paths are eight-second recordings of ordinary expert runs with nearby partners. Flat silhouettes reconstruct the recorded cell, alpha and motion. The color examples crop the native studio at play scale. The instructions and private scoring procedure are in `tools/acting_n42/panel/README.md`. Responses stay local.

**Human verdict pending.** The target is 20 independent judgments per role and format, with at least 80% correct for each. Unsure counts against the score. Neither an agent pilot nor geometry counts as a human judgment. The private scorer reports native and reduced playback separately under byScale. Size is measured on the clip at response time. A short browser window can reduce the size even on a desktop. The panel passed local playback and export checks in Chrome. Those answers were discarded.

For smaller play scale, `M/handheld/{step55,step70,street,crowd}.mp4` pairs 640 × 360 images inside 1280 × 720, control left and candidate right. The first two compare clean and joint studio. Street compares the isolated unscripted thug encounter before and at C4, crowd the mixed rainy fight before and in the first combined study. A patrol can be barely 25 px tall at this size. Dark overlapping figures remain difficult to distinguish.

### Shared street and independent diagnostics

The pilot in `M/review/review.html` uses four-role studio C5 with contact and finales at e34573d3f. Keep its scoring file separate from the current panel. Both reviewers were agents. Each classified one anonymous set from frame strips without the key. Neither session used the full playback protocol. Both got four of four silhouettes and four of four color clips right. The path results were two of four and one of four. Both called the contractor a gunner. The gunner was called a contractor once and a patrol once. The patrol was also called a contractor once. Both recognized the chasing thug. These are leads for testing, with a single sample per role and format for each reviewer. In the other direction, my independent motion comparison preferred A's revision on six pairs and tied the other three. See `M/review/private/{agent-pilot,director-pilot,contact-review}.csv`.

For the street comparison, preview a76140e53 with C7 uses identical B decisions on both sides. The earlier film has only B enabled. The second runs A+B+C+D. Watch `M/{mindonly,shared}/late6.mp4`, expert seed 6, rain, nine waves, from tick 10450. The 840-frame digest starts 0a7a9197. On the observed contractor releases the active drawing matched zero of ten before and ten of ten after. Extra release drawings outside the tick fell from 60 to zero. Five actors fall on the same tick at frame 663. Their labels obscure the bodies. A street trace can count the transfer there, but it does not demonstrate that a viewer could follow all five actors.

The same run overhead in `M/{mindonly,shared}/top6.mp4` spans 540 frames, digest 5ff99e3f. Of 2704 machine ankle samples, 93 started more than 96 px from the actor. The peak fell from 6921.6 to 32.7 px and zero exceeded the cutoff after the fix. IDs 60 and 61 enter outside the screen and 64 at its edge. The old feet are nodes marked visible in the tree. Some start entirely outside the viewport. The defect is a missing foot until it arrives. It need not appear as a long onscreen slide. A confirmed this independently in its own contact run.

## C7 control sweep

A second projected build combines C7 at 23d0faf14 with preview a76140e53. The studio enables contact, acting and finales. The 35 movies in `M/c7/checks.json` cover 13,089 frames, with 147,306 live actor samples. Every sampled live actor had one visible owner, valid cell and matching rig ID where present. The flat checker found all expected hands and feet. A visible owner here means visible in the tree. Other actors and effects can hide its pixels.

The 351 transfers in `M/c7/transitions.csv` all passed again. The 234 tilted copies kept the identical transform. Maximum origin movement on the first frame was 1.55 px for 36 flat card copies and 9.84 px for 81 flat multi-part transfers. Use `M/c7/instrumentation/` to reproduce the additional death fields. Paired gameplay reports are alongside the sources. The reduced motion runs use `calm55` and `calm70`, the interrupted turns use `turn55` and `turn70`, and `without` keeps the standard nine.

## Officer holding a step

Reviewer A spotted a patrol waiting with the front leg fully extended. The studio confirmed the source of the pose. A still cue holds row 0 of the eight-row walk. The earlier walking strip has a drawing with both boots under the hips. I kept its second row for a profile held at least five ticks, storing the real step and contact for departure. Front and rear keep their original art because the height difference at 70° was large. The first prototype flashed the new pose for two frames between a hit and the next step. The adopted version leaves room for that step through tick 23 after the hit.

The isolated C7 and first prototype films are in `M/{prestand,stand}/lab{55,70}.mp4`. Look at 65, 425 and 19. Across 562 changed frames at each pitch, the median occupied width in the bottom 18% fell from 27 to 13 px at 55° and 23 to 13 at 70°. Maximum vertical change at the lower edge was 2 px. Maximum upper centroid difference was 1.43 and 0.97 px. A independently checked the mirrored crops and reported no torso pop on the first step. In `M/{prestand,stand}/hold11.mp4`, 540 frames from tick 440, the same officer settles behind a parked vehicle around frames 195–345. The vehicle hides part of the figure. The two gameplay records matched, digest prefix a6c67d36. The wider trace including pre-roll had 461 on-screen warning samples with identical placement and timing. None of those occurred during the new held stance, so the warning needs an independent check.

The second prototype ran in preview 1def65756. See `M/stand2/`. Comparison with `M/c7/` includes A's newer warning registration. At first step and recovery, patrol upper peaks held at 2.61 and 4.77 px for 55°, 3.49 and 4.51 px for 70°. At 70° frame 981 the lower edge was 8 px higher than in the older combination. The feet overlap the upper rim of the shadow. The distinction between officer and contractor on the geometry proxy fell from .507 to .499 at 55°, .439 to .425 at 70°. With A's later registration active on both sides, the isolated comparison in `M/{bare,stand2}/lab{55,70}-wide.json` reads .503 to .499 and .441 to .425. I kept the improved stance and tested a second change to recover some separation.

For each of 728 staged warning frames facing away from the hidden rear angle, I checked the projected marker in the actual compressed film. At least five pixels in the eight-pixel square had red at least 180 and red minus .82 green minus .18 blue above 70 in 712 cases. Exactly the same frames passed in both combinations. At 70° frames 766 and 767 the small moving glint is visible despite missing the threshold. On both revisions the second cue starts one frame after the actor's counter on seven headings per pitch. Watch frames 459 and 460. No new missing warning was seen at the held stance switch. The five-pixel criterion uses the per-frame events. The raw overview counter also includes frames with just two bright pixels. The pixel reader and measurements are in `M/stand2/ruler/` and `M/stand2/lab{55,70}.warnings.json`.

Idle, lock, act, recovery and interrupted cue all use the alternate sheet in the first heading. I repeated those ten transfer movies. All 130 actors kept the exact drawing and transform through death, including 10 patrol starts with the alternate profile. See `M/stand2/transitions.csv`. The two 36-test runs passed the isolated and joint builds, `M/brace2.log` and `M/bracejoint.log`. I kept the second version for its steadier hold and the clean exit through recovery.

For the final choice I isolated the preceding solver change. I ran C7's three original callers on the same 1def65756 base as C8. The only inactive addition in this control was the uncalled stand class. See `M/{bare,stand2}/lab{55,70}.mp4` and `M/stand2/lab{55,70}-stance-bare.json`. Over the 550 changed frames per pitch, boot spread narrowed 31 to 13 and 29 to 13 px. Peak lower-edge movement attributable to C8 was 2 and 1 px, upper centroid change .80 and .98 px. The larger shift at frame 981 comes from fitting the warning support in advance. The human outline distance on the matched solver is .503 to .499 and .441 to .425. The two compressed frames at 766 and 767 had six bright pixels on the bare run and four on C8, below the five-pixel threshold, despite identical active eight-row pose, marker position, cell and transform before encoding. I kept d41153cf7 as the new control.

## New inputs after the freeze

The follow-up uses preview fa78b35f0 including the C8 pose and D's new center registration. `M/frozen/{lock55,lock70}.mp4` retain the first profile in both cases. The 26 copies in `M/frozen/transitions.csv` were exact. Studio cuts use contact, acting and finales. Natural runs below enable those three plus the new decisions unless marked otherwise.

I held seeds 2003, 2081, 2957 and 4079 aside until 18:10 Prague. Ordinary average runs use three waves and default picks. The expert runs use nine requested waves, wheel controls and greedy picks. I used the six-tick positions in `M/forecast/{2957,4079}/positions.json` only to select windows. The actual drawn camera determines the counts below. The count is simultaneous living actor origins inside an 8 px screen margin. It can include someone behind a car. All samples exclude the boss wave and its adds. Expert 2957 stops before wave 6.

| Window in `M/frozen/` | Start tick and length | Largest count in movie | Observation |
| --- | --- | --- | --- |
| `day2003.mp4` | 240, 12 s | 11 | Patrol 13 holds below the blue signal for frames 539–559. |
| `rain2081.mp4` | 1920, 17 s | 11 | Patrol 19 at the yellow vehicle holds from 10–52. |
| `pressure2957.mp4` | 2150, 11 s | 9 | Patrol 17 turns around the corner at 401–425. At 439–448 the boots are left of the shadow. |
| `crowd2957.mp4` | 5480, 12 s | 13 | Three contractors, four patrols and six other actors enter the frame in wave 4. No patrol adopts this held pose in the movie. |
| `hold4079.mp4` | 540, 11 s | 10 | Patrol 6 transfers from the existing car brace at 336 and has eight visible warning samples during a hold. Arms can look long in the old downward brace. |
| `peak4079.mp4` | 1800, 12 s | 13 | The second wave reaches 13 origins at frame 162. Patrol 18 warns just before release at 53–56. |
| `mixed4079.mp4` | 14850, 15 s | 11 | Wave 8 combines the four featured roles with a pair of sentries, pouncers and a winch. Patrol 82 holds briefly at 434–438. |

For the turn I sampled the lowest 18% of the actual alpha at screen scale. The nearest point to the projected foot at frame 439 was 6.5 px left and 3.5 px up. The leg was over the ground vertically and displaced sideways. A independently confirmed the discrepancy. In A's follow-up `A/live/balance2957.mp4` this same turn holds visibly closer to its mark, with the boots straddling the origin laterally. The frozen measurements retain the original behavior. A later direct comparison in `M/{frozen,latest}/pressure2957.mp4` on preview b24d3a5ba matched all 660 gameplay and camera samples. At frames 439–448 the nearest pixel went from 7.38 to 0.71 px from the mark, and the lateral mean from 13.0 to 0.6 px to its left. The upper X difference was just 0.52 px on frame 439. The new support keeps the closed stance under the head. See `M/{frozen,latest}/pressure2957-sole.json`.

The largest real crowd came from the earlier nine-wave greedy expert run, seed 1. I held the new decisions off for the exact encounter and left contact, acting and finales on. In `M/frozen/busiest1.mp4`, tick 10850 for 12 seconds, the camera contains 14 living origins at frame 193 in wave 8. The effect in the middle obscures the group. I used this case only to check density. Only one held patrol drawing appears in the filmed window, for three frames. The weather and light controls are the original defaults.

## Decision on the final pressure trial

I tested a slightly taller stance after the shoes came to rest. A first mathematical projection of 4% lift displaced the upper centroid by as much as 1.66 px in `hold4079`. I reduced it to 3.5%, limited it to the same three profile directions and spread the rise across seven simulation ticks. Reduced motion retains the previous held drawing without the rise. The comparison uses the same camera and actor timelines from the first freeze.

**Keep d41153cf7 (C8).** The pressure trial in `M/rise/` recovered little of the measured distinction. Human distance rose from .499 to .504 and .425 to .428. The price was small changes to a warning that was already readable. On the tilted studio holds, the median occupied height increased by one pixel. Maximum upper movement relative to C8 was 1.27 and 1.22 px, with a lower-edge difference of 0 and 1 px respectively. The same 712 of 728 staged warning frames passed the brightness test. The first step and departure from the hit held their previous peaks. At release, patrol upper movement rose from 7.50 to 7.77 px and from 6.74 to 6.97 px.

The movement reviewer received three randomized two-second pairs of native street crops in `M/choices/rise/index.html`. This was a separate agent check using frame strips, with answers locked before revealing the order. The reviewer weakly preferred C8 by the blue signal, tied the rainy wait and weakly preferred the trial on the approach to the parked vehicle. There was no consistent visible preference. The pilot responses, extraction windows and checks of each crop against the master are in `M/choices/private/{rise-read.csv,rise-pairs.json}`. The lowest luma PSNR over 720 crop frames was 41.01 dB.

Across the eight paired natural windows, all 6120 frames matched on the gameplay and camera digest. A card pivot inside the patrol check area counts as in view. This gave 27,995 samples, including 347 in the held drawing. The trial altered 332, including 23 with a warning. The marker came on and off on the same frames, and the lower edge stayed on the same pixel in the filmed comparison. Maximum upper displacement was 1.449 px. Including the repeated pre-roll raised the largest lower-edge difference to one pixel. See `M/rise/comparison.json`.

Among the 23 warnings, 22 passed the same brightness check in both films. In `M/{frozen,rise}/hold4079.mp4`, frame 649 around (909,188), the count fell from 17 to three red pixels. I can still see the dimmer mark. A compressed comparison cannot separate texture sampling from encoding. This uncertainty and the weak preferences favored the simpler pose. See `M/rise/hold4079-warning.json`. The unmerged trial, matching observers and analysis scripts remain in `M/rise/{source,instrumentation,ruler}/`.

A further ten studio cuts in `M/rise/transitions.csv` targeted the changed drawing at idle, lock, act, recovery and interruption, again at both pitches. All 130 transfers retained the same card and transform, including all 40 newer actors. These repeat cases count as a comparison only.

The trial also forced two corrections in the evidence tools. One gunner in `mixed4079` had a visible card before its first decision. That sample has no shot tick. The original comparison stopped there. The corrected probe keeps the frame for the actor and camera checks, explicitly counts the missing intent and omits that card from release scoring. There was no painted release on that sample. An incomplete decision with a state but no shot tick still fails the check. The other correction was the expanded geometry window described above.

## Changes to the blind review

The pilot drew two actors from seed 2 at ticks 12018 and 12048. One participant could see 450 ticks of the same encounter from two perspectives. The revised builder keeps both selected recordings, placing overlapping windows in distinct sets. If no such placement is possible it requests more source runs. In the first inspection of the original path samples, both contractors and gunners paused for at least two seconds below a half-pixel of travel per 100 ms. Their visual similarity during those pauses is consistent with the pilot confusion. The contractor and the gunner remain the priority for the path test. All eight selected windows and their activity observations are in `M/review/private/activity.csv`.

## Verification notes

I used the repository's Godot launcher, a fixed 60 Hz render step and 1280 × 720 output. On the combined build, repeat the first command without the last three switches under a different output filename for the control. On the isolated acting branch omit the other two lanes' switches. The standard staged input and blind-session scoring instructions are in `tools/acting_n42/panel/README.md`. The timing, boss exclusion and corrected projection tests are alongside the measurement scripts.

```powershell
node tools/film/take.mjs gauntlet --out=build/living6.mp4 --unit=tick --from=10900 --seconds=6 -- --seed=6 --bot=expert --waves=9 --sky-n39=rain --contact-n42=on --acting-n42=on --finales-n42=on
$env:GTAI_ACTING_BUILD = git rev-parse --short HEAD
$env:GTAI_ACTING_TRACE = Join-Path (Get-Location) 'build/lab55.jsonl'
node tools/film/take.mjs acting_lab --out=build/lab55.mp4 --frames=1440 --crf=13 -- --pitch=55 --ticks=1441 --contact-n42=on --acting-n42=on --finales-n42=on
Remove-Item Env:GTAI_ACTING_TRACE
Remove-Item Env:GTAI_ACTING_BUILD
python -I -B tools/acting_n42/measure.py build/lab55.jsonl --out=build/lab55-metrics.json
node tools/tests/run_unit.mjs --select=test_street_performance,test_street_parts,test_street_stance,test_street_orientation
```

The 70° studio uses `--pitch=70 --matte=day`. The four featured roles alone use `--four` for 720 frames. For the other variants use `--pitch=0` for overhead, `--turn` for interruptions, `--reduced-motion` for the quieter version and `--new-foes=off` for the nine established roles alone. A lethal cut uses `--cut=75` for the held cue, for example. The exact build, arguments and frame count of each take are in its trace header and log. The extra studio observer and its dependency hashes are in `M/final/instrumentation/`. It adds `.death` records to the normal traces for `tools/acting_n42/handoff.py`.

- The first additional cue observer wrote a generic array into a typed array and stopped. The replacement appends both coordinates directly. The first held-stance test also triggered two type warnings treated as parse errors. Only 28 tests had actually executed in `M/brace.log`. After correcting the test, all 36 ran and passed in `M/{brace2,bracejoint}.log`. The unmerged lift test brought the trial total to 37 in `M/rise.log`.
- Earlier isolated acting passed 28 checks in `M/isolated.log`. B's four regular-wave checks by themselves reported 934 ObjectDB instances, 118 resources and allocator pages at shutdown in `M/regular-alone.log`. The same checks and 28 acting tests passed together without those messages in `M/joint/tests.log` after B's lifecycle change at 39c7a49fc.
- The separate quest checks in `M/warden.log` passed nine tests. One allowlisted orphan in `test_prologue_warden_catch.gd` and shutdown messages for one CanvasItem, 211 ObjectDB instances, 52 resources and allocator pages remained on that build. The warden is outside this acting pass.
- The enemy register recheck in `M/register-final.log` reports 16 kinds, 17 waivers and zero issues. No deployment or waiver entries changed. All 14 measurement tests and nine panel tests passed in `M/{test-readers,test-panel}.log`.
- Two tool commits, b00ed0b6b and 2049b1b85, added the disjoint path assignment, separate rates by size, the wider projection and pre-intent reporting. Both hooks passed all 23 checks. The final C-only run at 2049b1b85 passed all 36 focused GUT cases. The final gameplay projection from b24d3a5ba passed all 40 including B's regular-wave guard. Neither output reported errors or orphans. See `M/{freeze-tests,freeze-combined}.log`.

## Current human panel

The final panel uses tilted studio b24d3a5ba with C8, contact and final reactions for the four visible roles. Its paths are recorded with all four branches active on the same gameplay revision. The source runs are nine-wave expert seeds 1, 2 and 3, greedy picks, wheel controls and rain, recorded in `M/forecast/{1,2,3}/runs/`. The builder verifies the requested 480-tick life, keeps the player and subject in view and excludes boss encounters. Seeds 1 and 2 alone produced enough distinct actors but no valid assignment without time overlap. The third recording gave two disjoint sets without screening for easy movements. No person has been scored.

The first rebuilt set, `M/review-final/review.html`, included one contractor stationary for all 80 samples. The player moved and ten action marks flashed while the subject stayed fixed. I preserved that set as a stationary control. For the requested moving dots, the final builder requires the subject to move at least one projected pixel away from the first position during the eight seconds. The same test applies to all four roles. It replaced just that recording. The substitute still has a 3.8 s pause. The two gunner samples have no flashes. The clips contain real variation in action and context, so the resulting rates will describe these examples. The panel ID to score is c58c0573ffe512627438. See `M/review-moving/private/activity.csv`.

The two staged clips `M/final/{four55,four70}.mp4` use the real renderer and directed actions. Each native color crop captures three seconds. The paired silhouette uses another heading. The mask excludes shadow, shader and impact layers. The private key and scoring folder stay separate. To reproduce this panel, pass `M/final/` and a new output directory to `tools/acting_n42/panel/assemble.mjs`, followed by the three expert tracks in ascending seed order. The helper chooses the source examples deterministically. Each participant's browser chooses a set and shuffles independently. The least margin around any of the eight foreground color crops is 25.95 px. The eight silhouette reconstructions fail the build if a shape meets an edge.

## Final playback and control sweep

A local Chrome test played both shuffled sets in full, exercising pause, replay and the anonymous export at 1280 × 720 and 390 × 844. It read both synthetic responses into the private scorer and discarded them. At phone size the 640 × 400 path fit at about 367 × 229, and both the 352 × 240 silhouette and 256 × 200 color example retained native size. A separate 960 × 540 check displayed the path at 406 × 254. See `M/review-moving/private/{test-play,test-fit}.txt`. The control and current panels use different keys. Keep only the current panel's real responses together.

For inspection after the blind review, `M/read/compare.html` opens at frame 425. Click **Abrupt reach**, then **+1**, for the strongest remaining jump. The controls select all 13 actors, eight headings and the two interrupted turns with four starting directions each. There are seven scene choices including normal, reduced and overhead. Each side is a window onto the original clip with no extra interpolation. The paused timeline test checked all 91 actor and scene combinations, and the browser's decoded presentation times matched all 67 frame pairs sampled separately. Side-by-side playback uses separate clocks with drift correction. Use the single reel for the exact A/B playback timing.

The first version of the inspector used 214 px of height. A foreground check found 27 clipped reach frames in the 70° revision, plus clips of the snapper overhead. The 236 px tilted and 272 px overhead windows now leave at least 8.3 px around each sampled card. No revised hand or foot endpoint fell outside its crop. The earlier overhead source still has 68 actor frames with a missing endpoint inside the window. These are the detached feet described above. No cropping adjustment can restore a foot originally outside the frame. See `M/final/ruler/{early-window,view-bounds}.json` and `M/final/ruler/{scope-check,scope-times}.txt`.

With the final game projection at b24d3a5ba, the same studio at 55° and 70° measures .498 and .426 for the human silhouettes, .614 and .621 for the two machines. Patrol recovery changes 171 and 130.5 pixels. The corresponding peak first-step upper movements are 3.62 and 3.49 px for patrol, 9.87 and 8.14 for contractor, 9.18 and 5.76 for thug, 11.60 and 10.42 for gunner. The 55° patrol first step grew one pixel from the earlier combined pose. On the warnings the same 712 of 728 frames passed the brightness threshold. The physical problem with the thug's arm persists. Its whole silhouette center jumps 32.5 px at frame 436, and its upper centroid peaks at 30.64 across the sweep at frame 616.

The four featured roles used the same cell, mirror and sheet in all 11,520 comparisons between normal and reduced motion. For a held drawing, the upper-center travel summed across the roles and directions at local frames 57–72 was 137.47 px at 55° and 127.32 px at 70°. Reduced motion brought those totals to 0.05 and 0.04 px without removing the cue. For the 496 same-cell impact samples between local frames 122 and 137 at each pitch, travel fell from 683.16 to 156.52 and from 619.10 to 159.88 px. Remaining movement includes the hit drawing itself. See `M/final/reduced.json` and `M/final/lab{55,70}-metrics.json`.

`M/latest/claw6-action.json` confirms that the revised sequence also survived the final combined street test. All 360 film frames match the earlier game and camera digest 81c99829. In `M/{clean,latest}/claw6.mp4` at frame 162 near (640,260), the player momentarily obscures the front of the chassis. The hand opens to the left of the player on the same tick as the hit. It was already out at frame 138 in the control. This natural comparison keeps B off to preserve the same moment.

## Playback integrity

I compared the central 636 × 550 native pixels on each side of the reel with the corresponding window of each master. The first chapter uses the full frame. All 3814 displayed window frames matched their source sequence with a minimum luma PSNR of 36.98 dB after conversion to the same display range. This checks that the encoded crops use the intended frames. A high score alone cannot establish that the motion reads clearly. See `M/read/{chapters,proof}.json` and `M/final/ruler/{reel_check.py,reel-sources.json}`.

## Final studio matrix

At b24d3a5ba, I repeated 37 studio films with A, C and D on. The 27 isolated lethal cuts compare against `M/prior/`. The two four-role films compare against `M/stand2/` to retain the same marks. The other eight use `M/clean/`. These directed inputs test drawing and ownership, with AI disabled. The comparison observes all 14,529 encoded frames. See `M/final/{checks,checkpoint,visible,transfer_groups}.json` and `M/final/transitions.csv`.

- All 153,066 live actor samples had one owner with the expected identity. Of 108,738 established samples, 88,452 use cards and 20,286 have individual limbs. The other 44,328 are cards for the four newer machines. The smallest occupied projection held 626 pixels. No projection touched the sampling boundary or left the screen. No endpoint was missing or farther than 67.36 px from its ground point. These are geometry checks. Overlap, hands hidden by the body and backward-looking drawings still require visual inspection.
- Contractor and gunner matched all 62 of their release ticks each, with zero extra releases on card drawings. The overhead articulated versions have no comparable single action cell. The thug did not reach after a cancelled action.
- All 351 handoffs retained the visible print, the same actor ID and one death event. Each tilted set, 162 established and 72 newer, had exactly zero origin and basis change at the sampled precision. The overhead sets already start to move. The largest displacement was 9.84 px on the contractor's hit among the 81 multipart transfers and 1.85 px on the recovering lobber among the other 36. The studio mark itself advanced by up to 1.44 px on the lethal tick of a moving pose. Its simulation movement is separate from the printed origin.

### Last change to contact

Only the contact solver changed between b24d3a5ba and 719ab4cbd. I reran a natural reversal from expert seed 815 with five waves, rain, tilt 70°, from tick 1280 for 270 frames. Both runs enabled contact, acting and finales. The matched digest starts 56e396ce. In `M/{late-before,late-after}/pouncer815.mp4`, pouncer 27 is at (770,230). Between frames 204 and 205, ticks 1478 and 1479, it reverses on the same mirrored cell. Painted shoe travel after camera subtraction fell from 4.346 to less than .001 px. Upper travel held at 1.83 px. This check is independent of the contact metadata. See `M/{late-before,late-after}/pouncer815-steps.json` and `M/final/ruler/pouncer.py`.

### Where the arm still snaps

On the side profile I marked the head plate screw, shoulder socket, wrist cuff and two ankle pins directly on the four authored drawings. Marks are approximate to a few source pixels. The two mirrored profiles agree within .03 projected pixels on the same marks. In the 55° control, the early reach at frame 412 carries the cuff about 127 px and the shoulder about 36 px in a tick. The corrected timing without a folded intermediate pose in solver9 moved the same problem to 436. See `M/final/{reach-profile.csv,reach-source.json,ruler/reach_read.py}`.

In the final film the cuff advances about 54 px on frame 433 and 70 px on frame 436. The shoulder advances 27 px on contact. The two ankle pins move 11 and 13 px. Subtracting the nearer ankle, the cuff vector still changes about 60 px in one tick. At 70° the largest movement is at the fold, about 51 px. The 55° return at 441 also moves the cuff by 68 px. An offset on the entire drawing cannot close these gaps without moving the feet with it. For another pass I recommend an extra profile drawing between the folded and open arm. Retain the current warning and contact ticks.

### Blind media checks

The builder at 7e21928f5 reproduced `M/review-moving/review.html` and its private key byte for byte. The page has 2,699,614 bytes and SHA-256 prefix aa3adfd356c38dc5. Independent checks decoded all 24 embedded H.264 clips directly from the page. See `M/review-moving/private/{decoded-paths.json,decoded-bodies.json,path_frames.py,body_frames.py}`.

- All 640 path samples kept the subject and player visible. The yellow center agreed with the projection within 1.17 px. Every sampled flash matched the recording. The smallest maximum excursion from the start was 41.85 px. The diagnostic table originally displayed the endpoint distance in metres under a pixel heading. I corrected that column to use 32 px/m and rechecked all four saved tables. This affects neither the clips nor their selection.
- All 1440 binary silhouettes matched the independent inverse projection at the midpoint threshold, with at least 19 px to the edge of the frame. The 1440 color frames matched their source crops with minimum luma PSNR 45.46 dB.
- A third agent read one newly shuffled set of 12 as frame strips and matched all 12. The reader had heard the earlier discussion of flashes and movement. That context could distinguish contractor from gunner. Keep this diagnostic separate from both the earlier pilots and the human review. See `M/review-moving/private/agent-diagnostic.csv`.

The inventory in `M/read/checksums.json` covers the reel and 260 archived 1280 × 720, 60 Hz movie files across 23 directories, including repeats. It records individual hashes, rate, range and file size for 143,174 frames in total. It checks all 14 static links on the two inspection pages. I decoded every indexed movie and checked each timestamp against the 60 Hz sequence. All 143,174 frames returned in order with the original movie hashes intact. See `M/read/decode.json` and `M/final/ruler/frame_verify.py`. The director handles the integrated replay, reduced settings and performance acceptance runs.

### Small display check on the final version

Open `M/small/index.html` to switch between the six views or step through the warning. Offline playback and both narrow layouts passed in Chrome. The additional comparison `M/small/combined.mp4` stacks both staged views at 640 × 360 inside a 1280 × 720 movie. The upper pair is 55°, lower 70°. Clean is on the left and the final A+C+D projection on the right. All four run at the original 60 Hz. This tests reduction of the encoded artwork, with the same limits as the earlier handheld comparison.

At this size I counted two bright red pixels in a six-pixel square around the projected warning mark. The red and color difference cutoffs stayed the same as the full-size test. At 55°, 307 of 364 control samples passed and 292 of 364 revised samples passed. At 70° it went from 296 to 303. **The 55° diagonal warning is easier to miss at half size.** In the revised upper right around (864,126), none of frames 99–120 met both cutoffs. The bright center and the red margin are visible, but do not reach peak brightness and peak saturation in the same pixel.

Looking separately at the rise in red from the last unlit image to the next frame, all 14 second onsets in the revision gained at least 151 levels on one pixel. In the 55° example the center rose from 67 to 255 between frames 99 and 100. This confirms an onset, without establishing human legibility or cancelling the color concern. See `M/small/{glint.json,small_test.py}`.
