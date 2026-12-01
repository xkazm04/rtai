"""n35 armedrun: the muzzle point of every frame of Rivet's armed walk and run grids.

usage: python -I tools/art/rivet_grid_muzzle.py [--check] [--sheet=<contact.png>] [--only=<weapon>]

Reads the packed grids (project/features/characters/art/view/<art>/rivet_{walk,run8}_eq_<weapon>.png,
8 rows x 4 or 8 frames) and writes project/data/tables/rivet_grid_muzzle.json
(gtai.rivet-grid-muzzle/1): per art key and grid, frame index (row * cols + col) -> [x, y] in the
grid cell's own texels (the grids are drawn at RivetWalk.RES: no 110-space scaling).

How a row is measured (the drawn gun of one facing keeps its shape over the cycle, the arm bobs):
- SEED: frame 0's tip. Either pinned by eye (SEEDS, read on a x4 zoom) or the opaque px farthest
  along the row's drawn barrel direction (DIRS) inside the arm band (BAND of the figure height),
  on that direction's half of the figure (the claw and the legs stay on the other side or below).
- TRACK: every other frame of the row takes the seed's patch (PATCH px each way, RGBA) to its best
  match within SEARCH px (sum of squared differences), so the tip rides the bob and the arm swing.
A row with no entry in DIRS or SEEDS ("-": the drawn back hides the gun) gets no points: a shot in
that facing keeps the run and its round leaves the caller's fallback spot. Bare movement sheets
use the separate held sprite's muzzle. --check exits 1 when the table on disk
differs from a fresh measure. --sheet draws every frame with its point (a red cross). Deterministic.
"""

import json
import sys

import numpy as np
from PIL import Image, ImageDraw

DIR = "project/features/characters/art/view"
OUT = "project/data/tables/rivet_grid_muzzle.json"
SCHEMA = "gtai.rivet-grid-muzzle/1"
ROWS = 8
KINDS = {"run8": ("rivet_run8_eq_", 8), "walk": ("rivet_walk_eq_", 4)}
BAND = (0.28, 0.78)
PATCH = 12
SEARCH = 26
VEC = {
    "R": (1, 0), "L": (-1, 0), "U": (0, -1), "D": (0, 1),
    "UR": (1, -1), "UL": (-1, -1), "DR": (1, 1), "DL": (-1, 1),
}
## Drawn barrel direction of each grid row's frame 0, read by eye on the packed sheets (row = the
## RivetFrames.BASE_OCT cell: 0 toward the camera, 1 3/4 toward right, 2 right, 3 3/4 away right,
## 4 away, 5 3/4 toward left, 6 left, 7 3/4 away left). Keyed "<art>/<kind>/<weapon>".
DIRS = {
    "p70/run8/pistol": "L,L,R,R,R,L,L,L",
    "p70/walk/pistol": "L,L,L,R,R,L,L,L",
    "p70/run8/assault_rifle": "R,R,R,R,R,L,L,L",
    "p70/walk/assault_rifle": "R,R,R,R,R,L,L,L",
    "p70/run8/plasma_rifle": "R,R,R,R,L,L,L,L",
    "p70/walk/plasma_rifle": "R,R,R,R,-,L,L,L",
    "p70/run8/machine_pistol": "L,L,R,R,R,L,L,L",
    "p70/walk/machine_pistol": "L,L,R,R,R,L,L,L",
    "p70/run8/hand_cannon": "L,L,R,R,R,L,L,L",
    "p70/walk/hand_cannon": "L,L,R,R,R,L,L,L",
    "p70/run8/gloria": "L,L,R,R,R,L,L,L",
    "p70/walk/gloria": "L,L,L,R,R,L,L,L",
    "p70/run8/ray_gun": "L,R,R,R,L,L,L,L",
    "p70/walk/ray_gun": "L,L,R,R,R,L,L,L",
    "p70/run8/homing_shard": "R,R,R,R,L,L,L,L",
    "p70/walk/homing_shard": "R,R,R,R,-,L,L,L",
    "p70/run8/electro_gun": "R,R,R,R,R,L,L,L",
    "p70/walk/electro_gun": "R,R,R,R,R,L,L,L",
    "p70/run8/gatling": "R,R,R,R,-,L,L,L",
    "p70/walk/gatling": "R,R,R,R,-,L,L,L",
    "p70/run8/rocket_launcher": "R,R,R,R,-,L,L,L",
    "p70/walk/rocket_launcher": "R,R,R,R,R,L,L,L",
    "p70/run8/mini_nuke": "R,R,R,R,L,L,L,L",
    "p70/walk/mini_nuke": "R,R,R,R,-,L,L,L",
    "p70/run8/flamethrower": "R,R,R,R,R,L,L,L",
    "p70/walk/flamethrower": "R,R,R,R,R,L,L,L",
    "p55/run8/pistol": "L,L,R,R,R,L,L,L",
    "p55/walk/pistol": "L,L,R,R,R,L,L,L",
    "p55/run8/plasma_rifle": "R,R,R,R,R,L,L,L",
    "p55/walk/plasma_rifle": "R,R,R,R,R,L,L,L",
    "p55/run8/gatling": "R,R,R,R,L,L,L,L",
    "p55/walk/gatling": "R,R,R,R,L,L,L,L",
    "p55/run8/flamethrower": "R,R,R,R,-,L,L,L",
    "p55/walk/flamethrower": "R,R,R,R,-,L,L,L",
}
## Frame-0 tips pinned by eye where the farthest-px rule lands on a claw, a hose or a boot:
## "<art>/<kind>/<weapon>/<row>" -> [x, y] cell texels.
SEEDS = {
    "p70/run8/ray_gun/1": [96, 142],  # the bell held low, pointing down past the boot
    "p55/run8/pistol/1": [36, 106],  # the striding boot reaches further left than the gun
    "p70/run8/mini_nuke/0": [151, 120],  # the forward cap, below the claw's outer edge
    "p70/walk/mini_nuke/0": [138, 134],
}
# The barrel is the outside edge throughout these rows. On alternate footfalls the gun bobs
# outside SEARCH or turns in the hands. Following the frame-zero patch can land on a boot or ear.
EDGE_ROWS = {
    ("p70/run8/mini_nuke", 0), ("p70/run8/mini_nuke", 4),
    ("p55/run8/pistol", 4), ("p55/run8/plasma_rifle", 4), ("p55/run8/gatling", 4),
}


