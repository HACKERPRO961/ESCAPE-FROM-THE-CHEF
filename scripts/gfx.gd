class_name Gfx
extends RefCounted
# Canvas2D benzeri cizim yardimcilari + perspektif fonksiyonlari

const W := 480.0
const H := 800.0
const HOR := 230.0
const GY := 640.0
const LW := 135.0
const CX := 240.0

static var _bold: FontVariation
static var galpha: float = 1.0
static var off := Vector2.ZERO        # ekran sarsintisi (draw_set_transform ile ayni)
static var low := false              # dusuk grafik: daha az ayrinti, kenar yumusatma yok
static var _unit := {}               # n -> birim cember noktalari
static var _arcs := {}               # n -> 4 ceyrek yay
static var _cc := {}                 # renk onbellegi

static func _u(n: int) -> PackedVector2Array:
	var u: PackedVector2Array = _unit.get(n, PackedVector2Array())
	if u.is_empty():
		for i in n:
			var a := TAU * float(i) / float(n)
			u.append(Vector2(cos(a), sin(a)))
		_unit[n] = u
	return u

static func _arc4(n: int) -> Array:
	var r: Array = _arcs.get(n, [])
	if r.is_empty():
		var starts := [-PI * 0.5, 0.0, PI * 0.5, PI]
		for q in starts:
			var pa := PackedVector2Array()
			for i in range(n + 1):
				var a: float = q + (PI * 0.5) * float(i) / float(n)
				pa.append(Vector2(cos(a), sin(a)))
			r.append(pa)
		_arcs[n] = r
	return r

static func _a(col: Color) -> Color:
	if galpha >= 0.999:
		return col
	return Color(col.r, col.g, col.b, col.a * galpha)

static func font() -> Font:
	if _bold == null:
		var base: Font = load("res://assets/fonts/OpenSans-sub.ttf")
		var sym: Font = load("res://assets/fonts/DejaVu-sym.ttf")
		if base != null and sym != null:
			base.fallbacks = [sym]
		_bold = FontVariation.new()
		_bold.base_font = base if base != null else ThemeDB.fallback_font
		_bold.variation_embolden = 0.7
	return _bold

static func S(z: float) -> float:
	return 1.0 / (1.0 + z * 0.09)

static func Yz(z: float) -> float:
	return HOR + (GY - HOR) * S(z)

static func Xz(l: float, z: float) -> float:
	return CX + l * LW * S(z)

static func C(h: String, a: float = 1.0) -> Color:
	var c: Color = _cc.get(h, Color(0, 0, 0, -1))
	if c.a < 0.0:
		c = Color.html(h)
		c.a = 1.0
		_cc[h] = c
	if a >= 1.0:
		return c
	return Color(c.r, c.g, c.b, a)

static func ellipse_pts(cx: float, cy: float, rx: float, ry: float, rot: float = 0.0, n: int = 24) -> PackedVector2Array:
	return Transform2D(rot, Vector2(rx, ry), 0.0, Vector2(cx, cy)) * _u(n)

static func _en(rx: float, ry: float, n: int) -> int:
	var m := maxf(rx, ry)
	if low:
		return mini(n, clampi(int(m * 0.45) + 8, 8, 16))
	return mini(n, clampi(int(m * 0.7) + 8, 10, 40))

static func ellipse(c: CanvasItem, cx: float, cy: float, rx: float, ry: float, col: Color, rot: float = 0.0, n: int = 24) -> void:
	if rx < 0.3 or ry < 0.3:
		return
	c.draw_colored_polygon(ellipse_pts(cx, cy, rx, ry, rot, _en(rx, ry, n)), _a(col))

static func ellipse_line(c: CanvasItem, cx: float, cy: float, rx: float, ry: float, col: Color, width: float = 2.0, rot: float = 0.0) -> void:
	if rx < 0.3 or ry < 0.3:
		return
	var p := ellipse_pts(cx, cy, rx, ry, rot, mini(28, _en(rx, ry, 28)))
	p.append(p[0])
	c.draw_polyline(p, _a(col), width, not low)

static func circle(c: CanvasItem, cx: float, cy: float, r: float, col: Color) -> void:
	if r > 0.2:
		var nn := clampi(int(r * 0.55) + 7, 8, 24) if low else clampi(int(r * 0.9) + 8, 10, 40)
		c.draw_colored_polygon(Transform2D(0.0, Vector2(r, r), 0.0, Vector2(cx, cy)) * _u(nn), _a(col))

