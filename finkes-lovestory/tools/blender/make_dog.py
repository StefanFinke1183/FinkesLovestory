"""Erzeugt die Hunde (Smoky, Racker, Rocky) aus dem Labrador-Modell für Godot.

Aufruf:
  blender.exe --background --python tools/blender/make_dog.py -- <labrador_dog.glb> <Smoky|Racker|Rocky> <vorschau_ordner> [exportordner]

Quelle: "Labrador Dog" von kenchoo (https://sketchfab.com/3d-models/labrador-dog-1f56cfbab07e4fe49b5d9e521c82073a),
nach "Dog" von all of life, Lizenz CC BY 4.0. Das Fell wird je Hund neu eingefärbt: Die Fellzeichnung wird
in 3D pro Vertex festgelegt und in die (unübersichtlich ausgelegte) UV-Textur übertragen.
"""
import bpy
import math
import os
import sys
from mathutils import Vector, noise

argv = sys.argv[sys.argv.index("--") + 1:]
SRC, NAME, OUT = argv[0], argv[1], argv[2]
EXPORT_DIR = argv[3] if len(argv) > 3 else ""

# Farben (sRGB wie in data/characters.json)
def _hex(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))

DOGS = {
    # Smoky: goldbraun, hellere Schnauze/Brust, dunklere Ohren
    "Smoky": {"base": _hex("#94571f"), "light": _hex("#d2a060"), "dark": _hex("#653a16"),
              "white": {"muzzle": 0.85, "chest": 0.55, "belly": 0.5}, "dark_parts": {"ears": 0.75, "back": 0.35}},
    # Racker: schwarz mit weißer Blesse, Brust, Pfoten und Schwanzspitze (Border-Collie-Zeichnung)
    "Racker": {"base": _hex("#0b0b0c"), "light": _hex("#ece8e0"), "dark": _hex("#0c0c0e"),
               "white": {"blaze": 1.0, "muzzle": 1.0, "chest": 1.0, "belly": 1.0, "socks": 1.0, "tail_tip": 1.0}},
    # Rocky: wie Racker, aber mit weißem Halsring, breiterer Blesse und weißen Vorderbeinen
    "Rocky": {"base": _hex("#0d0d0f"), "light": _hex("#efebe3"), "dark": _hex("#0e0e10"),
              "white": {"blaze": 1.0, "blaze_wide": 1.0, "muzzle": 1.0, "chest": 1.0, "belly": 1.0, "collar": 1.0,
                        "front_legs": 1.0, "socks": 1.0, "tail_tip": 1.0}},
}


def _pixels(img):
    import numpy as np
    w, h = img.size
    a = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(a)
    return a.reshape(h, w, 4)


def _smooth(vals, edges, n, it):
    import numpy as np
    a, b = edges[:, 0], edges[:, 1]
    deg = np.bincount(a, minlength=n) + np.bincount(b, minlength=n)
    deg = np.maximum(deg, 1).astype(np.float32)
    for _ in range(it):
        acc = np.zeros_like(vals)
        np.add.at(acc, a, vals[b])
        np.add.at(acc, b, vals[a])
        vals = 0.5 * vals + 0.5 * acc / (deg[:, None] if vals.ndim == 2 else deg)
    return vals


