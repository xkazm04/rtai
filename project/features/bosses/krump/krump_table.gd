class_name KrumpTable
extends RefCounted
## General Krump's own numbers (data/tables/krump.json, gtai.krump/1), seconds turned into 60 Hz
## ticks once here. Krump-only: the shared boss framework never reads this table.

const PATH: String = "res://data/tables/krump.json"
const SCHEMA: String = "gtai.krump/1"

static var _shared: KrumpTable = null

## The medal shield: the cosine of half its arc, how far it stands off his skin, the round it
## sends back (damage, m/s, range) and how much of Rivet's motion the return leads.
var shield_dot: float = 0.0
var shield_reach_m: float = 0.0
var shield_damage: float = 0.0
var shield_mps: float = 1.0
var shield_lead_k: float = 0.0
var shield_range_m: float = 0.0
## Ticks between two rounds it sends back.
var shield_every: int = 0
## An airstrike's extra shells per phase, their spacing, tell, ring, damage and lead (ticks).
var strike_extra: Array[int] = []
var strike_every: int = 1
var strike_tell: int = 1
var strike_radius_m: float = 1.0
var strike_damage: float = 0.0
var strike_lead: int = 0
## The last stand: his body, where he lands behind the suit, his brain block, his walk with the
## brain off, and the dodge (reach, metres, ticks, cooldown ticks).
var general_radius_m: float = 0.5
var eject_m: float = 0.0
var general_walk_k: float = 1.0
var general_brain: Dictionary = {}
var dodge_reach_m: float = 0.0
var dodge_m: float = 0.0
var dodge_ticks: int = 1
var dodge_cd: int = 0
var wreck_m: float = 1.0
## The backhand's second beat: the row it belongs to, its tick in the active window, its damage
## and how much wider than the first beat it reaches.
var echo_attack: StringName = &""
var echo_after: int = 1
var echo_damage: float = 0.0
var echo_reach_k: float = 1.0
## The guard meter a blocked second beat costs.
var echo_guard_drain: float = 0.0
## How each body meets the ground (KrumpGait.setup): the suit's and the general's rows.
var gait_suit: Dictionary = {}
var gait_general: Dictionary = {}
## The general's footwork and parry (KrumpFence.setup).
var fence: Dictionary = {}
## His rhythm per phase id (KrumpTempo.setup).
var tempo: Dictionary = {}
var beat: Dictionary = {}  # the held beat's rows by phase id (KrumpBeat)
var duel_rows: Dictionary = {}  # bosses.json changes under --boss-brain (KrumpDuelRows)
var stride: Dictionary = {}  # the suit's walk and tells under --boss-brain (KrumpSuit)


static func shipped() -> KrumpTable:
	if _shared == null:
		_shared = from_table(DataTable.open(PATH, SCHEMA))
	return _shared


static func from_table(t: DataTable) -> KrumpTable:
	var k: KrumpTable = KrumpTable.new()
	var sh: Dictionary = t.object(t.raw, "shield")
	k.shield_dot = cos(deg_to_rad(t.num(sh, "arc_deg")) * 0.5)
	k.shield_reach_m = t.num(sh, "reach_m")
	k.shield_damage = t.num(sh, "damage")
	k.shield_mps = t.num(sh, "speed_mps")
	k.shield_lead_k = t.num(sh, "lead_k")
	k.shield_range_m = t.num(sh, "range_m")
	k.shield_every = BossAttack.ticks(BossAttack.opt(sh, "return_every_s", 0.0))
	var st: Dictionary = t.object(t.raw, "strikes")
	for n: float in t.array(st, "extra"):
		k.strike_extra.append(roundi(n))
	k.strike_every = maxi(BossAttack.ticks(t.num(st, "every_s")), 1)
	k.strike_tell = maxi(BossAttack.ticks(t.num(st, "tell_s")), 1)
	k.strike_radius_m = t.num(st, "radius_m")
	k.strike_damage = t.num(st, "damage")
	k.strike_lead = BossAttack.ticks(t.num(st, "lead_s"))
	var g: Dictionary = t.object(t.raw, "general")
	k.general_radius_m = t.num(g, "radius_m")
	k.eject_m = t.num(g, "eject_m")
	k.general_walk_k = t.num(g, "walk_k")
	k.general_brain = t.object(g, "brain")
	var dg: Dictionary = t.object(g, "dodge")
	k.dodge_reach_m = t.num(dg, "reach_m")
	k.dodge_m = t.num(dg, "m")
	k.dodge_ticks = maxi(BossAttack.ticks(t.num(dg, "s")), 1)
	k.dodge_cd = BossAttack.ticks(t.num(dg, "cd_s"))
	k.wreck_m = t.num(t.raw, "wreck_m")
	_rest(k, t)
	if not t.ok():
		Log.warn("bosses", "krump.json: %s" % ", ".join(t.errors()))
	return k


## The second beat, and the rows other classes read whole (gait, tempo).
static func _rest(k: KrumpTable, t: DataTable) -> void:
	var echo: Dictionary = t.object(t.raw, "echo")
	k.echo_attack = StringName(t.text(echo, "attack"))
	k.echo_after = maxi(BossAttack.ticks(t.num(echo, "after_s")), 1)
	k.echo_damage = t.num(echo, "damage")
	k.echo_reach_k = t.num(echo, "reach_k")
	k.echo_guard_drain = t.num(echo, "guard_drain")
	var gait: Dictionary = t.object(t.raw, "gait")
	k.gait_suit = t.object(gait, "suit")
	k.gait_general = t.object(gait, "general")
	k.tempo = t.object(t.raw, "tempo")
	k.beat = t.object(t.raw, "beat")
	k.duel_rows = t.object(t.raw, "duel_rows")
	k.fence = t.object(t.raw, "fence")
	k.stride = t.object(t.raw, "stride")
