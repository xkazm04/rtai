extends RefCounted
## Cut one set of clothes for the serving staff. Mesh resources are shared,
## while the skeleton, eyelids and restraint animation are per person.
const Tailor = preload("res://dev/field/shift/attendant.gd")
const Barber = preload("res://dev/field/shift/faces.gd")
const Bar = preload("res://dev/field/shift/canteen.gd")

var torso := Tailor.new().shirt()
var shoes := Tailor.new().shoes()
var upper: Array[Mesh] = [Tailor.new().upper(-1.), Tailor.new().upper(1.)]
var lower: Array[Mesh] = [Tailor.new().lower(-1.), Tailor.new().lower(1.)]
var faces: Array[Mesh] = [Barber.new().server(true), Barber.new().server(false)]
var blink := Barber.new().blink()
var brow := Barber.new().brow()
var lips: Array[Mesh] = [Barber.new().lips(false), Barber.new().lips(true)]
var collar := Bar.new().collar()
var chain := Bar.new().irons()
var tray := Bar.new().platter()
var carafe := Bar.new().carafe()
