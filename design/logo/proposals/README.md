# القضية — nouvelles pistes de logo

Six pistes, toutes dessinées localement en SVG (formes simples, 3 couleurs au maximum, fond compris), à partir de la palette de l'application (`lib/core/theme/app_theme.dart`).

- **Planche comparative :** `planche.png`. Elle montre chaque icône en 240 px, en 48 px et en 24 px, sur fond clair et sur fond sombre, puis la variante horizontale sur les deux fonds.
- **Fichiers par piste :** `N_nom_icon.svg` (icône 1024, sans texte), `N_nom_icon_1024.png`, `N_nom_icon_96.png` (test de lisibilité), `N_nom_horizontal.svg` / `.png` (icône + nom « القضية » en noir encre `#16201B`).
- **Régénérer :** `python3 make_proposals.py && node render.js`. Les variantes horizontales chargent les polices déjà présentes dans `design/logo/` (`../Police.ttf`), avec un repli sur `Noto Kufi Arabic, sans-serif`. Pour un usage final, le texte devra être vectorisé.
- **Cadrage des icônes :** elles sont en carré plein, comme l'exigent les stores. iOS et Android appliquent eux-mêmes l'arrondi. Le motif reste dans la zone sûre centrale (~66 %) des icônes adaptatives Android.

## Critique du logo actuel (koffa + badge coche)

- **Lisibilité à 48 px :** faible. Le dessin compte une dizaine d'éléments : anse double, tomates avec reflets, carotte, brocoli, pointillés de tressage, bande corail, badge, étincelles, ombre portée. Il utilise environ 8 couleurs et des contours noirs épais. À 48 px, tout cela devient une tache jaune et rouge. Le badge vert, qui porte le sens « liste cochée », ne mesure plus que 6 à 7 px.
- **Silhouette :** large et irrégulière, avec beaucoup de blanc autour. Sur l'écran d'accueil, l'icône paraît plus petite que celles des autres applications et n'a pas de forme immédiatement reconnaissable.
- **Originalité :** la koffa est un bon ancrage tunisien. En revanche, le style « sticker illustré » est très répandu dans les applications de courses et de recettes, et le panier rempli de légumes est un code générique du secteur.
- **Cohérence avec le ton :** chaleureux, oui, mais plus « fête du marché » que « tranquille et cosy ». Le badge coche, posé de côté, peut aussi évoquer une validation ou un contrôle, ce qui n'est pas ce que l'application veut dire.
- **Ce qu'on garde :** la koffa, le vert de l'application, la paille et le corail comme couleurs d'accent.

## Les pistes

### 1 · Koffa géométrique
- **Idée :** la koffa réduite à l'essentiel, c'est-à-dire un trapèze, une anse en arc, un rebord et une seule bande corail, la rayure typique des couffins.
- **Pourquoi c'est cosy :** l'objet du quotidien que tout le monde a à la maison, sans les légumes ni le badge. C'est la continuité directe du logo actuel, en version plus calme.
- **Couleurs :** vert `#17A061` (fond), paille `#F5B83D`, corail `#FF3D5A`. Police du nom : Lemonada.
- **Points forts :** lecture immédiate (« panier, courses ») même à 24 px. Transition douce pour les utilisateurs actuels. Très facile à décliner (splash, notifications).
- **Risques :** reste proche de l'icône générique « panier / seau » des applications de e-commerce. À 24 px, la forme peut évoquer un seau. L'anse doit rester bien ronde.

### 2 · Monogramme ق
- **Idée :** la lettre ق (initiale de القضية) dessinée d'un seul trait épais. Sa panse forme un bol, ou un panier, et ses deux points sont deux pastilles paille, le couple, côte à côte.
- **Pourquoi c'est cosy :** les deux points identiques, posés ensemble au-dessus de la lettre, racontent « nous deux » sans rien dire. Le trait rond et crème est doux.
- **Couleurs :** vert `#17A061` (fond), crème `#FFF6E9`, paille `#F5B83D`. Police du nom : Changa.
- **Points forts :** silhouette très forte et unique sur un écran d'accueil arabe. Propriétaire, car c'est une lettre et non un pictogramme du secteur. Excellent en 48 et en 24 px. Se marie bien avec un nom écrit en kufi géométrique.
- **Risques :** ne dit pas « courses » à lui seul, puisque le sens vient du nom. Il faut affiner la jonction entre la tête et la queue (travail de calligraphe), et vérifier que la lettre ne se lit pas comme un ف ou un 9.

