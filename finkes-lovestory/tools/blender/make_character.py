"""Erzeugt Stefan bzw. Denise mit MPFB (MakeHuman-Plugin) in Blender und rendert eine Vorschau.

Aufruf (Blender im Hintergrund):
  blender.exe --background --python tools/blender/make_character.py -- <Stefan|Denise> <ausgabe_ordner>

Benötigt: Blender 5.x mit installiertem MPFB-Extension und den CC0-Asset-Packs
(makehuman_system_assets, skins01/02, hair01, shirts01, pants01, shoes01, glasses01, bodyparts05).
"""
import sys
import os
import math
import bpy
from mathutils import Vector

from bl_ext.user_default.mpfb.services.humanservice import HumanService

argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
NAME = argv[0] if argv else "Stefan"
OUT = argv[1] if len(argv) > 1 else os.path.dirname(os.path.abspath(__file__))
os.makedirs(OUT, exist_ok=True)
VARIANT = argv[2] if len(argv) > 2 else "film"   # "film" (dezent) oder "comic" (stärker stilisiert)

COMMON = {
    "rig": "game_engine",
    "eyes": "high-poly.mhclo",
    "eyebrows": "eyebrow001.mhclo",
    "eyelashes": "eyelashes01.mhclo",
    "teeth": "teeth_base.mhclo",
    "tongue": "tongue01.mhclo",
    "proxy": "",
    "skin_material_type": "GAMEENGINE",
    "eyes_material_type": "MAKESKIN",
    "clothes_material_type": "GAMEENGINE",
    "skin_material_settings": {},
    "eyes_material_settings": {},
    "alternative_materials": {},
    "color_adjustments": {},
}

# Stilisierung Richtung Animationsfilm: größerer Kopf, große Augen, kleinere Nase, vollere Wangen
STYLE = [
    {"target": "r-eye-scale-incr", "value": 0.7}, {"target": "l-eye-scale-incr", "value": 0.7},
    {"target": "head-scale-vert-incr", "value": 0.35}, {"target": "head-scale-horiz-incr", "value": 0.35},
    {"target": "head-scale-depth-incr", "value": 0.3}, {"target": "head-round", "value": 0.35},
    {"target": "nose-scale-vert-decr", "value": 0.3}, {"target": "nose-point-width-incr", "value": 0.25},
    {"target": "r-cheek-volume-incr", "value": 0.4}, {"target": "l-cheek-volume-incr", "value": 0.4},
]

# Comic-Variante: deutlich größerer Kopf und Augen, kleine Stupsnase, runde Wangen, kleines Kinn
if VARIANT == "comic":
    STYLE = [
        {"target": "r-eye-scale-incr", "value": 1.0}, {"target": "l-eye-scale-incr", "value": 1.0},
        {"target": "head-scale-vert-incr", "value": 0.9}, {"target": "head-scale-horiz-incr", "value": 0.9},
        {"target": "head-scale-depth-incr", "value": 0.8}, {"target": "head-round", "value": 0.7},
        {"target": "nose-scale-vert-decr", "value": 0.6}, {"target": "nose-scale-horiz-decr", "value": 0.2},
        {"target": "nose-point-up", "value": 0.4}, {"target": "nose-point-width-incr", "value": 0.4},
        {"target": "r-cheek-volume-incr", "value": 0.8}, {"target": "l-cheek-volume-incr", "value": 0.8},
        {"target": "chin-height-decr", "value": 0.4}, {"target": "neck-scale-horiz-incr", "value": 0.3},
    ]