def cells(im, cols):
    h, w = im.shape[0] // ROWS, im.shape[1] // cols
    return w, h


def seed_point(cell, d):
    a = cell[:, :, 3] > 128
    ys = np.nonzero(a.any(axis=1))[0]
    top, bot = ys.min(), ys.max()
    y0, y1 = int(top + (bot - top) * BAND[0]), int(top + (bot - top) * BAND[1])
    xs = np.nonzero(a.any(axis=0))[0]
    mid = (xs.min() + xs.max()) / 2.0
    vy, vx = np.nonzero(a[y0:y1])
    vy = vy + y0
    v = np.array(VEC[d], dtype=float)
    if v[0] > 0:
        keep = vx >= mid
    elif v[0] < 0:
        keep = vx <= mid
    else:
        keep = np.ones_like(vx, dtype=bool)
    vx, vy = vx[keep], vy[keep]
    score = vx * v[0] + vy * v[1]
    top_k = score >= score.max() - 1.5
    return [int(round(vx[top_k].mean())), int(round(vy[top_k].mean()))]


def track(ref, seed, cell):
    """The seed's patch in `ref` found again in `cell` (best SSD within SEARCH px)."""
    x, y = seed
    h, w = ref.shape[:2]
    pad = PATCH + SEARCH
    r = np.pad(ref.astype(float), ((pad, pad), (pad, pad), (0, 0)))
    c = np.pad(cell.astype(float), ((pad, pad), (pad, pad), (0, 0)))
    tpl = r[y + pad - PATCH : y + pad + PATCH + 1, x + pad - PATCH : x + pad + PATCH + 1]
    best, at = None, (x, y)
    for dy in range(-SEARCH, SEARCH + 1):
        for dx in range(-SEARCH, SEARCH + 1):
            cy, cx = y + pad + dy, x + pad + dx
            win = c[cy - PATCH : cy + PATCH + 1, cx - PATCH : cx + PATCH + 1]
            ssd = float(((win - tpl) ** 2).sum()) + 40.0 * (dx * dx + dy * dy)
            if best is None or ssd < best:
                best, at = ssd, (x + dx, y + dy)
    return [int(min(max(at[0], 0), w - 1)), int(min(max(at[1], 0), h - 1))]


