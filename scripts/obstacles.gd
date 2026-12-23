class_name Obs
extends RefCounted
# Mutfak bolgesi engelleri, altin ve guc artiriciler

static func draw(c: CanvasItem, o: Dictionary, t: float) -> void:
	var z: float = o.z
	var tp: String = o.t
	var s := Gfx.S(z)
	var x := Gfx.Xz(o.l, z)
	var y := Gfx.Yz(z)
	var w := Gfx.LW * s * 0.82
	Gfx.galpha = 1.0 if z <= 50.0 else clampf((62.0 - z) / 12.0, 0.0, 1.0)
	if Gfx.galpha <= 0.01:
		Gfx.galpha = 1.0
		return
	if tp == "gap":
		_gap(c, o)
	elif tp == "board":
		_board(c, o, s)
	elif tp == "stove":
		_stove(c, o, t)
	else:
		var far: bool = z > 9.0
		var ff := 1.0
		if far:
			ff = 1.0 + 0.4 * clampf((z - 9.0) / 30.0, 0.0, 1.0)
			if tp != "oil":
				var pk := 0.16 + 0.1 * sin(t * 6.0 + z)
				Gfx.ellipse(c, x, y - 1, w * 0.62 * ff, w * 0.2 * ff, Color(1.0, 0.27, 0.2, pk))
				Gfx.ellipse_line(c, x, y - 1, w * 0.62 * ff, w * 0.2 * ff, Color(1.0, 0.82, 0.31, minf(1.0, pk * 2.2)), 2.0)
			c.draw_set_transform(Vector2(x, y) * (1.0 - ff), 0.0, Vector2(ff, ff))
		match tp:
			"fridge": _fridge(c, s, x, y, w)
			"pot": _pot(c, s, x, y, w, t)
			"shelf": _shelf(c, s, x, y)
			"oil": _oil(c, s, x, y, w)
			"special": _special(c, s, x, y, w, t)
			"roll": _roll(c, s, x, y, w, o)
			"iceblock": _iceblock(c, s, x, y, w)
			"ice": _icepatch(c, s, x, y, w)
			"table": _table(c, s, x, y)
			"cart": _cart(c, s, x, y, w)
			"flour": _flour(c, s, x, y, w, t)
			"oven": _oven(c, s, x, y, w)
			"hang": _hang(c, o, s, x, y, w)
			"mouse": _mouse(c, s, x, y, w, t)
			"sauce", "dough": _blob(c, o, s, x, y, w)
			"snowball": _snowb(c, s, x, y)
			"chair": _chair(c, s, x, y, w)
			"vent": _vent(c, o, s, x, y, w, t)
		if far:
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	Gfx.galpha = 1.0

