class_name FuzzMonkey
extends GauntletPilot
## Rival A: nobody thinks. FuzzHands presses the keys from the first tick to the last.

var _hands: FuzzHands
var _seed: int = 0


func configure(p_profile: StringName, pick_policy: StringName, seed: int) -> void:
	super.configure(p_profile, pick_policy, seed)
	_seed = seed


func bind(_run: GauntletRun, session: ArenaSession) -> void:
	_hands = FuzzHands.new(session, RngRegistry.new(_seed).stream(&"fuzz_hands"))


func sample(_tick: int) -> TickInput:
	return _hands.sample()
