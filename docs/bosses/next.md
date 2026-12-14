# Boss duels: what the next night is for

The owner's verdict on night n37 (2026-12-11): everything built is merged, every recommended
follow-up on the verdict page is approved for the next round, and the five gaps below are the
worst conceptual problems left. The gaps rank above any single follow-up: where a follow-up and a
gap pull different ways, the gap wins.

## The five gaps (owner, 2026-12-11)

1. **The zones do the telling, not the boss.** A player reads an attack from the coloured floor
   zone, not from the boss's body. Target: zones off by default; the boss's wind-up pose, footwork
   and pattern are the tell. A zone stays only as an accessibility or debug option. This needs
   attack poses on every boss sheet (King has none; Servo and the Krump suit are placeholders).
2. **The boss does not answer Rivet.** He starts an attack, re-aims late, often stands through to
   the end of a cooldown with no reaction, and loses a Rivet who runs elsewhere because his
   targeting lags. Target: he tracks Rivet during the wind-up until the strike locks (d8 still
   holds at the lock), cancels or turns a blow when Rivet leaves its reach, and never stands idle
   while Rivet is in reach or getting away. Measure: react ticks and standing-in-reach share
   against `humanduel` and `kite`, and in play.
3. **Close the open points the n37 reports name.** They go into the next run (list below).
4. **Defence has no value; constant offence wins.** Attacking and moving without stopping beats a
   boss, and some bosses can be locked by a stream of hits. Target:
   - without a good parry or dodge Rivet should often lose;
   - a perfectly timed parry or dodge opens a real window (stagger, guard break, a free follow-up
     strike, a counter that deals more) and is the fast way to win;
   - a boss shrugs off a stream: armour or poise that a stream wears down only slowly, a break-out
     shove or counter after N hits, no stun-lock.
   The bots that should lose are `hug` and an "always attack" pressure bot; the perfect `duel` bot
   should win fastest because it defends.
5. **Don't tune damage numbers.** The goal is to know how to build an engaging duel. Nobody knows
   which weapons Rivet will carry by the time he meets these bosses, so hp and damage stay rough.
   Spend the night on behaviour, readability and the defence loop, not on time-to-kill, damage
   tables or hp sweeps.

## Approved follow-ups from n37

Shared:
- Rivet respawns 20-25 m from the boss, not 98 m.
- One push-share mechanism for every boss bigger than Rivet, one data line per boss, replacing
  King's `Fighter.shove_k` and Kronk's `FightShove.mass_k`.
- A drawn height per boss for the boss camera (Kronk is drawn 8 m tall).
- The boss brain sees bots' shots, before the next measuring night.

Per boss:
- **King:** keep the knock on King only; shove 0.35; keep the 1 s breath, the 5 s sidestep and the
  led aim at a circler; generate attack poses (3 cells x 5 facings) as the next art job. The
  "perfect parrier barely pays" call is folded into gap 4.
- **Servo:** strings 3/3/4 before any damage change; keep the unguardable pad slam and the 3 s
  choke after a parry; a burst pivot, then his own sheet.
- **Torque:** keep guns weak (he is the pure duellist) and the hugger result; a point-blank shove
  from his guard if a gun-hugger should pay more; 55 degree sheets only if the angle jars. The
  "hp 380 to 300" trial is dropped under gap 5: shorten the chip middle through gap 4 instead
  (parry windows that pay).
- **Kronk:** spend images on his own legs; keep kiting as the slow way (storm lurch to 8 m if dull);
  keep hugging expensive. Fill the time between blows (gap 2).
- **Krump:** a parry that knocks the gun aside answers the point-blank gun-hugger once the brain
  sees shots; keep fights at 50-65 s and add no health; a generated sheet for the suit.

## Still unplayed

No person has judged the held beats, the delayed second blows or the parry windows yet: the bots
time every attack perfectly. The next night ends with a play pass, not only bot numbers.

## After n39 (2026-12-13): the unified duel

One switch, `--duel-stack=on` (also under `--n39=on`), turns on the brain, the duel kit, the timed
parry, the tracking layer and the defence economy, zones off. Under it each concern has one owner per
boss, named in `project/data/tables/boss_duel.json`:

- `windup`, `check`: every boss aims, locks and drops his own tells, as in his lane.
- `between`: the shared walk fills the ticks a boss's own script stands still (Servo, Kronk, Krump,
  King); Torque keeps his own footwork.
- `perfect`: a perfectly timed parry pays through the boss's own answer (King's stagger, Kronk's reel,
  Krump's batted arm, Servo's rock), held `perfect_hold_s` longer and costing his stance `perfect_k`
  times his own parry cost. Torque's row adds nothing: that is the open design point.
- `stream`: the shared brace, as poise through his own blows. Only hits that land while he tells or
  strikes count (`brace_hits`); hits between blows are fair and use his own stance block; a window Rivet
  earned is never braced.

`BossDuelState` gives a view the duel's state in one word (tracking, planted, striking, recovering,
staggered, checked, guard_broken) plus `braced`, `window_left` and `perfect_age`. Nothing poses from it
yet. Numbers and what is still wrong: `docs/night/2026-12-12/n39-unify/REPORT.md`.

Still open from the five gaps: a hand-play pass (nobody has judged the brace cue or the perfect window
at full speed); Torque's own reel; the perfect parry shown on the boss's body; whether a death resets
the boss.

## After n40 (2026-12-14): the duel lane

Behind `--duel-n40` (on under `--n40=on`; `--duel-n40=off` wins). Report:
`docs/night/2026-12-14/n40-duel/REPORT.md`.

- **The n37 follow-ups are closed.** Five were already in the tree since n38 (respawn at 22 m,
  `boss_body.json` push share and drawn height, the brain seeing bots' shots, Krump's deflect,
  Servo's burst pivot). The last, Servo's strings 3/3/4, is `servo.json` `duel.breath.strings_n40`.
- **Torque's shove from his guard** (`TorqueShove`, `torque.json` `shove`): two rounds turned on his
  forearms at arm's length and he drives both out (0.25 s tell, 6 hp, knock 3 m; guard and parry
  work). The frame-perfect gun-hugger pays about one life a fight instead of nothing.
- **Torque's vent walk slides round cover and the floor's edge** (`TorqueVentWalk.slide`) instead
  of standing pinned: his last real stand with Rivet in reach.
- **The `--boss-track` pendings and the defence-pays ownership** were settled in n39 round 1; no
  pending test is left in a boss suite.

Every boss but Torque already punished the `hug` and `press` bots with his own moves (330-1013 hp
taken in 150 s). Idle in reach is 2-5 % on all five once Torque's intro (counted because Rivet
stands inside his burst's band) is set aside; Kronk against a kiter reads 31 %, which is the
crouch of his lurch (a told move the gauge counts as standing), not a stand.

Still open: the shove's pose is the jab's tuck and the punch's straight arms (bossart may give it
its own); Servo under `--n40=on` beats the person-like bot in both string arms (play first); the
boss camera frames Krump's 4.5 m suit so its head sits under the boss bar against the parade
ground's edge, which reads as "pinned" though his feet are 3.5 m off it.
