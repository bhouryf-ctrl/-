"""Logo retenu : « Sticker pop » + nom en Rakkas."""
import sys
from make_logos import svg
from make_fonts import logo

SIZE, BASE = int(sys.argv[1]) if len(sys.argv) > 1 else 136, int(sys.argv[2]) if len(sys.argv) > 2 else 724

def final(square=False):
    body = logo("Rakkas", 400, SIZE, BASE)
    # Fond blanc ; étincelles aux couleurs de la marque pour rester visibles.
    body = (body.replace('fill="url(#g1)"', 'fill="#FFFFFF"')
                .replace('170 220 Q170', '170 220 Q170'))
    body = body.replace('fill="#fff"/><path d="M868', 'fill="#27C27A"/><path d="M868', 1)
    body = body.replace('Z" fill="#fff"/>', 'Z" fill="#FF3D5A"/>')
    return body.replace('rx="228" fill="#FFFFFF"', 'fill="#FFFFFF"') if square else body

if __name__ == "__main__":
    style = "<style>@font-face{font-family:Rakkas;src:url(Rakkas.ttf)}</style>"
    open("logo_final.svg", "w").write(svg(style + final()))
    open("logo_final_square.svg", "w").write(svg(style + final(square=True)))