CHARACTERS = {
    "Stefan": {
        "name": "Stefan",
        "phenotype": {"gender": 1.0, "age": 0.5, "muscle": 0.55, "weight": 0.5, "proportions": 0.6,
                      "height": 0.62, "cupsize": 0.5, "firmness": 0.5,
                      "race": {"asian": 0.0, "caucasian": 1.0, "african": 0.0}},
        "skin_mhmat": "young_caucasian_male.mhmat",
        "hair": "short02.mhclo",
        "extra": ["grinsegold_beard_sigmund_wip.mhclo"],
        "targets": STYLE + [{"target": "chin-width-incr", "value": 0.2}],
        # Nachbearbeitung der Texturen: Farben passend zum Referenzbild
        "eyes_image": "blue_eye.png",
        "tints": {"short02": (0.34, 0.2, 0.1), "sigmund": (0.36, 0.22, 0.12), "eyebrow": (0.33, 0.2, 0.11)},
        "stubble": "sigmund",  # Mesh-Bart dient nur als Vorlage für den aufgemalten 3-Tage-Bart
        # Outfits wie in data/characters.json
        "outfits": {
            "meeting": {"clothes": ["male_casualsuit05.mhclo", "shoes01.mhclo"], "suit": {"kind": "jacket"}},
            "home": {"clothes": ["male_casualsuit06.mhclo", "shoes01.mhclo"], "suit": {"kind": "tee", "color": (0.45, 0.45, 0.48)}},
            "july8": {"clothes": ["male_casualsuit06.mhclo", "shoes01.mhclo"], "suit": {"kind": "tee", "color": (0.2, 0.25, 0.37)}},
        },
    },
    "Denise": {
        "name": "Denise",
        "phenotype": {"gender": 0.0, "age": 0.5, "muscle": 0.5, "weight": 0.45, "proportions": 0.6,
                      "height": 0.45, "cupsize": 0.5, "firmness": 0.5,
                      "race": {"asian": 0.0, "caucasian": 1.0, "african": 0.0}},
        "skin_mhmat": "young_caucasian_female.mhmat",
        "hair": "ponytail01.mhclo",
        "extra": ["spamrakuen_tbm_glasses_frames_01.mhclo"],
        "targets": STYLE + [{"target": "chin-width-decr", "value": 0.2}],
        "eyes_image": "blue_eye.png",
        "tints": {"ponytail01": (0.86, 0.66, 0.36), "eyebrow": (0.6, 0.44, 0.25)},
        "outfits": {
            "meeting": {"clothes": ["female_casualsuit01.mhclo", "shoes05.mhclo"],
                        "suit": {"kind": "tee", "color": (0.4, 0.4, 0.42), "sleeves": True}},
        },
    },
}

EXTRA_KEYS = ("eyes_image", "tints", "suit", "stubble", "outfits", "extra")
OUTFIT = argv[3] if len(argv) > 3 else "meeting"
EXPORT_DIR = argv[4] if len(argv) > 4 else ""


def _pixels(img):
    import numpy as np
    w, h = img.size
    a = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(a)
    return a.reshape(h, w, 4)


def _new_image(src, arr, suffix):
    h, w = arr.shape[:2]
    img = bpy.data.images.new(src.name.rsplit(".", 1)[0] + "_" + suffix, w, h, alpha=True)
    img.pixels.foreach_set(arr.ravel())
    img.pack()
    return img


def _lum(a):
    return 0.3 * a[..., 0] + 0.59 * a[..., 1] + 0.11 * a[..., 2]


def _tint(arr, mask, color, keep=1.0):
    """Setzt die Farbe im Maskenbereich auf 'color', behält die Helligkeitsstruktur bei."""
    import numpy as np
    lum = _lum(arr)
    avg = float(lum[mask].mean()) if mask.any() else 0.5
    rel = np.clip(lum / max(avg, 1e-3), 0.0, 2.5) ** keep
    for c in range(3):
        arr[..., c] = np.where(mask, np.clip(color[c] * rel, 0, 1), arr[..., c])
    return arr


def _dilate(mask, r):
    import numpy as np
    out = mask.copy()
    for dy in range(-r, r + 1, 2):
        for dx in range(-r, r + 1, 2):
            out |= np.roll(np.roll(mask, dy, 0), dx, 1)
    return out


def _replace_images(mat, fn, suffix):
    done = {}
    for n in mat.node_tree.nodes:
        if n.type == "TEX_IMAGE" and n.image and "normal" not in n.image.name:
            if n.image.name not in done:
                done[n.image.name] = _new_image(n.image, fn(_pixels(n.image)), suffix)
            n.image = done[n.image.name]


