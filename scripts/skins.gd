class_name Skins
extends RefCounted
# 16 kostum (8 meyve x 2) + Yilbasi aksesuarlari. JS cizimlerinin Cv ile tasinmis hali.

const TH := [["cyber", "vampire"], ["ninja", "rock"], ["pirate", "astro"], ["royal", "wizard"], ["knight", "ninja"], ["wizard", "rock"], ["royal", "pirate"], ["vampire", "cyber"]]
const SKN := [
	[["Siber Elma", "Cyber Apple"], ["Vampir Elma", "Vampire Apple"]],
	[["Ninja Muz", "Ninja Banana"], ["Rockçı Muz", "Rocker Banana"]],
	[["Korsan Portakal", "Pirate Orange"], ["Astronot Portakal", "Astronaut Orange"]],
	[["Prenses Çilek", "Princess Strawberry"], ["Büyücü Çilek", "Wizard Strawberry"]],
	[["Şövalye Karpuz", "Knight Melon"], ["Ninja Karpuz", "Ninja Melon"]],
	[["Büyücü Limon", "Wizard Lemon"], ["Rockçı Limon", "Rocker Lemon"]],
	[["Kral Ananas", "King Pineapple"], ["Korsan Ananas", "Pirate Pineapple"]],
	[["Vampir Üzüm", "Vampire Grape"], ["Siber Üzüm", "Cyber Grape"]]]
const SKP := [[0, 10], [0, 20]]   # [altin, elmas]
const EVI := [["Noel Baba Şapkası", "Santa Hat", 150, 0], ["Yılbaşı Atkısı", "Holiday Scarf", 150, 0], ["Işıklı Çam Şapkası", "Lit Tree Hat", 0, 8]]

static func K(h: String, a: float = 1.0) -> Color:
	return Gfx.C(h, a)

static func RGB(r: float, g: float, b: float, a: float = 1.0) -> Color:
	return Cv.RGB(r, g, b, a)

static func cape(v: Cv, r: float, cy: float, sz: float, run: float, c0: String, c1: String, tr: String) -> void:
	var w := sin(run * 1.2) * r * 0.25
	v.lingrad(K(c0), K(c1), 0, cy + r * 0.5, 0, -sz * 0.05)
	v.S(RGB(0, 0, 0, 0.55), 2.0)
	v.begin()
	v.mv(-r * 0.6, cy + r * 0.55); v.ln(r * 0.6, cy + r * 0.55); v.ln(r * 1.3 + w, -sz * 0.04)
	v.qc(r * 0.65, sz * 0.1 + w * 0.4, 0, -sz * 0.02); v.qc(-r * 0.65, sz * 0.1 - w * 0.4, -r * 1.3 + w, -sz * 0.04)
	v.closep(); v.fs_()
	if tr != "":
		v.S(K(tr), 3.0)
		v.begin()
		v.mv(r * 1.3 + w, -sz * 0.04); v.qc(r * 0.65, sz * 0.1 + w * 0.4, 0, -sz * 0.02); v.qc(-r * 0.65, sz * 0.1 - w * 0.4, -r * 1.3 + w, -sz * 0.04)
		v.stroke()

# govdenin ARKASINDA kalan parcalar
static func before(c: CanvasItem, th: String, r: float, cy: float, sz: float, run: float, t: float) -> void:
	var v := Cv.new(c)
	match th:
		"royal": cape(v, r, cy, sz, run, "#c62828", "#6a0000", "#f5f5f5")
		"vampire": cape(v, r, cy, sz, run, "#b71c1c", "#1a0000", "#111111")
		"cyber":
			var a := 0.5 + 0.2 * sin(t * 4.0)
			for i in 6:
				v.F(RGB(0, 229, 255, a * 0.09))
				v.begin(); v.cir(0, cy, lerpf(r * 1.9, r * 0.7, float(i) / 5.0)); v.fill()
		"ninja":
			v.S(K("#4e342e"), r * 0.16)
			v.begin(); v.mv(-r * 0.5, cy + r * 0.9); v.ln(r * 1.15, cy - r * 1.2); v.stroke()
			v.S(K("#b0bec5"), r * 0.07)
			v.begin(); v.mv(-r * 0.5, cy + r * 0.9); v.ln(r * 1.15, cy - r * 1.2); v.stroke()
			v.S(K("#e53935"), r * 0.2)
			v.begin(); v.mv(-r * 0.5, cy + r * 0.9); v.ln(-r * 0.3, cy + r * 0.64); v.stroke()
		"astro":
			v.F(K("#cfd8dc")); v.S(K("#78909c"), 2.0)
			for q in [-1, 1]:
				v.begin(); v.rr(q * r * 0.9 - r * 0.2, cy + r * 0.1, r * 0.4, r * 0.9, r * 0.12); v.fs_()
			v.F(K("#ff7043"))
			for q in [-1, 1]:
				v.begin(); v.cir(q * r * 0.9, cy + r * 1.12, r * 0.1 + sin(t * 20.0) * r * 0.02); v.fill()

