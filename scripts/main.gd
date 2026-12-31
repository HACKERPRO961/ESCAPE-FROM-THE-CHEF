extends Node2D
# Escape From The Chef - Godot portu, 1. asama: cekirdek oynanis (mutfak engelleri)

const CX := Gfx.CX
const GY := Gfx.GY
const LW := Gfx.LW

var lang := "en"
var st := "menu"          # menu | play | over
var P: Profile
var scr: Screens
var S: Svc
var rv := false
var dbl := false
var bk := 0
var bk_score := 0
var sel: int:
	get: return P.sel
	set(v): P.sel = v
var best: int:
	get: return P.best
	set(v): P.best = v
var bank: int:
	get: return P.bank
	set(v): P.bank = v
var logo: Texture2D
var cj := 0
var cs3 := 0
var cp := 0
var toast_t := 0.0
var gift_done := false
var guide: Guide
var music: Music
var paused := false
var tut := {"on": false, "s": 0, "c": 0, "t": 0.0, "sp": false, "g0": 0, "ph": "play", "lc": 0, "rc": 0, "o": null}
var gpx_started := false
var notif_cleared := false
var _fpslog := OS.get_cmdline_user_args().has("--fps")
var _prof := OS.get_cmdline_user_args().has("--prof")
var _pa := {"world": 0, "objs": 0, "actors": 0, "ui": 0, "n": 0}
var _pt := 0.0
var floor_n: FloorNode
var hud_n: HudNode
var ev_n: EvNode
var chef_l: ChefLayer
var _off := Vector2.ZERO
var _fpst := -1
var rec_n := 0
var promo := OS.get_cmdline_user_args().has("--promo")
var _ema := 0.016
var _slow := 0.0
var _lowres := false
var rinfo: Dictionary = {}
const GALLERY := true
const MENU_ST := ["menu", "select", "shop", "goals", "badges", "prof", "hub", "set", "lb", "cos", "prem"]

# kosu durumu
var d := 0.0
const SP0 := 17.0
var sp := 17.0
var lane := 0
var px := 0.0
var cx := 0.0
var jy := 0.0
var vy := 0.0
var sl := 0.0
var hits := 0
var ht := 0.0
var coins := 0
var obs: Array = []
var cos_: Array = []
var nx := 20.0
var t := 0.0
var run := 0.0
var shake := 0.0
var fl := 0.0
var cz := 0.0
var msg := ""
var msgT := 0.0
var cd := 0.0
var shd := 0.0
var mag := 0.0
var x2 := 0.0
var stuck := false
var stuckT := 0.0
var stuckN := 0
var stuck_o: Dictionary = {}
var fall := 0.0
var cl := 0
var xs := 0.0
var cmb := 0
var mu := 1
var bo := 0
var nb := 0
var nmc := 0
var nm := 0
var ov := 0.0
var cause := ""
var zn := 0
var zt := 0.0
var stp := 0
var dt2 := 0.0
var lct := -9.0
var lpl := 9
var rec := false
var parts: Array = []
var pops: Array = []
var hint_t := 0.0
var ice := 0.0
var blind := 0.0
var splat := 0.0
var sticky := 0.0
var rev := 0.0
var kn: Array = []
var kt := 8.0
var gold := 0.0
var gi := 0
var gv := 0
var vi := 0
var swipe := {"on": false, "x": 0.0, "y": 0.0, "done": false}

# test araclari
var args := {}
var test_t := 0.0
var bot := false
var god := false
var shot_path := ""
var shot_at := 3.0
var log_t := 0.0

var snd_cache := {}
var snd_pool: Array = []
var snd_i := 0
var muted := false

func snd(freq: float, dur: float, wave: String = "sine", vol: float = 0.1, slide: float = 0.0) -> void:
	if muted or snd_pool.is_empty():
		return
	var key := "%d_%d_%s_%d_%d" % [int(freq), int(dur * 1000.0), wave, int(vol * 100.0), int(slide)]
	var w: AudioStreamWAV
	if snd_cache.has(key):
		w = snd_cache[key]
	else:
		var rate := 22050
		var n := int(rate * dur)
		var pb := PackedByteArray()
		pb.resize(n * 2)
		var ph := 0.0
		for i in n:
			var k := float(i) / float(n)
			ph += TAU * (freq + slide * k) / float(rate)
			var v := 0.0
			match wave:
				"square": v = 1.0 if sin(ph) >= 0.0 else -1.0
				"saw": v = fmod(ph / TAU, 1.0) * 2.0 - 1.0
				"tri": v = absf(fmod(ph / TAU, 1.0) * 4.0 - 2.0) - 1.0
				_: v = sin(ph)
			var env := pow(1.0 - k, 1.5) * minf(1.0, float(i) / 60.0)
			pb.encode_s16(i * 2, int(clampf(v * env * vol * 3.0, -1.0, 1.0) * 32767.0))
		w = AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = rate
		w.stereo = false
		pb.resize((n + 16) * 2)   # sonda guvenlik payi: karistirici interpolasyonda tampon disina okumasin
		w.data = pb
		snd_cache[key] = w
	var pl: AudioStreamPlayer = snd_pool[snd_i]
	snd_i = (snd_i + 1) % snd_pool.size()
	if P.vol_sfx <= 0.0:
		return
	pl.stop()   # calarken stream degistirmek Android ses is parcaciginda cokme riski
	pl.stream = w
	pl.volume_db = linear_to_db(maxf(P.vol_sfx, 0.0001))
	pl.play()

func T(tr: String, en: String) -> String:
	return tr if lang == "tr" else en

func _ready() -> void:
	Guard.check()
	Guard.begin("boot")
	randomize()
	for i in 8:
		var ap := AudioStreamPlayer.new()
		add_child(ap)
		snd_pool.append(ap)
	muted = OS.has_feature("headless") or args.has("mute")
	P = Profile.new()
	lang = "tr" if OS.get_locale_language() == "tr" else "en"
	for a0 in OS.get_cmdline_user_args():
		if a0.begins_with("--lang="):
			lang = a0.substr(7)
	P.lang = lang
	Profile.ev_force = OS.get_cmdline_user_args().has("--evt")
	Profile.ev_off = OS.get_cmdline_user_args().has("--noevt")
	P.load_data()
	floor_n = FloorNode.new()
	add_child(floor_n)
	World.use_floor_node = not OS.get_cmdline_user_args().has("--nofloor")
	floor_n.visible = World.use_floor_node
	Props.atlas = PropAtlas.new()
	add_child(Props.atlas)
	chef_l = ChefLayer.new()
	add_child(chef_l)
	ev_n = EvNode.new()
	ev_n.m = self
	add_child(ev_n)
	hud_n = HudNode.new()
	hud_n.m = self
	add_child(hud_n)
	Guard.begin("ekranlar")
	scr = Screens.new(self)
	guide = Guide.new(self)
	Guard.begin("muzik")
	music = Music.new()
	add_child(music)
	music.set_enabled(P.mus and not muted)
	Guard.begin("servisler")
	S = Svc.new(self)
	Guard.begin("oyun")
	if Guard.crashed != "":
		scr.note("Önceki açılış çöktü (" + Guard.crashed + "). Güvenli mod: eklentiler kapalı.")
	apply_quality()
	if OS.has_feature("web"):
		lang = "en"   # GamePix: varsayilan dil Ingilizce
	if P.lang_pref != "" and not OS.get_cmdline_user_args().has("--lang=" + lang):
		lang = P.lang_pref
		P.lang = lang
	var xargs: Array = Array(OS.get_cmdline_user_args())
	var sp := "/sdcard/Android/data/com.eren.escapefromthechef/files/stress.txt"   # sadece debug APK'da: CI stres testi
	if OS.is_debug_build() and OS.get_name() == "Android" and FileAccess.file_exists(sp):
		xargs.append_array(FileAccess.get_file_as_string(sp).strip_edges().split(","))
	for a in xargs:
		var kv: PackedStringArray = String(a).trim_prefix("--").split("=")
		args[kv[0]] = kv[1] if kv.size() > 1 else "1"
	if args.has("lang"):
		lang = args["lang"]
	P.lang = lang
	if ResourceLoader.exists("res://assets/logo.png"):
		logo = load("res://assets/logo.png")
	new_game_state()
	if args.has("sel"):
		sel = int(args["sel"])
	if args.has("speed"):
		Engine.time_scale = float(args["speed"])
	bot = args.has("bot")
	god = args.has("god")
	if args.has("toast"):
		P.toast(T("ROZET AÇILDI!", "BADGE UNLOCKED!"), "+50 " + T("altın", "coins"), "#6a1b9a")
		P.toast(T("GÖREV TAMAM! +20", "MISSION DONE! +20"), "", "#0277bd")
		scr.note(T("Bildirim izni istendi", "Notification permission requested"))
	shot_path = args.get("shot", "")
	shot_at = float(args.get("at", "3.0"))
	var s0: String = args.get("state", "menu")
	if s0 == "play":
		start_run()
		if args.has("d"):
			d = float(args["d"])
		cd = 0.0
	elif s0 == "gallery":
		st = "gallery"
	elif s0 in MENU_ST and s0 != "menu":
		st = s0
		scr.hubT = int(args.get("hub", "0"))
		scr.bpg = int(args.get("bpg", "0"))
		scr.gpg = int(args.get("gpg", "0"))
		scr.view = int(args.get("view", "0"))
		scr.cview = scr.view
		scr.cprev = int(args.get("cprev", "0"))
		if args.has("bank"):
			P.bank = int(args["bank"])
		if args.has("gems"):
			P.gems = int(args["gems"])
	elif s0 == "over":
		start_run()
		cd = 0.0
		d = float(args.get("d", "420"))
		coins = 37
		cause = "eaten"
		over("eaten")

	if s0 == "menu" and P.obd == 0 and not args.has("noob"):
		guide.ob_start()
	elif args.has("tour"):
		guide.tour_start()
	elif args.has("tut"):
		guide.tut_start()
	if args.has("paused") and st == "play":
		paused = true
	if args.has("on"):
		for id in String(args["on"]).split(","):
			scr.on(id)

