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


static func cooler(i: int) -> Vector3:
	var side := -1. if i % 2 else 1.
	return Vector3(side * (96. + variation(i, 2) * 33.), 0., -4177. - i * 102.)


static func utility_gap(at: Vector3) -> bool:
	for i: int in 8:
		var p := cooler(i)
		if at.z < -8000.:
			p.z -= 4923.
		if signf(p.x) == signf(at.x) and absf(p.z - at.z) < 68.:
			return true
	return false


static func variation(idx: int, stream: int) -> float:
	var a := sin(idx * 7.73217 + stream * 73.4651)
	return fposmod(a * 5416.911, 1.)
