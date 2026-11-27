# n32 melee 03b: reach in eight facings, split for the clock (supersedes the timing of 03a)

Read `evidence/briefs/n32-melee-03a-reach-facings.md` first: its goal, Deliver 1-5, Rules and Allowlist all bind.
Only the ORDER and the clock change, because another builder (02h) is the lane's Godot user until about 05:45.

Run `date +%H:%M` first. Hard stop: report and END at **06:12** wall clock, whatever state you are in.

## Order
A. (code only, no Godot) Deliver 1: `--facings=` on `project/dev/melee_n31/blade_pixels.gd` (default output
   identical: no flag = `[0, 90, 315]`) and its passthrough in `tools/melee/blade_volume.mjs` (`--facings=`).
   Add/extend a `tools/melee/*.test.mjs` for the arg parsing if there is a pure function to pin. Run
   `node --test "tools/melee/*.test.mjs"` and `node tools/lint/lint.mjs`. The parse check
   `node tools/godot/check.mjs res://dev/melee_n31/blade_pixels.gd` needs Godot: run it only when
   `build/n31/godot.lock` is absent (create the lock exclusively `03b <pid> <HH:MM>` around it, remove it after).
   **Commit A by 05:42** (`git commit -m "n32 melee 03b: blade_pixels --facings" -- <paths>`; the pre-commit hook
   takes ~10 min on this machine; never `--no-verify`). This is the lane's last code commit of the night: if it
   cannot be committed by 05:55, drop it (restore the files to HEAD with `git checkout -- <paths>`) and report.
B. (reading only, while you wait for the lane lock) Deliver 4: the cause by reading code, with file:line.
C. When the lane lock `build/n31/godot.lock` is free (02h done; poll every minute with `cat`), Deliver 2: run
   blade_volume at HEAD for `katana` first with all eight facings (background it with an out file under
   `build/n32/03-reach/`), then the other weapons if time allows (plasma_sword, chainsaw, electro_baton, hands).
   Stop any run you started by 06:10 (by its PID, never by name) so the lane Godot is free for the gate at 06:15.
D. Deliver 3: `evidence/n32-melee/03-reach/before.md` with whatever weapons finished (say which did not).
   Commit the evidence (`evidence/**` only) by 06:10.

Another builder (02h) edits `project/features/player/melee_smear_view.gd`, `project/features/characters/rivet_swipe.gd`
and plasma/smear tests: do not touch them.
