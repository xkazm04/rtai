class_name KronkPressTuning
extends RefCounted
## kronk.json `press` (KronkPress): how Kronk keeps at Rivet through his own blows under
## --boss-brain. Read once; seconds stay seconds here (KronkPress turns them into ticks).

const TABLE: String = "res://data/tables/kronk.json"
const SCHEMA: String = "gtai.kronk/1"

static var _shipped: KronkPressTuning = null

## Off: the meter still counts, nothing moves (the before of the measurement).
var on: bool = true
## How fast a slam's ring follows Rivet over the floor (m/s).
var ring_mps: float = 9.0
## Per row: the seconds of its tell left once it stops following Rivet. A reach row's ring
## follows (KronkPress); any other row listed here has its aim let free on the tell's first tick
## and the shared tracker follows Rivet until then.
var lock_s: Dictionary[StringName, float] = {}
## A tell is dropped when Rivet is this far beyond its reach before the lock, and the row may
## come back after cancel_cd_s.
var cancel_m: float = 1.5
var cancel_cd_s: float = 0.5
## His pace through a tell and the end of a recovery, as a share of his walk.
var walk_k: float = 0.5
## In a recovery: his turn rate's share, and the share of the recovery before he walks on.
var turn_k: float = 0.5
var walk_from_k: float = 0.5
## The reaction triggers (BossReactions `on`) he answers only from what he sees once he is free.
var fresh: Array[StringName] = []
## Rows he walks on through for their whole tell (the far blows: he comes on while the magnet
## charges or the halo gathers, and the blow comes from where he started).
var advance: Array[StringName] = []
## A parried blow sets his recovery back this long (s): the stagger.
var reel_s: float = 0.0
## and stumbles him this far (m) back off Rivet.
var stumble_m: float = 0.0
## A hit while he reels takes this many times its hp (the counter after a parry; 1 = none).
var counter_k: float = 1.0
var errors: Array[String] = []


static func shipped() -> KronkPressTuning:
	if _shipped == null:
		_shipped = from_table(DataTable.open(TABLE, SCHEMA))
	return _shipped


static func from_table(t: DataTable) -> KronkPressTuning:
	var s: KronkPressTuning = KronkPressTuning.new()
	var p: Dictionary = t.object(t.raw, "press")
	s.on = p.get("on", true) == true
	s.ring_mps = t.num(p, "ring_mps")
	var locks: Dictionary = t.object(p, "lock_s")
	for id: Variant in locks:
		s.lock_s[StringName(str(id))] = t.num(locks, str(id))
	s.cancel_m = t.num(p, "cancel_m")
	s.cancel_cd_s = t.num(p, "cancel_cd_s")
	s.walk_k = t.num(p, "walk_k")
	s.turn_k = t.num(p, "turn_k")
	s.walk_from_k = t.num(p, "walk_from_k")
	s.reel_s = t.num(p, "reel_s")
	s.stumble_m = t.num(p, "stumble_m")
	s.counter_k = t.num(p, "counter_k")
	for row: Variant in t.array(p, "advance"):
		s.advance.append(StringName(str(row)))
	for row: Variant in t.array(p, "fresh"):
		s.fresh.append(StringName(str(row)))
	s.errors = t.errors()
	return s