def _ss(e0, e1, x):
    import numpy as np
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def coat_weights(mesh, cfg):
    """Pro Vertex: Anteil 'hell' (Weiß bzw. helles Fell) und 'dunkel' (z. B. Ohren bei Smoky)."""
    import numpy as np
    n = len(mesh.vertices)
    co = np.empty(n * 3, dtype=np.float32)
    mesh.vertices.foreach_get("co", co)
    co = co.reshape(n, 3)
    nor = np.empty(n * 3, dtype=np.float32)
    mesh.vertices.foreach_get("normal", nor)
    nor = nor.reshape(n, 3)
    x, y, z = co[:, 0], co[:, 1], co[:, 2]
    ymin, ymax, zmax = float(y.min()), float(y.max()), float(z.max())
    L = ymax - ymin
    f = (y - ymin) / L            # 0 = Schnauzenspitze, 1 = Schwanzspitze
    h = z / zmax                  # 0 = Boden, 1 = Ohr-/Kopfoberkante
    ax = np.abs(x)
    # leichte Unregelmäßigkeit der Grenzen
    jit = np.array([noise.noise(Vector((c[0] * 2.2, c[1] * 2.2, c[2] * 2.2))) for c in co], dtype=np.float32) * 0.06
    w = cfg["white"]
    light = np.zeros(n, dtype=np.float32)
    head = f < 0.2
    if "muzzle" in w:
        light = np.maximum(light, w["muzzle"] * _ss(0.085, 0.055, f + jit * 0.5) * (h < 0.95))
    if "blaze" in w:
        width = 0.045 + (0.05 if "blaze_wide" in w else 0.0) * _ss(0.16, 0.06, f)
        blaze = _ss(width + 0.03, width, ax + jit * 0.3) * (nor[:, 2] > -0.2) * _ss(0.2, 0.17, f) * (h > 0.6)
        light = np.maximum(light, w["blaze"] * blaze)
    if "chest" in w:
        front = (nor[:, 1] < -0.15) | (nor[:, 2] < -0.3)
        chest = front * _ss(0.34, 0.24, ax + jit) * _ss(0.13, 0.17, f) * _ss(0.36, 0.3, f + jit) * _ss(0.3, 0.38, h) * _ss(0.82, 0.72, h + jit)
        light = np.maximum(light, w["chest"] * chest)
    if "belly" in w:
        belly = (nor[:, 2] < -0.35) * _ss(0.3, 0.2, ax + jit) * _ss(0.25, 0.3, f) * _ss(0.75, 0.68, f) * _ss(0.55, 0.47, h + jit)
        light = np.maximum(light, w["belly"] * belly)
    if "collar" in w:
        collar = _ss(0.15, 0.165, f + jit * 0.3) * _ss(0.225, 0.205, f + jit * 0.3) * (h > 0.45)
        light = np.maximum(light, w["collar"] * collar)
    if "front_legs" in w:
        fl = _ss(0.25, 0.28, f) * _ss(0.42, 0.38, f) * _ss(0.42, 0.34, h + jit)
        light = np.maximum(light, w["front_legs"] * fl)
    if "socks" in w:
        light = np.maximum(light, w["socks"] * _ss(0.2, 0.14, h + jit * 0.5))
    if "tail_tip" in w:
        light = np.maximum(light, w["tail_tip"] * _ss(0.94, 0.97, f + jit * 0.3))
    dark = np.zeros(n, dtype=np.float32)
    dp = cfg.get("dark_parts", {})
    if "ears" in dp:
        ears = head * (ax > 0.3) * _ss(0.75, 0.85, h)
        dark = np.maximum(dark, dp["ears"] * ears)
    if "back" in dp:
        dark = np.maximum(dark, dp["back"] * (nor[:, 2] > 0.5) * _ss(0.22, 0.3, f) * _ss(0.9, 0.8, f))
    edges = np.empty(len(mesh.edges) * 2, dtype=np.int64)
    mesh.edges.foreach_get("vertices", edges)
    edges = edges.reshape(-1, 2)
    vals = _smooth(np.stack([light, dark], 1), edges, n, 4)
    return vals


