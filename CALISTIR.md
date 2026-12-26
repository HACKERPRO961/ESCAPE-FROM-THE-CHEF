# Nasıl çalıştırılır?

## A) Bilgisayarda oyna/test et (en kolay)
1. https://godotengine.org/download adresinden **Godot 4.8.1** (standart sürüm) indir.
2. Godot'u aç → **Import** → bu klasördeki `project.godot` → **Import & Edit**.
3. **F5** ile oyunu çalıştır. (Kontrol: sol/sağ ok ya da kaydır, yukarı = zıpla, aşağı = kay.)

## B) Web / GamePix paketi
Hazır paket: `gamepix-godot-escape.zip` (11.9 MB). GamePix geliştirici panelinde "Upload" ile yükle.
Kendin üretmek için (Godot'ta Project → Export Templates kurulu olmalı):
```
godot --headless --export-release Web build/web/index.html
python3 tools/make_gamepix.py build/web build/gamepix-escape-from-the-chef.zip
```
Yerelde denemek: `cd build/web && python3 -m http.server 8000` → http://localhost:8000

## C) Android (telefon)
1. Projeyi GitHub'a yükle (repo: HACKERPRO961/ESCAPE-FROM-THE-CHEF veya yeni repo).
2. Repo → **Settings → Secrets and variables → Actions** içine şunları ekle: `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD` (anahtarını kimseyle paylaşma, sohbete yapıştırma).
3. **Actions → Android → Run workflow** → önce `apk` seç → bitince **Artifacts**'tan APK'yı indirip telefona kur.
4. Çalışıyorsa `aab` seçip Play Store için AAB üret.
5. Gerçek reklam/satın alma için `SERVICES.md`'deki eklentileri kur ve `scripts/config.gd` içindeki test kimliklerini kendi AdMob kimliklerinle değiştir.

## Test argümanları (masaüstü)
`godot --path . -- --state=play --bot --god` (bot oynar, ölmez), `--lang=en`, `--evt` (

## İlk açılış akışı (yeni)
1. **Karşılama:** Domates seni karşılar, adını sorar.
2. **Oynanabilir öğretici:** şerit değiştir → zıpla → kay → altın topla → engelden kaç → şef geldi (+100 altın).
3. **Menü turu:** Oyna, altın/elmas, seviye çubuğu, Günlük, Çark, Skor, Kostüm, Rozet, Market, Hedef, Ayarlar tek tek anlatılır. Henüz açılmamış düğmelerin yanında ne zaman açılacağı yazar.
Ayarlar → "ÖĞRETİCİYİ TEKRAR AÇ" ile istediğin zaman tekrar izlenir. Test: `--noob` (atla), `--tut`, `--tour`, `--tutbot` (öğreticiyi otomatik oynar).

## v0.6 eklemeleri
- **Müzik:** Kodla üretilen menü ve koşu müziği (Ayarlar → Müzik). Dosya yok, boyuta etki etmez.
- **Duraklat:** Koşuda üstteki ⏸ düğmesi, P/Esc tuşu, Android geri tuşu; uygulama arka plana gidince otomatik duraklar.
- **Titreşim:** Çarpma ve yakalanmada (Ayarlar → Titreşim).
- **Otomatik grafik:** Yavaş telefonda kalite kendiliğinden düşer.

## Yeni (v0.6): kilit sistemi, akış, sabit hız
- İlk açılış sırası: karşılama → ana menü turu (yalnızca açık düğmeler) → oynanabilir öğretici → menü.
- Kilitli düğmeler kilit simgesi + "Sv N" ile görünür (Veri: `Data.UNL`); seviye atlayınca bir kez "YENİ AÇILDI" tanıtımı çıkar.
- Kilitli menülere hub sekmelerinden de girilemez.
- Hız: başlangıç 17, üst sınır 40 (daha heyecanlı). Oyun hızı gerçek zamanlıdır (sabit alt adımlar): grafik ayarı / düşük FPS oyunu yavaşlatmaz, hile olmaz.
- Engel çizimleri yeniden tasarlandı (kontur, gölge, ışık, detay).
- Yılbaşı etkinliği 20 Aralık – 20 Ocak arası açık (profile.gd ev_now).

## Çökme koruması (v1.0)
`scripts/guard.gd`: açılış aşamalarını diske yazar. Bir aşamada çökerse sonraki açılışta güvenli mod açılır (eklentiler yüklenmez), ekranda çöken aşama yazar (Ayarlar'da da görünür). Yeni sürümde eklentiler tekrar denenir.
Android'de eklenti teşhisi: Actions > Android > Run workflow > `only` kutusuna `admob`, `billing` veya `notify` yaz (ya da `plugins=false`).
