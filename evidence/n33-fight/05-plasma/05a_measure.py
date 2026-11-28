"""n33 fight 05a: plasma sword drawn arc vs hit arc. Read-only; no Godot. Run: python 05a_measure.py"""
import math, json, colorsys
import numpy as np
from PIL import Image
ROOT = "C:/Users/kazda/kiro/gtai-wt/n23-street/"
OUT = ROOT + "evidence/n33-fight/05-plasma/"
ART = ROOT + "project/features/characters/art/view/p70/"
GROUND_K = math.sin(math.radians(70))  # ViewMode.ground_k at pitch 70

# ---- A. baked cells (flag OFF; also the plasma_held figure never uses them) ----
def painted(path, cell_idx, cells, face_deg):
    im = np.array(Image.open(path).convert("RGBA")).astype(float)
    h, w, _ = im.shape
    cw = w // cells
    c = im[:, cell_idx * cw:(cell_idx + 1) * cw]
    px, py = cw / 2.0, h - 2.0          # pivot: cell centre x, feet line (RivetStrike.FOOT/PAD_PX ~2 px)
    r, g, b, a = c[..., 0], c[..., 1], c[..., 2], c[..., 3]
    # cream swoosh: opaque, bright, blue channel high (the amber blade has b low, the figure is brown)
    cream = (a > 200) & (r > 200) & (g > 180) & (b > 130)
    amber = (a > 200) & (r > 220) & (g > 120) & (g < 215) & (b < 90)
    # drop cream that sits on the figure/blade body (its highlights): a swoosh pixel has little opaque body around it
    body = ((a > 200) & ~cream).astype(float)
    k = 4
    pad = np.pad(body, k)
    cnt = sum(pad[dy:dy + body.shape[0], dx:dx + body.shape[1]] for dy in range(2 * k + 1) for dx in range(2 * k + 1))
    cream = cream & (cnt < 14)
    ys, xs = np.nonzero(cream)
    ang = np.degrees(np.arctan2(ys - py, xs - px))      # screen angle, y down; 0 = right, 90 = toward camera
    rel = (ang - face_deg + 180) % 360 - 180            # off the aim
    if len(rel) == 0:
        return None
    # robust extent: 2nd..98th percentile of the cream pixel angles (drops lone specks)
    lo, hi = np.percentile(rel, [2, 98])
    amber = amber & (cnt < 14)
    ays, axs = np.nonzero(amber)
    a_rel = (np.degrees(np.arctan2(ays - py, axs - px)) - face_deg + 180) % 360 - 180
    return {"cream_px": int(len(rel)), "amber_px": int(len(a_rel)), "lo": float(lo), "hi": float(hi),
            "span": float(hi - lo), "amber_share_of_arc_px": float(len(a_rel) / max(1, len(a_rel) + len(rel)))}

cells = {
    "eq cell5 FIRE_SIDE (facing 0 right; mirrored for 5? no: oct 0,4)": (ART + "rivet_eq_plasma_sword.png", 5, 8, 0.0),
    "eq cell6 FIRE_CAM (facing 2 down)": (ART + "rivet_eq_plasma_sword.png", 6, 8, 90.0),
    "left_strike (facing 4 left)": (ART + "rivet_eq_plasma_sword_left_strike.png", 0, 1, 180.0),
}
res_a = {k: painted(*v) for k, v in cells.items()}

# ---- B. hit sector vs the code-drawn fan, per octant (flag ON) ----
PPM = 64.0
CLAW_AT = [(39.5,-19.5),(10,-10),(-21.2,-0.4),(-10,-10),(-39.5,-19.5),(-42.5,-49.6),(0,-55),(42.5,-49.6)]
CLAW_FOLLOW = [(31.2,-7),(12,-6),(-7.5,-5.7),(-12,-6),(-31.2,-7),(-61,-12),(0,-20),(61,-12)]
HIT_HALF = 101.0 + 0.0     # sweep_arc_wide_deg clamp, plus the body pad (asin(r/d)) added in the hit test
REACH = 2.2                # m, sweep_reach_m; + body radius (0.35 assumed)
BODY_R = 0.35
FAN_IN = (0.35, 0.7); FAN_OUT = 1.0
def cover(octant, blade_m, ppm=PPM, n=60000, sweep=101.0, cap=210.0):
    rng = np.random.default_rng(5)
    face = math.radians(45.0 * octant)
    # the hit sector, ground plane -> screen (y squashed by ground_k); sample points in it
    rr = np.sqrt(rng.uniform(0.0, 1.0, n)) * (REACH + BODY_R)
    aa = rng.uniform(-HIT_HALF, HIT_HALF, n)
    ha = np.radians(aa) + face
    # (a) same-plane model: both in screen angle space about the claw / rig pivots
    pts = np.stack([rr * np.cos(ha), rr * np.sin(ha)], 1)         # metres, screen axes, ground-plane angle
    # the drawn fan: grip at claw offset (px -> m), blade angle face + t, t in [-sweep, +sweep] (cut + overshoot)
    gx, gy = CLAW_AT[octant]; g = np.array([gx, gy]) / ppm
    g_gnd = np.array([g[0], g[1]]) # screen metres (claw is at height: y includes the lift)
    d = pts * np.array([1.0, GROUND_K]) - g_gnd                    # hit-sector point as seen from the grip, screen
    ang = np.degrees(np.arctan2(d[:, 1], d[:, 0])) - 45.0 * octant
    ang = (ang + 180) % 360 - 180
    dist = np.hypot(d[:, 0], d[:, 1])
    span = min(2 * sweep, cap)
    inside_ang = np.abs(ang) <= span / 2
    # smear inner edge varies 0.35 (new) .. 0.7 (old); use the loose 0.35 and tight 0.7
    loose = inside_ang & (dist >= FAN_IN[0] * blade_m) & (dist <= FAN_OUT * blade_m)
    tight = inside_ang & (dist >= FAN_IN[1] * blade_m) & (dist <= FAN_OUT * blade_m)
    return float(loose.mean() * 100), float(tight.mean() * 100)

def ext_from_rig(octant, blade_m, sweep=101.0):
    """angular extent (deg off the aim) of the fan's outer arc as seen from the rig ground point."""
    gx, gy = CLAW_AT[octant]; g = np.array([gx, gy]) / PPM
    face = math.radians(45.0 * octant)
    outs = []
    for t in np.linspace(-sweep, sweep, 81):
        a = face + math.radians(t)
        tip = g + blade_m * np.array([math.cos(a), math.sin(a)])
        # the rig ground point is the origin; tip screen y -> ground by /ground_k for the sim's frame
        v = np.array([tip[0], tip[1] / GROUND_K])
        d = (math.degrees(math.atan2(v[1], v[0])) - 45.0 * octant + 180) % 360 - 180
        outs.append(d)
    return min(outs), max(outs), float(np.hypot(*(g)))

rows = []
for o in range(8):
    for blade in (1.1, 1.44):
        lo, hi, claw_m = ext_from_rig(o, blade)
        lf, tt = cover(o, blade)
        rows.append({"octant": o, "blade_m": blade, "claw_off_m": round(claw_m, 2),
                     "fan_extent_from_rig_deg": [round(lo, 1), round(hi, 1)],
                     "hit_cover_loose_pct": round(lf, 1), "hit_cover_tight_pct": round(tt, 1)})
json.dump({"baked": res_a, "code_fan": rows}, open(OUT + "05a_measure.json", "w"), indent=1)
print(json.dumps(res_a, indent=1))
for r in rows: print(r)
