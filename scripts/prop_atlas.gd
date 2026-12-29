class_name PropAtlas
extends Node
# Tezgah ustu esyalarini bir kez bir dokuya pisirir; oyunda her esya tek cizim cagrisi.
# Iki cozunurluk: buyuk (yakin) ve kucuk (orta mesafe, titremeyi onler).

const CELL := 128.0
const COLS := 4
const ROWS := 4
const OX := 64.0     # hucre icinde taban ortasi
const OY := 114.0
const SCALES := [1.6, 0.5]

var baked := false
var _vps: Array = []

class Painter extends Node2D:
	var sc := 1.0
	func _draw() -> void:
		var keep := Gfx.low
		Gfx.low = false
		var off := Gfx.off
		Gfx.off = Vector2.ZERO
		for i in 16:
			var cx := float(i % PropAtlas.COLS) * PropAtlas.CELL + PropAtlas.OX
			var cy := float(i / PropAtlas.COLS) * PropAtlas.CELL + PropAtlas.OY
			draw_set_transform_matrix(Transform2D(0.0, Vector2(sc, sc), 0.0, Vector2(cx, cy) * sc))
			Props.paint(self, i, 2)
		draw_set_transform_matrix(Transform2D.IDENTITY)
		Gfx.low = keep
		Gfx.off = off

func _ready() -> void:
	for sc in SCALES:
		var vp := SubViewport.new()
		vp.size = Vector2i(int(CELL * COLS * sc), int(CELL * ROWS * sc))
		vp.transparent_bg = true
		vp.disable_3d = true
		vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		var pn := Painter.new()
		pn.sc = sc
		vp.add_child(pn)
		add_child(vp)
		_vps.append(vp)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	baked = true

func rebake() -> void:
	# GL baglami kaybolursa (uygulama arka plana gidip gelince) yeniden pisir
	for vp in _vps:
		(vp as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE
		for ch in (vp as SubViewport).get_children():
			(ch as CanvasItem).queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		rebake()

func blit(c: CanvasItem, idx: int, x: float, y: float, k: float, lod: int) -> void:
	var vi := 0 if lod >= 2 else 1
	var sc: float = SCALES[vi]
	var vp: SubViewport = _vps[vi]
	var col := float(idx % COLS)
	var row := float(idx / COLS)
	var src := Rect2(col * CELL * sc, row * CELL * sc, CELL * sc, CELL * sc)
	var dst := Rect2(x - OX * k, y - OY * k, CELL * k, CELL * k)
	var m := Color.WHITE
	if Gfx.galpha < 0.999:
		m = Color(1, 1, 1, Gfx.galpha)
	c.draw_texture_rect_region(vp.get_texture(), dst, src, m)
