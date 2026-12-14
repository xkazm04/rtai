class_name RobotDeaths
extends Node2D
## n35 deaths D1-D3 in the arena: the robots' type deaths. Child of ArenaRobotRigs (its space and
## z). It hears CombatArena.kill_landed for the killing weapon and death kind of each machine; on
## a robot's first dead frame ArenaRobotRigs asks DeathPipe.kill_robot for the death by type and,
## for a type death, `play` copies the robot's card as last drawn (or its rig's parts), hides the
## live card and rig (`taken`) and stands a RobotDeathFx in their place until the body decays.
## A robot a signature kill consumed (the electric shutdowns) never comes here. Render only.

## The robot card views' metas on the rig (each kind's whole-figure sprite).
const CARDS: Array[StringName] = [
	&"robot_thug_card",
	&"robot_gunner_card",
	&"door_carrier_card",
	&"sentry_turret_card",
	&"pile_driver_card",
	&"new_foe_card",  # n39 foes: the pouncer and the winch (NewFoeCard.CARD)
]

static var _table: SignatureKillTable = null

var arena: CombatArena = null
var clock: RobotDeathDecay = null
## Victim ids whose death this draws (their card and rig stay hidden).
var taken: Dictionary[int, bool] = {}
var _weapon: Dictionary[int, StringName] = {}
var _kind: Dictionary[int, StringName] = {}
var _fx: Dictionary[int, RobotDeathFx] = {}


func bind(p_arena: CombatArena) -> void:
	if arena == p_arena or p_arena == null:
		return
	arena = p_arena
	@warning_ignore("return_value_discarded")
	arena.kill_landed.connect(_on_kill)


func _on_kill(
	victim: Fighter, weapon: StringName, _d: Vector2, _at: Vector2, kind: StringName
) -> void:
	if clock != null:
		clock.book(victim.id, arena.tick)
	if not ArenaRobotRigs.takes(victim):
		return
	_weapon[victim.id] = weapon
	_kind[victim.id] = kind


## The damage type that killed fighter `id` (NONE when no kill was heard).
func type_of(id: int) -> StringName:
	var forced: String = LaunchArgs.value("--robot-death-as")
	var weapon: StringName = _weapon.get(id, &"")
	var kind: StringName = _kind.get(id, &"")
	return RobotDeathType.of_kill(weapon, kind, forced)


func weapon_of(id: int) -> StringName:
	return _weapon.get(id, &"")


## Draws death `kind` for robot `h` (rig `rig`) along `dir`; null for the standard power-down.
func play(h: Fighter, rig: CutRig, kind: StringName, dir: Vector2) -> RobotDeathFx:
	var live: bool = RobotDeathType.on() and RobotDeathType.war_overload()
	kind = RobotDeathType.boss_kind(h.archetype, type_of(h.id), kind, live)  # n36 routes2 W2
	if NewFoeFinishFx.claims(arena, h):  # n40 foes: the n39 kinds' own finisher kill
		kind = NewFoeFinishFx.KIND
	if kind == RobotDeathType.STANDARD or taken.has(h.id):
		return null
	var at: Vector2 = h.pos * SimConst.PX_PER_M
	var card: Sprite2D = card_of(rig)
	if card == null and rig.torso_spr == null:  # nothing drawn to copy: the power-down stands
		return null
	var body: Node2D = copy_card(card, at) if card != null else rig_body(rig, at)
	var row: SignatureKill = RobotDeathType.blade_row(table(), weapon_of(h.id), h.archetype)
	if row != null:  # D2: the blade's robot fatality is a cut, whatever the blade's type
		var cut: StringName = RobotDeathType.kinds()[DamageTypes.SLASH]
		kind = RobotDeathTable.shipped().blade_finish(h.archetype, weapon_of(h.id), cut)
	var fx: RobotDeathFx = NewFoeFinishFx.own(h.archetype, kind)  # n40 foes: their own deaths
	if fx == null:
		fx = make(kind)
	if fx is RobotDeathFall and RobotDeathDecay.enabled() and kind != &"robot_burnt":
		(fx as RobotDeathFall).source = card
	fx.kind = kind
	fx.archetype = h.archetype
	fx.weapon = weapon_of(h.id)
	fx.victim_id = h.id
	fx.war = RobotDeathTable.shipped().boss(h.archetype)
	fx.row = row
	fx.position = at
	add_child(fx)
	@warning_ignore("return_value_discarded")
	fx.mount(body, dir, arena)
	taken[h.id] = true
	_fx[h.id] = fx
	if card != null:
		card.hide()
	rig.hide()
	return fx


