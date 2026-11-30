class_name ReactLink
extends RefCounted
## Render-only reactions to arena hits. Full rigs play wound and death families in apply(),
## after the host fills the rig feed. A visible riot card can report a shield hit at contact.

## A riot shield took a round from the front. The sparks use the fighter id and world travel.
signal blocked(victim: int, dir: Vector2)

## HitLink supplies the physical knockback. Ordinary wounds add a partial drawn step,
## shield blocks take their full bracing step and deaths carry the fallen body along the blow.
const WOUND_CARRY: float = 0.4
const DEATH_CARRY: float = 0.8
## gunplay's death kinds (CombatArena.kill_landed) over the weapon's hit class: a fire kill
## chars, a blast kill throws; `shot` keeps the weapon's own class.
const KILL_KIND_CLASS: Dictionary[StringName, StringName] = {&"burned": &"burn", &"blown": &"blast"}
## Rivet's melee weapons (rivet-arsenal's PlayerMelee ids; absent from weapons.json) hit as melee.
const MELEE_IDS: Array[StringName] = MeleeWound.MELEE_IDS
## Start, loop end and release of each sustained reaction.
const HOLD: Dictionary[StringName, Vector3] = {
	&"stun": Vector3(0.3, 0.7, 0.7),
	&"shield": Vector3(0.4, 0.6, 0.65),
	&"burn": Vector3(0.3, 0.8, 0.8),
	&"knockdown": Vector3(0.3, 0.6, 0.78),
}

## False (`--soft-swing`): a melee kill plays no death here and a melee hit that does not kill no
## wound (MeleeWound): the night's, the A/B's before.
static var melee_deaths: bool = not OS.get_cmdline_user_args().has("--soft-swing")
var pipe: DeathPipe
## Rounds that fly past a human make it duck (render only).
var near: NearMiss = NearMiss.new()
var wounds: int = 0
var blocks: int = 0
var deaths: int = 0
var signatures: int = 0
## Scorch marks of non-lethal weapon_wound hits, by fighter id (PlasmaScorchView).
var scorched: Dictionary[int, Array] = {}
## n7-melee: the non-lethal melee wound, once per strike (CombatArena.wounded).
var melee_wound: MeleeWound = MeleeWound.new()
var card_shield: RiotCardShield = RiotCardShield.new()
var _arena: CombatArena
var _weapons: WeaponTable
## Hits since the last apply(): [victim id, dir, lethal, hit class, in cover, weapon]. Cover is
## false here: CombatArena lands no hit on a fighter in cover (Fighter.exposed).
var _pending: Array[Array] = []
## The standard deaths played, by fighter id: [death kind, dir]. A corpse whose rig left the
## LOD bubble and came back (a fresh pooled rig) lies down again in the same final pose.
var _corpses: Dictionary[int, Array] = {}
## kill_landed's kind by victim id, read by the struck of the same landing (it fires first).
var _kill_kind: Dictionary[int, StringName] = {}
## The state family each fighter held last frame (released when its state ends).
var _held: Dictionary[int, StringName] = {}
var _ghost_blow: bool = false
var _hit_weapon: StringName = &""  # the hit being played: the shield block is weighed by it


static func make(arena: CombatArena, p_pipe: DeathPipe = null) -> ReactLink:
	var link: ReactLink = ReactLink.new()
	link._arena = arena
	link._weapons = WeaponTable.shipped()
	link.pipe = p_pipe if p_pipe != null else DeathPipe.make(ReactTable.shipped())
	@warning_ignore("return_value_discarded")
	arena.struck.connect(link._on_struck)
	@warning_ignore("return_value_discarded")
	arena.kill_landed.connect(link._on_kill)
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(link._on_wounded)
	return link


## A weapon's damage class (weapons.json hit_class, `burn` fire, `melee` MELEE_IDS, else light).
func hit_class_of(weapon: StringName) -> StringName:
	if weapon == &"burn":
		return &"burn"
	if weapon in MELEE_IDS:
		return &"melee"
	var spec: WeaponSpec = _weapons.weapons.get(weapon, null)
	return spec.hit_class if spec != null else &"light"


## The pincer brushed a living body. Shorten the existing flinch and keep the feet planted.
func graze(f: Fighter, dir: Vector2) -> void:
	var rigs: CharacterRigs = card_shield.rigs
	var rig: CutRig = rigs.rig_for(f.id) if rigs != null else null
	if rig == null:
		return
	var r: HumanReact = HumanReact.on(rig)
	if r.dying:
		return
	r.play(rig, &"flinch", dir, pipe.table)
	r.length = 6.0 * SimClock.TICK_DT
	r.travel = 0.08 * HumanReact.PX_M
	r.snap_px = 0.0
	r.carry = 0.0


