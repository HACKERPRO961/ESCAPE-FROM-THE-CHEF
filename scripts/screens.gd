class_name Screens
extends RefCounted
# Menu ve ilerleme ekranlari (ana menu, secim, market, hedefler, rozetler, profil, hub, ayarlar, skorlar)

const CX := Gfx.CX
const SIDE := [[42, 340], [42, 440], [438, 340], [438, 440], [438, 540]]
const SIDEL := [["GÜNLÜK", "Daily"], ["ÇARK", "Wheel"], ["YOLDAŞ", "Pets"], ["GÖREV", "Tasks"], ["YILBAŞI", "New Year"]]
const NAVK := ["lb", "cos", "badges", "shop", "goals", "set"]
const SIDEK := ["", "wheel", "pets", "tasks", ""]
const NAVL := [["SKOR", "SCORES"], ["KOSTÜM", "LOOKS"], ["ROZET", "BADGES"], ["MARKET", "SHOP"], ["HEDEF", "GOALS"], ["AYAR", "SETTINGS"]]

var m   # main
var btns: Array = []
var view := 0
var hubT := 0
var tour_all := false
var bpg := 0
var bsel := 0
var gpg := 0
var cview := 0
var editing := false
var name_edit: LineEdit = null
var cprev := 0
var confirm := false
var wa := 0.0          # cark acisi
var w_spin := false
var w_t := 0.0
var w_from := 0.0
var w_delta := 0.0
var w_idx := 0
var w_txt := ""
var shop_msg := ""
var shop_msg_t := 0.0

func _init(main_ref) -> void:
	m = main_ref

func P() -> Profile:
	return m.P

func T(a: String, b: String) -> String:
	return m.T(a, b)

# ---------------------------------------------------------------- yardimcilar
func btn(c: CanvasItem, id: String, x: float, y: float, w: float, h: float, label: String, col: Color, fs: float = 24.0) -> void:
	Gfx.button(c, x, y, w, h, label, col, fs)
	btns.append({"id": id, "r": Rect2(x, y, w, h)})

func area(id: String, x: float, y: float, w: float, h: float) -> void:
	btns.append({"id": id, "r": Rect2(x, y, w, h)})

func hit(p: Vector2) -> String:
	for i in range(btns.size() - 1, -1, -1):
		if btns[i].r.has_point(p):
			return btns[i].id
	return ""

func title(c: CanvasItem, s: String) -> void:
	Gfx.text(c, s, CX, 70, 36, Gfx.C("#ffd54f"))

func pills(c: CanvasItem) -> void:
	Gfx.rrect(c, 10, 10, 118, 36, 18, Color(0.078, 0.031, 0.125, 0.55))
	Gfx.rrect(c, 136, 10, 118, 36, 18, Color(0.078, 0.031, 0.125, 0.55))
	Gfx.circle(c, 30, 28, 9, Gfx.C("#ffc107"))
	Gfx.text(c, str(P().bank), 46, 28, 20, Gfx.C("#ffc107"), "left")
	gem(c, 156, 28, 10)
	Gfx.text(c, str(P().gems), 172, 28, 20, Gfx.C("#4dd0e1"), "left")

func gem(c: CanvasItem, x: float, y: float, r: float) -> void:
	Gfx.poly(c, [[x - r * 0.55, y - r], [x + r * 0.55, y - r], [x + r, y - r * 0.2], [x, y + r], [x - r, y - r * 0.2]], Gfx.C("#00acc1"))
	Gfx.poly(c, [[x - r * 0.4, y - r * 0.8], [x + r * 0.1, y - r * 0.8], [x - r * 0.3, y - r * 0.2]], Color(1, 1, 1, 0.5))
	Gfx.poly_line(c, [[x - r * 0.55, y - r], [x + r * 0.55, y - r], [x + r, y - r * 0.2], [x, y + r], [x - r, y - r * 0.2]], Gfx.C("#006064"), 1.5, true)

func back(c: CanvasItem) -> void:
	btn(c, "back", 140, 722, 200, 54, T("◀ GERİ", "◀ BACK"), Gfx.C("#7e57c2"), 24)

func panel(c: CanvasItem, x: float, y: float, w: float, h: float, col: Color = Color(0.078, 0.031, 0.125, 0.72)) -> void:
	Gfx.rrect(c, x, y, w, h, 16, col)
	Gfx.rrect_line(c, x, y, w, h, 16, Color(1, 0.84, 0.31, 0.35), 2.0)

func bar(c: CanvasItem, x: float, y: float, w: float, h: float, k: float, col: Color) -> void:
	Gfx.rrect(c, x, y, w, h, h * 0.5, Color(0, 0, 0, 0.5))
	if k > 0.01:
		Gfx.rrect(c, x, y, w * clampf(k, 0.0, 1.0), h, h * 0.5, col)

func note(s: String) -> void:
	shop_msg = s
	shop_msg_t = 1.8

func note_draw(c: CanvasItem) -> void:
	if shop_msg_t > 0.0:
		var age := 1.8 - shop_msg_t
		var up := (1.0 - minf(age * 6.0, 1.0)) * 18.0
		Gfx.galpha = clampf(minf(shop_msg_t * 2.0, age * 8.0), 0.0, 1.0)
		var w := clampf(shop_msg.length() * 9.0 + 56.0, 180.0, 420.0)
		var x0 := CX - w * 0.5
		Gfx.rrect(c, x0 + 2, 646 + up, w, 44, 22, Color(0, 0, 0, 0.3))
		Gfx.rrect(c, x0, 640 + up, w, 44, 22, Color(0.09, 0.05, 0.17, 0.93))
		Gfx.rrect_line(c, x0, 640 + up, w, 44, 22, Color(1, 0.84, 0.31, 0.7), 1.5)
		Gfx.text(c, shop_msg, CX, 668 + up, 16, Color.WHITE)
		Gfx.galpha = 1.0

func update(dt: float) -> void:
	shop_msg_t = maxf(0.0, shop_msg_t - dt)
	if w_spin:
		w_t += dt
		var u := minf(1.0, w_t / 3.6)
		wa = w_from + w_delta * (1.0 - pow(1.0 - u, 3.0))
		if u >= 1.0:
			w_spin = false
			P().toast(T("Çark: ", "Wheel: ") + w_txt, "", "#6a1b9a")
			m.snd(780, 0.3, "tri", 0.1, 400)

# ---------------------------------------------------------------- yonlendirme
func draw(c: CanvasItem) -> void:
	btns = []
	Gfx.rect(c, 0, 0, Gfx.W, Gfx.H, Color(0.078, 0.031, 0.125, 0.66))
	match m.st:
		"menu", "tour": _menu(c)
		"select": _select(c)
		"shop": _shop(c)
		"goals": _goals(c)
		"badges": _badges(c)
		"prof": _profile(c)
		"hub": _hub(c)
		"set": _settings(c)
		"lb": _lb(c)
		"prem": _prem(c)
		"cos": _cos(c)
	if editing:
		btns = []
		edit_overlay(c)
	note_draw(c)

func _soon(c: CanvasItem, s: String) -> void:
	title(c, s)
	pills(c)
	Gfx.text(c, T("Yakında!", "Coming soon!"), CX, 360, 36, Color.WHITE)
	back(c)

func tap(p: Vector2) -> void:
	var id := hit(p)
	if editing:
		if id == "ren_ok":
			_finish_rename(true)
		elif id == "ren_no":
			_finish_rename(false)
		return
	if id != "":
		on(id)

func on(id: String) -> void:
	var pr := P()
	m.snd(520, 0.06, "sine", 0.05)
	if id == "back":
		m.st = "menu"
		confirm = false
		return
	if id == "back_shop":
		m.st = "shop"
		return
	if id == "play":
		view = pr.sel
		m.st = "select"
		return
	if id.begins_with("nav_"):
		var k: String = id.substr(4)
		if not nav_open(NAVK.find(k)):
			lock_msg(k)
			return
		if k == "lb":
			m.S.lb_tab = 1
			m.S.lb_data = []
			m.S.lb_fetch()
		if k == "cos":
			cview = pr.sel
			cprev = int(pr.seq[cview])
		m.st = k
		bpg = 0
		bsel = 0
		return
	if id.begins_with("side_"):
		var si := int(id.substr(5))
		if not side_open(si):
			lock_msg(SIDEK[si])
			return
		hubT = si
		m.st = "hub"
		return
	if id == "prof":
		m.st = "prof"
		return
	match m.st:
		"select": _select_on(id)
		"shop": _shop_on(id)
		"prem": _prem_on(id)
		"goals":
			if id == "gprev": gpg = maxi(0, gpg - 1)
			elif id == "gnext": gpg = mini(1, gpg + 1)
		"badges": _badges_on(id)
		"hub": _hub_on(id)
		"cos": _cos_on(id)
		"lb": _lb_on(id)
		"set": _settings_on(id)

# ---------------------------------------------------------------- ana menu
func side_vis(i: int) -> bool:
	if i == 4:
		return P().ev_on()
	return true

func side_open(i: int) -> bool:
	return SIDEK[i] == "" or P().unlocked(SIDEK[i])

func nav_vis(_i: int) -> bool:
	return true

func nav_open(i: int) -> bool:
	return i == 1 or i == 3 or i == 5 or P().unlocked(NAVK[i])

func lock_msg(key: String) -> void:
	P().toast(T("Kilitli", "Locked"), T("Sv ", "Lv ") + str(Data.UNL.get(key, 1)) + T("'de açılır", " unlocks it"), "#37474f")
	m.snd(180, 0.15, "square", 0.05, -60)

