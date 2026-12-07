"""Logo final + coche (« c'est une checklist ») : deux variantes à comparer."""
from make_final import final
from make_logos import svg

INK = "#1B2A22"


def badge(cx, cy, r=92, rot=-8):
    """A : pastille verte avec une coche blanche, posée sur le bord de la koffa."""
    return (
        f'<g transform="rotate({rot} {cx} {cy})">'
        f'<circle cx="{cx + 6}" cy="{cy + 10}" r="{r}" fill="#000" opacity=".14"/>'
        f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#27C27A" stroke="{INK}" stroke-width="16"/>'
        f'<path d="M{cx - r * .45} {cy + r * .02} L{cx - r * .12} {cy + r * .34} L{cx + r * .5} {cy - r * .32}" '
        f'stroke="{INK}" stroke-width="44" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
        f'<path d="M{cx - r * .45} {cy + r * .02} L{cx - r * .12} {cy + r * .34} L{cx + r * .5} {cy - r * .32}" '
        f'stroke="#fff" stroke-width="24" fill="none" stroke-linecap="round" stroke-linejoin="round"/>'
        '</g>'
    )


def ticket(x, y, rot=10):
    """B : petite liste accrochée à la anse, deux lignes cochées et une à cocher."""
    w, h = 190, 236
    rows = ""
    for i, done in enumerate([True, True, False]):
        ry = y + 58 + i * 58
        box = f'<rect x="{x + 26}" y="{ry - 20}" width="40" height="40" rx="10" fill="#fff" stroke="{INK}" stroke-width="9"/>'
        tick = (f'<path d="M{x + 32} {ry} l12 12 l26 -30" stroke="#27C27A" stroke-width="14" fill="none" '
                f'stroke-linecap="round" stroke-linejoin="round"/>') if done else ""
        line = f'<path d="M{x + 86} {ry} H{x + w - 26}" stroke="{"#B9C4BD" if done else INK}" stroke-width="12" stroke-linecap="round"/>'
        rows += box + tick + line
    return (
        f'<g transform="rotate({rot} {x + w / 2} {y})">'
        f'<path d="M{x + w / 2} {y - 46} V{y}" stroke="{INK}" stroke-width="10" stroke-linecap="round"/>'
        f'<rect x="{x + 6}" y="{y + 8}" width="{w}" height="{h}" rx="22" fill="#000" opacity=".14"/>'
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="22" fill="#fff" stroke="{INK}" stroke-width="14"/>'
        f'<circle cx="{x + w / 2}" cy="{y - 4}" r="12" fill="#FFE14D" stroke="{INK}" stroke-width="8"/>'
        f'{rows}</g>'
    )


def with_extra(extra, square=False):
    body = final(square)
    # Les étincelles du coin haut droit laissent la place à la coche.
    body = body.replace('<path d="M868 148 Q868 180 900 180 Q868 180 868 212 Q868 180 836 180 Q868 180 868 148 Z" fill="#27C27A"/>', "")
    body = body.replace('<path d="M868 148 Q868 180 900 180 Q868 180 868 212 Q868 180 836 180 Q868 180 868 148 Z" fill="#FFE14D"/>', "")
    # Le nom « القضية » en noir (demande du porteur de projet).
    body = body.replace('fill="#fff">القضية</text>', f'fill="{INK}">القضية</text>')
    return body + extra


STYLE = "<style>@font-face{font-family:Rakkas;src:url(Rakkas.ttf)}</style>"

if __name__ == "__main__":
    for name, extra in {"a": badge(790, 520), "b": ticket(744, 250)}.items():
        open(f"logo_check_{name}.svg", "w").write(svg(STYLE + with_extra(extra)))
        open(f"logo_check_{name}_square.svg", "w").write(svg(STYLE + with_extra(extra, square=True)))


def icon_body(transparent=False):
    """Icône du téléphone : logo A sans le nom (illisible en petit), sans étincelles."""
    body = with_extra(badge(790, 520), square=True)
    import re
    body = re.sub(r'<text [^>]*>[^<]*</text>', '', body)
    body = re.sub(r'<path d="M(170 174|880 734)[^"]*" fill="#[0-9A-F]+"/>', '', body)
    if transparent:
        body = body.replace('<rect width="1024" height="1024" fill="#FFFFFF"/>', '')
    return body


def write_icons():
    open("icon_a.svg", "w").write(svg(STYLE + icon_body()))
    # Avant-plan de l'icône adaptative Android : dans la zone sûre (66 % du centre).
    fg = icon_body(transparent=True)
    open("icon_a_foreground.svg", "w").write(
        svg(f'<g transform="translate(512 512) scale(0.62) translate(-512 -540)">{fg}</g>'))


if __name__ == "__main__":
    write_icons()
