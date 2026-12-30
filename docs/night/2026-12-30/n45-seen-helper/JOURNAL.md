# n45 seen-helper: journal

**What I saw** (switch off, every other n45 lane on, bots `human` and `humanduel`, 60 s a fight). A Kronk drawn 4.8 m wide and 6.2 m high hides
the floor behind him 6.5 m far. Kronk, seeds 1 to 20: the boss covers more than half of the cultist for most of the wind-up in 26 of the 150
wind-ups that came to a blow. King, seeds 1 to 12: 8 of 94. **The worst of it:** a covered cultist is covered for all of his wind-up, from its first tick
to the blow. His aim is fixed the moment he raises his arm, so he stands; he comes in, stops 3.4 m from Rivet, wherever that is, and swings.
So nothing done during the wind-up can help, only the place he begins at.

**What will be different.** He comes in past the side of his boss, and if he could swing from behind him he takes the step out first. One can tell by the
count (`tools/bosses/beat.mjs`, `seen`) and by a hook one can see.

**Covered** is judged by a box on the screen for the boss and one for the helper, laid over stills of the fight camera (Kronk: 8 stills, seed 1; King: the numbers
`n45-guard-room` measured). The kronk-sweep lane already draws Kronk half see-through over a striker; the count ignores that.

**Three versions, the same seeds** (Kronk 1 to 20, King 1 to 12, later 1 to 20; covered wind-ups of all that came to a blow):

| | Kronk | King |
|---|---|---|
| off | 26 of 150 | 8 of 94 |
| he leaves the floor the boss hides now | 13 of 149 | 7 of 91 |
| that, and the floor the boss will walk onto; asked one step before he is in reach | 6 of 142 | 4 of 84 |
| that, and he keeps the side he chose; a hidden one yields his turn for 0.7 s at most, not always | 5 of 143 | 2 of 128 |

The first version failed on two things the places in the log showed: a helper gets into reach and swings within one tick, so he was never asked, and Kronk
walks 0.5 to 1.5 m over a man who began right beside him. In the third row one cultist needed 3.5 s for one blow, because the hidden one always went last.

**Proof** on seeds 101 to 130, not looked at before: see REPORT.md. **What the film taught:** Kronk stoops in some blows, and then he is drawn lower than the box I count with,
so I counted the start and the end of each wind-up again with a box a quarter lower.
