class_name Profile
extends RefCounted
# Kalici ilerleme: altin/elmas, meyveler, XP, rozetler, hedefler, gorevler, gunluk odul, cark, yoldaslar

const PATH := "user://profile.json"

var bank := 0
var gems := 0
var best := 0
var sel := 0
var have: Array = [1, 0, 0, 0, 0, 0, 0, 0]
var xp := 0
var bg: Array = []
var gd: Array = []
var obd := 0
var ts := {"tc": 0, "tm": 0, "tr": 0, "bd": 0, "tj": 0, "tp": 0}
var IV: Array = [0, 0]
var UP: Array = [0, 0]
var streak := 0
var dl := -1000
var wheel_day := -1000
var pet_o: Array = [0, 0, 0]
var pet_s := -1
var wk := {}
var bsf: Array = [0, 0, 0, 0, 0, 0, 0, 0]
var ms: Array = []
var top: Array = []
var pname := "Player"
var lang_pref := ""
var vol_sfx := 1.0
var vib := true
var mus := true
var gq := 1

# Ilk acilista cihaza gore grafik: eski/zayif Android telefonlar dusuk basliyor.
static func auto_gq() -> int:
	if OS.get_name() == "Android":
		var ver := int(str(OS.get_version()).split(".")[0])
		if ver > 0 and ver <= 9:
			return 0
		if OS.get_processor_count() <= 4:
			return 0
	return 1
var uid := ""
var ent_premium := false
var ent_noads := false
var ecl: Array = []
var fd := {"d": -1, "n": 0}
var wb := {"w": -1, "s": 0}
var gp := 0
var useen: Array = []
var whx := 0
var sown: Array = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
var seq: Array = [0, 0, 0, 0, 0, 0, 0, 0]
var evo := 0
var evw := 0
var ev_id := ""
static var ev_force := false
static var ev_off := false
var toasts: Array = []   # {a, b, col}
var lang := "en"

func T(tr: String, en: String) -> String:
	return tr if lang == "tr" else en

func day_key() -> int:
	var off: int = int(Time.get_time_zone_from_system().bias) * 60
	return int(floor((Time.get_unix_time_from_system() + off) / 86400.0))

func week_key() -> int:
	return int(floor((float(day_key()) + 3.0) / 7.0))

func toast(a: String, b: String, col: String = "#1b5e20") -> void:
	toasts.append({"a": a, "b": b, "col": col})

# ---------------- kayit ----------------
func save() -> void:
	var d := {"bank": bank, "gems": gems, "best": best, "sel": sel, "have": have, "xp": xp, "bg": bg, "gd": gd, "ts": ts, "IV": IV, "UP": UP,
		"streak": streak, "dl": dl, "wheel_day": wheel_day, "pet_o": pet_o, "pet_s": pet_s, "wk": wk, "bsf": bsf, "ms": ms, "top": top,
		"sown": sown, "seq": seq, "evo": evo, "evw": evw, "ev_id": ev_id, "pname": pname, "lang_pref": lang_pref, "vol_sfx": vol_sfx, "vib": vib, "mus": mus, "gq": gq, "uid": uid, "ep": ent_premium, "en": ent_noads, "ecl": ecl, "fd": fd, "wb": wb, "gp": gp, "whx": whx, "obd": obd, "useen": useen}
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(d))

