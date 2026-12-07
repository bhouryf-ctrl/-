"""Écran de démarrage et bannière Google Play à partir du logo A exporté en 1024.

Usage : python3 design/logo/make_splash.py <logo_check_a_square.png (1024)>
Rend transparent le fond blanc (y compris dans l'anse), mais garde la coche blanche.
"""
import sys
from collections import deque
import numpy as np
from PIL import Image

src = Image.open(sys.argv[1]).convert('RGBA')
rgba = np.array(src)
white = (rgba[:, :, :3] >= 247).all(axis=2)
h, w = white.shape
seen = np.zeros((h, w), bool)
for y in range(h):
    for x in range(w):
        if not white[y, x] or seen[y, x]:
            continue
        pts, q = [], deque([(y, x)])
        seen[y, x] = True
        while q:
            cy, cx = q.popleft()
            pts.append((cy, cx))
            for ny, nx in ((cy + 1, cx), (cy - 1, cx), (cy, cx + 1), (cy, cx - 1)):
                if 0 <= ny < h and 0 <= nx < w and white[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((ny, nx))
        ys, xs = zip(*pts)
        # La coche est dans la pastille verte (centre 790, 520 ; rayon 92).
        cx, cy = sum(xs) / len(xs), sum(ys) / len(ys)
        if (cx - 790) ** 2 + (cy - 520) ** 2 < 92 ** 2:
            continue
        rgba[list(ys), list(xs), 3] = 0
logo = Image.fromarray(rgba)
logo.resize((768, 768), Image.LANCZOS).save('assets/brand/splash.png')

banner = Image.new('RGB', (1024, 500), '#E8F6EE')
cut = logo.crop(logo.getbbox())
s = 430 / max(cut.size)
cut = cut.resize((int(cut.width * s), int(cut.height * s)), Image.LANCZOS)
banner.paste(cut, ((1024 - cut.width) // 2, (500 - cut.height) // 2), cut)
banner.save('store/feature_graphic.png', optimize=True)
