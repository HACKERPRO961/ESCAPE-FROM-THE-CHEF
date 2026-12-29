class_name EvNode
extends Node2D
# Yilbasi girlandi katmani: saniyede ~8 kez cizilir (isiklar yanip soner).

var m: Node = null
var _acc := 0.0

func _process(delta: float) -> void:
	if m == null:
		return
	_acc += delta
	if _acc >= 0.12:
		_acc = 0.0
		queue_redraw()

func _draw() -> void:
	if m != null and m.ev_live():
		m._ev_garland(self)