## Plays every hit since the last call on its victim's rig (skipped when it has no full rig).
func apply(rigs: CharacterRigs) -> void:
	card_shield.rigs = rigs
	for h: Array in _pending:
		var id: int = h[0]
		var rig: CutRig = rigs.rig_for(id)
		if rig == null:
			continue
		var dir: Vector2 = h[1]
		var lethal: bool = h[2]
		var hit_class: StringName = h[3]
		var cover: bool = h[4]
		var weapon: StringName = h[5]
		var r: HumanReact = HumanReact.on(rig)
		InkHit.hit(rig, hit_class, _arena.tick)  # n12: the struck figure's ink line, by class
		if lethal:
			r.carry = DEATH_CARRY
			var kind: StringName = pipe.kill(rig, hit_class, dir, weapon)
			signatures += 1 if kind == &"signature" else 0
			deaths += 0 if kind == &"signature" else 1
			if kind != &"signature":
				_corpses[id] = [kind, dir]
				Log.info("react", "%s on %d, frame %d" % [kind, id, Engine.get_process_frames()])
		elif _held.get(id, &"") != &"knockdown":
			_ghost_blow = pipe.table.ghost_wound(weapon) != &""
			_hit_weapon = weapon
			_wound(rig, id, hit_class, dir, cover)
			GunKnock.apply(r, pipe.table.weapon_k(weapon))
			r.blow = StreetHitClass.blow_of(hit_class, weapon, r.kind)  # n17: the drawn class
			_ghost_blow = false
			_heavy(rig, id, dir, weapon)
			r.carry = 1.0 if r.kind == &"shield" else WOUND_CARRY
	_pending.clear()
	InkHit.step(_arena.tick)
	near.apply(_arena, rigs, pipe)
	_relay(rigs)
	_hold_states(rigs)
	ReactLimp.apply(_arena, rigs)


## A wound family on `rig` (fighter `id`); a round stopped on the shield is announced (blocked).
## Rivet's own blow (melee, or a ghost attack's: _ghost_blow) reaches past the slab.
func _wound(rig: CutRig, id: int, hit_class: StringName, dir: Vector2, cover: bool) -> void:
	var own: bool = hit_class == &"melee" or _ghost_blow or _hit_weapon in MELEE_IDS
	var slab: bool = shielded(rig) and not (own and MeleeWound.past_slab)
	var kind: StringName = pipe.wound(rig, hit_class, dir, slab, cover)
	wounds += 1
	if kind == &"shield":
		blocks += 1
		var by: StringName = ShieldBlock.weapon_for(_hit_weapon, card_shield.rigs, _arena)
		ShieldBlock.weigh(HumanReact.on(rig), pipe.table, by)
		blocked.emit(id, dir)


## combat-notes (owner note 2026-11-04, plasma "hot and heavy"): a weapon with a weapon_wound
## family plays it over the class's (behind a shield too: the slab takes the bolt, the bearer
## staggers); a body hit leaves a scorch (PlasmaScorchView). KillHoleFx.heat off = the night's.
func _heavy(rig: CutRig, id: int, dir: Vector2, weapon: StringName) -> void:
	var fam: StringName = pipe.table.weapon_wound(weapon)
	if fam == &"" or not KillHoleFx.heat or HumanReact.on(rig).kind == &"cover":
		return
	var blocked_by_slab: bool = HumanReact.on(rig).kind == &"shield"
	HumanReact.on(rig).play(rig, fam, dir, pipe.table)
	if not blocked_by_slab:
		PlasmaScorchView.mark(scorched, id, dir.rotated(-rig.facing), _arena.tick)


## The GunFx shield test for a living fighter on a full rig.
func shield_test(f: Fighter, dir: Vector2) -> bool:
	if card_shield.rigs == null or f == null or not f.alive():
		return false
	return blocks_round(card_shield.rigs.rig_for(f.id), dir, pipe.table)


## A full rig wearing the riot shield takes a round along world direction `dir` at its front.
static func blocks_round(rig: CutRig, dir: Vector2, table: ReactTable) -> bool:
	if rig == null or not shielded(rig):
		return false
	var local: Vector2 = dir.normalized().rotated(-rig.facing)
	return table.reaction_for(&"light", local, true, false) == &"shield"


## Whether the rig's look carries the riot shield.
static func shielded(rig: CutRig) -> bool:
	return rig.variant != null and rig.variant.shield


## The family a fighter's lasting area state holds (&"" when none): stun over burn over down.
func state_family(h: Fighter) -> StringName:
	if h.has_meta(MeleeLethal.OPEN_UNTIL) and MeleeLethal.shield_open(h, _arena.tick):
		return &"shield"
	if _arena.areas == null:
		return &""
	var e: FighterFx = _arena.areas.effect(h)
	if e == null:
		return &""
	var held: bool = _arena.areas.shove.holding_wound(h, e, _arena.tick)
	if e.stun_ticks > 0 and not held and not melee_wound.sawing(h.id, _arena.tick):
		return &"stun"
	if e.burn_ticks > 0:
		return &"burn"
	return &"knockdown" if e.down_ticks > 0 else &""


