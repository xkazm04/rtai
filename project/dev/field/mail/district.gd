class_name MailDistrict
extends RefCounted
## Physical stretches of the flyway, measured from the first train crossing.
## Only scenery reads this map. The combat model stays independent of the city.

enum Area { SQUARE, SOUND, FOUNDRY, RESORT, DOCK, POWER, GARDEN }

const EXTENT := 10900.
const QUAY := -67.


static func area(at: float) -> Area:
	if at < 664.:
		return Area.SQUARE
	if at < 1590.:
		return Area.SOUND
	if at < 2410.:
		return Area.FOUNDRY
	if at < 3290.:
		return Area.RESORT
	if at < 4140.:
		return Area.DOCK
	if at < 5010.:
		return Area.POWER
	if at < 6240.:
		return Area.GARDEN
	if at < 6860.:
		return Area.SQUARE
	if at < 7730.:
		return Area.SOUND
	if at < 8340.:
		return Area.DOCK
	if at < 9120.:
		return Area.RESORT
	if at < 9900.:
		return Area.POWER
	return Area.GARDEN


static func channel(area_id: Area) -> bool:
	return area_id in [Area.SOUND, Area.DOCK]


static func variation(idx: int, stream: int) -> float:
	var a := sin(idx * 7.73217 + stream * 73.4651)
	return fposmod(a * 5416.911, 1.)
