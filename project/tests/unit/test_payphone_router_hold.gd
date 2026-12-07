extends GutTest
## PayphoneRouter.hold (Ringside's delay_contract): a held router rings nothing even at heat 0,
## a release rings again, and a router that never holds hashes exactly as before.


func _hash(r: PayphoneRouter) -> PackedByteArray:
	var out: StreamPeerBuffer = StreamPeerBuffer.new()
	r.write_state(out)
	return out.data_array


func test_a_held_router_keeps_calls_waiting_at_heat_zero() -> void:
	var r: PayphoneRouter = PayphoneRouter.new()
	r.queue_call("box")
	r.hold(true)
	r.step(0)
	assert_eq(r.state("box"), PayphoneRouter.Phone.WAITING)
	r.hold(false)
	r.step(0)
	assert_true(r.ringing("box"))


func test_holding_quiets_a_ringing_phone() -> void:
	var r: PayphoneRouter = PayphoneRouter.new()
	r.queue_call("box")
	r.step(0)
	assert_true(r.ringing("box"))
	r.hold(true)
	r.step(0)
	assert_eq(r.state("box"), PayphoneRouter.Phone.WAITING)


func test_the_hold_is_hashed_only_while_on() -> void:
	var a: PayphoneRouter = PayphoneRouter.new()
	var b: PayphoneRouter = PayphoneRouter.new()
	a.queue_call("box")
	b.queue_call("box")
	assert_eq(_hash(a), _hash(b))
	b.hold(true)
	assert_ne(_hash(a), _hash(b))
	b.hold(false)
	assert_eq(_hash(a), _hash(b))