func _gallery() -> void:
	Gfx.rect(self, 0, 0, Gfx.W, Gfx.H, Color(0.55, 0.45, 0.38))
	var pg := int(args.get("gpg", "0"))
	var items := ["fridge", "pot", "shelf", "oil", "special", "roll", "iceblock", "ice", "table", "cart", "flour", "oven", "hang", "mouse", "sauce", "dough", "snowball", "chair", "vent", "gap"]
	var per := 6
	for k in per:
		var i := pg * per + k
		if i >= items.size():
			break
		var cx := 120.0 + (k % 2) * 240.0
		var cy := 270.0 + (k / 2) * 250.0
		var o := {"t": items[i], "l": 0.0, "z": 0.0, "zi": int(args.get("zi", "0")), "rv": 8, "ph": 0.7, "jt": [0.2, 0.5, 0.8, 0.3, 0.6, 0.1, 0.9, 0.4, 0.7, 0.2, 0.5, 0.8, 0.3, 0.6, 0.1, 0.9, 0.4, 0.7, 0.2, 0.5]}
		set_meta("g", true)
		draw_set_transform(Vector2(cx - 240.0, cy - 640.0), 0.0, Vector2.ONE)
		Obs.draw(self, o, t)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		Gfx.text(self, items[i], cx, cy + 40, 14, Color.WHITE)

func vibrate(ms: int) -> void:
	if P.vib and (OS.has_feature("android") or OS.has_feature("ios")):
		Input.vibrate_handheld(ms)

func set_pause(on: bool) -> void:
	if on and (st != "play" or tut.on or cd > 0.0 and false):
		return
	paused = on
	music.set_duck(on)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		Guard.ok()
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		set_pause(true)
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if st == "play" and not tut.on:
			set_pause(not paused)
		elif st in MENU_ST and st != "menu":
			st = "menu"

func revive() -> void:
	st = "play"
	rv = true
	hits = 0; stuck = false; fl = 2.0; cd = 1.5; shd = 1.0; fall = 0.0; cause = ""
	obs = obs.filter(func(o): return o.z > 16.0)
	kn = []
	msg = T("Devam!", "Go!"); msgT = 1.2
	cz = 0.0

func apply_quality() -> void:
	var q: int = P.gq
	Chars.hq = q
	Gfx.low = q == 0

func _save() -> void:
	P.save()

func sc() -> int:
	return int(floor(d)) + coins * 10 + nb + bo

func ZN() -> int:
	return ((int(floor(d / 600.0)) % 4) + 4) % 4

func new_game_state() -> void:
	d = 0.0; sp = SP0; lane = 0; px = 0.0; cx = 0.0; jy = 0.0; vy = 0.0; sl = 0.0
	hits = 0; ht = 0.0; coins = 0; obs = []; cos_ = []; nx = 20.0; run = 0.0
	shake = 0.0; fl = 0.0; cz = 0.0; msg = ""; msgT = 0.0; cd = 0.0; shd = 0.0; mag = 0.0; x2 = 0.0
	stuck = false; stuckT = 0.0; stuckN = 0; stuck_o = {}; fall = 0.0; cl = 0; xs = 0.0
	cmb = 0; mu = 1; bo = 0; nb = 0; nmc = 0; nm = 0; ov = 0.0; cause = ""; zn = 0; zt = 0.0
	ice = 0.0; blind = 0.0; splat = 0.0; sticky = 0.0; rev = 0.0; kn = []; kt = 8.0; gold = 0.0; gi = 0; gv = 0; vi = 0
	cj = 0; cs3 = 0; cp = 0; rv = false; dbl = false; bk = 0; bk_score = 0; stp = 0; dt2 = 0.0; lct = -9.0; lpl = 9; rec = false; parts = []; pops = []; hint_t = 0.0

func start_run() -> void:
	new_game_state()
	if S != null and not notif_cleared:
		notif_cleared = true
		S.notif_cancel()
	if S != null and S.gpx != null and not gpx_started:
		gpx_started = true
		S.gpx.start()
	st = "play"
	cd = 2.4
	if sel == 4 or P.pet_s == 1:
		shd = 1.0
	if P.IV[0] > 0 and shd <= 0.0:
		P.IV[0] -= 1
		shd = 1.0
	if P.IV[1] > 0:
		P.IV[1] -= 1
		mag = 12.0
	if P.pet_s == 2:
		mag = maxf(mag, 6.0)
	P.save()

# ------------------------------------------------------------------ giris
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		var k: int = e.keycode
		if st == "ob" or st == "tour":
			if (k == KEY_ENTER or k == KEY_SPACE) and not scr.editing:
				guide.key_next()
		elif st == "menu":
			if k == KEY_ENTER or k == KEY_SPACE:
				scr.on("play")
		elif st in MENU_ST:
			if k == KEY_ESCAPE:
				st = "menu"
		elif st == "over":
			if k == KEY_ENTER or k == KEY_SPACE:
				start_run()
			elif k == KEY_ESCAPE:
				new_game_state(); st = "menu"
		elif st == "play":
			if k == KEY_P or k == KEY_ESCAPE:
				set_pause(not paused)
				return
			if paused:
				return
			if stuck:
				if k == KEY_SPACE or k == KEY_ENTER:
					spam()
				return
			if k == KEY_LEFT or k == KEY_A:
				act("L")
			elif k == KEY_RIGHT or k == KEY_D:
				act("R")
			elif k == KEY_UP or k == KEY_W or k == KEY_SPACE:
				act("U")
			elif k == KEY_DOWN or k == KEY_S:
				act("D")
	elif e is InputEventMouseButton and e.button_index == MouseButton.MOUSE_BUTTON_LEFT:
		var p: Vector2 = e.position
		if e.pressed:
			swipe = {"on": true, "x": p.x, "y": p.y, "done": false}
			if st == "play" and stuck:
				spam()
		else:
			if swipe.on and not swipe.done:
				tap(p)
			swipe.on = false
	elif e is InputEventMouseMotion and swipe.on and not swipe.done and st == "play" and not paused:
		var dx: float = e.position.x - swipe.x
		var dy: float = e.position.y - swipe.y
		if Vector2(dx, dy).length() > 28.0:
			swipe.done = true
			act(("R" if dx > 0 else "L") if absf(dx) > absf(dy) else ("U" if dy < 0 else "D"))

func inr(p: Vector2, x: float, y: float, w: float, h: float) -> bool:
	return p.x >= x and p.x <= x + w and p.y >= y and p.y <= y + h

