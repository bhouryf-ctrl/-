"""Génère les trois pistes de logo Al-Qadhiya (SVG) et la planche de présentation."""
GREEN, GREEN_D = "#2E5B3B", "#234832"
STRAW, STRAW_D, STRAW_L = "#E8C58A", "#C2914E", "#F3DDB2"
RED, TOMATO, LEAF, CARROT, CREAM = "#C8372D", "#E4472F", "#5FA343", "#F2892B", "#FFF5E1"
FONT = "NotoSansArabic"

def tomato(cx, cy, r):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="{TOMATO}"/>'
            f'<ellipse cx="{cx - r*.35}" cy="{cy - r*.35}" rx="{r*.22}" ry="{r*.13}" fill="#fff" opacity=".55" transform="rotate(-35 {cx - r*.35} {cy - r*.35})"/>'
            f'<path d="M{cx} {cy - r*.95} l{-r*.38} {-r*.18} l{r*.3} {r*.02} l{r*.08} {-r*.3} l{r*.08} {r*.3} l{r*.3} {-r*.02} z" fill="{LEAF}"/>')

def parsley(cx, cy, s):
    blobs = [(-.5,.1,.42),(-.1,-.35,.45),(.38,-.05,.4),(.05,.3,.38),(-.55,-.45,.3),(.45,-.5,.3)]
    out = "".join(f'<circle cx="{cx+dx*s}" cy="{cy+dy*s}" r="{r*s}" fill="{c}"/>'
                  for (dx,dy,r),c in zip(blobs, [LEAF,"#4E8F37",LEAF,"#6DB34F","#4E8F37",LEAF]))
    return out

def carrot(x, y, ang, L=230, w=58):
    return (f'<g transform="rotate({ang} {x} {y})">'
            f'<path d="M{x-12} {y} q-26 -60 -8 -90 M{x+4} {y} q4 -70 34 -92 M{x+14} {y} q30 -40 58 -46" stroke="{LEAF}" stroke-width="16" fill="none" stroke-linecap="round"/>'
            f'<path d="M{x-w/2} {y} Q{x} {y-14} {x+w/2} {y} L{x+5} {y+L} Q{x} {y+L+8} {x-5} {y+L} Z" fill="{CARROT}"/>'
            f'<path d="M{x-14} {y+60} h14 M{x+4} {y+110} h12 M{x-8} {y+160} h10" stroke="#D86E14" stroke-width="7" stroke-linecap="round"/></g>')

def bg(r=228):
    return f'<rect width="1024" height="1024" rx="{r}" fill="{GREEN}"/>'

def lx(y, top=520, left=176, slope=.24):
    return left + (y - top) * slope

def koffa_body(top=520, bottom=868, left=176):
    rx = lambda y: 1024 - lx(y, top, left)
    body = (f'<path d="M{left} {top} L{1024-left} {top} L{rx(bottom-34)} {bottom-34} '
            f'Q{rx(bottom)-8} {bottom} {rx(bottom)-48} {bottom} L{lx(bottom,top,left)+48} {bottom} '
            f'Q{lx(bottom,top,left)+8} {bottom} {lx(bottom-34,top,left)} {bottom-34} Z" fill="{STRAW}"/>')
    rows = ""
    for y in range(top + 56, bottom - 20, 44):
        if 588 < y < 716: continue
        rows += (f'<line x1="{lx(y,top,left)+16}" y1="{y}" x2="{1024-lx(y,top,left)-16}" y2="{y}" '
                 f'stroke="{STRAW_D}" stroke-width="7" stroke-dasharray="26 14" stroke-linecap="round" opacity=".75"/>')
    return body + rows

def band(text=True, y1=598, y2=706, top=520, left=176):
    pts = f"{lx(y1,top,left)},{y1} {1024-lx(y1,top,left)},{y1} {1024-lx(y2,top,left)},{y2} {lx(y2,top,left)},{y2}"
    out = f'<polygon points="{pts}" fill="{RED}"/>'
    if text:
        out += (f'<text x="512" y="{y2-26}" text-anchor="middle" font-family="{FONT}" font-weight="800" '
                f'font-size="92" fill="{CREAM}" direction="rtl">القضية</text>')
    return out

