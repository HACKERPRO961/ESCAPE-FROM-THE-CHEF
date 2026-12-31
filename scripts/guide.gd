class_name Guide
extends RefCounted
# Karsilama (Domates + isim), oynanabilir ogretici ve ana menu turu.

const CX := 240.0
var m
var obS := 0
var tour_i := 0
var tour_steps: Array = []
var named := false

func _init(main_ref) -> void:
	m = main_ref

func T(a: String, b: String) -> String:
	return m.T(a, b)

# ------------------------------------------------------------------ karsilama
func ob_start() -> void:
	m.st = "ob"
	obS = 0
	named = false

func _ob_lines() -> Array:
	var pn: String = m.P.pname
	var L := [
		[["Psst! Hey, sen!", "Yeni geldin, değil mi?", "Sen de kaçanlardansın sanırım..."], ["Psst! Hey, you!", "You are new here, right?", "You must be one of the runaways..."]],
		[["Ben Domates. Şefin kazanında", "son yemek olmak istemiyoruz!", "Peki senin adın ne?"], ["I am Tomato. We do not want to be", "the chef's next dish!", "So... what is your name?"]],
		[["Memnun oldum, " + pn + "!", "Şef her an gelebilir.", "Hadi, önce koşmayı öğreteyim!"], ["Nice to meet you, " + pn + "!", "The chef can show up any time.", "First, let me teach you how to run!"]]]
	return L[obS][1 if m.lang == "en" else 0]

func ob_draw(c: CanvasItem) -> void:
	var s: Screens = m.scr
	if obS == 1 and named and not s.editing:
		obS = 2
	s.btns = []
	Gfx.rect(c, 0, 0, Gfx.W, Gfx.H, Color(0.078, 0.031, 0.125, 0.55))
	var b := sin(m.t * 3.0) * 4.0
	Gfx.ellipse(c, CX, 640, 90, 16, Color(0, 0, 0, 0.35))
	Chars.fruit(c, 0, CX, 630.0 + b, 170.0, m.run * 0.25)
	var cream := Gfx.C("#fffdf5")
	var brown := Gfx.C("#3e2723")
	Gfx.rrect(c, 30, 110, 420, 190, 22, brown)
	Gfx.rrect(c, 34, 114, 412, 182, 19, cream)
	Gfx.poly(c, [[CX - 32, 296], [CX, 352], [CX + 32, 296]], brown)
	Gfx.poly(c, [[CX - 27, 294], [CX, 344], [CX + 27, 294]], cream)
	var L := _ob_lines()
	for i in 3:
		Gfx.text(c, L[i], CX, 158 + i * 38, 26 if i == 0 else 20, brown, "center", false)
	var lab: String = [T("EVET!", "YES!"), T("ADIMI SÖYLE", "TELL MY NAME"), T("HADİ!", "LET'S GO!")][obS]
	s.btn(c, "ob_next", 110, 700, 260, 60, lab, Gfx.C("#43a047"), 26)
	if obS == 0:
		Gfx.text(c, T("Öğreticiyi atla", "Skip tutorial"), CX, 786, 13, Gfx.C("#bbbbbb"))
		s.area("ob_skip", 130, 770, 220, 30)
	if s.editing:
		s.btns = []
		s.edit_overlay(c)

func key_next() -> void:
	if m.st == "ob":
		_ob_do("ob_next")
	else:
		_tour_do("tour_next")

func ob_tap(p: Vector2) -> void:
	var id: String = m.scr.hit(p)
	if m.scr.editing:
		m.scr.tap(p)
		if not m.scr.editing:
			obS = 2
		return
	_ob_do(id)

func _ob_do(id: String) -> void:
	var s: Screens = m.scr
	if id == "ob_next":
		m.snd(520, 0.06, "sine", 0.05)
		if obS == 0:
			obS = 1
		elif obS == 1:
			named = true
			s.start_rename()
		else:
			tut_start(false)
	elif id == "ob_skip":
		mark_seen_all()
		m.P.obd = 1
		m.P.save()
		m.new_game_state()
		m.st = "menu"

