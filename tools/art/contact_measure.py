"""Measure complete supports from the contact_course or n42_street actor traces.

Usage: python tools/art/contact_measure.py TRACE.jsonl [TRACE.jsonl ...] --out PREFIX
Output tables retain the frame ids of the maxima. Pixel distances are measured
after removing camera translation at a locked 32 px/m, retaining ground foreshortening.
"""
import argparse
import csv
import json
from collections import defaultdict
from pathlib import Path

import numpy as np
from contact_pixels import MOBILE, NEW, SENTRY, camera, point


def moving(track, sample):
    """Visible travel is measured from the actual position after scenery contact.

    A blocked fighter can keep a full-speed steering command. A hit stop
    can repeat a pose. Neither counts as a fresh travelling sample.
    """
    if not track or not consecutive(track[-1], sample):
        return False
    return np.linalg.norm(sample['pos'] - track[-1]['pos']) * 60 > .1


def tracks(files):
    for path in files:
        found = defaultdict(list)
        with path.open(encoding='utf8') as stream:
            for line in stream:
                frame = json.loads(line)
                origin, projection = camera(frame)
                if abs(np.linalg.norm(projection[:, 0]) * frame.get('ppm', 32) - 32) > .001:
                    raise ValueError(f'not 32 px/m in {path} tick {frame["tick"]}')
                for actor in frame['actors']:
                    if actor['hp'] <= 0 or actor.get('gone') or actor.get('consumed'):
                        continue
                    p = point(frame, actor)
                    if p is None:
                        continue
                    p['take'] = path.stem
                    track = found[actor['id']]
                    p['motion'] = moving(track, p)
                    p['wave'] = frame.get('wave', 0)
                    p['visible'] = bool(np.all(p['screen'] >= 0)
                                        and np.all(p['screen'] < [1280, 720]))
                    track.append(p)
        yield from found.values()


def consecutive(a, b):
    return not b['cut'] and b['frame'] == a['frame'] + 1 and a['kind'] == b['kind']


def same_support(a, b):
    return consecutive(a, b) and all(a[k] == b[k] for k in ('card', 'col', 'flip', 'leg'))


def test_window(p):
    if p['section'] == 'live':
        return p['visible'] and p['motion']
    return p['section'].startswith('heading_') and 24 <= p['local'] < 132


def intervals(track):
    """Contact must be observed at both ends, with no missing grounded drawing."""
    start = 0
    for end in range(1, len(track)):
        if same_support(track[end - 1], track[end]):
            continue
        if start > 0 and consecutive(track[start - 1], track[start]) and consecutive(
                track[end - 1], track[end]):
            stance = [p for p in track[start:end] if not p['flight']]
            if stance and all(map(test_window, stance)) and complete(stance):
                yield stance
        start = end


def complete(stance):
    p = stance[0]
    if p['kind'] in NEW:
        return p['row'] in (1, 2) and len(stance) > 1
    n = p['half'] - int('_run' in p['card'])
    return set(range(n)) == {t['phase'] for t in stance}


def label(p):
    return {k: p[k] for k in ('take', 'kind', 'id', 'frame', 'tick', 'section', 'col', 'row', 'flip')}


def support(stance):
    xy = np.array([p['foot'] for p in stance])
    # Diameter is the worst excursion, even if the shoe later comes back.
    distances = np.linalg.norm(xy[:, None] - xy[None, :], axis=2)
    steps = np.linalg.norm(np.diff(xy, axis=0), axis=1)
    peak = int(np.argmax(steps)) + 1
    return dict(**label(stance[0]), end=stance[-1]['frame'], leg=stance[0]['leg'],
                frames=len(stance), path=steps.sum(), excursion=distances.max(),
                drift=distances[0, -1], peak=steps.max(), worst=stance[peak]['frame'])


def jumps(track):
    for a, b in zip(track, track[1:]):
        if not consecutive(a, b):
            continue
        turning = a['col'] != b['col'] or a['flip'] != b['flip']
        held = same_support(a, b) and not a['flight'] and not b['flight']
        root = b['root'] - a['root']
        yield dict(**label(b), held=held, turn=turning, root=np.linalg.norm(root),
                   hidden=a.get('hidden', False) or b.get('hidden', False),
                   airborne=a['flight'] or b['flight'],
                   foot=np.linalg.norm(b['foot'] - a['foot']),
                   body=np.linalg.norm(b['body'] - a['body'] - root),
                   separation=np.linalg.norm(b['foot'] - b['root']))


def summary(steps, transitions):
    order = (*MOBILE, SENTRY, *NEW)
    for kind in order:
        s = [row for row in steps if row['kind'] == kind]
        j = [row for row in transitions if row['kind'] == kind]
        if not j:
            continue
        result = dict(kind=kind, supports=len(s), pair_count=len(j))
        groups = {
            'travel': (s, 'path'), 'excursion': (s, 'excursion'),
            'stance_jump': (s, 'peak'), 'jitter': (j, 'body'),
            'turn_jump': ([r for r in j if r['turn']], 'foot'),
            'turn_body': ([r for r in j if r['turn']], 'body'),
            'held_jump': ([r for r in j if r['held']], 'foot'),
            'sole_radius': (j, 'separation')
        }
        for key, (rows, col) in groups.items():
            xs = [r[col] for r in rows]
            largest = max(rows, key=lambda x: x[col]) if rows else None
            result[key + '_p50'] = np.median(xs) if xs else ''
            result[key + '_p95'] = np.percentile(xs, 95) if xs else ''
            result[key + '_max'] = largest[col] if largest else ''
            result[key + '_at'] = f"{largest['take']}@{largest['frame']}" if largest else ''
        yield result


def write(prefix, suffix, rows):
    if not rows:
        return
    with Path(str(prefix) + '.' + suffix + '.csv').open('w', newline='', encoding='utf8') as stream:
        writer = csv.DictWriter(stream, fieldnames=rows[0].keys())
        writer.writeheader()
        for row in rows:
            writer.writerow({k: round(v, 5) if isinstance(v, (np.floating, float)) else v
                             for k, v in row.items()})


def report(files, prefix):
    contacts, transitions, samples = [], [], []
    for track in tracks(files):
        if track[0]['kind'] != SENTRY:
            contacts.extend(support(stance) for stance in intervals(track))
        transitions.extend(jumps(track))
        for p in track:
            samples.append(dict(**label(p), leg=p['leg'], flight=p['flight'], hidden=p['hidden'],
                                visible=p['visible'], rx=p['root'][0], ry=p['root'][1],
                                sx=p['screen'][0], sy=p['screen'][1], wx=p['foot'][0], wy=p['foot'][1],
                                bx=p['body'][0], by=p['body'][1], source=p['card'],
                                wave=p['wave'], moving=p['motion']))
    if not transitions:
        raise ValueError('no consecutive samples')
    prefix.parent.mkdir(parents=True, exist_ok=True)
    write(prefix, 'samples', samples)
    write(prefix, 'supports', contacts)
    write(prefix, 'jumps', transitions)
    rows = list(summary(contacts, transitions))
    write(prefix, 'summary', rows)
    print(f"{prefix}  kind  n  travel(p50,p95)  turn(max)  jitter(p95,max)")
    for r in rows:
        print(r['kind'], r['supports'], *(round(r[k], 2) if r[k] != '' else '-' for k in
              ('travel_p50', 'travel_p95', 'turn_jump_max', 'jitter_p95', 'jitter_max')))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('traces', nargs='+', type=Path)
    parser.add_argument('--out', required=True, type=Path)
    args = parser.parse_args()
    report(args.traces, args.out)