func _hold_states(rigs: CharacterRigs) -> void:
	for h: Fighter in _arena.hostiles:
		var fam: StringName = state_family(h) if h.alive() else &""
		var rig: CutRig = rigs.rig_for(h.id)
		var was: StringName = _held.get(h.id, &"")
		if rig == null or (rig.react != null and rig.react.dying):
			@warning_ignore("return_value_discarded")
			_held.erase(h.id)
			continue
		if fam != &"":
			_held[h.id] = fam
		else:
			@warning_ignore("return_value_discarded")
			_held.erase(h.id)
		hold(rig, fam, was, -h.facing)


## Holds `fam` on `rig` while its state lasts (looping inside HOLD's span), and lets the family
## run out from the release point once the state `was` ended (fam = &""). `away` is the fall
## direction when nothing is playing yet.
func hold(rig: CutRig, fam: StringName, was: StringName, away: Vector2) -> void:
	if fam == &"" and was == &"":
		return
	var r: HumanReact = HumanReact.on(rig)
	if fam != &"":
		if r.kind != fam:
			r.carry = 1.0 if fam == &"shield" else WOUND_CARRY
			r.play(rig, fam, away if r.kind == &"" else r.dir.rotated(rig.facing), pipe.table)
		var span: Vector3 = HOLD[fam]
		if r.progress() > span.y:
			r.t = r.length * span.x
	elif was != &"" and r.kind == was:
		r.t = maxf(r.t, r.length * HOLD[was].z)


func _relay(rigs: CharacterRigs) -> void:
	for id: int in _corpses:
		var rig: CutRig = rigs.rig_for(id)
		if rig == null or (rig.react != null and rig.react.dying):
			continue
		var c: Array = _corpses[id]
		var kind: StringName = c[0]
		var dir: Vector2 = c[1]
		var r: HumanReact = HumanReact.on(rig)
		r.carry = DEATH_CARRY
		r.play(rig, kind, dir, pipe.table)
		r.settle()


func _on_kill(
	victim: Fighter, weapon: StringName, _dir: Vector2, _at: Vector2, kind: StringName
) -> void:
	if weapon in MELEE_IDS and melee_deaths:
		_melee_kill(victim, weapon)
		return
	_kill_kind[victim.id] = kind


## combat-notes: Rivet's melee (PlayerMelee) kills through CombatArena.damage, which emits
## kill_landed but no struck (struck drives HitLink's sim knockback), so a claw kill played no
## death: the body lay where it stood, under Rivet. The death plays here along Rivet -> victim.
func _melee_kill(victim: Fighter, weapon: StringName) -> void:
	var d: Vector2 = victim.pos - _arena.rivet.pos
	d = d.normalized() if d.length() > 0.001 else -victim.facing
	_pending.append([victim.id, d, true, &"melee", false, weapon])


## n7-melee: a ghost attack's non-lethal hit (the ram, the slam) wounds through here too, with
## its human_reactions.json ghost_wound class (CombatArena.struck only carries rounds).
func _on_wounded(victim: Fighter, weapon: StringName) -> void:
	var cls: StringName = MeleeWound.hit_class_of(weapon, pipe.table)
	var swing: Vector2 = (
		card_shield.swing_block(victim, _arena) if cls == MeleeLethal.BLOCK else Vector2.ZERO
	)
	if swing != Vector2.ZERO:  # n34: a riot cop on a wave card has no rig to play the block
		blocks += 1
		blocked.emit(victim.id, swing)
		return
	if cls != &"" and melee_deaths:
		var h: Array = melee_wound.hit(_arena, victim, weapon, cls)
		if not h.is_empty():
			_pending.append(h)


func _on_struck(victim: Fighter, dir: Vector2, lethal: bool, weapon: StringName) -> void:
	if victim == _arena.rivet:
		return
	if not lethal and card_shield.blocks(victim, dir, weapon, _weapons):
		blocks += 1
		blocked.emit(victim.id, dir)
		return
	var d: Vector2 = dir if dir != Vector2.ZERO else -victim.facing
	var hit_class: StringName = hit_class_of(weapon)
	if lethal and _kill_kind.has(victim.id):
		hit_class = KILL_KIND_CLASS.get(_kill_kind[victim.id], hit_class)
		@warning_ignore("return_value_discarded")
		_kill_kind.erase(victim.id)
	_pending.append([victim.id, d, lethal, hit_class, false, weapon])