# ------------------------------------------------------------------ ogretici
# Akis: HAZIR MISIN? -> 6 kisa gorev (her biri: ornek hareket + engel + "Harika!") -> odul ekrani -> menude OYNA vurgusu.
# Hizli ve kazasiz: kalkan acik, engel yaklasinca oyun yavaslar, basarisiz olursan ayni gorev tekrarlanir.
const STEPS := [
	{"id": "lane", "g": "lr", "ti": ["Şerit değiştir", "Change lanes"], "su": ["Önce sola, sonra sağa kaydır", "Swipe left, then right"]},
	{"id": "jump", "g": "up", "ti": ["Zıpla!", "Jump!"], "su": ["Tencere geliyor: yukarı kaydır", "A pot is coming: swipe up"]},
	{"id": "slide", "g": "down", "ti": ["Kay!", "Slide!"], "su": ["Engelin altından geç: aşağı kaydır", "Pass under it: swipe down"]},
	{"id": "coin", "g": "lr", "ti": ["Altınları topla", "Collect coins"], "su": ["Altınların olduğu şeride geç", "Move into the coin lane"]},
	{"id": "dodge", "g": "lr", "ti": ["Engelden kaç!", "Dodge it!"], "su": ["Buzdolabı geliyor: başka şeride geç", "A fridge is coming: switch lanes"]},
	{"id": "chef", "g": "", "ti": ["Şef peşinde!", "The chef is after you!"], "su": ["Çarparsan şef yaklaşır, ikinci kez yakalar", "Crash and he closes in, then catches you"]}]
const PRAISE := [["Harika!", "Great!"], ["Süper!", "Super!"], ["Mükemmel!", "Perfect!"], ["Aferin!", "Nice one!"]]
var replay := false

func tut_start(is_replay: bool = false) -> void:
	replay = is_replay
	m.new_game_state()
	m.cd = 0.0
	m.sp = 0.0
	m.st = "play"
	m.hint_t = 99.0
	m.tut = {"on": true, "s": 0, "c": 0, "t": 0.0, "sp": false, "g0": 0, "ph": "ready", "ok_t": 0.0, "lc": 0, "rc": 0, "o": null, "retry": 0.0, "fail": 0.0, "pi": 0, "cj0": 0, "cs0": 0}

func tut_frozen() -> bool:
	return m.tut.ph == "ready" or m.tut.ph == "done"

func tut_idle(dt: float) -> void:
	# hazir/bitti ekraninda zaman sayaci (test botu icin otomatik ilerletme)
	var t: Dictionary = m.tut
	t.t += dt
	if m.args.has("tutbot"):
		if t.ph == "ready" and t.t > 0.6:
			t.ph = "play"
			t.t = 0.0
			m.sp = 3.0
		elif t.ph == "done" and t.t > 2.0:
			tut_end(false)

var _ts := 1.0

func _approaching() -> bool:
	var t: Dictionary = m.tut
	var o = t.o
	return o != null and m.obs.has(o) and not o.get("hit", false) and o.z < 14.0 and o.z > -0.5 and STEPS[t.s].id in ["jump", "slide", "dodge"]

func tut_speed() -> float:
	var t: Dictionary = m.tut
	if t.ph == "ready":
		return 0.0
	if t.ph == "done":
		return 2.5
	return 9.0

# Engel yaklasirken oyun agir cekime girer: hiz ayni kalir (ziplama penceresi daralmaz), oyuncunun gercek tepki suresi uzar.
func tut_timescale(delta: float) -> float:
	var target := 0.5 if (m.tut.ph == "play" and _approaching()) else 1.0
	_ts = move_toward(_ts, target, delta * 3.0)
	return _ts

func tut_step_ok() -> void:
	var t: Dictionary = m.tut
	t.ph = "ok"
	t.ok_t = 1.0
	t.pi = (t.pi + 1) % PRAISE.size()
	m.snd(660, 0.16, "tri", 0.1, 380)
	m.burst(Gfx.CX + m.px * Gfx.LW, Gfx.GY - 70, Color(1, 0.84, 0.31), 18)
	m.burst(Gfx.CX + m.px * Gfx.LW, Gfx.GY - 70, Color(0.4, 0.9, 0.5), 10)

func tut_next() -> void:
	var t: Dictionary = m.tut
	t.s += 1
	t.ph = "play"
	t.t = 0.0
	t.sp = false
	t.o = null
	t.fail = 0.0
	t.retry = 0.0
	if t.s >= STEPS.size():
		t.ph = "done"
		m.hits = 0
		m.shd = 0.0
		m.snd(880, 0.12, "sine", 0.1, 400)
		m.burst(Gfx.CX, 300, Color(1, 0.84, 0.31), 30)
		m.burst(Gfx.CX, 300, Color(1, 1, 1), 18)
		t.s = STEPS.size() - 1

func tut_end(skip: bool) -> void:
	m.tut.on = false
	var first: bool = m.P.obd == 0
	m.P.obd = 1
	m.new_game_state()
	m.sp = 0.0
	if skip:
		m.P.save()
		m.st = "menu"
		return
	if first and not replay:
		m.P.bank += 100
		m.P.toast(T("Öğretici tamam!", "Tutorial complete!"), "+100 " + T("altın", "coins"), "#1b5e20")
		m.snd(880, 0.1, "sine", 0.1, 400)
	m.P.save()
	m.st = "menu"
	if first and not replay:
		spot_start(["play"])

