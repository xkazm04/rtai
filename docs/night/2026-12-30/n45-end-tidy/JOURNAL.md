# n45 end-tidy: journal

Seen in the stills of gauntlet-end (seed 1, `end_flow.gd`), 31 December:

- The card after a fall in wave 1 says "Waves cleared: 0, in 0:00", though he stood for 3 seconds.
- The panel's clock says 3.0 s when he dies and 0.0 s while he lies there.
- **Worst thing:** the time is wrong in every wave, not only the first. It is the sum of the cleared waves: the wave that felled him is missing, and two waves that overlap count twice.

What will be different: the card says how long he stood, from the first wave to his fall, and the panel's clock stands.
How one can tell: `end_flow.gd` compares the card's time with the ticks between the first wave and his death, and the panel's text at the fall with its text under the card.

The Workshop: opening it takes one call, but it has no way out (no button back, no Esc, nothing focused for the keys). See the report.
