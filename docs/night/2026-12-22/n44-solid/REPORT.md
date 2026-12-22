# n44 solid: street enemies are solid to Rivet (`--solid-n44`, off by default)

**Against main**
1. Rivet no longer stands inside a living street enemy: 12.2 % of fight ticks before, 0.3 % now.
2. A cop in his way is shouldered aside, a robot is walked round without letting go of the stick, a
   sprint knocks a man down. Today he pushes the cop along in front of him and stops dead at the robot.
3. A ring of six against a wall no longer holds him: he rolls out in 0.8 s or shoulders out in 1.2 s.
   On main neither a roll nor 2.5 s of pushing gets him out.

**Not ready to switch on everywhere: the prologue gets harder.** Over 80 paired seeds of its bot, 4 runs
never end with it on (0 with it off), and 11 runs have a death (4 with it off). See "The prologue".

**The brief's premise was half right.** Bodies did collide on main, but as circles smaller than the
drawn figures, so an enemy looked to be inside him. The trap was real, and was there before this lane.

**Prediction:** inside a body under 1 % (held), a ring left in under a second (held for the roll, 0.8 s;
missed for walking, 1.2 s), hits a minute within 15 % (held, +6 % over 24 seeds).

## What landed

- `886cc00fe` the contact itself: sizes, shoulder, going round, tackle, roll, with its tests
- `47ebf24ca` two turrets bolted down side by side no longer hold him between them
- `300e6670a` whole-fight measurements and the hunt, in the journal

**A roll goes through bodies, not between them.** While he cannot be hit he cannot be held. A roll that
only passes between bodies leaves a closed ring shut. It carries him on, 0.3 s at most, so it does not
end inside one.

**The rival that lost:** today's resolver with bigger circles and robots as robots. It scores as well on
"inside a body", but he sticks to every robot and both rings hold him, roll included.
**Reverted:** nothing.

## See it

`node tools/dev/run.mjs dev/solid_bodies/solid_lab.tscn --windowed --any-flag --lab=ring_robots_roll --pick-view --run-n43=off --solid-n44=on`
(`off` for today; other cases: `ring_robots_walk`, `walk_winch`, `walk_man_side`, `sprint_man`)

Takes: `C:\Users\kazda\kiro\gtai-masters\n44\solid\`, five before/after pairs on the same seed and camera.

## Measured, off -> on

| | inside a body | longest stay | time held | longest held | hits/min | hp/min | deaths |
|---|---|---|---|---|---|---|---|
| wave bot, 24 fights, seeds 51-74 | 12.2 -> 0.27 % | 349 -> 71 ticks | 1.6 -> 3.1 % | 97 -> 128 ticks | 27.1 -> 28.9 | 129 -> 130 | 11 -> 13 |
| wave bot that cannot die, 6 fights, seeds 41-46 | 12.3 -> 0.28 % | 211 -> 43 | 3.3 -> 3.5 % | 102 -> 103 | 30.1 -> 27.6 | 121 -> 119 | - |
| claw robots, expert bot, 6 fights, seeds 31-36 | 16.1 -> 0.15 % | 56 -> 6 | 0.6 -> 2.1 % | 7 -> 18 | 18.4 -> 19.1 | 175 -> 165 | - |

- "Inside" is more than 5 cm inside the size a body has at its feet. Ticks of a roll in which he cannot
  be hit are left out (0.5 to 1 % of the fight).
- The longest stays are about 5 cm deep in a bolted turret.
- **Time held went up, it did not go down.** The long holds are the bot walking at the very robot it
  means to hit: it circles it (up to 2.8 m travelled while "held"), or a snapper has bitten him, which
  roots him by design.
- Deaths in the waves: 4 seeds died only with it on, 2 only with it off. Too few to call on their own,
  but they point the same way as the prologue.
- The crowd and wave fights ran with `--run-n43=off`, so the cast was the same on both sides.
- Hunt (`fuzz.mjs hunt --minutes=4 --seed=1`): 0 faults off (25.9 min of play), 0 on (26.2 min).

## The prologue (bot, seeds 100-179, off -> on)

| | off | on |
|---|---|---|
| runs that never end (18000 ticks) | 0 of 80 | 4 of 80 (seeds 103, 108, 131, 174) |
| runs with at least one death | 4 | 11 |
| mean length of the runs that end | 10407 ticks | 10222 |

Eight seeds die only with it on, one only with it off (sign test, p about 0.04). I traced two:

- **108, a death loop.** He starts the second fight far out in the west of the yard, is shot by the
  volley and dies; the checkpoint puts him back there and the bot does the same again, every 1112 ticks.
  No body touches him in that life. My reading is that the changed first fight ends in a worse place and
  the checkpoint keeps it. I have not shown that for the other seeds. 103 and 174 look alike (10 deaths
  each) and are not traced.
- **131, stuck alive.** The bot pushes into the corner of an obstacle on its way to the pistol; no body is
  near. From that spot the stick takes him out in 7 of 8 directions, so a player is not trapped.

I found this late, after the time for new work, and did not try a fix.

## Checks

- **Flag off:** unit 4802 passed, 0 failed, 3 skipped (`--changed=int-n44`); lint 23 of 23. Scenarios: all 52
  that the change reaches pass, in two runs: the first ran out of its 25 minutes at 36 on the loaded
  machine, the other 16 ran after it.
- **Flag on:** 19 scenarios run, 17 pass, 2 fail:
  - `prologue_pilot`: every pinned length and result moves, and `line_fire` seed 3 never ends.
  - `rivet_city_melee`: nine kills in 30 s with it off and with it on, but with it on none of them is by
    the chainsaw, which the scenario asks for. It reads as a changed fight, not a harder one.
  - The other 33 were **not** run with the flag on, among them `quest1_ohm`, `quest1_input`,
    `quest1_city_cover`, `arena_squad`, `brutality_kills` and `car_combat`.
- **The brief's way to switch a flag on does nothing** for tonight's rows: `default` counts only when `kind`
  is `arm`. My first flag-on pass, 31 green, was a flag-off run and is thrown away. Both must be set.
- **Digests:** none move with the flag off. With it on, `moves_street` moves and still replays identically.
- **At promotion:** `prologue_pilot` needs new pins, and `test_off_builds_nothing_and_a_ring_on_main_holds_him`
  asserts that the flag is off.
- Commits merge without a conflict with the other lanes' branches (the hook's check). It has not been
  played together with their flags on.

## Shared edits

- `boot/collect_call/collect_call_stage.gd`: hands `_collide` to `ArenaBodies.resolve` (one line)
- `features/combat/combat_arena.gd`: the `solid` field and its state (three lines)
- `features/player/player_motion_dash.gd`: a dash leaves street enemies to the new step; bosses as before
- `features/bodies/arena_bodies.gd`: hands street enemies over; bosses keep the old rule

## Calls for the owner

1. **Switch it on in street fights, not in the prologue yet?** I recommend that: the gain is in the
   waves. The prologue needs its own look first. It needs a small switch for the prologue, not built.
2. **A sprint now floors any man for 1.4 s**, as the city's rule already says. A player could use it as
   free crowd control. I did not measure how often it happens. I recommend to keep it and judge it by
   hand.

## Still weak

- The prologue, above.
- A cop who is shouldered aside slides on his feet. There is no stumble drawn.
- Two bolted turrets are walked round only after a third of a second of pushing.
- The big claw robots' arms still overlap him in the picture; only their feet are solid.
