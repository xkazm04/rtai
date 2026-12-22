class_name KronkAdapt
extends RefCounted
## Kronk learns the Rivet in front of him (under --boss-brain; the sim, hashed once used). Each
## blow that ends is scored: one that cost Rivet hp makes its row likelier (weight x up to
## `most`), one he got out of or parried makes it rarer (down to `least`). So what works on
## this player comes back and what he reads is dropped, on top of the habits' answers. It only
## ever scales the row's own table weight, and every row keeps a share: no blow leaves the fight.

var tuning: KronkTuning
## The scale on each row's table weight, by attack id (absent = 1).
var k: Dictionary[StringName, float] = {}
var used: bool = false
## The fight's count of blows that cost Rivet hp, by attack id (KronkHook hands in BossHook's
## `landed`); null = judge by the zone having reached him (a bare fight in a unit test).
var hurts: Variant = null
var _base: Dictionary[StringName, float] = {}
var _seen: Dictionary[StringName, int] = {}


func _init(p_tuning: KronkTuning = KronkTuning.shipped()) -> void:
	tuning = p_tuning


## The blow `id` of `f` is over (its recovery ended): `f.landed` says whether it reached Rivet.
func note(id: StringName, f: BossFight) -> void:
	var a: BossAttack = f.spec.attacks.get(id)
	if f.brain == null or a == null or f.brain.mind != null:
		return  # n43: with a mind the shared record weighs his rows (BossPicker)
	used = true
	if not _base.has(id):
		_base[id] = a.weight
	var step: float = tuning.adapt_gain if _worked(id, f) else -tuning.adapt_loss
	var was: float = k.get(id, 1.0)
	k[id] = clampf(was + step, tuning.adapt_least, tuning.adapt_most)
	a.weight = _base[id] * k[id]


func _worked(id: StringName, f: BossFight) -> bool:
	if not hurts is Dictionary:
		return f.landed
	var count: Dictionary = hurts
	var n: int = count.get(id, 0)
	var more: bool = n > _seen.get(id, 0)
	_seen[id] = n
	return more


func write_state(out: StreamPeerBuffer) -> void:
	for id: StringName in k:  # in the order the rows were first scored (a Dictionary keeps it)
		out.put_float(k[id])
