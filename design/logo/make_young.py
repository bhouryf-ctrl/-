"""Variantes « jeunes » de la piste 1 (la koffa du marché)."""
INK = "#1B2A22"

def koffa(*, straw, straw_d, band, band_text, font, text_col="#fff", outline=None,
          handles="cross", produce=True, tilt=0, shadow=True, tomato="#FF4B3E",
          leaf="#3FBF5A", carrot="#FF9A1F", font_size=104, text_y=708, weight=800):
    ol = f'stroke="{outline}" stroke-width="16" stroke-linejoin="round" stroke-linecap="round"' if outline else ""
    body_d = "M176 530 H848 Q842 770 726 860 Q700 880 660 880 H364 Q324 880 298 860 Q182 770 176 530 Z"
    out = [f'<defs><clipPath id="body"><path d="{body_d}"/></clipPath></defs>']
    g = []
    if shadow:
        out.append(f'<ellipse cx="512" cy="905" rx="300" ry="34" fill="#000" opacity=".16"/>')
    if produce:
        po = ol or ""
        g += [
            # persil
            *[f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}" {po}/>' for x, y, r, c in
              ((262, 470, 64, leaf), (318, 410, 66, "#2FA44B"), (230, 410, 48, "#2FA44B"))],
            # carotte
            f'<g transform="rotate(24 720 330)"><path d="M708 330 q-20 -60 0 -96 M726 330 q14 -70 46 -86" stroke="{leaf}" stroke-width="22" fill="none" stroke-linecap="round"/>'
            f'<path d="M688 330 Q720 316 752 330 L726 560 Q720 572 714 560 Z" fill="{carrot}" {po}/></g>',
            # tomates
            *[f'<circle cx="{x}" cy="{y}" r="{r}" fill="{tomato}" {po}/>'
              f'<ellipse cx="{x-r*.38}" cy="{y-r*.36}" rx="{r*.2}" ry="{r*.12}" fill="#fff" opacity=".7" transform="rotate(-35 {x-r*.38} {y-r*.36})"/>'
              f'<path d="M{x} {y-r*.92} l-24 -12 l20 0 l4 -20 l4 20 l20 0 z" fill="{leaf}" stroke="{leaf}" stroke-width="6" stroke-linejoin="round"/>'
              for x, y, r in ((430, 476, 92), (586, 470, 82))],
        ]
    g.append(f'<path d="{body_d}" fill="{straw}" {ol}/>')
    rows = "".join(f'<path d="M150 {y} H874" stroke="{straw_d}" stroke-width="11" stroke-dasharray="30 16" stroke-linecap="round" opacity=".8"/>'
                   for y in (618, 760, 820))
    band_rect = f'<rect x="150" y="648" width="724" height="84" fill="{band}"/>' if band else ""
    if not band:
        rows += "".join(f'<path d="M150 {y} H874" stroke="{straw_d}" stroke-width="11" stroke-dasharray="30 16" stroke-linecap="round" opacity=".8"/>' for y in (676, 718))
    g.append(f'<g clip-path="url(#body)">{rows}{band_rect}</g>')
    if outline:
        g.append(f'<path d="{body_d}" fill="none" {ol}/>')
    if band_text:
        g.append(f'<text x="512" y="{text_y}" text-anchor="middle" font-family="{font}" font-weight="{weight}" '
                 f'font-size="{font_size}" fill="{text_col}">القضية</text>')
    g.append(f'<rect x="150" y="500" width="724" height="64" rx="32" fill="{straw_d}" {ol}/>')
    hw = 40
    if handles == "cross":
        for d in ("M296 520 C296 210 650 190 700 520", "M324 520 C374 190 728 210 728 520"):
            if outline:
                g.append(f'<path d="{d}" stroke="{outline}" stroke-width="{hw+28}" fill="none" stroke-linecap="round"/>')
            g.append(f'<path d="{d}" stroke="{straw}" stroke-width="{hw}" fill="none" stroke-linecap="round"/>')
    else:  # coeur
        d = "M512 520 C330 420 300 190 512 290 C724 190 694 420 512 520"
        if outline:
            g.append(f'<path d="{d}" stroke="{outline}" stroke-width="{hw+28}" fill="none" stroke-linejoin="round"/>')
        g.append(f'<path d="{d}" stroke="{straw}" stroke-width="{hw}" fill="none" stroke-linejoin="round"/>')
    out.append(f'<g transform="rotate({tilt} 512 600)">{"".join(g)}</g>')
    return "".join(out)

