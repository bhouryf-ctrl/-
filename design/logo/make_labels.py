"""Quatre traitements créatifs du nom sur la koffa « Sticker pop » (fond blanc)."""
from make_logos import svg
from make_young import koffa, sparkle, INK

RED, CREAM, STRAW, STRAW_D = "#FF3D5A", "#FFF6E6", "#FFD77A", "#E8A93F"
OL = f'stroke="{INK}" stroke-width="16" stroke-linejoin="round"'

def base(band=None, tilt=-8):
    return ('<rect width="1024" height="1024" rx="228" fill="#FFFFFF"/>'
            + sparkle(150, 200, 40, "#27C27A") + sparkle(880, 170, 30, "#FFC93C") + sparkle(120, 760, 24, RED)
            + koffa(straw=STRAW, straw_d=STRAW_D, band=band, band_text=False, font="", outline=INK, tilt=tilt))

def tag():
    """Étiquette suspendue à l'anse par une ficelle."""
    return (base() +
        f'<path d="M706 300 C 900 250, 800 520, 639 600" stroke="{INK}" stroke-width="13" fill="none" stroke-linecap="round"/>'
        f'<g transform="rotate(14 790 640)">'
        f'<path d="M640 560 H900 Q930 560 930 590 V700 Q930 730 900 730 H640 L590 645 Z" fill="{CREAM}" {OL}/>'
        f'<circle cx="636" cy="645" r="14" fill="#fff" stroke="{INK}" stroke-width="8"/>'
        f'<text x="778" y="688" text-anchor="middle" font-family="Marhey" font-weight="700" font-size="80" fill="{RED}">القضية</text></g>')

def ribbon():
    """Ruban courbé à pans repliés, le nom suit la courbe."""
    return (base() +
        f'<g transform="rotate(-8 512 600)">'
        f'<path d="M96 690 L160 676 L170 780 L110 800 L140 742 Z" fill="#C92440" {OL}/>'
        f'<path d="M928 690 L864 676 L854 780 L914 800 L884 742 Z" fill="#C92440" {OL}/>'
        f'<path d="M150 650 Q512 560 874 650 L874 760 Q512 670 150 760 Z" fill="{RED}" {OL}/>'
        f'<path id="arc" d="M170 735 Q512 642 854 735" fill="none"/>'
        f'<text font-family="Lemonada" font-weight="700" font-size="86" fill="#fff">'
        f'<textPath href="#arc" startOffset="50%" text-anchor="middle">القضية</textPath></text></g>')

def patch():
    """Écusson rond cousu sur la koffa."""
    return (base() +
        f'<g transform="rotate(-8 512 600)">'
        f'<circle cx="512" cy="712" r="150" fill="{RED}" {OL}/>'
        f'<circle cx="512" cy="712" r="124" fill="none" stroke="#fff" stroke-width="7" stroke-dasharray="16 12" stroke-linecap="round"/>'
        f'<text x="512" y="738" text-anchor="middle" font-family="BadeenDisplay" font-size="64" fill="#fff">القضية</text></g>')

def bubble():
    """La koffa « parle » : le nom dans une bulle."""
    return (base() +
        f'<g transform="rotate(6 760 220)">'
        f'<path d="M590 120 H900 Q950 120 950 170 V270 Q950 320 900 320 H760 L700 380 L712 320 H590 Q540 320 540 270 V170 Q540 120 590 120 Z" fill="#fff" {OL}/>'
        f'<text x="745" y="262" text-anchor="middle" font-family="PlaypenSansArabic" font-weight="800" font-size="88" fill="{RED}">القضية</text></g>')