func _spawn_for(id: String, t: Dictionary) -> void:
	var tp := ""
	var lane: int = m.lane
	match id:
		"jump":
			tp = "pot"
		"slide":
			tp = "hang"
		"dodge":
			tp = "fridge"
	m.spawn_ob(tp, lane, {}, {"z": 46.0})
	t.o = m.obs[m.obs.size() - 1]
	t.sp = true
	t.cj0 = m.cj
	t.cs0 = m.cs3

func _passed_clean(t: Dictionary) -> int:
	# 1: gecti, 0: bekle, -1: carpti
	var o = t.o
	if o == null:
		return 0
	if o.get("hit", false):
		return -1
	if o.z < -1.2:
		return 1
	return 0

func tut_upd(dt: float) -> void:
	var t: Dictionary = m.tut
	var s: int = t.s
	var id: String = STEPS[s].id
	if t.ph == "ready" or t.ph == "done":
		return
	m.shd = 1.0 if s < 5 else m.shd
	if s < 5:
		m.hits = 0
	m.nx = 99.0
	t.t += dt
	if t.fail > 0.0:
		t.fail -= dt
	if m.args.has("tutbot") and m.cd <= 0.0:
		_tutbot(id, t)
	if m.args.has("tutlog") and int(m.t * 5.0) != int(m.get_meta("tl", -1)):
		m.set_meta("tl", int(m.t * 5.0))
		var oz := -99.0
		var oh := false
		if t.o != null:
			oz = t.o.z
			oh = t.o.get("hit", false)
		print("[tut] s=", s, " ph=", t.ph, " sp=", snappedf(m.sp, 0.1), " oz=", snappedf(oz, 0.1), " hit=", oh, " jy=", snappedf(m.jy, 0.01), " cj=", m.cj, "/", t.cj0, " retry=", snappedf(t.retry, 0.1))
	if t.ph == "ok":
		t.ok_t -= dt
		if t.ok_t <= 0.0:
			tut_next()
		return
	if id == "lane":
		if t.lc >= 1 and t.rc >= 1:
			tut_step_ok()
	elif id == "jump" or id == "slide" or id == "dodge":
		if t.retry > 0.0:
			t.retry -= dt
			if t.retry <= 0.0:
				t.sp = false
		if not t.sp and t.retry <= 0.0 and t.t > 0.9:
			_spawn_for(id, t)
		elif t.sp:
			var r := _passed_clean(t)
			if r == 1 and id == "jump" and m.cj <= int(t.cj0):
				r = -1
			elif r == 1 and id == "slide" and m.cs3 <= int(t.cs0):
				r = -1
			if r == 1:
				tut_step_ok()
			elif r == -1:
				t.fail = 1.6
				t.retry = 1.2
				t.sp = false
				t.o = null
				m.snd(180, 0.2, "square", 0.08, -60)
	elif id == "coin":
		if not t.sp:
			t.sp = true
			var l: int = -1 if m.lane == 1 else m.lane + 1
			for i in 8:
				m.cos_.append({"l": float(l), "z": 30.0 + i * 2.6})
			t.g0 = m.coins
		if m.coins - int(t.g0) >= 3:
			tut_step_ok()
	elif id == "chef":
		if not t.sp:
			t.sp = true
			m.hits = 1
			m.ht = 9.0
			m.shake = 0.5
			m.shd = 0.0
			m.snd(140, 0.5, "saw", 0.15, -90)
		if t.t > 3.6:
			tut_step_ok()

func _arrow(c: CanvasItem, x: float, y: float, r: float, a: float = 1.0) -> void:
	var pts := [[0, -34], [28, 0], [11, 0], [11, 34], [-11, 34], [-11, 0], [-28, 0]]
	var out := []
	for q in pts:
		var v := Vector2(q[0], q[1]).rotated(r) + Vector2(x, y)
		out.append([v.x, v.y])
	Gfx.poly(c, out, Color(1, 1, 1, 0.85 * a))
	Gfx.poly_line(c, out, Color(0.36, 0.25, 0.22, a), 3.0, true)

