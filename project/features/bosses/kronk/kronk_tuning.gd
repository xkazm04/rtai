class_name KronkTuning
extends RefCounted
## Kronk's own numbers (data/tables/kronk.json, gtai.kronk/1), seconds turned into 60 Hz ticks
## once here. Kronk-only: the shared boss framework never reads this table.

const TABLE: String = "res://data/tables/kronk.json"
const SCHEMA: String = "gtai.kronk/1"

static var _shipped: KronkTuning = null

## The attacks the crane boom drops anywhere in its reach, and the reach from his centre.
var reach_attacks: Array[StringName] = []
var reach_min_m: float = 3.0
var reach_max_m: float = 9.0
var orbit_m: float = 6.0
var halo_count: int = 6
var halo_per_cultist: int = 2
var halo_max: int = 10
var chunk_hp: float = 3.0
var chunk_radius_m: float = 0.7
## Radians the halo turns per tick.
var spin: float = 0.0
var regrow_ticks: int = 150
var cultist_regrow_k: float = 0.6
var after_hurl_ticks: int = 300
var hurl_attack: StringName = &""
var hurl_min: int = 3
var pull_attack: StringName = &""
var pull_mps: float = 20.0
var pull_ticks: int = 54
var pull_stop_m: float = 5.0
## His mass (`weight`): the walk's acceleration and braking (m/s2), how far ahead of Rivet he
## heads (s), the lurch's crouch and landing, and the stuns he shrugs off (shorter than this).
var accel_mps2: float = 9.0
var brake_mps2: float = 14.0
var lead_s: float = 0.35
var crouch_ticks: int = 12
var land_ticks: int = 9
## He lurches only with this much ground (m) to cover beyond his keep distance.
var lurch_min_m: float = 3.0
## He keeps this far (m) below the floor's far edge: the tall body stays on screen.
var headroom_m: float = 6.5
## The step back from a Rivet at his feet: how far, how fast, how often, and how far inside
## keep_m Rivet must be.
var back_m: float = 2.2
var back_mps: float = 5.0
var back_cd_ticks: int = 240
var back_when_m: float = 1.2
var shrug_ticks: int = 24
## A hit's shove moves him this share of what it moves another boss (FightShove.mass_k).
var shoved_k: float = 1.0
## After a heavy blow's recovery the next pick waits only this long (ticks), not the gap.
var heavy_gap_ticks: int = 3
## The blow after a lurch's landing is one of these when one fits (KronkMoves._after_landing).
var land_rows: Array[StringName] = []
## The magnet in the ground after a slam (`magnet`): how long it can be hit, its size, the share
## of that damage Kronk takes, the damage that jams it, how long, and the rows a jam turns off.
var magnet_stuck_ticks: int = 48
var magnet_radius_m: float = 1.3
var magnet_hp_k: float = 1.0
var magnet_jam_hp: float = 30.0
var magnet_jam_ticks: int = 420
var magnet_rows: Array[StringName] = []
## Jammed, his lurch comes back this much sooner.
var jam_lurch_cd_k: float = 0.5
## How he learns the player (`adapt`): a row's weight scale gains this when its blow reached
## Rivet, loses this when he got out, and stays between least and most.
var adapt_gain: float = 0.3
var adapt_loss: float = 0.15
var adapt_least: float = 0.6
var adapt_most: float = 1.8
## The storm (`storm`): from this phase index on his lurch lands as a quake (radius, damage),
## its cooldown is scaled, and the halo turns faster.
var storm_phase: int = 1
var quake_radius_m: float = 4.6
var quake_damage: float = 8.0
var storm_lurch_cd_k: float = 0.6
var storm_spin_k: float = 2.0
var storm_crouch_ticks: int = 0
## A blow that cost Rivet hp throws him (`shove`): how far for a heavy and a quick one, how fast.
var shove_heavy_m: float = 3.0
var shove_quick_m: float = 1.2
var shove_mps: float = 14.0
## The duel's own row numbers and extra rows (`duel`, KronkDuel).
var duel_rows: Dictionary[StringName, Dictionary] = {}
var duel_extra: Array[StringName] = []
var duel_after: StringName = &""
## The duel's stance numbers laid over bosses.json's (`duel.stance`, n38): what breaks him.
var duel_stance: Dictionary = {}
## The solid scrap heaps, as rects round the arena's centre.
var heaps: Array[Rect2] = []
var errors: Array[String] = []