### 3 · Panier-cœur
- **Idée :** un cœur dont le haut est formé par deux anses, une pour chacun, et le bas par une koffa tressée en paille.
- **Pourquoi c'est cosy :** l'image la plus explicite du « couple qui fait les courses ensemble ». Le fond crème est chaud, sans aucun signe de contrôle.
- **Couleurs :** crème `#FFF6E9` (fond), vert foncé `#0E7A49`, paille `#F5B83D`. Police du nom : Baloo Bhaijaan 2.
- **Points forts :** émotion immédiate. Le fond clair se distingue sur un écran d'accueil où dominent les fonds saturés.
- **Risques :** le cœur est un symbole très utilisé (rencontres, santé, dons). Les lignes de tressage disparaissent sous 48 px et il ne reste alors qu'un cœur rayé. Le ton peut paraître un peu mièvre.

### 4 · Sac-bulle
- **Idée :** une bulle de discussion surmontée d'une anse de cabas, avec une coche au centre. « On se parle, et la liste est faite. »
- **Pourquoi c'est cosy :** l'application est une conversation tranquille entre deux personnes (remplacements proposés, liste partagée). La coche est intégrée au message ; ce n'est plus un tampon de contrôle.
- **Couleurs :** vert `#17A061` (fond), blanc `#FFFFFF`, vert foncé `#0E7A49`. Police du nom : Playpen Sans Arabic.
- **Points forts :** résume les trois fonctions clés (partage, courses, cocher). Très lisible à toutes les tailles, avec un fort contraste.
- **Risques :** les codes « bulle verte » et « coche » rappellent les messageries et les listes de tâches. Il y a un risque de confusion ou de ressemblance avec des applications existantes, et l'identité tunisienne est absente.

### 5 · Khatem
- **Idée :** l'étoile à huit branches des zelliges et des céramiques de Nabeul (deux carrés croisés à angles adoucis), avec au cœur un médaillon crème et une coche.
- **Pourquoi c'est cosy :** le motif qu'on retrouve sur les carreaux de la cuisine et de la maison familiale. Il est chaleureux, patrimonial, sans folklore appuyé.
- **Couleurs :** vert foncé `#0E7A49` (fond), paille `#F5B83D`, crème `#FFF6E9`. Police du nom : Lalezar.
- **Points forts :** silhouette nette et rare, et un ancrage culturel fort. L'étoile se décline très bien en motif de fond (splash, écrans vides).
- **Risques :** une étoile avec une coche ressemble à un badge « vérifié » ou « certifié », donc à une connotation de contrôle, à l'opposé du ton voulu. On n'y lit pas « courses ». Il faudrait sans doute remplacer la coche par une petite koffa ou un fruit.

### 6 · Typographique ـية
- **Idée :** on part de la fin du mot القضية. La panse du ي et les points de la ة deviennent un bol (une koffa vue de face) qui porte trois fruits ronds. Lu autrement, c'est aussi un visage souriant.
- **Pourquoi c'est cosy :** c'est la piste la plus douce : un sourire et un petit tas de fruits sur un fond crème. Elle évoque la cuisine et le « on a tout ce qu'il faut ».
- **Couleurs :** crème `#FFF6E9` (fond), vert foncé `#0E7A49`, corail `#FF3D5A`. Police du nom : Marhey.
- **Points forts :** très simple, mémorable, et lisible jusqu'à 24 px. Elle naît de l'écriture arabe sans être une lettre littérale. La variante horizontale peut faire écho aux points du mot.
- **Risques :** le smiley rappelle des applications de bien-être ou d'humeur. Le lien avec le mot ـية ne se voit pas sans explication. Les trois points corail peuvent passer pour des cerises ou une notification.

## Recommandation

**Favori n° 1 : la piste 2, monogramme ق.** C'est la seule piste à la fois propriétaire, lisible à 24 px et porteuse du récit du couple, grâce aux deux points ensemble au-dessus du panier. Elle ancre l'application dans l'écriture arabe et la derja sans cliché du secteur, garde le vert de l'application (continuité avec l'interface) et reste neutre et calme, sans rien qui « contrôle ». Le nom en dessous ou à côté apporte le sens « courses ». Avant de la finaliser, il faut retravailler le tracé de la tête avec un calligraphe et tester qu'elle se lit bien comme un ق auprès de lecteurs tunisiens.

**Favori n° 2 : la piste 1, koffa géométrique.** C'est le choix le plus sûr : il reprend l'âme du logo actuel (koffa, bande corail) en le rendant lisible et calme. C'est la bonne option si l'on veut éviter toute rupture pour les utilisateurs actuels, ou si le test de lecture du ق n'est pas concluant.

**Piste hybride à explorer :** dessiner la panse du ق de la piste 2 avec la bande corail de la koffa de la piste 1. On obtient alors une lettre qui est aussi, visiblement, un couffin.

**À écarter :** la piste 5 (connotation de badge « vérifié », contraire au ton) et la piste 4 (trop proche des codes des messageries).
