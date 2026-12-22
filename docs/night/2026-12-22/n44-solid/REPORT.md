# n44 solid: street enemies are solid to Rivet (`--solid-n44`, off by default)

**Against main**
1. Rivet no longer stands inside a living street enemy: 12.2 % of fight ticks before, 0.2 % now.
2. A cop in his way is shouldered aside, a robot is walked round without letting go of the stick, a
   sprint knocks a man down. Today he pushes the cop along in front of him and stops dead at the robot.
3. A ring of six against a wall no longer holds him: he rolls out in 0.8 s or shoulders out in 1.2 s.
   On main neither a roll nor 2.5 s of pushing gets him out.

**It costs some safety.** In the wave fights he takes 5 % more hits a minute, in the city melee about 15 %
more, and he died in 14 of 24 wave runs against 11. I did not tune anything to hide that.

**The prologue keeps today's contact.** `--solid-n44=on` is street fights only; `=all` turns it on in the
prologue's stages too.

**The brief's premise was half right.** Bodies did collide on main, but as circles smaller than the
drawn figures, so an enemy looked to be inside him. The trap was real, and was there before this lane.

## What landed

- `886cc00fe` the contact itself: sizes, shoulder, going round, tackle, roll, with its tests
- `47ebf24ca` two turrets bolted down side by side no longer hold him between them
- `baf07e520` the prologue's switch, and a retry that never starts across the yard from the pistol
- `2f7509d5f` a swing no longer shoulders the man out of his own blade's way

**A roll goes through bodies, not between them.** While he cannot be hit he cannot be held. A roll that
only passes between bodies leaves a closed ring shut. It carries him on, 0.3 s at most, so it does not
end inside one.

**The rival that lost:** today's resolver with bigger circles and robots as robots. It scores as well on
"inside a body", but he sticks to every robot and both rings hold him, roll included.

## See it

`node tools/dev/run.mjs dev/solid_bodies/solid_lab.tscn --windowed --any-flag --lab=ring_robots_roll --pick-view --run-n43=off --solid-n44=on`
(`off` for today; other cases: `ring_robots_walk`, `walk_winch`, `walk_man_side`, `sprint_man`)

