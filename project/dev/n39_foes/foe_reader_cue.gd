class_name FoeReaderCue
extends RefCounted
## What a player can see of a new kind's attack right now, as FoeReaderPilot reads it: the lock
## of a line attack (leap, hook), a canister in the air, a close blow winding up, the hook's
## bite, or a snapper's neck coiling back (he stops walking into it). `key` names the one
## attack (a cue is reacted to once), `blow_at` is the tick the blow reaches him (-1 when a guard
## is no answer: a canister's landing counts, a reel does not).

const LINE: int = 0
const SHELL: int = 1
const CLOSE: int = 2
const REEL: int = 3
const COIL: int = 4

var kind: int = LINE
var key: String = ""
var blow_at: int = -1
var spot: Vector2 = Vector2.INF


static func make(p_kind: int, id: int, attack: int, p_blow_at: int) -> FoeReaderCue:
	var cue: FoeReaderCue = FoeReaderCue.new()
	cue.kind = p_kind
	cue.key = "%d:%d:%d" % [id, p_kind, attack]
	cue.blow_at = p_blow_at
	return cue


## The cue `brain` of fighter `h` shows at `tick` (null = nothing a player would react to).
static func of(brain: NewFoeBrain, h: Fighter, tick: int) -> FoeReaderCue:
	var lobber: LobberBrain = brain as LobberBrain
	if lobber != null and lobber.shell_lands >= 0 and not lobber.shell_back:
		var cue: FoeReaderCue = make(SHELL, h.id, lobber.shell_began, lobber.shell_lands)  # one a lob
		cue.spot = lobber.shell_to
		return cue
	var winch: WinchBrain = brain as WinchBrain
	if winch != null and winch.latched:
		return make(REEL, h.id, brain.attack_no, -1)
	if winch != null and winch.phase == WinchBrain.P_REEL:
		return null
	if brain is SnapperBrain and brain.phase == SnapperBrain.P_WIND and not _locked(brain, tick):
		return make(COIL, h.id, brain.attack_no, brain.lands_at)  # the neck coiled back: a trap set
	if brain.attacking() and brain.pose == NewFoeBrain.TELL_B:
		return make(CLOSE, h.id, brain.attack_no, brain.until)
	var first: bool = brain.attacking() and brain.lands_at >= tick and lobber == null
	if first and _locked(brain, tick):
		return make(LINE, h.id, brain.attack_no, brain.lands_at)
	return null


static func _locked(brain: NewFoeBrain, tick: int) -> bool:
	return brain.pose != NewFoeBrain.TELL_A or brain.until - tick <= brain.row.ticks("lock_s")


## True when a snapper near `me` would bite a roll begun now: its jaw armed (or coiled, or out)
## and he is inside its watch.
static func jaw_set(arena: CombatArena, me: Vector2, tick: int) -> bool:
	for h: Fighter in arena.hostiles:
		var snapper: SnapperBrain = NewFoes.brain_for(arena, h) as SnapperBrain
		var out: bool = (
			snapper != null and snapper.phase in [SnapperBrain.P_WIND, SnapperBrain.P_LUNGE]
		)
		if snapper != null and h.alive() and (snapper.armed(tick) or out):
			if h.pos.distance_to(me) <= snapper.row.num("watch_m"):
				return true
	return false


## True while a lobber's canister is still in the air toward `landing`.
static func shell_flies(arena: CombatArena, landing: Vector2) -> bool:
	for h: Fighter in arena.hostiles:
		var lobber: LobberBrain = NewFoes.brain_for(arena, h) as LobberBrain
		if lobber != null and h.alive() and lobber.shell_lands >= 0 and not lobber.shell_back:
			if lobber.shell_to.distance_to(landing) < 0.5:
				return true
	return false