func tap(p: Vector2) -> void:
	if st == "ob":
		guide.ob_tap(p)
	elif st == "tour":
		guide.tour_tap(p)
	elif st == "play" and paused:
		if inr(p, 110, 380, 260, 60):
			set_pause(false)
		elif inr(p, 110, 460, 260, 56):
			paused = false
			music.set_duck(false)
			new_game_state()
			st = "menu"
	elif st == "play" and tut.on:
		guide.tut_tap(p)
	elif st == "play" and inr(p, 218, 4, 64, 56):
		set_pause(true)
	elif st in MENU_ST:
		scr.tap(p)
	elif st == "over" and ov > 0.4:
		if not rv and inr(p, 60, 478, 360, 60):
			if P.ent_premium:
				revive()
			elif S.ads_on():
				S.reward(revive)
			elif P.bank >= Cfg.REVIVE_COST:
				P.bank -= Cfg.REVIVE_COST
				P.save()
				revive()
			else:
				scr.note(T("Yeterli altın yok", "Not enough coins"))
		elif not dbl and coins >= 10 and inr(p, 60, 408, 360, 44) and (P.ent_premium or S.ads_on()):
			if P.ent_premium:
				P.bank += coins
				dbl = true
				P.save()
				P.toast("x2 " + T("altın", "coins"), "+" + str(coins), "#1b5e20")
			elif S.ads_on():
				S.reward(func():
					P.bank += coins
					dbl = true
					P.save()
					P.toast("x2 " + T("altın", "coins"), "+" + str(coins), "#1b5e20"))
			else:
				scr.note(T("Reklamlar mobil uygulamada", "Ads are in the mobile app"))
		elif inr(p, 120, 560, 240, 60):
			S.inter(func(): start_run(), P.ts.tr)
		elif inr(p, 120, 640, 240, 60):
			S.inter(func():
				new_game_state()
				st = "menu", P.ts.tr)

func act(a: String) -> void:
	if st != "play" or stuck or cd > 0.0 or fall > 0.0:
		return
	if tut.on and guide.tut_frozen():
		return
	if sticky > 0.0 and (a == "U" or a == "D"):
		snd(120, 0.05, "square", 0.05)
		return
	if rev > 0.0 and (a == "L" or a == "R"):
		a = "R" if a == "L" else "L"
	if a == "L":
		lpl = lane; lct = t; lane = maxi(-1, lane - 1); snd(520, 0.05, "sine", 0.05)
		if tut.on and tut.s == 0 and tut.ph == "play" and lane != lpl:
			tut.lc += 1
	elif a == "R":
		lpl = lane; lct = t; lane = mini(1, lane + 1); snd(520, 0.05, "sine", 0.05)
		if tut.on and tut.s == 0 and tut.ph == "play" and lane != lpl:
			tut.rc += 1
	elif a == "U" and jy == 0.0 and vy == 0.0:
		snd(320, 0.18, "square", 0.05, 380)
		vy = 14.0 if sel == 3 else 11.5
		cj += 1
		burst(CX + px * LW, GY + 4, Color(0.84, 0.8, 0.78), 6, 0.5)
		sl = 0.0
	elif a == "D":
		if jy > 0.0:
			vy = -16.0
		else:
			sl = 1.15 if sel == 1 else 0.7
			cs3 += 1
			snd(260, 0.2, "saw", 0.04, -150)

func spam() -> void:
	burst(CX + px * LW, GY - 30, Color(0.77, 0.55, 0.31), 5)
	stuckN += 1
	shake = 0.12
	if stuckN >= 10:
		stuck = false; fl = 1.0; vy = 8.0
		if not stuck_o.is_empty():
			stuck_o.z = -9.0
		msg = T("Kurtuldun!", "Free!"); msgT = 1.2

# ------------------------------------------------------------------ olaylar
func burst(x: float, y: float, col: Color, n: int, sc_: float = 1.0) -> void:
	for i in n:
		var a := randf() * TAU
		var v := (40.0 + randf() * 140.0) * sc_
		parts.append({"x": x, "y": y, "vx": cos(a) * v, "vy": sin(a) * v - 90.0, "l": 0.5 + randf() * 0.4, "col": col})

func dmg() -> bool:
	if shd > 0.0:
		shd = 0.0; fl = 0.8
		burst(CX + px * LW, GY - 50, Color(0.16, 0.71, 0.96), 16)
		msg = T("Kalkan kırıldı!", "Shield broken!"); msgT = 1.0
		return false
	return true

func hit() -> void:
	nmc = 0; cmb = 0; mu = 1
	burst(CX + px * LW, GY - 50, Color(1, 0.32, 0.32), 14)
	shake = 0.35; fl = 1.0; hits += 1
	vibrate(90)
	if hits >= 2:
		over("")
	else:
		ht = maxf(2.5, (5.0 if sel == 0 else 9.0) - 1.2 * P.UP[1])
		msg = T("Şef yaklaştı!", "The chef is closing in!"); msgT = 1.5

func over(c: String) -> void:
	vibrate(200)
	if st == "over":
		return
	var s := sc()
	rec = s > P.best
	rinfo = {"coins": coins - bk, "dist": d, "jumps": cj, "slides": cs3, "pu": cp, "nm": nm, "score": s, "sel": sel, "rv": rv, "prev": bk_score}
	P.run_over(rinfo)
	if P.ts.tr == 1:
		S.notif_ask()
	S.notif_schedule()
	bk = coins
	bk_score = s
	S.lb_sync()
	S.wk_post(s)
	if S.gpx != null:
		S.gpx.moment(rec, s)
	for r in rinfo.missions_done:
		P.toast(T("GÖREV TAMAM! +", "MISSION DONE! +") + str(r), "", "#0277bd")
	st = "over"
	cause = c if c != "" else "caught"
	ov = 0.0

func fall_into(o: Dictionary) -> void:
	fall = 0.95
	lane = int(round(px))
	burst(CX + px * LW, GY - 20, Color(0.55, 0.43, 0.39), 12)

# ------------------------------------------------------------------ olusturma
func spawn_ob(tp: String, l: int, used: Dictionary, extra: Dictionary = {}) -> void:
	var o := {"t": tp, "l": l, "z": 70.0, "zi": ZN()}
	o.merge(extra, true)
	obs.append(o)
	used[l] = true

