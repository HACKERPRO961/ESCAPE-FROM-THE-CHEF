# Escape From The Chef - Godot 4.4 portu (1. aşama)

Açma: Godot 4.4 > Import > `project.godot`. Ana sahne `main.tscn`. Çalıştır (F5).
Kontroller: ok tuşları/WASD, boşluk = zıpla; dokunmatik/fare = kaydır. Menüde sol/sağ meyve seçer.

## Bu aşamada olanlar
- Perspektif 3 şeritli koşu, 4 bölge (mutfak, buzluk, salon, fırın) görünümü
- Meyve (8 tür), şef animasyonu, kalkan/mıknatıs/x2, altın, kombo, yakın geçiş bonusu
- Mutfak engelleri: tencere, buzdolabı, raf, kesme tahtası (yapışma), yağ, boşluk, ocak, yuvarlak merdane, şefin yemeği
- Uzak engel büyütme + uyarı halkası, oyun sonu ekranı, TR/EN (cihaz diline göre), kayıt (en iyi skor, altın)

## 2. aşama (tamam)
Buzluk/salon/fırın engelleri ve etkileri (buz kayması, un körlüğü, ters kontrol, yapışkan hamur), şefin pasta/kar topu atışları ve tepsi/buz/pasta/ateş topu salvoları, altın koşusu, ses efektleri (kodla üretilir).

## Sıradaki aşamalar
3) menüler: kostüm, market, ayarlar, rozet, görev, çark, günlük ödül, yoldaşlar, etkinlikler
4) AdMob / Play Faturalandırma / Firebase skor  5) Android ve Web dışa aktarma (GamePix)

## Test (isteğe bağlı)
`godot --path . -- --state=play --bot --god --shot=/tmp/a.png --at=3` (bot ve ekran görüntüsü araçları main.gd içinde)


## Aşama 3a (menü + ilerleme sistemleri)
- `scripts/data.gd` – JS oyunundan çıkarılan sabit veriler (rozetler, hedefler, haftalık görevler, market, yoldaşlar).
- `scripts/profile.gd` – kalıcı kayıt (`user://profile.json`): altın/elmas, meyveler, XP/seviye, rozet, hedef, koşu görevleri, haftalık görevler, günlük ödül, şans çarkı, yoldaşlar, yerel top-10.
- `scripts/screens.gd` – ekranlar: ana menü (kademeli açılan butonlar), karakter seçimi/satın alma, market, hedefler, rozetler, profil, hub (günlük/çark/yoldaş/görev), ayarlar (dil, ses, titreşim, sıfırla), yerel skorlar.
- Test argümanları: `--state=select|shop|goals|badges|prof|hub|set|lb --hub=0..3 --bank= --gems= --on=id1,id2`
- Henüz yok: kostümler (menüde "Yakında"), Yılbaşı etkinliği, reklam/satın alma/Firebase (Aşama 4), export (Aşama 5).

## Aşama 3b (kostümler + Yılbaşı)
- `scripts/cv.gd` – Canvas2D benzeri yol çizici (JS kostüm çizimlerini birebir taşımak için).
- `scripts/skins.gd` – 16 kostüm (8 meyve × 2: siber, vampir, ninja, rockçı, korsan, astronot, prenses/kral, büyücü, şövalye) + 3 Yılbaşı aksesuarı (Noel Baba şapkası, atkı, ışıklı çam şapkası).
- Kostüm ekranı (menüde KOSTÜM): meyveler arası ok ile gezinme, önizleme, elmasla satın alma (10 / 20 elmas), tak/çıkar.
- Yılbaşı etkinliği: 20 Aralık – 4 Ocak arası otomatik açılır; kar, ışık dizisi, +100 altın hoş geldin hediyesi, menüde YILBAŞI butonu ve hub'da YILBAŞI sekmesi (aksesuar satışı).
- Test argümanları: `--evt` (etkinliği zorla aç), `--noevt` (kapat), `--state=cos --view=0..7 --cprev=0..2`, `--on=cact,cslot_1,evb_0`.

## Aşama 4–5
Bkz. `SERVICES.md` (reklam, satın alma, skor tablosu) ve `EXPORT.md` (Web/Android export).
