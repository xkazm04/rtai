"""n45 torque-walk: cuts Torque's three drawn wind-ups (jab, rivet punch, lunge) and his closed guard, five facings each,
out of two generated images into cells like torque_acts.png's, and writes their limb marks for the weight of --weight-n43.
The guide the image was asked to follow holds attack cells at K times their size, so every figure goes back to the
place in its cell that the guide took it from: the boots stay where the attack sheet has them. No pixel is drawn here.
  python tools/art/torque_tells.py <tells.png> <guard.png> [--check=<overlay.png>]
"""
import json
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ART = 'project/features/bosses/torque/art/p70/'
SHEET, TABLE = 'torque_tells.png', 'project/data/tables/pose_marks.json'
CW, HOME, CH = 380, 256, 352  # the attack sheet's cell, and the acts' headroom over it
K, W, H = 1.05, 1536, 1024
ROWS = [(1, 0, 3), (1, 1, 3), (1, 2, 0), (2, 1, 3)]  # argument, guide row, the attack sheet's row laid out there
GREEN = np.array([0.0, 177.0, 64.0])
# head, pack, striking and other shoulder, striking and other muzzle, hips, both boots: px of the generated image.
MARKS = [[
    [155, 165, 150, 125, 100, 160, 202, 180, 101, 92, 237, 262, 147, 228, 92, 287, 204, 287],
    [490, 170, 457, 128, 395, 165, 508, 180, 409, 102, 532, 262, 455, 232, 418, 287, 508, 282],
    [805, 140, 765, 115, 728, 165, 790, 185, 736, 92, 812, 245, 765, 212, 713, 284, 785, 259],
    [1068, 130, 1047, 155, 1085, 170, 1010, 175, 1086, 93, 1000, 243, 1050, 217, 1022, 253, 1068, 285],
    [1397, 120, 1388, 165, 1440, 160, 1342, 165, 1437, 90, 1306, 250, 1390, 222, 1336, 285, 1448, 285]], [
    [153, 510, 150, 475, 100, 505, 198, 515, 50, 537, 55, 500, 147, 570, 70, 622, 223, 622],
    [492, 510, 458, 470, 420, 505, 510, 500, 350, 550, 350, 521, 452, 572, 392, 624, 510, 615],
    [806, 480, 755, 470, 720, 520, 785, 520, 646, 547, 643, 518, 750, 560, 695, 622, 785, 596],
    [1100, 468, 1047, 500, 1080, 530, 1020, 520, 978, 562, 963, 538, 1040, 562, 1020, 590, 1090, 625],
    [1397, 468, 1387, 515, 1437, 512, 1345, 512, 1330, 585, 1300, 573, 1390, 570, 1330, 627, 1462, 627]], [
    [175, 850, 175, 805, 125, 835, 215, 865, 35, 796, 221, 965, 150, 890, 78, 940, 190, 920],
    [522, 860, 487, 815, 440, 845, 530, 870, 338, 803, 529, 962, 440, 905, 366, 948, 478, 937],
    [855, 845, 808, 810, 780, 845, 830, 865, 643, 812, 829, 952, 755, 890, 662, 954, 778, 930],
    [1157, 825, 1105, 835, 1070, 835, 1140, 875, 963, 804, 1146, 940, 1065, 890, 1000, 964, 1090, 930],
    [1377, 805, 1370, 845, 1412, 835, 1345, 835, 1436, 935, 1293, 898, 1365, 885, 1318, 967, 1385, 932]], [
    [153, 505, 150, 468, 105, 510, 198, 510, 178, 585, 125, 583, 147, 590, 93, 628, 205, 628],
    [490, 505, 457, 475, 425, 515, 508, 510, 500, 580, 455, 583, 450, 590, 418, 628, 508, 622],
    [803, 490, 745, 475, 755, 520, 800, 520, 800, 578, 772, 577, 750, 570, 714, 626, 785, 600],
    [1103, 470, 1048, 505, 1092, 525, 1030, 520, 1108, 548, 1095, 555, 1052, 565, 1022, 594, 1068, 630],
    [1390, 465, 1390, 515, 1435, 510, 1342, 510, 1430, 548, 1350, 548, 1390, 565, 1336, 628, 1449, 630]]]


