class_name ShiftCase01
extends RefCounted
## A fork in the paperwork. Two independent logs clear the crew. A trusted
## partner can instead vouch at the union table and owe a shift to the port.
enum Mode { TALK, WALK, WORK }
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
	BONDED
}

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
var evidence: Array[bool] = [false, false, false, false]
var trust: Array[bool] = [false, false, false]
var debt: bool = false
var warned: bool = false
var outcome: StringName = &""
var sound: StringName = &""
var trades := ShiftTrial01.new()
var quay := ShiftQuay01.new()
var misses: int = 0
var rounds: int = 0
var orders: int = 0
var seal: int = 0
var swaps: int = 0
var _expert: bool = false
var _armed: bool = false
var _bench := preload("res://dev/field/shift/verdict.gd").new()


func advance(cmd: ShiftCommand01) -> void:
	tick += 1
	age += 1
	sound = &""
	if quay.open:
		seal = mini(120, seal + 1)
	match mode:
		Mode.TALK:
			_conversation(cmd)
		Mode.WALK:
			_explore(cmd)
		Mode.WORK:
			_work(cmd)


func _conversation(cmd: ShiftCommand01) -> void:
	if cmd.row >= 0 and cmd.row < choices():
		row = cmd.row
	if cmd.step != 0:
		row = posmod(row + cmd.step, choices())
		sound = &"ui_click"
	if cmd.back and page not in [Page.DENIED, Page.CLEARED, Page.BONDED]:
		leave()
	elif cmd.press and age >= 8:
		orders += 1
		sound = &"ui_confirm"
		_answer()


func _explore(cmd: ShiftCommand01) -> void:
	if cmd.member >= 0 and cmd.member != leader:
		_choose(cmd.member)
	var arrival: int = quay.advance(cmd)
	if arrival < 0:
		return
	quay.stop()
	site = arrival
	if site < ShiftQuay01.Site.EXIT:
		quay.at = ShiftQuay01.SPOTS[site]
	sound = &"ui_confirm"
	match arrival:
		ShiftQuay01.Site.EXIT, ShiftQuay01.Site.SERVICE:
			outcome = &"win"
		ShiftQuay01.Site.DESK:
			talk(Page.CHALLENGE)
		ShiftQuay01.Site.CAFE:
			talk(Page.WITNESS if signer < 0 else Page.ENDORSE)
		_:
			talk(Page.FINDING if evidence[site] else Page.JOB)


func _work(cmd: ShiftCommand01) -> void:
	if cmd.back:
		leave()
		return
	if not _armed:
		_armed = not cmd.hold and not cmd.press
		return
	var before: int = trades.errors
	var result: int = trades.advance(cmd)
	sound = trades.sound
	misses += trades.errors - before
	if result == 0:
		return
	if result < 0:
		talk(Page.RETRY)
		return
	count += 1
	evidence[site] = true
	if _expert:
		trust[leader] = true
	sound = &"objective_ping"
	talk(Page.FINDING)


func talk(next: Page) -> void:
	page = next
	mode = Mode.TALK
	row = 0
	age = 0


func leave() -> void:
	age = 0
	row = 0
	mode = Mode.WALK


func _choose(member: int) -> void:
	if leader != member:
		swaps += 1
		leader = member
		sound = &"servo"


func _begin(expert: bool) -> void:
	_armed = false
	_expert = expert
	if expert:
		_choose(ShiftQuay01.SPECIALIST[site])
	trades.start(site, expert, trust[leader])
	rounds += 1
	age = 0
	mode = Mode.WORK


func choices() -> int:
	match page:
		Page.DENIED, Page.CLEARED, Page.BONDED:
			return 1
		Page.FAVOR, Page.REFUSAL, Page.ENDORSE, Page.FINDING, Page.RETRY:
			return 2
	return 3


func _answer() -> void:
	match page:
		Page.JOB:
			if row == 2:
				leave()
			else:
				_begin(row == 0)
		Page.RETRY:
			if row == 0:
				_begin(_expert)
			else:
				leave()
		_:
			_bench.answer(self)


func other_partner() -> int:
	# Crew slot 0 belongs to Rivet. Slots 1 and 2 work their respective stations.
	return 2 if asked == 1 else 1


func referral() -> int:
	if page == Page.FAVOR:
		return ShiftQuay01.Site.CAFE
	if page == Page.REFUSAL:
		var mate: int = other_partner()
		if not evidence[asked]:
			return asked
		if not evidence[mate]:
			return mate
	return ShiftQuay01.Site.DESK
