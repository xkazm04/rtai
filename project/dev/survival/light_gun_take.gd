extends "res://dev/survival/survival_take.gd"
## n36 soften S4 (dev only): the survival take with Rivet holding the light gun GTAI_TAKE_GUN from
## tick 2 (granted through the ordinary pickup path, wheel switches masked), so the bot's attacks
## fire that gun at whatever it fights. Same seed and ticks with `--light-floor=off|on` = n35 | n36.
## Logs each living armoured robot's hp once a second (the film's numbers).

const ARMOURED: Array[StringName] = [&"sentry_turret", &"shield_robot", &"war_machine"]


class GunOnly:
	extends InputSource

	var pilot: InputSource
	var session: GauntletSession
	var gun: StringName
	var melee_bit: int
	var fire_bit: int
	var switch_mask: int
	var granted: bool = false

	func _init(source: InputSource, yard: GauntletSession, weapon: StringName) -> void:
		pilot = source
		session = yard
		gun = weapon
		melee_bit = yard.actions.bit(&"melee")
		fire_bit = yard.actions.bit(&"fire")
		var switches: Array[StringName] = RivetCarry.SLOT_ACTIONS.duplicate()
		switches.append_array([&"weapon_next", &"weapon_prev"])
		for action: StringName in switches:
			switch_mask |= 1 << yard.actions.bit(action)

	func sample(tick: int) -> TickInput:
		var command: TickInput = pilot.sample(tick)
		if tick >= 2:
			if not granted:
				granted = session.bonuses.apply({"kind": "weapon", "ref": gun})
			command.buttons &= ~switch_mask
		var held: bool = session.pilot.wheel != null and session.pilot.wheel.selected() == gun
		if command.is_pressed(melee_bit) and held:
			command.buttons = (command.buttons & ~(1 << melee_bit)) | (1 << fire_bit)
		return command


func _open_view(args: ArenaArgs) -> void:
	_install()
	super(args)


func _install() -> void:
	var gun: StringName = StringName(OS.get_environment("GTAI_TAKE_GUN"))
	if bot != null and gun != &"":
		session.world.loop().set_input(GunOnly.new(bot, session, gun))


func _physics_process(_delta: float) -> void:
	super(0.0)  # survival.gd steps on SimClock, not the frame delta
	if session == null or session.tick() % SimClock.TICK_RATE != 0:
		return
	for h: Fighter in session.stage.arena.hostiles:
		if ARMOURED.has(h.archetype) and h.alive():
			Log.info("light-take", "tick %d %s hp %.2f" % [session.tick(), h.archetype, h.hp])