def rasterize(mesh, vals, w, h):
    """Interpoliert Vertex-Werte (k Kanäle) in den UV-Raum; liefert Bild (h, w, k) und Abdeckung."""
    import numpy as np
    k = vals.shape[1]
    out = np.zeros((h, w, k), dtype=np.float32)
    cov = np.zeros((h, w), dtype=bool)
    uvl = mesh.uv_layers.active.data
    nl = len(uvl)
    uv = np.empty(nl * 2, dtype=np.float32)
    uvl.foreach_get("uv", uv)
    uv = uv.reshape(nl, 2) * np.array([w, h], dtype=np.float32)
    mesh.calc_loop_triangles()
    for tri in mesh.loop_triangles:
        li = list(tri.loops)
        P = uv[li]
        V = vals[list(tri.vertices)]
        x0, y0 = np.floor(P.min(0)).astype(int)
        x1, y1 = np.ceil(P.max(0)).astype(int)
        x0, y0, x1, y1 = max(x0, 0), max(y0, 0), min(x1, w - 1), min(y1, h - 1)
        if x1 < x0 or y1 < y0:
            continue
        d = (P[1, 1] - P[2, 1]) * (P[0, 0] - P[2, 0]) + (P[2, 0] - P[1, 0]) * (P[0, 1] - P[2, 1])
        if abs(d) < 1e-9:
            continue
        yy, xx = np.mgrid[y0:y1 + 1, x0:x1 + 1] + 0.5
        l0 = ((P[1, 1] - P[2, 1]) * (xx - P[2, 0]) + (P[2, 0] - P[1, 0]) * (yy - P[2, 1])) / d
        l1 = ((P[2, 1] - P[0, 1]) * (xx - P[2, 0]) + (P[0, 0] - P[2, 0]) * (yy - P[2, 1])) / d
        l2 = 1.0 - l0 - l1
        inside = (l0 >= -0.02) & (l1 >= -0.02) & (l2 >= -0.02)
        if not inside.any():
            continue
        val = l0[..., None] * V[0] + l1[..., None] * V[1] + l2[..., None] * V[2]
        sub = out[y0:y1 + 1, x0:x1 + 1]
        out[y0:y1 + 1, x0:x1 + 1] = np.where(inside[..., None], val, sub)
        cov[y0:y1 + 1, x0:x1 + 1] |= inside
    # Ränder auffüllen (Textur-Bleeding), damit an UV-Nähten keine Lücken entstehen
    for _ in range(6):
        if cov.all():
            break
        acc = np.zeros_like(out)
        cnt = np.zeros((h, w), dtype=np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            c = np.roll(np.roll(cov, dy, 0), dx, 1)
            acc += np.roll(np.roll(out, dy, 0), dx, 1) * c[..., None]
            cnt += c
        grow = ~cov & (cnt > 0)
        out[grow] = acc[grow] / cnt[grow][:, None]
        cov |= grow
    return out


def recolor(body, cfg):
    import numpy as np
    mat = body.data.materials[0]
    tex = next(n for n in mat.node_tree.nodes if n.type == "TEX_IMAGE" and n.image and n.image.name == "Image_0")
    src = tex.image
    a = _pixels(src).copy()
    h, w = a.shape[:2]
    vals = coat_weights(body.data, cfg)
    m = rasterize(body.data, vals, w, h)
    light, dark = m[..., 0], m[..., 1]
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    lum = 0.3 * r + 0.59 * g + 0.11 * b
    # Fell = bräunlich-gelbe Pixel; Nase, Augen, Maul, Zähne und Krallen bleiben wie im Original
    fur = (r >= g - 0.02) & (g >= b - 0.02) & (r - b > 0.08) & (r - g < 0.22) & (lum > 0.25)
    soft = fur.astype(np.float32)
    for _ in range(2):  # weicher Übergang zur Nase/Augen
        soft = 0.5 * soft + 0.125 * (np.roll(soft, 1, 0) + np.roll(soft, -1, 0) + np.roll(soft, 1, 1) + np.roll(soft, -1, 1))
    soft = soft * fur
    avg = float(lum[fur].mean())
    rel = np.clip(lum / avg, 0.4, 1.8)
    base, lc, dc = (np.array(cfg[k], dtype=np.float32) for k in ("base", "light", "dark"))
    col = base[None, None, :] * (1 - light[..., None]) + lc[None, None, :] * light[..., None]
    col = col * (1 - dark[..., None]) + dc[None, None, :] * dark[..., None]
    # Fellstruktur: auf hellen Flächen stärker, auf Schwarz dezent aufhellen statt multiplizieren
    lumc = 0.3 * col[..., 0] + 0.59 * col[..., 1] + 0.11 * col[..., 2]
    detail = np.where(lumc[..., None] < 0.2, col + (rel[..., None] - 1.0) * 0.08, col * rel[..., None] ** 0.8)
    new = np.clip(detail, 0, 1)
    for c in range(3):
        a[..., c] = a[..., c] * (1 - soft) + new[..., c] * soft
    img = bpy.data.images.new("%s_coat" % NAME, w, h, alpha=True)
    img.pixels.foreach_set(a.ravel())
    img.pack()
    tex.image = img
    # Original-Shader leitet "Metallic" aus der Textur ab und hat auf dem Fell teils Rauheit 0:
    # das ließ schwarzes Fell grau-glänzend wirken. Fell wird matt, Nase/Maul behalten ihren Glanz.
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    mr = next(n for n in mat.node_tree.nodes if n.type == "TEX_IMAGE" and n.image and n.image.name == "Image_1")
    q = _pixels(mr.image).copy()
    if q.shape[:2] == (h, w):
        q[..., 1] = np.maximum(q[..., 1], 0.82 * soft)
        q[..., 2] = 0.0
        rimg = bpy.data.images.new("%s_mr" % NAME, w, h, alpha=True)
        rimg.pixels.foreach_set(q.ravel())
        rimg.pack()
        rimg.colorspace_settings.name = "Non-Color"
        mr.image = rimg
    for l in list(bsdf.inputs["Metallic"].links):
        mat.node_tree.links.remove(l)
    bsdf.inputs["Metallic"].default_value = 0.0
    print("RECOLORED", NAME, "fur pixels", int(fur.sum()))


def preview(body):
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.view_settings.view_transform = "Standard"
    scene.render.resolution_x = 1000
    scene.render.resolution_y = 700
    world = bpy.data.worlds.new("World")
    scene.world = world
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.32, 0.3, 0.34, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.7
    bb = [body.matrix_world @ Vector(c) for c in body.bound_box]
    ctr = sum(bb, Vector()) / 8
    size = max((bb[6] - bb[0]).length, 0.01)
    for lname, pos, power in (("Key", (-1.0, -1.5, 1.6), 900), ("Fill", (1.6, -0.6, 1.0), 400), ("Rim", (0.2, 1.8, 1.4), 500)):
        ld = bpy.data.lights.new(lname, "AREA")
        ld.energy = power * size * size / 4
        ld.size = size
        lo = bpy.data.objects.new(lname, ld)
        scene.collection.objects.link(lo)
        lo.location = ctr + Vector(pos) * size
        lo.rotation_euler = (ctr - lo.location).to_track_quat("-Z", "Y").to_euler()
    for tag, ang, elev in (("side", 70, 0.15), ("front", -25, 0.25), ("back", 150, 0.35)):
        cam_d = bpy.data.cameras.new("Cam_" + tag)
        cam_d.lens = 50
        cam = bpy.data.objects.new("Cam_" + tag, cam_d)
        scene.collection.objects.link(cam)
        d = size * 1.5
        cam.location = ctr + Vector((d * math.sin(math.radians(ang)), -d * math.cos(math.radians(ang)), d * elev))
        cam.rotation_euler = (ctr - cam.location).to_track_quat("-Z", "Y").to_euler()
        scene.camera = cam
        scene.render.filepath = os.path.join(OUT, "dog_%s_%s.png" % (NAME, tag))
        bpy.ops.render.render(write_still=True)


def main():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SRC)
    for nm in ("Icosphere",):
        ob = bpy.data.objects.get(nm)
        if ob:
            bpy.data.objects.remove(ob, do_unlink=True)
    body = bpy.data.objects["mesh_0"]
    arm = bpy.data.objects["GLTF_created_0"]
    arm.animation_data_clear()
    for pb in arm.pose.bones:
        pb.location = (0, 0, 0)
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.rotation_euler = (0, 0, 0)
        pb.scale = (1, 1, 1)
    recolor(body, DOGS[NAME])
    os.makedirs(OUT, exist_ok=True)
    preview(body)
    if EXPORT_DIR:
        os.makedirs(EXPORT_DIR, exist_ok=True)
        path = os.path.join(EXPORT_DIR, "%s.glb" % NAME)
        bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", export_apply=False, export_animations=False,
                                  export_skins=True, export_morph=True, export_yup=True, export_image_format="AUTO")
        print("EXPORTED", path)
    print("DOG DONE", NAME)


main()
