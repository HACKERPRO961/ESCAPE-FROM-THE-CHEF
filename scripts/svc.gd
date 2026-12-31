class_name Svc
extends RefCounted
# Servis katmani: reklam, satin alma, Firebase skor tablosu. Eklentiler yoksa (masaustu/test) sorunsuz calisir.

var m
var plat := "desktop"
var admob = null
var billing = null
var gpx = null
var notif = null
var fake_ads := false
var fake_iap := false
var last_inter := -9999.0
var busy := false
var lb_url := Cfg.LB_URL
var lb_tab := 1            # 0 cihaz, 1 dunya, 2 haftalik
var lb_data: Array = []
var lb_loading := false
var lb_err := ""
var note_cb := Callable()

func _init(main_ref) -> void:
	m = main_ref
	if OS.has_feature("web"):
		plat = "web"
		lb_url = ""
	elif OS.has_feature("android"):
		plat = "android"
	var ua := OS.get_cmdline_user_args()
	fake_ads = ua.has("--fakeads")
	fake_iap = ua.has("--fakeiap")
	for a in ua:
		if a.begins_with("--lburl="):
			lb_url = a.substr(8)
	_load_adapters()

func T(tr: String, en: String) -> String:
	return m.T(tr, en)

func note(s: String) -> void:
	m.scr.note(s)

func _load_adapters() -> void:
	if plat == "android" and Guard.safe:
		return   # onceki acilis coktu: eklentiler bu acilista yuklenmez (Ayarlar'dan tekrar denenebilir)
	if plat == "android":
		if (Engine.has_singleton("PoingGodotAdMob") or ResourceLoader.exists("res://addons/admob/plugin.cfg") or FileAccess.file_exists("res://addons/admob/plugin.cfg")) and FileAccess.file_exists("res://scripts/adapters/admob_adapter.adp"):
			# eklenti siniflarina bagli oldugu icin calisma zamaninda derlenir (eklenti yokken proje hatasiz acilir)
			Guard.begin("eklenti:admob")
			var sc := GDScript.new()
			sc.source_code = FileAccess.get_file_as_string("res://scripts/adapters/admob_adapter.adp")
			if sc.reload() == OK:
				admob = sc.new()
				admob.setup(self)
		if (Engine.has_singleton("GodotGooglePlayBilling") or ResourceLoader.exists("res://addons/GodotGooglePlayBilling/BillingClient.gd")) and ResourceLoader.exists("res://scripts/adapters/billing_adapter.gd"):
			Guard.begin("eklenti:billing")
			billing = load("res://scripts/adapters/billing_adapter.gd").new()
			billing.setup(self)
		if Engine.has_singleton("NotificationScheduler") or ResourceLoader.exists("res://addons/NotificationSchedulerPlugin/export_plugin.gd") or ClassDB.class_exists("NotificationScheduler"):
			Guard.begin("eklenti:bildirim")
			var nc := GDScript.new()
			nc.source_code = FileAccess.get_file_as_string("res://scripts/adapters/notify_adapter.adp")
			if nc.reload() == OK:
				notif = nc.new()
				notif.setup(self)
		Guard.begin("calisiyor")
	elif plat == "web":
		gpx = load("res://scripts/adapters/gamepix_adapter.gd").new()
		gpx.setup(self)

# ------------------------------------------------------------ reklam
func is_gpx() -> bool:
	return plat == "web"

func ads_on() -> bool:
	return fake_ads or admob != null or gpx != null

func adnote_none() -> void:
	note(T("Şu an reklam yok, birazdan dene", "No ad available right now, try again soon"))

# Odullu reklam: izlenirse ok cagrilir
func reward(ok: Callable) -> void:
	if busy:
		return
	if fake_ads:
		busy = true
		m.get_tree().create_timer(0.8).timeout.connect(func():
			busy = false
			ok.call())
		return
	var ad = admob if admob != null else gpx
	if ad == null:
		note(T("Reklamlar mobil uygulamada", "Ads are in the mobile app"))
		return
	busy = true
	ad.reward(func():
		busy = false
		ok.call(),
		func(msg: String):
		busy = false
		if msg == "skip":
			note(T("Ödül için reklamı sonuna kadar izle", "Watch the whole ad to get the reward"))
		elif msg != "":
			note(msg)
		else:
			adnote_none())

# Gecis reklami: her 3. kosuda, 90 sn arayla, reklamsizlar haric. Bitince done cagrilir
func inter(done: Callable, runs: int) -> void:
	var P: Profile = m.P
	var now := Time.get_ticks_msec() / 1000.0
	if P.ent_noads or P.ent_premium or runs < 3 or runs % Cfg.INTER_EVERY != 0 or now - last_inter < Cfg.INTER_MIN_GAP or busy:
		done.call()
		return
	if fake_ads:
		last_inter = now
		done.call()
		return
	var ad = admob if admob != null else gpx
	if ad == null:
		done.call()
		return
	last_inter = now
	busy = true
	ad.inter(func():
		busy = false
		done.call())

# ------------------------------------------------------------ satin alma
func price(key: String) -> String:
	if billing != null:
		var p: String = billing.price(Cfg.PID[key])
		if p != "":
			return p
	return Cfg.PRICE[key]

func buy(key: String) -> void:
	var id: String = Cfg.PID[key]
	if fake_iap:
		m.P.grant_iap(id, str(Time.get_ticks_usec()))
		m.snd(700, 0.3, "tri", 0.1, 500)
		return
	if billing == null:
		note(T("Satın alma Google Play uygulamasında çalışır", "Purchases work in the Google Play app"))
		return
	billing.buy(id)

