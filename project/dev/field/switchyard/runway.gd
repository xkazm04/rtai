class_name YardRunway
extends RefCounted
## A short introductory dock, the lift works, a lower train route, then a
## higher set of closely spaced hooks on the approach to the airfield.

var piers: Array[YardPier] = []
var stop: float
var _x: float


func _init() -> void:
	var l := YardPier.Link
	var d := YardPier.Drive
	_add(285., 459., l.SWING, 241.)
	_add(472., 551., l.SPRING, 132., d.DRUM)
	_add(478., 384., l.HOP, 174.)
	_add(441., 440., l.HOP, 183.)
	_add(404., 491., l.FORK, 487.)
	_add(548., 437., l.HOP, 163.)
	_add(312., 398., l.HOP, 172., d.LIFT)
	_add(712., 451., l.SWING, 498., d.PRESS)
	_add(402., 511., l.SPRING, 157., d.DRUM)
	_add(356., 367., l.HOP, 169.)
	_lifts()
	_express()
	stop = piers[-1].origin.x + piers[-1].width - 157.
	for i: int in piers.size() - 1:
		piers[i].to_y = piers[i + 1].origin.y


func _lifts() -> void:
	var l := YardPier.Link
	var d := YardPier.Drive
	_add(279., 421., l.HOP, 175., d.GLIDE)
	_add(395., 489., l.FORK, 477.)
	_add(711., 415., l.HOP, 186., d.PRESS)
	_add(333., 437., l.HOP, 159., d.LIFT)
	_add(443., 507., l.SWING, 510.)
	_add(318., 409., l.HOP, 176.)
	_add(376., 502., l.SPRING, 173., d.DRUM)
	_add(429., 363., l.FORK, 490.)
	_add(542., 477., l.HOP, 179.)
	_add(685., 430., l.HOP, 170., d.PRESS)
	_add(323., 459., l.HOP, 150., d.GLIDE)
	_add(352., 499., l.SWING, 493.)


func _express() -> void:
	var l := YardPier.Link
	var d := YardPier.Drive
	_add(423., 415., l.FORK, 505.)
	_add(423., 542., l.SPRING, 178., d.DRUM)
	_add(309., 381., l.HOP, 172.)
	_add(342., 405., l.HOP, 156., d.LIFT)
	_add(715., 451., l.SWING, 505., d.PRESS)
	_add(327., 357., l.HOP, 209.)
	_add(332., 433., l.HOP, 169., d.GLIDE)
	_add(377., 540., l.SPRING, 177.)
	_add(369., 396., l.FORK, 518.)
	_add(541., 482., l.HOP, 182.)
	_add(372., 445., l.HOP, 175., d.LIFT)
	_add(660., 427., l.SWING, 486., d.PRESS)
	_add(531., 392., l.FINISH, 0.)


func _add(
	w: float, y: float, l: YardPier.Link, gap: float, d: YardPier.Drive = YardPier.Drive.SOLID
) -> void:
	var item := YardPier.new()
	item.origin = Vector2(_x, y)
	item.id = piers.size()
	item.width = w
	item.gap = gap
	item.link = l
	item.drive = d
	piers.append(item)
	_x += w + gap


func at(index: int) -> YardPier:
	return piers[clampi(index, 0, piers.size() - 1)]
