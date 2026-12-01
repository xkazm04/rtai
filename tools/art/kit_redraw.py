"""n35 kit redraw: pack shipped sheet cells onto a chroma-green plate for a Codex edit, then fit the
edited figures back into the same cells (same sheet size, same cell, same feet). Run: python -I.

  kit_redraw.py pack --sheet=<png>:<cols>:<rows>[:<row0>-<row1>][,...] --out=<dir> [--width=1774] [--height=887] [--pad=0.18]
  kit_redraw.py unpack --plan=<dir>/plan.json --art=<codex png> --dest=<dir> [--shift=10]
  kit_redraw.py specks --new=<png> --old=<shipped png> --out=<png>
  kit_redraw.py --selftest

pack: every non-empty cell is cut to its alpha box plus `pad` of its longer side (clamped to the cell),
the crops are shelf-packed at one common scale (the largest that fits the plate) and composited
on #00B140. plan.json records, per crop, the sheet, the cell, the crop box in the sheet and the
plate box.
unpack: the Codex image is resized to the plate, keyed (green distance, soft edge, spill pulled
into the ink), every plate box is scaled back to its crop and slid by at most `shift` px to the
position whose alpha best overlaps the shipped figure's body (the bottom 75 % of the crop: the head
is what the edit changes). The crop box of the shipped cell is cleared and the fitted figure laid in.
Writes <dest>/<sheet name>
(a full sheet, same size as the shipped one) and fit.json (per crop: shift, body IoU before
and after the slide). A crop whose body IoU stays under 0.55 keeps the shipped pixels (reported).
"""
import json
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image

GREEN = np.array([0, 177, 64], float)
IOU_FLOOR = 0.55


def cells(sheet, cols, rows):
    im = np.asarray(Image.open(sheet).convert('RGBA'))
    h, w = im.shape[:2]
    cw, ch = w // cols, h // rows
    for r in range(rows):
        for c in range(cols):
            yield c, r, (c * cw, r * ch, (c + 1) * cw, (r + 1) * ch), im


def crop_box(alpha, cell, pad):
    ys, xs = np.nonzero(alpha[cell[1]:cell[3], cell[0]:cell[2]] > 8)
    if len(xs) == 0:
        return None
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    p = int(round(pad * max(x1 - x0, y1 - y0)))
    x0, y0 = max(0, x0 - p) + cell[0], max(0, y0 - p) + cell[1]
    x1, y1 = min(cell[2] - cell[0], x1 + p) + cell[0], min(cell[3] - cell[1], y1 + p) + cell[1]
    return [int(x0), int(y0), int(x1), int(y1)]


def shelf(sizes, width, height, gap):
    """Positions for sizes (w, h) at scale s, rows left to right, or None if they overflow."""
    x = y = row_h = 0
    out = []
    for w, h in sizes:
        if x + w > width:
            x, y, row_h = 0, y + row_h + gap, 0
        if w > width or y + h > height:
            return None
        out.append((x, y))
        x, row_h = x + w + gap, max(row_h, h)
    return out


def pack(specs, out, width, height, pad):
    crops = []
    for spec in specs:
        parts = spec.split(':')
        if '-' in parts[-1]:
            r0, r1 = (int(v) for v in parts.pop().split('-'))
        else:
            r0, r1 = 0, 999
        path, cols, rows = ':'.join(parts[:-2]), parts[-2], parts[-1]
        for c, r, cell, im in cells(path, int(cols), int(rows)):
            box = crop_box(im[..., 3], cell, pad) if r0 <= r <= r1 else None
            if box:
                crops.append({'sheet': str(Path(path).resolve()), 'cols': int(cols), 'rows': int(rows),
                              'cell': [c, r], 'crop': box})
    lo, hi, best = 0.05, 4.0, None
    for _ in range(40):
        s = (lo + hi) / 2
        sizes = [(round((k['crop'][2] - k['crop'][0]) * s), round((k['crop'][3] - k['crop'][1]) * s)) for k in crops]
        spots = shelf(sizes, width, height, 6)
        if spots:
            lo, best = s, (s, sizes, spots)
        else:
            hi = s
    s, sizes, spots = best
    plate = Image.new('RGB', (width, height), tuple(int(v) for v in GREEN))
    cache = {}
    for k, (w, h), (x, y) in zip(crops, sizes, spots):
        im = cache.setdefault(k['sheet'], Image.open(k['sheet']).convert('RGBA'))
        piece = im.crop(k['crop']).resize((w, h), Image.Resampling.LANCZOS)
        plate.paste(piece, (x, y), piece)
        k['place'] = [x, y, x + w, y + h]
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    plate.save(out / 'plate.png')
    (out / 'plan.json').write_text(json.dumps({'size': [width, height], 'scale': s, 'crops': crops}, indent=1))
    print('packed %d figures from %d sheet(s) at scale %.3f into %s' % (len(crops), len(specs), s, out / 'plate.png'))


