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
			"oven": _oven(c, s, x, y, w, t)
			"hang": _hang(c, o, s, x, y, w)
			"mouse": _mouse(c, s, x, y, w, t)
			"sauce", "dough": _blob(c, o, s, x, y, w)
			"snowball": _snowb(c, s, x, y)
			"chair": _chair(c, s, x, y, w)
			"vent": _vent(c, o, s, x, y, w, t)
		if far:
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	Gfx.galpha = 1.0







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

static func _fridge(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var h := 175.0 * s
	var OL := Gfx.OL
	Gfx.soft_shadow(c, x, y, w * 0.55, 8.0 * s)
	Gfx.rect(c, x - w * 0.4, y - 4.0 * s, 8.0 * s, 5.0 * s, Gfx.C("#37474f"))
	Gfx.rect(c, x + w * 0.4 - 8.0 * s, y - 4.0 * s, 8.0 * s, 5.0 * s, Gfx.C("#37474f"))
	Gfx.rrect(c, x - w / 2 - 1.5 * s, y - h - 1.5 * s, w + 3.0 * s, h - 2.0 * s, 10.0 * s, OL)
	Gfx.hgrad_r(c, x - w / 2, y - h, w, h - 5.0 * s, 8.0 * s, Gfx.C("#b0bec5"), Gfx.C("#f7f9fa"), Gfx.C("#9fb0b8"))
	# kapi cizgisi + golge
	var sy := y - h * 0.62
	Gfx.line(c, x - w / 2 + 2.0 * s, sy + 1.5 * s, x + w / 2 - 2.0 * s, sy + 1.5 * s, Color(1, 1, 1, 0.7), 1.5 * s)
	Gfx.line(c, x - w / 2 + 1.0 * s, sy, x + w / 2 - 1.0 * s, sy, Color(0.2, 0.28, 0.32, 0.8), 2.5 * s)
	# yansima
	Gfx.poly(c, [[x - w * 0.42, y - h + 6.0 * s], [x - w * 0.28, y - h + 6.0 * s], [x - w * 0.4, y - h * 0.64], [x - w * 0.46, y - h * 0.64]], Color(1, 1, 1, 0.35))
	# tutamaclar
	for hh in [[0.92, 0.2], [0.55, 0.3]]:
		Gfx.rrect(c, x + w * 0.29, y - h * hh[0], 7.0 * s, h * hh[1], 3.0 * s, Gfx.C("#37474f"))
		Gfx.rrect(c, x + w * 0.29 + 1.5 * s, y - h * hh[0] + 2.0 * s, 2.0 * s, h * hh[1] - 4.0 * s, 1.0 * s, Color(1, 1, 1, 0.55))
	# rozet
	Gfx.ellipse(c, x - w * 0.05, y - h * 0.95 + 3.0 * s, w * 0.09, 3.0 * s, Gfx.C("#78909c"))
	# miknatis + not
	Gfx.rrect(c, x - w * 0.3, y - h * 0.8, 15.0 * s, 15.0 * s, 4.0 * s, Gfx.C("#ef5350"))
	Gfx.rrect(c, x - w * 0.3 + 2.0 * s, y - h * 0.8 + 2.0 * s, 5.0 * s, 4.0 * s, 2.0 * s, Color(1, 1, 1, 0.5))
	Gfx.poly(c, [[x - w * 0.12, y - h * 0.74], [x + w * 0.04, y - h * 0.76], [x + w * 0.06, y - h * 0.62], [x - w * 0.1, y - h * 0.6]], Gfx.C("#fffde7"))
	for i in 3:
		Gfx.line(c, x - w * 0.09, y - h * (0.71 - i * 0.03), x + w * 0.03, y - h * (0.72 - i * 0.03), Color(0.3, 0.3, 0.3, 0.6), 1.0 * s)
	Gfx.rrect(c, x - w * 0.12, y - h * 0.62, 9.0 * s, 9.0 * s, 4.0 * s, Gfx.C("#66bb6a"))
	Gfx.rrect_line(c, x - w / 2, y - h, w, h - 5.0 * s, 8.0 * s, Gfx.C("#546e7a"), 1.5 * s)

static func _pot(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	var h := 55.0 * s
	var OL := Gfx.OL
	Gfx.soft_shadow(c, x, y, w * 0.48, 7.0 * s)
	# kulplar
	for q in [-1, 1]:
		Gfx.rrect(c, x + q * w * 0.47 - w * 0.09, y - h * 0.72, w * 0.18, 9.0 * s, 4.0 * s, OL)
		Gfx.rrect(c, x + q * w * 0.47 - w * 0.075, y - h * 0.72 + 1.5 * s, w * 0.15, 6.0 * s, 3.0 * s, Gfx.C("#455a64"))
		Gfx.circle(c, x + q * w * 0.4, y - h * 0.72 + 4.5 * s, 1.8 * s, Gfx.C("#cfd8dc"))
	Gfx.rrect(c, x - w * 0.41, y - h - 1.0 * s, w * 0.82, h + 2.0 * s, 8.0 * s, OL)
	Gfx.hgrad_r(c, x - w * 0.4, y - h, w * 0.8, h, 7.0 * s, Gfx.C("#263238"), Gfx.C("#90a4ae"), Gfx.C("#2c3a42"))
	Gfx.rrect(c, x - w * 0.24, y - h + 8.0 * s, 4.0 * s, h - 16.0 * s, 2.0 * s, Color(1, 1, 1, 0.38))
	Gfx.rect(c, x - w * 0.4, y - h * 0.32, w * 0.8, 2.0 * s, Color(0, 0, 0, 0.25))
	# agiz + corba
	Gfx.ellipse(c, x, y - h, w * 0.44, 10.0 * s, OL)
	Gfx.ellipse(c, x, y - h, w * 0.42, 9.0 * s, Gfx.C("#cfd8dc"))
	Gfx.ellipse(c, x, y - h + 1.0 * s, w * 0.35, 6.5 * s, Gfx.C("#d84315"))
	Gfx.ellipse(c, x - w * 0.05, y - h + 1.0 * s, w * 0.24, 4.0 * s, Gfx.C("#ff7043"))
	for i in 3:
		var bx: float = x + sin(t * 2.0 + i * 2.1) * w * 0.15
		var by := y - h + (0.5 + 1.4 * sin(t * 3.0 + i * 1.7)) * s
		Gfx.circle(c, bx, by, 2.2 * s, Color(1, 0.8, 0.6, 0.9))
	for i in 3:
		var a := 0.35 - i * 0.08
		Gfx.circle(c, x + sin(t * 3.0 + i) * 8.0 * s, y - h - (16.0 + i * 15.0) * s, (6.0 + i * 3.0) * s, Color(1, 1, 1, a))

static func _shelf(c: CanvasItem, s: float, x: float, y: float) -> void:
	var pw := Gfx.LW * s * 0.96
	var OL := Gfx.OL
	var top := y - 118.0 * s
	for q in [-1, 1]:
		var lx: float = x + q * pw * 0.46 - (8.0 * s if q > 0 else 0.0)
		Gfx.rrect(c, lx - 1.0 * s, top, 10.0 * s, 118.0 * s, 2.0 * s, OL)
		Gfx.hgrad(c, lx, top, 8.0 * s, 118.0 * s, Gfx.C("#8d6e63"), Gfx.C("#5d4037"))
		Gfx.rect(c, lx + 1.0 * s, top + 30.0 * s, 1.5 * s, 85.0 * s, Color(1, 1, 1, 0.18))
	Gfx.rrect(c, x - pw / 2 - 1.5 * s, top - 1.5 * s, pw + 3.0 * s, 33.0 * s, 6.0 * s, OL)
	Gfx.rrect(c, x - pw / 2, top, pw, 30.0 * s, 5.0 * s, Gfx.C("#ffb300"))
	var n := 8
	for i in n:
		if i % 2 == 0:
			var x0 := x - pw / 2 + i * pw / n
			var x1 := x0 + pw / n
			var sk := 9.0 * s
			var xa := clampf(x0, x - pw / 2, x + pw / 2)
			var xb := clampf(x1, x - pw / 2, x + pw / 2)
			var xc := clampf(x1 - sk, x - pw / 2, x + pw / 2)
			var xd := clampf(x0 - sk, x - pw / 2, x + pw / 2)
			Gfx.poly(c, [[xa, top + 1.0 * s], [xb, top + 1.0 * s], [xc, top + 29.0 * s], [xd, top + 29.0 * s]], Gfx.C("#212121"))
	Gfx.rect(c, x - pw / 2 + 4.0 * s, top + 2.0 * s, pw - 8.0 * s, 3.0 * s, Color(1, 1, 1, 0.35))
	Gfx.rect(c, x - pw / 2 + 4.0 * s, top + 26.0 * s, pw - 8.0 * s, 3.0 * s, Color(0, 0, 0, 0.25))
	for q in [-1, 1]:
		Gfx.circle(c, x + q * (pw / 2 - 8.0 * s), top + 15.0 * s, 3.0 * s, Gfx.C("#b0bec5"))
		Gfx.circle(c, x + q * (pw / 2 - 8.0 * s) - 0.8 * s, top + 14.0 * s, 1.1 * s, Color.WHITE)
	Gfx.soft_shadow(c, x, y, pw * 0.5, 5.0 * s, 0.08)

static func _oil(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var cy := y - 4.0 * s
	Gfx.ellipse(c, x, cy + 1.5 * s, w * 0.58, w * 0.19, Color(0.55, 0.35, 0.0, 0.35))
	Gfx.ellipse(c, x, cy, w * 0.55, w * 0.17, Color(0.93, 0.66, 0.05, 0.95))
	Gfx.ellipse(c, x, cy - 0.5 * s, w * 0.46, w * 0.13, Color(0.99, 0.82, 0.18, 0.95))
	Gfx.ellipse(c, x + w * 0.05, cy - 1.0 * s, w * 0.3, w * 0.08, Color(1.0, 0.92, 0.45, 0.8))
	Gfx.ellipse_line(c, x, cy, w * 0.55, w * 0.17, Color(0.8, 0.45, 0.0, 0.9), 2.0 * s)
	Gfx.ellipse_line(c, x + w * 0.02, cy - 1.0 * s, w * 0.36, w * 0.1, Color(1.0, 0.45, 0.7, 0.35), 1.5 * s)
	Gfx.ellipse_line(c, x - w * 0.02, cy - 0.5 * s, w * 0.25, w * 0.07, Color(0.3, 0.9, 1.0, 0.35), 1.5 * s)
	Gfx.ellipse(c, x - w * 0.18, y - 7.0 * s, w * 0.13, w * 0.04, Color(1, 1, 1, 0.75))
	Gfx.circle(c, x + w * 0.22, y - 6.0 * s, 2.0 * s, Color(1, 1, 0.8, 0.8))

static func _special(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	Gfx.ellipse(c, x, y - 50.0 * s, w * 0.9, w * 0.6, Color(1.0, 0.6, 0.1, 0.16 + 0.06 * sin(t * 5.0)))
	Gfx.ellipse(c, x, y - 50.0 * s, w * 0.6, w * 0.4, Color(1.0, 0.75, 0.2, 0.1))
	Gfx.soft_shadow(c, x, y, w * 0.5, 8.0 * s, 0.14)
	Gfx.ellipse(c, x, y - 8.0 * s, w * 0.57, 11.0 * s, Gfx.OL)
	Gfx.ellipse(c, x, y - 8.0 * s, w * 0.55, 10.0 * s, Gfx.C("#cfd8dc"))
	Gfx.ellipse(c, x, y - 9.5 * s, w * 0.5, 8.0 * s, Gfx.C("#f5f7f8"))
	var pts := PackedVector2Array()
	for i in 21:
		var a := PI + PI * float(i) / 20.0
		pts.append(Vector2(x + cos(a) * w * 0.46, y - 12.0 * s + sin(a) * 70.0 * s))
	var cols := PackedColorArray()
	for p in pts:
		var k := (p.x - (x - w * 0.46)) / (w * 0.92)
		cols.append(Gfx._a(Gfx.C("#78909c").lerp(Gfx.C("#fafafa"), minf(k * 2.4, 1.0)).lerp(Gfx.C("#607d8b"), maxf(0.0, k * 2.0 - 1.0))))
	c.draw_polygon(pts, cols)
	var ol := pts.duplicate()
	ol.append(pts[0])
	c.draw_polyline(ol, Gfx._a(Gfx.OL), 2.0 * s, true)
	Gfx.ellipse(c, x, y - 12.0 * s, w * 0.46, 3.0 * s, Color(0, 0, 0, 0.25))
	Gfx.sphere(c, x, y - 83.0 * s, 7.5 * s, Gfx.C("#78909c"), Gfx.C("#eceff1"), 5)
	Gfx.line(c, x - w * 0.3, y - 45.0 * s, x - w * 0.12, y - 72.0 * s, Color(1, 1, 1, 0.75), 3.5 * s)
	Gfx.line(c, x - w * 0.36, y - 30.0 * s, x - w * 0.3, y - 40.0 * s, Color(1, 1, 1, 0.5), 2.5 * s)
	Gfx.sparkle(c, x + w * 0.2 + sin(t * 3.0) * 2.0, y - 60.0 * s, 6.0 * s * (0.6 + 0.4 * sin(t * 6.0)))

static func _roll(c: CanvasItem, s: float, x: float, y: float, w: float, o: Dictionary) -> void:
	var R := 36.0 * s
	Gfx.soft_shadow(c, x, y, R, 7.0 * s)
	var RC := [["#546e7a", "#263238", "#90a4ae"], ["#4fc3f7", "#01579b", "#e1f5fe"], ["#f48fb1", "#ad1457", "#ffffff"], ["#ff7043", "#bf360a", "#ffca28"]]
	var rc: Array = RC[int(o.get("zi", 0))] if o.has("vol") else RC[0]
	var rot: float = o.get("rot", 0.0)
	Gfx.circle(c, x, y - R, R + 1.5 * s, Gfx.OL)
	Gfx.circle(c, x, y - R, R, Gfx.C(rc[1]))
	for i in 12:
		var a := rot + i * TAU / 12.0
		Gfx.circle(c, x + cos(a) * R * 0.93, y - R + sin(a) * R * 0.93, R * 0.07, Gfx.C(rc[0]).darkened(0.3))
	Gfx.circle(c, x, y - R, R * 0.86, Gfx.C(rc[0]))
	Gfx.sphere(c, x, y - R, R * 0.72, Gfx.C(rc[0]).darkened(0.15), Gfx.C(rc[2]), 6)
	for i in 4:
		var a := rot + i * PI * 0.5
		Gfx.line(c, x, y - R, x + cos(a) * R * 0.78, y - R + sin(a) * R * 0.78, Gfx.C(rc[1]), 3.0 * s)
		Gfx.line(c, x + cos(a + 0.12) * R * 0.1, y - R + sin(a + 0.12) * R * 0.1, x + cos(a + 0.12) * R * 0.75, y - R + sin(a + 0.12) * R * 0.75, Color(1, 1, 1, 0.3), 1.2 * s)
	Gfx.sphere(c, x, y - R, R * 0.16, Gfx.C("#263238"), Gfx.C("#90a4ae"), 4)
	Gfx.ellipse(c, x - R * 0.35, y - R * 1.5 + R * 0.5, R * 0.18, R * 0.08, Color(1, 1, 1, 0.45), -0.7)

static func _iceblock(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var h := 150.0 * s
	Gfx.soft_shadow(c, x, y, w * 0.58, 8.0 * s)
	Gfx.ellipse(c, x, y - 2.0 * s, w * 0.5, 7.0 * s, Color(0.7, 0.9, 1.0, 0.35))
	var pts := PackedVector2Array([Vector2(x - w * 0.45, y), Vector2(x - w * 0.5, y - h * 0.7), Vector2(x - w * 0.2, y - h), Vector2(x + w * 0.3, y - h * 0.95), Vector2(x + w * 0.5, y - h * 0.6), Vector2(x + w * 0.45, y)])
	var cols := PackedColorArray()
	for p in pts:
		var k := clampf((p.y - (y - h)) / h, 0.0, 1.0)
		var kx := clampf((p.x - (x - w * 0.5)) / w, 0.0, 1.0)
		cols.append(Gfx._a(Gfx.C("#e8f8ff").lerp(Gfx.C("#29a9ee"), k).lerp(Gfx.C("#0a7cc4"), kx * 0.35)))
	c.draw_polygon(pts, cols)
	# yuzeyler
	Gfx.poly(c, [[x - w * 0.2, y - h], [x + w * 0.3, y - h * 0.95], [x + w * 0.05, y - h * 0.62], [x - w * 0.3, y - h * 0.7]], Color(1, 1, 1, 0.45))
	Gfx.poly(c, [[x + w * 0.05, y - h * 0.62], [x + w * 0.5, y - h * 0.6], [x + w * 0.45, y], [x + w * 0.12, y - h * 0.1]], Color(0.0, 0.3, 0.6, 0.22))
	Gfx.poly(c, [[x - w * 0.5, y - h * 0.7], [x - w * 0.3, y - h * 0.7], [x - w * 0.22, y - h * 0.05], [x - w * 0.45, y]], Color(1, 1, 1, 0.2))
	var cl := pts.duplicate()
	cl.append(pts[0])
	c.draw_polyline(cl, Gfx._a(Color(0.0, 0.4, 0.72)), 3.0 * s, true)
	Gfx.line(c, x - w * 0.25, y - h * 0.82, x - w * 0.12, y - h * 0.3, Color(1, 1, 1, 0.85), 3.5 * s)
	Gfx.line(c, x - w * 0.12, y - h * 0.3, x - w * 0.16, y - h * 0.12, Color(1, 1, 1, 0.6), 2.0 * s)
	Gfx.poly_line(c, [[x + w * 0.1, y - h * 0.55], [x + w * 0.2, y - h * 0.4], [x + w * 0.14, y - h * 0.25]], Color(1, 1, 1, 0.5), 1.5 * s)
	Gfx.sparkle(c, x + w * 0.22, y - h * 0.85, 8.0 * s)
	Gfx.sparkle(c, x - w * 0.33, y - h * 0.45, 5.0 * s)

static func _icepatch(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var cy := y - 4.0 * s
	Gfx.ellipse(c, x, cy + 1.5 * s, w * 0.58, w * 0.19, Color(0.05, 0.3, 0.55, 0.35))
	Gfx.ellipse(c, x, cy, w * 0.55, w * 0.17, Color(0.36, 0.74, 0.95, 0.92))
	Gfx.ellipse(c, x, cy - 1.0 * s, w * 0.44, w * 0.12, Color(0.62, 0.88, 1.0, 0.95))
	Gfx.ellipse(c, x - w * 0.1, cy - 2.0 * s, w * 0.24, w * 0.06, Color(0.9, 0.98, 1.0, 0.9))
	Gfx.ellipse_line(c, x, cy, w * 0.55, w * 0.17, Gfx.C("#e1f5fe"), 2.5 * s)
	Gfx.poly_line(c, [[x - w * 0.34, cy - 1.0 * s], [x - w * 0.1, cy - 5.0 * s], [x + w * 0.05, cy - 1.0 * s], [x + w * 0.28, cy - 4.0 * s]], Color(1, 1, 1, 0.9), 1.8 * s)
	Gfx.poly_line(c, [[x + w * 0.05, cy - 1.0 * s], [x + w * 0.1, cy + 3.0 * s]], Color(1, 1, 1, 0.7), 1.3 * s)
	Gfx.sparkle(c, x + w * 0.3, cy - 5.0 * s, 6.0 * s)

static func _table(c: CanvasItem, s: float, x: float, y: float) -> void:
	var w := Gfx.LW * s * 0.96
	var top := 95.0 * s
	var OL := Gfx.OL
	Gfx.soft_shadow(c, x, y, w * 0.5, 8.0 * s)
	for q in [-1, 1]:
		var lx: float = x + q * w * 0.42 - (8.0 * s if q > 0 else 0.0)
		Gfx.rrect(c, lx - 1.0 * s, y - top, 10.0 * s, top, 2.0 * s, OL)
		Gfx.hgrad(c, lx, y - top, 8.0 * s, top, Gfx.C("#8d6e63"), Gfx.C("#4e342e"))
		Gfx.rect(c, lx + 1.0 * s, y - top + 20.0 * s, 1.5 * s, top - 28.0 * s, Color(1, 1, 1, 0.2))
	var y0 := y - top - 8.0 * s
	Gfx.rrect(c, x - w * 0.5 - 1.5 * s, y0 - 1.5 * s, w + 3.0 * s, 29.0 * s, 6.0 * s, OL)
	Gfx.rrect(c, x - w * 0.5, y0, w, 26.0 * s, 5.0 * s, Gfx.C("#fafafa"))
	var n := 8
	for i in n:
		if i % 2 == 0:
			Gfx.rect(c, x - w * 0.5 + i * w / n + 0.5, y0 + 1.0 * s, w / n - 0.5, 24.0 * s, Gfx.C("#c62828"))
	# etek (kivrim) golgesi + yuvarlak kenar
	for i in 8:
		Gfx.circle(c, x - w * 0.5 + (i + 0.5) * w / 8.0, y0 + 26.0 * s, w / 16.0, Gfx.C("#fafafa") if i % 2 else Gfx.C("#c62828"))
	Gfx.rect(c, x - w * 0.5, y0, w, 6.0 * s, Color(1, 1, 1, 0.4))
	Gfx.rect(c, x - w * 0.5, y0 + 18.0 * s, w, 5.0 * s, Color(0, 0, 0, 0.12))
	# mum
	Gfx.rrect(c, x - 4.0 * s, y0 - 15.0 * s, 8.0 * s, 16.0 * s, 2.0 * s, Gfx.C("#fff3c4"))
	Gfx.poly(c, [[x - 3.0 * s, y0 - 15.0 * s], [x + 3.0 * s, y0 - 15.0 * s], [x, y0 - 24.0 * s]], Color(1.0, 0.6, 0.1, 0.9))
	Gfx.circle(c, x, y0 - 19.0 * s, 8.0 * s, Color(1.0, 0.85, 0.3, 0.3))

static func _cart(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var h := 70.0 * s
	var OL := Gfx.OL
	Gfx.soft_shadow(c, x, y, w * 0.5, 7.0 * s)
	var chrome := func(px: float, py: float, pw: float, ph: float) -> void:
		Gfx.rrect(c, px - 1.0 * s, py - 1.0 * s, pw + 2.0 * s, ph + 2.0 * s, 2.0 * s, OL)
		Gfx.hgrad3(c, px, py, pw, ph, Gfx.C("#90a4ae"), Gfx.C("#f1f5f7"), Gfx.C("#78909c"))
	chrome.call(x - w * 0.4, y - h, 5.0 * s, h)
	chrome.call(x + w * 0.4 - 5.0 * s, y - h, 5.0 * s, h)
	chrome.call(x - w * 0.42, y - h * 0.45, w * 0.84, 8.0 * s)
	chrome.call(x - w * 0.42, y - h, w * 0.84, 10.0 * s)
	# kulp
	Gfx.poly_line(c, [[x + w * 0.4, y - h * 0.9], [x + w * 0.52, y - h * 0.95], [x + w * 0.52, y - h * 0.6], [x + w * 0.4, y - h * 0.62]], Gfx.C("#78909c"), 3.0 * s)
	for q in [-1, 1]:
		var wx: float = x + q * w * 0.34
		Gfx.circle(c, wx, y - 7.0 * s, 8.0 * s, Gfx.OL)
		Gfx.circle(c, wx, y - 7.0 * s, 6.5 * s, Gfx.C("#212121"))
		Gfx.circle(c, wx, y - 7.0 * s, 3.2 * s, Gfx.C("#b0bec5"))
		Gfx.circle(c, wx - 0.8 * s, y - 8.0 * s, 1.2 * s, Color.WHITE)
	# kubbe
	var dome := PackedVector2Array()
	var dc := PackedColorArray()
	for i in 13:
		var a := PI + PI * float(i) / 12.0
		var p := Vector2(x + cos(a) * w * 0.3, y - h - 4.0 * s + sin(a) * w * 0.3)
		dome.append(p)
		dc.append(Gfx._a(Gfx.C("#9aa8b0").lerp(Gfx.C("#fafafa"), clampf(1.0 - absf(p.x - (x - w * 0.12)) / (w * 0.4), 0.0, 1.0))))
	c.draw_polygon(dome, dc)
	var dl := dome.duplicate()
	dl.append(dome[0])
	c.draw_polyline(dl, Gfx._a(OL), 1.8 * s, true)
	Gfx.sphere(c, x, y - h - w * 0.3 - 7.0 * s, 4.5 * s, Gfx.C("#78909c"), Gfx.C("#eceff1"), 4)
	Gfx.line(c, x - w * 0.18, y - h - w * 0.12, x - w * 0.1, y - h - w * 0.24, Color(1, 1, 1, 0.8), 2.5 * s)

static func _flour(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	var cy := y - 4.0 * s
	Gfx.ellipse(c, x, cy + 1.5 * s, w * 0.58, w * 0.19, Color(0, 0, 0, 0.16))
	Gfx.ellipse(c, x, cy, w * 0.55, w * 0.17, Gfx.C("#e8e4dc"))
	Gfx.sphere_e(c, x, cy - 6.0 * s, w * 0.42, w * 0.2, Gfx.C("#d8d3c8"), Gfx.C("#ffffff"), 6)
	Gfx.ellipse_line(c, x, cy, w * 0.55, w * 0.17, Gfx.C("#bdb8ac"), 2.0 * s)
	for i in 6:
		var a := t * 1.2 + i * 1.05
		Gfx.circle(c, x + sin(a) * w * 0.32, y - (16.0 + i * 8.0) * s - cos(a * 1.3) * 3.0 * s, (7.0 + i * 1.6) * s, Color(1, 1, 1, 0.5 - i * 0.05))
	for i in 5:
		Gfx.circle(c, x + sin(t * 2.0 + i * 2.4) * w * 0.4, y - (10.0 + (i * 7) % 30) * s, 1.8 * s, Color(1, 1, 1, 0.8))

static func _oven(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	var h := 140.0 * s
	var OL := Gfx.OL
	Gfx.soft_shadow(c, x, y, w * 0.58, 8.0 * s)
	Gfx.rrect(c, x - w / 2 - 1.5 * s, y - h - 1.5 * s, w + 3.0 * s, h + 3.0 * s, 11.0 * s, OL)
	Gfx.hgrad_r(c, x - w / 2, y - h, w, h, 10.0 * s, Gfx.C("#3e2a23"), Gfx.C("#6d4c41"), Gfx.C("#3a2620"))
	# tugla dokusu
	for r in 7:
		var by := y - h * 0.18 - r * h * 0.075
		Gfx.line(c, x - w * 0.46, by, x + w * 0.46, by, Color(0, 0, 0, 0.22), 1.2 * s)
	# ust panel + dugmeler
	Gfx.rrect(c, x - w * 0.45, y - h * 0.97, w * 0.9, h * 0.13, 4.0 * s, Gfx.C("#9e9e9e"))
	Gfx.rect(c, x - w * 0.45, y - h * 0.97, w * 0.9, 3.0 * s, Color(1, 1, 1, 0.5))
	for i in 3:
		var kx := x - w * 0.27 + i * w * 0.27
		Gfx.sphere(c, kx, y - h * 0.905, 5.5 * s, Gfx.C("#424242"), Gfx.C("#e0e0e0"), 4)
	# kapak penceresi
	Gfx.rrect(c, x - w * 0.38, y - h * 0.8, w * 0.76, h * 0.56, 9.0 * s, Gfx.C("#2b1a14"))
	Gfx.quad_grad(c, Vector2(x - w * 0.34, y - h * 0.77), Vector2(x + w * 0.34, y - h * 0.77), Vector2(x + w * 0.34, y - h * 0.27), Vector2(x - w * 0.34, y - h * 0.27), Gfx.C("#ffee58"), Gfx.C("#ffee58"), Gfx.C("#e65100"), Gfx.C("#e65100"))
	for i in 4:
		var fx := x - w * 0.24 + i * w * 0.16
		var fh := (24.0 + 10.0 * sin(t * 14.0 + i * 2.0)) * s
		Gfx.poly(c, [[fx - 6.0 * s, y - h * 0.27], [fx, y - h * 0.27 - fh], [fx + 6.0 * s, y - h * 0.27]], Color(1.0, 0.45, 0.1, 0.85))
		Gfx.poly(c, [[fx - 3.0 * s, y - h * 0.27], [fx, y - h * 0.27 - fh * 0.6], [fx + 3.0 * s, y - h * 0.27]], Color(1.0, 0.92, 0.4, 0.9))
	Gfx.rrect_line(c, x - w * 0.38, y - h * 0.8, w * 0.76, h * 0.56, 9.0 * s, Gfx.C("#a1887f"), 3.0 * s)
	Gfx.poly(c, [[x - w * 0.32, y - h * 0.76], [x - w * 0.12, y - h * 0.76], [x - w * 0.28, y - h * 0.3], [x - w * 0.34, y - h * 0.3]], Color(1, 1, 1, 0.2))
	# kapak kolu
	Gfx.rrect(c, x - w * 0.3, y - h * 0.2, w * 0.6, 7.0 * s, 3.0 * s, Gfx.C("#cfd8dc"))
	Gfx.rect(c, x - w * 0.28, y - h * 0.2 + 1.0 * s, w * 0.56, 2.0 * s, Color(1, 1, 1, 0.7))
	Gfx.rect(c, x - w * 0.46, y - 6.0 * s, w * 0.92, 6.0 * s, Gfx.C("#2b1a14"))

static func _hang(c: CanvasItem, o: Dictionary, s: float, x: float, y: float, w: float) -> void:
	var zi: int = o.get("zi", 0)
	Gfx.soft_shadow(c, x, y, w * 0.45, 6.0 * s, 0.1)
	for q in [-1, 1]:
		var cx: float = x + q * w * 0.3
		var yy := y - 240.0 * s
		while yy < y - 128.0 * s:
			Gfx.ellipse_line(c, cx, yy + 4.0 * s, 2.2 * s, 4.0 * s, Gfx.C("#78909c"), 1.6 * s)
			yy += 7.0 * s
	if zi == 1:
		for a in [-0.32, 0.0, 0.32]:
			var bx: float = x + a * w
			var by := y - 150.0 * s
			Gfx.sphere(c, bx, by, 20.0 * s, Gfx.C("#4fc3f7"), Gfx.C("#e6f7ff"), 6)
			Gfx.ellipse_line(c, bx, by, 20.0 * s, 20.0 * s, Gfx.C("#0288d1"), 2.0 * s)
			Gfx.sparkle(c, bx - 6.0 * s, by - 8.0 * s, 5.0 * s)
	elif zi == 2:
		Gfx.rrect(c, x - w * 0.43, y - 136.0 * s, w * 0.86, 19.0 * s, 7.0 * s, Gfx.OL)
		Gfx.vgrad_r(c, x - w * 0.42, y - 135.0 * s, w * 0.84, 16.0 * s, 6.0 * s, Gfx.C("#ffe9a0"), Gfx.C("#d4a017"))
		for a in [-0.3, 0.0, 0.3]:
			Gfx.sphere(c, x + a * w, y - 143.0 * s, 9.0 * s, Gfx.C("#ffd54f"), Gfx.C("#fffde7"), 5)
			Gfx.circle(c, x + a * w, y - 143.0 * s, 15.0 * s, Color(1, 0.9, 0.4, 0.15))
	else:
		Gfx.rrect(c, x + w * 0.4, y - 135.0 * s, w * 0.34, 10.0 * s, 4.0 * s, Gfx.OL)
		Gfx.rrect(c, x + w * 0.42, y - 134.0 * s, w * 0.3, 8.0 * s, 3.0 * s, Gfx.C("#6d4c41"))
		Gfx.ellipse(c, x, y - 128.0 * s, w * 0.48, w * 0.17, Gfx.OL)
		Gfx.ellipse(c, x, y - 130.0 * s, w * 0.46, w * 0.16, Gfx.C("#37474f"))
		Gfx.ellipse(c, x, y - 134.0 * s, w * 0.39, w * 0.115, Gfx.C("#90a4ae"))
		Gfx.ellipse(c, x - w * 0.05, y - 135.0 * s, w * 0.2, w * 0.05, Color(1, 1, 1, 0.45))
		Gfx.circle(c, x + w * 0.46, y - 130.0 * s, 1.6 * s, Gfx.C("#cfd8dc"))

static func _mouse(c: CanvasItem, s: float, x: float, y: float, w: float, t: float) -> void:
	Gfx.soft_shadow(c, x, y, w * 0.3, 6.0 * s)
	Gfx.poly_line(c, [[x + w * 0.2, y - 12.0 * s], [x + w * 0.35, y - 4.0 * s + sin(t * 14.0) * 5.0 * s], [x + w * 0.5, y - 10.0 * s + sin(t * 14.0 + 1.0) * 5.0 * s], [x + w * 0.45, y - 26.0 * s]], Gfx.C("#d98e9a"), 3.0 * s)
	Gfx.ellipse(c, x, y - 16.0 * s, w * 0.29, 16.0 * s, Gfx.OL)
	Gfx.sphere_e(c, x, y - 16.0 * s, w * 0.28, 15.0 * s, Gfx.C("#757575"), Gfx.C("#d6d6d6"), 6)
	Gfx.ellipse(c, x - w * 0.14, y - 10.0 * s, w * 0.15, 7.0 * s, Gfx.C("#e0e0e0"))
	for q in [-0.14, 0.04]:
		Gfx.circle(c, x + q * w, y - 31.0 * s, 8.0 * s, Gfx.OL)
		Gfx.circle(c, x + q * w, y - 31.0 * s, 6.8 * s, Gfx.C("#9e9e9e"))
		Gfx.circle(c, x + q * w, y - 31.0 * s, 4.6 * s, Gfx.C("#f4a6b4"))
	Gfx.circle(c, x - w * 0.27, y - 13.0 * s, 3.2 * s, Gfx.C("#ff6f91"))
	Gfx.circle(c, x - w * 0.2, y - 19.0 * s, 3.2 * s, Color.WHITE)
	Gfx.circle(c, x - w * 0.19, y - 19.0 * s, 2.0 * s, Gfx.C("#111111"))
	Gfx.circle(c, x - w * 0.185, y - 19.7 * s, 0.7 * s, Color.WHITE)
	for k in [-1, 0, 1]:
		Gfx.line(c, x - w * 0.24, y - 13.0 * s, x - w * 0.42, y - (13.0 - k * 4.0) * s, Color(1, 1, 1, 0.8), 1.0 * s)

static func _blob(c: CanvasItem, o: Dictionary, s: float, x: float, y: float, w: float) -> void:
	var dough: bool = o.t == "dough"
	var base := Gfx.C("#f1dcae") if dough else Gfx.C("#c62828")
	var edge := Gfx.C("#b88e4a") if dough else Gfx.C("#6a0000")
	var hi := Gfx.C("#fff6dc") if dough else Gfx.C("#ff8a80")
	var cy := y - 5.0 * s
	Gfx.ellipse(c, x, cy + 1.5 * s, w * 0.54, w * 0.19, Color(0, 0, 0, 0.22))
	Gfx.ellipse(c, x, cy, w * 0.5, w * 0.17, edge)
	Gfx.ellipse(c, x, cy - 1.0 * s, w * 0.47, w * 0.15, base)
	for a in [-0.3, 0.1, 0.35]:
		var r := (10.0 if dough else 8.0) * s
		var by := y - (16.0 if dough else 12.0) * s
		Gfx.sphere(c, x + a * w, by, r, base.darkened(0.15), hi, 5)
		Gfx.circle(c, x + a * w - r * 0.3, by - r * 0.35, r * 0.2, Color(1, 1, 1, 0.8))
	Gfx.ellipse(c, x - w * 0.2, cy - 2.0 * s, w * 0.1, w * 0.03, Color(1, 1, 1, 0.55))
	Gfx.ellipse_line(c, x, cy, w * 0.5, w * 0.17, edge, 1.8 * s)

static func _snowb(c: CanvasItem, s: float, x: float, y: float) -> void:
	var R := 38.0 * s
	Gfx.soft_shadow(c, x, y, R, 7.0 * s)
	Gfx.circle(c, x, y - R, R + 1.5 * s, Color(0.1, 0.3, 0.55, 0.6))
	Gfx.sphere(c, x, y - R, R, Gfx.C("#5b9ee0"), Gfx.C("#ffffff"), 9)
	for i in 6:
		var a := i * 1.1 + 0.4
		Gfx.circle(c, x + cos(a) * R * 0.55, y - R + sin(a) * R * 0.5, 2.2 * s, Color(0.5, 0.75, 1.0, 0.55))
	Gfx.sparkle(c, x - R * 0.4, y - R * 1.45, 7.0 * s)
	Gfx.circle(c, x - R * 0.5, y - R * 1.5, R * 0.14, Color(1, 1, 1, 0.9))

static func _chair(c: CanvasItem, s: float, x: float, y: float, w: float) -> void:
	var OL := Gfx.OL
	Gfx.soft_shadow(c, x, y, w * 0.4, 6.0 * s)
	for q in [-1, 1]:
		var lx: float = x + q * w * 0.33 - (7.0 * s if q > 0 else 0.0)
		Gfx.rrect(c, lx - 1.0 * s, y - 50.0 * s, 9.0 * s, 50.0 * s, 2.0 * s, OL)
		Gfx.hgrad(c, lx, y - 50.0 * s, 7.0 * s, 50.0 * s, Gfx.C("#8a5430"), Gfx.C("#4e2a12"))
	Gfx.rrect(c, x - w * 0.39, y - 87.0 * s, w * 0.78, 38.0 * s, 6.0 * s, OL)
	Gfx.vgrad_r(c, x - w * 0.38, y - 86.0 * s, w * 0.76, 36.0 * s, 5.0 * s, Gfx.C("#a9693a"), Gfx.C("#7a4620"))
	Gfx.vgrad_r(c, x - w * 0.33, y - 81.0 * s, w * 0.66, 27.0 * s, 4.0 * s, Gfx.C("#d32f2f"), Gfx.C("#8e1212"))
	for i in 3:
		var bx: float = x - w * 0.2 + i * w * 0.2
		Gfx.circle(c, bx, y - 67.0 * s, 2.6 * s, Gfx.C("#ffcdd2"))
		Gfx.circle(c, bx, y - 67.0 * s, 1.2 * s, Gfx.C("#7f0000"))
	Gfx.rect(c, x - w * 0.31, y - 80.0 * s, w * 0.62, 3.0 * s, Color(1, 1, 1, 0.28))
	Gfx.line(c, x - w * 0.31, y - 55.0 * s, x + w * 0.31, y - 55.0 * s, Color(1, 0.8, 0.5, 0.6), 1.0 * s)

static func _vent(c: CanvasItem, o: Dictionary, s: float, x: float, y: float, w: float, t: float) -> void:
	var ph: float = o.get("ph", 0.0)
	var on := ph >= 0.55
	var wn := ph >= 0.35 and ph < 0.55
	var ice: bool = o.get("zi", 0) == 1
	var bw := w * 0.8
	var cy := y - 3.0 * s
	Gfx.ellipse(c, x, cy + 1.5 * s, bw * 0.55, bw * 0.19, Color(0, 0, 0, 0.25))
	Gfx.ellipse(c, x, cy, bw * 0.52, bw * 0.17, Gfx.C("#78909c"))
	Gfx.ellipse(c, x, cy, bw * 0.47, bw * 0.15, Gfx.C("#1c262b"))
	if on or wn:
		var gl := Color(0.5, 0.83, 0.98, 0.5) if ice else Color(1.0, 0.4, 0.1, 0.55)
		Gfx.ellipse(c, x, cy, bw * 0.42, bw * 0.13, gl)
	for i in range(-2, 3):
		Gfx.line(c, x + i * bw * 0.1, cy - bw * 0.13, x + i * bw * 0.1, cy + bw * 0.13, Gfx.C("#546e7a"), 2.0 * s)
	Gfx.ellipse_line(c, x, cy, bw * 0.52, bw * 0.17, Gfx.C("#cfd8dc"), 2.0 * s)
	for q in [-1, 1]:
		Gfx.circle(c, x + q * bw * 0.45, cy, 1.8 * s, Gfx.C("#cfd8dc"))
	if wn:
		var a := 0.25 + 0.25 * sin(t * 30.0)
		Gfx.ellipse(c, x, cy, bw * 0.58, bw * 0.21, Color(0.5, 0.83, 0.98, a) if ice else Color(1.0, 0.32, 0.13, a))
	if on:
		for i in range(-2, 3):
			var hh := (70.0 + 30.0 * sin(t * 25.0 + i * 2.0) + (25.0 if i == 0 else 0.0)) * s
			var xx := x + i * bw * 0.16
			var top: Color = Gfx.C("#4fc3f7") if ice else Gfx.C("#e53935")
			var mid: Color = Gfx.C("#b3e5fc") if ice else Gfx.C("#ff9800")
			var bot: Color = Gfx.C("#ffffff") if ice else Gfx.C("#fff59d")
			Gfx.quad_grad(c, Vector2(xx - bw * 0.075, cy), Vector2(xx + bw * 0.075, cy), Vector2(xx + bw * 0.04, cy - hh * 0.5), Vector2(xx - bw * 0.04, cy - hh * 0.5), bot, bot, mid, mid)
			Gfx.quad_grad(c, Vector2(xx - bw * 0.04, cy - hh * 0.5), Vector2(xx + bw * 0.04, cy - hh * 0.5), Vector2(xx + bw * 0.012, cy - hh), Vector2(xx - bw * 0.012, cy - hh), mid, mid, top, top)
		for i in 4:
			Gfx.circle(c, x + sin(t * 7.0 + i * 2.0) * bw * 0.3, cy - (30.0 + fmod(t * 80.0 + i * 37.0, 70.0)) * s, 1.8 * s, Color(1, 0.9, 0.4, 0.8) if not ice else Color(1, 1, 1, 0.9))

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
		var cc := Gfx.C(col)
		var pulse := 1.0 + 0.08 * sin(t * 6.0)
		Gfx.circle(c, x, y, 30.0 * s * pulse, Color(cc.r, cc.g, cc.b, 0.16))
		Gfx.circle(c, x, y, 25.0 * s * pulse, Color(cc.r, cc.g, cc.b, 0.25))
		Gfx.circle(c, x, y, 20.0 * s, Gfx.OL)
		Gfx.sphere(c, x, y, 18.5 * s, cc.darkened(0.25), cc.lightened(0.55), 8)
		Gfx.ellipse_line(c, x, y, 18.5 * s, 18.5 * s, Color(1, 1, 1, 0.7), 1.6 * s)
		match k:
			"mag":
				Gfx.poly_line(c, [[x - 7 * s, y + 8 * s], [x - 7 * s, y - 2 * s], [x - 3 * s, y - 8 * s], [x + 3 * s, y - 8 * s], [x + 7 * s, y - 2 * s], [x + 7 * s, y + 8 * s]], Gfx.OL, 8.0 * s)
				Gfx.poly_line(c, [[x - 7 * s, y + 4 * s], [x - 7 * s, y - 2 * s], [x - 3 * s, y - 8 * s], [x + 3 * s, y - 8 * s], [x + 7 * s, y - 2 * s], [x + 7 * s, y + 4 * s]], Color.WHITE, 4.5 * s)
				Gfx.rect(c, x - 9.5 * s, y + 3 * s, 5 * s, 6 * s, Gfx.C("#e53935"))
				Gfx.rect(c, x + 4.5 * s, y + 3 * s, 5 * s, 6 * s, Gfx.C("#e53935"))
			"shd":
				var sp := [[x - 9 * s, y - 9 * s], [x + 9 * s, y - 9 * s], [x + 9 * s, y + 1 * s], [x, y + 11 * s], [x - 9 * s, y + 1 * s]]
				Gfx.poly(c, sp, Gfx.OL)
				Gfx.poly(c, [[x - 7.2 * s, y - 7.2 * s], [x + 7.2 * s, y - 7.2 * s], [x + 7.2 * s, y + 0.3 * s], [x, y + 8.6 * s], [x - 7.2 * s, y + 0.3 * s]], Color.WHITE)
				Gfx.poly(c, [[x, y - 7.2 * s], [x + 7.2 * s, y - 7.2 * s], [x + 7.2 * s, y + 0.3 * s], [x, y + 8.6 * s]], Gfx.C("#1e88e5"))
				Gfx.poly(c, [[x - 7.2 * s, y - 7.2 * s], [x, y - 7.2 * s], [x, y + 8.6 * s], [x - 7.2 * s, y + 0.3 * s]], Gfx.C("#64b5f6"))
			_:
				Gfx.text(c, "x2", x, y + 1.0 * s, maxf(8.0, 17.0 * s), Gfx.OL, "center", false)
				Gfx.text(c, "x2", x, y, maxf(8.0, 17.0 * s), Color.WHITE, "center", false)
		Gfx.sparkle(c, x - 10.0 * s, y - 12.0 * s, 7.0 * s * (0.6 + 0.4 * sin(t * 7.0)))
	else:
		var ph := absf(cos(t * 5.0 + z))
		var rw := 14.0 * s * (0.18 + 0.82 * ph)
		var r := 14.0 * s
		Gfx.ellipse(c, x, y + r + 4.0 * s, r * 0.8, 3.0 * s, Color(0, 0, 0, 0.14))
		Gfx.ellipse(c, x + 2.0 * s * (1.0 - ph) , y, rw + 1.8 * s, r + 1.0 * s, Gfx.OL)
		Gfx.ellipse(c, x + 1.5 * s * (1.0 - ph), y, rw, r, Gfx.C("#c77800"))
		Gfx.ellipse(c, x, y, rw, r, Gfx.C("#ffc107"))
		Gfx.ellipse(c, x, y, rw * 0.78, r * 0.78, Gfx.C("#ffe082"))
		Gfx.ellipse_line(c, x, y, rw * 0.78, r * 0.78, Gfx.C("#e09a00"), 1.4 * s)
		if ph > 0.45:
			Gfx.poly(c, [[x, y - 7 * s], [x + rw * 0.28, y - 1.5 * s], [x + rw * 0.55, y - 1.5 * s], [x + rw * 0.2, y + 2 * s], [x + rw * 0.35, y + 7 * s], [x, y + 3.5 * s], [x - rw * 0.35, y + 7 * s], [x - rw * 0.2, y + 2 * s], [x - rw * 0.55, y - 1.5 * s], [x - rw * 0.28, y - 1.5 * s]], Gfx.C("#e09a00"))
		Gfx.ellipse(c, x - rw * 0.35, y - r * 0.4, rw * 0.22, r * 0.18, Color(1, 1, 1, 0.7), -0.6)
		if fmod(t * 1.3 + z * 0.37, 2.0) < 0.2:
			Gfx.sparkle(c, x + rw * 0.6, y - r * 0.7, 6.0 * s)
	Gfx.galpha = 1.0


# ---------- sefin firlattigi pasta / kar topu ----------
static func knife(c: CanvasItem, q: Dictionary, t: float) -> void:
	var s := Gfx.S(5.0)
	var x := Gfx.Xz(q.l, 5.0)
	var y := Gfx.Yz(5.0)
	if q.t > 0.0:
		var a := 0.35 + 0.3 * sin(t * 20.0)
		Gfx.ellipse(c, x, y, Gfx.LW * s * 0.4, Gfx.LW * s * 0.14, Color(1, 0.16, 0.16, a))
		Gfx.ellipse_line(c, x, y, Gfx.LW * s * 0.4, Gfx.LW * s * 0.14, Gfx.C("#ff5252"), 3.0)
		Gfx.poly(c, [[x, y - 30], [x + 20, y + 2], [x - 20, y + 2]], Gfx.OL)
		Gfx.poly(c, [[x, y - 25], [x + 15, y - 1], [x - 15, y - 1]], Gfx.C("#ffca28"))
		Gfx.text(c, "!", x, y - 8, 26, Gfx.OL)
	elif q.get("k", "") == "ice":
		var rot := t * 6.0
		Gfx.soft_shadow(c, x, y, 40, 9, 0.2)
		Gfx.circle(c, x, y - 60, 45, Color(0.1, 0.3, 0.55, 0.7))
		Gfx.sphere(c, x, y - 60, 43, Gfx.C("#7fb2ea"), Color.WHITE, 9)
		for i in 5:
			var a2: float = rot + i * 1.26
			Gfx.circle(c, x + cos(a2) * 22, y - 60 + sin(a2) * 20, 3, Color(0.55, 0.78, 1.0, 0.6))
		Gfx.sparkle(c, x - 14, y - 76, 10)
	else:
		Gfx.soft_shadow(c, x, y, 44, 9, 0.2)
		var sw := sin(t * 10.0) * 0.06
		c.draw_set_transform(Vector2(x, y - 48), sw, Vector2.ONE)
		Gfx.ellipse(c, 0, 14, 49, 17, Gfx.OL)
		Gfx.vgrad_r(c, -46, -8, 92, 24, 10, Gfx.C("#e6b26f"), Gfx.C("#b87a38"))
		Gfx.vgrad_r(c, -42, -12, 84, 14, 7, Gfx.C("#f6ead8"), Gfx.C("#e7d3b4"))
		Gfx.rect(c, -42, 0, 84, 3, Gfx.C("#d9507a"))
		Gfx.ellipse(c, 0, -14, 40, 13, Gfx.OL)
		Gfx.ellipse(c, 0, -14, 38, 11.5, Gfx.C("#ff80ab"))
		Gfx.ellipse(c, -6, -16, 24, 6, Gfx.C("#ffc1d6"))
		for i in 6:
			var a3 := i * 1.05
			Gfx.circle(c, cos(a3) * 25, -13 + sin(a3) * 6, 3, Gfx.C("#fff3c4"))
		Gfx.sphere(c, 0, -28, 9, Gfx.C("#b71c1c"), Gfx.C("#ff8a80"), 5)
		Gfx.poly_line(c, [[0, -34], [4, -44], [10, -48]], Gfx.C("#2e7d32"), 2.5)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
