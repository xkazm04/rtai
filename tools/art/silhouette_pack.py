"""Silhouette test pack from a CastPlate contact sheet (cast_lineup.gd). Run: python -I.

  silhouette_pack.py --sheet=<png> --out=<dir> [--seed=33] [--facing=front|back] [--columns=a,b,..] [--skip=rivet]
      [--cut=body|shadow] [--judges=N]
  silhouette_pack.py --grey-sheet=<pack dir>   (judge_sheet_grey.png from the existing sNN_grey.png, nothing else touched)
  silhouette_pack.py --score=answers.json --key=key.json
  silhouette_pack.py --selftest

Sheet layout (cast_plate.gd): paper matte = pixel (0,0); two rows (front, back), one column per
portrait; titles/captions are text OUTSIDE the figure bands (rows end 19 px above the caption line
486 / 981, titles sit at y 90 / 588), so cropping inside the bands cannot leak a label.
Figure = pixel >= 12 levels from paper in any channel (as CastPlate._bounds) and NOT shadow.
Shadow = the engine cast shadow: a low-chroma grey (r>=g>=b-3, r-g<=7, g-b<=12, green 20..97 % of
paper) that is connected to the paper through such pixels (4-conn flood from the crop border).
Measured on the old sheet: shadow greys are 172,167,160 / 136,132,128 / 102,98,98 (not exactly
paper*k). Same-tint plates enclosed by outline never reach the paper and stay figure.

--judges=N (n35 judges J2): N packs <out>/jNN, each its own shuffle (seed + NN), plus <out>/blind/jNN with only
the judge sheet and the flat crops, the folder a judge is given. One judge per shuffle: sheet order moved one kind
12/12 -> 2/6 for the same image and model. Fold the answers with `judge_rates.py --merge`.

--cut=body (the default when the sheet is cast_lineup's shadow-free twin, `*_body.png`, n35 judges J1):
the sheet was exposed with every shadow hidden (rig cast shadows, card contact shadows, war rings), so
figure = ink and nothing is cut: a neutral-grey or white edge touching the paper stays figure. The
shadow heuristic (--cut=shadow, the default for a photo sheet) eats exactly those edges (n35 swatriot:
the contractor's pale vest and grey cuffs), so judges never saw the contractor's true outline.
The body cut also reads ink at BODY_THRESH (1 level), not 12 (n36 shapes C4): the shadow-free exposure's paper is
a flat matte (every background pixel is the exact paper value), so white art within 12 levels of the paper (the
contractor's hat dome) is figure, not a hole.
"""
import json, random, sys, tempfile
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

BANDS = {"front": (100, 472), "back": (600, 967)}
TABLES = Path(__file__).resolve().parents[2] / "project/data/tables"


def lineup_columns(enemies, gauntlet):
    """The cast_lineup.gd portrait order: Rivet, every enemies.json kind but the prologue-only
    ones (gauntlet.json roster_exclude) in table order, then those (warden, then Mulroney)."""
    late = list(gauntlet["roster_exclude"])
    return ["rivet"] + [r["id"] for r in enemies["archetypes"] if r["id"] not in late] + late


COLUMNS = lineup_columns(*(json.loads((TABLES / f"{n}.json").read_text(encoding="utf-8")) for n in ("enemies", "gauntlet")))
THRESH, GAP = 12, 12
BODY_THRESH = 1  # the shadow-free twin's paper is exact: any level off it is art (n36 shapes C4)
# Cards drawn with no cast shadow (cast_lineup: "shadow pixels 0"): their grey plates would read as shadow.
SHADOWLESS = "robot_thug robot_gunner sentry_turret shield_robot war_machine".split()