func spawn0() -> void:
	var z := ZN()
	var df := minf(1.0, d / 3600.0)
	var r := randf()
	var L := [-1, 0, 1]
	L.shuffle()
	var used := {}
	var M := func(p: float) -> bool: return randf() < p + 0.4 * df
	if randf() < 0.3:
		var NW: Array = [["hang", "mouse", "sauce", "vent"], ["snowball", "hang", "snowball", "vent"], ["chair", "sauce", "hang"], ["dough", "mouse", "hang", "vent"]][z]
		var ex := func(tp: String) -> Dictionary:
			if tp == "vent":
				var h := randf()
				return {"ph0": h, "ph": h}
			if tp == "mouse":
				return {"rv": 11.0}
			if tp == "snowball":
				return {"rv": 8.0}
			return {}
		var t0: String = NW[randi() % NW.size()]
		spawn_ob(t0, L[0], used, ex.call(t0))
		if M.call(0.25):
			var t1: String = NW[randi() % NW.size()]
			spawn_ob(t1, L[1], used, ex.call(t1))
		coin_row(used)
		return
	if z == 0:
		if r < 0.10:
			spawn_ob("pot", L[0], used)
			if M.call(0.35): spawn_ob("pot", L[1], used)
		elif r < 0.19:
			spawn_ob("fridge", L[0], used)
			if M.call(0.3): spawn_ob("fridge", L[1], used)
		elif r < 0.26:
			for l in [-1, 0, 1]: spawn_ob("shelf", l, used)
		elif r < 0.38:
			spawn_ob("board", L[0], used)
			if M.call(0.35): spawn_ob("board", L[1], used)
		elif r < 0.46:
			spawn_ob("special", L[0], used)
			if M.call(0.5): spawn_ob("board", L[1], used)
		elif r < 0.56:
			spawn_stove(used)
		elif r < 0.64:
			spawn_ob("oil", L[0], used)
			if M.call(0.4): spawn_ob("pot", L[1], used)
		elif r < 0.72:
			spawn_ob("roll", L[0], used, {"rv": 8.0, "rot": 0.0})
			if M.call(0.3): spawn_ob("board", L[1], used)
		elif r < 0.88:
			spawn_ob("gap", L[0], used)
			if M.call(0.25): spawn_ob("gap", L[1], used)
		else:
			spawn_ob("fridge", L[0], used)
			spawn_ob("special", L[1], used)
	elif z == 1:
		if r < 0.2:
			spawn_ob("iceblock", L[0], used)
			if M.call(0.35): spawn_ob("iceblock", L[1], used)
		elif r < 0.38:
			spawn_ob("ice", L[0], used)
			if M.call(0.5): spawn_ob("ice", L[1], used)
		elif r < 0.48:
			for l in [-1, 0, 1]: spawn_ob("shelf", l, used)
		elif r < 0.62:
			spawn_ob("special", L[0], used)
			if M.call(0.4): spawn_ob("ice", L[1], used)
		elif r < 0.80:
			spawn_ob("gap", L[0], used)
			if M.call(0.3): spawn_ob("iceblock", L[1], used)
		else:
			spawn_ob("iceblock", L[0], used)
			spawn_ob("ice", L[1], used)
	elif z == 2:
		if r < 0.22:
			spawn_ob("table", L[0], used)
			if M.call(0.25): spawn_ob("table", L[1], used)
		elif r < 0.42:
			spawn_ob("cart", L[0], used, {"rv": 7.0})
			if M.call(0.1): spawn_ob("table", L[1], used)
		elif r < 0.54:
			spawn_ob("special", L[0], used)
			if M.call(0.3): spawn_ob("table", L[1], used)
		elif r < 0.64:
			spawn_ob("cart", L[0], used, {"rv": 6.0})
			if M.call(0.1): spawn_ob("cart", L[1], used, {"rv": 5.0})
		elif r < 0.78:
			spawn_ob("oil", L[0], used)
			if M.call(0.2): spawn_ob("table", L[1], used)
		else:
			spawn_ob("gap", L[0], used)
			if M.call(0.2): spawn_ob("table", L[1], used)
	else:
		if r < 0.18:
			spawn_ob("oven", L[0], used)
			if M.call(0.3): spawn_ob("oven", L[1], used)
		elif r < 0.36:
			spawn_ob("flour", L[0], used)
			if M.call(0.4): spawn_ob("flour", L[1], used)
		elif r < 0.50:
			spawn_stove(used)
		elif r < 0.64:
			spawn_ob("roll", L[0], used, {"rv": 8.0, "rot": 0.0})
			if M.call(0.35): spawn_ob("flour", L[1], used)
		elif r < 0.78:
			spawn_ob("gap", L[0], used)
			if M.call(0.3): spawn_ob("oven", L[1], used)
		else:
			spawn_ob("special", L[0], used)
			if M.call(0.5): spawn_ob("flour", L[1], used)
	coin_row(used)

func spawn_stove(used: Dictionary) -> void:
	var a := 70.0 / (sp + 1.5)
	var oo := [-1.4, 0.1, 1.6]
	oo.shuffle()
	obs.append({"t": "stove", "l": 0, "z": 70.0, "zi": ZN(), "b": [a + oo[0], a + oo[1], a + oo[2]], "lit": [0, 0, 0]})
	for l in [-1, 0, 1]:
		used[l] = true
	xs = 8.0

func gold_run() -> void:
	gold = d + 170.0
	gi = 0
	msg = T("ALTIN KOŞUSU!", "GOLD RUSH!"); msgT = 2.5
	snd(900, 0.4, "tri", 0.1, 500)
	obs = obs.filter(func(o): return o.z < 24.0 or o.has("vol"))
	cos_ = cos_.filter(func(c): return c.has("k") or c.z < 24.0)

func gold_spawn() -> void:
	for i in 6:
		cos_.append({"l": float(round(sin((gi + i) * 0.75))), "z": 70.0 + i * 2.6})
	gi += 6

func volley() -> void:
	var L := [-1, 0, 1]
	L.shuffle()
	var zi := ZN()
	var msgs := [T("ŞEF TEPSİ FIRLATIYOR!", "CHEF THROWS TRAYS!"), T("ŞEF BUZ ATIYOR!", "CHEF THROWS ICE!"), T("ŞEF PASTA FIRLATIYOR!", "CHEF THROWS CAKES!"), T("ŞEF ATEŞ TOPU ATIYOR!", "CHEF THROWS FIREBALLS!")]
	msg = msgs[zi]; msgT = 1.8
	snd(180, 0.4, "saw", 0.08, -60)
	obs.append({"t": "roll", "l": L[0], "z": 58.0, "zi": zi, "rv": 8.0, "vol": 1, "rot": 0.0})
	obs.append({"t": "roll", "l": L[1], "z": 72.0, "zi": zi, "rv": 8.0, "vol": 1, "rot": 0.0})
	obs.append({"t": "roll", "l": L[0], "z": 98.0, "zi": zi, "rv": 8.0, "vol": 1, "rot": 0.0})
	nx = maxf(nx, 16.0)

func coin_row(used: Dictionary) -> void:
	if randf() < 0.3:
		return
	var fr := []
	for l in [-1, 0, 1]:
		if not used.has(l):
			fr.append(l)
	if fr.is_empty():
		return
	var best_l: int = fr[0]
	var best_k := 999.0
	for l in fr:
		var kk := absf(l - cl) + (randf() - 0.5) * 0.6
		if kk < best_k:
			best_k = kk
			best_l = l
	var c0: int = best_l
	cl = c0
	for i in 4:
		var o := {"l": float(c0), "z": 78.0 + i * 1.8}
		if i == 1 and randf() < (0.36 if sel == 5 else 0.18):
			o["k"] = ["mag", "shd", "x2"][randi() % 3]
		cos_.append(o)

# ------------------------------------------------------------------ guncelleme
func _process(delta: float) -> void:
	Guard.tick(delta)
	if _fpslog and int(Time.get_ticks_msec() / 2000) != _fpst:
		_fpst = int(Time.get_ticks_msec() / 2000)
		print('[fps] ', Engine.get_frames_per_second())
	if st == "play" and not _fpslog and DisplayServer.get_name() != "headless":
		_ema = lerpf(_ema, delta, 0.05)
		if _ema > 0.026:
			_slow += delta
			if P.gq > 0 and _slow > 4.0:
				P.gq -= 1; apply_quality(); _slow = 0.0; _ema = 0.016
				P.toast(T("Grafik otomatik düşürüldü", "Graphics lowered automatically"), T("Daha akıcı oyun için", "For smoother play"), "#37474f")
		else:
			_slow = maxf(0.0, _slow - delta)
	var dt := minf(delta, 0.05)
	test_t += delta
	if bot and st == "play":
		bot_think()
	if args.has("autorevive") and st == "over" and ov > 0.6 and not rv:
		revive()
	if god and st == "play":
		shd = 1.0; hits = 0
	var mm := ""
	if st == "play" and not tut.on and not paused:
		mm = "run"
	elif st == "over":
		mm = ""
	elif st in MENU_ST or st == "ob" or st == "tour":
		mm = "menu"
	if st == "play" and paused:
		mm = music.cur
	music.mode(mm)
	Chars.clock = t
	Chars.scared = st == "play" and hits > 0
	Chars.seq = P.seq
	Chars.evm = P.evw if P.ev_on() else 0
	if not paused or st != "play":
		# Gercek zamanli simulasyon: yavas cihazda oyun yavaslamaz (yavaslatma avantaji yok).
		# Uzun kareler <=1/30 sn'lik alt adimlara bolunur; tek karede en fazla 0.25 sn islenir.
		var rem := minf(delta, 0.25)
		if tut.on:
			rem *= guide.tut_timescale(delta)
		while rem > 0.0001:
			var h := minf(rem, 1.0 / 30.0)
			update(h)
			rem -= h
	_off = Vector2.ZERO
	if shake > 0.0:
		_off = Vector2(randf() - 0.5, randf() - 0.5) * 20.0 * shake
	floor_n.position = _off
	if st == "play" or st == "over":
		var ce := st == "over" and cause == "eaten"
		chef_l.tick(delta, t, 1.0 if ce else 0.0, ZN())
	floor_n.setup(ZN(), d, P.gq == 0)
	queue_redraw()
	if args.has("rec"):
		rec_n += 1
		if rec_n > 2:
			get_viewport().get_texture().get_image().save_jpg("%s/f%04d.jpg" % [args["rec"], rec_n - 3], 0.95)
		if rec_n - 3 >= int(args.get("recn", "90")):
			get_tree().quit()
	if shot_path != "" and test_t >= shot_at:
		print("[d] ", snapped(d, 0.1), " t=", snapped(test_t, 0.1))
		get_viewport().get_texture().get_image().save_png(shot_path)
		print("SHOT ", shot_path)
		get_tree().quit()
	log_t += delta
	if log_t >= 2.0 and (bot or args.has("log")):
		log_t = 0.0
		print("LOG st=%s d=%.0f coins=%d sp=%.1f hits=%d zone=%d obs=%d" % [st, d, coins, sp, hits, ZN(), obs.size()])
	if bot and st == "over" and ov > 1.0:
		print("BOT-OVER d=%.0f score=%d cause=%s" % [d, sc(), cause])
		print("PROFILE ts=%s xp=%d bank=%d bg=%s gd=%s ms=%s top=%d" % [P.ts, P.xp, P.bank, P.bg, P.gd, P.ms, P.top.size()])
		get_tree().quit()
	if args.has("quit_d") and d >= float(args["quit_d"]):
		print("REACHED d=%.0f score=%d coins=%d" % [d, sc(), coins])
		get_tree().quit()

