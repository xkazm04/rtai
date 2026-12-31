class_name RoamSquadAhead
extends Node
## n45 riot-ready: the riot and SWAT officers' sheets, read before the first of them comes near.
## FightWarm asks for all of a kind's sheets in the frame it first sees him stand: some twenty
## large ones unpacked side by side, and for six frames everything else ran two to three times
## slower (20 to 29 ms). Here they are read from the wanted level on that sends such a crew, ONE
## at a time. StreetStrips keeps them, as it does the ones FightWarm asks for; what is still
## missing when he stands there FightWarm asks for as before. Only WHEN a sheet is read moves.

## The wanted level from which a crew is a squad (CityChase, SimPoliceCars, SimCarCrew).
const SQUAD_LEVEL: int = 3

var _pocket: RoamPocket = null
## Where FirstKillWarm mounts the fight's FightWarm, which has every kind's list since the load.
var _view: Node = null
var _begun: bool = false
var _left: PackedStringArray = PackedStringArray()
var _asked: String = ""
var _read: int = 0


## Under `view`, for the fight of `pocket`; null where no worker may decode (headless).
static func attach(view: Node, pocket: RoamPocket) -> RoamSquadAhead:
	if not TextureThreads.allowed() or not StreetStrips.enabled() or pocket.heat == null:
		return null
	var ahead: RoamSquadAhead = RoamSquadAhead.new()
	ahead.name = "RoamSquadAhead"
	ahead._pocket = pocket
	ahead._view = view
	view.add_child(ahead)
	return ahead


func _process(_delta: float) -> void:
	if not _begun:
		if _pocket.heat.meter.level < SQUAD_LEVEL:
			return
		_begun = true
		_left = sheets(_view.get_node_or_null(^"FightWarm") as FightWarm)
	if step():
		set_process(false)
		Log.info("roam", "squad sheets read ahead: %d" % _read)


## Takes the sheet asked for once it is in, and asks for the next; true when none is left.
func step() -> bool:
	if not StreetStrips.collect_if_ready(_asked):
		return false
	_asked = ""
	while not _left.is_empty() and _asked.is_empty():
		var path: String = _left[0]
		_left.remove_at(0)
		if not StreetStrips.known(path):
			StreetStrips.prefetch(path)
			_asked = path
			_read += 1
	return _asked.is_empty()


## What `warm` would ask for when the squad's two kinds stand there; nothing with it off.
static func sheets(warm: FightWarm) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if warm != null:
		for art: int in [RoamCops.RIOT_ART, RoamCops.SWAT_ART]:
			var kind: StringName = RoamCops.archetype(art)
			var known: bool = warm._lists.has(kind)
			out.append_array(warm._lists[kind] if known else FightWarm.paths(kind, warm.view_art))
	return out
