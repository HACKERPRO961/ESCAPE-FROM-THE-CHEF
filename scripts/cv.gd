class_name Cv
extends RefCounted
# Canvas2D benzeri yol cizici (kostum cizimlerini JS'den birebir tasimak icin)

var c: CanvasItem
var fs := Color.WHITE
var ss := Color.BLACK
var lw := 2.0
var ga := 1.0
var gr: Array = []
var subs: Array = []
var cur := PackedVector2Array()
var cur_closed := false
var clip := PackedVector2Array()
var cap := false
var stack: Array = []

func _init(ci: CanvasItem) -> void:
	c = ci

static func RGB(r: float, g: float, b: float, a: float = 1.0) -> Color:
	return Color(r / 255.0, g / 255.0, b / 255.0, a)

func F(col: Color) -> void:
	fs = col
	gr = []

func S(col: Color, w: float = -1.0) -> void:
	ss = col
	if w > 0.0:
		lw = w

func lingrad(c0: Color, c1: Color, x0: float, y0: float, x1: float, y1: float) -> void:
	gr = [Vector2(x0, y0), Vector2(x1, y1), c0, c1]

func save() -> void:
	stack.append([fs, ss, lw, ga, gr, clip])

func restore() -> void:
	if stack.is_empty():
		return
	var s: Array = stack.pop_back()
	fs = s[0]; ss = s[1]; lw = s[2]; ga = s[3]; gr = s[4]; clip = s[5]

func begin() -> void:
	subs = []
	cur = PackedVector2Array()
	cur_closed = false

func _flush() -> void:
	if cur.size() > 0:
		subs.append({"p": cur, "c": cur_closed})
	cur = PackedVector2Array()
	cur_closed = false

func mv(x: float, y: float) -> void:
	_flush()
	cur.append(Vector2(x, y))

func ln(x: float, y: float) -> void:
	cur.append(Vector2(x, y))

func qc(cx: float, cy: float, x: float, y: float) -> void:
	if cur.size() == 0:
		cur.append(Vector2(cx, cy))
	var p0: Vector2 = cur[cur.size() - 1]
	for i in range(1, 9):
		var t := float(i) / 8.0
		var u := 1.0 - t
		cur.append(Vector2(u * u * p0.x + 2.0 * u * t * cx + t * t * x, u * u * p0.y + 2.0 * u * t * cy + t * t * y))

func closep() -> void:
	cur_closed = true

func arc(x: float, y: float, r: float, a0: float, a1: float) -> void:
	el(x, y, r, r, a0, a1)

func el(x: float, y: float, rx: float, ry: float, a0: float = 0.0, a1: float = TAU, rot: float = 0.0) -> void:
	var n := maxi(12, int(maxf(rx, ry) * 0.9) + 12)
	var span := minf(a1 - a0, TAU)
	var cr := cos(rot)
	var sr := sin(rot)
	for i in range(0, n + 1):
		var a := a0 + span * float(i) / float(n)
		var px := cos(a) * rx
		var py := sin(a) * ry
		cur.append(Vector2(x + px * cr - py * sr, y + px * sr + py * cr))

# bagimsiz kapali elips alt yolu
func ell(x: float, y: float, rx: float, ry: float, rot: float = 0.0) -> void:
	_flush()
	el(x, y, rx, ry, 0.0, TAU, rot)
	cur_closed = true
	_flush()

func bz(c1x: float, c1y: float, c2x: float, c2y: float, x: float, y: float) -> void:
	var p0: Vector2 = cur[cur.size() - 1]
	for i in range(1, 13):
		var t := float(i) / 12.0
		var u := 1.0 - t
		cur.append(p0 * u * u * u + Vector2(c1x, c1y) * 3.0 * u * u * t + Vector2(c2x, c2y) * 3.0 * u * t * t + Vector2(x, y) * t * t * t)

func cir(x: float, y: float, r: float) -> void:
	_flush()
	el(x, y, r, r)
	cur_closed = true
	_flush()

func rr(x: float, y: float, w: float, h: float, r: float) -> void:
	_flush()
	r = minf(r, minf(absf(w), absf(h)) * 0.5)
	var corners := [[x + w - r, y + r, -PI / 2.0], [x + w - r, y + h - r, 0.0], [x + r, y + h - r, PI / 2.0], [x + r, y + r, PI]]
	for cn in corners:
		for i in range(0, 5):
			var a: float = cn[2] + (PI / 2.0) * float(i) / 4.0
			cur.append(Vector2(cn[0] + cos(a) * r, cn[1] + sin(a) * r))
	cur_closed = true
	_flush()

func clip_ellipse(x: float, y: float, rx: float, ry: float) -> void:
	var p := PackedVector2Array()
	for i in 36:
		var a := TAU * float(i) / 36.0
		p.append(Vector2(x + cos(a) * rx, y + sin(a) * ry))
	clip = p

func fr(x: float, y: float, w: float, h: float) -> void:
	_poly(PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)]))

func _col(p: Vector2) -> Color:
	var a: Vector2 = gr[0]
	var b: Vector2 = gr[1]
	var d := b - a
	var k := clampf((p - a).dot(d) / maxf(d.length_squared(), 0.0001), 0.0, 1.0)
	var col: Color = (gr[2] as Color).lerp(gr[3], k)
	col.a *= ga * Gfx.galpha
	return col

func _poly(pts: PackedVector2Array) -> void:
	var polys: Array = [pts]
	if clip.size() > 0:
		polys = Geometry2D.intersect_polygons(pts, clip)
	for p in polys:
		var pp: PackedVector2Array = p
		if pp.size() < 3 or Geometry2D.triangulate_polygon(pp).size() == 0:
			continue
		if gr.is_empty():
			var col := fs
			col.a *= ga * Gfx.galpha
			c.draw_colored_polygon(pp, col)
		else:
			var cols := PackedColorArray()
			for q in pp:
				cols.append(_col(q))
			c.draw_polygon(pp, cols)

func fill() -> void:
	_flush()
	for s in subs:
		_poly(s.p)

func stroke() -> void:
	_flush()
	var col := ss
	col.a *= ga * Gfx.galpha
	for s in subs:
		var pts: PackedVector2Array = s.p
		if s.c and pts.size() > 0:
			pts = pts.duplicate()
			pts.append(pts[0])
		if pts.size() < 2:
			continue
		if clip.size() > 0:
			for pl in Geometry2D.intersect_polyline_with_polygon(pts, clip):
				if pl.size() >= 2:
					c.draw_polyline(pl, col, lw, true)
		else:
			c.draw_polyline(pts, col, lw, true)
			if cap and not s.c:
				c.draw_circle(pts[0], lw * 0.5, col)
				c.draw_circle(pts[pts.size() - 1], lw * 0.5, col)

func fs_() -> void:
	fill()
	stroke()
