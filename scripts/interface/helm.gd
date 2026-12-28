class_name Helm
extends Control
var game: Node
var menu: PanelContainer
var course := 0.0
var age := 0.0
var photo := false
var show_hud := true
var perf := false
var fps := ""
const INK := Color("f7f4e7")
const NAVY := Color("102436da")

func label(text: String,px := 21) -> Label:
	var l := Label.new()
	l.text=text
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",INK)
	return l

func setup(root: Node) -> void:
	game=root
	process_mode=Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	menu=PanelContainer.new()
	add_child(menu)
	var panel := StyleBoxFlat.new()
	panel.bg_color=Color("102438f9")
	panel.set_content_margin_all(34)
	menu.add_theme_stylebox_override("panel",panel)
	menu.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu.grow_horizontal=Control.GROW_DIRECTION_BOTH
	menu.grow_vertical=Control.GROW_DIRECTION_BOTH
	var stack := VBoxContainer.new()
	stack.custom_minimum_size.x=410
	stack.add_theme_constant_override("separation",15)
	menu.add_child(stack)
	stack.add_child(label("N O R T H B O U N D",31))
	stack.add_child(label("THE LAST HARBOR   /   01",16))
	stack.add_child(HSeparator.new())
	stack.add_child(label("Master volume"))
	var volume := HSlider.new()
	volume.value=db_to_linear(AudioServer.get_bus_volume_db(0))*100
	volume.value_changed.connect(func(v: float) -> void: AudioServer.set_bus_volume_db(0,linear_to_db(v*.01)))
	stack.add_child(volume)
	stack.add_child(label("Water and landscape"))
	var quality := OptionButton.new()
	for item in ["640 × 360   ·   Pixel","850 × 480   ·   Pixel","960 × 540   ·   Soft","1440 × 810   ·   Smooth","1920 × 1080   ·   Fine"]:
		quality.add_item(item)
	quality.select(3)
	quality.item_selected.connect(settings)
	stack.add_child(quality)
	var ao := CheckBox.new()
	ao.text="Contact shading"
	ao.button_pressed=true
	ao.toggled.connect(func(on: bool) -> void: game.sky.ssao_enabled=on)
	stack.add_child(ao)
	for caption in ["Resume","Restart expedition","Quit"]:
		var btn := Button.new()
		btn.text=caption
		btn.custom_minimum_size.y=45
		stack.add_child(btn)
		match caption:
			"Resume": btn.pressed.connect(pause)
			"Restart expedition": btn.pressed.connect(restart)
			"Quit": btn.pressed.connect(game.shutdown)
	menu.hide()

func settings(i: int) -> void:
	game.camera.pixel_lock=i<2
	game.sea.size=[Vector2i(640,360),Vector2i(850,480),Vector2i(960,540),Vector2i(1440,810),Vector2i(1920,1080)][i]
	game.sea.msaa_3d=Viewport.MSAA_2X if i>=3 else Viewport.MSAA_DISABLED
	var screen: TextureRect=game.get_node("Print")
	screen.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST if i<2 else CanvasItem.TEXTURE_FILTER_LINEAR
	screen.material.set_shader_parameter("grain",.68 if i<2 else 0.0)

func restart() -> void:
	menu.hide()
	await game.silence()
	get_tree().reload_current_scene.call_deferred()

func pause() -> void:
	menu.visible=not menu.visible
	if menu.visible:
		menu.reset_size()
		menu.position=(size-menu.size)*.5
	get_tree().paused=menu.visible
	photo=false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		pause()
	elif event is InputEventKey and event.pressed and not event.echo and not menu.visible:
		game.debug.key(event.keycode)

func _process(dt: float) -> void:
	if not get_tree().paused: age+=dt
	queue_redraw()

func lettering(p: Vector2,s: String,px := 19) -> void:
	draw_string(ThemeDB.fallback_font,p+Vector2(1,2),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,NAVY)
	draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,INK)

func _draw() -> void:
	if menu.visible:
		draw_rect(Rect2(0,0,1920,1080),Color("06132464"))
		return
	if not show_hud or photo: return
	var center := Vector2(79,78)
	draw_circle(center,45,NAVY)
	draw_arc(center,38,0,TAU,60,Color("e5e0c680"),1.4,true)
	lettering(Vector2(72,58),"N",15)
	var dir: Vector2=game.cutter.course
	draw_line(center-dir*17,center+dir*21,INK,2,true)
	draw_colored_polygon(PackedVector2Array([center+dir*24,center+dir*5+dir.orthogonal()*6,center+dir*5-dir.orthogonal()*6]),Color("ff8740"))
	draw_arc(center,42,-PI/2,-PI/2+TAU*(1-game.cutter.cooldown/game.cutter.spec.recovery),54,Color("ffbf69"),3,true)
	lettering(Vector2(139,84),"78° %05.2f′ N"%(12.0-game.cutter.position.z*.038),23)
	if age<14: lettering(Vector2(489,1026),"W / S   Throttle      A / D   Steer      Space   Ram      F   Lamps      H   Horn      Wheel   Zoom      Esc   Pause")
	if perf:
		lettering(Vector2(45,163),"%d fps    %d draws    %d cells broken    %d fragments    %s   %02d h"%[Engine.get_frames_per_second(),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),game.ice.broken,game.ice.debris.size(),Climate.NAMES[game.climate.weather],game.climate.hours])