def restyle(name, basemesh):
    import numpy as np
    cfg = CHARACTERS[name]
    from bl_ext.user_default.mpfb.services.locationservice import LocationService
    rig = basemesh.parent
    for ob in rig.children:
        if ob.type != "MESH":
            continue
        for mat in ob.data.materials:
            if not mat or not mat.node_tree:
                continue
            key = ob.name.lower()
            if "high-poly" in key:
                path = os.path.join(LocationService.get_user_data("eyes"), "materials", cfg["eyes_image"])
                for n in mat.node_tree.nodes:
                    if n.type == "TEX_IMAGE":
                        n.image = bpy.data.images.load(path)
                continue
            for part, col in cfg["tints"].items():
                if part in key:
                    _replace_images(mat, lambda a, col=col: _tint(a, a[..., 3] > 0.05, col), "tint")
            if "casualsuit" in key:
                spec = cfg["outfits"][OUTFIT]["suit"]
                if spec["kind"] == "jacket":
                    def suit(a):
                        r, g, b = a[..., 0], a[..., 1], a[..., 2]
                        denim = (b > r + 0.06) & (b > g)
                        red = (r > g + 0.15) & (r > b + 0.1)
                        shirt = _dilate(red, 14) & ~denim
                        used = (_lum(a) > 0.03)
                        a = _tint(a, shirt & used, (0.42, 0.42, 0.44), 0.6)
                        return _tint(a, used & ~shirt & ~denim, (0.12, 0.09, 0.075), 1.2)
                    _replace_images(mat, suit, "styled")
                    bsdf = mat.node_tree.nodes.get("Principled BSDF")
                    if bsdf:
                        bsdf.inputs["Roughness"].default_value = 0.55
                else:
                    def suit(a):
                        h, w = a.shape[:2]
                        yy, xx = np.mgrid[0:h, 0:w]
                        # Texturlayout (Blender-Zeilen von unten): Shirt oben, Ärmel unten rechts, Jeans unten links
                        tee = yy > h * 0.58
                        if spec.get("sleeves"):
                            tee = tee | ((xx > w * 0.72) & (yy < h * 0.43))
                        r, g, b = a[..., 0], a[..., 1], a[..., 2]
                        bg = ~tee & _dilate((np.abs(r - b) < 0.05) & (np.abs(r - g) < 0.05) & (_lum(a) > 0.5), 2) & (b - r < 0.12)
                        for c, v in enumerate((0.3, 0.42, 0.6)):
                            a[..., c] = np.where(bg, v, a[..., c])
                        # einfarbig grau (ohne Logo/Streifen), leichte Stoffkörnung
                        a = _tint(a, tee, spec["color"], 0.0)
                        grain = 0.94 + 0.06 * np.random.default_rng(3).random((h, w))
                        for c in range(3):
                            a[..., c] = np.where(tee, a[..., c] * grain, a[..., c])
                        return a
                    _replace_images(mat, suit, "styled")


