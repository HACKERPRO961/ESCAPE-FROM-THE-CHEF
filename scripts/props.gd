class_name Props
extends RefCounted
# Yol kenari tezgah ustu esyalari: 4 bolge x 4 esya. Yakinda ayrintili, uzakta sade (LOD).
# Her esya yerel koordinatta cizilir: orijin = tezgah yuzeyinde esyanin taban ortasi, yukari = -y.

# uzak (lod 0) icin sade renkler: [genislik, yukseklik, govde, ust]
const BLOB := [
	[["#90a4ae", 34, 30, "#cfd8dc"], ["#eceff1", 40, 22, "#e53935"], ["#c8a06a", 40, 10, "#e53935"], ["#eceff1", 30, 30, "#8d6e63"]],
	[["#f8bbd0", 30, 28, "#ffffff"], ["#81d4fa", 26, 32, "#e1f5fe"], ["#b0bec5", 30, 26, "#e1f5fe"], ["#b3e5fc", 28, 30, "#ffffff"]],
	[["#d4af37", 26, 40, "#ffca28"], ["#2e7d32", 30, 36, "#ffffff"], ["#cfd8dc", 36, 30, "#ffffff"], ["#7e57c2", 28, 38, "#ec407a"]],
	[["#a1744a", 40, 24, "#e0b07a"], ["#f8bbd0", 36, 24, "#ffffff"], ["#efebe9", 28, 32, "#d7ccc8"], ["#e0a85a", 36, 20, "#ffd54f"]]]

static var atlas: PropAtlas = null
static var baking := false

static func draw(c: CanvasItem, zi: int, kind: int, x: float, y: float, s: float, t: float, ph: float) -> void:
	var lod := 2 if s > 0.42 else (1 if s > 0.2 else 0)
	var k := s * 1.4
	if lod == 0:
		_blob(c, zi, kind, x, y, k)
		return
	var idx := zi * 4 + kind
	if atlas != null and atlas.baked:
		atlas.blit(c, idx, x, y, k, lod)
		if lod >= 2:
			c.draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, Vector2(x, y) + Gfx.off))
			dyn(c, idx, t, ph)
			c.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE, 0.0, Gfx.off))
		return
	c.draw_set_transform_matrix(Transform2D(0.0, Vector2(k, k), 0.0, Vector2(x, y) + Gfx.off))
	paint(c, idx, lod)
	if lod >= 2:
		dyn(c, idx, t, ph)
	c.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE, 0.0, Gfx.off))

# yerel koordinatta (orijin = taban) sabit kisim; atlas'a bir kez pisirilir
static func paint(c: CanvasItem, idx: int, lod: int) -> void:
	Gfx.ellipse(c, 0, 0, 29, 5.5, Color(0, 0, 0, 0.22))
	match idx:
		0: _pot(c, 0.0, lod, 0.0)
		1: _bowl(c, lod)
		2: _board(c, lod)
		3: _plates(c, lod)
		4: _icecream(c, 0.0, lod)
		5: _bag(c, 0.0, lod)
		6: _bucket(c, lod)
		7: _globe(c, 0.0, lod)
		8: _candle(c, 0.0, lod)
		9: _wine(c, lod)
		10: _cloche(c, lod)
		11: _vase(c, lod)
		12: _bread(c, lod)
		13: _cupcakes(c, lod)
		14: _flour(c, lod)
		15: _croissant(c, lod)

