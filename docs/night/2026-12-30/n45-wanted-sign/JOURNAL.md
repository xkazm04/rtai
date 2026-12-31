# n45 wanted-sign: journal (start 01:56)

**Seen.** `look-whole/hunted3_off.mp4` at 12 s, wanted 3, two police cars on him: top left is empty, "$0" and "unarmed" top right.
Worst thing: nothing says that he is wanted, so nothing says either that he has shaken them off.
**Cause, checked.** Not only `HudView._top_left`: in free roam `HudFeed.fill` also ends early (no quest system), so the level never reaches
`HudState`. The city's level is `CityHeat.meter.level`, and `CityHeat.seen` is true in every tick in which police see him: the state for "thin" exists.
**Will be different.** A small paper top left with the word and three signs, only while he is wanted; told by the same chase off and on.
**Found before writing.** n8-hud (paper, pips, corner see-through), card-steady (`HudSeeCalm`: only bodies count, a turn holds), bar-clear.
