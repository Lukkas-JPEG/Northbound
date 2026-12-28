class_name DebugKeys
extends RefCounted
var game: Node
const HOURS := [5.,6.2,8.,12.,15.,17.7,18.8,20.,22.,1.]

func key(code: Key) -> void:
	var ui: Helm=game.ui
	var air: Climate=game.climate
	match code:
		KEY_F1: ui.perf=not ui.perf
		KEY_F2: ui.show_hud=not ui.show_hud
		KEY_F3:
			var best := 99.0
			for h: float in HOURS:
				var gap := fposmod(h-air.hours,24)
				if gap>.1: best=minf(best,gap)
			air.hours=fmod(air.hours+best,24)
		KEY_F4:
			air.weather=(air.weather+1)%Climate.NAMES.size()
			air.manual=true
			if air.weather>=8: air.hours=22
		KEY_F6: game.ice.reset()
		KEY_F7: air.trigger()
		KEY_F9:
			game.ice.debug=not game.ice.debug
			for sheet in game.ice.patches: game.ice.rebuild(sheet)
		KEY_F10:
			ui.photo=not ui.photo
			ui.get_tree().paused=ui.photo