# hareketli kisimlar (buhar, alev, parilti, kar) - her kare canli ve ucuz
static func dyn(c: CanvasItem, idx: int, t: float, ph: float) -> void:
	match idx:
		0:
			for j in 3:
				var p := fmod(t * 0.55 + j * 0.34 + ph, 1.0)
				Gfx.circle(c, sin(t * 2.0 + j * 2.0) * 6.0, -46.0 - p * 38.0, 4.0 + p * 9.0, Color(1, 1, 1, 0.42 * (1.0 - p)))
		4:
			for j in 2:
				var p := fmod(t * 0.4 + j * 0.5, 1.0)
				Gfx.circle(c, -8 + j * 16 + sin(t * 2.0 + j) * 3.0, -36.0 - p * 26.0, 4.0 + p * 7.0, Color(0.85, 0.95, 1.0, 0.32 * (1.0 - p)))
		5:
			Gfx.sparkle(c, 9, -29 + sin(t * 3.0) * 1.2, 3.6, Color(1, 1, 1, 0.55 + 0.4 * sin(t * 4.0)))
		7:
			for j in 6:
				var p := fmod(t * 0.5 + j * 0.17, 1.0)
				Gfx.circle(c, -11.0 + j * 4.4 + sin(t * 2.0 + j) * 2.0, -42.0 + p * 24.0, 1.3, Color(1, 1, 1, 0.9))
		8:
			for xx in [-17.0, 0.0, 17.0]:
				var top: float = -34.0 if xx != 0.0 else -42.0
				var fl := 1.0 + 0.22 * sin(t * 9.0 + xx)
				Gfx.circle(c, xx, top - 20, 9.0 * fl, Color(1, 0.85, 0.3, 0.12))
				Gfx.poly(c, [[xx - 3.2, top - 14], [xx, top - 14 - 9 * fl], [xx + 3.2, top - 14], [xx, top - 11]], Gfx.C("#ff9800"))
				Gfx.poly(c, [[xx - 1.6, top - 14], [xx, top - 14 - 5 * fl], [xx + 1.6, top - 14]], Gfx.C("#fff59d"))

static func _blob(c: CanvasItem, zi: int, kind: int, x: float, y: float, k: float) -> void:
	var b: Array = BLOB[zi][kind]
	var w: float = float(b[1]) * k
	var h: float = float(b[2]) * k
	Gfx.rrect(c, x - w * 0.5, y - h, w, h, 3.0 * k, Gfx.C(b[0]))
	Gfx.rect(c, x - w * 0.5, y - h, w, maxf(1.0, h * 0.22), Gfx.C(b[3]))

# ------------------------------------------------------------------ yardimcilar
static func _tube(c: CanvasItem, x: float, y: float, w: float, h: float, r: float, base: Color, lod: int) -> void:
	# soldan isik alan yuvarlak govde (+ dis cizgi)
	if lod >= 2:
		Gfx.rrect(c, x - 1.6, y - 1.6, w + 3.2, h + 3.2, r + 1.6, Gfx.OL)
	Gfx.hgrad_r(c, x, y, w, h, r, base.lightened(0.28), base, base.darkened(0.32))
	if lod >= 2 and w > 10.0:
		Gfx.rrect(c, x + w * 0.16, y + h * 0.1, w * 0.11, h * 0.8, w * 0.05, Color(1, 1, 1, 0.3))

# ------------------------------------------------------------------ BOLGE 0: MUTFAK
static func _pot(c: CanvasItem, t: float, lod: int, ph: float) -> void:
	# kapakli tencere + kulplar + buhar
	_tube(c, -19, -36, 38, 36, 5, Gfx.C("#90a4ae"), lod)
	Gfx.rect(c, -19, -26, 38, 3, Color(0, 0, 0, 0.14))
	Gfx.rrect(c, -27, -27, 9, 5, 2, Gfx.C("#37474f"))
	Gfx.rrect(c, 18, -27, 9, 5, 2, Gfx.C("#37474f"))
	Gfx.ellipse(c, 0, -36, 21, 6, Gfx.C("#78909c"))
	Gfx.sphere_e(c, 0, -38, 19, 4.6, Gfx.C("#90a4ae"), Gfx.C("#eceff1"), 3)
	Gfx.circle(c, 0, -43, 3.2, Gfx.C("#263238"))

