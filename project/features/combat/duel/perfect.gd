class_name Perfect
extends RefCounted
## THE definition of a perfect defence (night n39, perfect.json, one row). Every lane that pays or
## shows a perfect parry or a perfect dodge asks timed(): the defence economy (BossDefence), the
## souls (SoulAnswer), the impact layer (ClashWatch), Rivet's beats, the street (PerfectStreet).
##   parry: the round or blow met a FRESH guard in its first parry_ticks (PerfectTiming keeps the
##          age: fresh = down rearm_ticks before the raise, not broken since; one per raise; a
##          fresh raise that turned nothing doubles that wait until the guard turns something).
##   dodge: it crossed him in the first dodge_ticks of the roll's invulnerable frames.
## Do not time a perfect anywhere else: read the row here, or ask.

const PATH: String = "res://data/tables/perfect.json"
const SCHEMA: String = "gtai.perfect/1"
const PARRY: StringName = &"parry"
const DODGE: StringName = &"dodge"

static var _shared: Perfect

var parry_ticks: int = 4
var rearm_ticks: int = 24
## A fresh raise that turned nothing doubles the wait before the next one, up to this.
var whiff_max_ticks: int = 96
var dodge_ticks: int = 5
## The street (--rivet-feel): ticks the attacker of a perfectly parried blow or round stands
## open, and how far away he may be (m).
var street_stagger_ticks: int = 72
var street_reach_m: float = 16.0


static func row() -> Perfect:
	if _shared == null:
		_shared = Perfect.new()
		var t: DataTable = DataTable.open(PATH, SCHEMA)
		var data: Dictionary = t.object(t.object(t.raw, "rows"), "defence")
		_shared.parry_ticks = t.integer(data, "parry_ticks")
		_shared.rearm_ticks = t.integer(data, "rearm_ticks")
		_shared.whiff_max_ticks = t.integer(data, "whiff_max_ticks")
		_shared.dodge_ticks = t.integer(data, "dodge_ticks")
		_shared.street_stagger_ticks = t.integer(data, "street_stagger_ticks")
		_shared.street_reach_m = t.num(data, "street_reach_m")
		if not t.errors().is_empty():
			Log.error("perfect", ", ".join(t.errors()))
	return _shared


## The one function. `age`: ticks since the fresh guard came up (PerfectTiming.age) for a parry,
## ticks into the roll's invulnerable frames (PlayerMotion.iframe_age) for a dodge; negative =
## nothing armed.
static func timed(kind: StringName, age: int) -> bool:
	var limit: int = row().dodge_ticks if kind == DODGE else row().parry_ticks
	return age >= 0 and age < limit


## A contact on this guard right now would be (or, later the same tick, was) a perfect parry.
static func parry(t: PerfectTiming) -> bool:
	return t != null and timed(PARRY, t.age)


## A round or blow crossing Rivet right now is perfectly dodged.
static func dodge(motion: PlayerMotion) -> bool:
	return motion != null and timed(DODGE, motion.iframe_age())