# hareketli parmak: kaydirma hareketini gosterir
func _finger(c: CanvasItem, kind: String) -> void:
	var ph := fmod(m.t * 0.9, 1.0)
	var e := ph * ph * (3.0 - 2.0 * ph)
	var cx0 := CX
	var cy0 := 520.0
	var d := Vector2.ZERO
	var from := Vector2.ZERO
	match kind:
		"lr":
			var sw := sin(m.t * 2.2)
			from = Vector2(cx0, cy0)
			d = Vector2(sw * 96.0, 0)
		"up":
			from = Vector2(cx0, cy0 + 60.0)
			d = Vector2(0, -130.0 * e)
		"down":
			from = Vector2(cx0, cy0 - 60.0)
			d = Vector2(0, 130.0 * e)
	var p := from + d
	# iz
	for i in 7:
		var k := float(i) / 7.0
		var q := from + d * (1.0 - k * 0.7) if kind != "lr" else Vector2(cx0 + sin(m.t * 2.2 - k * 0.8) * 96.0, cy0)
		Gfx.circle(c, q.x, q.y, 20.0 * (1.0 - k * 0.6), Color(1, 1, 1, 0.22 * (1.0 - k)))
	var fade := 1.0
	if kind != "lr":
		fade = clampf(minf(ph * 5.0, (1.0 - ph) * 5.0), 0.0, 1.0)
	Gfx.galpha = fade
	Gfx.circle(c, p.x, p.y, 30, Color(1, 1, 1, 0.28))
	Gfx.circle(c, p.x, p.y, 21, Color(1, 1, 1, 0.8))
	Gfx.circle(c, p.x, p.y, 21, Color(1, 1, 1, 0))
	Gfx.ellipse_line(c, p.x, p.y, 30, 30, Color(1, 0.84, 0.31, 0.95), 3.0)
	Gfx.galpha = 1.0

func _tick(c: CanvasItem, x: float, y: float, r: float, col: Color) -> void:
	Gfx.circle(c, x, y, r, col)
	Gfx.poly_line(c, [[x - r * 0.45, y + r * 0.02], [x - r * 0.1, y + r * 0.38], [x + r * 0.5, y - r * 0.34]], Color.WHITE, maxf(3.0, r * 0.2))

func _card(c: CanvasItem, title: String, sub: String, y: float = 66.0) -> void:
	Gfx.rrect(c, 20, y, 440, 108, 20, Gfx.C("#ffd54f"))
	Gfx.rrect(c, 23, y + 3, 434, 102, 18, Color(0.078, 0.031, 0.125, 0.92))
	# Domates portresi
	Gfx.circle(c, 74, y + 54, 38, Color(1, 1, 1, 0.1))
	var b := sin(m.t * 5.0) * 2.0
	c.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE, 0.0, Gfx.off))
	Chars.fruit(c, 0, 74, y + 86 + b, 52.0, m.run * 0.2)
	Gfx.text(c, title, 276, y + 38, 26, Gfx.C("#ffd54f"))
	Gfx.text(c, sub, 276, y + 74, 15, Color.WHITE)