static func _bowl(c: CanvasItem, lod: int) -> void:
	# meyve tabagi
	Gfx.rrect(c, -9, -5, 18, 5, 2, Gfx.C("#b0bec5"))
	var pts := [[-29, -16], [29, -16], [24, -8], [14, -4], [-14, -4], [-24, -8]]
	Gfx.poly(c, pts, Gfx.C("#e3eaee"))
	Gfx.poly(c, [[-29, -16], [29, -16], [27, -13], [-27, -13]], Gfx.C("#ffffff"))
	Gfx.sphere(c, -13, -22, 9.5, Gfx.C("#b71c1c"), Gfx.C("#ff8a80"), 4)
	Gfx.sphere(c, 6, -24, 9, Gfx.C("#f9a825"), Gfx.C("#fff59d"), 4)
	Gfx.sphere(c, 19, -19, 7.5, Gfx.C("#2e7d32"), Gfx.C("#a5d6a7"), 4)
	Gfx.sphere(c, -1, -17, 7, Gfx.C("#e65100"), Gfx.C("#ffcc80"), 3)
	if lod >= 2:
		Gfx.line(c, -13, -31, -11, -35, Gfx.C("#5d4037"), 2.0)
		Gfx.poly(c, [[-11, -34], [-5, -37], [-7, -31]], Gfx.C("#43a047"))
		Gfx.poly(c, [[-29, -16], [29, -16], [24, -8], [14, -4], [-14, -4], [-24, -8]], Color(0, 0, 0, 0))
		Gfx.poly_line(c, pts, Color(0.35, 0.4, 0.45, 0.7), 1.5, true)

static func _board(c: CanvasItem, lod: int) -> void:
	# kesme tahtasi + domates + bicak + havuc
	Gfx.rrect(c, -26, -10, 52, 10, 3, Gfx.C("#7a5230") if lod < 2 else Gfx.OL)
	Gfx.vgrad_r(c, -25, -9, 50, 8, 3, Gfx.C("#e6bf8a"), Gfx.C("#b98a55"))
	if lod >= 2:
		for i in 4:
			Gfx.line(c, -22 + i * 11, -7, -14 + i * 11, -7, Color(0.45, 0.3, 0.15, 0.35), 1.0)
		Gfx.circle(c, 20, -5, 2.0, Gfx.C("#7a5230"))
	Gfx.sphere(c, -10, -18, 9, Gfx.C("#b71c1c"), Gfx.C("#ff7043"), 4)
	Gfx.poly(c, [[-14, -26], [-10, -23], [-6, -26], [-10, -28]], Gfx.C("#43a047"))
	# havuc
	Gfx.poly(c, [[6, -14], [24, -11], [6, -9]], Gfx.C("#ef6c00"))
	Gfx.poly(c, [[4, -15], [8, -17], [8, -8], [4, -9]], Gfx.C("#43a047"))
	# bicak
	Gfx.poly(c, [[-4, -9], [20, -9], [20, -12], [8, -14]], Gfx.C("#cfd8dc"))
	Gfx.rrect(c, -18, -13, 16, 4, 1.5, Gfx.C("#4e342e"))

static func _plates(c: CanvasItem, lod: int) -> void:
	# tabak yigini + kasik kavanozu
	for i in 5:
		var yy := -3.0 - i * 4.2
		Gfx.ellipse(c, -9, yy + 2.0, 19.0, 5.2, Gfx.C("#90a4ae"))
		Gfx.ellipse(c, -9, yy, 19.0, 5.2, Gfx.C("#ffffff"))
		Gfx.ellipse_line(c, -9, yy, 15.0, 3.6, Gfx.C("#4f9fd6"), 1.5)
	Gfx.ellipse(c, -9, -24.5, 12, 3, Gfx.C("#e8eef2"))
	_tube(c, 12, -30, 15, 30, 4, Gfx.C("#b3e5fc"), lod)
	Gfx.rect(c, 12, -30, 15, 3, Color(1, 1, 1, 0.5))
	Gfx.line(c, 16, -26, 14, -44, Gfx.C("#a1744a"), 2.6)
	Gfx.line(c, 22, -26, 25, -45, Gfx.C("#a1744a"), 2.6)
	Gfx.ellipse(c, 14, -45, 3.4, 5, Gfx.C("#c89b64"), -0.2)
	Gfx.ellipse(c, 25, -46, 3.2, 5, Gfx.C("#c89b64"), 0.2)