def key(rgb):
    a = rgb.astype(float)
    d = a[:, :, 1] - np.maximum(a[:, :, 0], a[:, :, 2])
    alpha = np.clip((100.0 - d) / 75.0, 0, 1)
    fg = np.clip((a - (1 - alpha)[:, :, None] * GREEN) / np.maximum(alpha, 1e-3)[:, :, None], 0, 255)
    top = np.maximum(fg[:, :, 0], fg[:, :, 2])
    fg[:, :, 1] = np.where(alpha < 0.999, np.minimum(fg[:, :, 1], top + 8), fg[:, :, 1])
    lab, n = ndimage.label(alpha > 0.3)
    small = np.isin(lab, 1 + np.where(ndimage.sum(lab > 0, lab, range(1, n + 1)) < 60)[0])
    alpha[small | (lab == 0) & (alpha < 0.05)] = 0
    return Image.fromarray(np.dstack([fg, alpha * 255]).round().astype(np.uint8), 'RGBA')


def main():
    drawn = {i: key(np.asarray(Image.open(sys.argv[i]).convert('RGB').resize((W, H)))) for i in (1, 2)}
    attack = Image.open(ART + 'robot_thug_attack.png').convert('RGBA')
    sheet = Image.new('RGBA', (CW * 5, CH * len(ROWS)))
    cells = []
    for line, (image, r, row) in enumerate(ROWS):
        src = drawn[image]
        for c in range(5):
            home = attack.crop((c * CW, row * HOME, (c + 1) * CW, (row + 1) * HOME)).getchannel('A').getbbox()
            w, h = int((home[2] - home[0]) * K), int((home[3] - home[1]) * K)
            gx = max(4, min(W - w - 4, int((c + .5) * W / 5) - w // 2))
            gy = int((r + 1) * H / 3) - 40 - h
            box = (c * W // 5, r * H // 3, (c + 1) * W // 5, (r + 1) * H // 3)
            fig = src.crop(box)
            fig = fig.resize((round(fig.width / K), round(fig.height / K)), Image.LANCZOS)
            dx, dy = (box[0] - gx) / K + home[0], (box[1] - gy) / K + home[1] + CH - HOME
            cell = Image.new('RGBA', (CW, CH))
            cell.paste(fig, (round(dx), round(dy)))
            ink = cell.getchannel('A').point(lambda v: 255 * (v > 100)).getbbox()
            if ink[0] < 2 or ink[1] < 2 or ink[2] > CW - 2 or ink[3] > CH - 2:
                print(f'row {line} facing {c}: ink {ink} touches the cell')
            sheet.paste(cell, (c * CW, line * CH))
            at = np.array(MARKS[line][c], float).reshape(9, 2)
            at = (at - [gx, gy]) / K + [home[0], home[1] + CH - HOME]
            cells.append([*ink, *at.round().astype(int).ravel().tolist()])
    sheet.save(ART + SHEET, optimize=True)
    table = json.load(open(TABLE, encoding='utf8'))
    marks = dict(table['sheets']['res://features/bosses/torque/art/p70/torque_acts.png'])
    marks.update(lines=len(ROWS), cells=[' '.join(map(str, c)) for c in cells])
    table['sheets']['res://features/bosses/torque/art/p70/' + SHEET] = marks
    table['sheets'] = dict(sorted(table['sheets'].items()))
    with open(TABLE, 'w', encoding='utf8', newline='\n') as f:
        f.write(json.dumps(table, indent=2, ensure_ascii=False) + '\n')
    for a in sys.argv[2:]:
        if a.startswith('--check='):
            check(sheet, attack, cells, a[8:])


def check(sheet, attack, cells, path):
    out = Image.new('RGBA', (CW * 5, CH * (len(ROWS) + 1)), (120, 112, 118, 255))
    out.alpha_composite(attack.crop((0, 0, CW * 5, HOME)), (0, CH - HOME))
    out.alpha_composite(sheet, (0, CH))
    pen = ImageDraw.Draw(out)
    for i, c in enumerate(cells):
        x, y = i % 5 * CW, (i // 5 + 1) * CH
        for m in range(9):
            px, py = x + c[4 + 2 * m], y + c[5 + 2 * m]
            pen.ellipse((px - 5, py - 5, px + 5, py + 5), fill=(255, 0, 255, 255))
            pen.text((px + 6, py - 6), str(m), fill=(255, 255, 255, 255))
    for r in range(1, len(ROWS) + 2):
        pen.line((0, r * CH - 28, CW * 5, r * CH - 28), fill=(0, 200, 255, 255))
    out.convert('RGB').save(path)


main()
