"""n36 hudfx: the red edge tone per frame of a take, before vs after (same seed and ticks).

Decodes each mp4 at 480x270 and reads the outer BAND px of every frame: redness = mean of
R - (G + B) / 2 over that band. Prints the frames whose after-minus-before redness passes
THRESH (the tone is up), the runs of such frames and the peak, as JSON.
    python -I evidence/n36/hudfx/tone_measure.py <before.mp4> <after.mp4>
"""

import json
import subprocess
import sys

import numpy as np

W, H, BAND, THRESH = 480, 270, 12, 4.0


def redness(path: str) -> np.ndarray:
    raw = subprocess.run(
        ["ffmpeg", "-v", "error", "-i", path, "-vf", f"scale={W}:{H}", "-f", "rawvideo",
         "-pix_fmt", "rgb24", "-"],
        check=True, capture_output=True).stdout
    frames = np.frombuffer(raw, np.uint8).reshape(-1, H, W, 3).astype(np.float32)
    mask = np.ones((H, W), bool)
    mask[BAND:H - BAND, BAND:W - BAND] = False
    r, g, b = frames[..., 0], frames[..., 1], frames[..., 2]
    red = r - (g + b) / 2.0
    return red[:, mask].mean(axis=1)


def runs(on: np.ndarray) -> list:
    out, start = [], None
    for i, v in enumerate(list(on) + [False]):
        if v and start is None:
            start = i
        elif not v and start is not None:
            out.append([start, i - start])
            start = None
    return out


def main() -> None:
    before, after = redness(sys.argv[1]), redness(sys.argv[2])
    n = min(len(before), len(after))
    d = after[:n] - before[:n]
    on = d > THRESH
    print(json.dumps({
        "frames": n, "tone_frames_after": int(on.sum()),
        "runs_start_len": runs(on), "peak_delta": round(float(d.max()), 2),
        "peak_frame": int(d.argmax()), "median_delta": round(float(np.median(d)), 2),
    }))


if __name__ == "__main__":
    main()