def rim(top=520, left=176):
    return (f'<rect x="{left-22}" y="{top-30}" width="{1024-2*left+44}" height="58" rx="29" fill="{STRAW_D}"/>'
            f'<rect x="{left-22}" y="{top-30}" width="{1024-2*left+44}" height="58" rx="29" fill="none" '
            f'stroke="{STRAW_L}" stroke-width="6" stroke-dasharray="20 16" opacity=".6"/>')

def handles(top=520, w=34):
    return (f'<path d="M300 {top-8} C300 230 640 196 694 {top-8}" stroke="{STRAW_D}" stroke-width="{w+10}" fill="none" stroke-linecap="round"/>'
            f'<path d="M300 {top-8} C300 230 640 196 694 {top-8}" stroke="{STRAW}" stroke-width="{w}" fill="none" stroke-linecap="round"/>'
            f'<path d="M330 {top-8} C384 196 724 230 724 {top-8}" stroke="{STRAW_D}" stroke-width="{w+10}" fill="none" stroke-linecap="round"/>'
            f'<path d="M330 {top-8} C384 196 724 230 724 {top-8}" stroke="{STRAW}" stroke-width="{w}" fill="none" stroke-linecap="round"/>')

def concept_a():
    """La Koffa du marché : fidèle à la photo, le nom sur la bande rouge."""
    return (bg() + parsley(262, 440, 135) + carrot(735, 285, 20) + carrot(660, 320, 8, 200, 50) +
            tomato(420, 462, 84) + tomato(540, 418, 74) + tomato(560, 490, 66) +
            koffa_body() + band() + rim() + handles())

def concept_b():
    """Les deux anses : koffa épurée, deux anses enlacées = le couple."""
    top = 540
    def arc(x1, x2, col, peak=150):
        return (f'<path d="M{x1} {top} C{x1} {peak}, {x2} {peak}, {x2} {top}" stroke="{col}" '
                f'stroke-width="46" fill="none" stroke-linecap="round"/>')
    # Anse paille derrière, anse crème devant, puis la paille repasse devant
    # sur sa moitié droite pour l'effet enlacé.
    handles = (arc(270, 640, STRAW) + arc(384, 754, CREAM) +
               f'<path d="M640 {top} C640 400, 620 330, 590 290" stroke="{STRAW}" stroke-width="46" fill="none" stroke-linecap="round"/>')
    body = (f'<path d="M196 {top} H828 L760 846 Q750 878 714 878 H310 Q274 878 264 846 Z" fill="{STRAW}"/>'
            f'<path d="M196 {top} H828 L812 612 H212 Z" fill="{RED}"/>'
            f'<rect x="178" y="{top-26}" width="668" height="52" rx="26" fill="{STRAW_D}"/>')
    weave = "".join(f'<line x1="{236+(y-top)*.21}" y1="{y}" x2="{788-(y-top)*.21}" y2="{y}" stroke="{STRAW_D}" '
                    f'stroke-width="12" stroke-dasharray="34 18" stroke-linecap="round"/>'
                    for y in (676, 740, 804))
    return bg() + handles + body + weave

def concept_c():
    """Le ق-koffa : la lettre devient panier, ses deux points deux tomates."""
    defs = (f'<defs><pattern id="straw" width="64" height="40" patternUnits="userSpaceOnUse">'
            f'<rect width="64" height="40" fill="{STRAW}"/>'
            f'<path d="M0 30 q16 -14 32 0 t32 0" stroke="{STRAW_D}" stroke-width="7" fill="none"/></pattern></defs>')
    glyph = (f'<text x="545" y="800" text-anchor="middle" font-family="{FONT}" font-weight="900" '
             f'font-size="900" fill="url(#straw)" stroke="{STRAW_D}" stroke-width="10">ٯ</text>')
    return (f'<rect width="1024" height="1024" rx="228" fill="{CREAM}"/>' + defs + glyph +
            tomato(600, 240, 76) + tomato(776, 240, 76))

