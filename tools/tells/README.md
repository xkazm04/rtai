# Which foes can one not read?

Stills of one kind out of a real fight, twenty chosen by rule, a reader who is told nothing, and his answers against the truth.

```
source <gov>/env.sh                                                   # on a shared night
node tools/tells/tells.mjs shoot riot_cop kronk:1 --seed=1            # needs a window; about a minute a kind
node tools/tells/tells.mjs sheet riot_cop kronk:1 --seed=1            # build/tells/read/<set>/01.jpg ... 20.jpg
node tools/tells/tells.mjs score                                      # the table, from build/tells/read/<set>/answers.json
node tools/tells/tells.mjs shoot patrol_cop --with=cop-low-n45=on --out=build/tells/on   # the same fight with a switch on
node tools/tells/tells.mjs sheet patrol_cop --marks=off               # the same twenty moments without the marks
node tools/dev/run.mjs project/dev/tell_reader/flat_census.tscn --windowed --bot=average --flat-seeds=1-10
node tools/dev/run.mjs project/dev/tell_reader/tell_census.tscn       # which foes the gauntlet sends most
```

**Off and on.** `--with=--<switch>=on` adds flags to the fight; give each arm and seed its own `--out`.

**The twenty.** Ten from wind-ups (a quarter in, half, four ticks or fewer left, in turn) out of at least eight blows that
really came; five in the recovery, 20 ticks after a blow; five walking or waiting. In those last ten nobody of the kind winds
up, strikes or begins within ten ticks. The blow itself is taken (`blow_*.jpg`) but never asked. The seed fixes choice and order.
A foe comes as three of his kind, a boss alone with whatever helpers he calls; only the kind asked about gets letters.
Rivet's health and the boss's are topped up and the kind's foes take eight times as much, so a fight stays in its phase and gives enough
blows; nothing else is touched. Because tough foes live through blows that would
kill them, a still counts only when its foe was not hit for 30 ticks (without that the robot gunner fell to 9 of 20, under dust). A walk is only asked about as near to Rivet as wind-ups begin, or distance alone would tell.

**Without the marks.** Every still is taken twice in the same tick: as the player sees it, and into `bare/` without the red dot
at the muzzle and the stance marks. `--marks=off` makes a set of its own from those (same moments, same order). It asks
whether the body alone says it.

**Off and on.** Give each arm its own `--out`; a switch that only draws gives both the same ticks. Copy the sets under neutral
names before a reader sees them: `build/tells/on` is an answer.

**Lying down.** `flat_census` counts the shots a patrol cop fires while he is drawn flat, seed by seed, and prints the state hash
each fight ended on. Without `--windowed` it counts, by the rule of `--cop-low-n45`, the shots out of a gun that was not up for three
ticks. The still reader cannot find those: it is asked only about opening rounds, never about the second round of a volley.

**The reader** is a fresh agent for each kind. Give it `question.md` with the folder's name and nothing else: not the kind,
not the truth's folder, not what the last one answered. Its answers go into `answers.json` beside its pictures.

**The reader must be an `Explore` agent.** A general agent is shown the last commit titles and answers from them (n45 torque-walk threw away 18
readings for it). It cannot write files: let it reply with the JSON list and save that as `answers.json` yourself.

**What the number carries.** One reader a kind is one reading. A guesser gets about ten; 15 of 20 is the first number chance
seldom reaches (one in fifty), and two kinds three points apart are equal. A still is not a fight: motion, sound and rhythm
are missing, so this finds the bodies that say nothing, not the fights that are unfair.