## The fx drawing fighter `id`'s death, or null.
func fx_of(id: int) -> RobotDeathFx:
	return _fx.get(id, null)


## Frees the deaths of bodies that decayed (`gone`), stood up again or left the arena.
func sweep(gone: Dictionary[int, bool]) -> void:
	if clock != null:
		clock.step(arena.tick)
	for id: int in _fx.keys():
		var h: Fighter = _fighter(id)
		var expired: bool = h == null if clock == null else not clock.decay.bodies.has(id)
		if gone.has(id) or expired or (h != null and h.alive()):
			_fx[id].queue_free()
			@warning_ignore("return_value_discarded")
			_fx.erase(id)
			@warning_ignore("return_value_discarded")
			taken.erase(id)
		elif clock != null:
			clock.apply(_fx[id], id)


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_weapon.erase(id)
	@warning_ignore("return_value_discarded")
	_kind.erase(id)
	if clock != null:
		clock.revive(id)


func _fighter(id: int) -> Fighter:
	if arena == null:
		return null
	for h: Fighter in arena.hostiles:
		if h.id == id:
			return h
	return null


static func table() -> SignatureKillTable:
	if _table == null:
		_table = SignatureKillTable.load_table()
	return _table


## The fx that draws death `kind` (robot_deaths.json `draw`; fall when unknown).
static func make(kind: StringName) -> RobotDeathFx:
	match RobotDeathTable.shipped().draw_of(kind):
		&"cut":
			return RobotDeathCut.new()
		&"hole":
			return RobotDeathHole.new()
		&"burst":
			return RobotDeathBurst.new()
		&"overload":
			return RobotDeathOverload.new()
	return RobotDeathFall.new()


## The robot's whole-figure card as drawn now (a visible card view sprite on the rig), or null.
static func card_of(rig: CutRig, visible_only: bool = true) -> Sprite2D:
	for key: StringName in CARDS:
		if rig.has_meta(key):
			var c: Variant = rig.get_meta(key)
			if c is Sprite2D and is_instance_valid(c):
				var spr: Sprite2D = c
				if (spr.visible or not visible_only) and spr.texture != null:
					return spr
	return null


## A copy of `card` (and its visible sprite children: the turret's apron, the war machine's
## vent) standing on its ground point `at` (px, the card's parent space) as the origin.
static func copy_card(card: Sprite2D, at: Vector2) -> Node2D:
	var holder: Node2D = Node2D.new()
	var c: Sprite2D = GibCut._copy(card)
	c.material = null
	var xf: Transform2D = card.transform
	xf.origin -= at
	c.transform = xf
	for ch: Node in card.get_children():
		if ch is Sprite2D and (ch as Sprite2D).visible and (ch as Sprite2D).texture != null:
			var extra: Sprite2D = GibCut._copy(ch as Sprite2D)
			extra.transform = (ch as Sprite2D).transform
			c.add_child(extra)
	holder.add_child(c)
	return holder


## The rig's parts as one body (a robot drawn without a card), on its ground point `at`.
static func rig_body(rig: CutRig, at: Vector2) -> Node2D:
	var parts: Array[Node2D] = GibCut.cut(rig, true)
	var body: Node2D = parts[SignatureKill.BODY]
	for g: Node2D in parts:
		if g != body:
			g.free()
	body.position += rig.position - at
	return body
