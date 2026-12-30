class_name Chars
extends RefCounted
# Meyve karakterleri ve sef cizimi

const FR_COL := ["#e53935", "#fdd835", "#fb8c00", "#d81b60", "#43a047", "#fff176", "#ffb300", "#7e57c2"]
const FR_EN := ["Apple", "Banana", "Orange", "Strawberry", "Watermelon", "Lemon", "Pineapple", "Grape"]
const FR_TR := ["Elma", "Muz", "Portakal", "Çilek", "Karpuz", "Limon", "Ananas", "Üzüm"]

static var seq: Array = [0, 0, 0, 0, 0, 0, 0, 0]   # her meyve icin takili kostum (0=klasik)
static var evm := 0                               # takili Yilbasi aksesuar maskesi
static var ov_cs := -1                            # onizleme: kostum
static var ov_ev := -1                            # onizleme: aksesuar maskesi
static var clock := 0.0
static var hq := 1                                # 0 dusuk, 1 yuksek, 2 ultra

static func shade(col: Color, k: float) -> Color:
	return Color(clampf(col.r * k, 0, 1), clampf(col.g * k, 0, 1), clampf(col.b * k, 0, 1), col.a)

# --- JS oyunundaki orijinal tasarimin birebir tasinmis hali (Cv ile) ---
static var scared := false
static var _bmesh := {}

static func shade_add(col: Color, a: float) -> Color:
	var d := a / 255.0
	return Color(clampf(col.r + d, 0, 1), clampf(col.g + d, 0, 1), clampf(col.b + d, 0, 1), col.a)

# govde dis hatti: r yaricap, cy merkez y
static func body_outline(k: int, r: float, cy: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	if k == 3:
		var v := Cv.new(null)
		v.begin()
		v.mv(-r, cy - r * 0.5)
		v.bz(-r * 1.1, cy + r * 0.6, -r * 0.3, cy + r * 1.15, 0, cy + r * 1.15)
		v.bz(r * 0.3, cy + r * 1.15, r * 1.1, cy + r * 0.6, r, cy - r * 0.5)
		v.bz(r * 0.5, cy - r * 0.95, -r * 0.5, cy - r * 0.95, -r, cy - r * 0.5)
		v._flush()
		return v.subs[0].p
	var rx := r
	var ry := r
	var rot := 0.0
	if k == 1:
		rx = r * 0.72; ry = r * 1.12; rot = 0.15
	elif k == 5:
		rx = r * 1.05; ry = r * 0.85
	elif k == 6:
		rx = r * 0.88; ry = r * 1.08
	for i in 72:
		var a := TAU * float(i) / 72.0
		var px := cos(a) * rx
		var py := sin(a) * ry
		p.append(Vector2(px * cos(rot) - py * sin(rot), cy + px * sin(rot) + py * cos(rot)))
	return p

static func _rad_t(p: Vector2, c0: Vector2, r0: float, c1: Vector2, r1: float) -> float:
	var d := c1 - c0
	var dr := r1 - r0
	var pc := p - c0
	var A := d.dot(d) - dr * dr
	var B := pc.dot(d) + r0 * dr
	var C := pc.dot(pc) - r0 * r0
	var t := 0.0
	if absf(A) < 0.0001:
		t = C / (2.0 * B) if absf(B) > 0.0001 else 0.0
	else:
		var disc := B * B - A * C
		if disc < 0.0:
			return 1.0
		var sq := sqrt(disc)
		var t1 := (B + sq) / A
		var t2 := (B - sq) / A
		t = maxf(t1, t2)
		if r0 + t * dr < 0.0:
			t = minf(t1, t2)
	return clampf(t, 0.0, 1.0)

static func _sub(a: Vector2, b: Vector2, c: Vector2, f: Callable, verts: PackedVector2Array, cols: PackedColorArray, thr: float) -> void:
	if maxf(a.distance_to(b), maxf(b.distance_to(c), c.distance_to(a))) > thr:
		var ab := (a + b) * 0.5
		var bc := (b + c) * 0.5
		var ca := (c + a) * 0.5
		_sub(a, ab, ca, f, verts, cols, thr)
		_sub(ab, b, bc, f, verts, cols, thr)
		_sub(ca, bc, c, f, verts, cols, thr)
		_sub(ab, bc, ca, f, verts, cols, thr)
	else:
		for q in [a, b, c]:
			verts.append(q)
			cols.append(f.call(q))

# meyve govdesi icin radyal gradyan agi (referans r=100, onbellekli)
static func body_mesh(k: int) -> ArrayMesh:
	if _bmesh.has(k):
		return _bmesh[k]
	var r := 100.0
	var c0 := Gfx.C(FR_COL[k])
	var cin := shade_add(c0, 70.0)
	var cout := shade_add(c0, -60.0)
	var f := func(p: Vector2) -> Color:
		var t := _rad_t(p, Vector2(-r * 0.35, -r * 0.45), r * 0.08, Vector2.ZERO, r * 1.25)
		if t < 0.55:
			return cin.lerp(c0, t / 0.55)
		return c0.lerp(cout, (t - 0.55) / 0.45)
	var outline := body_outline(k, r, 0.0)
	var tri := Geometry2D.triangulate_polygon(outline)
	var verts := PackedVector2Array()
	var cols := PackedColorArray()
	for i in range(0, tri.size(), 3):
		_sub(outline[tri[i]], outline[tri[i + 1]], outline[tri[i + 2]], f, verts, cols, 11.0)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_COLOR] = cols
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_bmesh[k] = m
	return m