# ------------------------------------------------------------------ BOLGE 1: BUZLUK
static func _icecream(c: CanvasItem, t: float, lod: int) -> void:
	# dondurma kovasi
	_tube(c, -17, -30, 34, 30, 4, Gfx.C("#f48fb1"), lod)
	Gfx.rrect(c, -19, -34, 38, 7, 3, Gfx.C("#ffffff"))
	Gfx.rrect(c, -19, -34, 38, 2.5, 1.5, Color(0.8, 0.9, 1.0, 0.9))
	Gfx.rrect(c, -12, -22, 24, 12, 4, Gfx.C("#fff8e1"))
	Gfx.circle(c, -4, -16, 3.4, Gfx.C("#e53935"))
	Gfx.circle(c, 4, -16, 3.4, Gfx.C("#8d6e63"))
	Gfx.sparkle(c, 12, -27, 3.5)

static func _bag(c: CanvasItem, t: float, lod: int) -> void:
	# dondurulmus sebze poseti
	Gfx.poly(c, [[-14, 0], [14, 0], [17, -34], [-17, -34]], Gfx.C("#0277bd") if lod < 2 else Gfx.OL)
	Gfx.poly(c, [[-13, -1], [13, -1], [16, -33], [-16, -33]], Gfx.C("#29b6f6"))
	Gfx.poly(c, [[-13, -1], [-3, -1], [-2, -33], [-16, -33]], Gfx.C("#4fc3f7"))
	Gfx.poly(c, [[-17, -34], [17, -34], [17, -40], [13, -37], [9, -40], [5, -37], [1, -40], [-3, -37], [-7, -40], [-11, -37], [-17, -40]], Gfx.C("#e1f5fe"))
	Gfx.circle(c, -4, -20, 5, Gfx.C("#66bb6a"))
	Gfx.circle(c, 5, -17, 5, Gfx.C("#43a047"))
	Gfx.circle(c, 0, -24, 4, Gfx.C("#a5d6a7"))
	Gfx.rrect(c, -10, -11, 20, 5, 2, Color(1, 1, 1, 0.8))
	Gfx.sparkle(c, 9, -29, 3.6)
	Gfx.sparkle(c, -11, -12, 2.6, Color(1, 1, 1, 0.7))

static func _bucket(c: CanvasItem, lod: int) -> void:
	# buz kovasi + kup buzlar
	Gfx.poly(c, [[-20, -30], [20, -30], [15, 0], [-15, 0]], Gfx.OL if lod >= 2 else Gfx.C("#546e7a"))
	Gfx.poly(c, [[-19, -29], [19, -29], [14.4, -1], [-14.4, -1]], Gfx.C("#78909c"))
	Gfx.poly(c, [[-19, -29], [-8, -29], [-5, -1], [-14.4, -1]], Gfx.C("#a7b6bd"))
	Gfx.rect(c, -17, -22, 34, 3, Gfx.C("#455a64"))
	Gfx.ellipse(c, 0, -30, 20, 5, Gfx.C("#546e7a"))
	for i in 5:
		var bx := -13.0 + i * 6.6
		var by := -33.0 - (i % 2) * 4.0
		Gfx.rrect(c, bx - 4.5, by - 7, 9, 9, 2, Color(0.8, 0.95, 1.0, 0.9))
		Gfx.rrect(c, bx - 3.5, by - 6, 3.5, 3.5, 1, Color(1, 1, 1, 0.9))
	Gfx.rrect(c, 5, -52, 6, 20, 2, Gfx.C("#2e7d32"))
	Gfx.rrect(c, 5, -56, 6, 6, 2, Gfx.C("#ffd54f"))

