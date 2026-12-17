extends RefCounted
## Segment locks and metres used by the scenery and the crowd.
const GATE := [44, 436, 1610, 2590]
const TRAM := [86, 604, 968, 1554, 2016, 2352]
const MARKET := [
	170,
	184,
	198,
	212,
	226,
	240,
	254,
	268,
	282,
	296,
	310,
	324,
	338,
	352,
	366,
	380,
	394,
	1820,
	1834,
	1848,
	1862,
	1876,
	1890,
	1904,
	1918,
	1932,
	1946,
	1960,
	1974
]
const PALACE := [492, 716, 758, 800, 842, 1052, 2226, 2268, 2310, 2492]
const BRIDGE := [1204, 1302, 1414, 1484]
const SOLAR := [16, 870, 2114, 2660]
const AIRSHIP := [646, 1344, 2394]


static func clear_lane(s: int) -> bool:
	var start: int = -12 if s < 1120 else 0
	var near_s: int = start + 14 * roundi((s - start) / 14.)
	if absi(s - near_s) > 3:
		return false
	return (
		near_s in GATE
		or near_s in TRAM
		or near_s in PALACE
		or near_s in BRIDGE
		or absf(s - ExitRoad04.FINISH) < 2.
	)
