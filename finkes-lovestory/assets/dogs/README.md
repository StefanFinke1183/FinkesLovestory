# Hunde (Smoky, Racker, Rocky)

Grundlage: **„Labrador Dog“** von **kenchoo**
(https://sketchfab.com/3d-models/labrador-dog-1f56cfbab07e4fe49b5d9e521c82073a),
basierend auf „Dog“ von **all of life** (https://skfb.ly/oHLVz).
Lizenz: **Creative Commons Attribution 4.0** (http://creativecommons.org/licenses/by/4.0/) –
Namensnennung erforderlich (steht in `data/credits.json`).

Änderungen: Fell je Hund neu eingefärbt (Smoky goldbraun, Racker und Rocky schwarz-weiß),
Fell matt gemacht, Original-Animation entfernt. Bewegungen (Gehen, Sitzen, Liegen, Schwanzwedeln,
Hecheln, Blick) werden in `scripts/world/dog_rig.gd` über das Skelett gesteuert.

Erzeugt mit:

```
blender.exe --background --python tools/blender/make_dog.py -- <labrador_dog.glb> <Smoky|Racker|Rocky> <vorschau_ordner> assets/dogs
```

Das Original-GLB (2k-Texturen) liegt nicht im Repository.
