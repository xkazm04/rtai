# Blind sound verdict (clips only, analysed with numpy/scipy)

Note: the ambience bed has a loud low rumble (more than 95% of the energy is below 150 Hz), and shots overlap
their own tails, so "shots" and "duration" are rough. Shot count is the number of separable transients in
the burst from about 320 ms on. Duration is the mean per-shot time to -40 dB of the shot's peak, cut at the
next onset. Centroid is measured over the first 50 ms after each onset. Peak is for the whole clip.

| clip | shots | mean dur ms | mean centroid Hz | peak dBFS | group | gun | conf |
|---|---|---|---|---|---|---|---|
| 01 | ~7-10, 60 ms apart (dense, runs together) | 167 | 2236 | -5.7 | B | RIFLE | 2 |
| 02 | ~7-11, 60 ms apart | 152 | 2418 | -4.7 | B | RIFLE | 2 |
| 03 | 3-4 clear pops, ~250 ms apart | 238 | 3140 (4175 over the burst) | -13.5 | A | PISTOL | 3 |
| 04 | 3-4 clear pops, ~250 ms apart | 239 | 2943 (4285) | -13.7 | A | PISTOL | 3 |
| 05 | ~5-7 at 60 ms, heavy | 239 | 1998 | -7.7 | C | CANNON | 2 |
| 06 | ~6-8 at 60 ms, heavy | 209 | 1340 | -7.8 | C | CANNON | 3 |
| 07 | ~4-6 at 60 ms, heavy | 279 | 1829 | -7.8 | C | CANNON | 3 |
| 08 | 3-4 clear pops, ~250 ms apart | 167 | 3333 (4549) | -11.6 | A | PISTOL | 3 |
| 09 | ~6-9 at 60 ms, heavy | 186 | 1894 | -7.6 | C | CANNON | 2 |
| 10 | ~8-10 at 60 ms | 167 | 2472 | -5.1 | B | RIFLE | 2 |

Groups: A = clips 3, 4, 8 (pistol). B = clips 1, 2, 10 (rifle). C = clips 5, 6, 7, 9 (cannon). The groups are
not the same size (3, 3, 4).

Sub-evidence:
- A: quietest (peak about -13 dBFS), brightest (centroid 3-4.5 kHz), each shot is a separate short pop with a
  gap of about 250 ms and a fast decay.
- B: loudest and bright (centroid 2.2-2.7 kHz). The burst is a dense, continuous crack that lasts about 400 ms
  and stops sharply, with a short tail.
- C: lowest centroid (1.3-1.9 kHz, clip 6 lowest at 880 Hz in the first 40 ms), sustained loud body (about 300 ms
  at -8 dBFS), then a longer decaying tail. Heaviest and darkest.

Could a player tell the guns apart by sound alone? Yes for the pistol, which is clearly separate: it is quieter
by 6-8 dB, 1-2 kHz brighter, and the shots come about 250 ms apart where the others run together. Rifle and
cannon are separable, but less cleanly. The rifle is brighter and punchier, the cannon darker and heavier, and
the centroids overlap a little (clip 5 and 9 at about 1.9 kHz against clip 1 at 2.2 kHz). I could not hear
them, so this rests on my reading of the numbers. The feature that separates the guns most is spectral
brightness (centroid, which also tracks the loudness drop for the pistol), followed by the rhythm: spaced
single pops (pistol) against a dense sustained burst (rifle, cannon). Rifle versus cannon rests on centroid
and tail only.