static func _globe(c: CanvasItem, t: float, lod: int) -> void:
	# kar kuresi + kucuk cam agaci
	Gfx.rrect(c, -15, -9, 30, 9, 3, Gfx.C("#6d4c41"))
	Gfx.rrect(c, -15, -9, 30, 3, 1.5, Gfx.C("#a1887f"))
	Gfx.circle(c, 0, -27, 19, Color(0.78, 0.92, 1.0, 0.55))
	Gfx.circle(c, 0, -27, 17, Color(0.9, 0.97, 1.0, 0.4))
	Gfx.poly(c, [[-9, -16], [9, -16], [11, -9], [-11, -9]], Gfx.C("#eaf6fc"))
	Gfx.poly(c, [[0, -40], [8, -26], [-8, -26]], Gfx.C("#2e7d32"))
	Gfx.poly(c, [[0, -34], [11, -19], [-11, -19]], Gfx.C("#388e3c"))
	Gfx.rect(c, -1.5, -19, 3, 4, Gfx.C("#5d4037"))
	Gfx.sparkle(c, 0, -41, 3.2, Gfx.C("#ffd54f"))
	Gfx.ellipse(c, -8, -35, 5, 8, Color(1, 1, 1, 0.45), 0.5)

# ------------------------------------------------------------------ BOLGE 2: SALON
static func _candle(c: CanvasItem, t: float, lod: int) -> void:
	# samdan
	var gold := Gfx.C("#d4af37")
	Gfx.ellipse(c, 0, -3, 15, 4.5, Gfx.C("#a8872a"))
	Gfx.ellipse(c, 0, -5, 13, 3.8, gold)
	Gfx.rrect(c, -2.4, -30, 4.8, 26, 2, gold)
	Gfx.circle(c, 0, -16, 4.2, Gfx.C("#ffe082"))
	Gfx.poly_line(c, [[-17, -34], [-15, -26], [-8, -20], [0, -18], [8, -20], [15, -26], [17, -34]], gold, 3.2)
	for xx in [-17.0, 0.0, 17.0]:
		var top: float = -34.0 if xx != 0.0 else -42.0
		Gfx.rrect(c, xx - 4, top, 8, 4, 1.5, gold)
		Gfx.rrect(c, xx - 2.6, top - 14, 5.2, 14, 1.5, Gfx.C("#fff8e1"))

static func _wine(c: CanvasItem, lod: int) -> void:
	# sise + kadeh
	_tube(c, -22, -26, 16, 26, 4, Gfx.C("#2e7d32"), lod)
	Gfx.rrect(c, -18, -42, 8, 18, 3, Gfx.C("#1b5e20"))
	Gfx.rrect(c, -18.5, -46, 9, 6, 2, Gfx.C("#b71c1c"))
	Gfx.rrect(c, -22, -16, 16, 9, 1, Gfx.C("#fff8e1"))
	Gfx.circle(c, -14, -11.5, 2.4, Gfx.C("#b71c1c"))
	# kadeh
	Gfx.ellipse(c, 14, -2, 9, 2.4, Color(1, 1, 1, 0.85))
	Gfx.rect(c, 13, -19, 2, 17, Color(1, 1, 1, 0.8))
	Gfx.poly(c, [[5, -44], [23, -44], [21, -30], [14, -20], [7, -30]], Color(0.82, 0.93, 1.0, 0.55))
	Gfx.poly(c, [[6.4, -34], [21.6, -34], [20, -29], [14, -21], [8, -29]], Gfx.C("#a31545"))
	Gfx.line(c, 8, -42, 9, -32, Color(1, 1, 1, 0.8), 1.6)

static func _cloche(c: CanvasItem, lod: int) -> void:
	# gumus kapak (cloche) + tabak
	Gfx.ellipse(c, 0, -4, 30, 6, Gfx.C("#b0bec5"))
	Gfx.ellipse(c, 0, -6, 28, 5, Gfx.C("#eceff1"))
	var pts := [[-25, -7], [-23, -20], [-14, -33], [0, -38], [14, -33], [23, -20], [25, -7]]
	Gfx.poly(c, pts, Gfx.C("#90a4ae"))
	Gfx.poly(c, [[-25, -7], [-23, -20], [-14, -33], [-4, -37], [-6, -7]], Gfx.C("#cfd8dc"))
	Gfx.poly(c, [[-22, -10], [-20, -19], [-14, -29], [-12, -29], [-16, -19], [-17, -10]], Color(1, 1, 1, 0.75))
	Gfx.poly_line(c, pts, Color(0.28, 0.35, 0.4, 0.8), 1.5)
	Gfx.sphere(c, 0, -42, 4.6, Gfx.C("#78909c"), Gfx.C("#eceff1"), 3)

