# Play Store yayın kontrol listesi

## A. GitHub (bir kez)
1. Projeyi repoya at (anahtar dosyaları ASLA repoda olmasın).
2. Settings > Secrets > Actions: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD` (yükleme anahtarı).
3. Settings > Variables > Actions: `ADMOB_APP_ID`, `ADMOB_REWARDED_ID`, `ADMOB_INTERSTITIAL_ID` (AdMob'dan). Bunlar yoksa TEST reklam kullanılır.
4. Eklenti zip adresleri otomatik bulunamazsa Variables'a `ADMOB_PLUGIN_URL`, `BILLING_PLUGIN_URL`, `NOTIFY_PLUGIN_URL` (doğrudan .zip) ekle. Alternatif: eklentileri Godot editöründen (AssetLib) kur ve `addons/` klasörünü repoya ekle; betik kurulu olanı atlar.
5. Gizlilik politikasını yayınla: `PLAYSTORE/privacy-policy.html` içindeki e-postayı yaz, GitHub Pages ile yayınla; adresi Play Console'a gir.

## B. Önce test APK
Actions > Android > Run workflow: kind=apk, plugins=true → APK'yı telefona kur. Dene: reklam (test reklamı gelmeli), satın alma ekranı, bildirim izni (3. koşuda), müzik, hız, kilitli menüler, öğretici.
Hata olursa Actions günlüğünü ve logcat'i bana gönder.

## C. Play Console
1. Uygulama oluştur (paket: com.eren.escapefromthechef), Ücretsiz, Oyun.
2. Uygulama içeriği: gizlilik politikası URL, reklam var (Evet), **Veri güvenliği** (aşağıda), içerik derecelendirme anketi (şiddet yok/çizgi film şeklinde hafif; satın alma ve reklam var), hedef kitle 13+ (çocuklara yönelik DEĞİL), haber/COVID/devlet uygulaması değil.
3. Uygulama içi ürünler (yönetilen, tek seferlik): `premium_chef`, `remove_ads`, `gems_50`, `gems_150`, `gems_400` (kimlikler config.gd ile aynı olmalı; fiyatları Play Console'da gir).
4. Mağaza girişi: STORE-LISTING.md metinleri + görseller.
5. Kişisel geliştirici hesabıysa: kapalı testte en az 12 test kullanıcısı, 14 gün kesintisiz; ardından "Üretime erişim iste".
6. Yayın: Actions > Android > kind=aab, version_code Play'deki son koddan BÜYÜK → AAB'yi Play Console'a yükle (Play Uygulama İmzalama açık).

## D. Veri güvenliği formu cevapları
- Veri toplanıyor: Evet. Paylaşılıyor: Evet (AdMob).
- Toplanan: Kullanıcı kimlikleri (cihaz/reklam kimliği), Uygulama etkinliği/oyun içi skor ve takma ad, Cihaz veya diğer kimlikler. Satın alma geçmişi (Google Play işler).
- Amaçlar: Uygulama işlevi (skor tablosu), Reklamcılık, Analiz yok.
- Şifreli aktarım: Evet (HTTPS). Silme talebi yolu: e-posta.
- Konum, kişi, fotoğraf, mikrofon: toplanmıyor.
