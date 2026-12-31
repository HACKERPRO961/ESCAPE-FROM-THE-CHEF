class_name Music
extends Node
# Prosedurel muzik: kod ile uretilir (dosya yok). Kare basina kucuk parcalar halinde uretilir (web'de takilma olmasin).
const RATE := 22050
var tracks := {}       # ad -> AudioStreamWAV
var building := ""
var buf := PackedByteArray()
var pos := 0
var total := 0
var cfg := {}
var player: AudioStreamPlayer
var cur := ""
var queue := ["menu", "run"]
var enabled := true
var vol_db := -9.0

const CH := [[110.0, 0.5], [87.31, 0.5], [130.81, 0.5], [98.0, 0.5]]   # Am F C G koklari
const MEL := [12, -1, 10, 12, -1, 7, -1, 10, 7, -1, 5, 7, -1, 3, 5, -1, 12, -1, 10, 12, 15, -1, 12, 10, 7, -1, 10, -1, 12, -1, -1, -1]

func _ready() -> void:
	player = AudioStreamPlayer.new()
	player.volume_db = vol_db
	add_child(player)

func _tri(x: float) -> float:
	return absf(fposmod(x, 1.0) * 4.0 - 2.0) - 1.0

func _sq(x: float) -> float:
	return 1.0 if fposmod(x, 1.0) < 0.5 else -1.0

func _begin(name: String) -> void:
	building = name
	var step := 0.19 if name == "run" else 0.3
	cfg = {"step": step, "n": 32}
	total = int(RATE * step * 32.0)
	buf = PackedByteArray()
	buf.resize(total * 2)
	pos = 0

func _chunk() -> void:
	var run: bool = building == "run"
	var step: float = cfg.step
	var end := mini(pos + 7000, total)
	for i in range(pos, end):
		var t := float(i) / RATE
		var s := int(t / step)
		var lt := t - s * step
		var chord: int = (s / 8) % 4
		var root: float = CH[chord][0]
		var v := 0.0
		if run:
			var bf := root * (2.0 if (s % 4) == 2 else 1.0)
			v += 0.30 * _tri(bf * t) * exp(-lt * 3.0)
			if s % 2 == 0:
				v += 0.45 * sin(TAU * 52.0 * lt) * exp(-lt * 16.0)
			else:
				v += 0.06 * (randf() * 2.0 - 1.0) * exp(-lt * 45.0)
			var m: int = MEL[s % 32]
			if m >= 0:
				v += 0.11 * _sq(440.0 * pow(2.0, m / 12.0) * t) * exp(-lt * 4.5)
		else:
			var arp: int = [0, 7, 12, 7, 15, 12, 7, 12][s % 8]
			v += 0.16 * _tri(root * 2.0 * pow(2.0, arp / 12.0) * t) * exp(-lt * 3.5)
			v += 0.12 * _tri(root * t) * exp(-lt * 1.2)
			var m2: int = MEL[(s * 3) % 32]
			if m2 >= 0 and s % 2 == 0:
				v += 0.06 * sin(TAU * 440.0 * pow(2.0, (m2 - 12) / 12.0) * t) * exp(-lt * 3.0)
		buf.encode_s16(i * 2, int(clampf(v * 0.7, -1.0, 1.0) * 30000.0))
	pos = end
	if pos >= total:
		var w := AudioStreamWAV.new()
		w.format = AudioStreamWAV.FORMAT_16_BITS
		w.mix_rate = RATE
		w.stereo = false
		var pad := buf.duplicate()
		pad.resize((total + 16) * 2)   # dongu sonunda tampon disina okumayi onle
		for j in 16:
			pad.encode_s16((total + j) * 2, buf.decode_s16(j * 2))
		w.data = pad
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = total
		tracks[building] = w
		if OS.get_cmdline_user_args().has("--log"):
			print('[music] ready ', building, ' ', total)
		building = ""
		if cur != "" and player.stream != tracks.get(cur):
			player.stop()
			_play(cur)

func _process(_dt: float) -> void:
	if building == "" and not queue.is_empty():
		_begin(queue.pop_front())
	if building != "":
		_chunk()

func _play(name: String) -> void:
	if not enabled or not tracks.has(name):
		return
	if player.stream != tracks[name]:
		player.stop()
		player.stream = tracks[name]
	if not player.playing:
		player.play()

func mode(name: String) -> void:
	# name: "menu" | "run" | "" (sessiz)
	if name == cur:
		return
	cur = name
	if name == "" or not enabled:
		player.stop()
		return
	player.stop()
	_play(name)

func set_enabled(on: bool) -> void:
	enabled = on
	if not on:
		player.stop()
	elif cur != "":
		_play(cur)

func set_duck(d: bool) -> void:
	player.volume_db = vol_db - (8.0 if d else 0.0)