Takes: `C:\Users\kazda\kiro\gtai-masters\n44\solid\`, five before/after pairs on the same seed and camera.

## Measured, off -> on

Wave bot, 24 fights, seeds 51-74, final code:

| inside a body | longest stay | time held | longest held | hits/min | hp/min | deaths |
|---|---|---|---|---|---|---|
| 12.2 -> 0.17 % | 349 -> 33 ticks | 1.6 -> 2.7 % | 97 -> 80 ticks | 27.1 -> 28.4 | 129 -> 137 | 11 -> 14 |

- "Inside" is more than 5 cm inside the size a body has at its feet. Ticks of a roll in which he cannot
  be hit are left out (about 0.5 % of the fight).
- **Time held went up, it did not go down.** The long holds are the bot walking at the very robot it
  means to hit, or a snapper has bitten him, which roots him by design.
- Deaths: five seeds died only with it on, two only with it off. Too few to call on their own.
- Six fights that he cannot die in and six against claw robots gave the same picture before the last
  change (journal, cycle 2). They were not run again.
- Hunt (`fuzz.mjs hunt --minutes=4 --seed=1`): 0 faults off, 0 on, also before the last change.

## The prologue

**Cause.** Seeds 103, 174 and 108 are one loop. After a death he is put back where he stood when the
ranged fight began; the pistol stays where a cop fell in the first fight. In 103 and 174 (the same run
twice) the two are 58 m apart, in 108 13 m. He walks to it unarmed and the rifles kill him on the way,
every time. 131 is something else: the bot jams on a corner on its way to the pistol, and a player can
walk out of there.

**Main can reach that state.** With the flag off, but his start and the pistol put where the bad runs had
them, 103 never ends (11 deaths), 131 jams on the same corner, and 108 dies twice and then wins. Main did
not get there by itself in 120 seeds.

**The fix is small and general, in the checkpoint:** a retry that would start over 8 m from the pistol
starts 3.6 m from it. It works only with `=all`, so main plays as before.

Bot, `=off` against `=all`:

| | 80 paired seeds (100-179) | 40 fresh seeds (180-219) |
|---|---|---|
| never end | 0 -> 1 (131, the bot's jam; it was 4) | 0 -> 0 |
| runs with a death | 4 -> 13 | 4 -> 4 |
| mean length of the runs that end | 10407 -> 10458 ticks | 10574 -> 10674 |

The loop is gone. The prologue is still harder on the bot with `=all`, so off there is the right default.

## The chainsaw (`rivet_city_melee`)

**It was a real fault in the contact, but not the one the scenario shows.** On the scenario's one seed the
saw is drawn while nobody is near, so it kills nobody: that is chance. Over 36 seeds of the same fight it
kills as many men with the contact on (122) as off (123).

But each kill took longer. Men did not stand off its reach: Rivet's own lunge shouldered the man sideways,
out of the teeth. Now a swing pushes a man straight back.

| 24 fresh seeds | main | contact before | contact now |
|---|---|---|---|
| ticks near a man per saw kill | 26 | 36 | 30 |
| hits Rivet takes, 12 min | 260 | 313 | 298 |

About half the loss is back. I think the rest is that he now stands at a man's edge and not in him; I have
not proved that.

## Checks

- **Flag really on** (kind `arm`, default `on`), final code: all 52 scenarios run, 50 pass. The two that fail:
  - `rivet_city_melee`: no saw kill on its seed, above. It needs another seed or a longer fight.
  - `quest1_input`: only the pinned hash moves; the run has the same length, 49 kills, 0 deaths, same pay.
    It stops at its first pin, so its second one was not judged.
- `prologue_pilot`, `prologue_checkpoint` and `prologue_handover` pass with the flag on and today's pins.
- **Flag off**, row set back: the nine scenarios that the follow-up can reach pass (the three prologue ones, `quest1_input`,
  `rivet_city_melee`, `rivet_claw`, `arena_pit`, `moves_street`, `moves_replay`); lint 23 of 23; the 13 tests of this lane
  pass. All 52 scenarios and the 4802 unit tests passed before the follow-up; they were not all run again.
- **At promotion:** a new pin for `quest1_input`, a new seed for `rivet_city_melee`, and
  `test_off_builds_nothing_and_a_ring_on_main_holds_him` asserts that the flag is off.

## Shared edits

- `boot/collect_call/collect_call_stage.gd`: hands `_collide` to `ArenaBodies.resolve` (one line)
- `boot/prologue/prologue_stage.gd`: the prologue asks for its own contact (one line)
- `boot/prologue/prologue_battle.gd`: `retry_at`, used only when the contact is there
- `features/combat/combat_arena.gd`: the `solid` field and its state (three lines)
- `features/player/player_motion_dash.gd`: a dash leaves street enemies to the new step; bosses as before
- `features/bodies/arena_bodies.gd`: hands street enemies over; bosses keep the old rule
- `data/tables/launch_flags.json`: own row only, the value `all`

## Calls for the owner

1. **Switch it on in street fights, leave the prologue off?** I recommend that, with the pins above.
2. **A sprint floors any man for 1.4 s. Keep it?** I recommend to keep it. The wave bot floors 0.4 men a
   minute, and men are down 0.1 % of their time in the fight. A bot that only sprints at the nearest man
   floors 9.8 a minute; men are down 2.6 % of their time, and somebody is down in 12 % of the fight. Over
   12 fights that won it little: 70 waves against 65, 7 deaths against 8.
3. **Take the checkpoint fix on main as well?** Main can fall into the same loop, though it did not in 120
   seeds. It would move the pins of any run that dies there.

## Still weak

- He takes more hits, above. In the city melee they are all rifle rounds.
- A cop who is shouldered aside slides on his feet. There is no stumble drawn.
- Two bolted turrets are walked round only after a third of a second of pushing.
- The big claw robots' arms still overlap him in the picture; only their feet are solid.
- It has not been played together with the other lanes' flags on.
