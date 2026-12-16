extends RefCounted
## Each transition comes from a hit-tested click, including the investigation replay.
const Clues = preload("res://dev/field/minutes/clues.gd")
const Evidence = preload("res://dev/field/evidence.gd")
const TESTIMONY: Array[StringName] = [&"wrist", &"order", &"receipt"]
const MINUTES: Array[int] = [-5, 5, 15]
const SPOTS: Dictionary[String, Rect2] = {
	"hand": Rect2(521, 536, 160, 101),
	"gear": Rect2(1214, 516, 171, 130),
	"bell": Rect2(880, 368, 92, 82),
	"clerk": Rect2(1002, 293, 172, 157),
	"case": Rect2(534, 402, 241, 134),
	"drawer": Rect2(1510, 670, 162, 147),
	"stub": Rect2(949, 654, 164, 83),
	"clock": Rect2(1283, 37, 220, 224),
	"board": Rect2(1045, 120, 213, 178),
	"locker": Rect2(831, 194, 143, 99),
	"cart": Rect2(30, 475, 262, 155),
	"cup": Rect2(1430, 540, 204, 120),
	"hint": Rect2(1504, 922, 128, 90)
}
const ITEMS: Array[String] = ["gear", "key", "stub", "wire", "tape", "seal"]
const EXIT: Rect2 = Rect2(1254, 149, 76, 75)
const SUBMIT: Rect2 = Rect2(902, 647, 365, 80)
var dossier := Evidence.new()
var room: String = "office"
var bag: Array[String] = []
var say: String = "start"
var awake: bool = false
var wired: bool = false
var heard: bool = false
var repaired: bool = false
var code: Array[int] = [2, 8, 4]
var turns: Array[int] = [3, 0, 2]
var channel: int = 0
var minute: int = 5
var verdict: int = -1
var chosen: String = ""
var sound: StringName
var moves: int = 0
var hints: int = 0
var wrong: int = 0


static func lever(i: int) -> Rect2:
	return Rect2(564 + i * 190, 354, 160, 176)


static func option(i: int) -> Rect2:
	return Rect2(428, 329 + i * 99, 820, 83)


func hit(p: Vector2) -> String:
	if room == "office":
		return Clues.hotspot(p, bag, SPOTS)
	if EXIT.has_point(p):
		return "close"
	if SUBMIT.has_point(p):
		return "apply"
	for i: int in 3:
		if room in ["audit", "clerk"] and option(i).has_point(p):
			return str(i)
		if room in ["case", "deck", "clock"] and lever(i).has_point(p):
			return str(i)
	return Clues.hit(p, room)


func collect(item: String) -> void:
	if not bag.has(item):
		bag.append(item)
		sound = &"ui_confirm"
	say = item


func click(id: String) -> void:
	sound = &"ui_click"
	moves += 1
	if id == "close":
		room = "office"
		sound = &"ui_back"
	elif room == "office":
		if id in bag:
			chosen = id
			say = id
			if id == "stub":
				room = "stub"
		else:
			inspect_spot(id)
	elif id == "apply":
		submit()
	elif id.is_valid_int():
		operate(id.to_int())


func inspect_spot(id: String) -> void:
	Clues.trace(dossier, id)
	chosen = ""
	say = id
	match id:
		"bell":
			awake = true
			sound = &"impact_perfect_ring"
		"clerk":
			say = "clerk" if awake else "asleep"
			if awake:
				room = "audit" if repaired else "clerk"
		"gear", "stub":
			collect(id)
			room = "stub" if id == "stub" else "office"
		"locker":
			if "key" in bag:
				collect("wire")
		"case":
			if "tape" in bag:
				say = "empty"
			else:
				room = "case"
		"drawer":
			if "tape" in bag and "wire" in bag:
				room = "playback" if wired else "deck"
		"clock":
			if "gear" in bag and heard:
				room = "audit" if repaired else "clock"
		"board", "hand":
			room = id
			if id == "hand":
				sound = &"servo"
		"hint":
			hints += 1
			say = Clues.guide(awake, bag, heard, repaired)


func exposed() -> bool:
	return dossier.supports(TESTIMONY)


func operate(i: int) -> void:
	match room:
		"clerk":
			say = "reply" + str(i)
			if i == 1:
				collect("key")
			room = "office"
		"case":
			code[i] = (code[i] + 1) % 10
		"deck":
			turns[i] = (turns[i] + 1) % 4
		"clock":
			minute = posmod(minute + MINUTES[i], 60)
		"playback":
			channel = i
			sound = &"servo"
		"audit":
			verdict = i


func submit() -> void:
	match room:
		"case":
			if code == [4, 1, 7] and "stub" in bag:
				collect("tape")
			else:
				reject()
				return
		"deck":
			if turns == [1, 1, 3]:
				wired = true
				room = "playback"
				sound = &"servo"
			else:
				reject()
			return
		"playback":
			if channel != 2:
				reject()
				return
			heard = true
			say = "chime"
		"clock":
			if minute != 25:
				reject()
				return
			repaired = true
			say = "fixed"
		"audit":
			if not repaired or (verdict != 1 and not (verdict == 2 and exposed())):
				reject()
				return
			if verdict == 2:
				dossier.record(&"identified")
			collect("seal")
			room = "solved"
			return
	room = "office"


func reject() -> void:
	wrong += 1
	sound = &"ui_back"