def stubble(basemesh, beard_key, color=(0.19, 0.11, 0.06), strength=0.75):
    """Ersetzt einen Mesh-Bart durch einen aufgemalten 3-Tage-Bart:
    die Fläche, die der Bart auf dem Körper bedeckt, wird in die Hauttextur gezeichnet, das Bart-Mesh entfernt."""
    import numpy as np
    from mathutils.bvhtree import BVHTree
    beard = next((o for o in basemesh.parent.children if beard_key in o.name.lower()), None)
    if beard is None:
        return
    dg = bpy.context.evaluated_depsgraph_get()
    b_eval = beard.evaluated_get(dg)
    b_mesh = b_eval.to_mesh()
    mw = beard.matrix_world
    tree = BVHTree.FromPolygons([mw @ v.co for v in b_mesh.vertices], [p.vertices[:] for p in b_mesh.polygons])
    b_eval.to_mesh_clear()
    # Körper ohne Masken-Modifier auswerten, damit Punkte/UVs zum Original passen
    masks = [m for m in basemesh.modifiers if m.type == "MASK"]
    for m in masks:
        m.show_viewport = False
    dg.update()
    k_eval = basemesh.evaluated_get(dg)
    k_mesh = k_eval.to_mesh()
    kw = basemesh.matrix_world
    weights = np.zeros(len(k_mesh.vertices), dtype=np.float32)
    for v in k_mesh.vertices:
        hit = tree.find_nearest(kw @ v.co, 0.03)
        if hit[0] is not None:
            weights[v.index] = float(np.clip(1.0 - (hit[3] - 0.006) / 0.012, 0.0, 1.0))
    # Lippen frei lassen
    for gname in ("lips", "mouth"):
        g = basemesh.vertex_groups.get(gname)
        if g:
            for v in basemesh.data.vertices:
                for ge in v.groups:
                    if ge.group == g.index and ge.weight > 0.2:
                        weights[v.index] = 0.0
    uv = k_mesh.uv_layers.active.data
    mat = basemesh.data.materials[0]
    src = next(n.image for n in mat.node_tree.nodes if n.type == "TEX_IMAGE" and n.image)
    pix = _pixels(src).copy()
    h, w = pix.shape[:2]
    mask = np.zeros((h, w), dtype=np.float32)
    for poly in k_mesh.polygons:
        vids = list(poly.vertices)
        if weights[vids].max() <= 0.0:
            continue
        lids = list(poly.loop_indices)
        for t in range(1, len(vids) - 1):
            tri = [0, t, t + 1]
            P = np.array([[uv[lids[i]].uv[0] * w, uv[lids[i]].uv[1] * h] for i in tri])
            W = weights[[vids[i] for i in tri]]
            x0, y0 = np.floor(P.min(0)).astype(int)
            x1, y1 = np.ceil(P.max(0)).astype(int)
            x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, w - 1), min(y1, h - 1)
            if x1 < x0 or y1 < y0:
                continue
            yy, xx = np.mgrid[y0:y1 + 1, x0:x1 + 1]
            d = (P[1, 1] - P[2, 1]) * (P[0, 0] - P[2, 0]) + (P[2, 0] - P[1, 0]) * (P[0, 1] - P[2, 1])
            if abs(d) < 1e-9:
                continue
            l0 = ((P[1, 1] - P[2, 1]) * (xx - P[2, 0]) + (P[2, 0] - P[1, 0]) * (yy - P[2, 1])) / d
            l1 = ((P[2, 1] - P[0, 1]) * (xx - P[2, 0]) + (P[0, 0] - P[2, 0]) * (yy - P[2, 1])) / d
            l2 = 1.0 - l0 - l1
            inside = (l0 >= -0.01) & (l1 >= -0.01) & (l2 >= -0.01)
            val = l0 * W[0] + l1 * W[1] + l2 * W[2]
            sub = mask[y0:y1 + 1, x0:x1 + 1]
            mask[y0:y1 + 1, x0:x1 + 1] = np.where(inside, np.maximum(sub, val), sub)
    basemesh.evaluated_get(dg).to_mesh_clear()
    for m in masks:
        m.show_viewport = True
    # feine Stoppeln: körniges Rauschen, zum Rand hin weicher
    rng = np.random.default_rng(7)
    grain = rng.random((h, w)).astype(np.float32)
    k = mask * strength * (0.45 + 0.55 * grain)
    for c in range(3):
        pix[..., c] = pix[..., c] * (1.0 - k) + color[c] * k
    img = _new_image(src, pix, "stubble")
    for n in mat.node_tree.nodes:
        if n.type == "TEX_IMAGE" and n.image == src:
            n.image = img
    bpy.data.objects.remove(beard, do_unlink=True)