func update(dt: float) -> void:
	t += dt
	shake = maxf(0.0, shake - dt); fl = maxf(0.0, fl - dt); msgT -= dt; zt = maxf(0.0, zt - dt)
	for p in parts:
		p.x += p.vx * dt; p.y += p.vy * dt; p.vy += 500.0 * dt; p.l -= dt
	parts = parts.filter(func(p): return p.l > 0.0)
	for p in pops:
		p.l -= dt; p.y -= 70.0 * dt
	pops = pops.filter(func(p): return p.l > 0.0)
	if not gift_done and t > 1.2:
		gift_done = true
		P.ev_gift()
		S.restore(false)
		S.wk_reward()
	if not P.toasts.is_empty():
		toast_t += dt
		if toast_t > 2.8:
			P.toasts.pop_front()
			toast_t = 0.0
	if st == "menu" and P.obd == 1 and not scr.editing and P.toasts.is_empty() and not promo:
		guide.menu_tick(dt)
	else:
		guide.mt = 0.0
	if st in MENU_ST or st == "ob" or st == "tour":
		d += 5.0 * dt; run += dt * 9.0
		scr.update(dt)
		return
	if cd > 0.0:
		cd -= dt; run += dt * 6.0
		return
	if tut.on and guide.tut_frozen():
		run += dt * 3.0
		cx += (px - cx) * minf(1.0, dt * 4.0)
		guide.tut_idle(dt)
		return
	hint_t += dt
	if tut.on:
		guide.tut_upd(dt)
	if fall > 0.0:
		fall -= dt; run += dt * 3.0
		if fall <= 0.0:
			fall = 0.0
			obs = obs.filter(func(o): return o.z > 12.0)
			if hits > 0:
				over("fell")
			else:
				hit(); fl = 1.8; jy = 0.0; vy = 0.0
				msg = T("Çıkmayı başardın!", "You climbed out!"); msgT = 1.2
		return
	cx += (px - cx) * minf(1.0, dt * 4.0)
	var tg := 1.4 if st == "over" else (1.25 if stuck else (1.0 if hits > 0 else 0.0))
	cz += (tg - cz) * minf(1.0, dt * 3.0)
	if st == "over":
		ov += dt
		return
	if stuck:
		stuckT -= dt; run += dt * 16.0; shake = maxf(shake, 0.05)
		if stuckT <= 0.0:
			over("")
		return
	var stp2 := int(floor(sc() / 200.0)) + 4 * int(floor(d / 600.0))
	var tgs := minf(40.0, SP0 + stp2 * 0.8)
	if tut.on:
		tgs = guide.tut_speed()
	stp = stp2
	sp += (tgs - sp) * minf(1.0, dt * 2.5)
	var v := sp * dt
	d += v
	run += dt * (7.0 + sp * 0.45)
	dt2 -= dt
	if dt2 <= 0.0 and jy == 0.0:
		dt2 = 0.09
		burst(CX + px * LW + (randf() - 0.5) * 20.0, GY + 2, Color(0.78, 0.75, 0.67, 0.7), 1, 0.5)
	px += (lane - px) * minf(1.0, dt * (3.2 if ice > 0.0 else 14.0))
	if jy > 0.0 or vy > 0.0:
		vy -= 32.0 * dt
		jy += vy * dt
		if jy <= 0.0:
			if vy < -4.0:
				burst(CX + px * LW, GY + 4, Color(0.84, 0.8, 0.78), 7, 0.6)
			jy = 0.0; vy = 0.0
	if sl > 0.0:
		burst(CX + px * LW, GY + 2, Color(1, 0.96, 0.62), 1, 0.5)
		sl -= dt
	mag = maxf(0.0, mag - dt); x2 = maxf(0.0, x2 - dt)
	ice = maxf(0.0, ice - dt); blind = maxf(0.0, blind - dt); splat = maxf(0.0, splat - dt); sticky = maxf(0.0, sticky - dt); rev = maxf(0.0, rev - dt)
	var z_now := ZN()
	if z_now != zn:
		zn = z_now; zt = 2.2
		snd(440, 0.5, "tri", 0.08, 400)
	# sefin pasta/kar topu atisi
	if d > 250.0 and not tut.on:
		kt -= dt
		if kt <= 0.0:
			kt = (4.0 + randf() * 3.0 if ZN() == 1 else 6.0 + randf() * 5.0) * (1.0 - 0.35 * minf(1.0, d / 3600.0))
			kn.append({"l": [-1, 0, 1][randi() % 3], "t": 1.2, "k": "ice" if ZN() == 1 else ""})
			snd(700, 0.15, "saw", 0.05, -300)
	for q in kn:
		q.t -= dt
		if q.t <= 0.0 and not q.get("d", false):
			q.d = true
			snd(200, 0.12, "square", 0.1, -100)
			burst(Gfx.Xz(q.l, 5.0), Gfx.Yz(5.0), Color(0.81, 0.85, 0.87), 8)
			if absf(px - q.l) < 0.6 and (q.k == "ice" or jy < 0.8) and dmg():
				hit()
				msg = T("Kar topu!", "Snowball!") if q.k == "ice" else T("Krema pastası!", "Cream cake!"); msgT = 1.0
	kn = kn.filter(func(q): return q.t > -0.45)
	if d > 900.0 and cd <= 0.0 and not tut.on and int(floor(d / 1800.0)) > gv:
		gv = int(floor(d / 1800.0))
		if not (gold > d):
			gold_run()
	if cd <= 0.0 and d > 400.0 and not tut.on:
		var vv := int(floor(d / 650.0))
		if vv > vi:
			vi = vv
			volley()
	if hits > 0:
		ht -= dt
		if ht <= 0.0:
			hits = 0
			msg = T("Şefi atlattın!", "You lost the chef!"); msgT = 1.2
	nx -= v
	if nx <= 0.0:
		spawn()
		var df := minf(1.0, d / 3600.0)
		nx = 17.0 - 4.0 * df + randf() * (8.0 - 2.0 * df) + xs
		if gold > d:
			nx = 14.0
		xs = 0.0
	for o in obs:
		o.z -= v + float(o.get("rv", 0.0)) * dt
		if o.t == "roll":
			o.rot = float(o.get("rot", 0.0)) + dt * 6.0
		if o.t == "stove":
			for i in 3:
				if o.lit[i] == 0:
					o.b[i] -= dt
					if o.b[i] <= 0.0:
						o.lit[i] = 1
			if not o.get("hit", false) and absf(o.z) < 3.0:
				var i := int(round(px)) + 1
				if i >= 0 and i < 3 and o.lit[i] == 1 and absf(px - (i - 1)) < 0.6:
					o.hit = true
					if dmg():
						hit(); msg = T("Yandın!", "Burned!"); msgT = 1.2
			continue
		if not o.get("hit", false) and o.z < 0.7 and o.z > -0.7 and absf(px - o.l) < 0.6:
			var tp: String = o.t
			var ok: bool = (tp == "pot" and jy > 0.6) or (tp == "board" and jy > 0.45) or (tp == "oil" and jy > 0.45) or (tp == "shelf" and sl > 0.0) or (tp == "table" and sl > 0.0) or (tp == "ice" and jy > 0.45) or (tp == "flour" and jy > 0.45) or (tp == "gap" and jy > 0.5) or (tp == "vent" and (o.ph < 0.55 or jy > 0.45)) or (tp == "hang" and sl > 0.0) or (tp == "chair" and jy > 0.45) or (tp == "mouse" and jy > 0.45) or (sel == 6 and tp in ["ice", "flour", "oil", "sauce", "dough"])
			if not ok and tp == "gap" and shd > 0.0:
				shd = 0.0; vy = 10.0; jy = 0.2; fl = 0.8
				msg = T("Kalkan seni kurtardı!", "The shield saved you!"); msgT = 1.0
				ok = true
			if not ok:
				o.hit = true
				if tp == "ice" or (tp == "vent" and o.get("zi", 0) == 1):
					ice = 2.5
					msg = T("Buz! Kayıyorsun!", "Ice! You slide!"); msgT = 1.5
					snd(900, 0.3, "sine", 0.06, -500)
				elif tp == "flour":
					blind = 2.5
					msg = T("Un bulutu!", "Flour cloud!"); msgT = 1.5
				elif tp == "oil":
					rev = 2.5
					msg = T("Yağ! Kontroller ters!", "Oil! Controls reversed!"); msgT = 1.5
					snd(200, 0.3, "sine", 0.1, -100)
				elif tp == "sauce":
					splat = 2.5
					msg = T("Sos fışkırdı!", "Sauce splat!"); msgT = 1.5
				elif tp == "dough":
					sticky = 2.5
					msg = T("Hamur! Yapıştın!", "Dough! You're stuck!"); msgT = 1.5
				elif dmg():
					if tp == "board":
						stuck = true; stuckT = 4.0; stuckN = 0; stuck_o = o
					elif tp == "special":
						over("eaten")
					elif tp == "gap":
						fall_into(o)
					else:
						hit()
						if tp == "vent":
							msg = T("Alev!", "Flames!"); msgT = 1.2
	# altin
	for c in cos_:
		c.z -= v
		if not c.has("k") and c.z < 14.0 and c.z > -1.0 and (mag > 0.0 or (sel == 2 and c.z < 7.0)):
			c.l += (px - c.l) * minf(1.0, dt * 9.0)
		if not c.get("got", false) and absf(c.z) < 0.9 and absf(px - c.l) < 0.6:
			c.got = true
			if c.has("k"):
				cp += 1
				if c.k == "shd":
					shd = 1.0
				elif c.k == "mag":
					mag = (14.0 if sel == 2 else 8.0) + 2.0 * P.UP[0]
				else:
					x2 = 8.0 + 2.0 * P.UP[0]
				burst(CX + px * LW, GY - 50, Color.WHITE, 16)
			else:
				cmb += 1
				var m2 := mini(5, 1 + cmb / 12)
				if m2 > mu:
					msg = T("KOMBO x", "COMBO x") + str(m2); msgT = 1.4
				mu = m2
				bo += 10 * (m2 - 1)
				coins += (2 if x2 > 0.0 else 1) + (1 if (sel == 7 and coins % 4 == 0) else 0) + (1 if (P.pet_s == 0 and (coins + 1) % 5 == 0) else 0)
				if pops.size() < 5:
					pops.append({"x": CX + px * LW + (randf() - 0.5) * 30.0, "y": GY - 120.0, "l": 0.7, "t": "+2" if x2 > 0.0 else "+1"})
				burst(CX + px * LW, GY - 50, Color(1, 0.76, 0.03), 8)
	# yakin gecis
	if cd <= 0.0:
		for o in obs:
			if o.get("nm", false) or o.z > 0.25:
				continue
			o.nm = true
			if o.get("hit", false) or o.t == "gap" or o.t == "stove":
				continue
			var dd := absf(px - o.l)
			var adj: bool = dd >= 0.7 and dd <= 1.4 and t - lct < 0.8 and absf(float(lpl) - o.l) < 0.3
			var ovr: bool = dd < 0.6 and (jy > 0.45 or sl > 0.0) and (o.t in ["pot", "board", "oil", "shelf", "table", "ice", "flour", "hang", "chair", "mouse"])
			if o.has("vol"):
				nb += 20
				pops.append({"x": CX + px * LW, "y": GY - 150.0, "l": 0.9, "t": "+20"})
			elif adj or ovr:
				nm += 1; nmc += 1
				var b := 10 * mini(5, nmc)
				nb += b
				pops.append({"x": CX + px * LW, "y": GY - 150.0, "l": 0.9, "t": T("SÜPER! +", "CLOSE! +") + str(b)})
				snd(880, 0.1, "tri", 0.06, 300)
				if nmc >= 5 and not (gold > d):
					nmc = 0
					gold_run()
	obs = obs.filter(func(o): return o.z > -4.0)
	cos_ = cos_.filter(func(c): return c.z > -3.0 and not c.get("got", false))

