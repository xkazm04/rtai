# n45 crash-trace: journal

**What I saw.** Two engines of this night ended with 3221225477, both headless: card-steady's chase (seed 5, 18.8 s, 19:19) and a unit run of
armed-walk (08:49), which nobody had reported. card-steady's log went with its worktree; armed-walk's backtrace is kept in the builder's transcript
and names one script line: a loop over `GRIDS[art]`, a typed `const Dictionary[String, PackedStringArray]`.
**The worst about it.** The same kind of read stands in the shipped game, in the drawing of every car (`vehicle_views.gd`, `return FINE[art]`).
**What will be different.** No such read is left, lint refuses a new one, and an engine that falls over leaves its trace outside the worktree.
How one can tell: the unit test fails before; the tiny case below falls over before and not after; every car row turns through nine views.

## The driver (Athena's note of 21:58): no
- The 50 `LiveKernelEvent` 141 / 117 reports of 21:55 to 21:56 are old: each names a dump of 14 November to 27 December. Windows sends the same 50 again
  every four hours or so (01:39, 05:32, 09:02, 13:03, 17:08, 21:56).
- The driver's own entries (System log, nvlddmkm 153) end on 27 December 03:52. None today.
- Both crashed engines were headless: no window, no graphics driver.

## The smallest case (0.2 s, every time)
```gdscript
extends SceneTree
const P: Dictionary[String, PackedStringArray] = {"a": ["x", "y"]}
func _init() -> void:
	var k: String = "a"
	for x: String in P[k]:   # exit 3221225477
		print(x)
```
The const keeps the literal's plain `Array` (`typeof(P[k])` is 28); the compiler takes it for the packed array of its declared type.

| read | String | int / float |
|---|---|---|
| `P[k]` in a loop, `.has`, `in`, put into a typed variable | falls over | foreign numbers, other ones in each launch |
| `P.get(k)`, `P["a"]`, a `static var`, `P.values()` | right | right |
| `const Array[Packed...]` of literals, by index or in a loop | the same fault | the same fault |
| the same with elements that are packed consts by name | right | right |
| `Dictionary[String, float]` from ints, `StringName` from strings | right | right |

Found before, not followed up: a comment in `rivet_gun_diag.gd` says the subscript "reads its packed array as 0.0".