func load_data() -> void:
	gq = auto_gq()
	if FileAccess.file_exists(PATH):
		var f := FileAccess.open(PATH, FileAccess.READ)
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			bank = int(d.get("bank", 0)); gems = int(d.get("gems", 0)); best = int(d.get("best", 0)); sel = int(d.get("sel", 0))
			have = d.get("have", have); xp = int(d.get("xp", 0)); bg = d.get("bg", []); gd = d.get("gd", [])
			ts.merge(d.get("ts", {}), true); IV = d.get("IV", IV); UP = d.get("UP", UP)
			streak = int(d.get("streak", 0)); dl = int(d.get("dl", -1000)); wheel_day = int(d.get("wheel_day", -1000))
			pet_o = d.get("pet_o", pet_o); pet_s = int(d.get("pet_s", -1)); wk = d.get("wk", {}); bsf = d.get("bsf", bsf)
			ms = d.get("ms", []); top = d.get("top", []); pname = str(d.get("pname", "Player"))
			sown = d.get("sown", sown); seq = d.get("seq", seq); evo = int(d.get("evo", 0)); evw = int(d.get("evw", 0)); ev_id = str(d.get("ev_id", ""))
			lang_pref = str(d.get("lang_pref", "")); vol_sfx = float(d.get("vol_sfx", 1.0)); vib = bool(d.get("vib", true)); mus = bool(d.get("mus", true)); gq = int(d.get("gq", auto_gq()))
			uid = str(d.get("uid", "")); ent_premium = bool(d.get("ep", false)); ent_noads = bool(d.get("en", false)); ecl = d.get("ecl", []); fd = d.get("fd", fd); wb = d.get("wb", wb); gp = int(d.get("gp", 0)); whx = int(d.get("whx", 0)); obd = int(d.get("obd", 0)); useen = d.get("useen", [])
	ecl = _ints(ecl); fd = _ints(fd); wb = _ints(wb)
	if uid == "":
		uid = "u" + str(randi() % 100000000).pad_zeros(8) + str(Time.get_ticks_usec() % 100000)
	if pname == "Player":
		pname = "Oyuncu" + str(100 + randi() % 900)
	have = _ints(have); bg = _ints(bg); gd = _ints(gd); ts = _ints(ts); IV = _ints(IV); UP = _ints(UP)
	sown = _ints(sown); seq = _ints(seq); pet_o = _ints(pet_o); wk = _ints(wk); bsf = _ints(bsf); ms = _ints(ms); top = _ints(top)
	while ms.size() < 3:
		ms.append(new_mission())
	if not bg.has("wel"):
		badge_check()

func _ints(x):
	if x is float and x == floor(x):
		return int(x)
	if x is Array:
		var a: Array = []
		for v in x:
			a.append(_ints(v))
		return a
	if x is Dictionary:
		var d: Dictionary = {}
		for k in x:
			d[k] = _ints(x[k])
		return d
	return x

func reset_all() -> void:
	var lp := lang_pref
	bank = 0; gems = 0; best = 0; sel = 0; have = [1, 0, 0, 0, 0, 0, 0, 0]; xp = 0; bg = []; gd = []
	ts = {"tc": 0, "tm": 0, "tr": 0, "bd": 0, "tj": 0, "tp": 0}; IV = [0, 0]; UP = [0, 0]; streak = 0; dl = -1000; wheel_day = -1000
	pet_o = [0, 0, 0]; pet_s = -1; wk = {}; bsf = [0, 0, 0, 0, 0, 0, 0, 0]; ms = []; top = []; lang_pref = lp
	ent_premium = false; ent_noads = false; ecl = []; fd = {"d": -1, "n": 0}; wb = {"w": -1, "s": 0}; gp = 0; whx = 0
	sown = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]; seq = [0, 0, 0, 0, 0, 0, 0, 0]; evo = 0; evw = 0; ev_id = ""
	while ms.size() < 3:
		ms.append(new_mission())
	badge_check()
	save()

# ---------------- seviye / XP ----------------
func ulv() -> int:
	return lv_of(xp) + 1

func unlocked(key: String) -> bool:
	return ulv() >= int(Data.UNL.get(key, 1))

func lv_of(x: int) -> int:
	var l := 0
	while l < 9 and x >= Data.LX[l + 1]:
		l += 1
	return l

func lv_name(l: int) -> String:
	return Data.LV[l][1 if lang == "en" else 0]

func add_xp(n: int) -> void:
	var a := lv_of(xp)
	xp += n
	var b := lv_of(xp)
	for l in range(a + 1, b + 1):
		var c := 25 * l
		var gm := int(ceil((l - 2) / 2.0)) if l >= 3 else 0
		bank += c
		gems += gm
		toast(T("SEVİYE ATLADIN! Sv ", "LEVEL UP! Lv ") + str(l + 1) + " • " + lv_name(l), T("Ödül: +", "Reward: +") + str(c) + (" + " + str(gm) + T(" elmas", " gems") if gm > 0 else ""), "#4a148c")