func nav_list() -> Array:
	var a := []
	for i in 6:
		if nav_vis(i):
			a.append(i)
	var out := []
	for k in a.size():
		out.append([a[k], roundi(14.0 + 452.0 * (k + 0.5) / a.size())])
	return out

func _menu(c: CanvasItem) -> void:
	var t: float = m.t
	var bb := sin(t * 2.0) * 3.0
	if m.logo != null:
		var lr := Rect2(CX - 98, 150 + bb - 98, 196, 196)
		Gfx.rrect(c, lr.position.x - 4, lr.position.y - 4, 204, 204, 28, Gfx.C("#ffd54f"))
		c.draw_texture_rect(m.logo, lr, false)
	else:
		Gfx.text(c, "ESCAPE FROM THE CHEF", CX, 150, 30, Color.WHITE)
	Gfx.text(c, T("Şef peşinde! Engellerden kaç.", "The chef is after you! Dodge the hazards."), CX, 270, 19, Color.WHITE)
	for i in 5:
		if not side_vis(i):
			continue
		var s: Array = SIDE[i]
		var x: float = s[0]
		var y: float = s[1]
		var op := side_open(i)
		var al := op and ((i == 0 and P().daily_reward() > 0) or (i == 1 and P().wheel_free()))
		Gfx.circle(c, x, y, 29, Color(0.078, 0.031, 0.125, 0.7))
		Gfx.ellipse_line(c, x, y, 29, 29, Color(1, 0.84, 0.31, 1.0 if al else 0.5), 3.0 if al else 2.0)
		if op:
			_side_icon(c, i, x, y)
		else:
			Gfx.galpha = 0.28
			_side_icon(c, i, x, y)
			Gfx.galpha = 1.0
			Gfx.lock(c, x, y, 1.6)
		if al:
			Gfx.circle(c, x + 21, y - 21, 7, Gfx.C("#e53935"))
			Gfx.text(c, "!", x + 21, y - 21, 11, Color.WHITE, "center", false)
		if op:
			Gfx.text(c, SIDEL[i][1 if m.lang == "en" else 0], x, y + 43, 11, Color.WHITE)
		else:
			Gfx.text(c, T("Sv ", "Lv ") + str(Data.UNL[SIDEK[i]]), x, y + 43, 12, Gfx.C("#ffd54f"))
		area("side_" + str(i), x - 34, y - 34, 68, 80)
	Gfx.ellipse(c, CX, 512, 80, 15, Color(0, 0, 0, 0.3))
	Chars.fruit(c, P().sel, CX, 508.0 - absf(sin(m.run)) * 8.0, 88.0, m.run)
	var pl := 1.0 + sin(t * 4.0) * 0.04
	c.draw_set_transform(Vector2(CX, 598) * (1.0 - pl), 0.0, Vector2(pl, pl))
	Gfx.button(c, 120, 560, 240, 76, T("OYNA", "PLAY"), Gfx.C("#43a047"), 34)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	area("play", 120, 560, 240, 76)
	Gfx.text(c, T("En iyi: ", "Best: ") + str(P().best), CX, 662, 18, Color.WHITE)
	pills(c)
	# seviye
	var l := P().lv_of(P().xp)
	Gfx.rrect(c, 262, 10, 208, 36, 18, Color(0.078, 0.031, 0.125, 0.6))
	Gfx.text(c, T("Sv ", "Lv ") + str(l + 1) + " " + P().lv_name(l), 366, 26, 13, Gfx.C("#ffd54f"))
	var k := 1.0
	if l < 9:
		k = float(P().xp - Data.LX[l]) / float(Data.LX[l + 1] - Data.LX[l])
	bar(c, 286, 32, 160, 6, 6.0 * 0.0 + 1.0, Color(0, 0, 0, 0))
	bar(c, 286, 32, 160, 6, k, Gfx.C("#66bb6a"))
	area("prof", 262, 10, 208, 36)
	# alt menu
	Gfx.rrect(c, 14, 676, 452, 100, 22, Color(0.078, 0.031, 0.125, 0.78))
	Gfx.rrect_line(c, 14, 676, 452, 100, 22, Color(1, 0.84, 0.31, 0.6), 2.0)
	for it in nav_list():
		var i: int = it[0]
		var x: float = it[1]
		Gfx.circle(c, x, 714, 27, Color(1, 1, 1, 0.1))
		if nav_open(i):
			_nav_icon(c, i, x, 714)
			Gfx.text(c, NAVL[i][1 if m.lang == "en" else 0], x, 758, 12, Color.WHITE)
		else:
			Gfx.galpha = 0.28
			_nav_icon(c, i, x, 714)
			Gfx.galpha = 1.0
			Gfx.lock(c, x, 714, 1.7)
			Gfx.text(c, T("Sv ", "Lv ") + str(Data.UNL[NAVK[i]]), x, 758, 12, Gfx.C("#ffd54f"))
		area("nav_" + NAVK[i], x - 36, 680, 72, 92)

func _side_icon(c: CanvasItem, i: int, x: float, y: float) -> void:
	var OL := Gfx.OL
	if i == 0:
		# hediye kutusu
		Gfx.soft_shadow(c, x, y + 15, 14.0, 3.0, 0.25)
		Gfx.rrect(c, x - 15, y - 5, 30, 22, 4, OL)
		Gfx.vgrad_r(c, x - 14, y - 4, 28, 20, 3, Gfx.C("#ff9a3c"), Gfx.C("#d84e00"))
		Gfx.rrect(c, x - 17, y - 12, 34, 10, 4, OL)
		Gfx.vgrad_r(c, x - 16, y - 11, 32, 8, 3, Gfx.C("#ffd08a"), Gfx.C("#f08a24"))
		Gfx.rect(c, x - 3.5, y - 11, 7, 28, Gfx.C("#fffdf5"))
		Gfx.rect(c, x - 14, y - 10, 28, 2, Color(1, 1, 1, 0.45))
		for q in [-1, 1]:
			Gfx.ellipse(c, x + q * 7, y - 17, 7, 5, OL)
			Gfx.ellipse(c, x + q * 7, y - 17, 5.5, 3.8, Gfx.C("#fffdf5"))
		Gfx.sphere(c, x, y - 13, 3.4, Gfx.C("#e0d6bd"), Color.WHITE, 3)
	elif i == 1:
		# sans carki
		var cl := ["#ffb300", "#26c6da", "#ef6c00", "#8e24aa", "#43a047", "#e53935"]
		Gfx.circle(c, x, y + 1, 20, OL)
		var sp: float = m.t * (2.0 if P().wheel_free() else 0.4)
		for k in 6:
			var pts := [[x, y + 1]]
			for j in 7:
				var a: float = sp + (k + j / 6.0) * 1.0472
				pts.append([x + cos(a) * 17.0, y + 1 + sin(a) * 17.0])
			Gfx.poly(c, pts, Gfx.C(cl[k]))
		Gfx.circle(c, x, y + 1, 17, Color(1, 1, 1, 0.0))
		Gfx.ellipse_line(c, x, y + 1, 17, 17, Gfx.C("#fff3c4"), 2.0)
		for k in 6:
			var a2: float = sp + k * 1.0472
			Gfx.circle(c, x + cos(a2) * 17, y + 1 + sin(a2) * 17, 1.6, Color.WHITE)
		Gfx.sphere(c, x, y + 1, 5, Gfx.C("#c79100"), Gfx.C("#fff3c4"), 4)
		Gfx.poly(c, [[x - 6, y - 24], [x + 6, y - 24], [x, y - 13]], OL)
		Gfx.poly(c, [[x - 4, y - 22.5], [x + 4, y - 22.5], [x, y - 15.5]], Gfx.C("#ff5252"))
	elif i == 4:
		# yilbasi agaci
		var OLc := Gfx.OL
		Gfx.rrect(c, x - 3.5, y + 12, 7, 7, 1.5, OLc)
		Gfx.rect(c, x - 2.5, y + 12, 5, 6, Gfx.C("#8d5a2b"))
		var tw := [[16.0, 14.0, 3.0], [13.0, 5.0, -6.0], [9.5, -3.0, -14.0]]
		for ti in 3:
			var q: Array = tw[ti]
			Gfx.poly(c, [[x - q[0] - 1.5, y + q[1] + 1.5], [x + q[0] + 1.5, y + q[1] + 1.5], [x, y + q[2] - 2.5]], OLc)
			Gfx.poly(c, [[x - q[0], y + q[1]], [x + q[0], y + q[1]], [x, y + q[2]]], Gfx.C("#2e9d3f") if ti % 2 == 0 else Gfx.C("#3cb04e"))
			Gfx.poly(c, [[x - q[0], y + q[1]], [x, y + q[1]], [x, y + q[2]]], Color(0, 0.2, 0.05, 0.25))
		var oc := ["#e53935", "#ffd54f", "#29b6f6", "#ec407a"]
		var op := [[-6, 10], [5, 9], [-1, 1], [-5, -1], [4, -8]]
		for oi in 5:
			var on2 := sin(m.t * 4.0 + oi * 1.9) > -0.3
			Gfx.sphere(c, x + op[oi][0], y + op[oi][1], 2.3, Gfx.C(oc[oi % 4]).darkened(0.1 if on2 else 0.5), Gfx.C(oc[oi % 4]).lightened(0.5), 3)
		var sr: Array = []
		for si in 10:
			var sa := -PI / 2.0 + si * PI / 5.0
			var sq2 := 3.0 if si % 2 == 1 else 7.0
			sr.append([x + cos(sa) * sq2, y - 18 + sin(sa) * sq2])
		Gfx.poly(c, sr, Gfx.C("#ffd54f"))
		Gfx.sparkle(c, x + 5, y - 20, 6.0 * (0.6 + 0.4 * sin(m.t * 5.0)))
	elif i == 2:
		_pet(c, maxi(P().pet_s, 0), x, y + 2, 15.0)
	else:
		# gorev defteri
		Gfx.soft_shadow(c, x, y + 17, 12.0, 3.0, 0.25)
		Gfx.rrect(c, x - 14, y - 18, 28, 36, 5, OL)
		Gfx.vgrad_r(c, x - 13, y - 17, 26, 34, 4, Color.WHITE, Gfx.C("#d9e2ea"))
		Gfx.rrect(c, x - 8, y - 22, 16, 9, 3, OL)
		Gfx.vgrad_r(c, x - 7, y - 21, 14, 7, 2, Gfx.C("#90a4ae"), Gfx.C("#546e7a"))
		Gfx.circle(c, x, y - 18, 1.8, Color.WHITE)
		for r in 3:
			var yy := y - 8 + r * 9
			Gfx.rrect(c, x - 9, yy - 3, 6, 6, 2, Gfx.C("#43a047") if r < 2 else Gfx.C("#b0bec5"))
			if r < 2:
				Gfx.poly_line(c, [[x - 8, yy], [x - 6.5, yy + 1.8], [x - 4, yy - 2]], Color.WHITE, 1.6)
			Gfx.rrect(c, x - 1, yy - 1.5, 10, 3, 1.5, Gfx.C("#78909c"))