def smooth_skin(basemesh, amount=0.65, block=8):
    """Comic-Look: Hautporen und Flecken weichzeichnen (Mittelwert über Blöcke, weich überblendet)."""
    import numpy as np
    mat = basemesh.data.materials[0]
    def fn(a):
        h, w = a.shape[:2]
        hb, wb = h // block, w // block
        small = a[:hb * block, :wb * block].reshape(hb, block, wb, block, 4).mean(axis=(1, 3))
        big = np.repeat(np.repeat(small, block, 0), block, 1)
        # zweiter, versetzter Durchgang gegen Blockkanten
        sh = np.roll(np.roll(big, block // 2, 0), block // 2, 1)
        blur = 0.5 * (big + sh)
        out = a.copy()
        out[:hb * block, :wb * block, :3] = a[:hb * block, :wb * block, :3] * (1 - amount) + blur[..., :3] * amount
        return out
    _replace_images(mat, fn, "smooth")


def boost_style(basemesh, factor=1.8, keys=("eye-scale-incr", "head-scale", "head-round", "nose-scale-vert-decr", "cheek-volume-incr")):
    """Verstärkt Stil-Formen über das normale MPFB-Maximum hinaus und passt Haare/Kleidung/Skelett neu an."""
    from bl_ext.user_default.mpfb.services.humanservice import HumanService as HS
    sk = basemesh.data.shape_keys
    if not sk:
        return
    for kb in sk.key_blocks:
        if any(k in kb.name for k in keys) and kb.value > 0.0:
            kb.slider_max = 3.0
            kb.value = kb.value * factor
            print("BOOST", kb.name, kb.value)
    HS.refit(basemesh)


def clean():
    for ob in list(bpy.data.objects):
        bpy.data.objects.remove(ob, do_unlink=True)


# Gesichtsformen (MPFB-Expression-Units) -> Namen der Blend-Shapes im Spiel
EXPRESSIONS = {
    "blink_l": "eye-left-closure", "blink_r": "eye-right-closure",
    "squint_l": "eye-left-slit", "squint_r": "eye-right-slit",
    "brow_up_l": "eyebrows-left-up", "brow_up_r": "eyebrows-right-up",
    "brow_inner_l": "eyebrows-left-inner-up", "brow_inner_r": "eyebrows-right-inner-up",
    "brow_down_l": "eyebrows-left-down", "brow_down_r": "eyebrows-right-down",
    "smile": "mouth-corner-puller", "frown": "mouth-depression", "mouth_open": "mouth-open",
}


def export_godot(name, basemesh, path):
    """Bereitet die Figur für Godot vor (Formen einbacken, Gesichts-Blend-Shapes, Hilfsgeometrie entfernen) und exportiert GLB."""
    import bmesh
    from bl_ext.user_default.mpfb.services.targetservice import TargetService
    from bl_ext.user_default.mpfb.services.locationservice import LocationService
    rig = basemesh.parent
    # 1) Körperformen fest einbacken
    if basemesh.data.shape_keys:
        TargetService.bake_targets(basemesh)
    # 2) Gesichtsformen als neue Shape-Keys
    unit_dir = os.path.join(LocationService.get_mpfb_data("targets"), "expression", "units", "caucasian")
    for key, unit in EXPRESSIONS.items():
        TargetService.load_target(basemesh, os.path.join(unit_dir, unit + ".target.gz"), weight=0.0, name=key)
    keys = basemesh.data.shape_keys.key_blocks
    # 3) Wimpern und Brauen folgen den Gesichtsformen (über Surface-Deform übertragen)
    followers = [o for o in rig.children if o.type == "MESH" and ("eyelash" in o.name.lower() or "eyebrow" in o.name.lower())]
    for fo in followers:
        arm_mods = [m for m in fo.modifiers if m.type == "ARMATURE"]
        for m in arm_mods:
            m.show_viewport = False
        sd = fo.modifiers.new("SD", "SURFACE_DEFORM")
        sd.target = basemesh
        with bpy.context.temp_override(object=fo, active_object=fo):
            bpy.ops.object.surfacedeform_bind(modifier="SD")
        if not fo.data.shape_keys:
            fo.shape_key_add(name="Basis", from_mix=False)
        for key in EXPRESSIONS:
            for kb in keys:
                kb.value = 1.0 if kb.name == key else 0.0
            dg = bpy.context.evaluated_depsgraph_get()
            dg.update()
            ev = fo.evaluated_get(dg)
            me = ev.to_mesh()
            co = [v.co.copy() for v in me.vertices]
            ev.to_mesh_clear()
            sk = fo.shape_key_add(name=key, from_mix=False)
            for i, c in enumerate(co):
                sk.data[i].co = c
        for kb in keys:
            kb.value = 0.0
        fo.modifiers.remove(sd)
        for m in arm_mods:
            m.show_viewport = True
    # 4) Hilfsgeometrie und unter Kleidung verdeckte Haut löschen (Mask-Modifier "von Hand" anwenden, Shape-Keys bleiben erhalten)
    me = basemesh.data
    remove = set()
    for m in [m for m in basemesh.modifiers if m.type == "MASK"]:
        g = basemesh.vertex_groups.get(m.vertex_group)
        if g is None:
            continue
        member = set()
        for v in me.vertices:
            for ge in v.groups:
                if ge.group == g.index and ge.weight > 0.0:
                    member.add(v.index)
        for v in me.vertices:
            inside = v.index in member
            if inside == m.invert_vertex_group:
                remove.add(v.index)
        basemesh.modifiers.remove(m)
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm, geom=[bm.verts[i] for i in sorted(remove)], context="VERTS")
    bm.to_mesh(me)
    bm.free()
    me.update()
    for ob in rig.children:
        for m in list(ob.modifiers):
            if m.type == "SUBSURF":
                ob.modifiers.remove(m)
    # 5) Export
    bpy.ops.object.select_all(action="DESELECT")
    rig.select_set(True)
    for ob in rig.children:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = rig
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=False,
                              export_animations=False, export_skins=True, export_morph=True, export_morph_normal=True,
                              export_yup=True, export_image_format="AUTO")
    print("EXPORTED", path, "removed verts", len(remove), "followers", [f.name for f in followers])


