# features/ringside

The game side of Ringside (the sibling repo kiro/ringside, its docs/protocol.md: protocol v1): a phone line
from gtai to a resident, Don Fax (quest id `don-fax`), driven by a local bridge. Behind
`--ringside` (experiment, default off). With the flag off nothing here is constructed: no
socket, no store, no system, and the replay hash is unchanged.

## What it does

- **Connects** with Godot's `WebSocketPeer` to `ws://127.0.0.1:<port>` (`data/tables/ringside.json`:
  `port` 7461, `game_id` "gtai"). The token, if any, comes from the env `RINGSIDE_TOKEN`. When the
  bridge is absent it logs one line and retries in the background with a doubling backoff
  (`backoff_ms`); the game never waits on it.
- **On connect and on every session start** sends `hello` (`game_id`, `protocol` 1, the closed
  verb list, `limits` from the current state), then Don Fax's `character_sheet`: the static part
  from `data/tables/ringside_residents.json`, the dynamic part (facts, call memory, promises)
  from `RingsideStore`.
- **Events** listed in `data/tables/ringside_events.json` go out as `world_event`s
  (contract_started, contract_completed, wanted_changed at level 3 or more, actor_killed rated 2
  with an oblique line and one per minute, vehicle_wrecked). Ids are `<kind>-s<session>-t<tick>`.
- **Intents** are acked at once and deduped by envelope id. During a live quest-1 session one is
  scheduled on the next tick (live settle); otherwise it is kept PENDING until the next session
  start (Start or Continue on the title card). Either way `RingsideApplier` judges it on a tick
  boundary against the real state, applies or rejects it, sends `intent_result` right after and
  stores the outcome as a Don Fax fact. Results wait in the store's outbox while the bridge is down.
- **call_summary** leaves memory notes and promises on the character (last 20 each); **query**
  gets a one-line state answer (cash, wanted level, open contract).

## Verbs (closed list)

| verb | args | game rule |
|---|---|---|
| `pay` | `amount:int` | 1..cash; cash goes to Don Fax |
| `tip` | `amount:int` | 1..min(cash, `caps.tip_amount`); the fact says the player tipped |
| `cool_off` | `amount:int` | wanted > 0 and `cool_off_cost` <= amount <= cash; wanted drops one level |
| `snitch` | `who:string` | only `snitch_targets`; raises wanted one level (**v1 placeholder consequence**) |
| `offer_contract` | `contract:string` | only `contracts`, and only while no contract is on offer or running |
| `delay_contract` | `days:int` | 1..`caps.delay_contract_days`; the payphones ring nothing for that many sessions (a "day" is a session in v1) |

Reject reasons are snake_case: `bad_args`, `unknown_verb`, `bad_amount`, `not_enough_cash`,
`over_cap`, `not_wanted`, `below_cost`, `unknown_target`, `unknown_contract`, `contract_busy`,
`bad_days`.

## Determinism (SIM-05)

An intent is an input from outside the game, so it is recorded like one. The applier's plan
(`{tick, kind, ...}` entries) rides in the replay tape's header under `externals` and in the save
checkpoint (`Checkpoint.externals`, only when non-empty); `--replay` and Continue load it before
re-simulating and land on the same state hash. The link is never built on `--replay`. Spends
stick: a resume from a checkpoint taken before an intent this run already settled (a Retry after a
death) applies it again on the resume tick as a recorded `settled` entry, with no second
`intent_result` (`ringside_resettle.gd`; a spend the Wallet can no longer cover pays what is left).

## Run it with Ringside

```sh
# terminal 1: the bridge
cd kiro/ringside && npm run serve
# terminal 2: the game, flag on (Godot on the second screen)
"$GODOT_BIN" --rendering-driver d3d12 --path project --position 0,1440 res://boot/quest1.tscn -- --ringside
```

The store lives under `<profile>/ringside/` (its own GTSV pair, not `ProgressLedger`).

## Known limits (v1)

- Quest 1's wallet starts each run from the campaign bank (`features/campaign`), so `pay`, `tip`
  and `cool_off` can spend; a first run still starts at 0. `hello.limits` is sent on connect and at
  session start only, not on every cash change (the bridge's pre-check may be stale mid-run; the
  game judges again on the tick).
- Events a replaced world emits while a Continue re-simulates are not sent: the link listens
  only to a live session's world.
