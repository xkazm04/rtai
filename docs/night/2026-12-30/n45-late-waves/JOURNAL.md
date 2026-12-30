# n45 late-waves: journal

**What I saw.** The slow frames of a five-wave fight are not spread over the late waves. They bunch in the first four
seconds of waves 2, 3 and 4; late in a wave, and in wave 5, there are almost none.
**The worst thing.** A slow frame has no single culprit: 14 ms of script (6 of it the fight itself), 11 of redrawing,
3 to 4 of rendering. Every row is dearer while a wave walks in. What grows from wave to wave is the dead (their parts,
shadows and wounds are laid and drawn anew every frame), what comes and goes is the soul on the street, and three things
cost the same from the first minute to the last though nothing about them changes: the soul's strip, the shadow pass and
the depth sort, which each walked some 300 nodes a frame.
**What will be different.** Nothing to the eye. The same picture is drawn with fewer redraws and walks. One can tell by
the counts by wave, equal hashes, equal stills, and the slow frames of the same 90 s in three pairs a seed.

## Written while working
- 08:12 start. Counting headless first, the capture slot is busy.
- My first windowed "before" had my changes in it already. Kept as an "after"; the old code now has a tree of its own,
  so old and new run in turn.
- The soul's strip went on redrawing after the first try: its cooldown moves every tick. Cut into layers, so only the
  moving arc is drawn anew.
- Left alone: caching the launch flags (tests write them directly, little to win); settled kills laid every frame
  (0.3 ms, but eight arts each with its own end: not worth a picture that might differ).
- The old code windowed at last (seed 1). In its slow frames the soul on the street stands out: his shadow, the held end
  of Ohm's bolt and his tail are 2.4 ms more than in the frames around them. The shadow was 44 circles, the bolt was drawn
  anew for a second and a half in which nothing about it moved, the tail asked for each of its points three times.
- And a surprise: one frame of 5 to 16 ms two ticks into every wave. A block of street comes in a whole block ahead of
  Rivet; that frame paid for some six hundred pen strokes under its kerbs and fronts, and for its furniture's art read
  back from the graphics card. Nobody can see that block yet. Now it is worked out a piece a frame, hidden, then drawn.
- Looked at the stills and saw my mistake: the soul in these fights is Tonnage, not Ohm. The row I had put down to Ohm's
  bolt is the debris of Tonnage's landing: sixteen paper chips, each five shapes, and seven puffs, sent anew every tick for
  1.75 s after each drop. Now one shape. The change to Ohm's bolt is right too, but no fight measured here shows it.
- First pairs on the graphics card: seed 1 much better, seed 7 not. Looking into seed 7 showed that my second commit does
  nothing: the hitch at each wave's start is still there. The new block comes in exactly at the edge of the picture
  (59.98 m against 60), so there is no hidden time to prepare it in, and I had not measured it before writing the message.
- Taken back and done from the other end: the block that comes next can be read off the street's own stream (put back at once), so its
  strokes and art are worked out during the wave before, a piece a frame, into the keeps the drawing uses anyway. First
  try missed the waves where a road was chosen (the wait began anew); second try has them all: the new block's
  paint on the start frame fell from 4.5 to 6.5 ms to 0.2 to 0.6 at all eleven wave starts of both seeds (headless).
  (Without a window the last row of a frame also holds the time up to the next frame, so whole-flush sums there mislead.)
- The stills caught the debris: with all sixteen chips in one array 21 of 182 pictures of seed 1 differed, by one or two
  levels of 255 on up to eight pixels. Nobody would see it, but the rule is the same picture. Turned on the processor the
  corners round differently than on the graphics card. Now each chip is one shape under the engine's own transform (two
  buffers a chip instead of five): 0 of 182 differ, and 0 of 227 on seed 7.
