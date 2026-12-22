class_name BossMindTable
extends RefCounted
## data/tables/boss_brain.json `mind` (n43, --bossmind-n43), in ticks and thousandths.

static var _shared: BossMindTable = null

## Thousandths of the record kept per new exchange, per death or retry, and of a read that lost
## its bet.
var keep: int = 900
var retry_keep: int = 850
var lost_keep: int = 500
## Imagined exchanges spread over the choices before anything is seen, and the shares at which an
## answer, a side is a habit; no habit before `least` exchanges.
var prior: float = 4.0
var answer_floor: float = 0.6
var side_floor: float = 0.75
var least: float = 4.0
## The most often a read is bet on (0..1).
var bet_max: float = 0.8
## The try at a held beat: before he has seen Rivet's timing, and after (BossInsight.count_sure).
var probe: Vector2 = Vector2(0.4, 0.1)
## The held beat: the tell stops with `hold_at` ticks left, for hold_ticks (least, most).
var hold_at: int = 16
var hold_ticks: Vector2i = Vector2i(15, 24)
## The cut: how far to the side he aims (m) and how fast he steps across while he tells (m/s).
var cut_m: float = 1.6
var cut_mps: float = 3.5
## The cut falls this many ticks late: a roll on the count is spent by then.
var cut_late: int = 12
## A lost bet: ticks his recovery is held open, and how far he goes on past Rivet (m).
var caught_ticks: int = 30
var caught_m: float = 0.8
## The pick factor of a row that never / always gets through.
var row_k: Vector2 = Vector2(0.5, 1.6)
## How much of a lasting habit the picker's own levels keep (turtle, roll_spam).
var lasting_k: float = 0.6


static func shipped() -> BossMindTable:
	if _shared == null:
		_shared = from_table(DataTable.open(BossBrainTable.PATH, BossBrainTable.SCHEMA))
	return _shared


static func from_table(t: DataTable) -> BossMindTable:
	var m: BossMindTable = BossMindTable.new()
	var row: Dictionary = t.object(t.raw, "mind")
	m.keep = _milli(t, row, "keep")
	m.retry_keep = _milli(t, row, "retry_keep")
	m.lost_keep = _milli(t, row, "lost_keep")
	m.prior = t.num(row, "prior")
	m.answer_floor = t.num(row, "answer_floor")
	m.side_floor = t.num(row, "side_floor")
	m.least = t.num(row, "least")
	m.bet_max = t.num(row, "bet_max")
	m.lasting_k = t.num(row, "lasting_k")
	var probe_row: Dictionary = t.object(row, "probe")
	m.probe = Vector2(t.num(probe_row, "first"), t.num(probe_row, "known"))
	var hold: Dictionary = t.object(row, "hold")
	m.hold_at = BossAttack.ticks(t.num(hold, "at_s"))
	m.hold_ticks = Vector2i(
		BossAttack.ticks(t.num(hold, "min_s")), BossAttack.ticks(t.num(hold, "max_s"))
	)
	var cut: Dictionary = t.object(row, "cut")
	m.cut_m = t.num(cut, "m")
	m.cut_mps = t.num(cut, "step_mps")
	m.cut_late = BossAttack.ticks(t.num(cut, "late_s"))
	var caught: Dictionary = t.object(row, "caught")
	m.caught_ticks = BossAttack.ticks(t.num(caught, "s"))
	m.caught_m = t.num(caught, "m")
	var k: Dictionary = t.object(row, "row_k")
	m.row_k = Vector2(t.num(k, "min"), t.num(k, "max"))
	if not t.ok():
		Log.warn("bosses", "boss_brain.json mind: %s" % ", ".join(t.errors()))
	return m


static func _milli(t: DataTable, row: Dictionary, key: String) -> int:
	return roundi(t.num(row, key) * float(BossMemory.ONE))