static func fruit(c: CanvasItem, k: int, x: float, y: float, sz: float, run: float, air: bool = false, vy: float = 0.0, squash: bool = false, alpha: float = 1.0, extra_rot: float = 0.0, extra_scale: float = 1.0) -> void:
	k = k % 8
	var cs: int = ov_cs if ov_cs >= 0 else int(seq[k])
	var em: int = ov_ev if ov_ev >= 0 else evm
	var sa := sin(run)
	var ca := cos(run)
	var rn := run != 0.0 and not air and not squash
	var bob := 0.0
	var lean := 0.0
	var sx := 1.0
	var sy := 1.0
	if rn:
		bob = -absf(sa) * sz * 0.16
		lean = sa * 0.07
		var cc := ca * 0.06
		sy = 1.0 + cc
		sx = 1.0 - cc * 0.7
	if air:
		sy = 1.14 if vy > 0.0 else 0.97
		sx = 1.0 / sy
	var T := Transform2D(extra_rot, Vector2(extra_scale, extra_scale), 0.0, Vector2(x, y))
	if squash:
		T = T * Transform2D(0.0, Vector2(1, 1), 0.0, Vector2(0, -sz * 0.12)) * Transform2D(-1.15, Vector2.ONE, 0.0, Vector2.ZERO)
	T = T * Transform2D(lean, Vector2.ONE, 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2(sx, sy), 0.0, Vector2.ZERO) * Transform2D(0.0, Vector2.ONE, 0.0, Vector2(0, bob))
	c.draw_set_transform_matrix(T)
	var ga0 := Gfx.galpha
	Gfx.galpha = ga0 * alpha
	var l := sa * sz * 0.3 if rn else 0.0
	var cy := -sz * 1.05
	var r := sz * 0.62
	var fy := -sz * 0.05 - bob
	var c0 := Gfx.C(FR_COL[k])
	var v := Cv.new(c)
	v.cap = true
	if cs > 0:
		Skins.before(c, Skins.TH[k][cs - 1], r, cy, sz, run, clock)
	# bacaklar
	var lf := [0.0, 0.0]
	var fx := [-sz * 0.2 + l * 0.3, sz * 0.2 - l * 0.3]
	if air:
		lf = [sz * 0.3, sz * 0.3]; fx = [-sz * 0.3, sz * 0.3]
	elif rn:
		lf = [maxf(0.0, ca) * sz * 0.4, maxf(0.0, -ca) * sz * 0.4]
	var brown := Gfx.C("#3e2723")
	v.S(brown, sz * 0.13)
	v.begin()
	for i in 2:
		var q := 1.0 if i == 1 else -1.0
		var hx := q * sz * 0.2
		var ex: float = fx[i]
		var ey: float = fy - lf[i]
		var kx: float = (hx + ex) / 2.0 + q * sz * (0.16 if air else 0.1)
		var ky: float = (cy + r * 0.7 + ey) / 2.0 - lf[i] * 0.35
		v.mv(hx, cy + r * 0.7)
		v.qc(kx, ky, ex, ey)
	v.stroke()
	# kollar
	var up := 0.2 if (air and vy > 0.0) else 0.0
	v.begin()
	var hands: Array = []
	for i in 2:
		var q := 1.0 if i == 1 else -1.0
		var sh := cy + r * 0.1
		var hxp := q * r * 1.5 if air else q * r * 1.4
		var hyp := (cy - r * 0.55 - r * up) if air else (cy + r * 0.4 - q * l * 1.5 - (r * 0.12 if rn else 0.0))
		var ex2 := q * r * 1.3
		var ey2 := (cy - r * 0.05) if air else (cy + r * 0.3 - q * l * 0.7)
		v.mv(q * r * 0.9, sh)
		v.qc(ex2, ey2, hxp, hyp)
		hands.append(Vector2(hxp, hyp))
	v.stroke()
	v.F(Color.WHITE); v.S(Cv.RGB(0, 0, 0, 0.4), 1.5)
	for h in hands:
		v.begin(); v.cir(h.x, h.y, sz * 0.11); v.fs_()
	v.F(Gfx.C("#d32f2f")); v.begin()
	for i in 2:
		v.ell(fx[i], fy + sz * 0.02 - lf[i], sz * 0.17, sz * 0.08, (0.3 if i == 1 else -0.3) if lf[i] != 0.0 else 0.0)
	v.fill()
	# govde: radyal gradyan agi + dis cizgi
	var sc_ := r / 100.0
	c.draw_set_transform_matrix(T * Transform2D(0.0, Vector2(sc_, sc_), 0.0, Vector2(0, cy)))
	c.draw_mesh(body_mesh(k), null, Transform2D.IDENTITY, Color(1, 1, 1, Gfx.galpha))
	c.draw_set_transform_matrix(T)
	v.S(shade_add(c0, -90.0), 3.0)
	v.begin()
	var ol := body_outline(k, r, cy)
	for i in ol.size():
		if i == 0:
			v.mv(ol[i].x, ol[i].y)
		else:
			v.ln(ol[i].x, ol[i].y)
	v.closep(); v.stroke()
	# parlama + yanaklar
	v.F(Cv.RGB(255, 255, 255, 0.28)); v.begin(); v.ell(-r * 0.4, cy - r * 0.45, r * 0.18, r * 0.3, 0.6); v.fill()
	v.F(Cv.RGB(255, 105, 135, 0.45))
	for q in [-1, 1]:
		v.begin(); v.ell(q * r * 0.55, cy + r * 0.2, r * 0.14, r * 0.09); v.fill()
	# meyveye ozel detaylar
	v.F(Gfx.C("#43a047"))
	if k == 4:
		v.S(Gfx.C("#1b5e20"), 3.0); v.cap = false; v.begin()
		for a in [-0.55, -0.2, 0.2, 0.55]:
			var h := sqrt(1.0 - a * a) * 0.95
			v.mv(a * r, cy - r * h); v.qc(a * r * 1.25, cy, a * r, cy + r * h)
		v.stroke(); v.cap = true
	if k == 0 or k == 2 or k == 5:
		v.begin(); v.ell(r * 0.3, cy - r * 0.95, r * 0.3, r * 0.15, -0.5); v.fill()
	if k == 0 or k == 1:
		v.F(Gfx.C("#5d4037")); v.fr(-r * 0.08, cy - r * (1.25 if k == 1 else 1.1), r * 0.16, r * 0.25)
	if k == 3:
		v.F(Gfx.C("#43a047")); v.begin()
		v.mv(-r * 0.6, cy - r * 0.8); v.ln(-r * 0.3, cy - r * 1.25); v.ln(0, cy - r * 0.9); v.ln(r * 0.3, cy - r * 1.25); v.ln(r * 0.6, cy - r * 0.8); v.closep(); v.fill()
		v.F(Gfx.C("#fff59d"))
		for ab in [[-0.6, 0.3], [0.6, 0.3], [-0.35, 0.8], [0.35, 0.8], [0.0, 0.9]]:
			v.begin(); v.cir(ab[0] * r, cy + ab[1] * r, r * 0.06); v.fill()
	if k == 6:
		v.save(); v.clip_ellipse(0, cy, r * 0.88, r * 1.08)
		v.S(Cv.RGB(120, 70, 0, 0.28), 1.6); v.cap = false
		v.begin()
		for i in range(-4, 5):
			v.mv(i * r * 0.3 - r, cy - r * 1.1); v.ln(i * r * 0.3 + r, cy + r * 1.1)
			v.mv(i * r * 0.3 + r, cy - r * 1.1); v.ln(i * r * 0.3 - r, cy + r * 1.1)
		v.stroke(); v.restore(); v.cap = true
		v.F(Gfx.C("#2e7d32")); v.S(Gfx.C("#1b5e20"), 2.0)
		for ah in [[-0.5, 0.85], [-0.2, 1.2], [0.2, 1.2], [0.5, 0.85]]:
			v.begin(); v.mv(ah[0] * r - r * 0.17, cy - r * 1.0); v.ln(ah[0] * r + r * 0.03, cy - r * (1.0 + ah[1])); v.ln(ah[0] * r + r * 0.22, cy - r * 1.0); v.closep(); v.fs_()
	if k == 7:
		v.F(shade_add(c0, 38.0)); v.S(shade_add(c0, -80.0), 2.0)
		for ab in [[-0.8, -0.55], [-0.4, -0.92], [0.08, -1.02], [0.55, -0.88], [0.88, -0.45]]:
			v.begin(); v.cir(ab[0] * r, cy + ab[1] * r, r * 0.27); v.fs_()
		v.F(Gfx.C("#43a047")); v.begin(); v.ell(r * 0.28, cy - r * 1.3, r * 0.36, r * 0.16, -0.45); v.fill()
		v.F(Gfx.C("#5d4037")); v.fr(-r * 0.06, cy - r * 1.4, r * 0.12, r * 0.3)
	# yuz
	for q in [-1, 1]:
		var ex3: float = q * r * 0.38
		var ey3 := cy - r * 0.12
		v.F(Color.WHITE); v.S(Cv.RGB(0, 0, 0, 0.45), 2.0)
		v.begin(); v.ell(ex3, ey3, r * 0.25, r * 0.3); v.fs_()
		v.F(Gfx.C("#1b1b1b")); v.begin(); v.cir(ex3 + r * 0.05, ey3 + r * 0.04, r * 0.14); v.fill()
		v.F(Color.WHITE); v.begin(); v.cir(ex3 + r * 0.1, ey3 - r * 0.02, r * 0.05); v.fill()
		v.S(brown, sz * 0.05); v.begin()
		if scared:
			v.mv(ex3 - q * r * 0.2, ey3 - r * 0.62); v.ln(ex3 + q * r * 0.2, ey3 - r * 0.44)
		else:
			v.mv(ex3 - r * 0.2, ey3 - r * 0.46); v.ln(ex3 + r * 0.2, ey3 - r * 0.46)
		v.stroke()
	v.S(Gfx.C("#3e1a1a"), 2.0); v.F(Gfx.C("#5d1a1a")); v.begin()
	if scared:
		v.ell(0, cy + r * 0.38, r * 0.13, r * 0.18)
	else:
		v.mv(-r * 0.3, cy + r * 0.18); v.qc(0, cy + r * 0.7, r * 0.3, cy + r * 0.18); v.closep()
	v.fs_()
	if not scared:
		v.F(Gfx.C("#ff8a95")); v.begin(); v.ell(0, cy + r * 0.42, r * 0.12, r * 0.07); v.fill()
	if cs > 0:
		Skins.after(c, Skins.TH[k][cs - 1], r, cy, sz, k, clock)
	Skins.evacc(c, r, cy, em, clock)
	Gfx.galpha = ga0
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

