"""Two takes of one fight as loudness curves, one above the other's line.

python tools/audio/loudness_pair.py <off.wav> <on.wav> <out.png> "<title>"
Loudness is the RMS of both channels in 50 ms windows, in dB below full scale.
Prints the mean level of each take and where the second is 3 dB or more louder.
"""
import sys
import wave

import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

STEP_S = 0.05


def curve(path):
    with wave.open(path) as w:
        rate, channels = w.getframerate(), w.getnchannels()
        data = np.frombuffer(w.readframes(w.getnframes()), np.int16)
    data = data.reshape(-1, channels).astype(np.float64) / 32768.0
    size = int(rate * STEP_S)
    blocks = data[: len(data) // size * size].reshape(-1, size * channels)
    power = (blocks**2).mean(axis=1)
    return 10 * np.log10(np.maximum(power, 1e-9)), 10 * np.log10(power.mean()), abs(data).max()


def main(off, on, out, title):
    a, mean_a, peak_a = curve(off)
    b, mean_b, peak_b = curve(on)
    n = min(len(a), len(b))
    t = np.arange(n) * STEP_S
    fig, ax = plt.subplots(figsize=(11, 4.6), dpi=130)
    ax.plot(t, a[:n], color="#257de0", lw=2, label=f"switch off (mean {mean_a:.1f} dB)")
    ax.plot(t, b[:n], color=SECOND, lw=2, label=f"switch on (mean {mean_b:.1f} dB)")
    ax.set_title(title, loc="left", color="#191919", fontsize=11)
    ax.set_xlabel("seconds of the take", color="#666666")
    ax.set_ylabel("loudness, dB below full scale (50 ms)", color="#666666")
    ax.grid(axis="y", color="#e6e6e6", lw=0.8)
    ax.spines[["top", "right"]].set_visible(False)
    ax.set_xlim(0, t[-1])
    ax.legend(frameon=False, loc="lower right", labelcolor="#191919")
    fig.tight_layout()
    fig.savefig(out)
    louder = b[:n] - a[:n] >= 3
    print(f"off mean {mean_a:.1f} dB peak {peak_a:.2f}; on mean {mean_b:.1f} dB peak {peak_b:.2f}")
    print(f"on is 3 dB or more louder in {louder.sum()} of {n} windows, quieter in {(a[:n] - b[:n] >= 3).sum()}")


SECOND = "#e8590c"

if __name__ == "__main__":
    main(*sys.argv[1:5])
