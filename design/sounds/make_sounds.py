"""Sons des verdicts de scan (générés, libres de droits) : python3 design/sounds/make_sounds.py"""
import math, struct, wave

RATE = 22050

def tone(freq, ms, vol=0.5, shape="sine"):
    n = int(RATE * ms / 1000)
    out = []
    for i in range(n):
        t = i / RATE
        env = min(1, i / (RATE * 0.01)) * min(1, (n - i) / (RATE * 0.04))  # attaque et fin douces
        if shape == "sine":
            v = math.sin(2 * math.pi * freq * t) + 0.3 * math.sin(4 * math.pi * freq * t)
        else:  # doux « buzz » pour le rouge
            v = math.sin(2 * math.pi * freq * t) + 0.5 * math.sin(2 * math.pi * freq * 1.5 * t)
        out.append(v / 1.5 * vol * env)
    return out

def silence(ms):
    return [0.0] * int(RATE * ms / 1000)

def save(name, samples):
    with wave.open(f"assets/sounds/{name}.wav", "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))

save("match", tone(880, 110) + tone(1320, 180))                      # deux notes montantes
save("close", tone(660, 160) + silence(60) + tone(660, 160))          # deux notes égales
save("different", tone(220, 180, shape="buzz") + silence(60) + tone(196, 260, shape="buzz"))  # grave
