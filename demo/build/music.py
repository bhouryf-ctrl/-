"""Petite musique de fond originale, légère et entraînante (synthèse numpy), 104 BPM."""
import sys
import numpy as np
import wave

SR = 48000
BPM = 104
beat = 60 / BPM
dur = float(sys.argv[1]) if len(sys.argv) > 1 else 55.0
out = sys.argv[2] if len(sys.argv) > 2 else 'music.wav'
n = int(dur * SR)
L = np.zeros(n); R = np.zeros(n)

def note(f):  # midi -> Hz
    return 440 * 2 ** ((f - 69) / 12)

def add(sig, start, pan=0.0, gain=1.0):
    i = int(start * SR)
    if i >= n: return
    sig = sig[: n - i] * gain
    L[i:i + len(sig)] += sig * (1 - pan) / 2 * 2 ** 0.5
    R[i:i + len(sig)] += sig * (1 + pan) / 2 * 2 ** 0.5

def pluck(freq, length=0.45, bright=1.0):
    t = np.arange(int(length * SR)) / SR
    env = np.exp(-t * 7) * (1 - np.exp(-t * 400))
    s = (np.sin(2 * np.pi * freq * t) + 0.35 * bright * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-t * 10)
         + 0.15 * bright * np.sin(2 * np.pi * 3 * freq * t) * np.exp(-t * 14))
    return s * env

def pad(freqs, length):
    t = np.arange(int(length * SR)) / SR
    env = np.minimum(1, t / 0.25) * np.minimum(1, (length - t) / 0.35)
    s = sum(np.sin(2 * np.pi * f * t + 0.3 * np.sin(2 * np.pi * 0.5 * t)) + 0.5 * np.sin(2 * np.pi * f * 1.003 * t)
            for f in freqs)
    return s * env / len(freqs)

def kick():
    t = np.arange(int(0.25 * SR)) / SR
    f = 110 * np.exp(-t * 18) + 45
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 14)

def shaker():
    t = np.arange(int(0.07 * SR)) / SR
    rng = np.random.default_rng(3)
    s = rng.standard_normal(len(t))
    s = np.diff(np.concatenate([[0], s]))  # passe-haut grossier
    return s * np.exp(-t * 60)

def clap():
    t = np.arange(int(0.18 * SR)) / SR
    rng = np.random.default_rng(7)
    s = rng.standard_normal(len(t))
    s = np.diff(np.concatenate([[0], s]))
    return s * (np.exp(-t * 30) + 0.5 * np.exp(-((t - 0.012) ** 2) / 1e-5))

# Accords : C - G - Am - F (do majeur), chaque accord 2 mesures de 4 temps.
chords = [[60, 64, 67], [55, 59, 62], [57, 60, 64], [53, 57, 60]]
bass = [36, 43, 45, 41]
bar = 4 * beat
t0 = 0.0
k = 0
while t0 < dur:
    c = chords[k % 4]
    add(pad([note(m) for m in c], 2 * bar), t0, 0, 0.12)
    for b in range(8):  # basse : noires
        add(pluck(note(bass[k % 4]), 0.35, 0.3), t0 + b * beat, 0, 0.32)
    # arpège en croches
    arp = [c[0] + 12, c[1] + 12, c[2] + 12, c[1] + 12]
    for s in range(16):
        add(pluck(note(arp[s % 4]), 0.3), t0 + s * beat / 2, -0.35 if s % 2 else 0.35, 0.16)
    if t0 >= 2 * bar:  # rythmique après l'intro
        for b in range(8):
            add(kick(), t0 + b * beat, 0, 0.5 if b % 2 == 0 else 0.0)
            if b % 2 == 1: add(clap(), t0 + b * beat, 0, 0.12)
        for s in range(16):
            add(shaker(), t0 + s * beat / 2 + 0.0, 0.25, 0.05 if s % 2 else 0.03)
    t0 += 2 * bar
    k += 1

mix = np.stack([L, R], 1)
fade_in = np.minimum(1, np.arange(n) / (0.6 * SR))
fade_out = np.minimum(1, (n - np.arange(n)) / (2.5 * SR))
mix *= (fade_in * fade_out)[:, None]
mix /= np.max(np.abs(mix)) + 1e-9
mix *= 0.7
pcm = (mix * 32767).astype('<i2')
with wave.open(out, 'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR); w.writeframes(pcm.tobytes())
print('ok', out, dur)