func restore(manual: bool) -> void:
	if fake_iap:
		if manual:
			note(T("Satın alımlar geri yüklendi", "Purchases restored"))
		return
	if billing == null:
		if manual:
			note(T("Google Play uygulamasında kullanılabilir", "Available in the Google Play app"))
		return
	billing.restore(manual)

# adaptorlerden gelir
func purchased(id: String, token: String) -> void:
	m.P.grant_iap(id, token)
	m.snd(700, 0.3, "tri", 0.1, 500)

# ------------------------------------------------------------ Firebase REST
func lb_on() -> bool:
	return lb_url != ""

func _http(method: int, path: String, body: String, cb: Callable) -> void:
	var h := HTTPRequest.new()
	h.timeout = 8.0
	m.add_child(h)
	h.request_completed.connect(func(result: int, code: int, _hd: PackedStringArray, bytes: PackedByteArray):
		h.queue_free()
		cb.call(result == HTTPRequest.RESULT_SUCCESS and code >= 200 and code < 300, bytes.get_string_from_utf8()))
	var err := h.request(lb_url + path, ["Content-Type: application/json"], method, body)
	if err != OK:
		h.queue_free()
		cb.call(false, "")

func clean_name(n: String) -> String:
	var l := ""
	for ch in n.to_lower():
		if (ch >= "a" and ch <= "z") or "çğıöşü".contains(ch):
			l += ch
	for w in Cfg.BADW:
		if l.contains(w):
			return "Oyuncu" + str(100 + randi() % 900)
	return n

func lb_post(v: int) -> void:
	if not lb_on():
		return
	var P: Profile = m.P
	_http(HTTPClient.METHOD_PUT, "/scores/" + P.uid + ".json", JSON.stringify({"n": P.pname, "s": v, "t": Time.get_unix_time_from_system() * 1000.0}), func(ok: bool, _b: String):
		if ok:
			P.gp = v
			P.save()
			if m.st == "lb" and lb_tab == 1:
				lb_get())

func lb_sync(force: bool = false) -> void:
	var P: Profile = m.P
	if not lb_on() or P.best <= 0:
		return
	if force or P.best > P.gp:
		lb_post(P.best)

func wk_post(s: int) -> void:
	var P: Profile = m.P
	if not lb_on():
		return
	var w := P.week_key()
	if int(P.wb.w) != w:
		P.wb = {"w": w, "s": 0}
	if s <= int(P.wb.s):
		return
	P.wb.s = s
	P.save()
	_http(HTTPClient.METHOD_PUT, "/weekly/" + str(w) + "/" + P.uid + ".json", JSON.stringify({"n": P.pname, "s": s, "t": Time.get_unix_time_from_system() * 1000.0}), func(_ok: bool, _b: String): pass)

func lb_get() -> void:
	if not lb_on() or lb_tab == 0:
		return
	var P: Profile = m.P
	lb_loading = true
	lb_err = ""
	lb_data = []
	var path := ("/weekly/" + str(P.week_key()) if lb_tab == 2 else "/scores") + ".json?orderBy=%22s%22&limitToLast=20"
	_http(HTTPClient.METHOD_GET, path, "", func(ok: bool, body: String):
		lb_loading = false
		if not ok:
			lb_err = "net"
			return
		var d = JSON.parse_string(body)
		if d is Dictionary and d.has("error"):
			lb_err = str(d.error).substr(0, 70)
			return
		var out: Array = []
		if d is Dictionary:
			for k in d:
				var v = d[k]
				if v is Dictionary and (v.get("s") is float or v.get("s") is int):
					out.append({"n": str(v.get("n", "?")).substr(0, 12), "s": int(v.s), "me": k == P.uid})
		out.sort_custom(func(a, b): return a.s > b.s)
		lb_data = out)

func lb_fetch() -> void:
	if not lb_on():
		return
	lb_sync()
	lb_get()

# gecen haftanin 1.'sine 3 elmas
func wk_reward() -> void:
	var P: Profile = m.P
	if not lb_on():
		return
	var pw := P.week_key() - 1
	var id := "w" + str(pw)
	if P.ecl.has(id):
		return
	_http(HTTPClient.METHOD_GET, "/weekly/" + str(pw) + ".json?orderBy=%22s%22&limitToLast=1", "", func(ok: bool, body: String):
		if not ok:
			return
		var d = JSON.parse_string(body)
		if not (d is Dictionary) or d.has("error"):
			return
		P.ecl.append(id)
		if d.has(P.uid):
			P.gems += 3
			P.toast(T("Haftalık sıralama #1!", "Weekly rank #1!"), T("Ödül: +3 elmas", "Reward: +3 gems"), "#e65100")
		P.save())

func wipe() -> void:
	var P: Profile = m.P
	if not lb_on():
		return
	var w := P.week_key()
	for path in ["/scores/" + P.uid + ".json", "/weekly/" + str(w) + "/" + P.uid + ".json", "/weekly/" + str(w - 1) + "/" + P.uid + ".json"]:
		_http(HTTPClient.METHOD_DELETE, path, "", func(_ok: bool, _b: String): pass)

# ------------------------------------------------------------ bildirim
func notif_ask() -> void:
	if notif != null:
		notif.ask_perm()
	elif OS.get_cmdline_user_args().has("--log"):
		print("[notif] izin istendi")

func notif_schedule() -> void:
	var tt := T("Şef seni bekliyor!", "The chef is waiting!")
	var bb := T("Günlük ödülün ve şans çarkın hazır! Şef seni bekliyor.", "Your daily reward and lucky wheel are ready! The chef is waiting.")
	if notif != null:
		notif.cancel()
		notif.schedule(tt, bb, 20 * 3600)
	elif OS.get_cmdline_user_args().has("--log"):
		print("[notif] planlandi 20 saat sonra: ", bb)

func notif_cancel() -> void:
	if notif != null:
		notif.cancel()
