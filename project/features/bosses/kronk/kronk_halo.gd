class_name KronkHalo
extends RefCounted
## Kronk's scrap halo: chunks of scrap in orbit round him, each a brain-owned arena body
## (BossMoves.bodies()), so Rivet's shots from outside the ring stop on them and every weapon
## breaks them. The ring holds `want` chunks (more while cultists stand) in fixed slots; a lost
## chunk regrows after a while, faster with cultists. The hurl spends the whole ring: for a few
## seconds nothing shields him. Inside the ring nothing is between Rivet and Kronk.

const FIRST_ID: int = 9600

var tuning: KronkTuning
## Standing cultists (KronkHook counts them each tick).
var cultists: int = 0
var angle: float = 0.0
var shot: int = 0
var hurls: int = 0
## The storm turns the ring faster (KronkMoves.phase_entered).
var spin_k: float = 1.0
## The tick of the last hurl (views fling the scrap on it), -1 before the first.
var hurl_tick: int = -1
## One per slot: the chunk's body, or null while the slot is empty.
var _slots: Array[Fighter] = []
var _list: Array[Fighter] = []
var _regrow: int = 0
var _made: int = 0


func _init(p_tuning: KronkTuning = KronkTuning.shipped()) -> void:
	tuning = p_tuning
	for i: int in tuning.halo_max:
		_slots.append(null)


## The chunks the ring wants now.
func want() -> int:
	return mini(tuning.halo_count + tuning.halo_per_cultist * cultists, tuning.halo_max)


func count() -> int:
	return _list.size()


## Fills the ring at once (the fight's start).
func fill(centre: Vector2) -> void:
	for i: int in want():
		_slots[i] = _chunk()
	_place(centre)


## One tick: broken chunks leave, the ring turns round `centre`, a missing chunk regrows.
func step(centre: Vector2) -> void:
	for i: int in _slots.size():
		if _slots[i] != null and not _slots[i].alive():
			_slots[i] = null
			shot += 1
	angle = wrapf(angle + tuning.spin * spin_k, 0.0, TAU)
	if count() >= want():
		_regrow = regrow_ticks()
	else:
		_regrow -= 1
		if _regrow <= 0:
			_slots[_slots.find(null)] = _chunk()
			_regrow = regrow_ticks()
	_place(centre)


## The ticks one chunk takes to regrow now (each standing cultist shortens it).
func regrow_ticks() -> int:
	return maxi(roundi(tuning.regrow_ticks * pow(tuning.cultist_regrow_k, cultists)), 1)


## The hurl: every chunk leaves the ring at once; the regrow starts after_hurl later.
func hurl(tick: int) -> void:
	for i: int in _slots.size():
		_slots[i] = null
	_list = []
	_regrow = tuning.after_hurl_ticks
	hurls += 1
	hurl_tick = tick


func list() -> Array[Fighter]:
	return _list


func owns(id: int) -> bool:
	return id >= FIRST_ID and id < FIRST_ID + _made


## Where slot `i` rides now, relative to the centre.
func slot_at(i: int) -> Vector2:
	return Vector2.from_angle(angle + TAU * float(i) / float(_slots.size())) * tuning.orbit_m


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(angle)
	out.put_32(_regrow)
	out.put_32(cultists)
	for c: Fighter in _slots:
		out.put_float(c.hp if c != null else -1.0)


func _chunk() -> Fighter:
	var c: Fighter = Fighter.make(
		Fighter.Kind.GUARD, FIRST_ID + _made, Vector2.ZERO, tuning.chunk_hp
	)
	_made += 1
	c.radius_m = tuning.chunk_radius_m
	c.brain_owned = true
	c.machine = true  # scrap: sparks, never red
	return c


func _place(centre: Vector2) -> void:
	_list = []
	for i: int in _slots.size():
		if _slots[i] != null:
			_slots[i].pos = centre + slot_at(i)
			_list.append(_slots[i])
