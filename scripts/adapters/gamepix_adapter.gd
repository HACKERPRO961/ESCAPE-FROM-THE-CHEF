extends RefCounted
# GamePix (web) adaptoru. HTML kabugunda GamePix SDK yuklu olmalidir (bkz. docs/GODOT-WEB.md).
# DIKKAT: Tarayicida denenmedi.

var svc
var _keep: Array = []

func setup(s) -> void:
	svc = s
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("""
	window.__gx = {
	  rw: function(cb){ try{ GamePix.ads.reward().then(function(r){cb(!!(r&&r.success))}, function(){cb(false)}) }catch(e){cb(false)} },
	  it: function(cb){ try{ GamePix.ads.interstitial().then(function(){cb(true)}, function(){cb(true)}) }catch(e){cb(true)} },
	  loaded: function(){ try{ GamePix.lifecycle.loaded() }catch(e){} },
	  start: function(){ try{ GamePix.lifecycle.gameStart() }catch(e){} },
	  score: function(v){ try{ GamePix.updateScore(v) }catch(e){} },
	  moment: function(rec){ try{ rec ? GamePix.happyMoment('new_record') : GamePix.sadMoment('game_over') }catch(e){} }
	};
	""", true)
	JavaScriptBridge.eval("window.__gx.loaded()", true)

func reward(ok: Callable, fail: Callable) -> void:
	var cb := JavaScriptBridge.create_callback(func(args):
		if args.size() > 0 and args[0]:
			ok.call()
		else:
			fail.call(""))
	_keep.append(cb)
	var w = JavaScriptBridge.get_interface("__gx")
	w.rw(cb)

func inter(done: Callable) -> void:
	var cb := JavaScriptBridge.create_callback(func(_a): done.call())
	_keep.append(cb)
	var w = JavaScriptBridge.get_interface("__gx")
	w.it(cb)

func moment(rec: bool, score: int) -> void:
	JavaScriptBridge.eval("window.__gx.score(%d); window.__gx.moment(%s)" % [score, "true" if rec else "false"], true)

func start() -> void:
	JavaScriptBridge.eval("window.__gx.start()", true)
