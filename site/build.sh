#!/usr/bin/env sh
# Commande de build du site statique Render (lancée depuis la racine du dépôt).
# Copie dans site/ les images et la politique de confidentialité, sans les dupliquer dans git.
set -e
cp assets/brand/logo.png site/logo.png
cp store/play_icon_512.png site/icon.png
mkdir -p site/screens
cp store/screenshots/android/*.png site/screens/
rm -rf site/privacy && cp -r store/privacy site/privacy