static func rrect_pts(x: float, y: float, w: float, h: float, r: float, n: int = 5) -> PackedVector2Array:
	r = minf(r, minf(absf(w), absf(h)) * 0.5)
	var pts := PackedVector2Array()
	if r < 0.6:
		pts.append(Vector2(x, y)); pts.append(Vector2(x + w, y)); pts.append(Vector2(x + w, y + h)); pts.append(Vector2(x, y + h))
		return pts
	if r < 7.0 or low:
		n = 3
	var ar := _arc4(n)
	var sc := Vector2(r, r)
	pts.append_array(Transform2D(0.0, sc, 0.0, Vector2(x + w - r, y + r)) * (ar[0] as PackedVector2Array))
	pts.append_array(Transform2D(0.0, sc, 0.0, Vector2(x + w - r, y + h - r)) * (ar[1] as PackedVector2Array))
	pts.append_array(Transform2D(0.0, sc, 0.0, Vector2(x + r, y + h - r)) * (ar[2] as PackedVector2Array))
	pts.append_array(Transform2D(0.0, sc, 0.0, Vector2(x + r, y + r)) * (ar[3] as PackedVector2Array))
	return pts

static func rrect(c: CanvasItem, x: float, y: float, w: float, h: float, r: float, col: Color) -> void:
	if absf(w) < 0.5 or absf(h) < 0.5:
		return
	c.draw_colored_polygon(rrect_pts(x, y, w, h, r), _a(col))

static func rrect_line(c: CanvasItem, x: float, y: float, w: float, h: float, r: float, col: Color, width: float = 2.0) -> void:
	if absf(w) < 0.5 or absf(h) < 0.5:
		return
	var p := rrect_pts(x, y, w, h, r)
	p.append(p[0])
	c.draw_polyline(p, _a(col), width, not low)

static func rect(c: CanvasItem, x: float, y: float, w: float, h: float, col: Color) -> void:
	if absf(w) < 0.3 or absf(h) < 0.3:
		return
	c.draw_rect(Rect2(x, y, w, h), _a(col))

static func vgrad(c: CanvasItem, x: float, y: float, w: float, h: float, top: Color, bot: Color) -> void:
	if absf(w) < 0.3 or absf(h) < 0.3:
		return
	c.draw_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)]), PackedColorArray([_a(top), _a(top), _a(bot), _a(bot)]))

static func hgrad(c: CanvasItem, x: float, y: float, w: float, h: float, left: Color, right: Color) -> void:
	if absf(w) < 0.3 or absf(h) < 0.3:
		return
	c.draw_polygon(PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h), Vector2(x, y + h)]), PackedColorArray([_a(left), _a(right), _a(right), _a(left)]))

static func hgrad3(c: CanvasItem, x: float, y: float, w: float, h: float, a: Color, b: Color, d: Color) -> void:
	hgrad(c, x, y, w * 0.5, h, a, b)
	hgrad(c, x + w * 0.5, y, w * 0.5, h, b, d)

static func poly(c: CanvasItem, pts: Array, col: Color) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	if p.size() >= 3:
		c.draw_colored_polygon(p, _a(col))

static func poly_line(c: CanvasItem, pts: Array, col: Color, width: float = 2.0, closed: bool = false) -> void:
	var p := PackedVector2Array()
	for q in pts:
		p.append(Vector2(q[0], q[1]))
	if closed and p.size() > 0:
		p.append(p[0])
	if p.size() >= 2:
		c.draw_polyline(p, _a(col), width, not low)

static func line(c: CanvasItem, x1: float, y1: float, x2: float, y2: float, col: Color, width: float = 2.0) -> void:
	c.draw_line(Vector2(x1, y1), Vector2(x2, y2), _a(col), width, not low)

static func text(c: CanvasItem, s: String, x: float, y: float, size: float, col: Color, align: String = "center", outline: bool = true) -> void:
	var f := font()
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size)).x
	var px := x - w * 0.5
	if align == "left":
		px = x
	elif align == "right":
		px = x - w
	var pos := Vector2(px, y + size * 0.35)
	if outline:
		c.draw_string_outline(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size), int(maxf(2.0, size / 5.0)), Color(0.118, 0.039, 0.157, 0.85))
	c.draw_string(f, pos, s, HORIZONTAL_ALIGNMENT_LEFT, -1, int(size), col)