func _nav_icon(c: CanvasItem, i: int, x: float, y: float) -> void:
	var OL := Gfx.OL
	match i:
		0:
			# kupa
			for q in [-1, 1]:
				Gfx.ellipse_line(c, x + q * 12, y - 6, 5, 6, OL, 4.0)
				Gfx.ellipse_line(c, x + q * 12, y - 6, 5, 6, Gfx.C("#e0a800"), 2.0)
			Gfx.poly(c, [[x - 13, y - 15], [x + 13, y - 15], [x + 10, y + 3], [x + 4, y + 8], [x - 4, y + 8], [x - 10, y + 3]], OL)
			Gfx.poly(c, [[x - 11.5, y - 13.5], [x + 11.5, y - 13.5], [x + 8.5, y + 2], [x + 3, y + 6.5], [x - 3, y + 6.5], [x - 8.5, y + 2]], Gfx.C("#ffca28"))
			Gfx.poly(c, [[x - 11.5, y - 13.5], [x - 4, y - 13.5], [x - 3, y + 6.5], [x - 8.5, y + 2]], Color(1, 1, 0.8, 0.55))
			Gfx.rect(c, x - 3, y + 7, 6, 5, Gfx.C("#e09a00"))
			Gfx.rrect(c, x - 10, y + 11, 20, 5, 2, OL)
			Gfx.rrect(c, x - 9, y + 12, 18, 3, 1.5, Gfx.C("#8d5a1b"))
			Gfx.sparkle(c, x + 6, y - 8, 5)
		1:
			# tac
			var pts := [[x - 15, y + 11], [x - 16, y - 9], [x - 8, y - 1], [x, y - 15], [x + 8, y - 1], [x + 16, y - 9], [x + 15, y + 11]]
			Gfx.poly(c, pts, OL)
			Gfx.poly(c, [[x - 13.5, y + 9.5], [x - 14, y - 6], [x - 7.5, y + 1], [x, y - 12], [x + 7.5, y + 1], [x + 14, y - 6], [x + 13.5, y + 9.5]], Gfx.C("#ffca28"))
			Gfx.poly(c, [[x - 13.5, y + 9.5], [x - 14, y - 6], [x - 7.5, y + 1], [x - 5, y + 9.5]], Color(1, 1, 0.8, 0.5))
			Gfx.rect(c, x - 13.5, y + 5, 27, 4.5, Gfx.C("#e09a00"))
			Gfx.sphere(c, x, y - 15, 3.2, Gfx.C("#e53935"), Gfx.C("#ffcdd2"), 3)
			Gfx.sphere(c, x - 16, y - 9, 2.6, Gfx.C("#26c6da"), Color.WHITE, 3)
			Gfx.sphere(c, x + 16, y - 9, 2.6, Gfx.C("#26c6da"), Color.WHITE, 3)
			Gfx.circle(c, x, y + 7.2, 1.6, Gfx.C("#fff3c4"))
		2:
			# madalya
			Gfx.poly(c, [[x - 11, y - 17], [x - 3, y - 17], [x + 2, y - 4], [x - 5, y - 4]], OL)
			Gfx.poly(c, [[x + 11, y - 17], [x + 3, y - 17], [x - 2, y - 4], [x + 5, y - 4]], OL)
			Gfx.poly(c, [[x - 9.5, y - 16], [x - 4, y - 16], [x, y - 5], [x - 4.5, y - 5]], Gfx.C("#e53935"))
			Gfx.poly(c, [[x + 9.5, y - 16], [x + 4, y - 16], [x, y - 5], [x + 4.5, y - 5]], Gfx.C("#1e88e5"))
			Gfx.circle(c, x, y + 4, 13, OL)
			Gfx.sphere(c, x, y + 4, 11.5, Gfx.C("#e09a00"), Gfx.C("#fff3a0"), 6)
			Gfx.ellipse_line(c, x, y + 4, 8, 8, Gfx.C("#b87800"), 1.4)
			Gfx.poly(c, [[x, y - 2], [x + 2.2, y + 2.5], [x + 7, y + 3], [x + 3.5, y + 6], [x + 4.5, y + 11], [x, y + 8.2], [x - 4.5, y + 11], [x - 3.5, y + 6], [x - 7, y + 3], [x - 2.2, y + 2.5]], Gfx.C("#fffde7"))
		3:
			# alisveris cantasi
			Gfx.poly_line(c, [[x - 7, y - 4], [x - 7, y - 14], [x + 7, y - 14], [x + 7, y - 4]], OL, 5.0)
			Gfx.poly_line(c, [[x - 7, y - 4], [x - 7, y - 14], [x + 7, y - 14], [x + 7, y - 4]], Gfx.C("#ffe0b2"), 2.4)
			Gfx.poly(c, [[x - 14, y - 6], [x + 14, y - 6], [x + 16, y + 14], [x - 16, y + 14]], OL)
			Gfx.poly(c, [[x - 12.5, y - 4.5], [x + 12.5, y - 4.5], [x + 14, y + 12.5], [x - 14, y + 12.5]], Gfx.C("#ff9800"))
			Gfx.poly(c, [[x - 12.5, y - 4.5], [x - 4, y - 4.5], [x - 5, y + 12.5], [x - 14, y + 12.5]], Color(1, 0.9, 0.6, 0.45))
			Gfx.poly(c, [[x + 6, y - 4.5], [x + 12.5, y - 4.5], [x + 14, y + 12.5], [x + 5, y + 12.5]], Color(0.5, 0.2, 0, 0.3))
			Gfx.sphere(c, x, y + 3, 5.5, Gfx.C("#fbc02d"), Gfx.C("#fff9c4"), 4)
			Gfx.text(c, "$", x, y + 3, 8, Gfx.C("#a66a00"))
		4:
			# hedef
			Gfx.circle(c, x, y, 16, OL)
			Gfx.circle(c, x, y, 14.5, Gfx.C("#eceff1"))
			Gfx.circle(c, x, y, 11, Gfx.C("#e53935"))
			Gfx.circle(c, x, y, 7.5, Gfx.C("#eceff1"))
			Gfx.circle(c, x, y, 4.5, Gfx.C("#e53935"))
			Gfx.circle(c, x, y, 1.8, Gfx.C("#fff3c4"))
			Gfx.line(c, x + 1, y - 1, x + 15, y - 15, OL, 4.0)
			Gfx.line(c, x + 1, y - 1, x + 15, y - 15, Gfx.C("#ffca28"), 2.0)
			Gfx.poly(c, [[x + 13, y - 17], [x + 18, y - 18], [x + 17, y - 13], [x + 14, y - 14]], Gfx.C("#26c6da"))
		_:
			# disli
			var teeth := PackedVector2Array()
			for k in 16:
				var a := k * TAU / 16.0
				var r := 15.5 if (k % 2 == 0) else 11.5
				var a2 := a + TAU / 32.0
				teeth.append(Vector2(x + cos(a - 0.12) * r, y + sin(a - 0.12) * r))
				teeth.append(Vector2(x + cos(a2 + 0.12) * r, y + sin(a2 + 0.12) * r))
			Gfx.circle(c, x, y, 17, OL)
			var gp: Array = []
			for p in teeth:
				gp.append([p.x, p.y])
			Gfx.poly(c, gp, Gfx.C("#9aa5b1"))
			Gfx.sphere(c, x, y, 11.5, Gfx.C("#78849a"), Gfx.C("#e3e8ef"), 6)
			Gfx.circle(c, x, y, 5.5, OL)
			Gfx.circle(c, x, y, 4.2, Gfx.C("#2a1a40"))

