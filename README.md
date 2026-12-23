# ESCAPE FROM THE CHEF (Godot 4.4)

Üç şeritli meyve kaçış oyunu (Subway Surfers tarzı): meyve şeften kaçar. Godot 4.4.1, 2D, kod ile çizim (`_draw`), Android + Web (GamePix).
Paket: `com.eren.escapefromthechef` · Sürüm 1.7.0 · Min SDK 24 · Hedef SDK 35

## Hızlı başlangıç
1. Godot **4.4.1** (standart) indir → Import → `project.godot` → F5.
2. Ayrıntılı çalıştırma / yayın adımları: **CALISTIR.md**
3. Android/Web export: **EXPORT.md** · Reklam, satın alma, skor tablosu, bildirim: **SERVICES.md**

## Özellikler
- 4 bölge (mutfak, buzluk, salon, fırın), 8 meyve, 16 kostüm, Yılbaşı etkinliği (20 Aralık – 4 Ocak)
- Karşılama + oynanabilir öğretici + menü turu (Ayarlar'dan tekrar açılır)
- Günlük ödül, şans çarkı, yoldaşlar, haftalık görevler, rozetler, hedefler, seviye/XP
- Market, premium, elmas paketleri; AdMob (ödüllü/geçiş), Play Faturalandırma, Firebase skor tablosu, yerel bildirim
- Müzik (kodla üretilir), ses efektleri, titreşim, duraklat, otomatik grafik düşürme
- TR/EN (cihaz diline göre; web'de İngilizce)

## Klasör yapısı
- `scripts/` oyun kodu (`main.gd` döngü, `chars.gd` karakter çizimi, `screens.gd` menüler, `guide.gd` öğretici, `music.gd`, `svc.gd` servisler, `adapters/` eklenti bağdaştırıcıları)
- `assets/` logo, ikonlar, yazı tipleri · `tools/make_gamepix.py` GamePix paketleyici
- `.github/workflows/` `android.yml` (APK/AAB), `web.yml` (Web/GamePix zip)

## Yayın öncesi yapılacaklar
- `scripts/config.gd` içindeki **test** AdMob kimliklerini kendi kimliklerinle değiştir (veya workflow'daki GitHub Variables).
- GitHub → Settings → Secrets: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`. **Anahtar dosyasını depoya koyma.**
- AdMob / Faturalandırma / Bildirim eklentileri henüz gerçek cihazda doğrulanmadı (bkz. SERVICES.md).

## Test argümanları (masaüstü)
`godot --path . -- --state=play --bot --god` · `--noob` (karşılama yok) · `--tut` `--tour` `--tutbot` · `--lang=tr|en` · `--evt` · `--fakeads` `--fakeiap` · `--shot=yol.png --at=sn`
