extends "res://dev/gauntlet/gauntlet.gd"
## n45 souls-feel: the street fight with the hand of the gauge (SoulHand) on the soul keys, to look
## at and to film. Without a picture it lists the ticks of the presses.
##   node tools/dev/run.mjs project/dev/souls_feel/souls_look.tscn --bot=average --seed=3 --waves=3
##     --start-loadout=ghost_kerf,ghost_ohm,ghost_dent,ghost_tonnage
##     [--look-far=<m>: he points at men that far away, past every soul's reach]

const PRESS: String = "press t%d %s %s went+%d hits=%d foe %.1fm"

var _far_m: float = 10.0


class Listing:
	extends ArenaHook
	var watch: SoulWatch
	var told: int = 0

	func step(_stage: ArenaStage, _tick: int) -> void:
		watch.step()
		while told < watch.done.size():
			var p: SoulWatch.Press = watch.done[told]
			told += 1
			var row: Array = [p.tick, p.form, p.out, p.went - p.tick, p.hits, p.foe_m]
			Log.info("souls-feel", PRESS % row)


func _invalid_arg(args: ArenaArgs) -> String:
	if args.has("--look-far"):
		_far_m = args.number("--look-far", _far_m)
		@warning_ignore("return_value_discarded")
		args.values.erase("--look-far")
	return super._invalid_arg(args)


func _bot() -> GauntletPilot:
	var hand: SoulHand = SoulHand.new()
	hand.reach_m = _far_m
	return hand


func _open_street(args: ArenaArgs) -> GauntletSession:
	var opened: GauntletSession = super._open_street(args)
	if opened != null and pilot is SoulHand:
		var listing: Listing = Listing.new()
		listing.watch = SoulWatch.new(opened.stage, pilot as SoulHand)
		opened.stage.hooks.append(listing)
	return opened