# ---------------------------------------------------------------- meyve secimi
func _select(c: CanvasItem) -> void:
	var pr := P()
	title(c, T("Karakterini seç", "Choose your fruit"))
	pills(c)
	if pr.ts.tr == 0:
		var pa := 0.8 + 0.2 * sin(m.t * 4.0)
		Gfx.text(c, T("Meyveni seç, sonra OYNA'ya dokun!", "Pick your fruit, then tap PLAY!"), CX, 632, 18, Color(1, 0.84, 0.31, pa))
	for i in 8:
		var x := 12.0 + (i % 4) * 114.0
		var y := 130.0 + (i / 4) * 200.0
		var own: bool = int(pr.have[i]) == 1
		panel(c, x, y, 108, 186, Color(0.2, 0.1, 0.3, 0.85) if i == view else Color(0.078, 0.031, 0.125, 0.6))
		if i == view:
			Gfx.rrect_line(c, x, y, 108, 186, 16, Gfx.C("#ffd54f"), 3.0)
		Gfx.galpha = 1.0 if own else 0.55
		Chars.fruit(c, i, x + 54, y + 112, 52.0, m.run if i == view else 0.0)
		Gfx.galpha = 1.0
		Gfx.text(c, Chars.FR_TR[i] if m.lang == "tr" else Chars.FR_EN[i], x + 54, y + 128, 14, Color.WHITE)
		if own:
			Gfx.text(c, T("Takılı", "Owned") if i == pr.sel else "", x + 54, y + 156, 13, Gfx.C("#66bb6a"))
		else:
			if Data.CUR[i] == 1:
				gem(c, x + 34, y + 160, 9)
				Gfx.text(c, str(Data.COST[i]), x + 48, y + 160, 16, Gfx.C("#4dd0e1"), "left")
			else:
				Gfx.circle(c, x + 34, y + 160, 8, Gfx.C("#ffc107"))
				Gfx.text(c, str(Data.COST[i]), x + 48, y + 160, 16, Gfx.C("#ffc107"), "left")
			Gfx.lock(c, x + 54, y + 24, 1.3)
		area("fr_" + str(i), x, y, 108, 186)
	var own_v: bool = int(pr.have[view]) == 1
	if own_v:
		btn(c, "go", 120, 540, 240, 70, T("OYNA", "PLAY"), Gfx.C("#43a047"), 32)
	else:
		var gem_cur: bool = Data.CUR[view] == 1
		btn(c, "buy", 100, 540, 280, 70, T("SATIN AL ", "BUY ") + str(Data.COST[view]) + (T(" elmas", " gems") if gem_cur else T(" altın", " coins")), Gfx.C("#fb8c00"), 24)
	back(c)

func _select_on(id: String) -> void:
	var pr := P()
	if id.begins_with("fr_"):
		view = int(id.substr(3))
		if int(pr.have[view]) == 1:
			pr.sel = view
	elif id == "go":
		pr.sel = view
		pr.save()
		m.start_run()
	elif id == "buy":
		var cost: int = Data.COST[view]
		if Data.CUR[view] == 1:
			if pr.gems >= cost:
				pr.gems -= cost
			else:
				note(T("Yeterli elmas yok", "Not enough gems")); return
		else:
			if pr.bank >= cost:
				pr.bank -= cost
			else:
				note(T("Yeterli altın yok", "Not enough coins")); return
		pr.have[view] = 1
		pr.sel = view
		m.snd(700, 0.3, "tri", 0.1, 500)
		pr.badge_check()
		pr.goal_check()
		pr.save()

# ---------------------------------------------------------------- market
func _shop(c: CanvasItem) -> void:
	var pr := P()
	title(c, T("MARKET", "SHOP"))
	pills(c)
	for i in 4:
		var s: Array = Data.SHOP[i]
		var y := 100.0 + i * 130.0
		panel(c, 20, y, 440, 118)
		Gfx.circle(c, 70, y + 52, 32, Gfx.C(s[5]))
		Gfx.text(c, s[6], 70, y + 52, 30, Color.WHITE)
		Gfx.text(c, s[1] if m.lang == "en" else s[0], 120, y + 26, 22, Color.WHITE, "left")
		Gfx.text(c, s[3] if m.lang == "en" else s[2], 120, y + 52, 13, Gfx.C("#cfd8dc"), "left")
		var prices: Array = s[4]
		var lv := 0
		var sub := ""
		if i == 0:
			sub = T("Elinde: ", "Owned: ") + str(pr.IV[0])
		elif i == 1:
			sub = T("Elinde: ", "Owned: ") + str(pr.IV[1])
		else:
			lv = int(pr.UP[i - 2])
			sub = T("Seviye ", "Level ") + str(lv) + "/" + str(prices.size())
		Gfx.text(c, sub, 120, y + 80, 15, Gfx.C("#ffd54f"), "left")
		var maxed := i >= 2 and lv >= prices.size()
		if maxed:
			Gfx.button(c, 330, y + 62, 120, 44, "MAX", Gfx.C("#546e7a"), 20)
		else:
			var cost: int = prices[0] if i < 2 else prices[lv]
			btn(c, "shop_" + str(i), 330, y + 62, 120, 44, str(cost), Gfx.C("#43a047"), 22)
			Gfx.circle(c, 340, y + 84, 7, Gfx.C("#ffc107"))
	btn(c, "to_prem", 90, 626, 300, 52, T("♛ ELMAS & PREMİUM", "♛ GEMS & PREMIUM"), Gfx.C("#f9a825"), 20)
	back(c)

func _shop_on(id: String) -> void:
	if id == "to_prem":
		m.st = "prem"
		return
	if not id.begins_with("shop_"):
		return
	var pr := P()
	var i := int(id.substr(5))
	var s: Array = Data.SHOP[i]
	var prices: Array = s[4]
	var cost: int = prices[0] if i < 2 else prices[int(pr.UP[i - 2])]
	if pr.bank < cost:
		note(T("Yeterli altın yok", "Not enough coins"))
		return
	pr.bank -= cost
	if i < 2:
		pr.IV[i] += 1
	else:
		pr.UP[i - 2] += 1
	m.snd(700, 0.3, "tri", 0.1, 500)
	pr.save()

# ---------------------------------------------------------------- hedefler
func _goals(c: CanvasItem) -> void:
	var pr := P()
	title(c, T("HEDEFLER", "GOALS"))
	pills(c)
	var per := 6
	var n: int = Data.GOALS.size()
	var pages := int(ceil(n / float(per)))
	for k in per:
		var i := gpg * per + k
		if i >= n:
			break
		var q: Array = Data.GOALS[i]
		var y := 100.0 + k * 92.0
		var done: bool = pr.gd.has(q[0])
		panel(c, 20, y, 440, 82, Color(0.1, 0.3, 0.15, 0.7) if done else Color(0.078, 0.031, 0.125, 0.72))
		Gfx.text(c, ("✔ " if done else "") + q[2 if m.lang == "en" else 1], 34, y + 22, 16, Color.WHITE, "left")
		var cur := mini(pr.stat(q[4], m.d if m.st == "play" else 0.0), q[3])
		bar(c, 34, y + 40, 280, 12, float(cur) / float(q[3]), Gfx.C("#66bb6a") if done else Gfx.C("#ffb300"))
		Gfx.text(c, str(cur) + "/" + str(q[3]), 322, y + 46, 13, Color.WHITE, "left")
		var rw := ""
		if q[5] > 0:
			rw = "+" + str(q[5]) + T(" altın", " coins")
		if q[6] > 0:
			rw += ("  " if rw != "" else "") + "+" + str(q[6]) + T(" elmas", " gems")
		Gfx.text(c, rw, 34, y + 66, 14, Gfx.C("#ffd54f"), "left")
	if gpg > 0:
		btn(c, "gprev", 30, 660, 90, 48, "◀", Gfx.C("#546e7a"), 26)
	if gpg < pages - 1:
		btn(c, "gnext", 360, 660, 90, 48, "▶", Gfx.C("#546e7a"), 26)
	Gfx.text(c, str(gpg + 1) + "/" + str(pages), CX, 684, 18, Color.WHITE)
	back(c)

# ---------------------------------------------------------------- rozetler
func _badges(c: CanvasItem) -> void:
	var pr := P()
	title(c, T("ROZETLER", "BADGES"))
	pills(c)
	var per := 12
	var n: int = Data.BADGES.size()
	var pages := int(ceil(n / float(per)))
	Gfx.text(c, str(pr.bg.size()) + "/" + str(n), CX, 100, 18, Color.WHITE)
	for k in per:
		var i := bpg * per + k
		if i >= n:
			break
		var b: Array = Data.BADGES[i]
		var x := 24.0 + (k % 3) * 144.0
		var y := 120.0 + (k / 3) * 116.0
		var own: bool = pr.bg.has(b[0])
		panel(c, x, y, 132, 106, Color(0.2, 0.1, 0.3, 0.85) if i == bsel else Color(0.078, 0.031, 0.125, 0.6))
		var tc := Gfx.C(Data.TIERC[b[7]])
		Gfx.galpha = 1.0 if own else 0.35
		Gfx.circle(c, x + 66, y + 38, 26, tc)
		Gfx.circle(c, x + 66, y + 38, 20, tc.darkened(0.25))
		Gfx.text(c, b[8], x + 66, y + 38, 18 if b[8].length() < 3 else 13, Color.WHITE, "center", false)
		Gfx.galpha = 1.0
		Gfx.text(c, b[2 if m.lang == "en" else 1], x + 66, y + 82, 12, Color.WHITE if own else Gfx.C("#90a4ae"))
		area("bd_" + str(i), x, y, 132, 106)
	var sb: Array = Data.BADGES[bsel]
	var own_s: bool = pr.bg.has(sb[0])
	panel(c, 24, 576, 432, 78)
	Gfx.text(c, sb[2 if m.lang == "en" else 1] + (" ✔" if own_s else ""), CX, 598, 18, Gfx.C("#ffd54f"))
	Gfx.text(c, sb[4 if m.lang == "en" else 3], CX, 624, 14, Color.WHITE)
	if not own_s:
		Gfx.text(c, str(mini(pr.stat(sb[6]), sb[5])) + "/" + str(sb[5]), CX, 644, 13, Gfx.C("#cfd8dc"))
	btn(c, "bprev", 24, 664, 80, 44, "◀", Gfx.C("#546e7a"), 24)
	btn(c, "bnext", 376, 664, 80, 44, "▶", Gfx.C("#546e7a"), 24)
	Gfx.text(c, str(bpg + 1) + "/" + str(pages), CX, 686, 16, Color.WHITE)
	back(c)

