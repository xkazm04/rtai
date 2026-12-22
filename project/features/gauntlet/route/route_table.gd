class_name RouteTable
extends RefCounted
## n43 run (--run-n43): gauntlet_routes.json as typed rows. What a block of the route map can
## hold: a crowd (who is there), a goal (what is asked), a reward (what it pays) and the three
## stakes that decide which of them may stand together.

const FLAG: String = "--run-n43"
const TABLE: String = "res://data/tables/gauntlet_routes.json"
const SCHEMA: String = "gtai.gauntlet_routes/1"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag
static var _shared: RouteTable = null

var lanes: int = 3
var crowds: Array[Crowd] = []
var goals: Array[Goal] = []
var rewards: Dictionary[StringName, Reward] = {}
var stakes: Array[Stake] = []


class Crowd:
	var id: StringName
	var risk: int
	var from_wave: int
	var budget_k: float
	var both_ends: bool
	var weights: Dictionary[StringName, int] = {}


class Goal:
	var id: StringName
	var risk: int
	var from_wave: int
	## The share of the roster on the block when Rivet walks in; the rest come in groups.
	var first_share: float
	var group: int
	var gap_ticks: int
	var seconds: int
	var guns: int


class Reward:
	var id: StringName
	## The kinds of card the next hand deals first (empty = the ordinary hand).
	var kinds: Array[StringName] = []
	## Cards that unlock up to this many waves later may be dealt already.
	var early_waves: int
	var scrap: int
	var cards: int


class Stake:
	var id: StringName
	var risk_min: int
	var risk_max: int
	var rewards: Array[StringName] = []


static func on() -> bool:
	return mode == &"on" if mode != &"" else LaunchArgs.on(FLAG)


static func shared() -> RouteTable:
	if _shared == null:
		_shared = parse(DataTable.open(TABLE, SCHEMA))
	return _shared


static func parse(t: DataTable) -> RouteTable:
	var out: RouteTable = RouteTable.new()
	out.lanes = t.integer(t.raw, "lanes")
	for row: Dictionary in t.array(t.raw, "crowds"):
		out.crowds.append(_crowd(t, row))
	for row: Dictionary in t.array(t.raw, "goals"):
		out.goals.append(_goal(t, row))
	for row: Dictionary in t.array(t.raw, "rewards"):
		var r: Reward = Reward.new()
		r.id = StringName(t.text(row, "id"))
		r.kinds = _names(t.array(row, "kinds"))
		r.early_waves = t.integer(row, "early_waves")
		r.scrap = t.integer(row, "scrap")
		r.cards = t.integer(row, "cards")
		out.rewards[r.id] = r
	for row: Dictionary in t.array(t.raw, "stakes"):
		var s: Stake = Stake.new()
		s.id = StringName(t.text(row, "id"))
		s.risk_min = t.integer(row, "risk_min")
		s.risk_max = t.integer(row, "risk_max")
		s.rewards = _names(t.array(row, "rewards"))
		out.stakes.append(s)
	if not t.ok():
		Log.error("gauntlet", "invalid route table: %s" % [t.errors()])
	return out


func crowd(id: StringName) -> Crowd:
	for c: Crowd in crowds:
		if c.id == id:
			return c
	return null


func goal(id: StringName) -> Goal:
	for g: Goal in goals:
		if g.id == id:
			return g
	return null


static func _crowd(t: DataTable, row: Dictionary) -> Crowd:
	var c: Crowd = Crowd.new()
	c.id = StringName(t.text(row, "id"))
	c.risk = t.integer(row, "risk")
	c.from_wave = t.integer(row, "from_wave")
	c.budget_k = t.num(row, "budget_k")
	c.both_ends = row.get("both_ends", false)
	var weights: Dictionary = t.object(row, "weights")
	for id: String in weights:
		c.weights[StringName(id)] = t.integer(weights, id)
	return c


static func _goal(t: DataTable, row: Dictionary) -> Goal:
	var g: Goal = Goal.new()
	g.id = StringName(t.text(row, "id"))
	g.risk = t.integer(row, "risk")
	g.from_wave = t.integer(row, "from_wave")
	g.first_share = t.num(row, "first_share")
	g.group = t.integer(row, "group")
	g.gap_ticks = CombatTuning.ticks(t.num(row, "gap_s"))
	g.seconds = t.integer(row, "seconds")
	g.guns = t.integer(row, "guns")
	return g


static func _names(from: Array) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: String in from:
		out.append(StringName(id))
	return out
