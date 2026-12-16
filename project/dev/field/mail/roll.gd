class_name MailRoll
extends RefCounted
## A short aileron roll. Roll through the middle of a ring to trade timing
## skill for charge and score. Only one attempt is available per gate.

const DURATION := 54
const OPEN := 17
const CLOSE := 37
const COST := .2
const REFILL := .382
const BONUS := 250

var side := 1.
var age := DURATION
var gate := -1
var attempts: int
var landed: int
var denied: int
var receipt: int
var won: bool
var _down: bool


func advance(command: MailControls, at: int, charge: float, bank: float) -> bool:
	age = mini(DURATION, age + 1)
	denied = maxi(0, denied - 1)
	receipt = maxi(0, receipt - 1)
	var tap := command.roll and not _down
	_down = command.roll
	if not tap or at == gate or age < DURATION:
		return false
	if charge < COST:
		denied = 45
		return false
	gate = at
	attempts += 1
	age = 0
	side = 1. if bank < 0. else -1.
	denied = 0
	return true


func crossing(index: int, aligned: bool) -> bool:
	if index != gate:
		return false
	won = aligned and age >= OPEN and age <= CLOSE
	receipt = 53
	if won:
		landed += 1
	return won


func timed(ticks: float) -> bool:
	return ticks >= OPEN + 1 and ticks <= CLOSE + 1


func angle() -> float:
	if age >= DURATION:
		return 0.
	var turn := age * TAU / DURATION
	return side * (turn - sin(turn))


func strength() -> float:
	return 0. if age >= DURATION else sin(age * PI / DURATION)
