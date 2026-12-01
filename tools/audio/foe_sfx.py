"""Original hostile Foley for gen_sfx.py --foes. Frequencies are Hz, times are seconds.

Each layer has a start, duration, attack and exponential decay. Tone layers sweep
from one frequency to another. Noise layers use a seeded band of filtered noise.
"""
import hashlib
import json
import numpy as np

from process import SR, db, write_wav


def tone(start, length, low, high, gain, attack, decay):
    return dict(shape="sine", start=start, length=length, hz=[low, high],
                gain=gain, attack=attack, decay=decay)


def noise(start, length, low, high, gain, attack, decay):
    return dict(shape="noise", start=start, length=length, hz=[low, high],
                gain=gain, attack=attack, decay=decay)


# Air and wood; three steel tines; a broad moving slab; two ratcheting hinges.
RECIPES = {
    "foe_baton": [
        noise(0, .073, 900, 3800, .42, .015, .040),
        tone(.042, .11, 610, 350, .83, .001, .020),
        tone(.043, .095, 1580, 1440, .37, .001, .017)],
    "foe_claw": [
        noise(.014*i, .10, 1600+i*650, 5400+i*820, .58, .003, .023)
        for i in range(3)] + [tone(.030, .14, 1990, 660, .35, .005, .044)],
    "foe_shield": [
        noise(0, .15, 85, 380, 1, .011, .048),
        tone(.018, .22, 126, 67, .82, .002, .055),
        tone(.028, .16, 710, 695, .26, .002, .047)],
    "foe_warden": [
        tone(0, .15, 310, 135, .65, .006, .057),
        noise(0, .11, 470, 1600, .72, .002, .038),
        tone(.081, .14, 870, 540, .57, .001, .037),
        noise(.080, .105, 1100, 2700, .55, .002, .029)],
    "foe_rocket": [
        noise(0, .097, 100, 1400, .94, .002, .023),
        noise(.028, .48, 390, 3500, .79, .046, .14),
        tone(.046, .38, 390, 890, .24, .032, .13)],
    "foe_turret": [
        tone(0, .079, 1780, 600, .78, .001, .014),
        noise(0, .063, 1700, 5900, .82, .001, .014),
        tone(.015, .053, 440, 240, .40, .001, .011)],
    "foe_war_cannon": [
        noise(0, .16, 320, 3300, .82, .002, .033),
        tone(0, .54, 138, 46, 1, .003, .13),
        tone(.057, .34, 312, 230, .38, .006, .088),
        noise(.074, .45, 70, 650, .69, .018, .11)],
    "foe_shotgun": [
        noise(0, .21, 100, 3900, 1, .002, .042),
        noise(.013, .12, 1500, 6800, .80, .002, .033),
        tone(0, .22, 213, 86, .73, .002, .049),
        noise(.056, .20, 200, 1900, .40, .005, .051)],
    "foe_baton_draw": [
        noise(0, .15, 1500, 3500, .66, .026, .086),
        tone(.077, .105, 880, 1130, .39, .012, .038)],
    "foe_cannon_charge": [
        tone(0, .46, 143, 431, .75, .080, .52),
        tone(.013, .45, 288, 870, .33, .100, .55),
        noise(.12, .29, 1000, 2400, .13, .080, .21)],
}


def render(layers, seed):
    rng = np.random.default_rng(seed)
    mix = np.zeros(max(round(p["start"]*SR) + round(p["length"]*SR) for p in layers))
    for p in layers:
        n = round(p["length"] * SR)
        t = np.arange(n) / SR
        low, high = p["hz"]
        if p["shape"] == "sine":
            phase = np.cumsum(np.linspace(low, high, n)) / SR
            samples = np.sin(2 * np.pi * phase)
        else:
            hz = np.fft.rfftfreq(n, 1 / SR)
            band = np.minimum(1, (hz / low)**3) / (1 + (hz / high)**6)
            samples = np.fft.irfft(np.fft.rfft(rng.standard_normal(n)) * band, n)
            samples /= 3 * samples.std()
        env = (1 - np.exp(-t / p["attack"])) * np.exp(-t / p["decay"])
        env *= np.clip((p["length"] - t) / .025, 0, 1)
        start = round(p["start"] * SR)
        mix[start:start+n] += p["gain"] * samples * env
    return mix * (10**(-3/20) / np.max(np.abs(mix)))


def generate(out, log):
    out.mkdir(parents=True, exist_ok=True)
    log.parent.mkdir(parents=True, exist_ok=True)
    with log.open("w", encoding="utf-8", newline="\n") as records:
        for name, layers in RECIPES.items():
            seed = int.from_bytes(hashlib.sha256(name.encode()).digest()[:4], "little")
            samples = render(layers, seed)
            path = out / (name + "_01.wav")
            write_wav(path, samples)
            record = dict(file=path.name, tool="tools/audio/gen_sfx.py --foes",
                          seed=seed, layers=layers, hz=SR, peak_db=-3,
                          rms_db=round(db(np.sqrt(np.mean(samples**2))), 2),
                          sha256=hashlib.sha256(path.read_bytes()).hexdigest())
            print(json.dumps(record, sort_keys=True), file=records)
            print(path.name, round(len(samples)/SR, 3), "s", record["rms_db"], "dBFS RMS")
