class_name StreetStumbleMarks
extends RefCounted
## DO NOT EDIT. Written by tools/art/cop_stumble.py with the sheet it registers.
## Per drawing (jolt, step, catch, rise) and facing, in texels from the man's own spot:
## the boot that carries him and the other one (BOOTS), the top of his cap (CROWN). ROOT: that
## spot in a cell.
const ROOT: Vector2 = Vector2(136, 240)
const BOOTS: Array[Vector4] = [
	Vector4(0.0, 0.0, 46.8, -37.1),
	Vector4(0.0, 0.0, 65.3, -46.0),
	Vector4(0.0, 0.0, 65.0, -65.0),
	Vector4(0.0, 0.0, 44.6, -57.9),
	Vector4(0.0, 0.0, 43.9, -49.3),
	Vector4(33.0, 16.5, -33.0, -16.5),
	Vector4(40.2, 17.9, -40.2, -17.9),
	Vector4(52.2, 2.5, -52.2, -2.5),
	Vector4(47.8, -3.2, -47.8, 3.2),
	Vector4(-25.3, -20.5, 25.3, 20.5),
	Vector4(-52.4, 0.5, 52.4, -0.5),
	Vector4(-43.2, 7.6, 43.2, -7.6),
	Vector4(-50.5, 8.8, 50.5, -8.8),
	Vector4(22.5, 7.1, -22.5, -7.1),
	Vector4(-41.3, 0.0, 41.3, 0.0),
	Vector4(-50.8, 0.8, 50.8, -0.8),
	Vector4(-43.7, 10.8, 43.7, -10.8),
	Vector4(-49.5, 7.5, 49.5, -7.5),
	Vector4(31.1, 5.6, -31.1, -5.6),
	Vector4(-42.4, 0.0, 42.4, 0.0),
]
const CROWN: Array[Vector2] = [
	Vector2(7.6, -198.2),
	Vector2(-10.6, -178.8),
	Vector2(-50.0, -164.0),
	Vector2(-32.1, -135.9),
	Vector2(0.0, -146.2),
	Vector2(-17.8, -181.7),
	Vector2(-31.9, -158.6),
	Vector2(-60.2, -151.5),
	Vector2(-41.4, -131.8),
	Vector2(6.5, -135.3),
	Vector2(-3.6, -152.0),
	Vector2(11.0, -129.4),
	Vector2(14.5, -124.8),
	Vector2(31.1, -112.9),
	Vector2(4.5, -126.8),
	Vector2(-3.6, -167.0),
	Vector2(5.1, -149.2),
	Vector2(-2.0, -147.0),
	Vector2(9.6, -133.7),
	Vector2(1.4, -134.8),
]