# ---------------- rozetler / hedefler ----------------
func stat(key: String, dist_now: float = 0.0) -> int:
	match key:
		"one": return 1
		"tr": return ts.tr
		"best": return best
		"tc": return ts.tc
		"bd": return ts.bd
		"tj": return ts.tj
		"tp": return ts.tp
		"tm": return ts.tm
		"str": return streak
		"have": return have.count(1)
		"sk": return sown.count(1)
		"lv": return lv_of(xp)
		"dv": return int(maxf(float(ts.bd), dist_now))
	if key.begins_with("f"):
		return int(bsf[int(key.substr(1))])
	return 0

func badge_check() -> void:
	for b in Data.BADGES:
		if bg.has(b[0]) or stat(b[6]) < b[5]:
			continue
		bg.append(b[0])
		var tr_: int = b[7]
		add_xp(Data.TIERX[tr_])
		if tr_ == 2:
			gems += 1
		bank += Data.TIERR[tr_]
		toast(T("ROZET: ", "BADGE: ") + b[2 if lang == "en" else 1], b[4 if lang == "en" else 3] + "  +" + str(Data.TIERX[tr_]) + " XP · +" + str(Data.TIERR[tr_]) + T(" altın", " coins"), "#37474f")
	save()

func goal_check(dist_now: float = 0.0) -> void:
	for q in Data.GOALS:
		if gd.has(q[0]) or stat(q[4], dist_now) < q[3]:
			continue
		gd.append(q[0])
		bank += q[5]
		gems += q[6]
		toast(T("Hedef tamam! ", "Goal complete! "), "+" + str(q[5]) + T(" altın", " coins") if q[5] > 0 else "+" + str(q[6]) + T(" elmas", " gems"), "#00695c")

# ---------------- kosu gorevleri ----------------
func new_mission(excl: Array = []) -> Dictionary:
	var ks := []
	for k in Data.POOL.keys():
		if not excl.has(k):
			ks.append(k)
	var k: String = ks[randi() % ks.size()]
	var i := randi() % 3
	return {"k": k, "n": Data.POOL[k][2][i], "r": Data.POOL[k][3] + i * 10}

func mission_text(m: Dictionary) -> String:
	return Data.POOL[m.k][1 if lang == "en" else 0].replace("{n}", str(m.n))

# ---------------- haftalik gorevler ----------------
func wk_sync() -> void:
	if int(wk.get("w", -1)) != week_key():
		wk = {"w": week_key(), "p": {"m": 0, "c": 0, "n": 0, "r": 0, "j": 0, "b": 0}, "d": [0, 0, 0], "all": 0}

func wk_tasks() -> Array:
	var w := week_key()
	return [w % 6, (w + 2) % 6, (w + 4) % 6]

func wk_check() -> void:
	wk_sync()
	var tl := wk_tasks()
	for i in 3:
		var t: Array = Data.WTK[tl[i]]
		if int(wk.d[i]) == 0 and int(wk.p[t[0]]) >= t[1]:
			wk.d[i] = 1
			if t[4] == "c":
				bank += t[5]
			else:
				gems += t[5]
			toast(T("Haftalık görev tamam!", "Weekly task done!"), "+" + str(t[5]) + (T(" altın", " coins") if t[4] == "c" else T(" elmas", " gems")), "#1b5e20")
	if int(wk.all) == 0 and wk.d.count(1) == 3:
		wk.all = 1
		gems += 2
		pet_give(2)
		toast(T("Tüm haftalık görevler!", "All weekly tasks!"), "+2 " + T("elmas", "gems"), "#1b5e20")

# ---------------- gunluk odul / cark / yoldas ----------------
func daily_reward() -> int:
	var k := day_key()
	if dl == k:
		return 0
	return 20 + 10 * ((streak if dl == k - 1 else 0) % 7)