func _badges_on(id: String) -> void:
	var pages := int(ceil(Data.BADGES.size() / 12.0))
	if id == "bprev":
		bpg = (bpg + pages - 1) % pages
		bsel = bpg * 12
	elif id == "bnext":
		bpg = (bpg + 1) % pages
		bsel = bpg * 12
	elif id.begins_with("bd_"):
		bsel = int(id.substr(3))

# ---------------------------------------------------------------- profil
func _profile(c: CanvasItem) -> void:
	var pr := P()
	title(c, T("PROFİL", "PROFILE"))
	pills(c)
	var l := pr.lv_of(pr.xp)
	panel(c, 24, 100, 432, 170)
	Chars.fruit(c, pr.sel, 110, 230, 58.0, m.run)
	Gfx.text(c, pr.pname, 300, 130, 26, Color.WHITE)
	Gfx.text(c, T("Sv ", "Lv ") + str(l + 1) + " · " + pr.lv_name(l), 300, 164, 18, Gfx.C("#ffd54f"))
	var k := 1.0
	var nxt := T("MAKS", "MAX")
	if l < 9:
		k = float(pr.xp - Data.LX[l]) / float(Data.LX[l + 1] - Data.LX[l])
		nxt = T("Sonraki: ", "Next: ") + pr.lv_name(l + 1)
	bar(c, 190, 190, 250, 14, k, Gfx.C("#66bb6a"))
	Gfx.text(c, str(pr.xp) + " XP", 315, 218, 14, Color.WHITE)
	Gfx.text(c, nxt, 315, 240, 14, Gfx.C("#cfd8dc"))
	var rows := [[T("Koşu", "Runs"), pr.ts.tr], [T("En iyi skor", "Best score"), pr.best], [T("En uzun mesafe", "Best distance"), pr.ts.bd], [T("Toplam altın", "Total coins"), pr.ts.tc], [T("Zıplama", "Jumps"), pr.ts.tj], [T("Güç artırıcı", "Power-ups"), pr.ts.tp], [T("Görev", "Missions"), pr.ts.tm], [T("Rozet", "Badges"), pr.bg.size()]]
	for i in rows.size():
		var x := 24.0 + (i % 2) * 222.0
		var y := 290.0 + (i / 2) * 72.0
		panel(c, x, y, 210, 62)
		Gfx.text(c, rows[i][0], x + 105, y + 20, 13, Gfx.C("#cfd8dc"))
		Gfx.text(c, str(rows[i][1]), x + 105, y + 44, 22, Gfx.C("#ffd54f"))
	btn(c, "nav_badges", 24, 600, 200, 52, T("ROZETLER", "BADGES"), Gfx.C("#00897b"), 20)
	back(c)

# ---------------------------------------------------------------- skor tablosu (yerel)
func _lb(c: CanvasItem) -> void:
	var pr := P()
	var S: Svc = m.S
	title(c, T("SKOR TABLOSU", "LEADERBOARD"))
	pills(c)
	var tabs := [[T("CİHAZ", "DEVICE"), 0], [T("DÜNYA", "WORLD"), 1], [T("HAFTALIK", "WEEKLY"), 2]]
	for t in tabs:
		var x: float = 24.0 + t[1] * 148.0
		Gfx.rrect(c, x, 90, 136, 36, 14, Gfx.C("#7e57c2") if S.lb_tab == t[1] else Color(0.078, 0.031, 0.125, 0.7))
		Gfx.text(c, t[0], x + 68, 108, 15, Color.WHITE)
		area("lbt_" + str(t[1]), x, 90, 136, 36)
	var off: bool = S.lb_tab > 0 and not S.lb_loading and (S.lb_err != "" or not S.lb_on())
	var rows: Array = []
	if S.lb_tab == 0 or off:
		for e in pr.top:
			rows.append({"n": e.n, "s": int(e.s), "me": e.n == pr.pname})
	else:
		rows = S.lb_data
	if off:
		Gfx.text(c, T("Çevrimdışı – bu cihazın skorları", "Offline – showing this device"), CX, 144, 14, Gfx.C("#ffab91"))
	if S.lb_tab > 0 and S.lb_loading:
		Gfx.text(c, T("Yükleniyor...", "Loading..."), CX, 300, 24, Gfx.C("#dddddd"))
	elif rows.is_empty():
		Gfx.text(c, T("Henüz skor yok. Oyna!", "No scores yet. Play!"), CX, 300, 20, Gfx.C("#dddddd"))
	else:
		for i in mini(10, rows.size()):
			var y := 154.0 + i * 43.0
			var me: bool = rows[i].me
			Gfx.rrect(c, 24, y, 432, 37, 10, Color(1, 0.84, 0.31, 0.28) if me else Color(1, 1, 1, 0.12))
			Gfx.text(c, str(i + 1), 50, y + 19, 20, Gfx.C("#ffd54f") if i < 3 else Color.WHITE)
			Gfx.text(c, str(rows[i].n), 84, y + 19, 19, Color.WHITE, "left")
			Gfx.text(c, str(rows[i].s), 438, y + 19, 20, Gfx.C("#ffd54f"), "right")
	if not S.is_gpx():
		Gfx.text(c, T("Adın: ", "Your name: ") + pr.pname, CX, 612, 18, Color.WHITE)
		btn(c, "rename", 130, 626, 220, 42, T("ADI DEĞİŞTİR", "CHANGE NAME"), Gfx.C("#5e35b1"), 18)
	back(c)

func start_rename() -> void:
	editing = true
	if name_edit == null:
		name_edit = LineEdit.new()
		name_edit.max_length = 12
		name_edit.position = Vector2(90, 330)
		name_edit.size = Vector2(300, 54)
		name_edit.add_theme_font_size_override("font_size", 24)
		name_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_edit.text_submitted.connect(func(_t): _finish_rename(true))
		m.add_child(name_edit)
	name_edit.text = P().pname
	name_edit.visible = true
	name_edit.grab_focus()
	DisplayServer.virtual_keyboard_show(name_edit.text)

func _finish_rename(ok: bool) -> void:
	if ok and name_edit != null:
		var n: String = m.S.clean_name(name_edit.text.replace("<", "").replace(">", "").strip_edges().substr(0, 12))
		if n != "":
			P().pname = n
			P().save()
			m.S.lb_sync(true)
			m.S.lb_get()
	editing = false
	if name_edit != null:
		name_edit.visible = false
		name_edit.release_focus()
	DisplayServer.virtual_keyboard_hide()

func edit_overlay(c: CanvasItem) -> void:
	Gfx.rect(c, 0, 0, Gfx.W, Gfx.H, Color(0, 0, 0, 0.7))
	Gfx.text(c, T("Oyuncu adın (en fazla 12)", "Your name (max 12)"), CX, 290, 22, Color.WHITE)
	btn(c, "ren_ok", 90, 410, 140, 52, "OK", Gfx.C("#43a047"), 22)
	btn(c, "ren_no", 250, 410, 140, 52, T("İPTAL", "CANCEL"), Gfx.C("#7e57c2"), 20)

# ---------------------------------------------------------------- hub: gunluk, cark, yoldas, gorev
func _hub(c: CanvasItem) -> void:
	if not side_open(hubT):
		hubT = 0
	pills(c)
	var names := [["GÜNLÜK", "DAILY"], ["ÇARK", "WHEEL"], ["YOLDAŞ", "PETS"], ["GÖREV", "TASKS"], ["YILBAŞI", "NEW YEAR"]]
	var nt := 5 if P().ev_on() else 4
	var tw := 108.0 if nt == 4 else 88.0
	var gap := 114.0 if nt == 4 else 92.0
	for i in nt:
		var x := (14.0 if nt == 4 else 10.0) + i * gap
		Gfx.rrect(c, x, 58, tw, 38, 14, Gfx.C("#7e57c2") if i == hubT else Color(0.078, 0.031, 0.125, 0.7))
		if side_open(i):
			Gfx.text(c, names[i][1 if m.lang == "en" else 0], x + tw / 2, 77, 16 if nt == 4 else 13, Color.WHITE)
		else:
			Gfx.galpha = 0.4
			Gfx.text(c, names[i][1 if m.lang == "en" else 0], x + tw / 2 + 8, 77, 16 if nt == 4 else 13, Color.WHITE)
			Gfx.galpha = 1.0
			Gfx.lock(c, x + 16, 77, 0.9)
		area("hub_" + str(i), x, 58, tw, 38)
	match hubT:
		0: _hub_daily(c)
		1: _hub_wheel(c)
		2: _hub_pets(c)
		4: _hub_event(c)
		_: _hub_tasks(c)
	back(c)