# govdenin USTUNE gelen parcalar
static func after(c: CanvasItem, th: String, r: float, cy: float, sz: float, k: int, t: float) -> void:
	var v := Cv.new(c)
	var ey := cy - r * 0.12
	var tw := t
	v.lw = 2.0
	match th:
		"cyber":
			v.save(); v.clip_ellipse(0, cy, r * 0.95, r * 1.02)
			v.F(RGB(8, 16, 48, 0.4)); v.fr(-r, cy - r * 1.1, r * 2, r * 2.2)
			v.S(K("#00e5ff"), 1.8); v.begin()
			v.mv(-r, cy + r * 0.55); v.ln(-r * 0.5, cy + r * 0.55); v.ln(-r * 0.32, cy + r * 0.8); v.ln(r * 0.3, cy + r * 0.8); v.ln(r * 0.5, cy + r * 0.55); v.ln(r, cy + r * 0.55)
			v.mv(-r * 0.8, cy - r * 0.15); v.ln(-r * 0.95, cy - r * 0.15); v.mv(r * 0.8, cy - r * 0.15); v.ln(r * 0.95, cy - r * 0.15)
			v.mv(-r * 0.2, cy + r * 0.55); v.ln(-r * 0.2, cy + r * 0.8); v.mv(r * 0.2, cy + r * 0.55); v.ln(r * 0.2, cy + r * 0.8)
			v.stroke(); v.restore()
			v.F(RGB(0, 229, 255, 0.3)); v.S(K("#00e5ff"), 2.6)
			v.begin(); v.rr(-r * 0.8, ey - r * 0.34, r * 1.6, r * 0.62, r * 0.2); v.fs_()
			v.S(RGB(255, 255, 255, 0.75), 1.6)
			var gx := fposmod(tw * 0.8, 1.0) * r * 1.5 - r * 0.75
			v.begin(); v.mv(gx, ey - r * 0.3); v.ln(gx + r * 0.2, ey + r * 0.24); v.stroke()
			for q in [-1, 1]:
				v.F(K("#263238")); v.S(K("#00e5ff"), 2.0)
				v.begin(); v.rr(q * r * 1.0 - r * 0.1, ey - r * 0.18, r * 0.2, r * 0.4, r * 0.06); v.fs_()
			v.S(K("#90a4ae"), 2.5)
			v.begin(); v.mv(r * 0.45, cy - r * 0.95); v.ln(r * 0.7, cy - r * 1.55); v.stroke()
			v.F(RGB(255, 64, 200, 0.55 + 0.45 * sin(tw * 7.0)))
			v.begin(); v.cir(r * 0.7, cy - r * 1.6, r * 0.12); v.fill()
		"knight":
			v.S(K("#37474f")); v.lingrad(K("#eceff1"), K("#78909c"), -r, cy - r, r, cy)
			v.begin(); v.arc(0, cy - r * 0.04, r * 1.05, PI + 0.12, TAU - 0.12); v.ln(r * 0.95, ey - r * 0.42); v.ln(-r * 0.95, ey - r * 0.42); v.closep(); v.fs_()
			v.F(K("#546e7a")); v.begin(); v.rr(-r * 0.1, cy - r * 1.08, r * 0.2, r * 0.66, r * 0.04); v.fs_()
			v.F(K("#37474f")); v.fr(-r * 0.95, ey - r * 0.46, r * 1.9, r * 0.1)
			v.lingrad(K("#ff5252"), K("#b71c1c"), 0, cy - r * 1.8, 0, cy - r * 1.0)
			v.begin(); v.mv(-r * 0.15, cy - r * 1.06); v.qc(-r * 0.5, cy - r * 1.9 + sin(tw * 5.0) * r * 0.1, r * 0.35, cy - r * 1.7); v.qc(r * 0.05, cy - r * 1.4, r * 0.15, cy - r * 1.06); v.closep(); v.fs_()
			v.lingrad(K("#eceff1"), K("#90a4ae"), 0, cy + r * 0.55, 0, cy + r * 1.1)
			v.begin(); v.mv(-r * 0.55, cy + r * 0.72); v.qc(0, cy + r * 0.55, r * 0.55, cy + r * 0.72); v.ln(r * 0.4, cy + r * 1.0); v.qc(0, cy + r * 1.18, -r * 0.4, cy + r * 1.0); v.closep(); v.fs_()
			v.F(K("#e53935")); v.begin(); v.mv(0, cy + r * 0.76); v.ln(r * 0.12, cy + r * 0.9); v.ln(0, cy + r * 1.04); v.ln(-r * 0.12, cy + r * 0.9); v.fill()
		"ninja":
			v.save(); v.clip_ellipse(0, cy, r * 0.95, r * 1.02)
			v.F(K("#1c1c24")); v.begin(); v.mv(-r, cy + r * 0.08); v.qc(0, cy + r * 0.02, r, cy + r * 0.08); v.ln(r, cy + r * 1.2); v.ln(-r, cy + r * 1.2); v.closep(); v.fill()
			v.S(RGB(255, 255, 255, 0.18), 1.5); v.begin(); v.mv(-r * 0.7, cy + r * 0.3); v.ln(r * 0.7, cy + r * 0.34); v.stroke(); v.restore()
			v.lingrad(K("#ff5252"), K("#b71c1c"), 0, cy - r * 0.62, 0, cy - r * 0.36); v.S(K("#5a0000"), 2.0)
			v.begin(); v.mv(-r, cy - r * 0.5); v.qc(0, cy - r * 0.66, r, cy - r * 0.5); v.ln(r, cy - r * 0.3); v.qc(0, cy - r * 0.46, -r, cy - r * 0.3); v.closep(); v.fs_()
			v.F(K("#e0e0e0")); v.begin(); v.rr(-r * 0.2, cy - r * 0.56, r * 0.4, r * 0.2, r * 0.04); v.fill()
			v.F(K("#d32f2f"))
			for q in [0, 1]:
				var w := sin(tw * 6.0 + q) * r * 0.12
				v.begin(); v.mv(r * 0.95, cy - r * 0.4); v.qc(r * 1.5, cy - r * 0.45 + w, r * 1.85, cy - r * 0.2 + q * r * 0.35 + w); v.ln(r * 1.7, cy - r * 0.12 + q * r * 0.35 + w); v.qc(r * 1.4, cy - r * 0.3 + w, r * 0.95, cy - r * 0.3); v.fs_()
		"pirate":
			v.F(K("#111111")); v.begin(); v.el(r * 0.38, ey, r * 0.3, r * 0.34); v.fill()
			v.S(K("#111111"), 2.4); v.begin(); v.mv(r * 0.38 - r * 0.3, ey - r * 0.2); v.ln(-r * 0.9, cy - r * 0.62); v.mv(r * 0.38 + r * 0.28, ey - r * 0.1); v.ln(r * 0.96, cy - r * 0.45); v.stroke()
			v.lingrad(K("#37474f"), K("#0b0f12"), 0, cy - r * 1.55, 0, cy - r * 0.75); v.S(K("#000000"), 2.5)
			v.begin(); v.mv(-r * 1.3, cy - r * 0.7); v.qc(-r * 0.9, cy - r * 1.0, -r * 0.62, cy - r * 1.45); v.qc(0, cy - r * 1.75, r * 0.62, cy - r * 1.45); v.qc(r * 0.9, cy - r * 1.0, r * 1.3, cy - r * 0.7); v.qc(0, cy - r * 0.95, -r * 1.3, cy - r * 0.7); v.closep(); v.fs_()
			v.S(K("#ffc107"), 2.2); v.begin(); v.mv(-r * 1.3, cy - r * 0.7); v.qc(0, cy - r * 0.95, r * 1.3, cy - r * 0.7); v.stroke()
			v.F(Color.WHITE); v.begin(); v.cir(0, cy - r * 1.18, r * 0.17); v.fill(); v.fr(-r * 0.08, cy - r * 1.03, r * 0.16, r * 0.1)
			v.F(K("#111111")); v.begin(); v.cir(-r * 0.06, cy - r * 1.2, r * 0.035); v.cir(r * 0.06, cy - r * 1.2, r * 0.035); v.fill()
			v.S(K("#ffc107"), 2.4); v.begin(); v.cir(-r * 0.98, cy + r * 0.12, r * 0.12); v.stroke()
		"astro":
			v.F(RGB(160, 225, 255, 0.16)); v.S(RGB(255, 255, 255, 0.9), maxf(3.0, r * 0.12))
			v.begin(); v.cir(0, cy, r * 1.18); v.fs_()
			v.S(RGB(255, 255, 255, 0.7), maxf(2.0, r * 0.07)); v.begin(); v.arc(0, cy, r * 0.98, PI * 1.1, PI * 1.42); v.stroke()
			v.lingrad(K("#fafafa"), K("#90a4ae"), 0, cy + r * 0.92, 0, cy + r * 1.22); v.S(K("#607d8b"), 2.0)
			v.begin(); v.el(0, cy + r * 1.1, r * 0.85, r * 0.2); v.fs_()
			v.F(K("#e53935")); v.fr(-r * 0.5, cy + r * 1.05, r * 0.2, r * 0.1); v.F(K("#1e88e5")); v.fr(r * 0.3, cy + r * 1.05, r * 0.2, r * 0.1)
			v.S(K("#90a4ae"), 2.5); v.begin(); v.mv(-r * 0.9, cy - r * 0.75); v.ln(-r * 1.1, cy - r * 1.4); v.stroke()
			v.F(K("#ff5252")); v.begin(); v.cir(-r * 1.1, cy - r * 1.45, r * 0.09); v.fill()
		"rock":
			var cols := ["#ff1744", "#ff9100", "#ffea00", "#00e676", "#00b0ff"]
			for i in 5:
				var a := (i - 2) * 0.28
				var bx := sin(a) * r * 0.7
				var by := cy - cos(a) * r * 0.98
				var hh := r * (0.95 if i == 2 else 0.75)
				var sh := sin(tw * 4.0 + i) * r * 0.04
				v.F(K(cols[i])); v.S(RGB(0, 0, 0, 0.6), 2.0)
				v.begin(); v.mv(bx - r * 0.16, by + r * 0.08); v.ln(bx + sin(a) * r * 0.25 + sh, by - hh); v.ln(bx + r * 0.16, by + r * 0.08); v.closep(); v.fs_()
			for q in [-1, 1]:
				var x: float = q * r * 0.4
				v.lingrad(K("#37474f"), K("#050a10"), 0, ey - r * 0.2, 0, ey + r * 0.24); v.S(K("#111111"), maxf(2.0, r * 0.09))
				v.begin(); v.mv(x - r * 0.32, ey - r * 0.2); v.ln(x + r * 0.32, ey - r * 0.2); v.qc(x + r * 0.34, ey + r * 0.3, x, ey + r * 0.26); v.qc(x - r * 0.34, ey + r * 0.3, x - r * 0.32, ey - r * 0.2); v.fs_()
				v.S(RGB(255, 255, 255, 0.55), maxf(1.5, r * 0.05)); v.begin(); v.mv(x - r * 0.2, ey - r * 0.1); v.ln(x - r * 0.04, ey - r * 0.12); v.stroke()
			v.S(K("#111111"), maxf(2.0, r * 0.1)); v.begin()
			v.mv(-r * 0.1, ey - r * 0.06); v.qc(0, ey - r * 0.18, r * 0.1, ey - r * 0.06); v.mv(-r * 0.7, ey - r * 0.04); v.ln(-r * 1.0, ey - r * 0.1); v.mv(r * 0.7, ey - r * 0.04); v.ln(r * 1.0, ey - r * 0.1); v.stroke()
			v.S(K("#ffc107"), 2.4); v.begin(); v.arc(0, cy + r * 0.1, r * 0.92, PI * 0.18, PI * 0.82); v.stroke()
			v.F(K("#ffc107")); v.begin(); v.cir(0, cy + r * 1.0, r * 0.09); v.fill()
		"wizard":
			v.F(K("#f5f5f5")); v.S(K("#9e9e9e"), 2.0)
			v.begin(); v.mv(-r * 0.7, cy + r * 0.34); v.qc(-r * 0.55, cy + r * 0.18, -r * 0.2, cy + r * 0.36); v.qc(0, cy + r * 0.3, r * 0.2, cy + r * 0.36); v.qc(r * 0.55, cy + r * 0.18, r * 0.7, cy + r * 0.34); v.qc(r * 0.6, cy + r * 0.9, 0, cy + r * 1.28); v.qc(-r * 0.6, cy + r * 0.9, -r * 0.7, cy + r * 0.34); v.closep(); v.fs_()
			v.F(K("#5d1a1a")); v.begin(); v.el(0, cy + r * 0.5, r * 0.12, r * 0.07); v.fill()
			v.lingrad(K("#7e57c2"), K("#311b92"), 0, cy - r * 2.2, 0, cy - r * 0.8); v.S(K("#1a0f4d"), 2.5)
			v.begin(); v.mv(-r * 0.82, cy - r * 0.72); v.qc(-r * 0.5, cy - r * 1.4, -r * 0.05, cy - r * 2.05); v.qc(r * 0.45, cy - r * 2.25, r * 0.72, cy - r * 1.95); v.qc(r * 0.3, cy - r * 1.5, r * 0.82, cy - r * 0.72); v.closep(); v.fs_()
			v.lingrad(K("#9575cd"), K("#4527a0"), 0, cy - r * 0.95, 0, cy - r * 0.5)
			v.begin(); v.el(0, cy - r * 0.68, r * 1.4, r * 0.26); v.fs_()
			v.F(K("#ffd54f")); v.fr(-r * 0.78, cy - r * 0.84, r * 1.56, r * 0.1)
			var tw2 := 0.5 + 0.5 * sin(tw * 5.0)
			v.F(RGB(255, 235, 120, 0.6 + tw2 * 0.4))
			for s in [[-0.25, -1.15, 0.13], [0.28, -1.55, 0.1], [0.05, -1.85, 0.08]]:
				v.begin(); v.cir(s[0] * r, cy + s[1] * r, r * s[2]); v.fill()
		"royal":
			v.lingrad(K("#fff59d"), K("#ff8f00"), 0, cy - r * 1.6, 0, cy - r * 0.7); v.S(K("#8a5a00"), 2.4)
			v.begin(); v.mv(-r * 0.7, cy - r * 0.68); v.ln(-r * 0.82, cy - r * 1.45); v.ln(-r * 0.4, cy - r * 1.1); v.ln(-r * 0.2, cy - r * 1.62); v.ln(0, cy - r * 1.18); v.ln(r * 0.2, cy - r * 1.62); v.ln(r * 0.4, cy - r * 1.1); v.ln(r * 0.82, cy - r * 1.45); v.ln(r * 0.7, cy - r * 0.68); v.closep(); v.fs_()
			v.F(K("#e08e00")); v.begin(); v.rr(-r * 0.72, cy - r * 0.84, r * 1.44, r * 0.17, r * 0.05); v.fs_()
			for g in [[-0.82, -1.45, "#ffffff", 0.08], [-0.2, -1.62, "#ffffff", 0.08], [0.2, -1.62, "#ffffff", 0.08], [0.82, -1.45, "#ffffff", 0.08], [-0.35, -0.76, "#29b6f6", 0.07], [0.35, -0.76, "#66bb6a", 0.07], [0.0, -0.76, "#e53935", 0.1]]:
				v.F(K(g[2])); v.begin(); v.cir(g[0] * r, cy + g[1] * r, g[3] * r); v.fill(); v.lw = 1.2; v.stroke()
			v.F(K("#fffdf5")); v.S(K("#bdbdbd"), 1.5)
			for i in 7:
				var a2 := PI * 0.18 + i * (PI * 0.64 / 6.0)
				v.begin(); v.cir(cos(a2) * r * 0.9, cy + r * 0.1 + sin(a2) * r * 0.95, r * 0.075); v.fs_()
		"vampire":
			v.save(); v.clip_ellipse(0, cy, r * 0.95, r * 1.02); v.F(RGB(235, 225, 255, 0.2)); v.fr(-r, cy - r * 1.1, r * 2, r * 2.2); v.restore()
			v.lingrad(K("#2b2b36"), K("#07070a"), 0, cy - r * 1.2, 0, cy - r * 0.6); v.S(K("#000000"), 2.2)
			v.begin(); v.arc(0, cy - r * 0.02, r * 1.04, PI + 0.2, TAU - 0.2); v.ln(r * 0.9, cy - r * 0.52); v.qc(r * 0.4, cy - r * 0.56, 0, cy - r * 0.34); v.qc(-r * 0.4, cy - r * 0.56, -r * 0.9, cy - r * 0.52); v.closep(); v.fs_()
			v.F(Color.WHITE); v.S(K("#999999"), 1.2)
			for q in [-1, 1]:
				v.begin(); v.mv(q * r * 0.12, cy + r * 0.18); v.ln(q * r * 0.2, cy + r * 0.18); v.ln(q * r * 0.16, cy + r * 0.4); v.closep(); v.fs_()
			v.lingrad(K("#e53935"), K("#1a0000"), 0, cy + r * 0.78, 0, cy + r * 1.2); v.S(K("#000000"), 2.0)
			for q in [-1, 1]:
				v.begin(); v.mv(0, cy + r * 0.98); v.ln(q * r * 0.9, cy + r * 0.62); v.ln(q * r * 0.62, cy + r * 1.12); v.closep(); v.fs_()

