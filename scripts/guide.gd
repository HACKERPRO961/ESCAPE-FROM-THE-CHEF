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
		[["Memnun oldum, " + pn + "!", "Şef her an gelebilir.", "Hadi, sana kaçmayı öğreteyim!"], ["Nice to meet you, " + pn + "!", "The chef can show up any time.", "Let me teach you how to run!"]]]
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
			tour_start()
	elif id == "ob_skip":
		mark_seen_all()
		m.P.obd = 1
		m.P.save()
		m.new_game_state()
		m.st = "menu"

# ------------------------------------------------------------------ ogretici
const TUTT := [
	[["Şerit değiştir", "Parmağını sağa veya sola kaydır"], ["Change lanes", "Swipe left or right"]],
	[["Zıpla!", "Yukarı kaydır"], ["Jump!", "Swipe up"]],
	[["Kay!", "Aşağı kaydır"], ["Slide!", "Swipe down"]],
	[["Altınları topla", "Altınların şeridine geç"], ["Collect coins", "Move to the coin lane"]],
	[["Engelden kaç!", "Tencerenin üstünden zıpla"], ["Dodge it!", "Jump over the pot"]],
	[["ŞEF GELDİ!", "Koş koş koş! Engellerden kaç!"], ["THE CHEF IS HERE!", "Run run run! Dodge the hazards!"]]]

func tut_start() -> void:
	m.new_game_state()
	m.cd = 1.3
	m.sp = 8.0
	m.st = "play"
	m.tut = {"on": true, "s": 0, "c": 0, "t": 0.0, "sp": false, "g0": 0}

func tut_next() -> void:
	m.tut.s += 1
	m.tut.sp = false
	m.tut.t = 0.0
	m.snd(660, 0.15, "tri", 0.1, 300)
	m.burst(CX + m.px * Gfx.LW, Gfx.GY - 60, Color(1, 0.84, 0.31), 12)

func tut_end(skip: bool) -> void:
	m.tut.on = false
	m.P.obd = 1
	m.new_game_state()
	if skip:
		m.P.save()
		m.st = "menu"
		return
	m.P.bank += 100
	m.P.save()
	m.P.toast(T("Öğretici tamam!", "Tutorial complete!"), "+100 " + T("altın", "coins"), "#1b5e20")
	m.snd(880, 0.1, "sine", 0.1, 400)
	m.st = "menu"

func tut_upd(dt: float) -> void:
	var t: Dictionary = m.tut
	var s: int = t.s
	if s < 5:
		m.shd = 1.0
		m.hits = 0
	m.nx = 99.0
	t.t += dt
	if m.args.has("tutbot") and m.cd <= 0.0:
		_tutbot(s, t)
	if s == 0 and t.c >= 2:
		tut_next()
	elif s == 1 and m.cj >= 1:
		tut_next()
	elif s == 2 and m.cs3 >= 1:
		tut_next()
	elif s == 3:
		if not t.sp:
			t.sp = true
			var l: int = -1 if m.lane == 1 else m.lane + 1
			for i in 8:
				m.cos_.append({"l": float(l), "z": 32.0 + i * 2.6})
			t.g0 = m.coins
		if m.coins - int(t.g0) >= 3:
			tut_next()
	elif s == 4:
		if not t.sp:
			t.sp = true
			m.spawn_ob("pot", m.lane, {}, {"z": 60.0})
		elif t.t > 1.0 and not m.obs.any(func(o): return o.t == "pot"):
			tut_next()
	elif s == 5:
		if not t.sp:
			t.sp = true
			m.hits = 1
			m.ht = 7.0
			m.shake = 0.5
			m.shd = 0.0
			m.snd(140, 0.5, "saw", 0.15, -90)
		if t.t > 2.2:
			tut_end(false)

func _arrow(c: CanvasItem, x: float, y: float, r: float) -> void:
	var pts := [[0, -40], [32, 0], [13, 0], [13, 40], [-13, 40], [-13, 0], [-32, 0]]
	var out := []
	for q in pts:
		var v := Vector2(q[0], q[1]).rotated(r) + Vector2(x, y)
		out.append([v.x, v.y])
	Gfx.poly(c, out, Color.WHITE)
	Gfx.poly_line(c, out, Gfx.C("#5d4037"), 3.0, true)

func tut_draw(c: CanvasItem) -> void:
	var s: int = m.tut.s
	var tx: Array = TUTT[s][1 if m.lang == "en" else 0]
	Gfx.rrect(c, 30, 116, 420, 92, 16, Gfx.C("#ffd54f"))
	Gfx.rrect(c, 33, 119, 414, 86, 14, Color(0.078, 0.031, 0.125, 0.88))
	Gfx.text(c, tx[0], CX, 154, 26, Gfx.C("#ffd54f"))
	Gfx.text(c, tx[1] + (" (" + str(mini(2, m.tut.c)) + "/2)" if s == 0 else ""), CX, 184, 16, Color.WHITE)
	for i in 6:
		var col := Gfx.C("#66bb6a") if i < s else (Gfx.C("#ffd54f") if i == s else Color(1, 1, 1, 0.3))
		Gfx.circle(c, CX - 50 + i * 20, 198, 4, col)
	var b := sin(m.t * 6.0) * 8.0
	if s == 0:
		_arrow(c, CX - 110 - b, 330, -PI / 2)
		_arrow(c, CX + 110 + b, 330, PI / 2)
	elif s == 1:
		_arrow(c, CX, 330 - b, 0)
	elif s == 2:
		_arrow(c, CX, 330 + b, PI)
	Gfx.text(c, T("GEÇ", "SKIP"), 60, 764, 16, Gfx.C("#dddddd"))

# ------------------------------------------------------------------ menu turu
var intro_mode := false
var intro_keys: Array = []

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

func intro_start(keys: Array) -> void:
	intro_mode = true
	intro_keys = keys
	m.st = "tour"
	tour_i = 0
	_build_tour()
	for k in keys:
		m.P.useen.append(k)
	m.P.save()
	if tour_steps.is_empty():
		intro_mode = false
		m.st = "menu"

func tour_draw(c: CanvasItem) -> void:
	var s: Screens = m.scr
	s.btns = []
	s.draw(c)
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
	var last := tour_i == tour_steps.size() - 1
	var nxt := T("ANLADIM", "GOT IT") if (last and intro_mode) else (T("ÖĞRETİCİYE GEÇ", "TRY IT") if last else T("İLERİ", "NEXT"))
	s.btn(c, "tour_next", 250 if last and not intro_mode else 300, by + 160, 200 if last and not intro_mode else 150, 48, nxt, Gfx.C("#43a047"), 20 if last and not intro_mode else 22)
	if not last and not intro_mode:
		s.btn(c, "tour_skip", 30, by + 160, 130, 48, T("ATLA", "SKIP"), Gfx.C("#7e57c2"), 18)

func tour_tap(p: Vector2) -> void:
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
		m.st = "menu"
		return
	mark_seen_all()
	m.P.save()
	tut_start()

func _tutbot(s: int, t: Dictionary) -> void:
	var k := int(m.t * 4.0)
	if k == int(m.get_meta("tb", -1)):
		return
	m.set_meta("tb", k)
	if s == 0:
		m.act("R" if m.lane <= 0 else "L")
	elif s == 1:
		m.act("U")
	elif s == 2:
		m.act("D")
	elif s == 3:
		for c in m.cos_:
			if c.z > 0:
				m.lane = int(c.l)
				break
	elif s == 4:
		for o in m.obs:
			if o.t == "pot" and o.z < 9.0 and o.z > 3.0:
				m.act("U")