func _hub_daily(c: CanvasItem) -> void:
	var pr := P()
	Gfx.text(c, T("GÜNLÜK ÖDÜL", "DAILY REWARD"), CX, 130, 30, Gfx.C("#ffd54f"))
	Gfx.text(c, T("Her gün gir, seri bozulmasın. 7. günde elmas + yoldaş!", "Log in daily to keep your streak. Day 7 gives a gem + a companion!"), CX, 164, 13, Color.WHITE)
	var k := pr.day_key()
	var done: int = ((pr.streak - 1) % 7) + 1 if pr.dl == k else (pr.streak % 7 if pr.dl == k - 1 else 0)
	if pr.streak == 0:
		done = 0
	var today := -1 if pr.dl == k else done
	for i in 7:
		var x := 22.0 + (i % 4) * 112.0
		var y := 200.0 + (i / 4) * 130.0
		var w := 104.0 if i < 6 else 212.0
		var ok := i < done
		panel(c, x, y, w, 118, Color(0.1, 0.35, 0.15, 0.8) if ok else (Color(0.4, 0.25, 0.0, 0.8) if i == today else Color(0.078, 0.031, 0.125, 0.7)))
		Gfx.text(c, T("GÜN ", "DAY ") + str(i + 1), x + w / 2, y + 22, 15, Color.WHITE)
		Gfx.circle(c, x + w / 2 - 20, y + 62, 13, Gfx.C("#ffc107"))
		Gfx.text(c, str(20 + 10 * i), x + w / 2 + 6, y + 62, 18, Gfx.C("#ffc107"), "left")
		if i == 6:
			gem(c, x + w / 2 - 24, y + 94, 10)
			Gfx.text(c, "+ " + T("yoldaş", "pet"), x + w / 2 - 6, y + 94, 14, Color.WHITE, "left")
		if ok and i < 6:
			Gfx.text(c, "✔", x + w / 2, y + 94, 20, Gfx.C("#66bb6a"))
	if pr.daily_reward() > 0:
		btn(c, "claim", 100, 520, 280, 70, T("AL: +", "CLAIM +") + str(pr.daily_reward()), Gfx.C("#43a047"), 28)
	else:
		Gfx.text(c, T("Bugünkü ödül alındı. Yarın tekrar gel!", "Today's reward claimed. Come back tomorrow!"), CX, 550, 16, Gfx.C("#cfd8dc"))
	Gfx.text(c, T("Seri: ", "Streak: ") + str(pr.streak), CX, 620, 18, Gfx.C("#ffd54f"))

func _hub_wheel(c: CanvasItem) -> void:
	var pr := P()
	Gfx.text(c, T("ŞANS ÇARKI", "LUCKY WHEEL"), CX, 130, 30, Gfx.C("#ffd54f"))
	var cx := CX
	var cy := 340.0
	var R := 150.0
	var cl := ["#ffb300", "#26c6da", "#ef6c00", "#8e24aa", "#43a047", "#e53935", "#3949ab", "#00897b"]
	var labels := ["30", "1♦", "50", "K", "80", "M", "150", "★"]
	for i in 8:
		var a0 := wa + i * PI / 4.0 - PI / 8.0 - PI / 2.0
		var pts := [[cx, cy]]
		for j in 9:
			var a := a0 + (PI / 4.0) * j / 8.0
			pts.append([cx + cos(a) * R, cy + sin(a) * R])
		Gfx.poly(c, pts, Gfx.C(cl[i]))
		Gfx.poly_line(c, pts, Color(1, 1, 1, 0.5), 2.0, true)
		var am := a0 + PI / 8.0
		Gfx.text(c, labels[i], cx + cos(am) * R * 0.68, cy + sin(am) * R * 0.68, 24, Color.WHITE)
	Gfx.circle(c, cx, cy, 22, Gfx.C("#ffd54f"))
	Gfx.poly(c, [[cx - 14, cy - R - 10], [cx + 14, cy - R - 10], [cx, cy - R + 20]], Color.WHITE)
	if pr.wheel_free() and not w_spin:
		btn(c, "spin", 100, 540, 280, 66, T("ÇEVİR (BEDAVA)", "SPIN (FREE)"), Gfx.C("#43a047"), 26)
	elif not w_spin and pr.wh_left() > 0:
		btn(c, "spin_ad", 100, 540, 280, 66, T("▶ REKLAMLA ÇEVİR (", "▶ AD SPIN (") + str(pr.wh_left()) + ")", Gfx.C("#8e24aa"), 22)
	elif not w_spin:
		Gfx.text(c, T("Bugünkü çevirme hakkın bitti. Yarın tekrar gel!", "No spins left today. Come back tomorrow!"), CX, 570, 16, Gfx.C("#cfd8dc"))
	if w_txt != "" and not w_spin:
		Gfx.text(c, w_txt, CX, 630, 24, Gfx.C("#ffd54f"))

func _hub_pets(c: CanvasItem) -> void:
	var pr := P()
	Gfx.text(c, T("YOLDAŞLAR", "COMPANIONS"), CX, 130, 30, Gfx.C("#ffd54f"))
	for i in 3:
		var y := 170.0 + i * 150.0
		var own: bool = int(pr.pet_o[i]) == 1
		panel(c, 24, y, 432, 136, Color(0.2, 0.1, 0.3, 0.85) if i == pr.pet_s else Color(0.078, 0.031, 0.125, 0.7))
		Gfx.galpha = 1.0 if own else 0.4
		_pet(c, i, 90, y + 66, 34.0)
		Gfx.galpha = 1.0
		Gfx.text(c, Data.PETN[i][1 if m.lang == "en" else 0], 150, y + 30, 22, Color.WHITE, "left")
		Gfx.text(c, Data.PETD[i][1 if m.lang == "en" else 0], 150, y + 58, 14, Gfx.C("#cfd8dc"), "left")
		if own:
			if i == pr.pet_s:
				Gfx.text(c, T("Yanında", "Equipped"), 150, y + 96, 16, Gfx.C("#66bb6a"), "left")
			else:
				btn(c, "pet_" + str(i), 150, y + 80, 140, 42, T("KUŞAN", "EQUIP"), Gfx.C("#7e57c2"), 18)
		else:
			Gfx.text(c, T("Nasıl alınır: ", "Get it: ") + Data.PETH[i][1 if m.lang == "en" else 0], 150, y + 96, 14, Gfx.C("#ffd54f"), "left")

func _pet(c: CanvasItem, i: int, x: float, y: float, r: float) -> void:
	Gfx.ellipse(c, x, y + r * 0.95, r * 0.9, r * 0.2, Color(0, 0, 0, 0.2))
	var eye := func(ex: float, ey: float) -> void:
		Gfx.circle(c, ex, ey, r * 0.2, Color.WHITE)
		Gfx.circle(c, ex + r * 0.04, ey + r * 0.02, r * 0.1, Gfx.C("#212121"))
	if i == 0:
		Gfx.ellipse(c, x, y, r * 1.25, r * 0.8, Gfx.C("#d8a35d"))
		for dx in [-0.55, 0.0, 0.55]:
			Gfx.line(c, x + dx * r - r * 0.18, y - r * 0.62, x + dx * r + r * 0.1, y - r * 0.15, Gfx.C("#b57a35"), maxf(1.2, r * 0.1))
		eye.call(x - r * 0.35, y + r * 0.05)
		eye.call(x + r * 0.35, y + r * 0.05)
		c.draw_arc(Vector2(x, y + r * 0.2), r * 0.22, 0.15, PI - 0.15, 12, Gfx.C("#5d4037"), maxf(1.2, r * 0.08), true)
	elif i == 1:
		Gfx.ellipse(c, x, y, r * 0.8, r, Gfx.C("#fffde7"))
		Gfx.ellipse_line(c, x, y, r * 0.8, r, Gfx.C("#e0d6a8"), maxf(1.2, r * 0.08))
		eye.call(x - r * 0.3, y - r * 0.1)
		eye.call(x + r * 0.3, y - r * 0.1)
		c.draw_arc(Vector2(x, y + r * 0.2), r * 0.22, 0.15, PI - 0.15, 12, Gfx.C("#5d4037"), maxf(1.2, r * 0.08), true)
	else:
		Gfx.poly(c, [[x - r * 1.1, y + r * 0.7], [x + r * 1.1, y + r * 0.7], [x + r * 1.1, y - r * 0.2], [x, y - r * 0.8]], Gfx.C("#ffca28"))
		Gfx.circle(c, x - r * 0.6, y + r * 0.3, r * 0.14, Gfx.C("#f9a825"))
		Gfx.circle(c, x + r * 0.7, y + r * 0.1, r * 0.12, Gfx.C("#f9a825"))
		eye.call(x - r * 0.25, y + r * 0.1)
		eye.call(x + r * 0.25, y + r * 0.1)

func _hub_tasks(c: CanvasItem) -> void:
	var pr := P()
	pr.wk_sync()
	Gfx.text(c, T("HAFTALIK GÖREVLER", "WEEKLY TASKS"), CX, 126, 26, Gfx.C("#ffd54f"))
	var tl := pr.wk_tasks()
	for i in 3:
		var t: Array = Data.WTK[tl[i]]
		var y := 150.0 + i * 82.0
		var done := int(pr.wk.d[i]) == 1
		panel(c, 24, y, 432, 72, Color(0.1, 0.3, 0.15, 0.7) if done else Color(0.078, 0.031, 0.125, 0.72))
		Gfx.text(c, ("✔ " if done else "") + t[3 if m.lang == "en" else 2], 38, y + 20, 16, Color.WHITE, "left")
		var cur := mini(int(pr.wk.p[t[0]]), t[1])
		bar(c, 38, y + 38, 260, 12, float(cur) / float(t[1]), Gfx.C("#66bb6a") if done else Gfx.C("#ffb300"))
		Gfx.text(c, str(cur) + "/" + str(t[1]), 306, y + 44, 13, Color.WHITE, "left")
		Gfx.text(c, "+" + str(t[5]) + (T(" altın", " coins") if t[4] == "c" else T(" elmas", " gems")), 38, y + 62, 13, Gfx.C("#ffd54f"), "left")
	Gfx.text(c, T("Üçünü de bitir: 2 elmas + Peynir yoldaşı!", "Finish all three: 2 gems + the Cheese companion!"), CX, 408, 13, Gfx.C("#cfd8dc"))
	Gfx.text(c, T("KOŞU GÖREVLERİ", "RUN MISSIONS"), CX, 448, 24, Gfx.C("#ffd54f"))
	for i in 3:
		var mm: Dictionary = pr.ms[i]
		var y := 476.0 + i * 64.0
		panel(c, 24, y, 432, 56)
		Gfx.text(c, pr.mission_text(mm), 38, y + 20, 15, Color.WHITE, "left")
		Gfx.text(c, "+" + str(int(mm.r)) + T(" altın", " coins"), 38, y + 42, 13, Gfx.C("#ffd54f"), "left")

