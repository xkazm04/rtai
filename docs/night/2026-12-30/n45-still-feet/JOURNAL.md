# n45 still-feet: journal

**Seen first (17:55 to 18:03), with `--small-faults-n45=on`.** Twelve street fights (seeds 200 to 211): the war machine walks on
the spot for 238 and 1004 ticks, two riot cops at the kerb for 99 and 161. Slam fights: a snapper at the end of the street, 136.
**The worst thing:** the war machine of seed 211: 17 seconds against the corner of a prop, 19 m off, out of the fight.
**What will be different:** those counts go to nothing in the same fights, and nobody stands idle or paces up and down for it.
One can tell by `project/dev/small_faults/faults_gauge.tscn`, which now names the kind, the cause and who paces about.

**The patrol cop of the brief (382 ticks, slam, seed 4).** He came out again only with `--gauge-wave=2`. He is a runner of
`RouteOrders`: the squad has broken and he flees. The spot he flees to lies in a prop, so no route leads there, so he pushes
straight at the thing before him until he is let go. `FoeKerb` never sees him, because the order drives him, not his brain.

**Causes, all told.** (1) A line between two bends clips a prop's corner by a hair; the war machine takes a whole step or none.
(2) A bend of the route lies past the street's end, where the street does not let him go. (3) The goal lies in a prop: no route.
(4) At the kerb itself no way sideways was ever found, because the test for "inside the street" leaves the edge out.
(5) Clubs had no kerb rule at all.
