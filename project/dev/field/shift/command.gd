class_name ShiftCommand01
extends RefCounted
## One decision from a person or from the optional guided tour.
var motion := Vector2.ZERO
var press: bool = false
var hold: bool = false
var back: bool = false
var step: int = 0
var row: int = -1
var member: int = -1
var destination := Vector2.INF
var site: int = -1
var study: bool = false
var toggle_book: bool = false
