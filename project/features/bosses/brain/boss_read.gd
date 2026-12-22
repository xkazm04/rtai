class_name BossRead
extends RefCounted
## What a boss sees of Rivet this tick (--boss-brain), filled once per tick by BossBrain.read.
## Distances in metres, speeds in m/s, all from the sim (replay-safe).

var dist: float = 0.0
## Rivet - boss.
var rel: Vector2 = Vector2.ZERO
var vel: Vector2 = Vector2.ZERO
## Speed toward the boss (+ = closing in).
var closing: float = 0.0
## Signed angular speed round the boss, degrees per second.
var orbit_dps: float = 0.0
## Rivet stands in the boss's rear 120 degrees.
var behind: bool = false
var guarding: bool = false
var rolling: bool = false
## A roll began this tick (BossHabits' roll_spam).
var rolled: bool = false
## The way the last roll went (n43: BossMind reads its side).
var roll_dir: Vector2 = Vector2.ZERO
var sprinting: bool = false
var los_blocked: bool = false
## A gun shot left Rivet's hand this tick.
var shooting: bool = false
var swinging: bool = false
## &"" or &"whiff", &"roll_end", &"reload", &"guard_broken": readable for boss_brain.json
## opening_s after it happened.
var opening: StringName = &""
## Rivet's own health, 0..1.
var hp_frac: float = 1.0
## Rivet's hit is winding up (not yet active): a swing the boss can still answer.
var winding: bool = false
var reloading: bool = false