CONCEPTS = [
    ("tag", "L'étiquette suspendue", tag, "Marhey",
     "Le nom est écrit sur une étiquette en carton, accrochée à l'anse par une ficelle, comme une étiquette de cadeau ou de marché. Police Marhey, qui ressemble à une écriture au feutre."),
    ("ribbon", "Le ruban", ribbon, "Lemonada",
     "Un ruban rouge entoure la koffa, avec deux pans repliés, et le nom suit la courbe du ruban. Police Lemonada, ronde et douce comme un bonbon."),
    ("patch", "L'écusson cousu", patch, "Badeen Display",
     "Un écusson rond cousu sur la koffa, avec des points de couture blancs. Le côté fait main est assumé. Police Badeen Display, originale et pleine de caractère."),
    ("bubble", "La bulle", bubble, "Playpen Sans Arabic",
     "La koffa « parle » : le nom sort dans une bulle de BD. C'est la plus fun et la plus jeune, et le nom reste très lisible. Police Playpen Sans Arabic, manuscrite et joueuse."),
]
FACES = ["Marhey", "Lemonada", "BadeenDisplay", "PlaypenSansArabic", "NotoSansArabic"]

if __name__ == "__main__":
    style = "".join(f"@font-face{{font-family:{f};src:url({f}.ttf)}}" for f in FACES)
    cards = ""
    for i, (key, name, fn, font, desc) in enumerate(CONCEPTS, 1):
        body = fn().replace('id="body"', f'id="b{key}"').replace('url(#body)', f'url(#b{key})').replace('id="arc"', f'id="arc{key}"').replace('href="#arc"', f'href="#arc{key}"')
        open(f"logo_{key}.svg", "w").write(svg(f"<style>{style}</style>" + fn()))
        cards += (f'<article><div class="icon">{svg(body)}</div><h2><span>{i}</span>{name}</h2>'
                  f'<p class="font">Police : {font}</p><p>{desc}</p>'
                  f'<div class="small">{svg(body, 60)}{svg(body, 29)}</div></article>')
    html = f'''<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Al-Qadhiya — le nom sur la koffa</title>
<meta name="claude:search" content="Quatre façons créatives de poser le nom arabe d'une application de courses sur un logo de koffa tressée en style sticker, sur fond blanc : étiquette suspendue, ruban courbé, écusson cousu et bulle de bande dessinée, chacune avec une police arabe ronde et ludique.">
<style>{style}
body{{margin:0;padding:40px;background:#FFF8EF;font-family:system-ui,sans-serif;color:#1B2A22}}
h1{{margin:0 0 6px;font-size:30px}} header p{{margin:0 0 28px;color:#4A574D;max-width:760px;line-height:1.5}}
main{{display:grid;grid-template-columns:repeat(auto-fill,minmax(270px,1fr));gap:20px}}
article{{background:#fff;border-radius:24px;padding:20px;box-shadow:0 4px 18px #0000000f}}
.icon svg{{width:100%;height:auto;filter:drop-shadow(0 10px 22px #0002)}}
h2{{font-size:19px;margin:14px 0 2px;display:flex;align-items:center;gap:10px}} h2 span{{display:inline-grid;place-items:center;width:28px;height:28px;border-radius:50%;background:#FF3D5A;color:#fff;font-size:14px}}
.font{{color:#C92440;font-weight:600;font-size:14px;margin:0 0 8px}} p{{font-size:14.5px;line-height:1.5;color:#3E4A41;margin:0 0 12px}}
.small{{display:flex;gap:14px;align-items:end}} .small svg{{filter:drop-shadow(0 2px 4px #0002)}}
nav a{{color:#1B7A4F;margin-inline-end:18px}}
@media(max-width:600px){{body{{padding:16px}}}}
</style></head><body><header><h1>Al-Qadhiya — quatre façons de poser le nom</h1>
<p>On garde la koffa « Sticker pop » sur fond blanc, et on remplace la bande par quelque chose de plus créatif, avec des polices plus sympas. Donne-moi le numéro qui te plaît, ou une combinaison, par exemple « l'étiquette avec la police de la bulle ».</p>
<nav><a href="rakkas.html">Version précédente (bande + Rakkas)</a><a href="fonts.html">Comparaison des polices</a></nav><br></header>
<main>{cards}</main></body></html>'''
    open("labels.html", "w").write(html)
