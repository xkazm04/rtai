class_name RivetKnockFeed
extends Node
## n44 (--impact-n44), view only: the stage's Rivet goes down when a car hits him. The city's own
## figure of him had the drawn knock-down (RivetKnock: the throw, the slide, the lying, the kneel);
## the fighter the roam and quest stages draw slid along on his feet. After ArenaRigs has filled
## the feed (its child, at its priority), row 0 gets the same mark and flag, and the hit its sound.

const CUES: Array[StringName] = [&"ghost_slam", &"player_hit"]  # the crash pitched down; his hurt

var _rigs: CharacterRigs
var _arena: CombatArena
## The city the stage follows (null: none), asked each frame.
var _city: Callable
var _down: bool = false


static func attach(host: Node, rigs: CharacterRigs, arena: CombatArena, city: Callable) -> void:
	if not CarKnock.on():
		return
	var n: RivetKnockFeed = RivetKnockFeed.new()
	n._rigs = rigs
	n._arena = arena
	n._city = city
	n.process_priority = host.process_priority
	host.add_child(n)


func _process(_delta: float) -> void:
	var city: CitySystem = _city.call()
	var body: RivetBody = city.body if city != null else null
	var down: bool = body != null and body.on and body.knocked()
	if down and not _down:
		_crash(_arena)
	_down = down
	var rig: CutRig = _rigs.rig_for(_arena.rivet.id)
	if rig == null or _rigs.feed.count == 0:
		return
	if not down:
		if rig.has_meta(RivetKnock.KNOCK):
			rig.remove_meta(RivetKnock.KNOCK)
		return
	_rigs.feed.flags[0] = _rigs.feed.flags[0] | RigFeed.Flag.DOWN
	if not rig.has_meta(RivetKnock.KNOCK):
		var h: Vector2 = body.knock_heading
		rig.set_meta(RivetKnock.KNOCK, Vector3(h.x, h.y, float(_arena.tick)))


static func _crash(arena: CombatArena) -> void:
	var play: Callable = arena.get_meta(ImpactSound.KEY, Callable())
	if play.is_valid():
		for cue: StringName in CUES:
			play.call(cue, arena.rivet.pos, arena.tick)
