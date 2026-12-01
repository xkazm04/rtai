"""Measure hostile one-shots at their cue gains and the encoded stereo mix.

python tools/audio/foe_levels.py <masters-dir>
Padding every shot with silence gives the EBU meter a full 400 ms block even for a
sentry tick. The gameplay mix is measured directly from the AAC soundtrack.
"""
import json
import pathlib
import re
import subprocess
import sys

from process import db, decode


def meter(path, filters):
    cmd = ["ffmpeg", "-nostats", "-hide_banner", "-i", str(path), "-vn", "-af",
           ",".join([*filters, "ebur128=peak=true"]), "-f", "null", "-"]
    text = subprocess.run(cmd, capture_output=True, text=True, check=True).stderr
    summary = text.rsplit("Summary:", 1)[-1]
    return dict(lufs=float(re.search(r"I:\s+([-\d.]+) LUFS", summary)[1]),
                dbtp=float(re.search(r"Peak:\s+([-\d.]+) dBFS", summary)[1]))


def main(out):
    table = json.loads(pathlib.Path("project/data/tables/audio_cues.json").read_bytes())
    refs = {"shot_cop_pistol", "shot_assault_rifle", "shot_swat_rifle",
            "shot_gunner_cannon", "attack_telegraphed"}
    rows = []
    for cue in table["cues"]:
        if not cue["sound"].startswith("foe_") and cue["id"] not in refs:
            continue
        for take in range(1, cue["takes"] + 1):
            path = pathlib.Path("project/assets/audio/sfx") / f"{cue['sound']}_{take:02}.wav"
            samples = decode(path)
            levels = meter(path, [f"asetrate=44100*{cue['pitch']}", "aresample=48000",
                                  f"volume={cue['gain_db']}dB", "apad=pad_dur=0.4"])
            rows.append(dict(cue=cue["id"], take=take, gain_db=cue["gain_db"],
                             wav_peak_dbfs=round(float(db(abs(samples).max())), 2), **levels))
    mixes = {p.name: meter(p, []) for p in sorted(out.glob("*.mp4"))}
    print(json.dumps(mixes, indent=2))
    (out / "levels.json").write_text(json.dumps(dict(cues=rows, mixes=mixes), indent=2) + "\n")


if __name__ == "__main__":
    main(pathlib.Path(sys.argv[1]))
