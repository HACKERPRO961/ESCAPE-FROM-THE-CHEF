class_name Data
extends RefCounted
# JS oyunundan aktarilan sabit tablolar

const COST := [0, 100, 200, 300, 450, 5, 10, 15]
const CUR := [0, 0, 0, 0, 0, 1, 1, 1]   # 1 = elmas
# Ozellik kilitleri: gereken oyuncu seviyesi (ekranda 'Sv N')
const UNL := {"lb": 2, "wheel": 2, "badges": 3, "goals": 3, "pets": 4, "tasks": 4}
const LX := [0, 100, 300, 650, 1100, 1800, 2800, 4200, 6200, 9000]
const LV := [["Yeni Mezun", "Fresh Graduate"], ["Çırak", "Apprentice"], ["Kalfa", "Journeyman"], ["Komi", "Commis"], ["Aşçıbaşı Yardımcısı", "Sous Chef"], ["Usta Aşçı", "Master Cook"], ["Baş Aşçı", "Head Chef"], ["Mutfak Şefi", "Kitchen Chef"], ["Yıldızlı Şef", "Star Chef"], ["Efsane Şef", "Legendary Chef"]]
const TIERX := [20, 50, 100]
const TIERC := ["#cd7f32", "#cfd8dc", "#ffc107"]
const TIERR := [40, 80, 150]

# [id, tr, en, desc_tr, desc_en, n, deger_anahtari, kademe, simge]
const BADGES := [
	["wel", "Hoşgeldin", "Welcome", "Oyuna ilk kez katıl", "Join the game", 1, "one", 0, "★"],
	["r1", "İlk Kaçış", "First Escape", "İlk koşunu bitir", "Finish your first run", 1, "tr", 0, "1"],
	["r10", "Alışkın", "Regular", "10 koşu yap", "Do 10 runs", 10, "tr", 0, "10"],
	["r50", "Kaçak", "Fugitive", "50 koşu yap", "Do 50 runs", 50, "tr", 1, "50"],
	["r200", "Kaçış Ustası", "Escape Artist", "200 koşu yap", "Do 200 runs", 200, "tr", 2, "200"],
	["s1", "Isınma", "Warm-up", "Tek koşuda 1.000 puan", "1,000 points in one run", 1000, "best", 0, "1K"],
	["s5", "Hızlanıyor", "Picking Up", "Tek koşuda 5.000 puan", "5,000 points in one run", 5000, "best", 0, "5K"],
	["s20", "Yıldız", "Star", "Tek koşuda 20.000 puan", "20,000 points in one run", 20000, "best", 1, "20K"],
	["s50", "Efsane Skor", "Legend Score", "Tek koşuda 50.000 puan", "50,000 points in one run", 50000, "best", 2, "50K"],
	["f0", "Elma Ustası", "Apple Master", "Elma ile 20.000 puan", "Score 20,000 with Apple", 20000, "f0", 2, "A"],
	["f1", "Muz Ustası", "Banana Master", "Muz ile 20.000 puan", "Score 20,000 with Banana", 20000, "f1", 2, "B"],
	["f2", "Portakal Ustası", "Orange Master", "Portakal ile 20.000 puan", "Score 20,000 with Orange", 20000, "f2", 2, "O"],
	["f3", "Çilek Ustası", "Strawberry Master", "Çilek ile 20.000 puan", "Score 20,000 with Strawberry", 20000, "f3", 2, "S"],
	["f4", "Karpuz Ustası", "Melon Master", "Karpuz ile 20.000 puan", "Score 20,000 with Melon", 20000, "f4", 2, "K"],
	["f5", "Limon Ustası", "Lemon Master", "Limon ile 20.000 puan", "Score 20,000 with Lemon", 20000, "f5", 2, "L"],
	["f6", "Ananas Ustası", "Pineapple Master", "Ananas ile 20.000 puan", "Score 20,000 with Pineapple", 20000, "f6", 2, "P"],
	["f7", "Üzüm Ustası", "Grape Master", "Üzüm ile 20.000 puan", "Score 20,000 with Grape", 20000, "f7", 2, "G"],
	["c1", "Cep Harçlığı", "Pocket Money", "Toplam 1.000 altın", "1,000 coins in total", 1000, "tc", 0, "●"],
	["c10", "Zengin", "Rich", "Toplam 10.000 altın", "10,000 coins in total", 10000, "tc", 1, "●●"],
	["c50", "Altın Kral", "Gold King", "Toplam 50.000 altın", "50,000 coins in total", 50000, "tc", 2, "●●●"],
	["d1", "Yemek Salonu", "Dining Hall", "Tek koşuda 1.200 m", "1,200 m in one run", 1200, "bd", 0, "m"],
	["d3", "Özgürlük!", "Freedom!", "Tek koşuda 3.000 m", "3,000 m in one run", 3000, "bd", 2, "M"],
	["j", "Zıpzıp", "Hopper", "Toplam 500 zıpla", "Jump 500 times", 500, "tj", 0, "↑"],
	["pu", "Güç Avcısı", "Power Hunter", "100 güç artırıcı topla", "Collect 100 power-ups", 100, "tp", 1, "+"],
	["m10", "Görev Adamı", "Mission Pro", "10 görev tamamla", "Complete 10 missions", 10, "tm", 0, "✔"],
	["m50", "Görev Ustası", "Mission Master", "50 görev tamamla", "Complete 50 missions", 50, "tm", 1, "✔✔"],
	["st3", "Düzenli", "Dedicated", "3 gün üst üste gir", "3-day streak", 3, "str", 0, "3g"],
	["st7", "Sadık", "Loyal", "7 gün üst üste gir", "7-day streak", 7, "str", 1, "7g"],
	["col", "Meyve Sepeti", "Fruit Basket", "Tüm meyveleri aç", "Unlock all fruits", 8, "have", 1, "8"],
	["sk4", "Modacı", "Fashionista", "4 kostüm topla", "Own 4 costumes", 4, "sk", 1, "♦"],
	["sk16", "Kostüm Koleksiyoncusu", "Costume Collector", "16 kostümün hepsi", "All 16 costumes", 16, "sk", 2, "♦♦"],
	["l5", "Usta Aşçı", "Master Cook", "6. seviyeye (Usta Aşçı) ulaş", "Reach level 6 (Master Cook)", 5, "lv", 1, "Sv6"],
	["l10", "Efsane Şef", "Legendary Chef", "10. seviyeye ulaş", "Reach level 10", 9, "lv", 2, "Sv10"],
]