static func button(c: CanvasItem, x: float, y: float, w: float, h: float, label: String, col: Color, fs: float = 26.0) -> void:
	rrect(c, x, y + 4, w, h, 16, Color(0, 0, 0, 0.28))
	rrect(c, x, y, w, h, 16, col)
	rrect(c, x + 3, y + 3, w - 6, h * 0.45, 13, Color(1, 1, 1, 0.17))
	text(c, label, x + w * 0.5, y + h * 0.5, fs, Color.WHITE)

# ucgen / dortgen yardimcisi (renk dizisiyle)
static func quad_grad(c: CanvasItem, p0: Vector2, p1: Vector2, p2: Vector2, p3: Vector2, c0: Color, c1: Color, c2: Color, c3: Color) -> void:
	c.draw_polygon(PackedVector2Array([p0, p1, p2, p3]), PackedColorArray([_a(c0), _a(c1), _a(c2), _a(c3)]))

static func lock(c: CanvasItem, x: float, y: float, k: float = 1.0) -> void:
	c.draw_arc(Vector2(x, y - 3.0 * k), 5.0 * k, PI, TAU, 12, Color(0.85, 0.87, 0.9), 2.4 * k, true)
	rrect(c, x - 7.0 * k, y - 3.0 * k, 14.0 * k, 11.0 * k, 3.0 * k, Color(1, 0.84, 0.31))
	circle(c, x, y + 2.0 * k, 1.6 * k, Color(0.3, 0.2, 0.0))

# ---------- kalite yardimcilari ----------
const OL := Color(0.09, 0.06, 0.05, 0.7)

static func soft_shadow(c: CanvasItem, x: float, y: float, rx: float, ry: float, a: float = 0.13) -> void:
	if low or rx < 14.0:
		ellipse(c, x, y, rx * 1.2, ry * 1.3, Color(0, 0, 0, minf(a * 2.2, 0.5)))
		return
	for k in 3:
		ellipse(c, x, y, rx * (1.0 + 0.2 * (2 - k)), ry * (1.0 + 0.28 * (2 - k)), Color(0, 0, 0, a))

static func _steps(r: float, steps: int) -> int:
	if low:
		return mini(steps, 3)
	if r < 10.0:
		return mini(steps, 3)
	if r < 22.0:
		return mini(steps, 5)
	return steps

# isik yonu sol-ust olan kure
static func sphere(c: CanvasItem, x: float, y: float, r: float, dark: Color, light: Color, steps: int = 7) -> void:
	steps = _steps(r, steps)
	for i in steps:
		var t := float(i) / float(steps - 1)
		circle(c, x - 0.3 * r * t, y - 0.34 * r * t, r * (1.0 - 0.72 * t), dark.lerp(light, t))

static func sphere_e(c: CanvasItem, x: float, y: float, rx: float, ry: float, dark: Color, light: Color, steps: int = 6) -> void:
	steps = _steps(maxf(rx, ry), steps)
	for i in steps:
		var t := float(i) / float(steps - 1)
		ellipse(c, x - 0.28 * rx * t, y - 0.3 * ry * t, rx * (1.0 - 0.7 * t), ry * (1.0 - 0.7 * t), dark.lerp(light, t))

static func sparkle(c: CanvasItem, x: float, y: float, r: float, col: Color = Color(1, 1, 1, 0.9)) -> void:
	poly(c, [[x, y - r], [x + r * 0.22, y - r * 0.22], [x + r, y], [x + r * 0.22, y + r * 0.22], [x, y + r], [x - r * 0.22, y + r * 0.22], [x - r, y], [x - r * 0.22, y - r * 0.22]], col)

static func vgrad_r(c: CanvasItem, x: float, y: float, w: float, h: float, r: float, top: Color, bot: Color) -> void:
	# yuvarlak koseli dikey gradyan
	var p := rrect_pts(x, y, w, h, r)
	var cols := PackedColorArray()
	for q in p:
		cols.append(_a(top.lerp(bot, clampf((q.y - y) / maxf(h, 0.01), 0.0, 1.0))))
	c.draw_polygon(p, cols)

static func hgrad_r(c: CanvasItem, x: float, y: float, w: float, h: float, r: float, a: Color, b: Color, d: Color) -> void:
	var p := rrect_pts(x, y, w, h, r)
	var cols := PackedColorArray()
	for q in p:
		var k := clampf((q.x - x) / maxf(w, 0.01), 0.0, 1.0)
		cols.append(_a(a.lerp(b, k * 2.0) if k < 0.5 else b.lerp(d, (k - 0.5) * 2.0)))
	c.draw_polygon(p, cols)
