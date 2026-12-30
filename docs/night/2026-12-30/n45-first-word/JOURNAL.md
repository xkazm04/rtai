# first-word: journal

- **Seen (look-whole, 5 and 32, and read in the code):** the first page says "[melee]: quick claw"; four foes in the range are named by their raw keys.
- **The worst thing about it:** it is the first sentence the game says, and it is the program's own word.
- **What will be different:** the page says "[F]: quick claw"; the range says Pouncer, Winch, Lobber, Snapper. One can tell by a test that starts the game in a fresh engine and reads the first page, and by a list of every key the code can build.
- **Searched first:** `docs/decisions.md` line 1015 (the menu pad is installed at boot on every run), 1083 (a handheld starts pad first), 1516 (the card names the chapter). Nobody decided to leave the desktop's keys out of the boot; the handheld lane only mended its own row.
- **23:47** The new test failed on the old code: "[melee]" on both first pages. On the mended code it found a third one nobody had listed: Options > Controls shows "[power_gearbox]".
- **00:07** A probe (not kept) opened eleven scenes with a window, noted every key the game asked for and read every label: nothing raw was left on screen. The engine died as the probe quit; two runs without the probe's recorder ended with exit 0, one of them after three modes. The fault was the recorder's.
- **00:08** The page behind `ux_title` has no painting. The brief and look-whole both took it for a painted one; nobody had looked.
