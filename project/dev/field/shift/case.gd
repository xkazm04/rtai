class_name ShiftCase01
extends RefCounted
## Two traces buy a place in Brine’s book. Bringing a witness makes either
## betrayal possible. Quest facts keep their stable IDs across changes of setting.
enum Mode { TALK, WALK, WORK }
enum Hire { NONE, BRINE, FUSE, GILT, CREW }
enum Page {
	CHALLENGE,
	PROVE,
	FAVOR,
	JOB,
	FINDING,
	RETRY,
	WITNESS,
	REFUSAL,
	ENDORSE,
	OWE,
	TESTIFY,
	WARNING,
	DENIED,
	CLEARED,
	BONDED,
	CROSS,
	BLOWBACK,
	CALL,
	PAID
}

const RECORDS: Array[StringName] = [&"seal", &"weight", &"tram"]

var mode: Mode = Mode.TALK
var page: Page = Page.CHALLENGE
var tick: int = 0
var age: int = 0
var row: int = 0
var site: int = 0
var leader: int = 0
var signer: int = -1
var asked: int = 1
var count: int = 0
var dossier := FieldEvidence.new()
var aired: int = -1
var evidence: Array[bool] = [false, false, false, false]
var trust: Array[bool] = [false, false, false]
var debt: bool = false
var copied_key: int = -1
var caller: Hire = Hire.NONE
var employer: Hire = Hire.NONE
var paid: int = -1
var warned: bool = false
var outcome: StringName = &""
var sound: StringName = &""
var trades := ShiftTrial01.new()
var quay := ShiftQuay01.new()
var misses: int = 0
var rounds: int = 0
var orders: int = 0
var seal: int = 0
var ride := preload("res://dev/field/shift/ride.gd").new()
var swaps: int = 0
var _jobs := preload("res://dev/field/shift/jobs.gd").new()
var _bench := preload("res://dev/field/shift/verdict.gd").new()


func advance(cmd: ShiftCommand01) -> void:
	tick += 1
	age += 1
	sound = &""
	if ride.elapsed >= 0:
		if ride.done(cmd.press):
			outcome = &"win"
		sound = ride.effect()
		return
	if aired >= 0:
		aired += 1
		if aired in [18, 60]:
			sound = &"impact_wreck_thud"
	if paid >= 0:
		paid += 1
		if paid == 20:
			sound = &"servo" if freed() else &"cash_ding"
	if quay.open:
		seal = mini(120, seal + 1)
	match mode:
		Mode.TALK:
			_conversation(cmd)
		Mode.WALK:
			_explore(cmd)
		Mode.WORK:
			_jobs.operate(self, cmd)


func presenting() -> bool:
	if ride.elapsed >= 0:
		return true
	if page == Page.PAID and freed():
		return paid < 71
	return page == Page.BLOWBACK and aired < 94


func _conversation(cmd: ShiftCommand01) -> void:
	if presenting():
		return
	if cmd.row >= 0 and cmd.row < choices():
		row = cmd.row
	if cmd.step != 0:
		row = posmod(row + cmd.step, choices())
		sound = &"ui_click"
	if cmd.back and page == Page.CALL:
		talk(Page.BLOWBACK)
	elif (
		cmd.back and page not in [Page.DENIED, Page.CLEARED, Page.BONDED, Page.BLOWBACK, Page.PAID]
	):
		leave()
	elif cmd.press and age >= 8:
		orders += 1
		sound = &"ui_confirm"
		if page in [Page.JOB, Page.RETRY]:
			_jobs.choose(self)
		else:
			_bench.answer(self)


func _explore(cmd: ShiftCommand01) -> void:
	if cmd.study:
		quay.moved = false
		return
	if available(cmd.member):
		choose_leader(cmd.member)
	var arrival: int = quay.advance(cmd)
	if arrival < 0:
		return
	quay.stop()
	site = arrival
	if site < ShiftQuay01.Site.EXIT:
		quay.at = ShiftQuay01.SPOTS[site]
	sound = &"ui_confirm"
	match arrival:
		ShiftQuay01.Site.EXIT:
			ride.elapsed = 0
		ShiftQuay01.Site.SERVICE:
			outcome = &"win"
		ShiftQuay01.Site.DESK:
			talk(Page.CHALLENGE)
		ShiftQuay01.Site.CAFE:
			talk(Page.WITNESS if signer < 0 else Page.ENDORSE)
		_:
			talk(Page.FINDING if evidence[site] else Page.JOB)


func talk(next: Page) -> void:
	page = next
	mode = Mode.TALK
	row = 0
	age = 0


func leave() -> void:
	age = 0
	row = 0
	mode = Mode.WALK


func available(member: int) -> bool:
	return member >= 0 and member < trust.size() and not (debt and member == signer)


func next_leader(direction: int) -> int:
	var candidate := posmod(leader + direction, 3)
	return candidate if available(candidate) else posmod(candidate + direction, 3)


func freed() -> bool:
	return employer in [Hire.FUSE, Hire.CREW]


func carries_gold() -> bool:
	return employer in [Hire.GILT, Hire.CREW] or (employer == Hire.BRINE and not debt)


func hire(boss: Hire) -> void:
	employer = boss
	paid = 0
	if not available(leader):
		choose_leader(0)


func choose_leader(member: int) -> void:
	if leader != member:
		swaps += 1
		leader = member
		sound = &"servo"


func leverage() -> bool:
	return signer >= 1 and trust[signer] and dossier.supports(RECORDS)


func choices() -> int:
	return _bench.choices(self)