def figure_mask(rgb, paper, shadow=True, thresh=THRESH):
    """ink minus shadow. Shadow-coloured pixels count as shadow only when they connect to the
    paper through other shadow/paper pixels: a grey plate ringed by dark outline stays figure."""
    a = rgb.astype(int)
    ink = np.abs(a - paper).max(2) >= thresh
    if not shadow:
        return ink
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    tint = (r >= g) & (g >= b - 3) & (r - g <= 7) & (g - b <= 12) & (g >= 0.20 * paper[1]) & (g <= 0.97 * paper[1])
    free = ~ink | (ink & tint)  # paper or shadow-tinted
    reach = np.zeros_like(free)
    stack = [(y, x) for y in range(free.shape[0]) for x in (0, free.shape[1] - 1)]
    stack += [(y, x) for x in range(free.shape[1]) for y in (0, free.shape[0] - 1)]
    while stack:
        y, x = stack.pop()
        if 0 <= y < free.shape[0] and 0 <= x < free.shape[1] and free[y, x] and not reach[y, x]:
            reach[y, x] = True
            stack += [(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)]
    return ink & ~(tint & reach)


def components(mask):
    """8-connected components of a small mask, each a list of (y, x)."""
    seen, out = np.zeros_like(mask), []
    for y, x in zip(*np.nonzero(mask)):
        if seen[y, x]:
            continue
        stack, comp = [(y, x)], []
        seen[y, x] = True
        while stack:
            cy, cx = stack.pop()
            comp.append((cy, cx))
            for dy in (-1, 0, 1):
                for dx in (-1, 0, 1):
                    ny, nx = cy + dy, cx + dx
                    if 0 <= ny < mask.shape[0] and 0 <= nx < mask.shape[1] and mask[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        stack.append((ny, nx))
        out.append(comp)
    return out


def column_boxes(rgb, paper, band, thresh=THRESH):
    y0, y1 = band
    ink = (np.abs(rgb[y0:y1].astype(int) - paper).max(2) >= thresh).any(0)
    xs = np.nonzero(ink)[0]
    groups = np.split(xs, np.where(np.diff(xs) > GAP)[0] + 1) if len(xs) else []
    return [(int(g[0]), int(g[-1]) + 1) for g in groups]


def crop_figure(rgb, paper, band, xr, shadow=True, thresh=THRESH):
    sub = rgb[band[0]:band[1], xr[0]:xr[1]]
    comps = [c for c in components(figure_mask(sub, paper, shadow, thresh)) if len(c) >= 6]  # drops shadow-edge specks
    if not comps:
        return None
    keep = np.zeros(sub.shape[:2], bool)
    for c in comps:
        for y, x in c:
            keep[y, x] = True
    ys, xs = np.nonzero(keep)
    sl = (slice(ys.min(), ys.max() + 1), slice(xs.min(), xs.max() + 1))
    return keep[sl], sub[sl], len(comps), (band[0] + int(ys.min()), band[0] + int(ys.max()) + 1)


def default_cut(sheet):
    """body for cast_lineup's shadow-free twin (`*_body.png`), shadow for the photo sheet."""
    return "body" if Path(sheet).stem.endswith("_body") else "shadow"


def make_pack(sheet, out, seed, facing, columns, skip, flat=SHADOWLESS, cut=None):
    cut = cut or default_cut(sheet)
    if cut not in ("body", "shadow"):
        sys.exit("--cut is body or shadow, not %r" % cut)
    if cut == "body":
        flat = columns  # nothing to cut: the exposure has no shadow
    rgb = np.array(Image.open(sheet).convert("RGB"))
    paper = rgb[0, 0].astype(int)
    band = BANDS[facing]
    thresh = BODY_THRESH if cut == "body" else THRESH
    boxes = column_boxes(rgb, paper, band, thresh)
    if len(boxes) != len(columns):
        sys.exit("found %d figures in the %s band, expected %d (%s): pass --columns" % (len(boxes), facing, len(columns), ",".join(columns)))
    items = []
    for kind, xr in zip(columns, boxes):
        if kind in skip:
            continue
        got = crop_figure(rgb, paper, band, xr, kind not in flat, thresh)
        if got is None:
            sys.exit("no figure for " + kind)
        items.append((kind,) + got)
        print("%-18s x %d-%d y %d-%d  %dx%d  parts %d" % (kind, xr[0], xr[1], got[3][0], got[3][1], got[0].shape[1], got[0].shape[0], got[2]))
    order = list(range(len(items)))
    random.Random(seed).shuffle(order)
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    key, flats = [], []
    for n, i in enumerate(order, 1):
        kind, mask, sub, _, _ = items[i]
        name = "s%02d" % n
        flat = np.where(mask, 0, 255).astype(np.uint8)
        lum = (sub @ np.array([0.299, 0.587, 0.114])).astype(np.uint8)
        Image.fromarray(flat, "L").save(out / (name + "_flat.png"))
        Image.fromarray(np.where(mask, lum, 255).astype(np.uint8), "L").save(out / (name + "_grey.png"))
        key.append({"img": name, "kind": kind})
        flats.append(flat)
    (out / "key.json").write_text(json.dumps(key, indent=1))
    judge_sheet(flats, out / "judge_sheet.png")
    grey_sheet(out)
    print("wrote %d kinds to %s (seed %d, %s, cut %s)" % (len(key), out, seed, facing, cut))


def make_judge_packs(sheet, out, seed, judges, *args, **kw):
    """`judges` packs, one shuffle each, and their blind copies (judge sheet and flat crops only)."""
    out = Path(out)
    for n in range(1, judges + 1):
        pack, blind = out / ("j%02d" % n), out / "blind" / ("j%02d" % n)
        make_pack(sheet, pack, seed + n, *args, **kw)
        blind.mkdir(parents=True, exist_ok=True)
        for f in [pack / "judge_sheet.png", *sorted(pack.glob("s[0-9][0-9]_flat.png"))]:
            blind.joinpath(f.name).write_bytes(f.read_bytes())
    return out


def judge_sheet(flats, path, per_row=4, scale=3, pad=6, head=14):
    cw, ch = max(f.shape[1] for f in flats), max(f.shape[0] for f in flats)
    cw, ch = (cw + 2 * pad) * scale, (ch + pad) * scale + head
    rows = (len(flats) + per_row - 1) // per_row
    sheet = Image.new("L", (cw * per_row, ch * rows), 255)
    d = ImageDraw.Draw(sheet)
    for i, f in enumerate(flats):
        ox, oy = (i % per_row) * cw, (i // per_row) * ch
        img = Image.fromarray(f, "L").resize((f.shape[1] * scale, f.shape[0] * scale), Image.NEAREST)
        sheet.paste(img, (ox + (cw - img.width) // 2, oy + ch - pad * scale - img.height))  # shared foot line
        d.text((ox + 4, oy + 2), str(i + 1), fill=0)
        d.rectangle((ox, oy, ox + cw - 1, oy + ch - 1), outline=200)
    sheet.save(path)


def grey_sheet(pack):
    """judge_sheet_grey.png: the same grid, numbering and upscale from the existing sNN_grey.png."""
    pack = Path(pack)
    names = sorted(p for p in pack.glob("s[0-9][0-9]_grey.png"))
    if not names:
        sys.exit("no sNN_grey.png in %s" % pack)
    judge_sheet([np.array(Image.open(p).convert("L")) for p in names], pack / "judge_sheet_grey.png")
    return pack / "judge_sheet_grey.png"


def score(answers_path, key_path):
    answers = json.load(open(answers_path))
    key = json.load(open(key_path))
    right = 0
    for row in key:
        said = answers.get(row["img"], "")
        ok = said == row["kind"]
        right += ok
        print("%-18s %s  named %r" % (row["kind"], "OK  " if ok else "MISS", said))
    bar = (10 * len(key) + 11) // 12
    print("named %d of %d (bar %d): %s" % (right, len(key), bar, "PASS" if right >= bar else "FAIL"))
    return 0 if right >= bar else 1


def selftest():
    paper = (214, 209, 197)
    sheet = Image.new("RGB", (1920, 1080), paper)
    d = ImageDraw.Draw(sheet)
    d.text((24, 80), "Front three-quarter", fill=(38, 39, 50))
    for i, kind in enumerate(COLUMNS[:3]):
        cx = 300 + i * 500
        for band, cap in ((BANDS["front"], 486), (BANDS["back"], 981)):
            foot = band[1] - 5
            d.ellipse((cx - 30, foot - 8, cx + 30, foot + 2), fill=(136, 132, 128))  # shadow
            d.rectangle((cx - 8, foot - 40 - 10 * i, cx + 8, foot - 4), fill=(20, 20, 24))  # dark ink
            d.rectangle((cx - 3, foot - 25, cx + 3, foot - 15), fill=(136, 132, 128))  # enclosed grey plate
            d.rectangle((cx + 12, foot - 30, cx + 14, foot - 10), fill=(200, 60, 40))  # detached part
            d.text((cx - 20, cap), kind, fill=(85, 86, 97))
    with tempfile.TemporaryDirectory() as t:
        p = Path(t)
        sheet.save(p / "sheet.png")
        make_pack(p / "sheet.png", p / "out", 7, "front", COLUMNS[:3], ["rivet"])
        key = json.load(open(p / "out" / "key.json"))
        assert {k["kind"] for k in key} == {"patrol_cop", "riot_cop"}, key
        for k in key:
            f = np.array(Image.open(p / "out" / (k["img"] + "_flat.png")))
            assert set(np.unique(f)) == {0, 255}, "flat not binary"
            h = {"patrol_cop": 47, "riot_cop": 57}[k["kind"]]  # body height; shadow must be cut
            assert f.shape[0] == h, (k, f.shape)
            assert (f[-22:-11, 5:12] == 0).all(), "enclosed grey plate must stay figure"
            assert len(components(f == 0)) == 2, "body + detached part only (no caption, no shadow)"
        with Image.open(p / "out" / "judge_sheet.png") as a, Image.open(grey_sheet(p / "out")) as b:
            same = a.size == b.size
        assert same, "grey sheet must share the flat sheet's grid"
        good = {k["img"]: k["kind"] for k in key}
        json.dump(good, open(p / "a.json", "w"))
        assert score(p / "a.json", p / "out" / "key.json") == 0
        json.dump({k["img"]: "swat" for k in key}, open(p / "b.json", "w"))
        assert score(p / "b.json", p / "out" / "key.json") == 1
    selftest_body()
    selftest_white_hat()
    print("selftest ok")
    return 0


def vest_sheet(paper, shadow):
    """One figure per band: dark trousers, a pale vest whose left edge and a grey cuff touch the paper
    (the contractor's case), and, on the photo exposure only, a cast shadow under the feet."""
    sheet = Image.new("RGB", (1920, 1080), paper)
    d = ImageDraw.Draw(sheet)
    for i in range(2):
        cx = 400 + i * 600
        for band in (BANDS["front"], BANDS["back"]):
            foot = band[1] - 5
            if shadow:
                d.ellipse((cx - 30, foot - 8, cx + 30, foot + 2), fill=(136, 132, 128))
            d.rectangle((cx - 8, foot - 30, cx + 8, foot - 2), fill=(30, 30, 36))  # trousers
            d.rectangle((cx - 12, foot - 60, cx + 8, foot - 31), fill=(196, 193, 186))  # pale vest, edge on paper
            d.rectangle((cx - 16, foot - 44, cx - 13, foot - 38), fill=(120, 117, 113))  # grey cuff, on paper
            d.rectangle((cx - 4, foot - 72, cx + 4, foot - 61), fill=(60, 40, 30))  # head
    return sheet


def selftest_body():
    """The white-vest case: the shadow cut eats a pale vest and a grey cuff touching the paper; the
    body exposure keeps the whole outline (25 x 71 px) and still drops the caption."""
    paper = (214, 209, 197)
    cols = ["rivet", "contractor"]
    with tempfile.TemporaryDirectory() as t:
        p = Path(t)
        vest_sheet(paper, True).save(p / "lineup.png")
        vest_sheet(paper, False).save(p / "lineup_body.png")
        assert default_cut(p / "lineup_body.png") == "body" and default_cut(p / "lineup.png") == "shadow"
        make_pack(p / "lineup.png", p / "old", 7, "front", cols, ["rivet"], [])
        make_pack(p / "lineup_body.png", p / "new", 7, "front", cols, ["rivet"])
        old = np.array(Image.open(p / "old" / "s01_flat.png")) == 0
        new = np.array(Image.open(p / "new" / "s01_flat.png")) == 0
        assert new.shape == (71, 25), new.shape  # head top to boot sole, cuff to vest edge
        assert new.sum() == 9 * 12 + 21 * 30 + 17 * 29 + 4 * 7, new.sum()  # head, vest, trousers, cuff
        assert len(components(new)) == 1, "one outline, no caption"
        assert old.sum() < new.sum() - 21 * 30 // 2, "the shadow cut must still show the old fault (vest eaten)"
        flat_heuristic = np.array(Image.open(p / "lineup_body.png").convert("RGB"))
        make_judge_packs(p / "lineup_body.png", p / "many", 7, 2, "front", cols, ["rivet"])
        assert sorted(f.name for f in (p / "many" / "blind" / "j02").iterdir()) == ["judge_sheet.png", "s01_flat.png"]
        assert (p / "many" / "j01" / "key.json").exists() and not (p / "many" / "blind" / "j01" / "key.json").exists()
        assert figure_mask(flat_heuristic[BANDS["front"][0]:BANDS["front"][1], 980:1030], np.array(paper), False).sum() == new.sum()


def selftest_white_hat():
    """n36 C4: a white hat dome 6 levels off the paper, ringed by its brim ink, is figure on the body
    cut (at 12 levels it was a hole) and the figure still crops as one part."""
    paper = (214, 209, 197)
    with tempfile.TemporaryDirectory() as t:
        p = Path(t)
        sheet = vest_sheet(paper, False)
        d = ImageDraw.Draw(sheet)
        foot = BANDS["front"][1] - 5
        for cx in (400, 1000):
            d.rectangle((cx - 10, foot - 84, cx + 10, foot - 73), fill=(20, 20, 24))  # brim ink ring
            d.rectangle((cx - 7, foot - 82, cx + 7, foot - 75), fill=(220, 215, 203))  # dome: 6 levels off paper
        sheet.save(p / "hat_body.png")
        make_pack(p / "hat_body.png", p / "out", 7, "front", ["rivet", "contractor"], ["rivet"])
        f = np.array(Image.open(p / "out" / "s01_flat.png")) == 0
        assert f.shape == (83, 27), f.shape  # brim top to boot sole, cuff to brim edge
        assert f[2:10, 9:24].all(), "the pale dome must be figure, not a hole"
        sub = np.array(sheet)[BANDS["front"][0]:BANDS["front"][1], 980:1030]
        assert figure_mask(sub, np.array(paper), False).sum() == f.sum() - 15 * 8, "the 12-level read keeps the hole"


def main(argv):
    a = dict(x.lstrip("-").split("=", 1) if "=" in x else (x.lstrip("-"), "1") for x in argv)
    if "selftest" in a:
        return selftest()
    if "grey-sheet" in a:
        print(grey_sheet(a["grey-sheet"]))
        return 0
    if "score" in a:
        return score(a["score"], a["key"])
    cols = a["columns"].split(",") if "columns" in a else COLUMNS
    rest = (a.get("facing", "front"), cols, a.get("skip", "rivet").split(","),
            a["shadowless"].split(",") if "shadowless" in a else SHADOWLESS, a.get("cut"))
    if "judges" in a:
        make_judge_packs(a["sheet"], a["out"], int(a.get("seed", 33)), int(a["judges"]), *rest)
        return 0
    make_pack(a["sheet"], a["out"], int(a.get("seed", 33)), *rest)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