# [id, tr, en, n, anahtar, altin, elmas]
const GOALS := [
	["d500", "500 metre koş", "Run 500 m", 500, "dv", 100, 0],
	["d1200", "Yemek salonuna ulaş (1200 m)", "Reach the dining hall (1200 m)", 1200, "dv", 200, 0],
	["d1800", "Fırına ulaş (1800 m)", "Reach the bakery (1800 m)", 1800, "dv", 300, 1],
	["d2400", "Tüm bölgeleri geç (2400 m)", "Clear every zone (2400 m)", 2400, "dv", 0, 2],
	["d3000", "KAÇ! Restoranın çıkışına ulaş (3000 m)", "ESCAPE! Reach the exit (3000 m)", 3000, "dv", 0, 5],
	["d5000", "Efsane ol: 5000 metre", "Legend: run 5000 m", 5000, "dv", 0, 8],
	["c1000", "Toplam 1000 altın topla", "Collect 1000 coins in total", 1000, "tc", 0, 1],
	["c5000", "Toplam 5000 altın topla", "Collect 5000 coins in total", 5000, "tc", 0, 3],
	["f4", "4 meyveyi aç", "Unlock 4 fruits", 4, "have", 200, 0],
	["f8", "Tüm meyveleri aç", "Unlock all fruits", 8, "have", 0, 3],
	["m10", "10 görev tamamla", "Complete 10 missions", 10, "tm", 0, 2],
]

# haftalik gorevler: [anahtar, n, tr, en, odul_tur, miktar]
const WTK := [
	["m", 3000, "Bu hafta 3000 m koş", "Run 3000 m this week", "c", 150],
	["c", 400, "Bu hafta 400 altın topla", "Collect 400 coins this week", "g", 1],
	["n", 15, "15 kıl payı kaçış yap", "Make 15 near-miss escapes", "c", 100],
	["r", 12, "Bu hafta 12 oyun oyna", "Play 12 games this week", "c", 120],
	["j", 80, "80 kez zıpla", "Jump 80 times", "c", 80],
	["b", 1500, "Tek oyunda 1500 m koş", "Run 1500 m in one game", "g", 2],
]

# kosu gorevleri: anahtar -> [tr, en, [hedefler], odul]
const POOL := {
	"coin": ["Tek koşuda {n} altın topla", "Collect {n} coins in one run", [30, 50, 80], 12],
	"dist": ["Tek koşuda {n} metre koş", "Run {n} m in one run", [400, 700, 1000], 15],
	"jump": ["Tek koşuda {n} kez zıpla", "Jump {n} times in one run", [8, 15, 25], 10],
	"slide": ["Tek koşuda {n} kez kay", "Slide {n} times in one run", [5, 10, 15], 10],
	"pu": ["Tek koşuda {n} güç artırıcı topla", "Collect {n} power-ups in one run", [1, 2, 3], 15],
}

# [ad_tr, ad_en, acik_tr, acik_en, fiyat(lar), renk, simge]
const SHOP := [
	["Kalkan", "Shield", "Sonraki koşu: kalkanla başla", "Next run: start with a shield", [120], "#29b6f6", "K"],
	["Mıknatıs", "Magnet", "Sonraki koşu: 10 sn mıknatıs", "Next run: 10 s of magnet", [100], "#ef5350", "M"],
	["Güç Uzatıcı", "Power Extender", "Mıknatıs ve x2 süresi +1 sn", "Magnet and x2 last +1 s longer", [400, 700, 1000, 1500, 2000], "#ab47bc", "+"],
	["Şef Kovucu", "Chef Repeller", "Şef daha çabuk geri çekilir", "The chef retreats faster", [500, 900, 1400], "#78909c", "C"],
]

const WSEG := [["c", 30], ["g", 1], ["c", 50], ["s", 1], ["c", 80], ["m", 1], ["c", 150], ["p", 1]]
const WWT := [22, 9, 20, 12, 15, 12, 3, 3]
const PETN := [["Ekmek", "Bread"], ["Yumurta", "Egg"], ["Peynir", "Cheese"]]
const PETD := [["Her 5. altın çift", "Every 5th coin counts double"], ["Kalkanla başla", "Start with a shield"], ["Mıknatıs verir", "Gives a magnet"]]
const PETH := [["7. gün ödülü", "Day 7 reward"], ["Şans çarkı", "Lucky wheel"], ["Haftalık görevler", "Weekly tasks"]]