func tut_draw(c: CanvasItem) -> void:
	var t: Dictionary = m.tut
	var s: int = t.s
	var en: int = 1 if m.lang == "en" else 0
	var ph: String = t.ph
	# ust: adim sayaci
	if ph != "ready" and ph != "done":
		var st: Dictionary = STEPS[s]
		_card(c, st.ti[en], st.su[en])
		for i in STEPS.size():
			var col := Gfx.C("#66bb6a") if i < s or (i == s and ph == "ok") else (Gfx.C("#ffd54f") if i == s else Color(1, 1, 1, 0.3))
			Gfx.circle(c, CX - (STEPS.size() - 1) * 9.0 + i * 18.0, 186, 4.5, col)
		var id: String = st.id
		if ph == "play":
			if st.g != "":
				if id == "lane":
					# sol / sag isaretleri (yapilan yesillenir)
					Gfx.galpha = 0.9
					_arrow(c, 90, 400, -PI / 2, 0.3 if t.lc >= 1 else 1.0)
					_arrow(c, 390, 400, PI / 2, 0.3 if t.rc >= 1 else 1.0)
					Gfx.galpha = 1.0
					if t.lc >= 1:
						_tick(c, 90, 460, 16, Gfx.C("#43a047"))
					if t.rc >= 1:
						_tick(c, 390, 460, 16, Gfx.C("#43a047"))
				if (id == "jump" or id == "slide" or id == "dodge") and (t.o == null or not m.obs.has(t.o) or t.o.z > 14.0 or t.o.get("hit", false)) and t.fail <= 0.0:
					pass
				_finger(c, st.g)
				if id == "jump":
					_arrow(c, 340, 480, 0, 0.8 + 0.2 * sin(m.t * 6.0))
				elif id == "slide":
					_arrow(c, 340, 480, PI, 0.8 + 0.2 * sin(m.t * 6.0))
			if id == "coin":
				var tk := mini(3, m.coins - int(t.g0))
				Gfx.text(c, str(tk) + " / 3", CX, 410, 28, Gfx.C("#ffd54f"))
			if t.fail > 0.0:
				Gfx.galpha = clampf(t.fail, 0.0, 1.0)
				Gfx.rrect(c, 120, 330, 240, 50, 16, Color(0.7, 0.12, 0.12, 0.9))
				Gfx.text(c, T("Tekrar dene!", "Try again!"), CX, 355, 24, Color.WHITE)
				Gfx.galpha = 1.0
			elif id == "chef":
				Gfx.text(c, T("Kalkanın bu kez kırıldı", "Your shield is down this time"), CX, 400, 18, Gfx.C("#ff8a80"))
		elif ph == "ok":
			var k := clampf(1.0 - t.ok_t, 0.0, 1.0)
			var sc := 0.6 + 0.4 * minf(1.0, k * 4.0)
			Gfx.galpha = clampf(t.ok_t * 3.0, 0.0, 1.0)
			c.draw_set_transform_matrix(Transform2D(0.0, Vector2(sc, sc), 0.0, Vector2(CX * (1.0 - sc), 390.0 * (1.0 - sc)) + Gfx.off))
			_tick(c, CX, 380, 44, Gfx.C("#43a047"))
			Gfx.text(c, PRAISE[t.pi][en], CX, 452, 34, Color.WHITE)
			c.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE, 0.0, Gfx.off))
			Gfx.galpha = 1.0
		Gfx.rrect(c, 18, 752, 88, 36, 18, Color(0.078, 0.031, 0.125, 0.6))
		Gfx.text(c, T("GEÇ", "SKIP"), 62, 770, 16, Gfx.C("#dddddd"))
	elif ph == "ready":
		Gfx.rect(c, 0, 0, Gfx.W, Gfx.H, Color(0.04, 0.01, 0.08, 0.6))
		Gfx.rrect(c, 30, 150, 420, 230, 24, Gfx.C("#3e2723"))
		Gfx.rrect(c, 34, 154, 412, 222, 21, Gfx.C("#fffdf5"))
		var b := sin(m.t * 3.0) * 4.0
		c.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE, 0.0, Gfx.off))
		Chars.fruit(c, 0, CX, 640.0 + b, 96.0, m.run * 0.2)
		Gfx.text(c, T("Koşuya hazır mısın?", "Ready to run?"), CX, 206, 28, Gfx.C("#e65100"), "center", false)
		Gfx.text(c, T("Sana 6 kısa hareketi göstereceğim.", "I will show you 6 quick moves."), CX, 258, 18, Gfx.C("#3e2723"), "center", false)
		Gfx.text(c, T("Takılırsan merak etme, kalkanın var!", "Do not worry, you have a shield!"), CX, 292, 18, Gfx.C("#3e2723"), "center", false)
		Gfx.text(c, T("Parmağını kaydırarak oynarsın.", "You play by swiping."), CX, 334, 17, Gfx.C("#6d4c41"), "center", false)
		Gfx.button(c, 110, 690, 260, 64, T("BAŞLA!", "START!"), Gfx.C("#43a047"), 30)
		Gfx.text(c, T("Öğreticiyi atla", "Skip tutorial"), CX, 780, 13, Gfx.C("#bbbbbb"))
	elif ph == "done":
		Gfx.rect(c, 0, 0, Gfx.W, Gfx.H, Color(0.04, 0.01, 0.08, 0.72))
		Gfx.rrect(c, 30, 130, 420, 330, 24, Gfx.C("#ffd54f"))
		Gfx.rrect(c, 34, 134, 412, 322, 21, Gfx.C("#fffdf5"))
		for i in 6:
			var a: float = m.t * 1.4 + i * 1.05
			Gfx.sparkle(c, CX + cos(a) * 150, 220 + sin(a * 1.3) * 40, 6 + 3 * sin(m.t * 4 + i), Color(1, 0.84, 0.31, 0.9))
		Gfx.text(c, T("TEBRİKLER!", "WELL DONE!"), CX, 188, 36, Gfx.C("#e65100"), "center", false)
		Gfx.text(c, T("Artık koşmayı biliyorsun, ", "You can run now, ") + m.P.pname + "!", CX, 244, 20, Gfx.C("#3e2723"), "center", false)
		if replay or m.P.obd == 1:
			Gfx.text(c, T("Öğreticiyi tekrar tamamladın.", "You completed the tutorial again."), CX, 300, 17, Gfx.C("#6d4c41"), "center", false)
		else:
			Gfx.circle(c, CX - 92, 316, 20, Gfx.C("#ffc107"))
			Gfx.text(c, "+100 " + T("altın", "coins"), CX + 26, 316, 30, Gfx.C("#e65100"), "center", false)
			Gfx.text(c, T("Ödülün hazır!", "Your reward is ready!"), CX, 366, 17, Gfx.C("#6d4c41"), "center", false)
		var b2 := sin(m.t * 3.0) * 3.0
		c.draw_set_transform_matrix(Transform2D(0.0, Vector2.ONE, 0.0, Gfx.off))
		Chars.fruit(c, 0, CX, 640.0 + b2, 120.0, m.run * 0.2)
		Gfx.button(c, 90, 690, 300, 64, T("MENÜYE GİT", "GO TO MENU"), Gfx.C("#43a047"), 28)

