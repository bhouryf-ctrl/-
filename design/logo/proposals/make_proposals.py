"""Nouvelles pistes de logo pour « القضية » : icônes 1024 et variantes horizontales.

Usage : python3 make_proposals.py  (écrit les SVG dans ce dossier)
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))

GREEN = "#17A061"
GREEN_DK = "#0E7A49"
STRAW = "#F5B83D"
CORAL = "#FF3D5A"
CREAM = "#FFF6E9"
WHITE = "#FFFFFF"
INK = "#16201B"


def koffa():
    """1. Koffa géométrique : un trapèze, une anse, une bande corail."""
    body = "M250 498 H774 L716 806 Q708 846 668 846 H356 Q316 846 308 806 Z"
    return GREEN, f"""
<defs><clipPath id="k1"><path d="{body}"/></clipPath></defs>
<path d="M338 452 C338 196 686 196 686 452" fill="none" stroke="{STRAW}" stroke-width="64" stroke-linecap="round"/>
<path d="{body}" fill="{STRAW}"/>
<rect x="200" y="606" width="624" height="84" fill="{CORAL}" clip-path="url(#k1)"/>
<rect x="212" y="410" width="600" height="72" rx="36" fill="{STRAW}"/>
"""


def qaf():
    """2. Monogramme ق : la panse devient un panier, les deux points sont le couple."""
    return GREEN, f"""
<path d="M732 456 C744 712 626 830 486 830 C356 830 262 744 262 612"
      fill="none" stroke="{CREAM}" stroke-width="96" stroke-linecap="round"/>
<circle cx="634" cy="456" r="98" fill="none" stroke="{CREAM}" stroke-width="88"/>
<circle cx="560" cy="236" r="62" fill="{STRAW}"/>
<circle cx="712" cy="236" r="62" fill="{STRAW}"/>
"""


HEART = ("M512 852 C316 724 190 600 190 436 C190 316 278 232 384 232 C446 232 492 266 512 312 "
         "C532 266 578 232 640 232 C746 232 834 316 834 436 C834 600 708 724 512 852 Z")


def heart():
    """3. Panier-cœur : le haut du cœur, ce sont deux anses ; le bas, une koffa tressée."""
    return CREAM, f"""
<defs><clipPath id="h3"><path d="{HEART}"/></clipPath></defs>
<g clip-path="url(#h3)">
  <rect x="150" y="500" width="724" height="400" fill="{STRAW}"/>
  <path d="M150 616 H874 M150 714 H874" stroke="{CREAM}" stroke-width="24"/>
</g>
<path d="{HEART}" fill="none" stroke="{GREEN_DK}" stroke-width="60" stroke-linejoin="round"/>
<path d="M196 500 H828" stroke="{GREEN_DK}" stroke-width="56" stroke-linecap="round"/>
"""


def bubble():
    """4. Sac-bulle : une bulle de discussion avec une anse de cabas, et une coche."""
    return GREEN, f"""
<path d="M404 372 V316 C404 186 620 186 620 316 V372" fill="none" stroke="{WHITE}" stroke-width="58" stroke-linecap="round"/>
<path d="M352 352 H672 Q792 352 792 472 V652 Q792 772 672 772 H430 L300 860 L322 760 Q232 736 232 640 V472 Q232 352 352 352 Z" fill="{WHITE}"/>
<path d="M382 572 L470 658 L646 478" fill="none" stroke="{GREEN_DK}" stroke-width="72" stroke-linecap="round" stroke-linejoin="round"/>
"""


def khatem():
    """5. Khatem (étoile à huit branches des zelliges tunisiens) avec une coche au cœur."""
    sq = '<rect x="262" y="262" width="500" height="500" rx="56" fill="{c}"{t}/>'
    return GREEN_DK, (
        sq.format(c=STRAW, t="") +
        sq.format(c=STRAW, t=' transform="rotate(45 512 512)"') +
        f'<circle cx="512" cy="512" r="186" fill="{CREAM}"/>'
        f'<path d="M424 516 L488 580 L608 456" fill="none" stroke="{GREEN_DK}" stroke-width="58" '
        'stroke-linecap="round" stroke-linejoin="round"/>'
    )


def bowl():
    """6. Typographique : la panse et les points de la fin du mot (ـية) deviennent un bol de fruits."""
    return CREAM, f"""
<path d="M232 520 C232 812 792 812 792 520" fill="none" stroke="{GREEN_DK}" stroke-width="96" stroke-linecap="round"/>
<circle cx="426" cy="478" r="78" fill="{CORAL}"/>
<circle cx="598" cy="478" r="78" fill="{CORAL}"/>
<circle cx="512" cy="318" r="78" fill="{CORAL}"/>
"""


PISTES = [
    ("1_koffa", koffa, "Lemonada", "Lemonada.ttf", 600),
    ("2_qaf", qaf, "Changa", "Changa.ttf", 600),
    ("3_coeur", heart, "BalooBhaijaan2", "BalooBhaijaan2.ttf", 700),
    ("4_bulle", bubble, "PlaypenSansArabic", "PlaypenSansArabic.ttf", 600),
    ("5_khatem", khatem, "Lalezar", "Lalezar.ttf", 400),
    ("6_typo", bowl, "Marhey", "Marhey.ttf", 600),
]


def icon_svg(bg, mark):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024">'
            f'<rect width="1024" height="1024" fill="{bg}"/>{mark}</svg>\n')


def lockup_svg(bg, mark, family, ttf, weight):
    """Variante horizontale (lecture de droite à gauche) : l'icône à droite, le nom à gauche."""
    size = 250 if family == "Lemonada" else 330  # Lemonada est très large
    return (
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2200 1024">'
        f'<style>@font-face{{font-family:"{family}";src:url("../{ttf}")}}</style>'
        '<defs><clipPath id="tile"><rect width="1024" height="1024" rx="230"/></clipPath></defs>'
        '<g transform="translate(1356 212) scale(0.586)"><g clip-path="url(#tile)">'
        f'<rect width="1024" height="1024" fill="{bg}"/>{mark}</g></g>'
        f'<text x="690" y="660" text-anchor="middle" direction="rtl" font-size="{size}" font-weight="{weight}" '
        f'font-family="{family}, Noto Kufi Arabic, sans-serif" fill="{INK}">القضية</text>'
        '</svg>\n'
    )


if __name__ == "__main__":
    for name, fn, family, ttf, weight in PISTES:
        bg, mark = fn()
        open(os.path.join(HERE, f"{name}_icon.svg"), "w").write(icon_svg(bg, mark))
        open(os.path.join(HERE, f"{name}_horizontal.svg"), "w").write(lockup_svg(bg, mark, family, ttf, weight))
    print("ok")
