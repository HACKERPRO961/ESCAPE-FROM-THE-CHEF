class_name Guard
extends RefCounted
# Cokme korumasi: acilis asamalarini diske yazar. Uygulama bir asamada cokerse, bir sonraki acilista
# "guvenli mod" devreye girer (reklam/satin alma/bildirim eklentileri yuklenmez) ve cokme asamasi gosterilir.
const PATH := "user://guard.cfg"
const VERSION := "1.0.1"
static var safe := false
static var crashed := ""       # bu acilista tespit edilen onceki cokme asamasi
static var stage := ""
static var _t := 0.0
static var _ok := false

static func _load() -> ConfigFile:
	var c := ConfigFile.new()
	c.load(PATH)
	return c

static func _save(c: ConfigFile) -> void:
	c.save(PATH)

# acilista bir kez cagir
static func check() -> void:
	if OS.has_feature("headless") or DisplayServer.get_name() == "headless":
		return
	var c := _load()
	var prev: String = c.get_value("g", "stage", "")
	var ver: String = c.get_value("g", "ver", "")
	safe = c.get_value("g", "safe", false)
	if ver != VERSION:
		safe = false       # yeni surum: eklentileri tekrar dene
	if prev != "":
		crashed = prev
		safe = true
		c.set_value("g", "last_crash", prev)
	c.set_value("g", "ver", VERSION)
	c.set_value("g", "safe", safe)
	c.set_value("g", "stage", "")
	_save(c)

static func last_crash() -> String:
	return _load().get_value("g", "last_crash", "")

static func begin(s: String) -> void:
	stage = s
	_ok = false
	_t = 0.0
	if OS.has_feature("headless") or DisplayServer.get_name() == "headless":
		return
	var c := _load()
	c.set_value("g", "stage", s)
	_save(c)

# normal calisma 8 sn surerse veya uygulama duzgun kapanirsa asama temizlenir
static func tick(dt: float) -> void:
	if _ok or stage == "":
		return
	_t += dt
	if _t > 8.0:
		ok()

static func ok() -> void:
	if _ok:
		return
	_ok = true
	stage = ""
	var c := _load()
	c.set_value("g", "stage", "")
	_save(c)

static func reset_safe() -> void:
	safe = false
	var c := _load()
	c.set_value("g", "safe", false)
	c.set_value("g", "last_crash", "")
	_save(c)
	crashed = ""