func claim_daily() -> void:
	var r := daily_reward()
	if r <= 0:
		return
	var k := day_key()
	streak = streak + 1 if dl == k - 1 else 1
	dl = k
	bank += r
	if ent_premium:
		gems += 1
	if streak % 7 == 0:
		gems += 1
		pet_give(0)
		toast(T("7 günlük seri!", "7-day streak!"), "+1 " + T("elmas", "gem"), "#006064")
	badge_check()
	save()

func wheel_free() -> bool:
	return wheel_day != day_key()

func wheel_pick() -> int:
	var tot := 0
	for w in Data.WWT:
		tot += w
	var r := randf() * tot
	for i in 8:
		r -= Data.WWT[i]
		if r <= 0.0:
			return i
	return 0

func wheel_apply(i: int) -> String:
	var s: Array = Data.WSEG[i]
	var txt := ""
	match s[0]:
		"c":
			bank += s[1]; txt = "+" + str(s[1]) + T(" altın", " coins")
		"g":
			gems += s[1]; txt = "+" + str(s[1]) + T(" elmas", " gems")
		"s":
			IV[0] += 1; txt = T("+1 Kalkan", "+1 Shield")
		"m":
			IV[1] += 1; txt = T("+1 Mıknatıs", "+1 Magnet")
		_:
			var f := -1
			for x in 3:
				if int(pet_o[x]) == 0:
					f = x
					break
			if f < 0:
				gems += 3; txt = "+3 " + T("elmas", "gems")
			else:
				pet_o[f] = 1
				if pet_s < 0:
					pet_s = f
				txt = T("Yoldaş: ", "Companion: ") + Data.PETN[f][1 if lang == "en" else 0]
	save()
	return txt

func pet_give(i: int) -> void:
	if i < 0 or int(pet_o[i]) == 1:
		return
	pet_o[i] = 1
	if pet_s < 0:
		pet_s = i
	toast(T("Yeni yoldaş: ", "New companion: ") + Data.PETN[i][1 if lang == "en" else 0] + "!", Data.PETD[i][1 if lang == "en" else 0], "#ad1457")

# ---------------- koşu sonu ----------------
func run_over(r: Dictionary) -> void:
	var dc: int = r.coins
	bank += dc + (int(floor(dc * 0.25)) if ent_premium else 0)
	ts.tc += dc
	var rv: bool = r.get("rv", false)
	var prev: int = int(r.get("prev", 0))
	if not rv:
		ts.tr += 1
	ts.bd = maxi(ts.bd, int(r.dist))
	# kosu gorevleri
	var t := {"coin": r.coins, "dist": int(r.dist), "jump": r.jumps, "slide": r.slides, "pu": r.pu}
	var done: Array = []
	for i in 3:
		var m: Dictionary = ms[i]
		if t[m.k] >= m.n:
			bank += m.r
			ts.tm += 1
			done.append(m.r)
			var ex := []
			for x in ms:
				ex.append(x.k)
			ms[i] = new_mission(ex)
	r["missions_done"] = done
	goal_check(float(r.dist))
	# haftalik
	wk_sync()
	var p: Dictionary = wk.p
	p.m = int(p.m) + int(r.dist)
	p.c = int(p.c) + r.coins
	p.n = int(p.n) + r.nm
	p.j = int(p.j) + r.jumps
	p.r = int(p.r) + 1
	p.b = maxi(int(p.b), int(r.dist))
	wk_check()
	var s: int = r.score
	if s > best:
		best = s
	top.append({"n": pname, "s": s, "d": int(r.dist)})
	top.sort_custom(func(a, b): return a.s > b.s)
	top = top.slice(0, 10)
	# XP
	var tot := int(floor(maxf(s - prev, 0) / 25.0)) + (0 if rv else 5)
	ts.tj += r.jumps
	ts.tp += r.pu
	bsf[r.sel] = maxi(int(bsf[r.sel]), s)
	add_xp(tot)
	r["xp"] = tot
	badge_check()
	save()


