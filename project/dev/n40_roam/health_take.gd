extends "res://dev/n40_roam/car_hits.gd"
## n45 roam-health (dev): car hits in the city, then quiet, so the health card shows, repairs
## with him and leaves. He is whole for 1.5 s, two cars hit him 3 s apart, then nothing.
## Usage: node tools/film/take.mjs project/dev/n40_roam/health_take.tscn --out=<mp4>
##   --seconds=19 -- --roam-take=stand --roam-seconds=30 --roam-health-n45=on

const CARS: Array[int] = [90, 270]
const NEVER: int = 1 << 30


func _ready() -> void:
	super._ready()
	_next = CARS[0]


func _process(_delta: float) -> void:
	var had: int = _sent
	super._process(0.0)  # car_hits steps on the clock's tick
	if _sent > had:
		_next = CARS[_sent] if _sent < CARS.size() else NEVER
