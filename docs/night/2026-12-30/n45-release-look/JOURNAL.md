# n45 release-look: journal

- 03:36 Read before running anything: of 34 asserts in shipped code one does work inside itself, `project/features/bosses/kronk/kronk_cult_edge.gd:76` (decompress). The other six with a call only compare or read.
- The worst thing: no gate starts a release build. `tools/tests/release_compile.mjs` compiles what ships, nothing plays it.
- What will be different: lint names the next such assert by file and line; and one release export has been played, with its log, its times and stills beside the editor's.
- 03:56 The city's baked files in the three worktrees I looked at (mine, n45-int, n45-tool-truth) are of generator v39, the code is v40. `export_checked.mjs` refuses them; the game makes the blocks anew without a word. Baked afresh here (20 s): 256 of 256 fit.
- 04:10 One export of `windows-test`, 57 s, after the full gate had ended. A scene argument is refused by a release template; an `override.cfg` beside the exe is read.
- 04:15 to 04:51 The release build played, each time while no full gate ran. My first drive was 15 s in the car: it was wrecked. The probe now takes the next car: 110 s of 120.
- First stills cost a quarter of a second each and looked like stalls of the game: they are saved on a thread now.