func tut_tap(p: Vector2) -> void:
	var t: Dictionary = m.tut
	if t.ph == "ready":
		if p.y > 690 and p.y < 754 and p.x > 110 and p.x < 370:
			m.snd(520, 0.06, "sine", 0.05)
			t.ph = "play"
			t.t = 0.0
			m.sp = 3.0
		elif p.y > 764:
			tut_end(true)
	elif t.ph == "done":
		if p.y > 690 and p.y < 754 and p.x > 90 and p.x < 390:
			m.snd(520, 0.06, "sine", 0.05)
			tut_end(false)
	elif p.x < 110 and p.y > 748:
		tut_end(true)

# ------------------------------------------------------------------ menu turu
var intro_mode := false
var intro_keys: Array = []
var spot_ks: Array = []
var mt := 0.0
var _menu_btns: Array = []

func _catalog() -> Array:
	var S := Screens
	var L: Array = []
	L.append({"k": "play", "u": "", "r": Rect2(110, 554, 260, 88), "t": T("OYNA", "PLAY"), "b": [T("Koşuya buradan başlarsın.", "Start a run from here."), T("Önce meyveni seçersin.", "You pick your fruit first.")]})
	L.append({"k": "coins", "u": "", "r": Rect2(8, 8, 250, 40), "t": T("ALTIN VE ELMAS", "COINS & GEMS"), "b": [T("Altınla marketten güçlendirme alırsın.", "Spend coins on power-ups in the shop."), T("Elmasla kostüm açarsın.", "Gems unlock costumes.")]})
	L.append({"k": "lvl", "u": "", "r": Rect2(260, 8, 212, 40), "t": T("SEVİYE ÇUBUĞU", "LEVEL BAR"), "b": [T("Oynadıkça XP kazanıp seviye atlarsın.", "Earn XP as you play and level up."), T("Seviye atladıkça yeni düğmeler açılır.", "New buttons unlock as you level up.")]})
	var sd := [
		["", T("GÜNLÜK", "DAILY"), [T("Her gün gir, ödülünü al, seri yap.", "Log in daily for rewards and streaks."), T("7. günde elmas ve yoldaş kazanırsın.", "Day 7 gives a gem and a pet.")]],
		["wheel", T("ŞANS ÇARKI", "LUCKY WHEEL"), [T("Her gün bedava çevir, ödül kazan.", "Spin for free every day."), T("Reklam izleyerek ekstra hak kazanırsın.", "Watch an ad for an extra spin.")]],
		["pets", T("YOLDAŞLAR", "PETS"), [T("Ekmek, Yumurta, Peynir: sana bonus verir.", "Bread, Egg, Cheese: they give you bonuses."), T("Koşuya birini seçip çıkarsın.", "Pick one to take along on a run.")]],
		["tasks", T("HAFTALIK GÖREVLER", "WEEKLY TASKS"), [T("Tamamla, elmas ve yoldaş kazan.", "Complete them for gems and a pet."), T("Görevler her hafta yenilenir.", "They refresh every week.")]]]
	for i in 4:
		var p: Array = S.SIDE[i]
		L.append({"k": "side" + str(i), "u": sd[i][0], "r": Rect2(p[0] - 36, p[1] - 36, 72, 84), "t": sd[i][1], "b": sd[i][2]})
	var nv := [
		[0, "lb", T("SKOR TABLOSU", "LEADERBOARD"), [T("Dünya ve haftalık sıralama.", "World and weekly rankings."), T("Kendi rekorunu burada görürsün.", "See how you rank.")]],
		[1, "", T("KOSTÜM", "LOOKS"), [T("Her meyvenin kendi kostümleri var.", "Every fruit has its own costumes."), T("Kostümleri elmasla açarsın.", "Unlock them with gems.")]],
		[2, "badges", T("ROZETLER", "BADGES"), [T("Başarıları topla, XP ve altın kazan.", "Collect badges for XP and coins."), T("Her rozetin bir hedefi var.", "Every badge has a goal.")]],
		[3, "", T("MARKET", "SHOP"), [T("Yeni meyveler, kalkan ve mıknatıs.", "New fruits, shields and magnets."), T("Premium ve elmas paketleri de burada.", "Premium and gem packs are here too.")]],
		[4, "goals", T("HEDEFLER", "GOALS"), [T("Günlük ve uzun vadeli görevler.", "Daily and long-term goals."), T("Tamamlayınca ödül verir.", "They pay out rewards.")]],
		[5, "", T("AYARLAR", "SETTINGS"), [T("Dil, ses, müzik, titreşim, grafik.", "Language, sound, music, vibration, graphics."), T("Öğreticiyi buradan tekrar açabilirsin.", "You can replay this tutorial here.")]]]
	for it in nv:
		var x: float = 14.0 + 452.0 * (it[0] + 0.5) / 6.0
		L.append({"k": "nav" + str(it[0]), "u": it[1], "r": Rect2(x - 36, 678, 72, 92), "t": it[2], "b": it[3]})
	return L

