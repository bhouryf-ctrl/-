"""Logo « Sticker pop » décliné avec plusieurs polices pour le nom."""
from make_logos import svg
from make_young import koffa, sparkle, grad, INK

FONTS = [
    # (fichier/famille, nom affiché, graisse, taille, ligne de base, description)
    ("Lalezar", "Lalezar (actuelle)", 400, 112, 718, "Très grasse et compacte, typée affiche. La police de la version actuelle, pour comparer."),
    ("Marhey", "Marhey", 700, 96, 716, "Ronde, joueuse, comme écrite au feutre. La plus « jeune » et la plus amicale."),
    ("Lemonada", "Lemonada", 700, 78, 712, "Arrondie et pleine, très lisible, avec un côté bonbon qui va bien avec la koffa."),
    ("BalooBhaijaan2", "Baloo Bhaijaan 2", 800, 92, 716, "Ronde et douce, ton chaleureux d'application grand public."),
    ("ReemKufiFun", "Reem Kufi Fun", 700, 84, 714, "Kufi géométrique avec des touches ludiques : plus graphique et branché."),
    ("Changa", "Changa", 800, 92, 716, "Géométrique et carrée, moderne et sportive ; la plus « tech »."),
    ("Rakkas", "Rakkas", 400, 104, 718, "Calligraphique et contrastée, un clin d'œil aux enseignes des souks."),
    ("ArefRuqaa", "Aref Ruqaa", 700, 92, 712, "Écriture ruqaa, celle de la main et des affiches populaires : authentique et chaleureuse."),
]

def logo(font, weight, size, y):
    return (f'<defs>{grad("g1", "#D7F55A", "#27C27A")}</defs><rect width="1024" height="1024" rx="228" fill="url(#g1)"/>'
            + sparkle(170, 220, 46, "#fff") + sparkle(868, 180, 32, "#FFE14D") + sparkle(880, 760, 26, "#fff")
            + koffa(straw="#FFD77A", straw_d="#E8A93F", band="#FF3D5A", band_text=True, font=font,
                    outline=INK, tilt=-8, weight=weight, font_size=size, text_y=y))

if __name__ == "__main__":
    faces = "".join(f"@font-face{{font-family:{f};src:url({f}.ttf)}}" for f, *_ in FONTS) + "@font-face{font-family:NotoSansArabic;src:url(NotoSansArabic.ttf)}"
    cards = ""
    for i, (f, name, w, s, y, desc) in enumerate(FONTS, 1):
        body = logo(f, w, s, y).replace('id="body"', f'id="b{i}"').replace('url(#body)', f'url(#b{i})')
        cards += (f'<article><div class="icon">{svg(body)}</div><h2><span>{i}</span>{name}</h2>'
                  f'<div class="word" style="font-family:{f};font-weight:{w}">القضية</div><p>{desc}</p>'
                  f'<div class="small">{svg(body, 60)}{svg(body, 29)}</div></article>')
    html = f'''<!DOCTYPE html><html lang="fr"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Al-Qadhiya — choix de la police</title>
<meta name="claude:search" content="Comparaison de huit polices arabes pour le nom d'une application de courses, appliquées au même logo : une koffa tressée en style sticker sur fond vert citron. Chaque carte montre l'icône, le mot écrit en grand et l'icône en petite taille.">
<style>{faces}
body{{margin:0;padding:40px;background:#FFF8EF;font-family:system-ui,sans-serif;color:#1B2A22}}
h1{{margin:0 0 6px;font-size:30px}} header p{{margin:0 0 28px;color:#4A574D;max-width:720px;line-height:1.5}}
main{{display:grid;grid-template-columns:repeat(auto-fill,minmax(260px,1fr));gap:20px}}
article{{background:#fff;border-radius:24px;padding:20px;box-shadow:0 4px 18px #0000000f}}
.icon svg{{width:100%;height:auto;filter:drop-shadow(0 10px 18px #0003)}}
h2{{font-size:18px;margin:14px 0 4px;display:flex;align-items:center;gap:10px}} h2 span{{display:inline-grid;place-items:center;width:28px;height:28px;border-radius:50%;background:#FF3D5A;color:#fff;font-size:14px}}
.word{{font-size:56px;line-height:1.5;text-align:center;color:#1B2A22;direction:rtl}}
p{{font-size:14.5px;line-height:1.5;color:#3E4A41;margin:0 0 12px}} .small{{display:flex;gap:14px;align-items:end}}
@media(max-width:600px){{body{{padding:16px}}}}
</style></head><body><header><h1>Al-Qadhiya — quelle police pour le nom ?</h1>
<p>Le logo « Sticker pop » retenu, avec huit polices arabes pour القضية. Donne-moi le numéro de ta préférée (ou deux, et je les affine).</p></header>
<main>{cards}</main></body></html>'''
    open("index.html", "w").write(html)
