class_name MachineBurnArt
extends RefCounted
## A machine's card is a sibling of its hidden rig. Its live transform includes the hit jolt.

const CARDS: Dictionary[StringName, StringName] = {
	&"robot_thug": FoeThugCardView.CARD,
	&"robot_gunner": FoeGunnerCardView.CARD,
	&"sentry_turret": FoeTurretCardView.CARD,
	&"shield_robot": FoeShieldCardView.CARD,
	&"war_machine": FoeWarCardView.CARD,
}


static func over(view: ShockArcsView, h: Fighter, e: FighterFx) -> void:
	if not FightBurnArt.OVER or not h.machine or not h.alive() or e == null or e.burn_ticks <= 0:
		return
	var rig: CutRig = RobotShutdownFx.rig_for(view.host, h.id)
	var key: StringName = CARDS.get(h.archetype, &"")
	if rig == null or key == &"" or not rig.has_meta(key):
		return
	var card: Sprite2D = rig.get_meta(key)
	if card.is_visible_in_tree() and card.texture != null:
		var chest: Vector2 = view.to_local(card.to_global(card.get_rect().get_center()))
		FightBurnArt.over(view, chest, SimConst.PX_PER_M, e.flee, h.id, view.arena.tick)