# Yilbasi aksesuarlari: mask bit1 sapka, bit2 atki, bit4 cam sapka
static func evacc(c: CanvasItem, r: float, cy: float, m: int, t: float) -> void:
	if m == 0:
		return
	var v := Cv.new(c)
	v.S(RGB(0, 0, 0, 0.45), 2.0)
	if m & 2:
		v.F(K("#c62828")); v.begin(); v.rr(-r * 0.85, cy + r * 0.62, r * 1.7, r * 0.26, r * 0.13); v.fs_()
		v.F(K("#2e7d32"))
		for i in 4:
			v.fr(-r * 0.7 + i * r * 0.4, cy + r * 0.64, r * 0.14, r * 0.22)
		v.F(K("#c62828")); v.begin(); v.rr(r * 0.35, cy + r * 0.8, r * 0.26, r * 0.6, r * 0.08); v.fs_()
		v.F(K("#2e7d32")); v.fr(r * 0.37, cy + r * 1.0, r * 0.22, r * 0.1)
	if m & 4:
		v.F(K("#2e7d32")); v.begin(); v.mv(-r * 0.78, cy - r * 0.8); v.ln(r * 0.78, cy - r * 0.8); v.ln(0, cy - r * 1.55); v.closep(); v.fs_()
		v.F(K("#388e3c")); v.begin(); v.mv(-r * 0.52, cy - r * 1.3); v.ln(r * 0.52, cy - r * 1.3); v.ln(0, cy - r * 2.0); v.closep(); v.fs_()
		var cl := ["#e53935", "#ffd54f", "#29b6f6", "#ec407a", "#ffffff"]
		var pp := [[-0.4, -0.95], [0.38, -1.0], [0.0, -1.2], [-0.2, -1.55], [0.2, -1.5]]
		for i in 5:
			v.ga = 1.0 if sin(t * 4.0 + i * 1.9) > -0.3 else 0.35
			v.F(K(cl[i])); v.begin(); v.cir(pp[i][0] * r, cy + pp[i][1] * r, r * 0.07); v.fill()
		v.ga = 1.0
		v.F(K("#ffd54f")); v.begin()
		for i in 10:
			var a := -PI / 2.0 + i * PI / 5.0
			var q := r * 0.1 if i % 2 == 1 else r * 0.24
			v.ln(cos(a) * q, cy - r * 2.05 + sin(a) * q)
		v.closep(); v.fs_()
	if m & 1:
		v.F(K("#d32f2f")); v.begin(); v.mv(-r * 0.7, cy - r * 0.78); v.qc(-r * 0.5, cy - r * 1.8, r * 0.55, cy - r * 1.75); v.qc(r * 0.45, cy - r * 1.3, r * 0.75, cy - r * 0.78); v.closep(); v.fs_()
		v.F(Color.WHITE); v.begin(); v.rr(-r * 0.85, cy - r * 0.98, r * 1.7, r * 0.3, r * 0.15); v.fs_()
		v.begin(); v.cir(r * 0.58, cy - r * 1.75, r * 0.17); v.fs_()