def sparkle(x, y, s, col):
    return (f'<path d="M{x} {y-s} Q{x} {y} {x+s} {y} Q{x} {y} {x} {y+s} Q{x} {y} {x-s} {y} Q{x} {y} {x} {y-s} Z" fill="{col}"/>')

def grad(id_, c1, c2, angle="0 0 1 1"):
    x1, y1, x2, y2 = angle.split()
    return f'<linearGradient id="{id_}" x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}"><stop offset="0" stop-color="{c1}"/><stop offset="1" stop-color="{c2}"/></linearGradient>'

def y1():
    """Sticker pop : contour encre, koffa inclinée, fond citron-vert, étincelles."""
    return (f'<defs>{grad("g1", "#D7F55A", "#27C27A")}</defs><rect width="1024" height="1024" rx="228" fill="url(#g1)"/>'
            + sparkle(170, 220, 46, "#fff") + sparkle(868, 180, 32, "#FFE14D") + sparkle(880, 760, 26, "#fff")
            + koffa(straw="#FFD77A", straw_d="#E8A93F", band="#FF3D5A", band_text=True, font="Lalezar",
                    outline=INK, tilt=-8, weight=400, font_size=112, text_y=718))

def y2():
    """Couple : les anses dessinent un cœur, fond corail dégradé, rendu doux."""
    return (f'<defs>{grad("g2", "#FF8A5B", "#FF3D7F")}</defs><rect width="1024" height="1024" rx="228" fill="url(#g2)"/>'
            + koffa(straw="#FFF1D6", straw_d="#F2C98A", band="#16865A", band_text=True, font="BalooBhaijaan2",
                    handles="heart", tomato="#FF4B3E", tilt=0, font_size=80, text_y=716, weight=800))

def y3():
    """Nuit : vert profond, koffa jaune soleil, bande corail, typo kufi ronde."""
    return (f'<rect width="1024" height="1024" rx="228" fill="#0E3B2C"/>'
            + sparkle(186, 196, 34, "#FFD84D") + sparkle(852, 230, 24, "#FF6A4D")
            + koffa(straw="#FFD84D", straw_d="#F2A81D", band="#FF5A47", band_text=True, font="ReemKufiFun",
                    text_col="#0E3B2C", handles="heart", tomato="#FF5A47", leaf="#5BE08A", carrot="#FF9A1F",
                    tilt=6, font_size=78, text_y=714, weight=700, shadow=False))

VARIANTS = [
    ("y1", "Sticker pop", y1, "Contour noir épais comme un sticker, koffa penchée qui « bouge », fond citron-vert lumineux, bande rose-rouge et typo Lalezar très affirmée. L'esprit des apps qu'on colle dans ses stories : énergique et fun."),
    ("y2", "La koffa du couple", y2, "Les deux anses dessinent un cœur : c'est la koffa qu'on porte à deux. Fond corail-rose dégradé, koffa crème, bande vert menthe et typo arrondie Baloo. Plus tendre et plus « couple », toujours très jeune."),
    ("y3", "Nuit au souk", y3, "Fond vert nuit profond, koffa jaune soleil, bande corail et typo kufi arrondie (Reem Kufi Fun). Contraste maximal, donc la plus lisible en petit, avec un côté graphique et branché."),
]

