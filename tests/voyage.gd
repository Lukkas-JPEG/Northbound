extends Node

var g: Node
var s: Cutter
var f: IceField
var c: Climate

func run(game: Node) -> void:
	g=game
	s=g.cutter
	f=g.ice
	c=g.climate
	if "--controls" in OS.get_cmdline_user_args():
		await control_check()
		return
	s.set_physics_process(false)
	s.rotation.y=0
	s.course=Vector2.UP
	if "--verify" in OS.get_cmdline_user_args(): await verify()
	else: await captures()
	g.shutdown()

func tap(k: Key) -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode=k
	ev.keycode=k
	ev.pressed=true
	Input.parse_input_event(ev)
	await get_tree().process_frame
	ev=ev.duplicate()
	ev.pressed=false
	Input.parse_input_event(ev)
	await get_tree().process_frame

func control_check() -> void:
	process_mode=PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	if get_tree().has_meta("returning"):
		assert(not get_tree().paused and s.head.visible and f.broken==0)
		print("PASS controls and restart")
		g.shutdown()
		return
	await tap(KEY_F)
	assert(not s.head.visible)
	await tap(KEY_SPACE)
	assert(s.cooldown>0)
	await tap(KEY_F4)
	assert(c.weather==2)
	await tap(KEY_F2)
	assert(not g.ui.show_hud)
	await tap(KEY_ESCAPE)
	assert(get_tree().paused and g.ui.menu.visible)
	get_tree().set_meta("returning",true)
	g.ui.restart()

func verify() -> void:
	await get_tree().process_frame
	g.ui.pause()
	assert(get_tree().paused)
	g.ui.pause()
	var before := s.position
	s.move(.1,1,1)
	assert(s.position!=before and s.rotation.y>0)
	s.position=Vector3(-13,0,6)
	s.rotation.y=0
	s.speed=6
	s.move(.016,1,0)
	assert(s.speed<0)
	s.position=Vector3.ZERO
	s.velocity=Vector2.ZERO
	s.turn=0
	s.drive=0
	s.speed=0
	f.set_physics_process(false)
	c.set_process(false)
	var start := Time.get_ticks_msec()
	for i in 5400:
		if i%270==0: s.ram()
		s.move(1./60,1,0)
		f._physics_process(1./60)
		c._process(1./60)
		if i%30==0: await get_tree().process_frame
		if i%600==0: print("at ",i," ",s.position," broken ",f.broken," air ",c.air," stage ",c.stage)
		if s.position.z< -171: break
	print("voyage ",s.position," broken=",f.broken," ms=",Time.get_ticks_msec()-start)
	assert(s.position.z< -169 and f.broken>20)
	for i in 1400: c._process(1./60)
	assert(c.stage==4)
	var intact := f.broken
	for i in 780:
		f.contact(Vector2(0,-i*.1),Vector2.UP,4,false,.016)
		f._physics_process(.016)
	print("retrace additional breaks ",f.broken-intact)
	assert(f.broken==intact)
	f.reset()
	var patch: IceField.Sheet=f.patches[1]
	var cell: IceField.Cell=patch.cells[patch.cells.size()>>1]
	for adj in cell.links: adj.split=true
	f.partition(patch)
	assert(f.patches.size()>7)
	print("floating patch count ",f.patches.size()-7)
	for i in 4:
		f.reset()
		await get_tree().process_frame
		print("reset objects ",Performance.get_monitor(Performance.OBJECT_COUNT)," mem ",OS.get_static_memory_usage())
	print("PASS")

func shot(title: String,frames:=28) -> void:
	for i in frames: await RenderingServer.frame_post_draw
	var im: Image=g.sea.get_texture().get_image()
	im.save_png("res://captures/"+title+".png")
	im.resize(620,349,Image.INTERPOLATE_LANCZOS)
	im.save_png("res://captures/"+title+"-sm.png")
	print(title," fps ",Engine.get_frames_per_second()," draws ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," mem ",OS.get_static_memory_usage()," objects ",Performance.get_monitor(Performance.OBJECT_COUNT))

func measure(title: String,n: int) -> void:
	for i in 70: await RenderingServer.frame_post_draw
	var start := Time.get_ticks_usec()
	for i in n: await RenderingServer.frame_post_draw
	print(title," average FPS ",1000000.0*n/(Time.get_ticks_usec()-start))

func captures() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures"))
	s.rotation.y=-.71
	s.course=Vector2(sin(.71),-cos(.71))
	c.manual=true
	c.hours=11.7
	await measure("harbor",120)
	await shot("day",20)
	var hud := get_viewport().get_texture().get_image()
	hud.resize(800,450)
	hud.save_png("res://captures/hud.png")
	g.ui.pause()
	for k in 4: await RenderingServer.frame_post_draw
	var menu := get_viewport().get_texture().get_image()
	menu.resize(960,540)
	menu.save_png("res://captures/menu.png")
	assert(g.ui.menu.position.x>300 and g.ui.menu.position.y>90)
	g.ui.pause()
	c.hours=17.65
	await shot("gold")
	c.hours=22
	await shot("night",50)
	c.hours=10
	s.rotation.y=0
	s.position.z=-39
	s.speed=6
	g.camera.focus=s.position
	var before := Time.get_ticks_usec()
	for i in 170:
		if i==80: s.ram()
		s.move(1./60,1,0)
		if i%2==0: await RenderingServer.frame_post_draw
	print("fracture run FPS ",85000000.0/(Time.get_ticks_usec()-before))
	await shot("pack",3)
	print("pack pos ",s.position," breaks ",f.broken)
	c.trigger()
	c.stage=2
	c.storm=1
	c.air=Climate.AIR[7]
	await shot("blizzard",68)
	s.position=Vector3(-5,0,-172)
	g.camera.focus=s.position+Vector3(0,0,-5)
	while fmod(c.elapsed,2.4)>.65: await RenderingServer.frame_post_draw
	await shot("wreck",8)
	c.stage=4
	c.storm=0
	c.air=Climate.AIR[0]
	c.weather=0
	s.position=Vector3(-6,0,-197)
	g.camera.focus=s.position
	g.animals.surface()
	g.animals.cycle=3.65
	await shot("wildlife",32)
	print("captures finished")