func _spin() -> void:
	var pr := P()
	w_idx = pr.wheel_pick()
	w_from = fposmod(wa, TAU)
	var tgt := fposmod(-w_idx * PI / 4.0 + (randf() - 0.5) * 0.5, TAU)
	w_delta = fposmod(tgt - w_from, TAU) + TAU * 5.0
	w_t = 0.0
	w_spin = true
	w_txt = pr.wheel_apply(w_idx)

func _hub_on(id: String) -> void:
	var pr := P()
	if id.begins_with("hub_"):
		var ht := int(id.substr(4))
		if not side_open(ht):
			lock_msg(SIDEK[ht])
			return
		hubT = ht
	elif id == "claim":
		pr.claim_daily()
		m.snd(700, 0.3, "tri", 0.1, 500)
	elif id == "spin":
		if pr.wheel_free() and not w_spin:
			pr.wheel_day = pr.day_key()
			pr.whx = 0
			_spin()
	elif id == "spin_ad":
		if not pr.wheel_free() and pr.wh_left() > 0 and not w_spin:
			m.S.reward(func():
				pr.whx += 1
				_spin())
	elif id.begins_with("evb_"):
		var rs := pr.ev_buy(int(id.substr(4)))
		if rs == "ok":
			m.snd(700, 0.3, "tri", 0.1, 500)
		elif rs != "":
			note(rs)
	elif id.begins_with("pet_"):
		pr.pet_s = int(id.substr(4))
		pr.save()

# ---------------------------------------------------------------- ayarlar
func _settings(c: CanvasItem) -> void:
	var pr := P()
	title(c, T("AYARLAR", "SETTINGS"))
	pills(c)
	var rows := [
		[T("Dil", "Language"), "Türkçe" if m.lang == "tr" else "English", "lang"],
		[T("Efekt sesi", "Effects volume"), [T("Kapalı", "Off"), "50%", "100%"][0 if pr.vol_sfx <= 0.0 else (1 if pr.vol_sfx < 1.0 else 2)], "sfx"],
		[T("Müzik", "Music"), T("Açık", "On") if pr.mus else T("Kapalı", "Off"), "mus"],
		[T("Titreşim", "Vibration"), T("Açık", "On") if pr.vib else T("Kapalı", "Off"), "vib"],
		[T("Grafik", "Graphics"), [T("Düşük", "Low"), T("Yüksek", "High"), "Ultra"][pr.gq], "gq"],
	]
	for i in rows.size():
		var y := 112.0 + i * 66.0
		panel(c, 24, y, 432, 58)
		Gfx.text(c, rows[i][0], 44, y + 29, 20, Color.WHITE, "left")
		btn(c, "set_" + rows[i][2], 290, y + 7, 150, 44, rows[i][1], Gfx.C("#7e57c2"), 18)
	btn(c, "set_tut", 24, 452, 140, 46, T("ÖĞRETİCİ", "TUTORIAL"), Gfx.C("#00897b"), 15)
	btn(c, "set_notif", 170, 452, 140, 46, T("BİLDİRİM", "NOTIFY"), Gfx.C("#ef6c00"), 15)
	btn(c, "set_priv", 316, 452, 140, 46, T("GİZLİLİK", "PRIVACY"), Gfx.C("#546e7a"), 15)
	Gfx.text(c, T("Oyuncu kodu: ", "Player: ") + pr.pname, CX, 520, 16, Gfx.C("#cfd8dc"))
	Gfx.text(c, "v1.0.1", CX, 542, 14, Gfx.C("#90a4ae"))
	if confirm:
		btn(c, "reset", 90, 566, 300, 52, T("EMİN MİSİN? TEKRAR DOKUN", "SURE? TAP AGAIN"), Gfx.C("#d32f2f"), 18)
		Gfx.text(c, T("Tüm ilerleme silinir!", "All progress will be deleted!"), CX, 634, 15, Gfx.C("#ff8a80"))
	else:
		btn(c, "reset", 90, 566, 300, 52, T("VERİLERİ SIFIRLA", "RESET DATA"), Gfx.C("#8e2424"), 20)
	if Guard.safe and not confirm:
		Gfx.text(c, T("Güvenli mod: reklam ve satın alma kapalı", "Safe mode: ads and purchases are off"), CX, 640, 13, Gfx.C("#b0bec5"))
		btn(c, "set_guard", 90, 656, 300, 36, T("TEKRAR DENE (yeniden başlat)", "TRY AGAIN (restart)"), Gfx.C("#546e7a"), 14)
	back(c)

func _settings_on(id: String) -> void:
	var pr := P()
	if id == "set_lang":
		m.lang = "en" if m.lang == "tr" else "tr"
		pr.lang = m.lang
		pr.lang_pref = m.lang
		pr.save()
	elif id == "set_sfx":
		pr.vol_sfx = 0.5 if pr.vol_sfx >= 1.0 else (0.0 if pr.vol_sfx > 0.0 else 1.0)
		pr.save()
	elif id == "set_gq":
		pr.gq = (pr.gq + 1) % 3
		m.apply_quality()
		pr.save()
	elif id == "set_guard":
		Guard.reset_safe()
		note(T("Tamam, uygulamayı kapatıp tekrar aç", "OK, close and reopen the app"))
	elif id == "set_notif":
		m.S.notif_ask()
		note(T("Bildirim izni istendi (telefon ayarlarından da açabilirsin)", "Notification permission requested (also in phone settings)"))
	elif id == "set_priv":
		OS.shell_open(Cfg.PRIVACY_URL)
	elif id == "set_tut":
		m.guide.tut_start(true)
	elif id == "set_mus":
		pr.mus = not pr.mus
		m.music.set_enabled(pr.mus and not m.muted)
		pr.save()
	elif id == "set_vib":
		pr.vib = not pr.vib
		pr.save()
	elif id == "reset":
		if confirm:
			pr.reset_all()
			confirm = false
			note(T("Veriler sıfırlandı", "Data reset"))
		else:
			confirm = true

# ---------------------------------------------------------------- yilbasi ozel
func _hub_event(c: CanvasItem) -> void:
	var pr := P()
	var e := pr.ev_now()
	if e.is_empty():
		Gfx.text(c, T("Etkinlik bitti. Seneye görüşürüz!", "The event is over. See you next year!"), CX, 300, 20, Color.WHITE)
		return
	Gfx.rrect(c, 30, 104, 420, 58, 16, Color(0.55, 0.08, 0.1, 0.55))
	Gfx.rrect_line(c, 30, 104, 420, 58, 16, Gfx.C("#ffd54f"), 2.5)
	Gfx.text(c, T("YILBAŞI ÖZEL", "NEW YEAR SPECIAL"), CX, 126, 26, Gfx.C("#ffd54f"), "center", true)
	Gfx.text(c, (T("Hoş geldin ", "Welcome ") + str(e.yr) + "! " + str(e.left) + T(" gün kaldı", " day(s) left")), CX, 150, 14, Color.WHITE)
	for q in [-1, 1]:
		Gfx.sparkle(c, CX + q * 185, 133, 9.0 * (0.6 + 0.4 * sin(m.t * 4.0 + q)))
	for i in 3:
		var y := 166.0 + i * 160.0
		var it: Array = Skins.EVI[i]
		var ow := (pr.evo >> i) & 1 == 1
		var on := (pr.evw >> i) & 1 == 1
		Gfx.rrect(c, 30, y, 420, 146, 16, Color(0.26, 0.63, 0.28, 0.4) if on else Color(1, 1, 1, 0.14))
		if on:
			Gfx.rrect_line(c, 30, y, 420, 146, 16, Gfx.C("#a5d6a7"), 3.0)
		Chars.ov_ev = 1 << i
		Chars.fruit(c, pr.sel, 110, y + 112, 46.0, m.run)
		Chars.ov_ev = -1
		Gfx.text(c, it[1 if m.lang == "en" else 0], 300, y + 30, 20, Color.WHITE)
		if ow:
			btn(c, "evb_" + str(i), 220, y + 52, 160, 40, T("ÇIKAR", "REMOVE") if on else T("TAK", "WEAR"), Gfx.C("#546e7a") if on else Gfx.C("#43a047"), 18)
			Gfx.text(c, T("Sende", "Yours"), 300, y + 118, 13, Gfx.C("#a5d6a7"))
		else:
			var lab := (str(it[3]) + " ◆") if it[3] > 0 else (str(it[2]) + " ●")
			btn(c, "evb_" + str(i), 220, y + 52, 160, 40, T("AL ", "BUY ") + lab, Gfx.C("#ef6c00"), 18)
			Gfx.text(c, T("Sadece etkinlikte alınır", "Only available during the event"), 300, y + 118, 12, Color(1, 1, 1, 0.7))

