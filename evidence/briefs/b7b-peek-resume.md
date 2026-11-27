# b7b (foes n33): follow-up to b7-sig-patrol-peek, director 15:48

Both edits you asked for are authorized. Go on with the whole b7 brief (build, measure, take) now.

- `project/tests/unit/test_foe_sig.gd`: change the assertion that `FoeSig.make()` returns null for `patrol_cop` to an
  unsigned kind (`swat`). That one assertion only.
- `project/features/combat/squad/foe_sig_row.gd`: read `peek_out_m` and `hide_s` (-> ticks) like the other per-kind
  fields; schema + patrol_cop row of `enemies.json` as the brief says (keys sorted).
- A Claude sub-agent (b12b) works in the same tree on `foe_sig_charge.gd` + `test_foe_sig_charge_pins.gd`
  (+ its `.uid`, staged) and `project/dev/foes_n31/play_take.gd`: never stage those; it was told not to touch
  `foe_sig_row.gd`, the schema or `enemies.json`. Stage per path; `git commit -- <paths>`.
- Lane Godot: b12b also runs kinds.mjs / play_takes; the lane lock queues you, that is normal.
- For the take: `project/dev/foes_n31/play_take.gd` gets `--foe-sig` in its declared list from b12b; if it is not in HEAD
  when you film, add the one line yourself only if `git log -1 -- project/dev/foes_n31/play_take.gd` shows b12b did not.
- Still no `docs/decisions.md` append: the decision line goes at the top of your `sig_peek.md`.
- Hard stop: commit code + tests by 16:25, evidence by 16:50, report and END by 17:00.