func spawn() -> void:
	if gold > d:
		gold_spawn()
		return
	spawn0()

# ------------------------------------------------------------------ test botu
func bot_think() -> void:
	if cd > 0.0 or fall > 0.0:
		return
	if stuck:
		spam(); return
	var danger := {-1: false, 0: false, 1: false}
	var nearest := {}
	for o in obs:
		if o.z < -0.5 or o.z > 13.0 or o.get("hit", false):
			continue
		if o.t == "stove":
			continue
		var blocks: bool = o.t in ["fridge", "special", "roll"]
		if blocks:
			danger[int(o.l)] = true
		elif o.z < 7.0:
			nearest[int(o.l)] = o
	if danger[lane]:
		for l in [lane - 1, lane + 1, lane - 2, lane + 2]:
			if l >= -1 and l <= 1 and not danger[l] and not nearest.has(l):
				if absf(l - lane) == 1.0:
					act("L" if l < lane else "R")
					return
	if nearest.has(lane):
		var o: Dictionary = nearest[lane]
		if o.t == "shelf":
			if o.z < 4.5: act("D")
		elif o.z < 4.2:
			act("U")

# ------------------------------------------------------------------ cizim
func _draw() -> void:
	Gfx.galpha = 1.0
	var off: Vector2 = _off
	Gfx.off = off
	draw_set_transform(off, 0.0, Vector2.ONE)
	var _t0 := Time.get_ticks_usec()
	World.draw(self, d, t, ZN())
	var _t1 := Time.get_ticks_usec()
	# altin
	for c in cos_:
		Obs.coin(self, c, t)
	for i in range(obs.size() - 1, -1, -1):
		if obs[i].z > -2.0:
			Obs.draw(self, obs[i], t)
	for q in kn:
		Obs.knife(self, q, t)
	var _t2 := Time.get_ticks_usec()
	# oyuncu + sef
	if st == "play" or st == "over":
		_draw_actors()
	var _t3 := Time.get_ticks_usec()
	for p in parts:
		var a := clampf(p.l * 2.0, 0.0, 1.0)
		draw_circle(Vector2(p.x, p.y), 3.0 * a + 1.0, Color(p.col.r, p.col.g, p.col.b, p.col.a * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if blind > 0.0:
		Gfx.rect(self, 0, 0, Gfx.W, Gfx.H, Color(1, 1, 1, minf(0.85, blind)))
	if splat > 0.0:
		Gfx.rect(self, 0, 0, Gfx.W, Gfx.H, Color(0.78, 0.16, 0.16, minf(0.55, splat * 0.5)))
	if ice > 0.0:
		Gfx.rect(self, 0, 0, Gfx.W, Gfx.H, Color(0.5, 0.83, 0.98, minf(0.14, ice * 0.1)))
	if P.ev_on() and (st == "play" or (st in MENU_ST and st != "cos")) and not tut.on:
		_evfx()
	if st == "play":
		if not hud_live():
			_hud()
		if tut.on:
			guide.tut_draw(self)
	elif st == "gallery":
		_gallery()
	elif st == "ob":
		guide.ob_draw(self)
	elif st == "tour":
		guide.tour_draw(self)
	elif st in MENU_ST:
		scr.draw(self)
	elif st == "over":
		_hud()
		_over_screen()
	_toast()
	if _prof:
		var _t4 := Time.get_ticks_usec()
		_pa.world += _t1 - _t0; _pa.objs += _t2 - _t1; _pa.actors += _t3 - _t2; _pa.ui += _t4 - _t3; _pa.n += 1
		_pt += get_process_delta_time()
		if _pt > 3.0 and _pa.n > 0:
			var n: int = _pa.n
			print("[prof] chef %d us | world %d us  objs %d us  actors %d us  ui %d us  | total %d us | draws %d prims %d" % [int(_pa.get("chef", 0)) / n, _pa.world / n, _pa.objs / n, _pa.actors / n, _pa.ui / n, (_pa.world + _pa.objs + _pa.actors + _pa.ui) / n, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
			_pa = {"world": 0, "objs": 0, "actors": 0, "ui": 0, "n": 0}; _pt = 0.0

func _draw_actors() -> void:
	var pxs := CX + px * LW
	var pys := GY - jy * 58.0
	var eaten := st == "over" and cause == "eaten"
	# sef
	var u := 58.0 + 7.0 * cz
	var _c0 := Time.get_ticks_usec()
	var cmo := 0.0 if not eaten else 1.0
	var cyo := GY + 235.0 - 40.0 * cz + absf(sin(run * 1.3)) * 6.0
	var cxs := cx * LW * 1.05
	if chef_l.baked:
		chef_l.blit(self, cxs, cyo, u)
	else:
		Chars.chef(self, CX + cxs, cyo, u, t, cmo, ZN())
	_pa["chef"] = _pa.get("chef", 0) + Time.get_ticks_usec() - _c0
	# golge
	Gfx.ellipse(self, pxs, GY + 4, 34.0 / (1.0 + jy * 0.4), 9.0, Color(0, 0, 0, 0.3))
	if fall > 0.0:
		var pg := 1.0 - fall / 0.95
		Chars.fruit(self, sel, pxs, GY + pg * pg * 230.0, 62.0, 0.0, false, 0.0, false, 1.0, pg * 5.0, 1.0 - pg * 0.4)
	elif not (fl > 0.0 and int(t * 20.0) % 2 == 0):
		Chars.fruit(self, sel, pxs, pys, 62.0, run, jy > 0.0, vy, sl > 0.0)
	if shd > 0.0 and fall <= 0.0 and not promo:
		Gfx.circle(self, pxs, pys - 62.0, 52.0 + sin(t * 6.0) * 2.0, Color(0.16, 0.71, 0.96, 0.18))
		draw_arc(Vector2(pxs, pys - 62.0), 52.0 + sin(t * 6.0) * 2.0, 0, TAU, 40, Color(0.16, 0.71, 0.96, 0.8), 4.0, true)
	if mag > 0.0:
		draw_arc(Vector2(pxs, pys - 60.0), 70.0, 0, TAU, 40, Color(0.94, 0.33, 0.31, 0.3 + 0.3 * sin(t * 8.0)), 3.0, true)

func _pill(c: CanvasItem, x: float, y: float, w: float) -> void:
	Gfx.rrect(c, x, y, w, 36, 18, Color(0.078, 0.031, 0.125, 0.55))

func hud_live() -> bool:
	return st == "play" and not tut.on

func _hud(c: CanvasItem = null) -> void:
	if c == null:
		c = self
	if not tut.on and st == "play" and not promo:
		Gfx.circle(c, 250, 32, 22, Color(0.078, 0.031, 0.125, 0.6))
		Gfx.rrect(c, 243, 23, 5, 18, 2, Color.WHITE)
		Gfx.rrect(c, 252, 23, 5, 18, 2, Color.WHITE)
	if paused:
		Gfx.rect(c, 0, 0, Gfx.W, Gfx.H, Color(0.04, 0.01, 0.08, 0.72))
		Gfx.text(c, T("DURAKLATILDI", "PAUSED"), Gfx.CX, 320, 38, Gfx.C("#ffd54f"))
		Gfx.button(c, 110, 380, 260, 60, T("DEVAM", "RESUME"), Gfx.C("#43a047"), 28)
		Gfx.button(c, 110, 460, 260, 56, T("MENÜ", "MENU"), Gfx.C("#7e57c2"), 24)
	_pill(c, 10, 10, 190)
	Gfx.text(c, str(sc()) + " " + T("puan", "pts"), 28, 28, 22, Color.WHITE, "left")
	_pill(c, 352, 10, 118)
	Gfx.circle(c, 372, 28, 9, Gfx.C("#ffc107"))
	Gfx.text(c, str(coins), 388, 28, 20, Gfx.C("#ffc107"), "left")
	if mu > 1:
		Gfx.text(c, T("KOMBO x", "COMBO x") + str(mu), 24, 124, 20, Gfx.C("#ffd54f"), "left")
	var by := 64.0
	for it in [["shd", shd, T("Kalkan", "Shield"), "#29b6f6", 1.0], ["mag", mag, T("Mıknatıs", "Magnet"), "#ef5350", 8.0], ["x2", x2, "x2", "#ab47bc", 8.0]]:
		if it[1] > 0.0 and not promo:
			Gfx.rrect(c, 330, by, 140, 24, 12, Color(0.078, 0.031, 0.125, 0.6))
			Gfx.rrect(c, 332, by + 2, 136.0 * clampf(it[1] / it[4], 0.05, 1.0), 20, 10, Gfx.C(it[3]))
			Gfx.text(c, it[2], 400, by + 12, 13, Color.WHITE, "center", false)
			by += 30.0
	# yakalanma ibaresi
	if hits > 0 and st == "play":
		Gfx.text(c, T("Şef peşinde!", "Chef is right behind you!"), Gfx.CX, 100, 18, Gfx.C("#ff8a80"))
	# mesaj
	if msgT > 0.0 and msg != "":
		Gfx.galpha = clampf(msgT * 2.0, 0.0, 1.0)
		Gfx.text(c, msg, Gfx.CX, 200, 30, Color.WHITE)
		Gfx.galpha = 1.0
	if zt > 0.0:
		Gfx.galpha = clampf(zt, 0.0, 1.0)
		var names := [T("MUTFAK", "KITCHEN"), T("BUZLUK", "FREEZER"), T("SALON", "DINING HALL"), T("FIRIN", "BAKERY")]
		var cols := ["#ef6c00", "#0288d1", "#7b1fa2", "#d84315"]
		Gfx.text(c, names[zn], Gfx.CX, 300, 44, Gfx.C(cols[zn]).lightened(0.5))
		Gfx.galpha = 1.0
	for p in pops:
		Gfx.galpha = clampf(p.l * 2.0, 0.0, 1.0)
		Gfx.text(c, p.t, p.x, p.y, 22, Gfx.C("#ffd54f"))
		Gfx.galpha = 1.0
	if stuck:
		Gfx.rrect(c, 40, 300, 400, 90, 18, Color(0.1, 0.03, 0.15, 0.85))
		Gfx.text(c, T("Kesme tahtasına yapıştın! HIZLI DOKUN!", "Stuck on the board! TAP FAST!"), Gfx.CX, 330, 18, Color.WHITE)
		Gfx.rrect(c, 60, 352, 360, 16, 8, Color(0, 0, 0, 0.5))
		Gfx.rrect(c, 60, 352, 360.0 * float(stuckN) / 10.0, 16, 8, Gfx.C("#66bb6a"))
	if gold > d:
		Gfx.text(c, T("ALTIN KOŞUSU", "GOLD RUSH"), Gfx.CX, 150, 22, Gfx.C("#ffd54f"))
	if cd > 0.0:
		Gfx.text(c, str(int(ceil(cd))), Gfx.CX, 330, 90, Color.WHITE)
	elif hint_t < 4.0 and st == "play" and not tut.on and not promo:
		Gfx.galpha = clampf(4.0 - hint_t, 0.0, 1.0)
		var chips := [["◀ ▶", T("ŞERİT", "LANE")], ["▲", T("ZIPLA", "JUMP")], ["▼", T("KAY", "SLIDE")]]
		for k in 3:
			var cx0 := 24.0 + k * 148.0
			var bob := sin(t * 5.0 + k * 1.3) * 3.0
			Gfx.rrect(c, cx0 + 2, 197 + bob, 136, 50, 16, Color(0, 0, 0, 0.3))
			Gfx.rrect(c, cx0, 192 + bob, 136, 50, 16, Color(0.09, 0.05, 0.17, 0.82))
			Gfx.rrect_line(c, cx0, 192 + bob, 136, 50, 16, Color(1, 0.84, 0.31, 0.75), 1.6)
			Gfx.text(c, chips[k][0], cx0 + 36, 225 + bob, 19, Gfx.C("#ffd54f"))
			Gfx.text(c, chips[k][1], cx0 + 92, 224 + bob, 15, Color.WHITE)
		Gfx.galpha = 1.0

func _over_screen() -> void:
	Gfx.rect(self, 0, 0, Gfx.W, Gfx.H, Color(0.078, 0.031, 0.125, minf(0.62, ov * 1.5)))
	if ov < 0.3:
		return
	var title := T("ŞEF YAKALADI!", "THE CHEF GOT YOU!")
	if cause == "fell":
		title = T("BOŞLUĞA DÜŞTÜN!", "YOU FELL!")
	elif cause == "caught":
		title = T("YAKALANDIN!", "CAUGHT!")
	Gfx.text(self, title, CX, 190, 40, Gfx.C("#ff5252"))
	Gfx.text(self, str(sc()) + " " + T("puan", "pts"), CX, 270, 52, Color.WHITE)
	Gfx.text(self, T("Mesafe: ", "Distance: ") + str(int(d)) + " m   " + T("Altın: ", "Coins: ") + str(coins), CX, 320, 20, Gfx.C("#ffd54f"))
	Gfx.text(self, (T("YENİ REKOR!", "NEW RECORD!") if rec else T("En iyi: ", "Best: ") + str(best)), CX, 360, 22, Gfx.C("#ffd54f") if rec else Color.WHITE)
	if rinfo.has("xp"):
		Gfx.text(self, "+" + str(rinfo.xp) + " XP", CX, 384, 16, Gfx.C("#66bb6a"))
	if not dbl and coins >= 10 and (P.ent_premium or S.ads_on()):
		var dl := T("♛ ALTINI İKİYE KATLA (+", "♛ DOUBLE COINS (+") if P.ent_premium else T("▶ ALTINI İKİYE KATLA (+", "▶ DOUBLE COINS (+")
		Gfx.button(self, 60, 408, 360, 44, dl + str(coins) + ")", Gfx.C("#f9a825") if P.ent_premium else Gfx.C("#2e7d32"), 18)
	if not rv:
		var lab := T("DEVAM ET (", "CONTINUE (") + str(Cfg.REVIVE_COST) + T(" altın)", " coins)")
		var col := Gfx.C("#8e24aa") if (P.bank >= Cfg.REVIVE_COST or S.ads_on()) else Gfx.C("#616161")
		if P.ent_premium:
			lab = T("♛ ÜCRETSİZ DEVAM", "♛ FREE CONTINUE"); col = Gfx.C("#f9a825")
		elif S.ads_on():
			lab = T("▶ REKLAMLA DEVAM ET", "▶ WATCH AD TO CONTINUE")
		Gfx.button(self, 60, 478, 360, 60, lab, col, 22)
	Gfx.button(self, 120, 560, 240, 60, T("TEKRAR", "RETRY"), Gfx.C("#43a047"), 28)
	Gfx.button(self, 120, 640, 240, 60, T("MENÜ", "MENU"), Gfx.C("#7e57c2"), 26)

func _ease_back(x: float) -> float:
	var c1 := 1.70158
	var c3 := c1 + 1.0
	var u := clampf(x, 0.0, 1.0) - 1.0
	return 1.0 + c3 * u * u * u + c1 * u * u

func _toast() -> void:
	if promo or P.toasts.is_empty() or st == "ob" or st == "tour" or tut.on:
		return
	var q: Dictionary = P.toasts[0]
	var two: bool = q.b != ""
	var h := 66.0 if two else 48.0
	var base := 262.0 if st == "play" else 74.0
	var a := clampf(minf(toast_t * 5.0, (2.8 - toast_t) * 5.0), 0.0, 1.0)
	var e := _ease_back(minf(toast_t * 3.2, 1.0))
	var ty := base - (1.0 - e) * 46.0
	var col := Gfx.C(q.col)
	Gfx.galpha = a
	Gfx.rrect(self, 44, ty + 5, 392, h, 18, Color(0, 0, 0, 0.32))
	Gfx.rrect(self, 40, ty, 400, h, 18, Color(0.09, 0.05, 0.17, 0.95))
	Gfx.rrect(self, 40, ty, 12, h, 6, col.lightened(0.15))
	Gfx.rrect_line(self, 40, ty, 400, h, 18, Color(1, 0.84, 0.31, 0.7), 1.6)
	var cy := ty + h * 0.5
	Gfx.circle(self, 80, cy, 19, col)
	Gfx.circle(self, 80, cy, 19, Color(1, 1, 1, 0.12))
	Gfx.text(self, "★", 80, cy + 8, 22, Color(1, 0.9, 0.45))
	if two:
		Gfx.text(self, q.a, 270, ty + 27, 17, Color.WHITE)
		Gfx.text(self, q.b, 270, ty + 51, 14, Gfx.C("#ffd54f"))
	else:
		Gfx.text(self, q.a, 270, cy + 6, 17, Color.WHITE)
	Gfx.galpha = 1.0

func ev_live() -> bool:
	return P.ev_on() and st == "play" and not tut.on

func _evfx() -> void:
	_ev_snow(self)
	if not ev_live():
		_ev_garland(self)

func _ev_snow(c: CanvasItem) -> void:
	# kar: 3 katman (uzak/yakin), yavas-hizli, ruzgarla salinim
	for i in (22 if Gfx.low else 38):
		var layer := i % 3
		var spd := 0.05 + layer * 0.05
		var ph := fposmod(i * 0.137 + t * spd, 1.0)
		var x := fposmod(i * 61.7 + sin(t * 0.7 + i) * (14.0 + layer * 10.0) + t * 6.0 * layer, Gfx.W)
		var r := 1.4 + layer * 1.3
		var a := 0.45 + layer * 0.2
		var y := ph * Gfx.H
		if layer == 2:
			for k in 3:
				var an := k * PI / 3.0 + t * 0.6 + i
				Gfx.line(c, x - cos(an) * r * 1.7, y - sin(an) * r * 1.7, x + cos(an) * r * 1.7, y + sin(an) * r * 1.7, Color(1, 1, 1, a), 1.1)
		else:
			Gfx.circle(c, x, y, r, Color(1, 1, 1, a))

func _ev_garland(c: CanvasItem) -> void:
	# cam girlandi
	var n := 15
	var pts: Array = []
	for i in n + 1:
		var x0 := i * Gfx.W / float(n)
		pts.append([x0, 4.0 + sin(i * PI) * 3.0 + absf(sin(i * 0.5)) * 5.0])
	Gfx.poly_line(c, pts, Color(0.04, 0.2, 0.06), 9.0)
	Gfx.poly_line(c, pts, Gfx.C("#1b5e20"), 7.0)
	Gfx.poly_line(c, pts, Gfx.C("#2e7d32"), 3.6)
	for i in 60:
		var k := float(i) / 60.0 * n
		var i0 := int(k)
		var f := k - i0
		if i0 >= n:
			continue
		var px: float = lerpf(pts[i0][0], pts[i0 + 1][0], f)
		var py: float = lerpf(pts[i0][1], pts[i0 + 1][1], f)
		var d := -1.0 if i % 2 == 0 else 1.0
		Gfx.line(c, px, py, px + d * 3.0, py + 7.0 + (i % 3), Gfx.C("#1b5e20") if i % 3 else Gfx.C("#43a047"), 1.6)
	var cols := ["#e53935", "#ffd54f", "#29b6f6", "#ec407a", "#ffa726"]
	for i in n + 1:
		var on := sin(t * 3.0 + i * 1.7) > -0.2
		var bx: float = pts[i][0]
		var by: float = pts[i][1] + 8.0
		Gfx.rect(c, bx - 2.0, by - 5.0, 4.0, 4.0, Gfx.C("#37474f"))
		if on:
			Gfx.circle(c, bx, by + 1.0, 11.0, Color(Gfx.C(cols[i % 5]), 0.22))
		Gfx.sphere(c, bx, by + 2.0, 4.6, Gfx.C(cols[i % 5]).darkened(0.2 if on else 0.55), Gfx.C(cols[i % 5]).lightened(0.55 if on else 0.0), 3)
	# kirmizi kurdeleler + meyveler
	for i in [2, 7, 12]:
		var bx2: float = pts[i][0]
		var by2: float = pts[i][1] + 2.0
		for q in [-1, 1]:
			Gfx.ellipse(c, bx2 + q * 7.0, by2, 7.0, 4.0, Gfx.OL, q * 0.4)
			Gfx.ellipse(c, bx2 + q * 7.0, by2, 6.0, 3.0, Gfx.C("#e53935"), q * 0.4)
		Gfx.sphere(c, bx2, by2, 3.5, Gfx.C("#b71c1c"), Gfx.C("#ff8a80"), 3)
	Gfx.galpha = 1.0
