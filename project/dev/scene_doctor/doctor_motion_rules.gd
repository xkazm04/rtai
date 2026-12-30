class_name DoctorMotionRules
extends RefCounted
## What has to be compared over time: somebody who moves over the ground while his picture stands
## still, and somebody who is there or gone from one tick to the next inside the picture.

## Two steps of the walk sheet are 0.72 m: this far on one drawing is a glide.
const GLIDE_M: float = 1.0
const GLIDE_MPS: float = 0.5
## A body that changes hands (crowd to fighter, traffic to wreck) is gone and there within these.
const HANDOVER_TICKS: int = 12
const HANDOVER_M: float = 2.0
const JUMP_M: Dictionary[StringName, float] = {&"person": 1.4, &"car": 3.0}
## Nothing is judged before the scene has filled itself.
const WARM_TICKS: int = 45
const INSIDE_M: Dictionary[StringName, float] = {&"person": 0.8, &"car": 1.5}


class Track:
	var thing: DoctorThing
	var tick: int = 0
	var pose_at: int = 0
	var metres: float = 0.0


class Change:
	var thing: DoctorThing
	var tick: int = 0
	var came: bool = false
	var finding: DoctorFinding = null


var _findings: DoctorFindings
var _tracks: Dictionary[String, Track] = {}
var _changes: Array[Change] = []
var _first: int = -1


func _init(findings: DoctorFindings) -> void:
	_findings = findings


func check(s: DoctorSample) -> void:
	_first = s.tick if _first < 0 else _first
	var warm: bool = s.tick - _first < WARM_TICKS
	_changes = _changes.filter(func(c: Change) -> bool: return s.tick - c.tick <= HANDOVER_TICKS)
	var here: Dictionary[String, bool] = {}
	for t: DoctorThing in s.cars + s.people:
		here[t.id] = true
		var track: Track = _tracks.get(t.id)
		if track == null:
			track = Track.new()
			track.pose_at = s.tick
			_tracks[t.id] = track
			_change(s, t, true, warm)
		else:
			_moved(s, track, t, warm)
		track.thing = t
		track.tick = s.tick
	for id: String in _tracks.keys():
		if not here.has(id):
			var gone: DoctorThing = _tracks[id].thing
			@warning_ignore("return_value_discarded")
			_tracks.erase(id)
			_change(s, gone, false, warm)


func _moved(s: DoctorSample, track: Track, t: DoctorThing, warm: bool) -> void:
	var step: float = track.thing.pos.distance_to(t.pos)
	if step > JUMP_M[t.kind] and t.fades and not track.thing.fades:
		_change(s, track.thing, false, warm)  # the same number, another man: he gets out of a car
		_change(s, t, true, warm)
		return
	if step > JUMP_M[t.kind] and s.in_picture(t.pos, 0.5) and not t.busy and not warm:
		var what: String = "%s jumps %.1f m in one tick" % [t.who, step]
		_findings.report(&"pops", [t], what, 40.0 + step * 10.0, s.tick).pair = true
	if t.kind != DoctorThing.PERSON:
		return
	if t.pose == 0:
		if t.alive and s.in_picture(t.pos):
			var who: String = t.who.get_slice(" (", 0)
			_findings.unread[who] = _findings.unread.get(who, 0) + 1
		return
	_findings.looked(&"glides")
	var fresh: bool = t.pose != track.thing.pose or t.busy or not t.alive or step > 1.0
	if fresh or step < 0.0005:
		track.metres = 0.0 if fresh else track.metres
		track.pose_at = s.tick
		return
	track.metres += step
	var mps: float = track.metres / maxf((s.tick - track.pose_at) * SimClock.TICK_DT, 0.05)
	if track.metres >= GLIDE_M and mps >= GLIDE_MPS and s.in_picture(t.pos, 0.3):
		var what: String = "%s slides %.1f m on one drawing" % [t.who, track.metres]
		var f: DoctorFinding = _findings.report(
			&"glides", [t], what, 30.0 + track.metres * 12.0, s.tick
		)
		f.what = what


## `t` is new to the picture, or gone from it. A body of the same kind that goes or comes beside
## it within a moment is the same body in other hands, and the pair cancels out.
func _change(s: DoctorSample, t: DoctorThing, came: bool, warm: bool) -> void:
	_findings.looked(&"pops")
	var other: Change = _same_body(t, came)
	if other != null:
		if other.finding != null:
			_findings.withdraw(other.finding)
		_changes.erase(other)
		return
	var change: Change = Change.new()
	change.thing = t
	change.tick = s.tick
	change.came = came
	if not warm and not t.fades and s.in_picture(t.pos, INSIDE_M[t.kind]):
		var what: String = "%s %s" % [t.who, "is suddenly there" if came else "is suddenly gone"]
		what += "" if t.alive else " (dead)"
		change.finding = _findings.report(&"pops", [t], what, 65.0 if t.alive else 40.0, s.tick)
		change.finding.pair = true
	_changes.append(change)


## Who went (or came) nearest to where `t` comes (or goes). The nearest, not the first: of two men
## side by side who change hands in one tick the first took the second's place, and the second was
## called suddenly there.
func _same_body(t: DoctorThing, came: bool) -> Change:
	var best: Change = null
	var near: float = HANDOVER_M
	for c: Change in _changes:
		var d: float = c.thing.pos.distance_to(t.pos)
		if c.came != came and c.thing.kind == t.kind and d < near:
			best = c
			near = d
	return best
