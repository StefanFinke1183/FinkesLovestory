class_name MeshGen
extends RefCounted
## Prozedurale, glatte Meshes für Figuren: Lofts (Rumpf, Gliedmaßen, Kleidung) und
## verformte Kugeln ("Blobs": Kopf, Haare, Bart, Schuhe). Normalen werden aus dem Gitter
## berechnet, damit die Oberflächen weich schattiert sind.

static var _CACHE: Dictionary = {}


## rings: Array von [y, rx, rz, z_offset(optional), x_offset(optional)]; Winkel 0 = vorne (+Z).
## gap: Winkelbereich (Bogenmaß, um 0 = vorne), der offen bleibt (z. B. offene Jacke).
## power < 1 ergibt abgerundete Rechteck-Querschnitte (Superellipse), 1 = Ellipse.
static func loft(rings: Array, seg: int = 24, cap_bottom: bool = true, cap_top: bool = true, gap: float = 0.0, power: float = 1.0) -> ArrayMesh:
	var key := "loft|%s|%d|%s|%s|%.3f|%.3f" % [str(rings), seg, cap_bottom, cap_top, gap, power]
	if _CACHE.has(key):
		return _CACHE[key]
	var grid: Array = []
	for r in rings:
		var row: Array = []
		var zo: float = r[3] if r.size() > 3 else 0.0
		var xo: float = r[4] if r.size() > 4 else 0.0
		for j in seg + 1:
			var a := TAU * float(j) / seg
			var sx := sin(a)
			var cz := cos(a)
			if power != 1.0:
				sx = signf(sx) * pow(absf(sx), power)
				cz = signf(cz) * pow(absf(cz), power)
			row.append(Vector3(sx * float(r[1]) + xo, float(r[0]), cz * float(r[2]) + zo))
		grid.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_rows := grid.size()
	for i in n_rows - 1:
		for j in seg:
			var amid := wrapf(TAU * (j + 0.5) / seg, -PI, PI)
			if gap > 0.0 and absf(amid) < gap:
				continue
			var p00: Vector3 = grid[i][j]
			var p01: Vector3 = grid[i][j + 1]
			var p10: Vector3 = grid[i + 1][j]
			var p11: Vector3 = grid[i + 1][j + 1]
			var n00 := _grid_normal(grid, i, j, seg)
			var n01 := _grid_normal(grid, i, j + 1, seg)
			var n10 := _grid_normal(grid, i + 1, j, seg)
			var n11 := _grid_normal(grid, i + 1, j + 1, seg)
			var uv_v0 := float(i) / (n_rows - 1)
			var uv_v1 := float(i + 1) / (n_rows - 1)
			_tri(st, p00, n00, Vector2(float(j) / seg, uv_v0), p10, n10, Vector2(float(j) / seg, uv_v1), p01, n01, Vector2(float(j + 1) / seg, uv_v0))
			_tri(st, p01, n01, Vector2(float(j + 1) / seg, uv_v0), p10, n10, Vector2(float(j) / seg, uv_v1), p11, n11, Vector2(float(j + 1) / seg, uv_v1))
	if cap_bottom:
		_cap(st, grid[0], Vector3.DOWN, true)
	if cap_top:
		_cap(st, grid[n_rows - 1], Vector3.UP, false)
	var m := st.commit()
	_CACHE[key] = m
	return m