static func _vase(c: CanvasItem, lod: int) -> void:
	# cicek vazosu
	Gfx.line(c, -4, -30, -12, -48, Gfx.C("#2e7d32"), 2.2)
	Gfx.line(c, 0, -30, 0, -54, Gfx.C("#2e7d32"), 2.2)
	Gfx.line(c, 4, -30, 12, -47, Gfx.C("#2e7d32"), 2.2)
	Gfx.ellipse(c, -9, -41, 8, 3, Gfx.C("#43a047"), -0.6)
	Gfx.ellipse(c, 9, -40, 8, 3, Gfx.C("#43a047"), 0.6)
	var fl := [[-12.0, -50.0, "#e53935"], [0.0, -57.0, "#ffd54f"], [12.0, -49.0, "#ec407a"]]
	for f in fl:
		var fx: float = f[0]
		var fy: float = f[1]
		for j in 5:
			var a := TAU * float(j) / 5.0
			Gfx.circle(c, fx + cos(a) * 4.6, fy + sin(a) * 4.6, 3.8, Gfx.C(f[2]))
		Gfx.circle(c, fx, fy, 3.2, Gfx.C("#ff8f00"))
	Gfx.poly(c, [[-9, -30], [9, -30], [13, -18], [10, -4], [-10, -4], [-13, -18]], Gfx.OL if lod >= 2 else Gfx.C("#3949ab"))
	Gfx.poly(c, [[-8, -29], [8, -29], [12, -18], [9, -5], [-9, -5], [-12, -18]], Gfx.C("#5c6bc0"))
	Gfx.poly(c, [[-8, -29], [-2, -29], [-3, -5], [-9, -5], [-12, -18]], Gfx.C("#8c9eff"))
	Gfx.rect(c, -11, -20, 22, 3, Gfx.C("#ffd54f"))
	Gfx.ellipse(c, 0, -3, 11, 2.6, Gfx.C("#3949ab"))

# ------------------------------------------------------------------ BOLGE 3: FIRIN
static func _bread(c: CanvasItem, lod: int) -> void:
	# ekmek sepeti: baget + yuvarlak somun
	Gfx.ellipse(c, 12, -22, 11, 14, Gfx.C("#a9742f"), 0.4)
	Gfx.ellipse(c, 12, -23, 9.5, 12.5, Gfx.C("#d9a24f"), 0.4)
	Gfx.rrect(c, -22, -44, 8, 40, 4, Gfx.C("#b9803a"))
	Gfx.rrect(c, -21, -43, 6, 38, 3, Gfx.C("#e0aa5b"))
	for j in 4:
		Gfx.line(c, -21, -39 + j * 9, -15, -42 + j * 9, Gfx.C("#a9742f"), 1.6)
	Gfx.ellipse(c, 11, -25, 12, 8, Gfx.C("#e0a85a"))
	Gfx.sphere_e(c, 3, -26, 13, 9, Gfx.C("#c68e3b"), Gfx.C("#f3c37a"), 4)
	for j in 3:
		Gfx.line(c, -5 + j * 6, -33, -3 + j * 6, -22, Gfx.C("#a9742f"), 1.5)
	var bs := Gfx.C("#8d6e63")
	Gfx.poly(c, [[-30, -20], [30, -20], [26, -2], [-26, -2]], Gfx.OL if lod >= 2 else Gfx.C("#5d4037"))
	Gfx.poly(c, [[-29, -19], [29, -19], [25, -3], [-25, -3]], bs)
	for j in 5:
		Gfx.line(c, -26 + j * 12, -19, -24 + j * 11.6, -3, Color(0.3, 0.2, 0.12, 0.55), 1.4)
	for j in 3:
		Gfx.line(c, -27, -16 + j * 5, 27, -16 + j * 5, Color(0.3, 0.2, 0.12, 0.45), 1.4)

