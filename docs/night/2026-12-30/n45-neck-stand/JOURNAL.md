# n45 neck-stand: journal

**Seen.** Today's stand in all 16 cells (eight facings, street and boss pitch), enlarged three times: a striped band wider than the
chest, with ink all round it, lying over the shoulders and over the top of the hose. On the street thin grey scraps stand beside it.
**The worst of it:** at the side and the back the lower edge is one clean inked curve, so it reads as a loose cloth or a ring from every side.
**What will be different.** The ink between neck, chest and shoulder goes; bare metal runs from under the helmet into the shoulders,
the stripes are paint on it and end chipped on the slope of the shoulders; the riveted chest plates stay. One can tell by asking
somebody who does not know: "separate object or part of the body?"

- 12:07 one sheet of all sixteen busts with the band and the top of the chest cut out; the kind of paint as a second picture, cropped above
  the crack and the chest.
- Image 1: all sixteen in place, no shift over half a pixel. Bare metal, no outline round the paint. **Fault: the stripes stop at a clean
  inked seam above the chest plates**, so they read as a painted plate.
- Image 2 (retry 1, an edit of image 1): the lower edge is chipped. In the cells the packer had faults of its own: a soft seam in the open
  left ghost lines of the old outline, a blue gain near zero turned the orange yellow, scraps of the band stayed at helmet and shoulder.
- Three readers on image 2: worn paint on the body, no separate object. **All three said "upper chest".** Measured under the chin, the
  paint was 0.24 helmet widths long; in the picture the owner saw it was 0.27. That is not "less far down".
- Image 3 (retry 2, an edit of image 2): the paint about half as long, on the neck and the slope of the shoulders, the chest bare. Kept.
- The price is less orange. The script lifts what is left by 5 %; 12 % clipped the red and it went amber.

## Second task, 13:26: everything a yes needs, but no image

- `rivet_paint.py` split into parts; the stand still packs byte for byte the same.
- `rivet_paint_poses.py` finds the neck in 682 cells by its stripes, cuts it out and sets each row of steps behind his finished stand of
  the same facing. 23 cells, all of the roll, have no neck to be seen.
- The trial with the stand's own neck as a stand-in found, and I mended: chest pulled to orange (rust is warm too); black specks where a
  stripe's highlight was taken for an arm; the band's far end left behind his ear (its glint was taken for an eye); rust on the helmet
  taken for the band; a hose link torn off; clear texels losing their colour; orange eyes cut out in some strides; and a wrong line in my prompt: the hole
  is wider than his neck, because the old band was.
- A rule for orange eyes cost a stripe in two other cells. It now holds for run and walk only; the other 426 cells are cut as before it.
- The armed sheets need none of their four packers: they hold his bare cells texel for texel, so the painted neck goes in where the bare
  texel still shows. Their packers would have left the old neck's lower half standing: they look for him above the stripes' lower edge.
- Found on the way: foot travel is looked up by the drawn picture's path. A painted walk would have missed the table and slid.

## Third task, 15:50: the owner said yes to the short paint; every pose

- The first picture was started without `env.sh`, so without the shared image lock. Nobody else held it at that moment.
- run_70a, first try: a hose hung loose behind his back. A line about hoses in the prompt, second try good.
- run_55a: pale mauve metal, because the tone was measured over the chin that gets replaced; and the boss run's long chin covered the
  stripes. Tone is now measured only where painting and cell agree, and that one row takes the stand's short chin.
- strikes_70: the bare metal under the stripes read as a pinker bib. A second image changed next to nothing. Mended in the script:
  bare metal is brought to the lit chest of the same facing.
- Scraps, all mended by script: rust on ears, knee and elbow taken for the band; edges without ink; two limbs cut off under him; ears, arms
  and hoses nibbled where a slot of the picture ended.
- The nozzle: the same step (boss camera, to the right, step 1) had lost it with all three guns. One cell in each, laid again from the bare cell.
- 16:39 the commit was refused: Godot had imported the new pictures uncompressed. They now have the settings of the other figures.
- The first boss film was taken from too far to judge a neck; the second camera left him. `--boss-cam --duel-zoom=on` shows him.
- The full unit run hit its 600 s limit with one red test: the umbrella test of n45 still wanted the neck held back. Mended. Scenarios: 12 of 55 ran.
