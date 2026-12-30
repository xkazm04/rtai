# first-word: no raw words, and what the game could open with

## In three lines
- **Before:** the first page said "[melee]: quick claw", four foes in the range were called RANGE__KIND__POUNCER, WINCH, LOBBER and SNAPPER, and Options > Controls showed "[power_gearbox]", "[ghost_deploy]" and "[weapon_slot_1]" to 4.
- **Now:** "[F]: quick claw"; Pouncer, Winch, Lobber, Snapper; and a dash where an action has no key. No switch.
- **The painted title page is not painted.** Behind `ux_title` lies a dark panel on plain grey. All its buttons work, but I would not open the game with it as it is.

## Expected, and whether it held
- That two lines would mend both faults: yes.
- That more raw words would turn up in the modes: only one place did, the Controls tab, and the new test found it, not the search.
- That a painted page was waiting to be switched on: no.

## Earlier work found and used
- look-whole, numbers 5 and 32: both causes were right.
- `docs/decisions.md`: the menu pad buttons are already installed at boot on every run (7 November), and only the handheld row also got the gameplay actions. Nobody had decided against the desktop.
- The names: "Mostly pouncers" stands on a street card already; the other three are the names the tables and the code use. I found no other name for them.

## What landed
- `project/boot/launch_args.gd`: the player's actions are in place before the first page, on every launch.
- `project/data/loc/en.po`: the four names, and a missing blank line that hid one entry from our own text check.
- `project/features/menus/options/controls_tab.gd`: "[-]" for an action without a key.
- `project/tests/unit/test_first_word.gd`: builds the first page as a fresh engine does, reads every menu page, and checks that each foe, street card, upgrade and action has its text.
- Nothing was taken back.

## The search for more
- Every key written in the code and every key the code builds from a table (foes, street cards, upgrades, settings, hints, actions, damage types) against `en.po`: only the four names were missing on screen.
- A probe with a window, seed 3, normal start: test menu, workshop, 3D boss workshop, side missions menu, range, street, survival, arena, city drive, One more block, the title and the start of the prologue. Pause was pressed in the six modes (I looked at three of those pictures). No raw word was left. The upgrade card's heading holds the bare key GAUNTLET__CHOOSE, but the engine translates it as it draws; its text is there.
- Two keys have no text but fall back to plain words, so nothing shows: `WEAPON__HANDS` and `CAST__WARDEN` (the second is a quest text).
- **Not covered:** the ten side missions themselves, a boss fight, later waves and their cards on screen (their texts are checked by the test), and a run with `--n45=on`.

## The page behind ux_title
Looked at in 1280x720 and 1920x1080; it is centred and sharp in both.

| Pressed | What happens |
|---|---|
| New game | the prologue starts; with a save it asks first, "No" is chosen |
| Continue | goes on in the prologue |
| Options | opens; Escape comes back to the same button |
| Test mode | opens the test menu (only in our builds) |
| Quit | asks first; Yes ends the game cleanly |
| Up, down, Escape, mouse | work; Down stops at Quit and does not go round |

**What is wrong with it**
- No picture, no Rivet: a small dark panel on grey. The street painting behind the test menu (`features/menus/art/d5/loading_rivet.png`) is not used here.
- With a save it says "Continue: Prologue, yard_arrival, 0 min". That is a raw word too. I left it, because the page is off and I was to build nothing there.
- The keys are not on it; a new player finds them only under Options > Controls.

## One command to see it
`node tools/dev/run.mjs range --windowed` for the names; for the first page `"$GODOT_BIN" --path project --position 0,1440 res://boot/quest1.tscn`.

Stills: `C:/Users/kazda/kiro/gtai-masters/n45/first-word/` with `frames.json`. Stills only, no film. The two "before" stills were made on the new code with the fault put back.

## State of the checks
- Lint: 24 of 24 pass in the commit hook (formatting checked on the changed files only).
- Unit: 133 passed, 0 failed in 22 files, `test_crowd_readback` among them.
- Scenarios: 17 of 17 pass: all that name a quest, the prologue, autosave, pause and handheld focus.
- **Seen failing before:** the first page and the Controls tab. The range check did not run red in its final form: its first form read too short a list of foes, and the repeat ran out of time waiting for the computer. A plain comparison shows the four names missing in the old text file and none now.
- The full suites were not run.

## Written outside my own folders
`project/tests/unit/test_first_word.gd`, one line in `docs/decisions.md`, this folder.

## Found, not mine
- In the range the panel of the four souls covers the name "Robot thug", and the box at the top left covers "Patrol cop" and half of "SWAT" (1280x720, seed 3, from the start).

## For the owner
**What does the game open with?** I recommend today's page for now, and the other one once it has the street painting behind it, a readable Continue row and the keys. The painting exists, so no new image is needed; it is a small piece of work.

## Still weak
- In Options > Controls the pad column shows a keyboard key where the pad has no button ("[Shift]" for Dash). It is misleading, not raw; I left it.
- On the ux_title page the buttons were pressed with the mouse; Enter and a gamepad were not tried.
- What a player will hardly notice: the dash in the Controls tab. The first page they will.
