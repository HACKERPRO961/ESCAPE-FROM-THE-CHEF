extends RefCounted
# Yerel bildirim adaptoru (Android). Eklenti: cengiz-pz "godot-notification-scheduler" (NotificationScheduler).
# Calisma zamaninda derlenir; eklenti yoksa Svc bunu hic yuklemez. CIHAZDA DOGRULANMADI.
const CH := "daily_reminder"
const NID := 7001
var plug
var ready_ := false

func setup(svc) -> void:
	var node := NotificationScheduler.new()
	svc.m.add_child(node)
	plug = node
	plug.initialization_completed.connect(func():
		ready_ = true
		var ch := NotificationChannel.new()
		ch.set_id(CH).set_name("Daily reminder").set_description("Daily reward and lucky wheel").set_importance(NotificationChannel.Importance.DEFAULT)
		plug.create_notification_channel(ch))
	plug.initialize()

func has_perm() -> bool:
	return plug.has_post_notifications_permission()

func ask_perm() -> void:
	plug.request_post_notifications_permission()

func schedule(title: String, body: String, secs: int) -> void:
	if not ready_ or not has_perm():
		return
	var d := NotificationData.new()
	d.set_id(NID).set_channel_id(CH).set_title(title).set_content(body).set_delay(secs)
	plug.schedule(d)

func cancel() -> void:
	if ready_:
		plug.cancel(NID)
