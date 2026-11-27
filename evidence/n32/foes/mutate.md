# b10 mutate (n32 foes), run at HEAD ab403029 / 5fbba872, `--max=12`

| file | tests | score | notes |
| --- | --- | --- | --- |
| `features/combat/ai/squad_fire_flags.gd` | test_foe_shooters_flag | 10 / (10 + 1) = 90.9 % | 1 invalid (delete of the `apply(...)` call in `from_launch`, not testable headless) |
| `features/combat/squad/squad_cover_hold.gd` | test_squad_cover_hold, test_squad_cover_seam | 10 / (10 + 1) = 90.9 % | 1 timeout |

Survivors (no test added; the lane Godot lock was handed to the director's sweep first):
- `squad_fire_flags.gd:22` `dmg[0]` -> `dmg[1]` in the `is_valid_float` guard: a gap. A test `apply(r, "", "abc:1.3")` asserting `own_damage` is unchanged would kill it.
- `squad_cover_hold.gd:27` `var events: int = 0` -> 1: the initial event count is not pinned; a gap (assert `events == 0` on a fresh hold).
