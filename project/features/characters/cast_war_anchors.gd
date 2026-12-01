class_name CastWarAnchors
extends RefCounted
## DO NOT EDIT. Generated from shipped alpha by tools/art/cast_war_soles.py.
## Vector4(sole x, sole y, body x, body y) per facing x drawing, px from the cell's
## centre on the foot line (FoeWarCardView.BASE_PX), before the view's mirror.
const EIGHT: String = "war_machine_planted8_armed_walk.png"
const FOUR: String = "war_machine_armed_walk.png"
## The shipped walk (n30: the eight); FOUR = the n28 four (regenerate with --walk).
const WALK: String = EIGHT
const SHEET: String = WALK
## p70 SHA-256 cb469ff594124f30c940d3c688eafc1abe7adc76db923b6522f74bcbd5381eaf
const FOUR70: Array[Vector4] = [
	Vector4(-38.5, -0.5, -3, -139.5),
	Vector4(-1.5, -0.5, -3.5, -132.5),
	Vector4(38, -0.5, -3.5, -140.5),
	Vector4(-9, -0.5, -3.5, -136.5),
	Vector4(-38, -0.5, -16.5, -136.5),
	Vector4(-12, -0.5, -17, -129.5),
	Vector4(32, -0.5, -15.5, -137.5),
	Vector4(-18, -0.5, -16, -132.5),
	Vector4(42.5, -0.5, -11.5, -129.5),
	Vector4(24.5, -0.5, 3.5, -133.5),
	Vector4(47.5, -0.5, 5.5, -128.5),
	Vector4(-18.5, -0.5, 1.5, -127.5),
	Vector4(10.5, -0.5, -7, -137.5),
	Vector4(19.5, -0.5, -5.5, -129.5),
	Vector4(-46.5, -0.5, 5, -125.5),
	Vector4(-14.5, -0.5, -3, -121.5),
	Vector4(0.5, -0.5, -1.5, -132.5),
	Vector4(-41.5, -0.5, 2.5, -132.5),
	Vector4(39.5, -0.5, -2.5, -136.5),
	Vector4(9, -0.5, 2.5, -127.5),
]
## p55 SHA-256 8dbc84c2df128711200ef92694b561bd9866728aac42677e864c80f42e9f9b5a
const FOUR55: Array[Vector4] = [
	Vector4(-39.5, -0.5, 0.5, -139.5),
	Vector4(-37.5, -0.5, -0.5, -131.5),
	Vector4(42, -0.5, -2, -138.5),
	Vector4(2.5, -0.5, -1, -129.5),
	Vector4(-45, -0.5, -16.5, -141.5),
	Vector4(-18.5, -0.5, -16, -132.5),
	Vector4(37.5, -0.5, -17, -141.5),
	Vector4(-14, -0.5, -17, -133.5),
	Vector4(27, -0.5, -0.5, -132.5),
	Vector4(17.5, -0.5, -0.5, -134.5),
	Vector4(41.5, -0.5, -0.5, -127.5),
	Vector4(-51.5, -0.5, -0.5, -127.5),
	Vector4(-3, -0.5, -5.5, -137.5),
	Vector4(16.5, -0.5, -7, -137.5),
	Vector4(35.5, -0.5, -0.5, -129.5),
	Vector4(-45.5, -0.5, -1.5, -127.5),
	Vector4(-38.5, -0.5, 1.5, -140.5),
	Vector4(32, -0.5, 0.5, -132.5),
	Vector4(36.5, -0.5, -4, -134.5),
	Vector4(-35, -0.5, 0.5, -127.5),
]
const FOUR_STEP_M: float = StreetQuestCards.STRIDE_M / 4.0
## p70 SHA-256 e6044316e6cdafb625b03bfe5767165093cb5ef3f3a7632c41944dce8cfe8aec
const EIGHT70: Array[Vector4] = [
	Vector4(-33, 13.5, -1, -172.5),
	Vector4(-33, -4.5, 0, -179.5),
	Vector4(-32, -23.5, 0, -185.5),
	Vector4(-31.5, -41.5, 0, -176.5),
	Vector4(31.5, 13.5, -1, -172.5),
	Vector4(31.5, -4.5, 0, -179.5),
	Vector4(32, -23.5, 0, -185.5),
	Vector4(31.5, -41.5, 0, -176.5),
	Vector4(-1, 9.5, -1, -166.5),
	Vector4(-14.5, -3.5, 0.5, -171.5),
	Vector4(-29, -16.5, 1.5, -176.5),
	Vector4(-41.5, -29.5, 0.5, -172.5),
	Vector4(62.5, 1.5, 0, -168.5),
	Vector4(49, -11.5, 0.5, -173.5),
	Vector4(36, -24.5, 1, -178.5),
	Vector4(22.5, -37.5, 0, -169.5),
	Vector4(45.5, -5.5, -6, -165.5),
	Vector4(26, -5.5, -6, -167.5),
	Vector4(7, -5.5, -6, -167.5),
	Vector4(-12.5, -5.5, -6, -166.5),
	Vector4(-24.5, -17.5, -6, -169.5),
	Vector4(-43.5, -17.5, -6, -170.5),
	Vector4(-62.5, -17.5, -6, -171.5),
	Vector4(-81.5, -17.5, -6, -170.5),
	Vector4(60, -28.5, 23.5, -169.5),
	Vector4(46.5, -15.5, 23, -172.5),
	Vector4(32.5, -2.5, 24.5, -169.5),
	Vector4(19.5, 10.5, 26, -164.5),
	Vector4(-18, -36.5, 24.5, -166.5),
	Vector4(-32, -23.5, 23, -172.5),
	Vector4(-46, -10.5, 23.5, -172.5),
	Vector4(-59.5, 2.5, 25, -166.5),
	Vector4(31, -41.5, 7, -170.5),
	Vector4(31, -23.5, 9.5, -180.5),
	Vector4(30.5, -4.5, 7, -175.5),
	Vector4(30.5, 13.5, 6, -168.5),
	Vector4(-34, -41.5, 7, -170.5),
	Vector4(-34, -23.5, 9.5, -180.5),
	Vector4(-33.5, -4.5, 7, -175.5),
	Vector4(-33.5, 13.5, 6, -168.5),
]
## p55 SHA-256 d8c48577dec01ec0b931835950d6ad8e38da94fe1f2cf570a038211f9adb2039
const EIGHT55: Array[Vector4] = [
	Vector4(-36.5, 9.5, 8.5, -173.5),
	Vector4(-36.5, -6.5, 11.5, -180.5),
	Vector4(-36, -21.5, 15, -185.5),
	Vector4(-35.5, -37.5, 10, -177.5),
	Vector4(39, 9.5, 8.5, -173.5),
	Vector4(39.5, -6.5, 11.5, -180.5),
	Vector4(40, -21.5, 15, -185.5),
	Vector4(39.5, -37.5, 10, -177.5),
	Vector4(-4, 6.5, 2.5, -174.5),
	Vector4(-17.5, -4.5, 4, -178.5),
	Vector4(-29.5, -15.5, 4.5, -182.5),
	Vector4(-43.5, -26.5, 4.5, -180.5),
	Vector4(67, -1.5, 4, -176.5),
	Vector4(54, -12.5, 4.5, -181.5),
	Vector4(40, -23.5, -1.5, -185.5),
	Vector4(27.5, -34.5, 4, -177.5),
	Vector4(51, -5.5, -7.5, -167.5),
	Vector4(31.5, -5.5, -7.5, -169.5),
	Vector4(12.5, -5.5, -7.5, -170.5),
	Vector4(-8, -5.5, -7.5, -168.5),
	Vector4(-23.5, -17.5, -20, -171.5),
	Vector4(-42.5, -17.5, -20, -172.5),
	Vector4(-62, -17.5, -20, -173.5),
	Vector4(-81, -17.5, -20, -172.5),
	Vector4(60, -25.5, 12, -172.5),
	Vector4(47.5, -14.5, 12, -174.5),
	Vector4(31.5, -3.5, 7, -172.5),
	Vector4(17.5, 7.5, 24.5, -167.5),
	Vector4(-13.5, -33.5, 7, -169.5),
	Vector4(-26, -22.5, 15, -177.5),
	Vector4(-39.5, -11.5, 11.5, -174.5),
	Vector4(-53, -0.5, 7, -169.5),
	Vector4(36.5, -37.5, 14.5, -174.5),
	Vector4(36, -21.5, 14.5, -182.5),
	Vector4(35.5, -6.5, 14.5, -178.5),
	Vector4(35, 9.5, 13.5, -172.5),
	Vector4(-35, -37.5, 14.5, -174.5),
	Vector4(-34, -21.5, 14.5, -182.5),
	Vector4(-35.5, -6.5, 14.5, -178.5),
	Vector4(-35, 9.5, 13.5, -172.5),
]
const EIGHT_STEP_M: float = 0.2107
const FOUR_ROWS: int = 4
const EIGHT_ROWS: int = 8
## Derived from WALK alone: switching the walk is the one WALK value (n29-11).
const WALK70: Array[Vector4] = EIGHT70 if WALK == EIGHT else FOUR70
const WALK55: Array[Vector4] = EIGHT55 if WALK == EIGHT else FOUR55
const WALK_STEP_M: float = EIGHT_STEP_M if WALK == EIGHT else FOUR_STEP_M
const WALK_ROWS: int = EIGHT_ROWS if WALK == EIGHT else FOUR_ROWS
