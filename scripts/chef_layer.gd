class_name ChefLayer
extends Node
# Sef: ic animasyonu saniyede ~15 kez bir dokuya cizilir, konum/olcek her karede ucuzca uygulanir.
# (Sef tek basina karede ~0.5 ms GDScript harcıyordu; eski telefonlarda en buyuk kalemlerden biri.)

const TW := 480.0
const TH := 360.0
const OX := 240.0
const OY := 335.0       # sefin orijini dokuda
const BASE_U := 58.0
const SC := 2.0
const ORIGIN_Y := 875.0 # sef orijininin tuvaldeki taban y'si (GY + 235)
const TOP_Y := 540.0    # dokunun tuval ust kenari

var baked := false
var _vp: SubViewport
var _pn: Painter
var _acc := 1.0
var _n := 0

class Painter extends Node2D:
	var tt := 0.0
	var mo := 0.0
	var zn := 0
	func _draw() -> void:
		Chars.chef(self, ChefLayer.OX, ChefLayer.OY, ChefLayer.BASE_U, tt, mo, zn)

func _ready() -> void:
	_vp = SubViewport.new()
	_vp.size = Vector2i(int(TW * SC), int(TH * SC))
	_vp.size_2d_override = Vector2i(int(TW), int(TH))
	_vp.size_2d_override_stretch = true
	_vp.transparent_bg = true
	_vp.disable_3d = true
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_pn = Painter.new()
	_vp.add_child(_pn)
	add_child(_vp)

func tick(delta: float, t: float, mo: float, zn: int) -> void:
	_acc += delta
	var step := 1.0 / (10.0 if Gfx.low else 15.0)
	if _acc >= step or mo != _pn.mo:
		_acc = 0.0
		_pn.tt = t
		_pn.mo = mo
		_pn.zn = zn
		_vp.render_target_update_mode = SubViewport.UPDATE_ONCE
		_pn.queue_redraw()
		_n += 1
		if _n >= 3:
			baked = true

# x_shift: sefin yatay kaymasi (px), yo: orijinin tuvaldeki y'si, u: sef olcegi
func blit(c: CanvasItem, x_shift: float, yo: float, u: float) -> void:
	var k := u / BASE_U
	var dst := Rect2(OX + x_shift - OX * k, yo - OY * k, TW * k, TH * k)
	c.draw_texture_rect(_vp.get_texture(), dst, false)
