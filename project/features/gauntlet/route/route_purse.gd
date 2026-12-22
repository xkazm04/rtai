class_name RoutePurse
extends RunPurse
## The purse of a run with a map: a cleared wave pays no scrap by itself, the block's reward does,
## so "45 scrap" on a card is one more card later and "10 scrap" is a small thing. With --purse=on
## the run keeps the ordinary purse, which pays for both.


static func for_road(p_clock: Overclock) -> RoutePurse:
	var purse: RoutePurse = RoutePurse.new()
	purse.clock = p_clock
	purse.prices = RunPurse.shipped(p_clock).prices
	return purse


func credit(row: Dictionary, _kinds: Array[StringName], _tiers: Dictionary[StringName, int]) -> int:
	row["scrap"] = 0
	return 0
