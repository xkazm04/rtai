# DEVIATION lines and their triggers (09 CH-11)

Every `DEVIATION <RULE>` line in `docs/decisions.md`, with its re-check trigger's status as of 2026-12-02:
**fired** (the trigger happened: act on the line), **fired (review)** (it looks fired; the owning area confirms),
**open** (not yet), **n/a** (by design never). Fired lines go on the owner page. Refresh it when a trigger fires.

| Line | Date | Rule | Status | Trigger / note |
|---|---|---|---|---|
| `docs/decisions.md:8` | 2026-11-02 | GIT-01 | fired | the GitHub remote exists (`origin`): clone outside `kiro`, retire the line |
| `docs/decisions.md:23` | 2026-11-02 | ACH-04 | fired (review) | features emit achievement events since the Foundation ports |
| `docs/decisions.md:25` | 2026-11-02 | NAT-04 | fired (review) | the native port landed; Steam milestone and external playtest still ahead |
| `docs/decisions.md:26` | 2026-11-02 | TST-04 | fired | windows-slice and showcase exports exist; `tools/pck_audit` is still a README (EXP-05) |
| `docs/decisions.md:41` | 2026-11-02 | GDS-03 | n/a | never, unless Godot changes the virtual signature |
| `docs/decisions.md:45` | 2026-11-02 | GIT-07 / AST-06 | fired (review) | later art waves landed; the D4 build paths were not moved to `tools/art/` |
| `docs/decisions.md:46` | 2026-11-02 | NAT-04 | open | waits for the first godot-cpp 4.x bump |
| `docs/decisions.md:47` | 2026-11-02 | NAT-05 | fired | the Linux/Deck-native decision landed 2026-11-08 (handheld/linux-depot) |
| `docs/decisions.md:50` | 2026-11-02 | DAT-01 | open | the first crowd or traffic tuning ticket |
| `docs/decisions.md:55` | 2026-11-02 | EXP-04 | fired (review) | the first export ticket landed |
| `docs/decisions.md:62` | 2026-11-02 | LOC-02 / DAT-08 | fired (review) | area 06 landed `po-lint` and the Loc front door on 2026-12-02 (UX-12) |
| `docs/decisions.md:73` | 2026-11-02 | nav budget (section 20) | open | only if the GDScript fallback ever ships |
| `docs/decisions.md:78` | 2026-11-02 | section 20 rig cost | open | an idle-machine exported run (area 08 perf window) |
| `docs/decisions.md:83` | 2026-11-02 | LOC-06 | open | Phase 3 entry |
| `docs/decisions.md:93` | 2026-11-02 | LOC-01 / owner content | open | the owner's review of quest 1 lines |
| `docs/decisions.md:96` | 2026-11-02 | ARC-11 | open | ActorPromotion in the city-hosted quest |
| `docs/decisions.md:104` | 2026-11-02 | GDS-08 (placeholder art labels) | open | the cutout-parts art lane replacing the placeholders |
| `docs/decisions.md:112` | 2026-11-02 | Â§20-draw | open | the Deck measurement or a bench p99 above 4 ms |
| `docs/decisions.md:192` | 2026-11-03 | RCS-wind-up-band gunplay | open | enemy leading or a faster enemy round |
| `docs/decisions.md:629` | 2026-11-05 | F-07/section 20 bench gate (int-day merge, Director) | open | a card-rig perf cut or an owner combo budget |
| `docs/decisions.md:1029` | 2026-11-08 | STD-20-RIG (section 20 "Rig cost 1 ms (provisional)") | open | see the line |
| `docs/decisions.md:1528` | 2026-11-23 | LAY-05 | open | the gauntlet exposing per-fighter boss-slot membership |

Also recorded for the owner page: quest 1 (`boot/collect_call/`) and the prologue (`boot/prologue/`) are feature
code in the composition root, a LAY-01 deviation that STANDARDS section 2 now names; its decision line is in the
area 09 REPORT for the director to copy.
