# features/campaign

Feature `campaign`: the campaign's state between runs. Today only its cash (money-between-runs,
2026-12-07): `CampaignState` is the cash slice of NQ-04's planned
`CampaignState{done, vars, unlocks, acts_done, cash}` (`01-narrative-quests/PLAN.md`), and NQ-04
folds it into the v2 save envelope later.

- `campaign_state.gd`: `{cash: int >= 0}`, `to_dict` / `from_dict` validated (schema id
  `gtai.campaign-state/1`).
- `campaign_store.gd`: the bank, in its own rotating GTSV pair under the save profile
  (`<profile>/campaign/{auto_a,auto_b}/state.sav` + `campaign/meta.json`, the `ProgressStore` /
  `RingsideStore` pattern). A missing or damaged bank reads as cash 0 with one Log line.
  `follow(bus, cash_of)` mirrors a run: on every `Events.cash_changed` the bank is SET to the run's
  cash and flushed (assignment, never addition, so a quit and a Continue cannot count twice).

Quest 1 wires it through `boot/collect_call/quest1_campaign.gd`: Start seeds the Wallet from the
bank, the bank follows the Wallet in a real session only (a save path, not `--replay`; tests opt in
by setting `Quest1Campaign.store` on a `TestTmp.dir` root). Spends stick however the run ends; only
a paid run adds its payout. The run's starting cash is an input from outside the run, so it is
recorded like one (`boot/collect_call/quest1_externals.gd`): `start_cash` in the replay tape header
and in the checkpoint, each written only when above 0 (absent = 0: old tapes and saves load as
before). `--replay` and Continue re-simulate from that record and never read the bank.

## Known limits

- No sink yet (the Toner Room shop is later) and no cap: repeated paid runs add up to $1,500 each.
- A Retry from a beat checkpoint taken before a mid-run spend re-simulates without that spend; the
  bank keeps the post-spend cash until the Wallet next changes, and is then set to the Wallet's.