static func _fridge(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var h := 175.0 * s
	Gfx.ellipse(c, x, y, w * 0.6, 8.0 * s, Color(0, 0, 0, 0.25))
	Gfx.rrect(c, x - w / 2, y - h, w, h, 8.0 * s, Gfx.C("#78909c"))
	Gfx.hgrad3(c, x - w / 2 + 1.5 * s, y - h + 1.5 * s, w - 3.0 * s, h - 3.0 * s, Gfx.C("#cfd8dc"), Gfx.C("#f5f7f8"), Gfx.C("#b0bec5"))
	Gfx.line(c, x - w / 2, y - h * 0.62, x + w / 2, y - h * 0.62, Gfx.C("#78909c"), 2.0 * s)
	Gfx.rect(c, x + w * 0.3, y - h * 0.92, 5.0 * s, h * 0.2, Gfx.C("#455a64"))
	Gfx.rect(c, x + w * 0.3, y - h * 0.55, 5.0 * s, h * 0.3, Gfx.C("#455a64"))
	Gfx.rect(c, x - w * 0.3, y - h * 0.8, 16.0 * s, 16.0 * s, Gfx.C("#ef5350"))
	Gfx.rect(c, x - w * 0.1, y - h * 0.72, 14.0 * s, 14.0 * s, Gfx.C("#ffee58"))

static func _pot(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	var h := 55.0 * s
	Gfx.ellipse(c, x, y, w * 0.5, 7.0 * s, Color(0, 0, 0, 0.25))
	Gfx.rrect(c, x - w * 0.4, y - h, w * 0.8, h, 6.0 * s, Gfx.C("#263238"))
	Gfx.hgrad3(c, x - w * 0.4 + 1.0, y - h + 3.0 * s, w * 0.8 - 2.0, h - 4.0 * s, Gfx.C("#37474f"), Gfx.C("#90a4ae"), Gfx.C("#37474f"))
	Gfx.ellipse(c, x, y - h, w * 0.44, 10.0 * s, Gfx.C("#b0bec5"))
	Gfx.ellipse(c, x, y - h, w * 0.36, 7.0 * s, Gfx.C("#37474f"))
	Gfx.rect(c, x - w * 0.55, y - h * 0.7, w * 0.15, 8.0 * s, Gfx.C("#263238"))
	Gfx.rect(c, x + w * 0.4, y - h * 0.7, w * 0.15, 8.0 * s, Gfx.C("#263238"))
	Gfx.circle(c, x, y - h - 8.0 * s, 6.0 * s, Gfx.C("#263238"))
	for i in 3:
		Gfx.circle(c, x + sin(t * 3.0 + i) * 8.0 * s, y - h - (20.0 + i * 14.0) * s, (6.0 + i * 2.0) * s, Color(1, 1, 1, 0.45))

static func _shelf(c: CanvasItem, s: float, x: float, y: float) -> void:
	var pw := Gfx.LW * s * 0.96
	Gfx.rect(c, x - pw * 0.46, y - 118.0 * s, 8.0 * s, 118.0 * s, Gfx.C("#6d4c41"))
	Gfx.rect(c, x + pw * 0.46 - 8.0 * s, y - 118.0 * s, 8.0 * s, 118.0 * s, Gfx.C("#6d4c41"))
	Gfx.rect(c, x - pw / 2, y - 118.0 * s, pw, 30.0 * s, Gfx.C("#ffb300"))
	for i in [0, 2, 4]:
		Gfx.rect(c, x - pw / 2 + i * pw / 6.0, y - 118.0 * s, pw / 6.0, 30.0 * s, Gfx.C("#212121"))

static func _oil(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	Gfx.ellipse(c, x, y - 4.0 * s, w * 0.55, w * 0.17, Color(0.99, 0.85, 0.21, 0.9))
	Gfx.ellipse_line(c, x, y - 4.0 * s, w * 0.55, w * 0.17, Color(0.9, 0.59, 0.0, 0.8), 2.0 * s)
	Gfx.ellipse(c, x - w * 0.15, y - 7.0 * s, w * 0.15, w * 0.05, Color(1, 1, 1, 0.5))

static func _special(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	Gfx.ellipse(c, x, y - 50.0 * s, w * 0.9, w * 0.6, Color(1.0, 0.6, 0.1, 0.18 + 0.06 * sin(t * 5.0)))
	Gfx.ellipse(c, x, y, w * 0.5, 8.0 * s, Color(0, 0, 0, 0.3))
	Gfx.ellipse(c, x, y - 8.0 * s, w * 0.55, 10.0 * s, Gfx.C("#eceff1"))
	var pts := PackedVector2Array()
	for i in 21:
		var a := PI + PI * float(i) / 20.0
		pts.append(Vector2(x + cos(a) * w * 0.46, y - 12.0 * s + sin(a) * 70.0 * s))
	var cols := PackedColorArray()
	for p in pts:
		var k := (p.x - (x - w * 0.46)) / (w * 0.92)
		cols.append(Gfx._a(Gfx.C("#90a4ae").lerp(Gfx.C("#fafafa"), minf(k * 2.5, 1.0)).lerp(Gfx.C("#78909c"), maxf(0.0, k * 2.0 - 1.0))))
	c.draw_polygon(pts, cols)
	Gfx.circle(c, x, y - 82.0 * s, 7.0 * s, Gfx.C("#b0bec5"))
	Gfx.line(c, x - w * 0.3, y - 45.0 * s, x - w * 0.1, y - 70.0 * s, Color(1, 1, 1, 0.7), 3.0 * s)

static func _roll(c: CanvasItem, s: float, x: float, y: float, w: float, o: Dictionary) -> void:
	var R := 36.0 * s
	Gfx.ellipse(c, x, y, R, 7.0 * s, Color(0, 0, 0, 0.25))
	var RC := [["#546e7a", "#263238", "#90a4ae"], ["#4fc3f7", "#01579b", "#e1f5fe"], ["#f48fb1", "#ad1457", "#ffffff"], ["#ff7043", "#bf360a", "#ffca28"]]
	var rc: Array = RC[int(o.get("zi", 0))] if o.has("vol") else RC[0]
	Gfx.circle(c, x, y - R, R, Gfx.C(rc[1]))
	Gfx.circle(c, x, y - R, R * 0.92, Gfx.C(rc[0]))
	Gfx.circle(c, x, y - R, R * 0.7, Gfx.C(rc[2]))
	var rot: float = o.get("rot", 0.0)
	for i in 4:
		var a := rot + i * PI * 0.5
		Gfx.line(c, x, y - R, x + cos(a) * R * 0.85, y - R + sin(a) * R * 0.85, Gfx.C("#37474f"), 2.5 * s)
	Gfx.circle(c, x, y - R, R * 0.14, Gfx.C("#263238"))

static func _board(c: CanvasItem, o: Dictionary, s0: float) -> void:
	var z0: float = o.z - 1.3
	var z1: float = o.z + 1.3
	var a := Gfx.S(z0)
	var b := Gfx.S(z1)
	var ya := Gfx.Yz(z0)
	var yb := Gfx.Yz(z1)
	var l: float = o.l
	var w := 0.42
	var ha := 9.0 * a
	var hb := 9.0 * b
	var X := func(m: float, ss: float) -> float: return Gfx.CX + (l + m) * Gfx.LW * ss
	Gfx.rect(c, X.call(-w, a) - 3.0, ya - 2.0, 2.0 * w * Gfx.LW * a + 6.0, 6.0, Color(0, 0, 0, 0.25))
	Gfx.rect(c, X.call(-w, a), ya - ha, 2.0 * w * Gfx.LW * a, ha, Gfx.C("#8d5a2b"))
	Gfx.quad_grad(c, Vector2(X.call(-w, a), ya - ha), Vector2(X.call(w, a), ya - ha), Vector2(X.call(w, b), yb - hb), Vector2(X.call(-w, b), yb - hb), Gfx.C("#c58c4f"), Gfx.C("#c58c4f"), Gfx.C("#e0b07a"), Gfx.C("#e0b07a"))
	for m in [-0.2, 0.0, 0.2]:
		Gfx.line(c, X.call(m, a), ya - ha, X.call(m, b), yb - hb, Color(0.47, 0.27, 0.08, 0.5), 2.0 * s0)
	var kx: float = X.call(0.25, s0)
	var ky := Gfx.Yz(o.z) - 9.0 * s0
	Gfx.poly(c, [[kx - 5.0 * s0, ky], [kx + 5.0 * s0, ky], [kx + 2.0 * s0, ky - 45.0 * s0]], Gfx.C("#cfd8dc"))
	Gfx.rect(c, kx - 4.0 * s0, ky - 3.0 * s0, 8.0 * s0, 12.0 * s0, Gfx.C("#4e342e"))

static func _gap(c: CanvasItem, o: Dictionary) -> void:
	var w := 0.46
	var z0: float = o.z - 1.1
	var z1: float = o.z + 1.1
	var l: float = o.l
	var rim := Gfx.C("#a98557")
	var P := func(m: float, z: float) -> Vector2: return Vector2(Gfx.CX + (l + m) * Gfx.LW * Gfx.S(z), Gfx.Yz(z))
	var e := w + 0.1
	var ze := 0.16
	c.draw_colored_polygon(PackedVector2Array([P.call(-e, z0 - ze), P.call(e, z0 - ze), P.call(e, z1 + ze), P.call(-e, z1 + ze)]), Gfx._a(rim))
	Gfx.quad_grad(c, P.call(-w, z0), P.call(w, z0), P.call(w, z1), P.call(-w, z1), Gfx.C("#000000"), Gfx.C("#000000"), Gfx.C("#2a1a12"), Gfx.C("#2a1a12"))
	# uzak ic duvar
	var wl := 22.0 * Gfx.S(z1)
	var yb := Gfx.Yz(z1)
	var pa: Vector2 = P.call(-w, z1)
	var pb: Vector2 = P.call(w, z1)
	c.draw_colored_polygon(PackedVector2Array([pa, pb, pb + Vector2(0, wl), pa + Vector2(0, wl)]), Gfx._a(Gfx.C("#4e342e")))
	Gfx.poly_line(c, [[P.call(-e, z0 - ze).x, P.call(-e, z0 - ze).y], [P.call(e, z0 - ze).x, P.call(e, z0 - ze).y], [P.call(e, z1 + ze).x, P.call(e, z1 + ze).y], [P.call(-e, z1 + ze).x, P.call(-e, z1 + ze).y]], Color(0, 0, 0, 0.45), maxf(1.0, 2.0 * Gfx.S(o.z)), true)

static func _stove(c: CanvasItem, o: Dictionary, t: float) -> void:
	var z0: float = o.z - 3.0
	var z1: float = o.z + 3.0
	var a := Gfx.S(z0)
	var b := Gfx.S(z1)
	var ya := Gfx.Yz(z0)
	var yb := Gfx.Yz(z1)
	var ha := 16.0 * a
	var hb := 16.0 * b
	var E := 1.5
	Gfx.rect(c, Gfx.CX - E * Gfx.LW * a, ya - ha, 2.0 * E * Gfx.LW * a, ha, Gfx.C("#263238"))
	c.draw_colored_polygon(PackedVector2Array([Vector2(Gfx.CX - E * Gfx.LW * a, ya - ha), Vector2(Gfx.CX + E * Gfx.LW * a, ya - ha), Vector2(Gfx.CX + E * Gfx.LW * b, yb - hb), Vector2(Gfx.CX - E * Gfx.LW * b, yb - hb)]), Gfx._a(Gfx.C("#455a64")))
	var s := Gfx.S(o.z)
	var cy := Gfx.Yz(o.z) - 16.0 * s
	var rx := Gfx.LW * s * 0.38
	for i in 3:
		var x := Gfx.Xz(i - 1, o.z)
		var tm: float = o.b[i]
		var lit: bool = o.lit[i] == 1
		Gfx.ellipse(c, x, cy, rx, rx * 0.4, Gfx.C("#111111"))
		var col := Gfx.C("#ff6d00") if lit else (Gfx.C("#ff5722") if tm < 1.5 else Gfx.C("#616161"))
		Gfx.ellipse_line(c, x, cy, rx * 0.7, rx * 0.28, col, 5.0 * s)
		Gfx.ellipse_line(c, x, cy, rx * 0.35, rx * 0.14, col, 5.0 * s)
		if lit:
			for j in 4:
				var fx := x + (j - 1.5) * rx * 0.4
				var fh := (60.0 + 25.0 * sin(t * 18.0 + j * 2.0)) * s
				Gfx.poly(c, [[fx - rx * 0.2, cy], [fx - rx * 0.12, cy - fh * 0.55], [fx, cy - fh], [fx + rx * 0.12, cy - fh * 0.55], [fx + rx * 0.2, cy]], Gfx.C("#ffca28") if j % 2 == 1 else Gfx.C("#ff5722"))
		else:
			Gfx.text(c, "%.1f" % maxf(0.0, tm), x, cy - 26.0 * s, maxf(10.0, 28.0 * s), Gfx.C("#ff5252") if tm < 1.5 else Color.WHITE)

# ---------- altin ve guc artirici ----------
static func coin(c: CanvasItem, o: Dictionary, t: float) -> void:
	var z: float = o.z
	var s := Gfx.S(z)
	Gfx.galpha = 1.0 if z <= 50.0 else clampf((62.0 - z) / 12.0, 0.0, 1.0)
	var x := Gfx.Xz(o.l, z)
	var y := Gfx.Yz(z) - 45.0 * s
	if o.has("k"):
		var k: String = o.k
		y += sin(t * 4.0) * 4.0 * s - 10.0 * s
		var col: String = {"mag": "#ef5350", "shd": "#29b6f6", "x2": "#ab47bc"}[k]
		Gfx.circle(c, x, y, 22.0 * s, Gfx.C(col, 0.35))
		Gfx.circle(c, x, y, 17.0 * s, Gfx.C(col))
		Gfx.circle(c, x, y, 17.0 * s, Color(1, 1, 1, 0.15))
		Gfx.text(c, {"mag": "M", "shd": "S", "x2": "x2"}[k], x, y, maxf(8.0, 16.0 * s), Color.WHITE, "center", false)
	else:
		var rw := 14.0 * s * (0.4 + 0.6 * absf(cos(t * 5.0 + z)))
		Gfx.ellipse(c, x, y, rw, 14.0 * s, Gfx.C("#ffc107"))
		Gfx.ellipse_line(c, x, y, rw, 14.0 * s, Gfx.C("#e65100"), 2.0 * s)
		Gfx.ellipse(c, x - rw * 0.2, y - 3.0 * s, rw * 0.35, 6.0 * s, Color(1, 1, 1, 0.35))
	Gfx.galpha = 1.0

static func _iceblock(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var h := 150.0 * s
	Gfx.ellipse(c, x, y, w * 0.6, 8.0 * s, Color(0, 0, 0, 0.25))
	var pts := PackedVector2Array([Vector2(x - w * 0.45, y), Vector2(x - w * 0.5, y - h * 0.7), Vector2(x - w * 0.2, y - h), Vector2(x + w * 0.3, y - h * 0.95), Vector2(x + w * 0.5, y - h * 0.6), Vector2(x + w * 0.45, y)])
	var cols := PackedColorArray()
	for p in pts:
		cols.append(Gfx._a(Gfx.C("#e1f5fe").lerp(Gfx.C("#4fc3f7"), clampf((p.y - (y - h)) / h, 0.0, 1.0))))
	c.draw_polygon(pts, cols)
	var cl := pts.duplicate(); cl.append(pts[0])
	c.draw_polyline(cl, Gfx._a(Gfx.C("#0288d1")), 3.0 * s, true)
	Gfx.line(c, x - w * 0.25, y - h * 0.8, x - w * 0.1, y - h * 0.3, Color(1, 1, 1, 0.8), 3.0 * s)

static func _icepatch(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	Gfx.ellipse(c, x, y - 4.0 * s, w * 0.55, w * 0.17, Color(0.51, 0.83, 0.98, 0.85))
	Gfx.ellipse_line(c, x, y - 4.0 * s, w * 0.55, w * 0.17, Gfx.C("#e1f5fe"), 2.0 * s)
	Gfx.poly_line(c, [[x - w * 0.3, y - 6.0 * s], [x, y - 9.0 * s], [x + w * 0.25, y - 4.0 * s]], Color(1, 1, 1, 0.9), 2.0 * s)

static func _table(c: CanvasItem, s: float, x: float, y: float) -> void:
	var w := Gfx.LW * s * 0.96
	var top := 95.0 * s
	Gfx.ellipse(c, x, y, w * 0.5, 8.0 * s, Color(0, 0, 0, 0.25))
	Gfx.rect(c, x - w * 0.42, y - top, 8.0 * s, top, Gfx.C("#6d4c41"))
	Gfx.rect(c, x + w * 0.42 - 8.0 * s, y - top, 8.0 * s, top, Gfx.C("#6d4c41"))
	Gfx.rect(c, x - w * 0.5, y - top - 8.0 * s, w, 26.0 * s, Gfx.C("#fafafa"))
	for i in [0, 2, 4]:
		Gfx.rect(c, x - w * 0.5 + i * w / 6.0, y - top - 8.0 * s, w / 6.0, 26.0 * s, Gfx.C("#c62828"))
	Gfx.circle(c, x, y - top - 16.0 * s, 7.0 * s, Gfx.C("#fff9c4"))

static func _cart(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var h := 70.0 * s
	Gfx.ellipse(c, x, y, w * 0.5, 7.0 * s, Color(0, 0, 0, 0.25))
	Gfx.rect(c, x - w * 0.42, y - h, w * 0.84, 10.0 * s, Gfx.C("#b0bec5"))
	Gfx.rect(c, x - w * 0.42, y - h * 0.45, w * 0.84, 8.0 * s, Gfx.C("#b0bec5"))
	Gfx.rect(c, x - w * 0.4, y - h, 5.0 * s, h, Gfx.C("#b0bec5"))
	Gfx.rect(c, x + w * 0.4 - 5.0 * s, y - h, 5.0 * s, h, Gfx.C("#b0bec5"))
	for q in [-1, 1]:
		Gfx.circle(c, x + q * w * 0.34, y - 6.0 * s, 7.0 * s, Gfx.C("#212121"))
	var dome := PackedVector2Array()
	for i in 13:
		var a := PI + PI * float(i) / 12.0
		dome.append(Vector2(x + cos(a) * w * 0.3, y - h - 4.0 * s + sin(a) * w * 0.3))
	c.draw_colored_polygon(dome, Gfx._a(Gfx.C("#e0e0e0")))
	Gfx.circle(c, x, y - h - w * 0.3 - 6.0 * s, 4.0 * s, Gfx.C("#9e9e9e"))

static func _flour(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	Gfx.ellipse(c, x, y - 4.0 * s, w * 0.55, w * 0.17, Gfx.C("#fafafa"))
	Gfx.ellipse_line(c, x, y - 4.0 * s, w * 0.55, w * 0.17, Gfx.C("#bdbdbd"), 2.0 * s)
	for i in 4:
		Gfx.circle(c, x + sin(t * 2.0 + i * 2.0) * w * 0.3, y - (14.0 + i * 10.0) * s, (8.0 + i * 2.0) * s, Color(1, 1, 1, 0.6))

static func _oven(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var h := 140.0 * s
	Gfx.ellipse(c, x, y, w * 0.6, 8.0 * s, Color(0, 0, 0, 0.25))
	Gfx.rrect(c, x - w / 2, y - h, w, h, 10.0 * s, Gfx.C("#4e342e"))
	Gfx.quad_grad(c, Vector2(x - w * 0.36, y - h * 0.8), Vector2(x + w * 0.36, y - h * 0.8), Vector2(x + w * 0.36, y - h * 0.25), Vector2(x - w * 0.36, y - h * 0.25), Gfx.C("#ffeb3b"), Gfx.C("#ffeb3b"), Gfx.C("#e65100"), Gfx.C("#e65100"))
	Gfx.rrect_line(c, x - w * 0.36, y - h * 0.8, w * 0.72, h * 0.55, 8.0 * s, Gfx.C("#8d6e63"), 3.0 * s)
	Gfx.rect(c, x - w * 0.28, y - h * 0.42, w * 0.56, 8.0 * s, Gfx.C("#ffcc80"))
	Gfx.rect(c, x - w * 0.3, y - h * 0.95, w * 0.6, 6.0 * s, Gfx.C("#bdbdbd"))

static func _hang(c: CanvasItem, o: Dictionary, s: float, x: float, y: float, w: float) -> void:
	var zi: int = o.get("zi", 0)
	Gfx.ellipse(c, x, y, w * 0.45, 6.0 * s, Color(0, 0, 0, 0.2))
	Gfx.line(c, x - w * 0.3, y - 240.0 * s, x - w * 0.3, y - 125.0 * s, Gfx.C("#546e7a"), 3.0 * s)
	Gfx.line(c, x + w * 0.3, y - 240.0 * s, x + w * 0.3, y - 125.0 * s, Gfx.C("#546e7a"), 3.0 * s)
	if zi == 1:
		for a in [-0.32, 0.0, 0.32]:
			Gfx.circle(c, x + a * w, y - 150.0 * s, 20.0 * s, Gfx.C("#b3e5fc"))
			Gfx.ellipse_line(c, x + a * w, y - 150.0 * s, 20.0 * s, 20.0 * s, Gfx.C("#4fc3f7"), 2.0 * s)
	elif zi == 2:
		Gfx.rrect(c, x - w * 0.42, y - 135.0 * s, w * 0.84, 16.0 * s, 6.0 * s, Gfx.C("#ffe082"))
		for a in [-0.3, 0.0, 0.3]:
			Gfx.circle(c, x + a * w, y - 143.0 * s, 9.0 * s, Gfx.C("#fff8c4"))
	else:
		Gfx.ellipse(c, x, y - 130.0 * s, w * 0.46, w * 0.16, Gfx.C("#37474f"))
		Gfx.ellipse(c, x, y - 134.0 * s, w * 0.38, w * 0.11, Gfx.C("#78909c"))
		Gfx.rect(c, x + w * 0.44, y - 134.0 * s, w * 0.28, 8.0 * s, Gfx.C("#5d4037"))

static func _mouse(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	Gfx.ellipse(c, x, y, w * 0.3, 6.0 * s, Color(0, 0, 0, 0.25))
	Gfx.poly_line(c, [[x + w * 0.22, y - 12.0 * s], [x + w * 0.5, y - 5.0 * s + sin(t * 14.0) * 5.0 * s], [x + w * 0.4, y - 28.0 * s]], Gfx.C("#e0a0a8"), 3.0 * s)
	Gfx.ellipse(c, x, y - 16.0 * s, w * 0.28, 15.0 * s, Gfx.C("#9e9e9e"))
	Gfx.ellipse(c, x - w * 0.22, y - 14.0 * s, w * 0.12, 8.0 * s, Gfx.C("#bdbdbd"))
	Gfx.circle(c, x - w * 0.12, y - 30.0 * s, 7.0 * s, Gfx.C("#e0a0a8"))
	Gfx.circle(c, x + w * 0.05, y - 30.0 * s, 7.0 * s, Gfx.C("#e0a0a8"))
	Gfx.circle(c, x - w * 0.2, y - 18.0 * s, 2.5 * s, Gfx.C("#212121"))

static func _blob(c: CanvasItem, o: Dictionary, s: float, x: float, y: float, w: float) -> void:
	var dough: bool = o.t == "dough"
	Gfx.ellipse(c, x, y - 5.0 * s, w * 0.5, w * 0.17, Gfx.C("#f1dcae") if dough else Gfx.C("#c62828"))
	Gfx.ellipse_line(c, x, y - 5.0 * s, w * 0.5, w * 0.17, Gfx.C("#c9a66b") if dough else Gfx.C("#7f0000"), 2.0 * s)
	for a in [-0.3, 0.1, 0.35]:
		Gfx.circle(c, x + a * w, y - (16.0 if dough else 12.0) * s, (10.0 if dough else 8.0) * s, Gfx.C("#f1dcae") if dough else Gfx.C("#e53935"))

static func _snowb(c: CanvasItem, s: float, x: float, y: float) -> void:
	var R := 38.0 * s
	Gfx.ellipse(c, x, y, R, 7.0 * s, Color(0, 0, 0, 0.25))
	Gfx.circle(c, x, y - R, R, Gfx.C("#64b5f6"))
	Gfx.circle(c, x - R * 0.05, y - R * 1.05, R * 0.92, Gfx.C("#90caf9"))
	Gfx.circle(c, x - R * 0.3, y - R * 1.3, R * 0.45, Color.WHITE)

static func _chair(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	Gfx.ellipse(c, x, y, w * 0.4, 6.0 * s, Color(0, 0, 0, 0.25))
	Gfx.rect(c, x - w * 0.33, y - 50.0 * s, 7.0 * s, 50.0 * s, Gfx.C("#6d3b1f"))
	Gfx.rect(c, x + w * 0.33 - 7.0 * s, y - 50.0 * s, 7.0 * s, 50.0 * s, Gfx.C("#6d3b1f"))
	Gfx.rrect(c, x - w * 0.38, y - 86.0 * s, w * 0.76, 36.0 * s, 5.0 * s, Gfx.C("#8d5a2b"))
	Gfx.rrect(c, x - w * 0.34, y - 82.0 * s, w * 0.68, 28.0 * s, 4.0 * s, Gfx.C("#b71c1c"))

static func _vent(c: CanvasItem, o: Dictionary, s: float, x: float, y: float, w: float, t: float) -> void:
	var ph: float = o.get("ph", 0.0)
	var on := ph >= 0.55
	var wn := ph >= 0.35 and ph < 0.55
	var ice: bool = o.get("zi", 0) == 1
	var bw := w * 0.8
	Gfx.ellipse(c, x, y - 3.0 * s, bw * 0.5, bw * 0.16, Gfx.C("#263238"))
	Gfx.ellipse_line(c, x, y - 3.0 * s, bw * 0.5, bw * 0.16, Gfx.C("#546e7a"), 2.0 * s)
	for i in range(-2, 3):
		Gfx.line(c, x + i * bw * 0.1, y - 3.0 * s - bw * 0.13, x + i * bw * 0.1, y - 3.0 * s + bw * 0.13, Gfx.C("#455a64"), 1.5)
	if wn:
		var a := 0.25 + 0.25 * sin(t * 30.0)
		Gfx.ellipse(c, x, y - 3.0 * s, bw * 0.55, bw * 0.2, Color(0.5, 0.83, 0.98, a) if ice else Color(1.0, 0.32, 0.13, a))
	if on:
		for i in range(-2, 3):
			var hh := (70.0 + 30.0 * sin(t * 25.0 + i * 2.0) + (25.0 if i == 0 else 0.0)) * s
			var xx := x + i * bw * 0.16
			var top: Color = Gfx.C("#4fc3f7") if ice else Gfx.C("#e53935")
			var bot: Color = Gfx.C("#e1f5fe") if ice else Gfx.C("#ffeb3b")
			Gfx.quad_grad(c, Vector2(xx - bw * 0.07, y), Vector2(xx + bw * 0.07, y), Vector2(xx + bw * 0.02, y - hh), Vector2(xx - bw * 0.02, y - hh), bot, bot, top, top)

# ---------- sefin firlattigi pasta / kar topu ----------
static func knife(c: CanvasItem, q: Dictionary, t: float) -> void:
	var s := Gfx.S(5.0)
	var x := Gfx.Xz(q.l, 5.0)
	var y := Gfx.Yz(5.0)
	if q.t > 0.0:
		var a := 0.35 + 0.3 * sin(t * 20.0)
		Gfx.ellipse(c, x, y, Gfx.LW * s * 0.4, Gfx.LW * s * 0.14, Color(1, 0.16, 0.16, a))
		Gfx.ellipse_line(c, x, y, Gfx.LW * s * 0.4, Gfx.LW * s * 0.14, Gfx.C("#ff5252"), 3.0)
		Gfx.text(c, "!", x, y - 8, 30, Color.WHITE)
	elif q.get("k", "") == "ice":
		Gfx.circle(c, x, y - 60, 42, Color.WHITE)
		Gfx.ellipse_line(c, x, y - 60, 42, 42, Gfx.C("#81d4fa"), 3.0)
		Gfx.circle(c, x - 12, y - 72, 12, Gfx.C("#e1f5fe"))
	else:
		Gfx.ellipse(c, x, y - 40, 44, 24, Gfx.C("#d9a066"))
		Gfx.ellipse_line(c, x, y - 40, 44, 24, Gfx.C("#8d5a2b"), 3.0)
		Gfx.ellipse(c, x, y - 56, 34, 14, Color.WHITE)
		Gfx.circle(c, x, y - 70, 8, Gfx.C("#e53935"))