def measure_grid(art, kind, weapon):
    pre, cols = KINDS[kind]
    path = f"{DIR}/{art}/{pre}{weapon}.png"
    try:
        im = np.asarray(Image.open(path).convert("RGBA"))
    except FileNotFoundError:
        return None
    w, h = cells(im, cols)
    key = f"{art}/{kind}/{weapon}"
    dirs = DIRS.get(key, "").split(",")
    frames = {}
    for row in range(ROWS):
        ref = im[row * h : (row + 1) * h, 0:w]
        seed = SEEDS.get(f"{key}/{row}")
        if seed is None:
            d = dirs[row] if len(dirs) == ROWS else ""
            if d in ("", "-"):
                continue
            seed = seed_point(ref, d)
        for col in range(cols):
            cell = im[row * h : (row + 1) * h, col * w : (col + 1) * w]
            if col == 0:
                p = seed
            elif (key, row) in EDGE_ROWS:
                p = seed_point(cell, dirs[row])
            else:
                p = track(ref, seed, cell)
            frames[str(row * cols + col)] = p
    return {"cols": cols, "frames": frames} if frames else None


def measure(only=""):
    table = {}
    for key in sorted(DIRS.keys() | {k.rsplit("/", 1)[0] for k in SEEDS}):
        art, kind, weapon = key.split("/")
        if only and weapon != only:
            continue
        g = measure_grid(art, kind, weapon)
        if g is not None:
            table.setdefault(art, {})[KINDS[kind][0] + weapon] = g
    return table


def sheet(table, out):
    tiles = []
    for art in sorted(table):
        for name, g in sorted(table[art].items()):
            im = Image.open(f"{DIR}/{art}/{name}.png").convert("RGBA")
            cols = g["cols"]
            w, h = im.width // cols, im.height // ROWS
            for f, (x, y) in sorted(g["frames"].items(), key=lambda kv: int(kv[0])):
                i = int(f)
                r, c = divmod(i, cols)
                t = Image.new("RGBA", (w, h), (120, 120, 120, 255))
                t.alpha_composite(im.crop((c * w, r * h, (c + 1) * w, (r + 1) * h)))
                d = ImageDraw.Draw(t)
                d.line((x - 7, y, x + 7, y), fill=(255, 0, 0, 255), width=1)
                d.line((x, y - 7, x, y + 7), fill=(255, 0, 0, 255), width=1)
                d.text((2, 2), f"{name[6:]} r{r} c{c}", fill=(255, 255, 0, 255))
                tiles.append(t)
    per = 8
    tw = max(t.width for t in tiles)
    th = max(t.height for t in tiles)
    g = Image.new("RGB", (per * tw, ((len(tiles) + per - 1) // per) * th), (60, 60, 60))
    for i, t in enumerate(tiles):
        g.paste(t.convert("RGB"), ((i % per) * tw, (i // per) * th))
    g.save(out)


def js_order(v):
    """Keys as the repo's canonical JSON writes them (JS: integer keys first, numeric order)."""
    if not isinstance(v, dict):
        return v
    ints = sorted((k for k in v if k.isdigit()), key=int)
    rest = sorted(k for k in v if not k.isdigit())
    return {k: js_order(v[k]) for k in ints + rest}


def main(argv):
    only = next((a[7:] for a in argv if a.startswith("--only=")), "")
    table = measure(only)
    for a in argv:
        if a.startswith("--sheet="):
            sheet(table, a.split("=", 1)[1])
    if only:
        return 0
    doc = (
        "The drawn muzzle of each frame of Rivet's armed walk/run grids, measured by "
        "tools/art/rivet_grid_muzzle.py (grid cell texels from the cell's top-left; frame = row * "
        "cols + col). RivetMuzzle publishes it as HeldMuzzle while a shot keeps the run "
        "(--armed-run). A hidden muzzle has no point. On a bare stride the held gun supplies its own muzzle."
    )
    text = json.dumps(js_order({"doc": doc, "grids": table, "schema": SCHEMA}), indent=2) + "\n"
    if "--check" in argv:
        same = open(OUT, encoding="utf-8").read() == text
        print("rivet_grid_muzzle: " + ("up to date" if same else "STALE"))
        return 0 if same else 1
    with open(OUT, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    n = sum(len(g["frames"]) for t in table.values() for g in t.values())
    print(f"rivet_grid_muzzle: {n} points in {OUT}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