# ---------------- SEF ----------------
static func chef(c: CanvasItem, x: float, y: float, u: float, t: float, mo: float, zc: int = 0) -> void:
	var OL := Gfx.OL
	var sw := sin(t * 8.0) * 0.35
	var wob := sin(t * 4.5) * 0.04
	var sq := sin(t * 9.0) * 0.012
	c.draw_set_transform(Vector2(x, y), wob, Vector2(1.0 + sq, 1.0 - sq))
	var ls := sin(t * 9.0)
	# bacaklar
	for q in [-1, 1]:
		var p: float = q * ls
		var hx: float = q * 0.33 * u
		var hy := -0.8 * u
		var ex: float = hx + sin(p * 0.5) * 0.78 * u
		var ey: float = hy + cos(p * 0.5) * 0.78 * u
		Gfx.line(c, hx, hy, ex, ey, OL, 0.52 * u)
		Gfx.line(c, hx, hy, ex, ey, Gfx.C("#3b4a54"), 0.4 * u)
		Gfx.line(c, hx - 0.07 * u, hy, ex - 0.07 * u, ey, Color(1, 1, 1, 0.14), 0.1 * u)
		Gfx.ellipse(c, ex + q * 0.05 * u, ey + 0.02 * u, 0.36 * u, 0.18 * u, OL)
		Gfx.ellipse(c, ex + q * 0.05 * u, ey, 0.32 * u, 0.14 * u, Gfx.C("#5d4037"))
		Gfx.ellipse(c, ex + q * 0.05 * u - 0.06 * u, ey - 0.04 * u, 0.15 * u, 0.04 * u, Color(1, 1, 1, 0.4))
	# govde (ceket)
	Gfx.rrect(c, -0.87 * u, -2.17 * u, 1.74 * u, 1.54 * u, 0.2 * u, OL)
	Gfx.hgrad_r(c, -0.82 * u, -2.12 * u, 1.64 * u, 1.44 * u, 0.17 * u, Gfx.C("#b4c0c8"), Color.WHITE, Gfx.C("#c3ced5"))
	Gfx.line(c, 0.0, -1.9 * u, 0.0, -0.75 * u, Gfx.C("#9aa8b1"), 0.04 * u)
	for i in 3:
		for q in [-1, 1]:
			Gfx.sphere(c, q * 0.2 * u, (-1.62 + i * 0.3) * u, 0.07 * u, Gfx.C("#8a98a2"), Color.WHITE, 3)
	# onluk lekeleri
	Gfx.ellipse(c, -0.4 * u, -1.0 * u, 0.15 * u, 0.1 * u, Color(0.85, 0.2, 0.15, 0.75))
	Gfx.circle(c, 0.45 * u, -1.25 * u, 0.07 * u, Color(0.95, 0.7, 0.1, 0.8))
	# boyun bagi
	Gfx.poly(c, [[-0.38 * u, -2.12 * u], [0.38 * u, -2.12 * u], [0.1 * u, -1.6 * u], [0.0, -1.5 * u], [-0.1 * u, -1.6 * u]], OL)
	Gfx.poly(c, [[-0.32 * u, -2.1 * u], [0.32 * u, -2.1 * u], [0.06 * u, -1.65 * u], [-0.06 * u, -1.65 * u]], Gfx.C("#d32f2f"))
	Gfx.poly(c, [[-0.32 * u, -2.1 * u], [-0.1 * u, -2.1 * u], [-0.04 * u, -1.7 * u]], Color(1, 0.6, 0.6, 0.45))
	# kollar + kasik
	var sh_r := Vector2(0.78 * u, -1.95 * u)
	var sh_l := Vector2(-0.78 * u, -1.95 * u)
	var hr := Vector2((1.2 + sw * 0.3) * u, (-2.3 + sw * 0.6) * u)
	var hl := Vector2((-1.15 - sw * 0.3) * u, (-1.5 - sw * 0.5) * u)
	var ang := -0.5 + sw
	var dir := Vector2(sin(-ang), -cos(-ang))
	Gfx.line(c, hr.x, hr.y, hr.x + dir.x * 0.95 * u, hr.y + dir.y * 0.95 * u, OL, 0.2 * u)
	Gfx.line(c, hr.x, hr.y, hr.x + dir.x * 0.95 * u, hr.y + dir.y * 0.95 * u, Gfx.C("#a1673a"), 0.12 * u)
	var bw := hr + dir * 1.1 * u
	Gfx.ellipse(c, bw.x, bw.y, 0.34 * u, 0.44 * u, OL, ang)
	Gfx.ellipse(c, bw.x, bw.y, 0.3 * u, 0.4 * u, Gfx.C("#a1673a"), ang)
	Gfx.ellipse(c, bw.x, bw.y, 0.22 * u, 0.3 * u, Gfx.C("#d09a5a"), ang)
	Gfx.ellipse(c, bw.x - 0.06 * u, bw.y - 0.1 * u, 0.08 * u, 0.12 * u, Color(1, 1, 1, 0.35), ang)
	for pr in [[sh_r, hr], [sh_l, hl]]:
		var a0: Vector2 = pr[0]
		var a1: Vector2 = pr[1]
		Gfx.line(c, a0.x, a0.y, a1.x, a1.y, OL, 0.4 * u)
		Gfx.line(c, a0.x, a0.y, a1.x, a1.y, Color.WHITE, 0.3 * u)
		Gfx.line(c, a0.x, a0.y - 0.06 * u, a1.x, a1.y - 0.06 * u, Color(0.7, 0.78, 0.84, 0.5), 0.08 * u)
		Gfx.sphere(c, a1.x, a1.y, 0.2 * u, Gfx.C("#d99a68"), Gfx.C("#ffe0bd"), 4)
		Gfx.ellipse_line(c, a1.x, a1.y, 0.2 * u, 0.2 * u, OL, 0.03 * u)
	# buhar
	for q in [-1, 1]:
		for i in 2:
			var ph := fmod(t * 1.6 + i * 0.5 + (0.25 if q > 0 else 0.0), 1.0)
			Gfx.circle(c, q * (0.62 + ph * 0.25) * u, (-2.7 - ph * 0.8) * u, (0.1 + ph * 0.12) * u, Color(1, 1, 1, 0.7 * (1.0 - ph)))
	# kulaklar
	for q in [-1, 1]:
		Gfx.sphere(c, q * 0.58 * u, -2.48 * u, 0.15 * u, Gfx.C("#c98a5a"), Gfx.C("#f0b88a"), 3)
	# kafa
	Gfx.circle(c, 0, -2.5 * u, 0.64 * u, OL)
	Gfx.sphere(c, -0.05 * u, -2.52 * u, 0.6 * u, Gfx.C("#d9935f"), Gfx.C("#ffd9b0"), 8)
	for q in [-1, 1]:
		Gfx.ellipse(c, q * 0.42 * u, -2.3 * u, 0.14 * u, 0.09 * u, Color(1, 0.35, 0.35, 0.4))
	# burun
	Gfx.sphere(c, 0.0, -2.3 * u, 0.15 * u, Gfx.C("#d9806a"), Gfx.C("#ffb59a"), 4)
	# sapka
	Gfx.rrect(c, -0.55 * u, -3.62 * u, 1.1 * u, 0.74 * u, 0.14 * u, OL)
	Gfx.hgrad_r(c, -0.52 * u, -3.6 * u, 1.04 * u, 0.7 * u, 0.12 * u, Gfx.C("#d9e1e6"), Color.WHITE, Gfx.C("#dde5ea"))
	for a in [[-0.42, 0.0], [0.0, -0.1], [0.42, 0.0]]:
		Gfx.circle(c, a[0] * u, (-3.7 + a[1]) * u, 0.34 * u, OL)
	for a in [[-0.42, 0.0], [0.0, -0.1], [0.42, 0.0]]:
		Gfx.sphere(c, a[0] * u, (-3.7 + a[1]) * u, 0.31 * u, Gfx.C("#d3dce2"), Color.WHITE, 5)
	Gfx.rect(c, -0.5 * u, -3.1 * u, 1.0 * u, 0.1 * u, Gfx.C("#b6c3cb"))
	for k in [-0.3, 0.0, 0.3]:
		Gfx.line(c, k * u, -3.55 * u, k * u, -3.15 * u, Color(0.6, 0.7, 0.76, 0.4), 0.03 * u)
	if zc == 1:
		Gfx.rect(c, -0.5 * u, -3.0 * u, 1.0 * u, 0.1 * u, Gfx.C("#4fc3f7"))
	elif zc == 3:
		var fl := sin(t * 12.0) * 0.06
		Gfx.poly(c, [[-0.26 * u, -3.95 * u], [0.0, (-4.7 + fl) * u], [0.26 * u, -3.95 * u]], Gfx.C("#ff7043"))
		Gfx.poly(c, [[-0.13 * u, -3.95 * u], [0.0, (-4.4 + fl) * u], [0.13 * u, -3.95 * u]], Gfx.C("#ffe082"))
	# gozler
	for s in [-1, 1]:
		Gfx.ellipse(c, s * 0.24 * u, -2.56 * u, 0.17 * u, 0.15 * u, OL)
		Gfx.ellipse(c, s * 0.24 * u, -2.56 * u, 0.15 * u, 0.13 * u, Color.WHITE)
		Gfx.circle(c, s * 0.22 * u, -2.54 * u, 0.085 * u, Gfx.C("#b71c1c"))
		Gfx.circle(c, s * 0.22 * u, -2.54 * u, 0.04 * u, Color.BLACK)
		Gfx.circle(c, s * 0.2 * u, -2.58 * u, 0.025 * u, Color.WHITE)
		Gfx.line(c, s * 0.46 * u, -2.9 * u, s * 0.08 * u, -2.74 * u, Gfx.C("#1a1a1a"), 0.1 * u)
	# damar + ter
	var vp := 0.75 + 0.25 * sin(t * 10.0)
	var vx := 0.4 * u
	var vy := -3.0 * u
	var vr := 0.1 * u * vp
	Gfx.line(c, vx - vr, vy - vr, vx + vr, vy + vr, Gfx.C("#e53935"), 0.07 * u)
	Gfx.line(c, vx + vr, vy - vr, vx - vr, vy + vr, Gfx.C("#e53935"), 0.07 * u)
	var sp := fmod(t * 1.3, 1.0)
	Gfx.ellipse(c, -0.66 * u, (-2.8 + sp * 0.9) * u, 0.07 * u, 0.12 * u, Color(0.47, 0.78, 1.0, 1.0 - sp))
	# agiz + biyik
	if mo > 0.0:
		Gfx.ellipse(c, 0, -2.08 * u, 0.24 * u, (0.05 + 0.17 * mo) * u, OL)
		Gfx.ellipse(c, 0, -2.08 * u, 0.22 * u, (0.04 + 0.15 * mo) * u, Gfx.C("#7f0000"))
		if mo > 0.4:
			Gfx.ellipse(c, 0, -2.0 * u + 0.1 * u * mo, 0.12 * u, 0.06 * u, Gfx.C("#e57373"))
			Gfx.rect(c, -0.12 * u, -2.2 * u, 0.24 * u, 0.06 * u, Color.WHITE)
	for q in [-1, 1]:
		Gfx.ellipse(c, q * 0.21 * u, -2.2 * u, 0.26 * u, 0.1 * u, OL, q * -0.25)
		Gfx.ellipse(c, q * 0.21 * u, -2.2 * u, 0.24 * u, 0.08 * u, Gfx.C("#2b2b2b"), q * -0.25)
		Gfx.ellipse(c, q * 0.43 * u, -2.12 * u, 0.1 * u, 0.06 * u, Gfx.C("#2b2b2b"), q * -0.9)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
