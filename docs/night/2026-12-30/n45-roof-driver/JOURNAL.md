# n45 roof-driver: journal

- **Seen** (look-whole's stills 01c, 16; normal launch): at the wheel Rivet stands whole on the roof of his car. Behind the food stall his legs lie on its roof.
- **The worst:** he looks like a man riding on top of the car. The brief names `RivetSeen` as the cause; it only lays him bare. `RoamStage` marks him seated and `ArenaCarSeat.show_rivet` hides his figure, but `GhostFormView._hide_rivet` runs later in the same frame and writes `rig.visible = not hide`: shown again. He stood under the car the whole time.
- **What will be different:** seated, his figure is gone (figure, print, gun, shadow), and is there again as he leaves. One can tell from the count of ticks at the wheel with his print drawn (now: all; then: none), over every way out.
- Stall: behind `--roof-driver-n45`, his covered part as a line without the fill; kept only if it reads.
- **Stall, not built:** `CityOccluders` lists buildings only, so the stall covers no body at all: officers lie on its roof with the print off too. An outline print would only show Rivet's own body there. `n45-stall-roof` has "who stands behind is behind" for everybody.
