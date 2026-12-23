class_name World
extends RefCounted
# Arka plan, zemin, yan duvarlar (4 bolge)

const ZPS := [
	{"w0": "#f7ead2", "w1": "#e6cba3", "s0": "#7a5340", "s1": "#6a4635", "t0": "#f3ecdf", "t1": "#d6c7b0", "c0": "#b0bec5", "c1": "#90a4ae"},
	{"w0": "#cfe8f5", "w1": "#9fc8de", "s0": "#6b8ba0", "s1": "#5d7c90", "t0": "#e8f6fc", "t1": "#b9dcec", "c0": "#90caf9", "c1": "#64b5f6"},
	{"w0": "#5a2d3c", "w1": "#3b1f2b", "s0": "#4a2c2a", "s1": "#3d2321", "t0": "#ece6da", "t1": "#2e2e33", "c0": "#d4af37", "c1": "#a8872a"},
	{"w0": "#f0d9b0", "w1": "#d9a86c", "s0": "#8a5a3a", "s1": "#774a2f", "t0": "#c8794a", "t1": "#a8603a", "c0": "#6d4c41", "c1": "#5d4037"}]
# yan duvar: duvar, ust dolap, sicrama, tezgah ustu, tezgah on yuzu
const SIDE := [
	{"wall": "#fff3e0", "up": "#a1887f", "bs": "#ef6c00", "top": "#cfd8dc", "front": "#1e9bb0"},
	{"wall": "#e3f2fd", "up": "#b3e5fc", "bs": "#81d4fa", "top": "#eceff1", "front": "#4fc3f7"},
	{"wall": "#6a1b4d", "up": "#8d6e63", "bs": "#4a148c", "top": "#d4af37", "front": "#3e2723"},
	{"wall": "#c98a54", "up": "#a1887f", "bs": "#8d6e63", "top": "#ffe0b2", "front": "#6d4c41"}]

static func draw(c: CanvasItem, d: float, t: float, zi: int, quality_low: bool = false) -> void:
	var ZP: Dictionary = ZPS[zi]
	var HOR := Gfx.HOR
	# arka duvar
	Gfx.vgrad(c, 0, 0, Gfx.W, HOR + 2, Gfx.C(ZP.w0), Gfx.C(ZP.w1))
	_back_wall(c, t, zi)
	# zemin tabani
	Gfx.rect(c, 0, HOR, Gfx.W, Gfx.H - HOR, Gfx.C(ZP.s1))
	var k0 := int(floor(d / 2.0))
	var n := 26 if quality_low else 31
	for k in range(k0 + n, k0 - 1, -1):
		var z0 := maxf(0.0, k * 2.0 - d)
		var z1 := (k + 1) * 2.0 - d
		if z1 <= 0.0:
			continue
		var y0 := Gfx.Yz(z0)
		var y1 := Gfx.Yz(z1)
		var s0 := Gfx.S(z0)
		var s1 := Gfx.S(z1)
		var p := k & 1
		Gfx.rect(c, 0, y1, Gfx.W, y0 - y1 + 1.0, Gfx.C(ZP.s0 if p == 1 else ZP.s1))
		for i in range(-1, 2):
			var col := Gfx.C(ZP.t0 if ((k + i) & 1) == 1 else ZP.t1)
			c.draw_colored_polygon(PackedVector2Array([Vector2(Gfx.CX + (i - 0.5) * Gfx.LW * s0, y0), Vector2(Gfx.CX + (i + 0.5) * Gfx.LW * s0, y0), Vector2(Gfx.CX + (i + 0.5) * Gfx.LW * s1, y1), Vector2(Gfx.CX + (i - 0.5) * Gfx.LW * s1, y1)]), col)
		var cc := Gfx.C(ZP.c0 if p == 1 else ZP.c1)
		for m in [-1, 1]:
			c.draw_colored_polygon(PackedVector2Array([Vector2(Gfx.CX + m * 1.5 * Gfx.LW * s0, y0), Vector2(Gfx.CX + m * 1.75 * Gfx.LW * s0, y0), Vector2(Gfx.CX + m * 1.75 * Gfx.LW * s1, y1), Vector2(Gfx.CX + m * 1.5 * Gfx.LW * s1, y1)]), cc)
	# seritler
	for l in [-0.5, 0.5]:
		Gfx.line(c, Gfx.Xz(l, 0), Gfx.Yz(0), Gfx.Xz(l, 60), Gfx.Yz(60), Color(1, 1, 1, 0.4), 2.0)
	_sides(c, d, t, zi)

