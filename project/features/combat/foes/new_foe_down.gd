class_name NewFoeDown
extends RefCounted
## n40 foes: a kind's DOWN card (art/<kind>_down.png, tools/art/new_foe_down_pack.py): the same
## five facings as its card, by four rows: broken a, broken b (the two sways of a stance break),
## dying, wreck. A broken kind is drawn from it (NewFoeCard), its finisher kill too
## (NewFoeFinishFx). A kind without one keeps its card's hit drawing.

const ART: String = "res://features/combat/foes/art/%s_down.png"
const ROWS: int = 4
const BROKEN_A: int = 0
const BROKEN_B: int = 1
const DYING: int = 2
const WRECK: int = 3
## Ticks one sway of a broken body is held before it rocks to the other.
const SWAY_TICKS: int = 34
## The last ticks of a break: it is getting up (the card's recoil drawing), not slumped.
const RISE_TICKS: int = 10

static var _tex: Dictionary[StringName, Texture2D] = {}


## The down card of `kind`, or null when it has none.
static func texture(kind: StringName) -> Texture2D:
	if not _tex.has(kind):
		var path: String = ART % kind
		_tex[kind] = load(path) as Texture2D if ResourceLoader.exists(path) else null
	return _tex[kind]


## The broken row fighter `id` shows on `tick`: it rocks between its two sways.
static func broken_row(id: int, tick: int) -> int:
	return BROKEN_A if ((tick + id * 13) / SWAY_TICKS) % 2 == 0 else BROKEN_B


## True in the last RISE_TICKS of `h`'s break: it is getting up.
static func rising(arena: CombatArena, h: Fighter) -> bool:
	return arena.duel.stance.down_left(h.id) <= RISE_TICKS
