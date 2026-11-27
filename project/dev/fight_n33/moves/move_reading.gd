class_name MoveReading
extends RefCounted
## Read the post-pose card and its transform. Hidden rig recoil is deliberately kept separate.


static func pose(rig: CutRig, session: GauntletSession) -> Dictionary:
	var card: Sprite2D = rig.head_card
	var path: String = card.get_meta(RivetFrames.ON, "")
	var combo: MeleeCombo = session.pilot.melee.combo
	var h: MeleeHit = combo.current()
	var g: GunHand = session.stage.arena.gun
	var p: Vector2 = RivetMuzzle.point(path, card.frame) * RivetRes.of(path)
	var muzzle: Variant = null
	if p.x >= 0.0:
		var local: Vector2 = card.get_rect().position + p
		muzzle = vec(card.to_global(local) - rig.global_position)
	return {
		"texture": card.texture.resource_path.get_file(),
		"frame": card.frame,
		"grid": [card.hframes, card.vframes],
		"origin32": vec(card.global_position - rig.global_position),
		"cell_origin": vec(card.get_rect().position),
		"scale32": vec(card.global_scale),
		"rotation": snappedf(card.global_rotation, 0.0001),
		"flip": card.flip_h,
		"muzzle32": muzzle,
		"ground_m": vec(session.stage.arena.rivet.pos),
		"clip_t": snappedf(rig.clips.strike_t, 0.0001),
		"rig_recoil": snappedf(rig.clips.recoil, 0.0001),
		"move": String(h.id) if h != null else "",
		"move_tick": combo.tick_in,
		"nominal_contact": combo.lands(),
		"sweep_test": h != null and MeleeSweep.on and MeleeSweep.cuts(h, combo.tick_in),
		"rounds": g.shots_fired if g != null else 0,
		"rifle_ammo": session.stage.arena.rifle_ammo,
		"spin": g.trigger.spin if g != null else 0,
		"spin_whirl_m": WeaponFxSpin.width_m(g.trigger) if g != null else 0.0,
	}


static func vec(v: Vector2) -> Array[float]:
	return [snappedf(v.x, 0.0001), snappedf(v.y, 0.0001)]


static func flash(fx_view: FxView, stage: CollectCallStage) -> bool:
	var gun: GunHand = stage.arena.gun
	if gun == null:
		return _bare_flash(stage.arena)
	if gun.shots_fired == 0:
		return false
	var id: StringName = gun.trigger.spec.id
	if fx_view._art_gun(gun):
		var age: int = gun.trigger.spec.interval_ticks - gun.trigger.cooldown
		return age >= 0 and age < WeaponFxArt.FLASH_TICKS and WeaponFxArt.art().muzzle_fx(id) != &""
	var fx: GunFx = fx_view.gun_fx()
	var ticks: int = fx.look(id).get("muzzle_ticks", 2)
	return fx.fired_count > 0 and stage.tick - fx.fired_tick < ticks


static func _bare_flash(arena: CombatArena) -> bool:
	for shot: Shot in arena.shots:
		var id: StringName = BareGunFx.stand_in(shot)
		if id == &"" or WeaponFxArt.art().muzzle_fx(id) == &"":
			continue
		var w: CombatTuning.Weapon = arena.tuning.weapon(shot.weapon)
		var flew: float = maxf(w.range_m - shot.left_m, 0.0)
		if BareGunFx.flashes(shot, roundi(flew / maxf(w.speed_mps * SimClock.TICK_DT, 0.001))):
			return true
	return false
