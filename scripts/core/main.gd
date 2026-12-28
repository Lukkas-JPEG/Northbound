extends Node
@onready var sea: SubViewport = $Sea
@onready var world: Node3D = $Sea/World
@onready var camera: Lookout = $Sea/World/Camera
var harbor := Harbor.new()
var sky := Environment.new()
var sun := DirectionalLight3D.new()
var ocean := ShaderMaterial.new()

var animals := Fauna.new()
var sounds := Soundscape.new()
var ui := Helm.new()
var debug := DebugKeys.new()
var veil := ShaderMaterial.new()
@onready var climate: Climate = $Climate
var cutter := Cutter.new()
var ice := IceField.new()

func _ready() -> void:
	get_tree().auto_accept_quit=false
	sea.size = Vector2i(1440,810)
	sea.msaa_3d = Viewport.MSAA_2X
	$Print.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	$Print.texture = sea.get_texture()
	world.add_child(harbor)
	world.add_child(ice)
	cutter.harbor=harbor
	cutter.ice=ice
	world.add_child(cutter)
	camera.target=cutter
	camera.focus=Vector3(0,0,-4)
	world.add_child(sun)
	sun.rotation = Vector3(-.85,-.67,0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 113
	sun.light_angular_distance = 2.0
	sun.light_color = Color("ffe0b1")
	sun.light_energy = .72
	sky.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color = Color("91baf4")
	sky.ambient_light_energy = .68
	sky.ssao_enabled = true
	sky.ssao_radius = 1.2
	sky.tonemap_exposure=.76
	sky.glow_enabled = true
	sky.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	camera.environment = sky
	var plane := PlaneMesh.new()
	plane.size = Vector2(280,460)
	var water := MeshInstance3D.new()
	water.mesh = plane
	ocean.shader = preload("res://shaders/water.gdshader")
	water.material_override = ocean
	water.position.z = -98
	world.add_child(water)
	ocean.set_shader_parameter("lights",PackedVector2Array([Vector2(-12,2),Vector2(-22,5),Vector2(21,5),Vector2(16,-6),Vector2(-14,-9),Vector2(-22,-8),Vector2(-7,-15),Vector2(22,-4)]))
	var film := ColorRect.new()
	sea.add_child(film)
	film.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	film.mouse_filter=Control.MOUSE_FILTER_IGNORE
	veil.shader=preload("res://shaders/veil.gdshader")
	film.material=veil
	climate.initialize(self)
	world.add_child(animals)
	animals.populate(climate,cutter)
	add_child(sounds)
	sounds.initialize(climate,cutter,animals)
	var finish := ShaderMaterial.new()
	finish.shader=preload("res://shaders/print.gdshader")
	finish.set_shader_parameter("grain",0.0)
	$Print.material=finish
	debug.game=self
	add_child(ui)
	ui.setup(self)
	if "--controls" in OS.get_cmdline_user_args() or "--verify" in OS.get_cmdline_user_args() or "--capture" in OS.get_cmdline_user_args():
		var test := preload("res://tests/voyage.gd").new()
		add_child(test)
		test.run.call_deferred(self)

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST: shutdown()

func silence() -> void:
	get_tree().paused=false
	sounds.set_process(false)
	for voice: AudioStreamPlayer in sounds.get_children(): voice.stop()
	await get_tree().create_timer(.18).timeout

func shutdown() -> void:
	await silence()
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if not get_tree().paused:
		camera._unhandled_input(event)
		cutter._unhandled_input(event)
