extends RefCounted
## One attempt owns the specialist choice and release latch. Releasing the
## answer button never counts as a lift, even when retrying the same rig.
var _armed: bool = false
var _expert: bool = false


func choose(c: ShiftCase01) -> void:
	if c.row == c.choices() - 1:
		c.leave()
		return
	if c.page == ShiftCase01.Page.JOB:
		_expert = c.row == 0
	_armed = false
	if _expert:
		c.choose_leader(ShiftQuay01.SPECIALIST[c.site])
	c.trades.start(c.site, _expert, c.trust[c.leader], c.signer)
	c.rounds += 1
	c.age = 0
	c.mode = ShiftCase01.Mode.WORK


func operate(c: ShiftCase01, cmd: ShiftCommand01) -> void:
	if cmd.back:
		c.leave()
		return
	if not _armed:
		_armed = not cmd.hold and not cmd.press
		return
	var before: int = c.trades.errors
	var result: int = c.trades.advance(cmd)
	c.sound = c.trades.sound
	c.misses += c.trades.errors - before
	if result == 0:
		return
	if result < 0:
		c.talk(ShiftCase01.Page.RETRY)
		return
	c.count += 1
	c.evidence[c.site] = true
	c.dossier.record(ShiftCase01.RECORDS[c.site - 1])
	if _expert:
		c.trust[c.leader] = true
	elif c.trades.errors == 0 and c.copied_key < 0:
		c.copied_key = c.site
	c.sound = &"objective_ping"
	c.talk(ShiftCase01.Page.FINDING)