static func _back_wall(c: CanvasItem, t: float, zi: int) -> void:
	# fayans cizgileri
	for i in range(0, 12):
		Gfx.line(c, 0, i * 20.0, Gfx.W, i * 20.0, Color(0, 0, 0, 0.05), 1.0)
	if zi == 0:
		# pencere
		Gfx.vgrad(c, 190, 38, 100, 110, Gfx.C("#90caf9"), Gfx.C("#e3f2fd"))
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		for i in 3:
			var cx := fmod(t * 10.0 + i * 60.0, 180.0) - 40.0 + 190.0
			if cx > 205.0 and cx < 275.0:
				Gfx.ellipse(c, cx, 70.0 + i * 22.0, 22, 9, Color(1, 1, 1, 0.85))
		Gfx.rect(c, 190, 38, 100, 110, Color(0, 0, 0, 0))
		Gfx.rrect_line(c, 190, 38, 100, 110, 2, Color.WHITE, 7.0)
		Gfx.line(c, 240, 38, 240, 148, Color.WHITE, 5.0)
		Gfx.line(c, 190, 93, 290, 93, Color.WHITE, 5.0)
		# dolaplar
		for x in [16.0, 336.0]:
			Gfx.rect(c, x, 30, 128, 100, Gfx.C("#8d5a3b"))
			Gfx.rrect_line(c, x, 30, 128, 100, 0, Gfx.C("#5d3a24"), 3.0)
			Gfx.rrect_line(c, x + 8, 38, 52, 84, 0, Gfx.C("#5d3a24"), 3.0)
			Gfx.rrect_line(c, x + 68, 38, 52, 84, 0, Gfx.C("#5d3a24"), 3.0)
			Gfx.rect(c, x + 54, 80, 4, 16, Gfx.C("#ffd54f"))
			Gfx.rect(c, x + 70, 80, 4, 16, Gfx.C("#ffd54f"))
		# asili aletler
		Gfx.line(c, 20, 160, 460, 160, Gfx.C("#546e7a"), 4.0)
		var items := [[60, 0], [120, 1], [200, 2], [300, 1], [370, 0], [430, 2]]
		for it in items:
			var x: float = it[0]
			var k: int = it[1]
			var sw := sin(t * 1.6 + x) * 0.14
			var ex := x + sin(sw) * (36.0 if k != 2 else 36.0)
			var ey := 160.0 + cos(sw) * (22.0 if k == 0 else 36.0)
			Gfx.line(c, x, 160, ex, ey, Gfx.C("#37474f"), 3.0)
			if k == 1:
				Gfx.circle(c, ex, ey + 6, 12, Gfx.C("#b0bec5"))
			elif k == 0:
				Gfx.circle(c, ex, ey + 6, 10, Gfx.C("#78909c"))
			else:
				Gfx.rrect(c, ex - 6, ey, 12, 26, 3, Gfx.C("#78909c"))
	elif zi == 1:
		for x in [20.0, 360.0]:
			Gfx.rect(c, x, 70, 100, 140, Gfx.C("#e1f5fe"))
			Gfx.rrect_line(c, x, 70, 100, 140, 0, Gfx.C("#81d4fa"), 3.0)
			Gfx.line(c, x, 140, x + 100, 140, Gfx.C("#81d4fa"), 3.0)
		Gfx.rect(c, 170, 60, 140, 150, Color(0.7, 0.9, 0.99, 0.12 + 0.08 * sin(t * 2.0)))
	elif zi == 2:
		for x in [90.0, 240.0, 390.0]:
			Gfx.line(c, x, 0, x, 60, Gfx.C("#d4af37"), 3.0)
			var k := 0.6 + 0.4 * sin(t * 2.2 + x)
			Gfx.circle(c, x, 75, 36, Color(1, 0.94, 0.7, 0.18 * k))
			Gfx.circle(c, x, 75, 16, Color(1, 0.94, 0.7, 0.6 * k))
		for x in [30.0, 180.0, 330.0]:
			Gfx.rect(c, x, 150, 120, 70, Gfx.C("#d4af37"))
			Gfx.rect(c, x + 8, 158, 104, 54, Gfx.C("#7e57c2"))
			Gfx.circle(c, x + 60, 185, 14, Gfx.C("#ffca28"))
	else:
		for x in [40.0, 200.0, 360.0]:
			Gfx.rect(c, x, 150, 90, 66, Gfx.C("#5d4037"))
			Gfx.rect(c, x + 6, 158, 78, 50, Gfx.C("#212121"))
			for j in 3:
				var fx: float = x + 22 + j * 18
				var h := 26.0 + 14.0 * sin(t * 9.0 + j * 2.0 + x)
				Gfx.poly(c, [[fx - 9, 208], [fx - 5, 208 - h * 0.6], [fx, 208 - h], [fx + 5, 208 - h * 0.6], [fx + 9, 208]], Gfx.C("#ffee58") if j == 1 else Gfx.C("#ff7043"))

