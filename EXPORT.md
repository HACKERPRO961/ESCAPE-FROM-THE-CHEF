# Aşama 5 – Export (Web + Android)

## Web / GamePix (burada üretildi ve tarayıcıda denendi)
```
godot --headless --import
godot --headless --export-release Web build/web/index.html
python3 tools/make_gamepix.py build/web build/gamepix-escape-from-the-chef.zip
```
- Hazır paket: `gamepix-godot-escape.zip` (≈12 MB, sıkıştırılmış). Açılmış hali ≈ 46 MB (wasm 43,7 MB) — GamePix'in boyut kuralını kontrol et.
- Çok iş parçacığı kapalı (`thread_support=false`), böylece iframe içinde özel başlık (COOP/COEP) gerekmez.
- Web'de varsayılan dil İngilizce, skor tablosu/satın alma kapalı (JS GamePix sürümüyle aynı).
- Tarayıcıda gerçek GamePix SDK ile reklam akışı denenmedi.

## Android (burada derlenemedi: Android SDK indirilemiyor)
GitHub Actions ile derlenir: `.github/workflows/android.yml` → Actions > Android > Run workflow
- `kind=apk` → debug anahtarıyla test APK'sı (artifact olarak iner)
- `kind=aab` → Play Store için imzalı AAB; JS projesindeki aynı Secrets: `KEYSTORE_BASE64, KEYSTORE_PASSWORD, KEY_ALIAS, KEY_PASSWORD`
- Paket adı JS sürümüyle aynı: `com.eren.escapefromthechef`. **Sürüm kodu** Play'deki son sürümden büyük olmalı (varsayılan: 1000 + run numarası).
- Reklam kimlikleri için GitHub Variables: `ADMOB_APP_ID, ADMOB_REWARDED_ID, ADMOB_INTERSTITIAL_ID` (yoksa TEST reklam).
- AdMob ve Play Billing eklentileri `SERVICES.md`'deki gibi projeye ayrıca eklenmeli (`addons/`). Eklenti yokken APK yine derlenir; reklam/satın alma devre dışı kalır.
- İlk deneme için önce `apk` çalıştır, telefona kurup oyna; sonra eklentileri ekle.

## Grafik ayarı hakkında
Godot 4.5 Compatibility (OpenGL) 2D MSAA'yı desteklemez; bu yüzden "Grafik" ayarı gölgelendirme katman sayısını değiştirir (Düşük/Yüksek/Ultra). Telefon ekranlarının yüksek çözünürlüğü kenarları zaten yumuşatır.
