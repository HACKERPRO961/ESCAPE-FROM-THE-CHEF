extends RefCounted
# Google Play Billing adaptoru - resmi "godot-google-play-billing" (v2, BillingClient.gd) eklentisi icin.
# DIKKAT: Cihazda denenmedi. Eklenti surumune gore sinyal/alan adlari degisebilir; sadece bu dosyayi ayarla.

var svc
var bc
var details := {}
var manual_restore := false

func setup(s) -> void:
	svc = s
	var BC = load("res://addons/GodotGooglePlayBilling/BillingClient.gd")
	bc = BC.new()
	svc.m.add_child(bc)
	bc.connected.connect(_on_connected)
	bc.query_product_details_response.connect(_on_details)
	bc.query_purchases_response.connect(_on_purchases)
	bc.on_purchase_updated.connect(_on_updated)
	bc.consume_purchase_response.connect(func(_r): pass)
	bc.acknowledge_purchase_response.connect(func(_r): pass)
	bc.start_connection()

func _on_connected() -> void:
	bc.query_product_details(Cfg.PID.values(), bc.ProductType.INAPP)
	bc.query_purchases(bc.ProductType.INAPP)

func _on_details(r: Dictionary) -> void:
	if r.get("response_code", -1) != 0:
		return
	for d in r.get("product_details", []):
		var o: Dictionary = d.get("one_time_purchase_offer_details", {})
		details[d.product_id] = str(o.get("formatted_price", ""))

func price(id: String) -> String:
	return details.get(id, "")

func buy(id: String) -> void:
	bc.purchase(id)

func restore(manual: bool) -> void:
	manual_restore = manual
	bc.query_purchases(bc.ProductType.INAPP)

func _handle(list: Array) -> void:
	for p in list:
		if int(p.get("purchase_state", 0)) != 1:   # 1 = PURCHASED
			continue
		for id in p.get("product_ids", []):
			svc.purchased(id, str(p.get("purchase_token", "")).substr(0, 24) if Cfg.GEMQ.has(id) else "")
			if Cfg.GEMQ.has(id):
				bc.consume_purchase(p.purchase_token)
			elif not p.get("is_acknowledged", false):
				bc.acknowledge_purchase(p.purchase_token)

func _on_purchases(r: Dictionary) -> void:
	if r.get("response_code", -1) == 0:
		_handle(r.get("purchases", []))
		if manual_restore:
			manual_restore = false
			svc.note(svc.T("Satın alımlar geri yüklendi", "Purchases restored"))

func _on_updated(r: Dictionary) -> void:
	if r.get("response_code", -1) == 0:
		_handle(r.get("purchases", []))