static func shipped() -> KronkTuning:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> KronkTuning:
	var s: KronkTuning = KronkTuning.new()
	var r: Dictionary = t.object(t.raw, "reach")
	for id: Variant in t.array(r, "attacks"):
		s.reach_attacks.append(StringName(str(id)))
	s.reach_min_m = t.num(r, "min_m")
	s.reach_max_m = t.num(r, "max_m")
	_read_halo(t, s)
	var p: Dictionary = t.object(t.raw, "pull")
	s.pull_attack = StringName(t.text(p, "attack"))
	s.pull_mps = t.num(p, "mps")
	s.pull_ticks = BossAttack.ticks(t.num(p, "max_s"))
	s.pull_stop_m = t.num(p, "stop_m")
	_read_weight(t, s)
	_read_magnet(t, s)
	_read_duel(t, s)
	var sh: Dictionary = t.object(t.raw, "shove")
	s.shove_heavy_m = t.num(sh, "heavy_m")
	s.shove_quick_m = t.num(sh, "quick_m")
	s.shove_mps = t.num(sh, "mps")
	var st: Dictionary = t.object(t.raw, "storm")
	s.storm_phase = t.integer(st, "phase")
	s.quake_radius_m = t.num(st, "quake_radius_m")
	s.quake_damage = t.num(st, "quake_damage")
	s.storm_lurch_cd_k = t.num(st, "lurch_cd_k")
	s.storm_spin_k = t.num(st, "halo_spin_k")
	s.storm_crouch_ticks = BossAttack.ticks(t.num(st, "crouch_s"))
	var a: Dictionary = t.object(t.raw, "adapt")
	s.adapt_gain = t.num(a, "gain")
	s.adapt_loss = t.num(a, "loss")
	s.adapt_least = t.num(a, "least")
	s.adapt_most = t.num(a, "most")
	for row: Variant in t.array(t.raw, "heaps"):
		var h: Dictionary = row if row is Dictionary else {}
		var size: Vector2 = t.vec(h, "size")
		s.heaps.append(Rect2(t.vec(h, "at") - size * 0.5, size))
	s.errors = t.errors()
	return s


static func _read_halo(t: DataTable, s: KronkTuning) -> void:
	var h: Dictionary = t.object(t.raw, "halo")
	s.orbit_m = t.num(h, "orbit_m")
	s.halo_count = t.integer(h, "count")
	s.halo_per_cultist = t.integer(h, "per_cultist")
	s.halo_max = t.integer(h, "max")
	s.chunk_hp = t.num(h, "chunk_hp")
	s.chunk_radius_m = t.num(h, "chunk_radius_m")
	s.spin = deg_to_rad(t.num(h, "spin_dps")) * SimClock.TICK_DT
	s.regrow_ticks = BossAttack.ticks(t.num(h, "regrow_s"))
	s.cultist_regrow_k = t.num(h, "cultist_regrow_k")
	s.after_hurl_ticks = BossAttack.ticks(t.num(h, "after_hurl_s"))
	s.hurl_attack = StringName(t.text(h, "hurl_attack"))
	s.hurl_min = t.integer(h, "hurl_min")


static func _read_weight(t: DataTable, s: KronkTuning) -> void:
	var w: Dictionary = t.object(t.raw, "weight")
	s.accel_mps2 = t.num(w, "accel_mps2")
	s.brake_mps2 = t.num(w, "brake_mps2")
	s.lead_s = t.num(w, "lead_s")
	s.crouch_ticks = BossAttack.ticks(t.num(w, "crouch_s"))
	s.land_ticks = BossAttack.ticks(t.num(w, "land_s"))
	s.lurch_min_m = t.num(w, "lurch_min_m")
	s.headroom_m = t.num(w, "headroom_m")
	var b: Dictionary = t.object(w, "back")
	s.back_m = t.num(b, "m")
	s.back_mps = t.num(b, "mps")
	s.back_cd_ticks = BossAttack.ticks(t.num(b, "cd_s"))
	s.back_when_m = t.num(b, "when_m")
	s.shrug_ticks = BossAttack.ticks(t.num(w, "shrug_s"))
	s.shoved_k = t.num(w, "shoved_k")
	s.heavy_gap_ticks = BossAttack.ticks(t.num(w, "heavy_gap_s"))
	for v: Variant in w.get("land_rows", []):
		s.land_rows.append(StringName(str(v)))


static func _read_magnet(t: DataTable, s: KronkTuning) -> void:
	var m: Dictionary = t.object(t.raw, "magnet")
	s.magnet_stuck_ticks = BossAttack.ticks(t.num(m, "stuck_s"))
	s.magnet_radius_m = t.num(m, "radius_m")
	s.magnet_hp_k = t.num(m, "hp_k")
	s.magnet_jam_hp = t.num(m, "jam_hp")
	s.magnet_jam_ticks = BossAttack.ticks(t.num(m, "jam_s"))
	s.jam_lurch_cd_k = t.num(m, "jam_lurch_cd_k")
	for id: Variant in t.array(m, "rows"):
		s.magnet_rows.append(StringName(str(id)))


static func _read_duel(t: DataTable, s: KronkTuning) -> void:
	var du: Dictionary = t.object(t.raw, "duel")
	s.duel_after = StringName(t.text(du, "after"))
	s.duel_stance = t.object(du, "stance")
	for id: Variant in t.array(du, "extra"):
		s.duel_extra.append(StringName(str(id)))
	var rows: Dictionary = t.object(du, "rows")
	for id: Variant in rows:
		s.duel_rows[StringName(str(id))] = rows[id] if rows[id] is Dictionary else {}
