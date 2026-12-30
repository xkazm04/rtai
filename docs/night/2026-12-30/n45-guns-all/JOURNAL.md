# n45 guns-all: journal

- **Seen first** (code, 22:50): `--weapon=gatling` with a bot fights with bare hands. The hook arms him, then the weapon
  wheel (`RivetWheel._sync`, first tick) puts every launch gun away and waits with hands selected. The boss bot presses slot 1
  on tick 0, so only a sidearm (pistol) comes out; the gatling lies in slot 3, the plasma rifle in slot 2. The `gunplay` bot presses
  nothing, so even the pistol stays away. `--boss-blade` has the same fault: under the wheel `carry.take` does not draw.
- **The worst:** every boss film of a big gun so far showed claws.
- **Different after:** the weapon asked for is in the hand by tick 2, or one line says it is not. To be told by the count's `held` column.