CONCEPTS = [
    ("a", "La koffa du marché", concept_a,
     "Fidèle à ta photo : la koffa tressée déborde de tomates, persil et carottes, et ses deux anses se croisent comme dans l'image. Le nom القضية est écrit en blanc sur une bande rouge, comme le demande le cahier des charges. La plus chaleureuse et la plus « marché tunisien ». À petite taille, le texte se lit mal ; on l'enlève alors pour l'icône."),
    ("b", "Les deux anses", concept_b,
     "Version épurée : les deux anses de la koffa, une crème et une paille, s'enlacent comme deux personnes qui se donnent la main : c'est le couple qui partage les courses. C'est la plus lisible à 29 px et la plus « app moderne », et elle raconte le partage sans aucun mot."),
    ("c", "Le ق-koffa", concept_c,
     "Piste typographique : le ق, initiale de القضية, est rempli d'un motif de paille tressée, et ses deux points deviennent deux tomates, une pour chacun des deux conjoints. Elle est très distinctive et marche avec le logotype, mais c'est la plus éloignée de la photo."),
]

def svg(content, size=None):
    s = f' width="{size}" height="{size}"' if size else ""
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"{s}>{content}</svg>'

if __name__ == "__main__":
    style = f"<style>@font-face{{font-family:{FONT};src:url(NotoSansArabic.ttf)}}</style>"
    for key, _, fn, _ in CONCEPTS:
        open(f"logo_{key}.svg", "w").write(svg(style + fn()))
    cards = ""
    for i, (key, name, fn, text) in enumerate(CONCEPTS, 1):
        body = fn()
        cards += f'''<section><div class="big">{svg(body)}</div>
<div class="side"><h2><span>{i}</span>{name}</h2><p>{text}</p>
<div class="sizes">{"".join(f'<figure>{svg(body, s)}<figcaption>{s}px</figcaption></figure>' for s in (120, 60, 29))}</div>
<div class="lockup">{svg(body, 72)}<b>القضية</b></div></div></section>'''
    html = f'''<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Al-Qadhiya — pistes de logo</title><meta name="claude:search" content="Planche de présentation de trois pistes de logo pour une application de courses partagées : une koffa tressée en paille avec légumes, deux anses enlacées, et une lettre arabe qaf remplie de paille dont les points sont des tomates. Chaque piste est montrée en grand, aux tailles d'icône d'application et avec le logotype arabe.">
<style>@font-face{{font-family:{FONT};src:url(NotoSansArabic.ttf)}}
body{{margin:0;padding:48px;background:#F6F1E7;font-family:system-ui,sans-serif;color:#1F2A22}}
header{{display:flex;gap:32px;align-items:center;margin-bottom:36px}}
header img{{width:180px;border-radius:16px}} h1{{margin:0 0 6px;font-size:30px}} header p{{margin:0;max-width:640px;line-height:1.5;color:#4A574D}}
section{{display:grid;grid-template-columns:340px 1fr;gap:40px;background:#fff;border-radius:24px;padding:32px;margin-bottom:24px;box-shadow:0 2px 10px #0001}}
.big svg{{width:340px;height:340px;filter:drop-shadow(0 10px 20px #0002)}}
h2{{margin:4px 0 12px;font-size:24px}} h2 span{{display:inline-grid;place-items:center;width:34px;height:34px;border-radius:50%;background:{GREEN};color:#fff;margin-inline-end:12px;font-size:17px}}
p{{line-height:1.55;max-width:600px}}
@media(max-width:760px){{body{{padding:20px}}section{{grid-template-columns:1fr;padding:20px}}.big svg{{width:100%;height:auto}}header{{flex-direction:column;align-items:start}}}} .sizes{{display:flex;gap:26px;align-items:end;margin:22px 0}}
figure{{margin:0;text-align:center}} figcaption{{font-size:12px;color:#7A857C;margin-top:6px}}
.lockup{{display:inline-flex;align-items:center;gap:16px;background:{GREEN};padding:14px 26px 14px 14px;border-radius:18px}}
.lockup b{{font-family:{FONT};font-weight:800;font-size:44px;color:{CREAM}}}
.palette{{display:flex;gap:10px;margin-top:8px}} .palette i{{width:44px;height:44px;border-radius:10px;display:block}}
</style></head><body><header><img src="reference.jpg" alt="référence"><div><h1>Al-Qadhiya — trois pistes de logo</h1>
<p>Inspiration : la koffa tressée de la photo, ses deux anses et les légumes du marché. Palette commune : vert olive, paille, rouge de la bande, tomate.</p>
<div class="palette">{"".join(f'<i style="background:{c}"></i>' for c in (GREEN, STRAW, STRAW_D, RED, TOMATO, LEAF, CARROT, CREAM))}</div></div></header>
{cards}</body></html>'''
    open("index.html", "w").write(html)
