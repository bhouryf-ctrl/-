"""Rend les scènes (stage.html + scenes.js) : images de contrôle ou une vidéo par scène."""
import json, os, subprocess, sys
from playwright.sync_api import sync_playwright

ROOT = os.path.dirname(os.path.abspath(__file__))
FPS = 30
TIMELINE = json.load(open(os.path.join(ROOT, 'timeline.json')))  # [{"scene": "s1", "dur": 3.8}, ...]

def open_page(pw):
    browser = pw.chromium.launch(args=['--font-render-hinting=none'])
    page = browser.new_page(viewport={'width': 1080, 'height': 1920}, device_scale_factor=1)
    page.goto('file://' + os.path.join(ROOT, 'stage.html'))
    page.evaluate('document.fonts.ready')
    # Précharge les captures pour que chaque image soit prête au moment du changement.
    shots = sorted(os.listdir(os.path.join(ROOT, 'shots')))
    page.evaluate("""async (names) => { await Promise.all(names.map(n => new Promise(r => { const i = new Image(); i.onload = i.onerror = r; i.src = 'shots/' + n; }))); }""", shots)
    page.evaluate("""async () => { await new Promise(r => { const i = new Image(); i.onload = i.onerror = r; i.src = 'brand/logo.png'; }); }""")
    return browser, page

def frame(page, scene, t):
    page.evaluate(f"renderAt('{scene}', {t:.4f})")
    page.evaluate("Promise.all([...document.images].map(i => i.complete ? 0 : new Promise(r => { i.onload = i.onerror = r; })))")

def stills(points):
    with sync_playwright() as pw:
        browser, page = open_page(pw)
        for scene, t in points:
            frame(page, scene, t)
            page.screenshot(path=os.path.join(ROOT, 'out', f'still_{scene}_{t:.2f}.jpg'), type='jpeg', quality=88)
        browser.close()

def render(scenes):
    with sync_playwright() as pw:
        browser, page = open_page(pw)
        for item in TIMELINE:
            if scenes and item['scene'] not in scenes:
                continue
            name, dur = item['scene'], item['dur']
            n = round(dur * FPS)
            tmp = os.path.join(ROOT, 'out', f'{name}.tmp.mp4')
            ff = subprocess.Popen(['ffmpeg', '-v', 'error', '-y', '-f', 'image2pipe', '-framerate', str(FPS), '-c:v', 'mjpeg', '-i', '-',
                                   '-c:v', 'libx264', '-crf', '18', '-preset', 'veryfast', '-pix_fmt', 'yuv420p', '-r', str(FPS), tmp],
                                  stdin=subprocess.PIPE)
            for i in range(n):
                frame(page, name, i / FPS)
                ff.stdin.write(page.screenshot(type='jpeg', quality=92))
            ff.stdin.close()
            if ff.wait() == 0:
                os.replace(tmp, os.path.join(ROOT, 'out', f'{name}.mp4'))
                print('ok', name, n, 'frames', flush=True)
            else:
                print('FAILED', name, flush=True)
        browser.close()

if __name__ == '__main__':
    if sys.argv[1] == 'stills':
        pts = [(a.split('@')[0], float(a.split('@')[1])) for a in sys.argv[2:]]
        stills(pts)
    else:
        render(sys.argv[2:])