def build(name):
    info = dict(COMMON)
    info.update({k: v for k, v in CHARACTERS[name].items() if k not in EXTRA_KEYS})
    info["clothes"] = CHARACTERS[name]["outfits"][OUTFIT]["clothes"] + CHARACTERS[name].get("extra", [])
    settings = HumanService.get_default_deserialization_settings()
    settings["subdiv_levels"] = 0
    basemesh = HumanService.deserialize_from_dict(info, settings)
    return basemesh


def preview(name, basemesh):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x = 900
    scene.render.resolution_y = 1200
    scene.render.film_transparent = False
    world = scene.world or bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.32, 0.3, 0.34, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.6
    top = max((basemesh.matrix_world @ Vector(c)).z for c in basemesh.bound_box)
    for lname, pos, power, col in (("Key", (-2.0, -3.0, 3.0), 600, (1.0, 0.85, 0.7)), ("Fill", (2.5, -2.0, 2.0), 250, (0.8, 0.85, 1.0)),
                                   ("Rim", (0.5, 3.0, 2.5), 400, (1.0, 0.8, 0.6))):
        ld = bpy.data.lights.new(lname, "AREA")
        ld.energy = power
        ld.size = 2.0
        ld.color = col
        lo = bpy.data.objects.new(lname, ld)
        scene.collection.objects.link(lo)
        lo.location = pos
        lo.rotation_euler = (Vector((0, 0, top * 0.6)) - lo.location).to_track_quat("-Z", "Y").to_euler()
    shots = [("full", top * 0.5, 3.6, 50), ("face", top * 0.93, 0.9, 50)]
    for tag, cz, dist, lens in shots:
        cam_d = bpy.data.cameras.new("Cam_" + tag)
        cam_d.lens = lens
        cam = bpy.data.objects.new("Cam_" + tag, cam_d)
        scene.collection.objects.link(cam)
        cam.location = (dist * math.sin(math.radians(15)), -dist * math.cos(math.radians(15)), cz)
        cam.rotation_euler = (Vector((0, 0, cz)) - cam.location).to_track_quat("-Z", "Y").to_euler()
        scene.camera = cam
        scene.render.filepath = os.path.join(OUT, "%s_%s_%s_%s.png" % (name, VARIANT, OUTFIT, tag))
        bpy.ops.render.render(write_still=True)


clean()
bm = build(NAME)
if VARIANT == "comic":
    boost_style(bm)
restyle(NAME, bm)
if VARIANT == "comic":
    smooth_skin(bm)
if CHARACTERS[NAME].get("stubble"):
    stubble(bm, CHARACTERS[NAME]["stubble"])
preview(NAME, bm)
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(OUT, "%s_%s.blend" % (NAME, VARIANT)))
if EXPORT_DIR:
    export_godot(NAME, bm, os.path.join(EXPORT_DIR, "%s_%s.glb" % (NAME, OUTFIT)))
print("CHARACTER DONE", NAME)