if __name__ == "__main__":
    from make_logos import svg
    fonts = "".join(f"@font-face{{font-family:{f};src:url({f}.ttf)}}" for f in ("BalooBhaijaan2", "Lalezar", "ReemKufiFun", "NotoSansArabic"))
    for key, _, fn, _ in VARIANTS:
        open(f"logo_{key}.svg", "w").write(svg(f"<style>{fonts}</style>" + fn()))
    cards = ""
    for i, (key, name, fn, text) in enumerate(VARIANTS, 1):
        body = fn().replace('id="body"', f'id="body{key}"').replace('url(#body)', f'url(#body{key})')
        phone = "".join(f'<div class="app">{svg(b, 64)}<span>{n}</span></div>' for b, n in (
            ('<rect width="1024" height="1024" rx="228" fill="#2E8BFF"/>', ""), (body, "القضية"),
            ('<rect width="1024" height="1024" rx="228" fill="#F4F4F4"/>', ""), ('<rect width="1024" height="1024" rx="228" fill="#25D366"/>', "")))
        cards += f'''<section><div class="big">{svg(body)}</div><div class="side"><h2><span>{i}</span>{name}</h2><p>{text}</p>
<div class="sizes">{"".join(f'<figure>{svg(body, s)}<figcaption>{s}px</figcaption></figure>' for s in (120, 60, 29))}
<div class="phone">{phone}</div></div></div></section>'''
    html = f'''<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Al-Qadhiya — logo, version jeune</title>
<meta name="claude:search" content="Planche de trois variantes jeunes et colorées d'un logo d'application de courses : une koffa tressée remplie de tomates, persil et carotte, avec le nom arabe sur une bande. Variantes sticker pop, anses en forme de cœur et version nuit, montrées en grand, aux tailles d'icône et sur un écran d'accueil.">
<style>{fonts}
body{{margin:0;padding:48px;background:#FFF8EF;font-family:system-ui,sans-serif;color:#1B2A22}}
h1{{margin:0 0 6px;font-size:30px}} header p{{margin:0 0 32px;color:#4A574D;max-width:720px;line-height:1.5}}
section{{display:grid;grid-template-columns:340px minmax(0,1fr);gap:40px;background:#fff;border-radius:28px;padding:32px;margin-bottom:24px;box-shadow:0 4px 18px #0000000f}}
.big svg{{width:340px;height:340px;filter:drop-shadow(0 14px 24px #0003)}}
h2{{margin:4px 0 12px;font-size:24px}} h2 span{{display:inline-grid;place-items:center;width:34px;height:34px;border-radius:50%;background:#FF3D5A;color:#fff;margin-inline-end:12px;font-size:17px}}
p{{line-height:1.55;max-width:600px}} .sizes{{display:flex;flex-wrap:wrap;gap:26px;align-items:end;margin-top:20px}}
figure{{margin:0;text-align:center}} figcaption{{font-size:12px;color:#7A857C;margin-top:6px}}
.phone{{display:flex;gap:18px;padding:20px 22px;border-radius:26px;background:linear-gradient(160deg,#3A2E5C,#1D4E63)}}
.app{{display:grid;justify-items:center;gap:6px}} .app span{{font:600 12px NotoSansArabic;color:#fff;min-height:16px}}
@media(max-width:760px){{body{{padding:20px}}section{{grid-template-columns:1fr;padding:20px}}.big svg{{width:100%;height:auto}}}}
</style></head><body><header><h1>Al-Qadhiya — la koffa, version jeune</h1>
<p>Évolution de la piste 1 pour un public jeune : couleurs vives, formes rondes et généreuses, un peu de mouvement, typographies arabes plus ludiques. À droite, l'icône sur un écran d'accueil, entre d'autres apps.</p></header>
{cards}<section style="display:block"><h2>Rappel : la piste 1 d'origine</h2><div class="sizes">{svg(open("logo_a.svg").read().split(">",1)[1].rsplit("</svg>",1)[0], 160)}</div></section></body></html>'''
    open("index.html", "w").write(html)