# ---------------- kostum + yilbasi etkinligi ----------------
func skin_buy(k: int, j: int) -> String:
	var id := k * 2 + j
	if int(sown[id]) == 1:
		seq[k] = 0 if int(seq[k]) == j + 1 else j + 1
		save()
		return ""
	if int(have[k]) == 0:
		return T("Önce meyveyi aç", "Unlock the fruit first")
	var cg: int = Skins.SKP[j][0]
	var gm: int = Skins.SKP[j][1]
	if cg > 0:
		if bank < cg:
			return T("Yeterli altın yok", "Not enough coins")
		bank -= cg
	else:
		if gems < gm:
			return T("Yeterli elmas yok", "Not enough gems")
		gems -= gm
	sown[id] = 1
	seq[k] = j + 1
	badge_check()
	save()
	return "ok"

func ev_now() -> Dictionary:
	if ev_off:
		return {}
	var dt := Time.get_date_dict_from_system()
	var md: int = int(dt.month) * 100 + int(dt.day)
	if not (ev_force or md >= 1220 or md <= 120):
		return {}
	var yr: int = int(dt.year) + (1 if md >= 1220 else 0)
	var end := Time.get_unix_time_from_datetime_dict({"year": yr, "month": 1, "day": 20, "hour": 23, "minute": 59, "second": 59})
	var left := int(ceil((float(end) - Time.get_unix_time_from_system()) / 86400.0))
	return {"id": "ny" + str(yr), "yr": yr, "left": maxi(left, 1)}

func ev_on() -> bool:
	return not ev_now().is_empty()

func ev_gift() -> void:
	var e := ev_now()
	if e.is_empty() or ev_id == e.id:
		return
	ev_id = e.id
	bank += 100
	toast(T("HOŞ GELDİN ", "WELCOME ") + str(e.yr) + "!", "+100 " + T("altın", "coins"), "#c62828")
	save()

func ev_buy(i: int) -> String:
	if (evo >> i) & 1 == 1:
		evw = evw ^ (1 << i)
		save()
		return ""
	var it: Array = Skins.EVI[i]
	if it[3] > 0:
		if gems < it[3]:
			return T("Yeterli elmas yok", "Not enough gems")
		gems -= it[3]
	else:
		if bank < it[2]:
			return T("Yeterli altın yok", "Not enough coins")
		bank -= it[2]
	evo = evo | (1 << i)
	evw = evw | (1 << i)
	save()
	return "ok"


# ---------------- satin alma / yetkiler ----------------
func grant_iap(id: String, tid: String) -> void:
	if id == "premium_chef" or id == "remove_ads":
		if id == "premium_chef":
			ent_premium = true
			if not ecl.has("premium_start"):
				ecl.append("premium_start")
				bank += 500
				gems += 20
				toast(T("Premium Şef!", "Premium Chef!"), "+500 " + T("altın", "coins") + " + 20 " + T("elmas", "gems"), "#f57f17")
		ent_noads = true
	elif Cfg.GEMQ.has(id):
		var k := "t" + tid
		if tid != "" and ecl.has(k):
			return
		if tid != "":
			ecl.append(k)
		if ecl.size() > 200:
			ecl = ecl.slice(-100)
		gems += int(Cfg.GEMQ[id])
		toast(T("Satın alma tamam!", "Purchase complete!"), "+" + str(Cfg.GEMQ[id]) + T(" elmas", " gems"), "#00695c")
	badge_check()
	save()

func wh_left() -> int:
	return maxi(0, 3 - whx) if wheel_day == day_key() else 0

func ad_coins_left() -> int:
	var d := day_key()
	if int(fd.d) != d:
		return Cfg.AD_COINS_PER_DAY
	return maxi(0, Cfg.AD_COINS_PER_DAY - int(fd.n))

func ad_coins_claim() -> void:
	var d := day_key()
	if int(fd.d) != d:
		fd = {"d": d, "n": 0}
	fd.n = int(fd.n) + 1
	bank += Cfg.AD_COINS
	toast("+" + str(Cfg.AD_COINS) + " " + T("altın", "coins"), T("İzlediğin için teşekkürler!", "Thanks for watching!"), "#1b5e20")
	save()
