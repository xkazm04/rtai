class_name LingerDecay
extends CorpseDecay
## n45 dead-linger (--dead-linger-n45): what the views read in place of the sim's CorpseDecay. The
## bodies stay whole until nobody sees them (LingerLedger); the stains keep the old clock.

const FLAG: String = "--dead-linger-n45"


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## `sim` = the fight's own decay, whose stains this shares (null: a street without one).
static func beside(sim: CorpseDecay = null) -> LingerDecay:
	var t: DataTable = DataTable.open(PATH, SCHEMA)
	var clock: CorpseDecay = CorpseDecay.from_table(t)
	var row: Dictionary = t.object(t.raw, "linger")
	var d: LingerDecay = LingerDecay.new()
	d.bodies = LingerLedger.keeping(
		clock.bodies, t.integer(row, "keep"), t.num(row, "fade_s"), t.num(row, "beyond_m")
	)
	d.stains = sim.stains if sim != null else clock.stains
	d.problems = t.errors()
	return d


func ledger() -> LingerLedger:
	return bodies as LingerLedger


func sink_of(_id: int) -> float:
	return 1.0


func ink_of(_id: int) -> float:
	return 0.0


func tint_of(id: int) -> Color:
	return Color(Color.WHITE, bodies.alpha(id))


func stays(id: int) -> bool:
	return bodies.has(id)
