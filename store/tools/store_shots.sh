#!/usr/bin/env bash
# Régénère les captures des stores dans store/screenshots/{ios,android}.
# Usage : store/tools/store_shots.sh   (depuis la racine du projet)
set -e
cd "$(dirname "$0")/../.."
cp store/tools/store_shots_test.dart test/zz_store_shots_test.dart
trap 'rm -f test/zz_store_shots_test.dart' EXIT
# iPhone 6,9" : 1290 x 2796 ; Android téléphone : 1080 x 2160 (2:1).
for spec in "ios 1290 2796 3" "android 1080 2160 2.625"; do
  set -- $spec
  mkdir -p "store/screenshots/$1"
  SHOTS="store/screenshots/$1" W=$2 H=$3 DPR=$4 flutter test test/zz_store_shots_test.dart
done
# Les stores refusent parfois les PNG avec transparence : on aplatit en RGB.
python3 - <<'PY'
import glob
from PIL import Image
for f in glob.glob('store/screenshots/*/*.png'):
    im = Image.open(f)
    if im.mode != 'RGB':
        im.convert('RGB').save(f, optimize=True)
PY