static func _cupcakes(c: CanvasItem, lod: int) -> void:
	# 3 cupcake
	var cols := [Gfx.C("#f8bbd0"), Gfx.C("#fff3e0"), Gfx.C("#d1c4e9")]
	var xs := [-19.0, 0.0, 19.0]
	for i in 3:
		var cx: float = xs[i]
		var hh := 20.0 if i == 1 else 17.0
		Gfx.poly(c, [[cx - 9, -hh], [cx + 9, -hh], [cx + 6, 0], [cx - 6, 0]], Gfx.C("#e57373") if i != 1 else Gfx.C("#64b5f6"))
		Gfx.line(c, cx - 3, -hh, cx - 2, -1, Color(1, 1, 1, 0.45), 1.6)
		Gfx.line(c, cx + 3, -hh, cx + 2, -1, Color(0, 0, 0, 0.2), 1.6)
		Gfx.ellipse(c, cx, -hh, 11, 4.2, (cols[i] as Color).darkened(0.12))
		Gfx.sphere_e(c, cx, -hh - 4, 10, 6, (cols[i] as Color).darkened(0.2), cols[i], 3)
		Gfx.sphere_e(c, cx, -hh - 9, 7, 4.6, (cols[i] as Color).darkened(0.15), (cols[i] as Color).lightened(0.2), 3)
		Gfx.circle(c, cx + 1, -hh - 15, 3.4, Gfx.C("#d32f2f"))
		Gfx.circle(c, cx, -hh - 16, 1.1, Color(1, 1, 1, 0.8))

static func _flour(c: CanvasItem, lod: int) -> void:
	# un cuvali + oklava + un yigini
	Gfx.poly(c, [[-14, 0], [14, 0], [17, -34], [10, -40], [-10, -40], [-17, -34]], Gfx.OL if lod >= 2 else Gfx.C("#a1887f"))
	Gfx.poly(c, [[-13, -1], [13, -1], [16, -34], [9, -39], [-9, -39], [-16, -34]], Gfx.C("#efe3cf"))
	Gfx.poly(c, [[-13, -1], [-5, -1], [-4, -39], [-9, -39], [-16, -34]], Gfx.C("#fffaf0"))
	Gfx.rrect(c, -9, -28, 18, 13, 3, Gfx.C("#e53935"))
	Gfx.text(c, "UN", 0, -21.5, 10, Color.WHITE, "center", false)
	Gfx.poly(c, [[-12, -39], [-6, -44], [-1, -40], [4, -44], [12, -39]], Gfx.C("#d6c7ac"))
	# oklava
	Gfx.rrect(c, 17, -9, 24, 7, 3.4, Gfx.C("#c89b64"))
	Gfx.rrect(c, 12, -7.6, 8, 4, 2, Gfx.C("#8d6e63"))
	Gfx.rrect(c, 39, -7.6, 8, 4, 2, Gfx.C("#8d6e63"))
	Gfx.ellipse(c, -22, -3, 9, 3.4, Color(1, 1, 1, 0.85))
	Gfx.ellipse(c, -26, -6, 5, 2.8, Color(1, 1, 1, 0.7))

static func _croissant(c: CanvasItem, lod: int) -> void:
	# tabakta kruvasanlar
	Gfx.ellipse(c, 0, -4, 31, 7, Gfx.C("#b0bec5"))
	Gfx.ellipse(c, 0, -6, 29, 6, Gfx.C("#ffffff"))
	var xs := [-13.0, 11.0]
	for i in 2:
		var cx: float = xs[i]
		var cy := -14.0 - i * 3.0
		Gfx.ellipse(c, cx, cy, 15, 9, Gfx.C("#a9742f"), -0.2 + i * 0.5)
		Gfx.sphere_e(c, cx, cy - 1, 14, 8, Gfx.C("#c68e3b"), Gfx.C("#f6c97c"), 4)
		for j in 4:
			var a := -0.5 + j * 0.34
			Gfx.line(c, cx + sin(a * 3.0) * 11 - 1, cy - 8 + abs(sin(a)) * 3, cx + sin(a * 3.0) * 11 + 1, cy + 7, Color(0.55, 0.33, 0.1, 0.55), 1.4)
	Gfx.sparkle(c, -2, -26, 3.0, Color(1, 0.95, 0.7, 0.9))