func tour_start() -> void:
	intro_mode = false
	m.st = "tour"
	tour_i = 0
	_build_tour()
	if m.args.has("tour_i"):
		tour_i = clampi(int(m.args["tour_i"]), 0, tour_steps.size() - 1)

func _build_tour() -> void:
	tour_steps = []
	var any_locked := false
	for st in _catalog():
		var u: String = st.u
		if intro_mode:
			if u != "" and intro_keys.has(u):
				st["t"] = T("YENİ AÇILDI: ", "NEW: ") + st.t
				tour_steps.append(st)
			elif spot_ks.has(st.k):
				if st.k == "play":
					st["t"] = T("ŞİMDİ OYNA'YA DOKUN!", "NOW TAP PLAY!")
					st["b"] = [T("Öğretici bitti, sıra gerçek koşuda.", "Tutorial done. Time for a real run."), T("Parlayan OYNA düğmesine dokun!", "Tap the glowing PLAY button!")]
				tour_steps.append(st)
		elif u == "" or m.P.unlocked(u):
			tour_steps.append(st)
		else:
			any_locked = true
	if any_locked and not intro_mode:
		tour_steps.append({"k": "locks", "u": "", "r": Rect2(14, 676, 452, 100), "t": T("KİLİTLİ DÜĞMELER", "LOCKED BUTTONS"), "b": [T("Üstünde kilit olan düğmeler seviye atlayınca açılır.", "Buttons with a lock open as you level up."), T("Kilidin altında hangi seviyede açılacağı yazar.", "The level needed is written below each lock.")]})

# yeni acilan ozellik var mi (bir kez anlatilir)
func pending_unlocks() -> Array:
	var out: Array = []
	for k in Data.UNL.keys():
		if m.P.unlocked(k) and not m.P.useen.has(k):
			out.append(k)
	return out

func mark_seen_all() -> void:
	for k in Data.UNL.keys():
		if m.P.unlocked(k) and not m.P.useen.has(k):
			m.P.useen.append(k)

func spot_start(ks: Array) -> void:
	spot_ks = ks
	intro_keys = []
	intro_mode = true
	m.st = "tour"
	tour_i = 0
	_build_tour()
	if tour_steps.is_empty():
		intro_mode = false
		m.st = "menu"

func menu_tick(dt: float) -> void:
	mt += dt
	if mt > 0.9:
		var pu: Array = pending_unlocks()
		if not pu.is_empty():
			mt = 0.0
			intro_start(pu)

# yeni acilan ozellik: her menu ziyaretinde en fazla BIR tane, kisa ve dokunarak denenir
func intro_start(keys: Array) -> void:
	var first: Array = [keys[0]]
	spot_ks = []
	intro_mode = true
	intro_keys = first
	m.st = "tour"
	tour_i = 0
	_build_tour()
	m.P.useen.append(keys[0])
	m.P.save()
	if tour_steps.is_empty():
		intro_mode = false
		m.st = "menu"

