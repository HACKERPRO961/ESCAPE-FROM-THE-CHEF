extends RefCounted
# AdMob adaptoru - Poing Studios "godot-admob-android" eklentisi icin (surum 4.x/5.x API'si).
# DIKKAT: Cihazda denenmedi. Eklentinin README'sindeki sinif/sinyal adlari surume gore degisebilir;
# gerekirse sadece bu dosyayi ayarla. Android disinda / eklenti yokken bu dosya YUKLENMEZ.

var svc
var rewarded = null
var inter_ad = null
var loading_r := false
var loading_i := false
var ready := false   # MobileAds baslatilmadan reklam yuklemek uygulamayi cokertir (Java IllegalStateException)

func setup(s) -> void:
	svc = s
	var l := OnInitializationCompleteListener.new()
	l.on_initialization_complete = func(_st):
		ready = true
		_load_rewarded()
		_load_inter()
	MobileAds.initialize(l)

func _req():
	return AdRequest.new()

func _load_rewarded() -> void:
	if loading_r or not ready:
		return
	loading_r = true
	var cb := RewardedAdLoadCallback.new()
	cb.on_ad_failed_to_load = func(_e): loading_r = false
	cb.on_ad_loaded = func(ad):
		loading_r = false
		rewarded = ad
	RewardedAdLoader.new().load(Cfg.ADMOB_REWARDED, _req(), cb)

func _load_inter() -> void:
	if loading_i or not ready:
		return
	loading_i = true
	var cb := InterstitialAdLoadCallback.new()
	cb.on_ad_failed_to_load = func(_e): loading_i = false
	cb.on_ad_loaded = func(ad):
		loading_i = false
		inter_ad = ad
	InterstitialAdLoader.new().load(Cfg.ADMOB_INTERSTITIAL, _req(), cb)

func reward(ok: Callable, fail: Callable) -> void:
	if rewarded == null:
		_load_rewarded()
		fail.call("")
		return
	var ad = rewarded
	rewarded = null
	var earned := false
	var fs := FullScreenContentCallback.new()
	fs.on_ad_dismissed_full_screen_content = func():
		_load_rewarded()
		if earned:
			ok.call()
		else:
			fail.call("")
	fs.on_ad_failed_to_show_full_screen_content = func(_e):
		_load_rewarded()
		fail.call("")
	ad.full_screen_content_callback = fs
	var l := OnUserEarnedRewardListener.new()
	l.on_user_earned_reward = func(_item): earned = true
	ad.show(l)

func inter(done: Callable) -> void:
	if inter_ad == null:
		_load_inter()
		done.call()
		return
	var ad = inter_ad
	inter_ad = null
	var fs := FullScreenContentCallback.new()
	fs.on_ad_dismissed_full_screen_content = func():
		_load_inter()
		done.call()
	fs.on_ad_failed_to_show_full_screen_content = func(_e):
		_load_inter()
		done.call()
	ad.full_screen_content_callback = fs
	ad.show()
