# n45 cap-true: journal (31 December 2026, from 05:03)

- **Seen:** the release build (`RTAI-test.exe`) on a 59.94 Hz screen, limiter 0, vsync mode 3 (mailbox): 180 pictures a
  second in the menu and in the city; 3,817 of 5,750 city pictures carried no step of the game.
- **Worst thing about it:** two of three pictures are drawn for nobody, and the screen gets the steps unevenly.
- **What will be different:** an exported build under mailbox gets the 60 limiter. To be told by pictures a second, by
  pictures without a step, by processor and graphics load.
- 05:08 The limiter at 60 in the release build: 60.0 a second, no picture without a step, none with two.
- 05:17 The same limiter in the editor's build: it lets go of the screen (60.0 instead of 59.9 a second) and slides against
  59.94 Hz. Modelled screen: 39 repeats in 31 s, before 1. So the limiter is for exported builds only.
- 05:25 Release with the limiter again: the same. The repeats sit in spells of about 3 s, one every 16.7 s: that is
  60 steps a second meeting 59.94 Hz, with the start of a picture a millisecond early or late.