# ---------------------------------------------------------------- kostumler
func _cos(c: CanvasItem) -> void:
	var pr := P()
	var k := cview
	title(c, T("KOSTÜM", "COSTUMES"))
	pills(c)
	for q in [-1, 1]:
		Gfx.circle(c, CX + q * 170, 250, 28, Color(1, 1, 1, 0.15))
		Gfx.poly(c, [[CX + q * 170 - q * 8, 236], [CX + q * 170 + q * 10, 250], [CX + q * 170 - q * 8, 264]], Color.WHITE)
	area("cl", CX - 200, 216, 60, 68)
	area("cr", CX + 140, 216, 60, 68)
	Gfx.ellipse(c, CX, 286, 62, 12, Color(0, 0, 0, 0.3))
	Chars.ov_cs = cprev
	Chars.fruit(c, k, CX, 282, 86.0, m.run)
	Chars.ov_cs = -1
	var own: bool = int(pr.have[k]) == 1
	Gfx.text(c, (Chars.FR_TR[k] if m.lang == "tr" else Chars.FR_EN[k]) + "", CX, 332, 26, Gfx.C("#ffd54f"))
	if not own:
		Gfx.lock(c, CX + 70.0 + (Chars.FR_TR[k].length() if m.lang == "tr" else Chars.FR_EN[k].length()) * 6.0, 332, 1.6)
	for j in range(-1, 2):
		var x0 := 14.0 + (j + 1) * 154.0
		var y0 := 350.0
		var ow := j < 0 or int(pr.sown[k * 2 + j]) == 1
		var on: bool = int(pr.seq[k]) == j + 1
		var pv := cprev == j + 1
		Gfx.rrect(c, x0, y0, 146, 150, 14, Color(0.4, 0.73, 0.42, 0.35) if on else Color(1, 1, 1, 0.12))
		Gfx.rrect_line(c, x0, y0, 146, 150, 14, Gfx.C("#ffd54f") if pv else (Gfx.C("#66bb6a") if on else Color(1, 1, 1, 0.3)), 4.0 if pv else 2.5)
		Chars.ov_cs = j + 1
		Chars.fruit(c, k, x0 + 73, y0 + 88, 34.0, m.run if pv else 0.0)
		Chars.ov_cs = -1
		var nm: String = T("Klasik", "Classic") if j < 0 else Skins.SKN[k][j][1 if m.lang == "en" else 0]
		Gfx.text(c, nm, x0 + 73, y0 + 112, 15 if j < 0 else 12, Color.WHITE)
		if on:
			Gfx.text(c, T("Takılı", "Worn"), x0 + 73, y0 + 138, 14, Gfx.C("#a5d6a7"))
		elif ow:
			Gfx.text(c, T("Sahip", "Owned"), x0 + 73, y0 + 138, 14, Gfx.C("#dddddd"))
		else:
			var gm: int = Skins.SKP[j][1]
			var ok: bool = pr.gems >= gm if gm > 0 else pr.bank >= Skins.SKP[j][0]
			gem(c, x0 + 52, y0 + 138, 8)
			Gfx.text(c, str(gm if gm > 0 else Skins.SKP[j][0]), x0 + 66, y0 + 138, 15, Gfx.C("#ffd54f") if ok else Gfx.C("#ff8a80"), "left")
		area("cslot_" + str(j + 1), x0, y0, 146, 150)
	var j2 := cprev - 1
	var ow2 := j2 < 0 or int(pr.sown[k * 2 + j2]) == 1
	var on2: bool = int(pr.seq[k]) == j2 + 1
	if on2:
		Gfx.button(c, 100, 520, 280, 60, T("TAKILI", "WORN"), Gfx.C("#546e7a"), 22)
	elif ow2:
		btn(c, "cact", 100, 520, 280, 60, T("TAK", "WEAR"), Gfx.C("#43a047"), 24)
	else:
		var gm2: int = Skins.SKP[j2][1]
		btn(c, "cact", 100, 520, 280, 60, T("SATIN AL ", "BUY ") + str(gm2 if gm2 > 0 else Skins.SKP[j2][0]) + (" ◆" if gm2 > 0 else " ●"), Gfx.C("#ef6c00"), 22)
	Gfx.text(c, T("Her meyvenin kendine özel kostümleri var", "Each fruit has its own costumes"), CX, 612, 14, Gfx.C("#dddddd"))
	back(c)

func _cos_on(id: String) -> void:
	var pr := P()
	if id == "cl":
		cview = (cview + 7) % 8
		cprev = pr.seq[cview]
	elif id == "cr":
		cview = (cview + 1) % 8
		cprev = pr.seq[cview]
	elif id.begins_with("cslot_"):
		cprev = int(id.substr(6))
	elif id == "cact":
		if cprev == 0:
			pr.seq[cview] = 0
			pr.save()
		else:
			var rs := pr.skin_buy(cview, cprev - 1)
			if rs == "ok":
				m.snd(700, 0.3, "tri", 0.1, 500)
				m.snd(1000, 0.25, "square", 0.05, 400)
			elif rs != "":
				note(rs)

func _lb_on(id: String) -> void:
	if id.begins_with("lbt_"):
		m.S.lb_tab = int(id.substr(4))
		m.S.lb_data = []
		if m.S.lb_tab > 0:
			m.S.lb_get()
	elif id == "rename":
		start_rename()

# ---------------------------------------------------------------- premium / elmas
func _prem_on(id: String) -> void:
	var pr := P()
	if id.begins_with("buy_"):
		m.S.buy(id.substr(4))
	elif id == "restore":
		m.S.restore(true)
	elif id == "freecoins":
		if pr.ad_coins_left() <= 0:
			note(T("Günlük limit doldu", "Daily limit reached"))
		else:
			m.S.reward(func(): pr.ad_coins_claim())

func _prem(c: CanvasItem) -> void:
	var pr := P()
	var S: Svc = m.S
	title(c, "PREMIUM")
	pills(c)
	Gfx.rrect(c, 20, 92, 440, 150, 16, Color(1, 0.76, 0.03, 0.3 if pr.ent_premium else 0.16))
	Gfx.rrect_line(c, 20, 92, 440, 150, 16, Gfx.C("#ffd54f"), 3.0)
	Gfx.text(c, "♛ " + T("PREMİUM ŞEF PAKETİ", "PREMIUM CHEF PACK"), 34, 118, 20, Gfx.C("#ffd54f"), "left")
	var lines := [T("• Reklamsız oyun", "• No ads"), T("• Her koşuda +%25 altın", "• +25% coins every run"), T("• Her koşuda 1 ücretsiz devam", "• 1 free revive per run"), T("• Günde +1 elmas, altın çerçeve", "• +1 gem every day, golden frame"), T("• Hoşgeldin hediyesi: 500 altın + 20 elmas", "• Start gift: 500 coins + 20 gems")]
	for i in 5:
		Gfx.text(c, lines[i], 34, 146 + i * 19, 13, Color.WHITE, "left")
	if pr.ent_premium:
		Gfx.button(c, 330, 190, 120, 44, T("SAHİPSİN", "OWNED"), Gfx.C("#546e7a"), 16)
	else:
		btn(c, "buy_premium", 330, 190, 120, 44, S.price("premium"), Gfx.C("#43a047"), 20)
	panel(c, 20, 254, 440, 64, Color(1, 1, 1, 0.12))
	Gfx.text(c, T("REKLAMLARI KALDIR", "REMOVE ADS"), 34, 278, 18, Color.WHITE, "left")
	Gfx.text(c, T("Zorunlu reklam yok, ömür boyu", "No interstitial ads, forever"), 34, 302, 13, Gfx.C("#dddddd"), "left")
	if pr.ent_noads:
		Gfx.button(c, 330, 264, 120, 44, T("SAHİPSİN", "OWNED"), Gfx.C("#546e7a"), 16)
	else:
		btn(c, "buy_noads", 330, 264, 120, 44, S.price("noads"), Gfx.C("#00897b"), 20)
	var packs := [["g50", 50], ["g150", 150], ["g400", 400]]
	for i in 3:
		var x := 20.0 + i * 150.0
		panel(c, x, 330, 140, 100, Color(1, 1, 1, 0.12))
		gem(c, x + 34, 362, 14)
		Gfx.text(c, "x" + str(packs[i][1]), x + 54, 362, 24, Color.WHITE, "left")
		btn(c, "buy_" + packs[i][0], x + 12, 386, 116, 34, S.price(packs[i][0]), Gfx.C("#00897b"), 14)
	panel(c, 20, 442, 440, 64, Color(1, 1, 1, 0.12))
	Gfx.text(c, T("ÜCRETSİZ ALTIN", "FREE COINS"), 34, 466, 18, Color.WHITE, "left")
	Gfx.text(c, T("Reklam izle: +", "Watch an ad: +") + str(Cfg.AD_COINS) + " (" + str(pr.ad_coins_left()) + T(" hak", " left today") + ")", 34, 490, 13, Gfx.C("#dddddd"), "left")
	btn(c, "freecoins", 330, 452, 120, 44, "▶ +" + str(Cfg.AD_COINS), Gfx.C("#8e24aa") if S.ads_on() else Gfx.C("#616161"), 20)
	btn(c, "restore", 20, 518, 440, 46, T("SATIN ALIMLARI GERİ YÜKLE", "RESTORE PURCHASES"), Gfx.C("#ef6c00"), 17)
	Gfx.text(c, T("Ödemeler Google Play üzerinden yapılır. Fiyatlara vergiler dahildir.", "Purchases are handled by Google Play. Prices include taxes."), CX, 590, 12, Gfx.C("#cccccc"))
	Gfx.text(c, T("Tek seferlik satın alma; abonelik yok.", "One-time purchases; no subscription."), CX, 610, 12, Gfx.C("#cccccc"))
	btn(c, "back_shop", 140, 690, 200, 52, T("◀ GERİ", "◀ BACK"), Gfx.C("#7e57c2"), 22)
