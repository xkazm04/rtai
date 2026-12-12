# n38 lane KRONK: report (closed 08:20)

Branch `n38-kronk`, base 4b54d4c75, 29 commits, last 0654947d9 plus a journal typo fix. The journal is in `docs/night/2026-12-11/n38-kronk/JOURNAL.md`. Everything is under `--boss-brain`; the view art (legs, stomp pose, the Rivet silhouette behind him, the cultist hook) draws with the flag off too. Scenarios 71/71, no digest moved.

## Design note
His reach (the magnet lands 3.2-12 m out) meant he never had to move, so he read as a turret. His body was fixed through each slam (about 2.25 s). Every led row was locked on the tell's first tick (`BossBrain.idle` plus `aim_lock_at_windup`), so he lost runners because the code stopped looking. With the zones off, nothing told the "it stopped following, move now" moment.

Candidates:
1. The crane hunts: the ring follows Rivet at a capped speed and locks late; he walks and turns through his blows. Chosen.
2. Shrink his reach. Rejected: it turns him into a slow King.
3. Reactions once he is free. Built as the boss side of gap 4.

## Gap 2
- The slam ring hunts: it follows at 9 m/s with a lead and stops 0.7 s before the drop (0.85 s delayed slam, 0.55 s twin). The magnet hitches 3.2 m up with a clank, then drops. Turn back after the hitch and it misses.
- He drops a blow you escaped (1.5 m past reach before the lock) and moves on.
- The jab tracks until 0.3 s before it lands. The sweep keeps its n37 aim: tracking it made the kite bot eat 28 of 31.
- He walks at half pace through tells, turns in recovery, strains on a stuck magnet.
- Share of live time standing still: human bot 0.67 -> 0.33, kite about 0.8 -> 0.35.
- Reactions fire once he is free; latency 18 ticks -> 1. A reaction starts with his trunk snapping at Rivet.

## Gap 1
- The jab draws the claw straight back; the backhand winds it across his body.
- The stomp rears him up with the magnet hoisted (before, the magnet landed on his own feet).
- With the zones off, the storm lurch's ring and the pull's fan of rings are gone. Instead: a 0.35 s crouch leaning toward the landing, and a glowing magnet with field rings.
- Cultists draw their hook back through the tell.
- His own legs (5 generated images).
- Rivet behind him is drawn as an ink silhouette over a solid giant (before, the giant faded 55 %).

## Gap 4
- Poise: a free blade hit drains 0.6 of its damage from his stance (was 1.6), a parry 22 (was 14), a hit in the punish window 2.5 times that. Two parries break him.
- A parried blow makes him stumble 0.8 m back and reel for 0.8 s.
- A hit during the reel is a counter for 1.6x hp.
- The duel bot is now the fastest winner: 62.1 s against the human bot's 69.0 s (base 69.8 / 74.5); over 5 seeds 64.0 against 69.4.

## Numbers, base -> final
| bot | downed | ttk s | taken | deaths | reactions answered/missed | still |
|---|---|---|---|---|---|---|
| duel | 3/3 -> 3/3 (5/5) | 69.8 -> 62.1 (64.0) | 28.7 -> 29.4 | 0 -> 0 | 27/64 -> 49/53 | - -> 0.36 |
| humanduel | 3/3 -> 3/3 | 74.5 -> 69.0 (69.4) | 168.7 -> 161.0 | 3 -> 3 | 22/58 -> 52/61 | 0.67 -> 0.33 |
| hug | 2/2 -> 2/2 | 199.5 -> 210.4 | 425 -> 455 | 7 -> 8 | | 0.43 |
| kite | 1/2 -> 2/2 | 233.8 -> 229.0 | 245 -> 244 | 3 -> 3 | | 0.8 -> 0.36 |
| orbit | 2/2 -> 2/2 | 197.6 -> 212.4 | 187.5 -> 228.5 | 1 -> 2 | | 0.37 |

Calm stretches of 1-2 s are now the parry reels (by design).

## Commits
- 7fb274979, cacc61809 the magnet hunts and hitches; walks through tells; the `KronkStill` meter
- d49b53ba4 legs; backhand wind; zones-off; he answers once free
- 8136a005c poise
- bc8d491fc parry stagger; storm crouch tell
- 3279c5c3d, 569c334e0 Rivet silhouette behind him
- d1630a818 reaction snap; the sweep keeps its aim
- 9d57f412b hitch clank; strains on the stuck magnet
- a8defbd25 stomp body tell
- 2db9b9ffc he comes on through the pull and hurl
- 16f9892ca parry stumble
- d0834b41b counter 1.6x
- 4ef2aaa56 the shared turn test places its target in reach
- 3a17b29e1 cultist hook tell
- 21b0b1c18 a sprint seen mid-blow is let go; reaction misses by trigger

Reverted:
- Slam lock at 0.55 s (the human bot ate 14 of 26).
- Tracking the sweep.
- A 1.2 s reel.
- Armour while free: the hugger loses 0/2 but fights run 13 s longer.
- Fallback reaction rows.

## Shared edits
- `brain/boss_reactions.gd`: 4 lines of telemetry.
- `tests/unit/test_boss_turn.gd`: target at 5 m (was 10 m).
- `audio_cues.json`: the `kronk_hitch` row.
- `steam/ai-provenance`: 5 lines.

No flags. Unit 6545 passed, 3 known DLL failures; lint 22/22; no debt accepted.

## Takes (gtai-masters/n38/kronk)
a0_final_full_fight_humanbot_32ppm_zones_off.mp4, a1_before_after_humanbot_32ppm_same_seed.mp4, b4_slam_hunts_then_hitches_then_drops_kite_t700-763.png, b0_parry_then_reel_and_counters_duel_t845-905.png, b1_behind_him_ghost_before_left_solid_after_right_t444.png, b3_stomp_tell_before_top_after_bottom_t1595-1656.png.

## Calls for the owner
1. Is the hunting slam fair (0.7 s after the hitch)? Play it zones off; if it always finds you, lock at 0.8 s rather than slowing the ring.
2. Should hugging lose outright? Recommended: keep it expensive rather than forbidden, unless you want armour while free as a rule for all big bosses (+18 % fight length).
3. Defence pays, but the margin is small: about 5 s faster with far less damage. Judge the reel and the counter by hand.

## Next
- A play pass.
- Thin the clutter at his feet.
- Answer the remaining reaction misses (sprint, low hp).
- Check his framing with core's drawn height after the merge.