func tour_draw(c: CanvasItem) -> void:
	var s: Screens = m.scr
	s.btns = []
	s.draw(c)
	_menu_btns = s.btns.duplicate()
	s.btns = []
	var st: Dictionary = tour_steps[tour_i]
	var r: Rect2 = st.r
	var dim := Color(0.04, 0.01, 0.08, 0.78)
	Gfx.rect(c, 0, 0, Gfx.W, r.position.y, dim)
	Gfx.rect(c, 0, r.end.y, Gfx.W, Gfx.H - r.end.y, dim)
	Gfx.rect(c, 0, r.position.y, r.position.x, r.size.y, dim)
	Gfx.rect(c, r.end.x, r.position.y, Gfx.W - r.end.x, r.size.y, dim)
	var pul := 3.0 + sin(m.t * 6.0) * 2.0
	Gfx.rrect_line(c, r.position.x - pul, r.position.y - pul, r.size.x + pul * 2, r.size.y + pul * 2, 18, Gfx.C("#ffd54f"), 4.0)
	var by := 290.0 if r.position.y > 400.0 else 440.0
	var brown := Gfx.C("#3e2723")
	Gfx.rrect(c, 34, by + 7, 420, 150, 20, Color(0, 0, 0, 0.35))
	Gfx.rrect(c, 30, by, 420, 150, 20, brown)
	Gfx.rrect(c, 34, by + 4, 412, 142, 17, Gfx.C("#fffdf5"))
	var tx := r.position.x + r.size.x / 2.0
	if r.position.y > 400.0:
		var px := clampf(tx, 70, 410)
		Gfx.poly(c, [[px - 18, by + 2], [px, by + 34], [px + 18, by + 2]], Gfx.C("#fffdf5"))
	var lines := [st.t, st.b[0], st.b[1]]
	Gfx.text(c, lines[0], CX, by + 34, 24 if lines[0].length() < 22 else 17, Gfx.C("#e65100"), "center", false)
	Gfx.text(c, lines[1], CX, by + 76, 17, brown, "center", false)
	Gfx.text(c, lines[2], CX, by + 102, 17, brown, "center", false)
	for i in tour_steps.size():
		Gfx.circle(c, CX - (tour_steps.size() - 1) * 5.0 + i * 10.0, by + 130, 3.0, Gfx.C("#43a047") if i == tour_i else Color(0, 0, 0, 0.2))
	if intro_mode and st.k != "coins" and st.k != "lvl":
		Gfx.text(c, T("Parlayan düğmeye dokunup dene!", "Tap the glowing button to try it!"), CX, by - 16.0 if by > 400.0 else by + 166.0 + 62.0, 15, Gfx.C("#ffd54f"))
	var last := tour_i == tour_steps.size() - 1
	var nxt := T("ANLADIM", "GOT IT") if (last and intro_mode) else (T("ÖĞRETİCİYE GEÇ", "TRY IT") if last else T("İLERİ", "NEXT"))
	s.btn(c, "tour_next", 250 if last and not intro_mode else 300, by + 160, 200 if last and not intro_mode else 150, 48, nxt, Gfx.C("#43a047"), 20 if last and not intro_mode else 22)
	if not last and not intro_mode:
		s.btn(c, "tour_skip", 30, by + 160, 130, 48, T("ATLA", "SKIP"), Gfx.C("#7e57c2"), 18)

func tour_tap(p: Vector2) -> void:
	if intro_mode and tour_i < tour_steps.size():
		var r: Rect2 = tour_steps[tour_i].r
		var kk: String = tour_steps[tour_i].k
		if r.has_point(p) and kk != "coins" and kk != "lvl":
			# vurgulanan dugmeye dokunmak = gercekten denemek
			intro_mode = false
			spot_ks = []
			m.st = "menu"
			m.scr.btns = _menu_btns
			m.scr.tap(p)
			return
	_tour_do(m.scr.hit(p))

func _tour_do(id: String) -> void:
	if id == "tour_next":
		m.snd(520, 0.06, "sine", 0.05)
		tour_i += 1
		if tour_i >= tour_steps.size():
			_tour_end()
	elif id == "tour_skip":
		_tour_end()

func _tour_end() -> void:
	if intro_mode:
		intro_mode = false
		spot_ks = []
		m.st = "menu"
		return
	mark_seen_all()
	m.P.save()
	tut_start()

func _tutbot(id: String, t: Dictionary) -> void:
	var k := int(m.t * 12.0)
	if k == int(m.get_meta("tb", -1)):
		return
	m.set_meta("tb", k)
	if id == "lane":
		m.act("R" if m.lane <= 0 and t.lc >= 1 else "L" if t.lc < 1 else "R")
	elif id == "jump":
		for o in m.obs:
			if o.t == "pot" and o.z < 3.6 and o.z > 2.0:
				m.act("U")
	elif id == "slide":
		for o in m.obs:
			if o.t == "hang" and o.z < 3.6 and o.z > 2.0:
				m.act("D")
	elif id == "coin":
		for c in m.cos_:
			if c.z > 0:
				m.lane = int(c.l)
				break
	elif id == "dodge":
		for o in m.obs:
			if o.t == "fridge" and o.z < 14.0 and int(o.l) == m.lane:
				m.act("R" if m.lane <= 0 else "L")
