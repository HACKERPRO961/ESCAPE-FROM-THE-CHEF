# Aşama 4 – Servisler (reklam, satın alma, skor tablosu)

Tüm servisler `scripts/svc.gd` arkasında. Eklenti yoksa (masaüstü/test) oyun hatasız çalışır.

## Ayarlar: `scripts/config.gd`
- `ADMOB_*`: şu an Google'ın **test** kimlikleri. Yayından önce kendi AdMob kimliklerini yaz. Test sırasında kendi reklamına tıklama.
- `PID`/`PRICE`: Play Console'daki ürün kimlikleri (`premium_chef`, `remove_ads`, `gems_50/150/400`) JS sürümüyle aynı.
- `LB_URL`: aynı Firebase Realtime Database (Spark planı). `docs/firebase-rules.json` kuralları geçerli.

## Android eklentileri (Godot 4.4)
1. **AdMob**: Poing Studios `godot-admob-android` eklentisini projeye kur (Android build şablonuyla). Adaptör: `scripts/adapters/admob_adapter.adp` (çalışma zamanında derlenir; eklenti yokken proje hatasız açılır). Export preset'te **Resources > Filters to export non-resource files**: `scripts/adapters/*`
2. **Play Billing**: resmi `godot-google-play-billing` eklentisini kur (`addons/GodotGooglePlayBilling`). Adaptör: `scripts/adapters/billing_adapter.gd`.
3. Eklenti sürümüne göre sınıf/sinyal adları değişebilir; ayar gerekirse yalnızca adaptör dosyalarında yapılır.

## Web (GamePix)
`scripts/adapters/gamepix_adapter.gd` GamePix SDK'sını çağırır; HTML kabuğuna SDK script'i eklenmeli. Web sürümünde skor tablosu ve satın alma kapalıdır (JS sürümüyle aynı).

## Test bayrakları (masaüstü)
`--fakeads` (sahte reklam, 0,8 sn), `--fakeiap` (sahte satın alma), `--lburl=http://127.0.0.1:8099` (yerel sahte Firebase), `--autorevive` (bot testi).

## Henüz yok
Yerel bildirimler: aşağıdaki "Bildirimler" bölümüne bakın.

## Bildirimler (yerel, Android)
Günlük hatırlatma: her koşu bitiminde 20 saat sonrasına planlanır ("Günlük ödülün ve şans çarkın hazır! Şef seni bekliyor."), oyun açılınca iptal edilir, 3. koşuda izin istenir.
Eklenti: **godot-notification-scheduler** (cengiz-pz, `NotificationScheduler`) — Android build şablonuna kurun. Adaptör: `scripts/adapters/notify_adapter.adp` (çalışma zamanında derlenir; eklenti yoksa sessizce atlanır). Cihazda DOĞRULANMADI; eklentinin sınıf/metot adları sürüme göre değişirse adaptör düzeltilmeli.

## Android build'de eklentiler (v1.0)
`android.yml` artık `tools/install_plugins.sh` ile AdMob, Play Billing ve Bildirim eklentilerinin son sürümünü GitHub Release'lerinden indirip etkinleştirir ve AdMob uygulama kimliğini manifeste yazar. Paket adı/dosya düzeni değişirse Variables'a `ADMOB_PLUGIN_URL`, `BILLING_PLUGIN_URL`, `NOTIFY_PLUGIN_URL` (doğrudan zip) ekleyin ya da eklentileri editörden kurup `addons/` klasörünü repoya koyun. Adaptörler (`scripts/adapters`) eklenti API'sine göre yazıldı ama CİHAZDA DOĞRULANMADI: önce test APK'sı alın.
Yayın adımları: `PLAYSTORE/RELEASE-CHECKLIST.md`. Hedef: Godot 4.5.1, targetSdk 36 (Google Play 31 Ağustos 2026 şartı).
