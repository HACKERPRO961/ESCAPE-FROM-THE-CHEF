class_name HudNode
extends Node2D
# HUD ayri bir katman: saniyede ~12 kez yeniden cizilir (her karede degil).
# Yavas telefonlarda metin/ana cizim maliyetini ciddi azaltir.

var m: Node = null
var _acc := 0.0
var _lp := false
var _lc := -1

func _process(delta: float) -> void:
	if m == null:
		return
	_acc += delta
	var force: bool = m.paused != _lp or int(m.coins) != _lc
	if _acc >= 0.085 or force:
		_acc = 0.0
		_lp = m.paused
		_lc = int(m.coins)
		queue_redraw()

func _draw() -> void:
	if m != null and m.hud_live():
		m._hud(self)
