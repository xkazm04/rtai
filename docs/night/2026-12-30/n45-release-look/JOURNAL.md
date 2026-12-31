# n45 release-look: journal

- 03:36 Read before running anything: of 34 asserts in shipped code one does work inside itself, `project/features/bosses/kronk/kronk_cult_edge.gd:76` (decompress). The other six with a call only compare or read.
- The worst thing: no gate starts a release build. `tools/tests/release_compile.mjs` compiles what ships, nothing plays it.
- What will be different: lint names the next such assert by file and line; and one release export has been played, with its log, its times and stills beside the editor's.