static func _sides(c: CanvasItem, d: float, t: float, zi: int) -> void:
	var PL: Dictionary = SIDE[zi]
	var zA := 0.0
	var zB := 60.0
	var sa := Gfx.S(zA)
	var sb := Gfx.S(zB)
	var ya := Gfx.Yz(zA)
	var yb := Gfx.Yz(zB)
	for m in [-1, 1]:
		var q := func(o0: float, o1: float, hA: float, hB: float, col: Color) -> void:
			var P0 := Vector2(Gfx.CX + m * (1.8 + o0) * Gfx.LW * sa, ya - hA * sa)
			var P1 := Vector2(Gfx.CX + m * (1.8 + o0) * Gfx.LW * sb, yb - hA * sb)
			var P2 := Vector2(Gfx.CX + m * (1.8 + o1) * Gfx.LW * sb, yb - hB * sb)
			var P3 := Vector2(Gfx.CX + m * (1.8 + o1) * Gfx.LW * sa, ya - hB * sa)
			c.draw_colored_polygon(PackedVector2Array([P0, P1, P2, P3]), col)
		q.call(1.1, 1.1, 248.0, 760.0, Gfx.C(PL.wall))
		q.call(1.1, 1.1, 170.0, 250.0, Gfx.C(PL.up))
		q.call(1.1, 1.1, 104.0, 170.0, Gfx.C(PL.bs))
		q.call(0.0, 1.1, 104.0, 104.0, Gfx.C(PL.top))
		q.call(0.0, 0.0, 0.0, 104.0, Gfx.C(PL.front))
		# tezgah boluntu cizgileri
		var z := fmod(4.8 - fmod(d, 4.8), 4.8)
		while z < zB:
			var s2 := Gfx.S(z)
			var y2 := Gfx.Yz(z)
			var xin: float = Gfx.CX + m * 1.8 * Gfx.LW * s2
			var xout: float = Gfx.CX + m * 2.9 * Gfx.LW * s2
			Gfx.line(c, xin, y2, xin, y2 - 104.0 * s2, Color(0, 0, 0, 0.2), 1.0)
			Gfx.line(c, xout, y2 - 104.0 * s2, xout, y2 - 250.0 * s2, Color(0, 0, 0, 0.18), 1.0)
			z += 4.8
		# tezgah ustu esyalar
		var kk0 := int(floor(d / 2.4))
		for k in range(kk0 + 26, kk0 - 1, -1):
			var zz := k * 2.4 - d + 1.2
			if zz < 0.2 or zz > 58.0:
				continue
			var hsh: int = int(abs(sin(k * 12.9898 + m * 78.233) * 43758.5453) * 1000.0) % 100
			var s3 := Gfx.S(zz)
			var y3 := Gfx.Yz(zz) - 104.0 * s3
			var x3: float = Gfx.CX + m * (1.8 + 0.55) * Gfx.LW * s3
			Gfx.galpha = 1.0 if zz < 46.0 else clampf((58.0 - zz) / 12.0, 0.0, 1.0)
			if hsh < 30:
				Gfx.rrect(c, x3 - 20 * s3, y3 - 34 * s3, 40 * s3, 34 * s3, 4 * s3, Gfx.C("#37474f"))
				Gfx.ellipse(c, x3, y3 - 34 * s3, 20 * s3, 5 * s3, Gfx.C("#90a4ae"))
				if zi == 0:
					for j in 2:
						var ph := fmod(t * 0.6 + j * 0.5 + k * 0.17, 1.0)
						Gfx.circle(c, x3 + sin(t * 2 + j) * 4 * s3, y3 - (44 + ph * 40) * s3, (5 + ph * 8) * s3, Color(1, 1, 1, 0.35 * (1 - ph)))
			elif hsh < 55:
				Gfx.ellipse(c, x3, y3 - 8 * s3, 24 * s3, 9 * s3, Gfx.C("#eceff1"))
				Gfx.circle(c, x3 - 8 * s3, y3 - 14 * s3, 8 * s3, Gfx.C("#e53935"))
				Gfx.circle(c, x3 + 6 * s3, y3 - 15 * s3, 8 * s3, Gfx.C("#fdd835"))
				Gfx.circle(c, x3 + 14 * s3, y3 - 11 * s3, 6 * s3, Gfx.C("#43a047"))
			elif hsh < 70:
				Gfx.rrect(c, x3 - 18 * s3, y3 - 6 * s3, 36 * s3, 6 * s3, 2 * s3, Gfx.C("#e0b07a"))
				Gfx.rect(c, x3 + 8 * s3, y3 - 14 * s3, 10 * s3, 8 * s3, Gfx.C("#cfd8dc"))
			Gfx.galpha = 1.0
