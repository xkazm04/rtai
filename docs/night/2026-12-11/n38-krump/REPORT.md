# n38 KRUMP report (General Krump, branch `n38-krump`, 00:20-08:40)

The director saved this report; the harness refuses report files from sub-agents. The lane closed once at 06:30, was sent back, and closed again at 08:40. The journal is beside this file.

## Design note
The problems I read in the suit's code:
- Every blow froze its aim on the tell's first tick, and the body never moved through a tell.
- The walk was a straight line at one speed.
- No blow had a pose of its own.
- A blade into a tell always landed, so trading paid as well as defending.

Rejected: shorter tells; a shared tracking layer (the x-react lane's job); damage factors (tried, dropped in c4); hyper-armour built on hp refunds.

Chosen: the suit's own body, with generated poses that are the tells, its own weighted walk and tell behaviour, and defence as the only way in from the front. All of it is in Krump's folder and under `--boss-brain`.

## How the fight plays now, zones off
**Gap 1:**
- Every suit blow has a pose:
  - cocked fist: jab, cross;
  - arm flung wide: backhand;
  - raised sole: stomp, now readable from behind too;
  - bellow: megaphone, airstrike;
  - brace: shield charge.
- The blows show as punch, sweep and slam; a break or a stagger shows the stagger pose.
- The general has wind-ups: sabre raised, point crouch, pistol aimed.
- The airstrike is told by a falling shell over a darkening shadow.
- No Krump mark is drawn on the floor any more.

**Gap 2:**
- The weighted walk cuts off, changes gear and keeps clear of cover.
- Fist tells track and step in until a later lock. The backhand and megaphone turn until they lock (0.25 / 0.6 s before the blow).
- A Rivet wedged out of sight is hunted round the cover.

**Gap 4:**
- The medal turns blades through each blow, with a clang.
- A parried cross or backhand, or a stomp slipped by a calm roll in front of the suit, knocks it down for 1.4 s.
- Every parry, the suit's and the general's, leaves no blow of his for 0.6 s; a stagger adds 0.6 s.
- A landed suit blow throws Rivet out of reach, so a missed read costs time, not extra damage.
- The held slam: for a Rivet who has not swung a blade for 2 s and is rolling in front of the suit, the stomp stays up 0.3 s longer. His invulnerable frames run out before it lands.
- The general bats a point-blank gun aside.
- Human-bot deaths are now fist strings; the stomp lands 6 of 29 times.

**Still weak:**
- One human-bot seed runs 78.6 s.
- The kiter dies 4-5 times a fight.
- Nobody has played it.

## Numbers (all flags on, 180 s cap; base 4b54d4c75)
| bot | downed | ttk s | taken | deaths |
|---|---|---|---|---|
| human bot s1-6 | 6/6 -> 6/6 | 53.2 -> 63.4 | 129 -> 133 | 4 -> 5 |
| perfect duel bot s1-6 | 6/6 -> 6/6 | 65.2 -> **55.1** | 18.8 -> 17.5 | 0 -> 0 |
| hug | 2/2 -> **0/4** | 156 -> - | 238.5 -> 372 | 2.5 -> 4.75 a fight |
| kite s1-2 | 0/2 -> 0/2 | - | 210 -> 292.5 | 8 -> 9 |
| orbit s1-2 | 0/2 -> 0/2 | - | 213.5 -> 202.5 | 7 -> 7 |

The perfect defender now wins 8.3 s faster than the human bot; at the base it was 8.4 s slower. Ten seeds, c9 build: human bot 62.3 s / 140 hp / 9 deaths, perfect bot 57.8 s / 25 hp / 0 (base 55.3 / 133 / 8 and 63.7 / 18.7 / 0). Evidence: `evidence/bosses/n38-final-krump.json`, `n38-c9-krump.json`, `n38-c10-krump.json`, `n38-final10-krump.json`.

## Commits
- 5a6c21d51 c1: the suit's body and tells, zones-off marks, weighted walk, tracked fist tells, gun-bat
- a4f1c97d8 c2: the stagger; the gun-bat on the shot count
- 0f493907f c3: clear of cover; backhand tell
- 47ce49eeb c4: no damage factor; charge brace
- 5861f710c c5: the medal
- 0e7c39cf6 c6: the led blows turn until they lock
- 262b300be c7: the general's wind-ups; the wedged-Rivet hunt
- f4b1b4bf5 c8: airstrike shell tell
- a0fa5d724 c9: parry and stagger beats, the throw, the held slam, the new away stomp cell
- d76122959 c10: the parry beat on foot

Dropped:
- The 1.5x stagger factor (fights fell to 46 s).
- The medal always up, and up through the breath.
- A 0.4 s megaphone lock.
- The held slam for any roller (it caught the perfect bot).
- A route for the wedged bot.

## Shared edits, flags, status
- No shared code edited. The throw reuses `BossKnock` through Krump's own rows. No `bosses.json`, tools or flag changes.
- Brain off is identical to the base; no digest moved.
- Unit 6563 passed, 3 known DLL failures, 2 skipped (c9); the Krump tests on c10 144/144.
- Scenarios 71/71 (c9), plus the 37 that c10 reaches.
- Lint 22/22.
- Art: 6 of 10 images.

## Takes (gtai-masters/n38/krump, frames.json lists 19)
final_full_fight_humanbot_s3_40ppm.mp4, c1_suit_before_after_humanbot_s1.mp4, c9_stomp_lands_and_throws_humanbot_s1.mp4, c2_stomp_slipped_reel_humanbot_s2.mp4, c5_jab_tell_clang_64ppm.mp4, c7_general_windups_before_after_s2.mp4, c9_away_stomp_cell_before_after.png.

## Calls for the owner
1. Is being thrown clear on a missed read the right price? Keep and play it.
2. The kiter dies 4-5 times a fight. Accept unless it feels unfair.
3. The held slam targets only a pure gunner. Keep it narrow.

## Next
- A play pass: is the 0.25 s fist lock readable, and do the throw and the clang feel fair?
- Human-bot seed 1 (78.6 s).
- Move `stance.most` into the duel rows (needs a shared hook).