## Röhre entlang eines Pfads (z. B. Augenbraue). rad: Array von Vector2(halbe Höhe, halbe Tiefe) je Punkt.
## Die Tiefe zeigt Richtung +Z (zum Betrachter), die Höhe quer zum Pfad.
static func tube(key: String, pts: Array, rad: Array, seg: int = 14) -> ArrayMesh:
	if key != "" and _CACHE.has(key):
		return _CACHE[key]
	var grid: Array = []
	var n := pts.size()
	for i in n:
		var p: Vector3 = pts[i]
		var t: Vector3 = (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var upn := Vector3(0, 0, 1) - t * t.z
		upn = upn.normalized()
		var side := t.cross(upn)
		var r: Vector2 = rad[i]
		var row: Array = []
		for j in seg + 1:
			var a := TAU * float(j) / seg
			row.append(p + side * sin(a) * r.x + upn * cos(a) * r.y)
		grid.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n - 1:
		for j in seg:
			var p00: Vector3 = grid[i][j]
			var p01: Vector3 = grid[i][j + 1]
			var p10: Vector3 = grid[i + 1][j]
			var p11: Vector3 = grid[i + 1][j + 1]
			var n00 := _grid_normal(grid, i, j, seg)
			var n01 := _grid_normal(grid, i, j + 1, seg)
			var n10 := _grid_normal(grid, i + 1, j, seg)
			var n11 := _grid_normal(grid, i + 1, j + 1, seg)
			_tri(st, p00, n00, Vector2.ZERO, p10, n10, Vector2.ZERO, p01, n01, Vector2.ZERO)
			_tri(st, p01, n01, Vector2.ZERO, p10, n10, Vector2.ZERO, p11, n11, Vector2.ZERO)
	var m := st.commit()
	if key != "":
		_CACHE[key] = m
	return m


static func _grid_normal(grid: Array, i: int, j: int, seg: int) -> Vector3:
	var row: Array = grid[i]
	var jp := j + 1 if j < seg else 1
	var jm := j - 1 if j > 0 else seg - 1
	var da: Vector3 = row[jp] - row[jm]
	var ip := mini(i + 1, grid.size() - 1)
	var im := maxi(i - 1, 0)
	var dy: Vector3 = grid[ip][j] - grid[im][j]
	var n := da.cross(dy)
	if n.length_squared() < 1e-12:
		var c := Vector3.ZERO
		for p in row:
			c += p
		c /= row.size()
		n = (row[j] - c)
	return n.normalized()


static func _tri(st: SurfaceTool, a: Vector3, na: Vector3, ua: Vector2, b: Vector3, nb: Vector3, ub: Vector2, c: Vector3, nc: Vector3, uc: Vector2) -> void:
	# Godot: Vorderseite im Uhrzeigersinn
	st.set_normal(na)
	st.set_uv(ua)
	st.add_vertex(a)
	st.set_normal(nb)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_normal(nc)
	st.set_uv(uc)
	st.add_vertex(c)


static func _cap(st: SurfaceTool, row: Array, n: Vector3, bottom: bool) -> void:
	var c := Vector3.ZERO
	for p in row:
		c += p
	c /= row.size()
	for j in row.size() - 1:
		var a: Vector3 = row[j]
		var b: Vector3 = row[j + 1]
		# Uhrzeigersinn von außen gesehen (Godot-Vorderseite)
		if bottom:
			_tri(st, c, n, Vector2(0.5, 0.5), a, n, Vector2.ZERO, b, n, Vector2.ONE)
		else:
			_tri(st, c, n, Vector2(0.5, 0.5), b, n, Vector2.ZERO, a, n, Vector2.ONE)


## Verformte Kugel. shape: Callable(dir: Vector3) -> Vector3 (Position);
## keep: Callable(dir: Vector3) -> bool (optional) – Flächen, deren Ecken alle 'false' liefern, entfallen.
static func blob(key: String, shape: Callable, keep: Callable = Callable(), lat: int = 28, lon: int = 40) -> ArrayMesh:
	if key != "" and _CACHE.has(key):
		return _CACHE[key]
	var grid: Array = []
	var mask: Array = []
	for i in lat + 1:
		var row: Array = []
		var mrow: Array = []
		var th := PI * float(i) / lat   # 0 = unten, PI = oben
		var y := -cos(th)
		var r := sin(th)
		for j in lon + 1:
			var a := TAU * float(j) / lon
			var d := Vector3(sin(a) * r, y, cos(a) * r)
			row.append(shape.call(d))
			mrow.append(true if not keep.is_valid() else bool(keep.call(d)))
		grid.append(row)
		mask.append(mrow)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in lat:
		for j in lon:
			if keep.is_valid():
				var k := int(mask[i][j]) + int(mask[i][j + 1]) + int(mask[i + 1][j]) + int(mask[i + 1][j + 1])
				if k < 3:
					continue
			var p00: Vector3 = grid[i][j]
			var p01: Vector3 = grid[i][j + 1]
			var p10: Vector3 = grid[i + 1][j]
			var p11: Vector3 = grid[i + 1][j + 1]
			var n00 := _blob_normal(grid, i, j, lat, lon)
			var n01 := _blob_normal(grid, i, j + 1, lat, lon)
			var n10 := _blob_normal(grid, i + 1, j, lat, lon)
			var n11 := _blob_normal(grid, i + 1, j + 1, lat, lon)
			var u0 := float(j) / lon
			var u1 := float(j + 1) / lon
			var v0 := float(i) / lat
			var v1 := float(i + 1) / lat
			_tri(st, p00, n00, Vector2(u0, v0), p10, n10, Vector2(u0, v1), p01, n01, Vector2(u1, v0))
			_tri(st, p01, n01, Vector2(u1, v0), p10, n10, Vector2(u0, v1), p11, n11, Vector2(u1, v1))
	var m := st.commit()
	if key != "":
		_CACHE[key] = m
	return m


static func _blob_normal(grid: Array, i: int, j: int, lat: int, lon: int) -> Vector3:
	var jp := j + 1 if j < lon else 1
	var jm := j - 1 if j > 0 else lon - 1
	var ip := mini(i + 1, lat)
	var im := maxi(i - 1, 0)
	var da: Vector3 = grid[i][jp] - grid[i][jm]
	var dy: Vector3 = grid[ip][j] - grid[im][j]
	var n := da.cross(dy)
	if n.length_squared() < 1e-12:
		# Pole
		return Vector3.UP if i == lat else Vector3.DOWN
	return n.normalized()


static func smooth01(e0: float, e1: float, x: float) -> float:
	return smoothstep(e0, e1, x)