def key(rgb):
    """Soft alpha from the distance to the green, spill pulled into the ink."""
    f = rgb.astype(float)
    dist = np.linalg.norm(f - GREEN, axis=2) / np.linalg.norm([255, 255, 255])
    alpha = np.clip((dist - 0.14) / 0.14, 0, 1)
    r, g, b = f[..., 0], f[..., 1], f[..., 2]
    alpha[(g > r + 40) & (g > b + 40)] = 0
    spill = (g > np.maximum(r, b) + 4) & (alpha > 0)
    f[..., 1] = np.where(spill, np.maximum(r, b), g)
    return np.dstack((np.clip(f, 0, 255), alpha * 255)).astype(np.uint8)


def iou(a, b):
    u = (a | b).sum()
    return float((a & b).sum() / u) if u else 0.0


def fit(old, new, shift):
    """Slide new (same size as old) by up to shift px to the best body overlap; drop far specks."""
    h = old.shape[0]
    body = slice(h // 4, h)
    oa, na = old[..., 3] > 128, new[..., 3] > 128
    before = iou(oa[body], na[body])
    best = (before, 0, 0)
    for dy in range(-shift, shift + 1):
        for dx in range(-shift, shift + 1):
            moved = np.roll(np.roll(na, dy, 0), dx, 1)
            v = iou(oa[body], moved[body])
            if v > best[0]:
                best = (v, dx, dy)
    v, dx, dy = best
    out = np.zeros_like(new)
    ys, xs = slice(max(0, dy), h + min(0, dy)), slice(max(0, dx), new.shape[1] + min(0, dx))
    yd, xd = slice(max(0, -dy), h - max(0, dy)), slice(max(0, -dx), new.shape[1] - max(0, dx))
    out[ys, xs] = new[yd, xd]
    return out, {'shift': [dx, dy], 'iou_before': round(before, 3), 'iou': round(v, 3)}


def unpack(plan_path, art, dest, shift):
    plan = json.loads(Path(plan_path).read_text())
    W, H = plan['size']
    keyed = key(np.asarray(Image.open(art).convert('RGB').resize((W, H), Image.Resampling.LANCZOS)))
    dest = Path(dest)
    dest.mkdir(parents=True, exist_ok=True)
    sheets, report = {}, []
    for k in plan['crops']:
        sheet = sheets.setdefault(k['sheet'], np.asarray(Image.open(k['sheet']).convert('RGBA')).copy())
        x0, y0, x1, y1 = k['crop']
        px0, py0, px1, py1 = k['place']
        piece = Image.fromarray(keyed[py0:py1, px0:px1]).resize((x1 - x0, y1 - y0), Image.Resampling.LANCZOS)
        new, info = fit(sheet[y0:y1, x0:x1], np.asarray(piece), shift)
        info.update(sheet=Path(k['sheet']).name, cell=k['cell'])
        if info['iou'] >= IOU_FLOOR:
            sheet[y0:y1, x0:x1] = new
        else:
            info['kept_shipped'] = True
        report.append(info)
    names = [Path(path).name for path in sheets]
    for path, arr in sheets.items():
        # Two pitches' sheets of one name go to <dest>/<pitch dir>/<name>.
        out = dest / Path(path).parent.name if names.count(Path(path).name) > 1 else dest
        out.mkdir(parents=True, exist_ok=True)
        Image.fromarray(arr).save(out / Path(path).name)
    (dest / 'fit.json').write_text(json.dumps(report, indent=1))
    low = [r for r in report if r.get('kept_shipped')]
    print('fitted %d figures into %d sheet(s); min body IoU %.3f; kept shipped: %s' % (
        len(report), len(sheets), min(r['iou'] for r in report), [(r['sheet'], r['cell']) for r in low]))


def specks(new, old, out, area=25, reach=7):
    """Drop specks the edit added: components under `area` px that touch no shipped pixel within `reach`."""
    import cv2
    a = np.asarray(Image.open(new).convert('RGBA')).copy()
    near = cv2.dilate((np.asarray(Image.open(old).convert('RGBA'))[..., 3] > 16).astype(np.uint8),
                      np.ones((2 * reach + 1, 2 * reach + 1), np.uint8)) > 0
    n, lab, st, _ = cv2.connectedComponentsWithStats((a[..., 3] > 16).astype(np.uint8), connectivity=8)
    gone = 0
    for i in range(1, n):
        x, y, w, h, size = st[i]
        if size >= area:
            continue
        box = lab[y:y + h, x:x + w] == i
        if not near[y:y + h, x:x + w][box].any():
            a[y:y + h, x:x + w, 3][box] = 0
            gone += 1
    Image.fromarray(a).save(out)
    return gone


def selftest():
    with tempfile.TemporaryDirectory() as t:
        t = Path(t)
        sheet = np.zeros((100, 300, 4), np.uint8)
        for c in range(3):
            sheet[30:90, c * 100 + 40:c * 100 + 60] = (30, 40, 90, 255)
        Image.fromarray(sheet).save(t / 's.png')
        pack(['%s:3:1' % (t / 's.png')], t / 'p', 400, 200, 0.18)
        plan = json.loads((t / 'p' / 'plan.json').read_text())
        assert len(plan['crops']) == 3, plan
        plate = np.asarray(Image.open(t / 'p' / 'plate.png').convert('RGB')).copy()
        # a "Codex" edit: a 4 px helmet on each figure, the body shifted 2 px right
        for k in plan['crops']:
            x0, y0, x1, y1 = k['place']
            fig = plate[y0:y1, x0:x1].copy()
            plate[y0:y1, x0:x1] = GREEN
            plate[y0:y1, x0 + 2:x1] = fig[:, :-2]
            plate[y0:y0 + 6, x0 + 2:x1 - 2] = (10, 10, 10)
        Image.fromarray(plate).save(t / 'art.png')
        unpack(t / 'p' / 'plan.json', t / 'art.png', t / 'd', 6)
        got = np.asarray(Image.open(t / 'd' / 's.png'))
        rep = json.loads((t / 'd' / 'fit.json').read_text())
        assert all(r['iou'] > 0.8 and not r.get('kept_shipped') for r in rep), rep
        assert got.shape == sheet.shape
        assert (got[60, 50, :3].astype(int) - (30, 40, 90)).__abs__().max() < 30, got[60, 50]
    print('selftest ok')
    return 0


def main(argv):
    if '--selftest' in argv:
        return selftest()
    a = dict(x.lstrip('-').split('=', 1) for x in argv[1:] if '=' in x)
    if argv and argv[0] == 'pack':
        pack(a['sheet'].split(','), a['out'], int(a.get('width', 1774)), int(a.get('height', 887)),
             float(a.get('pad', 0.18)))
        return 0
    if argv and argv[0] == 'unpack':
        unpack(a['plan'], a['art'], a['dest'], int(a.get('shift', 10)))
        return 0
    if argv and argv[0] == 'specks':
        print('dropped %d specks -> %s' % (specks(a['new'], a['old'], a['out']), a['out']))
        return 0
    print(__doc__)
    return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
