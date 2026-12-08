# Montage de la vidéo démo

1. Captures : workflow « Captures démo » (test/demo/demo_shots_test.dart) → test/demo/shots/.
2. Voix off : demo/audio/coral (voix utilisée) et demo/audio/ash (voix masculine de rechange).
3. Copier dans un dossier de travail : stage.html, scenes.js, render.py, music.py, timeline.json,
   assets/fonts/*.ttf → fonts/, assets/brand/logo.png → brand/, test/demo/shots/*.png → shots/.
4. `python3 render.py video` rend une vidéo par scène (Playwright + ffmpeg, 1080 x 1920, 30 i/s),
   puis assemblage, voix (0,15 s après le début de chaque scène), sons de l'appli et musique.
