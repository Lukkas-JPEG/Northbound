class_name Climate
extends Node
signal distant
signal cleared
const NAMES := ["Clear","Snow","Heavy snow","Coastal fog","Freezing mist","Strong wind","Squall","Blizzard","Moonlit","Aurora"]
const AIR := [Vector3(0,.05,.01),Vector3(.08,.1,.05),Vector3(.56,.33,.18),Vector3(.01,.08,.63),Vector3(.11,.21,.42),Vector3(.04,.79,.13),Vector3(.67,.88,.48),Vector3(1,1,.91),Vector3(.016,.06,.04),Vector3(.03,.08,.12)]
@export var hours := 16.4
@export var day_seconds := 480.0
@export var sunlight := Gradient.new()
@export var skylight := Gradient.new()
var air := Vector3(.08,.11,.04)
var weather := 1
var timer := 0.0
var elapsed := 0.0
var stage := 0
var storm := 0.0
var phase := 0.0
var night := 0.0
var root: Node
var flakes: GPUParticles3D
var smoke: Array[GPUParticles3D]=[]
var hazard: Model
var warning: OmniLight3D
var bulbs: Array[Node]=[]
var wreck := Vector3(5,0,-182)
var manual := false

func initialize(game: Node) -> void:
	root=game
	flakes=particles(root.world,Vector3.ZERO,4200,5,Color(.96,.98,1,.85),.086,Vector3(38,4,35))
	flakes.preprocess=4
	for p: Vector3 in root.harbor.chimneys:
		smoke.append(particles(root.world,p,20,4,Color(.71,.78,.86,.16),.88))
	smoke.append(particles(root.cutter.hull,Vector3(0,4,1.88),16,2.5,Color(.34,.39,.48,.22),.56))
	bulbs=get_tree().get_nodes_in_group("bulbs")
	build_wreck()
	root.ice.fracture.connect(spray)

func particles(parent: Node3D,p: Vector3,count: int,life: float,col: Color,w: float,box:=Vector3.ZERO) -> GPUParticles3D:
	var fx := GPUParticles3D.new()
	parent.add_child(fx)
	fx.position=p
	fx.amount=count
	fx.lifetime=life
	fx.visibility_aabb=AABB(Vector3.ONE*-65,Vector3.ONE*130)
	var m := ParticleProcessMaterial.new()
	m.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents=box
	m.gravity=Vector3(.45,.83,0)
	m.scale_min=.45
	m.scale_max=1.4
	var fade := GradientTexture1D.new()
	fade.gradient=Gradient.new()
	fade.gradient.colors=PackedColorArray([col,Color(col,0)])
	m.color_ramp=fade
	fx.process_material=m
	var mesh := SphereMesh.new()
	mesh.radius=w*.5
	mesh.height=w
	mesh.radial_segments=6
	mesh.rings=3
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material=mat
	fx.draw_pass_1=mesh
	fx.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return fx

func spray(p: Vector3,k: int) -> void:
	var fx := particles(root.world,p,30,.93,Color(.91,.99,1,.94),.21+k*.046,Vector3(.63,.08,.63))
	fx.one_shot=true
	fx.explosiveness=.94
	var mat := fx.process_material as ParticleProcessMaterial
	mat.gravity=Vector3(0,-9,0)
	mat.direction=Vector3.UP
	mat.spread=72
	mat.initial_velocity_min=2
	mat.initial_velocity_max=5
	fx.finished.connect(fx.queue_free)
	fx.restart()

func build_wreck() -> void:
	hazard=Model.new()
	root.world.add_child(hazard)
	hazard.position=wreck
	hazard.rotation=Vector3(.08,-.94,-.31)
	hazard.solid(Vector3.ZERO,Vector3(5.8,4,17),"482e35",10,1.24)
	hazard.solid(Vector3.UP*1.79,Vector3(7.2,.61,20.9),Model.IRON,10)
	hazard.solid(Vector3.UP*2.13,Vector3(6.94,.21,20),Model.SNOW,10)
	hazard.solid(Vector3(0,3.45,2),Vector3(4.6,2.8,5),"877a75")
	hazard.solid(Vector3(0,4.26,2),Vector3(4.74,.91,5.1),"0c1826")
	hazard.solid(Vector3(0,4.97,2),Vector3(5.2,.44,5.6),Model.SNOW)
	hazard.pole(Vector3(0,2,-4),Vector3(0,7,-4),.35,Model.IRON)
	hazard.pole(Vector3(0,7,-4),Vector3(-2,5,-7),.24,Model.IRON)
	hazard.pole(Vector3(0,6,-4),Vector3(0,2,7),.09,Model.IRON)
	for side in [-1,1]:
		for i in 6:
			hazard.solid(Vector3(side*2.41,4.23,i*.82),Vector3(.22,1.1,.16),"524544")
			var p := Vector3(side*2.74,2.99,-i*.97)
			hazard.pole(p,p-Vector3.UP*.94,.12,Model.IRON)
			hazard.pole(p,p+Vector3(0,0,.97),.083,Model.IRON)
	hazard.solid(Vector3(.5,5.74,3.15),Vector3(1.24,2,1.53),"753e2b",9)
	hazard.solid(Vector3(.5,6.73,3.15),Vector3(1.3,.36,1.59),Model.IRON,9)
	hazard.solid(Vector3(-.6,2.58,-6.2),Vector3(1.92,1.4,1.93),"59443c",4,1,Vector3(.25,.17,.43))
	hazard.finish()
	warning=OmniLight3D.new()
	hazard.add_child(warning)
	warning.position=Vector3(0,7.56,-4)
	warning.light_color=Color.RED
	warning.omni_range=10
	var dot := MeshInstance3D.new()
	dot.mesh=SphereMesh.new()
	dot.scale*=.95
	var red := StandardMaterial3D.new()
	red.albedo_color=Color.RED
	red.emission_enabled=true
	red.emission=Color.RED
	red.emission_energy_multiplier=2.4
	dot.material_override=red
	warning.add_child(dot)
	var polygon := PackedVector2Array()
	for i in 12:
		var point := hazard.to_global(Vector3(3*cos(i*PI/6),0,9*sin(i*PI/6)))
		polygon.append(Vector2(point.x,point.z))
	root.harbor.land.append(polygon)

func trigger() -> void:
	stage=1
	phase=0
	root.cutter.position=Vector3(0,0,-154)
	root.cutter.rotation.y=0
	root.cutter.velocity=Vector2.ZERO
	root.cutter.speed=0
	root.cutter.turn=0
	root.camera.focus=root.cutter.position

func _process(dt: float) -> void:
	elapsed+=dt
	hours=fmod(hours+24*dt/day_seconds,24)
	timer+=dt
	if timer>48 and not manual:
		timer=0
		weather=[0,1,3,1,4,0,2,5,6,0,9,8][randi()%12]
		if weather>=8 and hours<20 and hours>5: weather=1
	var pos: Vector3=root.cutter.position
	if stage==0 and pos.z< -110: stage=1
	phase+=dt
	if stage==2 and (pos.z> -75 or pos.z< -209):
		stage=3
		phase=9
	if stage==1:
		storm=move_toward(storm,1,dt*.095)
		if storm>.61:
			stage=2
			distant.emit()
	elif stage==2:
		storm=move_toward(storm,1,dt*.11)
		if pos.distance_to(wreck)<19:
			stage=3
			phase=0
	elif stage==3 and phase>9:
		storm=move_toward(storm,0,dt*.105)
		if storm<=0:
			stage=4
			weather=0
			timer=0
			if pos.z< -120: cleared.emit()
	air=air.lerp(AIR[weather].lerp(AIR[7],storm),1-exp(-dt*.48))
	var wind := air.y
	var fog := air.z
	root.cutter.wind=wind
	flakes.position=pos+Vector3(-wind*8,10,-5)
	flakes.amount_ratio=air.x
	var snow := flakes.process_material as ParticleProcessMaterial
	snow.gravity=Vector3(.34+wind*4.4,-2.47,.25)
	for fx in smoke:
		var plume := fx.process_material as ParticleProcessMaterial
		plume.gravity=Vector3(.42+wind*2,.89,.2*sin(elapsed*.8))
	var h := hours/24
	var day := smoothstep(4.9,7.5,hours)*(1-smoothstep(18,20.6,hours))
	night=1-day
	root.veil.set_shader_parameter("fog",fog)
	root.veil.set_shader_parameter("snow",air.x)
	root.veil.set_shader_parameter("night",night)
	root.veil.set_shader_parameter("north",smoothstep(12,62,-pos.z))
	root.veil.set_shader_parameter("gold",maxf(0,1-absf(hours-17.8)*.55))
	root.veil.set_shader_parameter("aurora",night if weather==9 else 0.0)
	var key := sunlight.sample(h).lerp(Color("afc8e8"),fog)
	var env: Environment=root.sky
	var sun: DirectionalLight3D=root.sun
	sun.light_color=key
	sun.light_energy=(.19+.7*day)*(1-.78*fog)
	sun.rotation=Vector3(-.33-.66*maxf(0,sin((hours-6)*PI/12)),.83*cos(h*PI),0)
	env.ambient_light_color=skylight.sample(h).lerp(Color("90afd2"),fog)
	env.ambient_light_energy=.47+.19*day
	env.fog_enabled=true
	env.fog_light_color=env.ambient_light_color.lerp(key,.23)
	env.fog_light_energy=.34+.41*day
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=lerpf(54,19,fog)
	env.fog_depth_end=lerpf(126,85,fog)
	env.fog_density=.16+.32*fog
	Model.lit.emission_energy_multiplier=.18+night*2.7
	for light: OmniLight3D in bulbs:
		light.light_energy=float(light.get_meta("power"))*(.065+night*.96+minf(1,absf(hours-12)/6)*.14)
	root.harbor.beacon.rotation.y=elapsed*.51
	root.harbor.beacon.light_energy=4+24*night
	warning.visible=fmod(elapsed,2.4)<1.36
	warning.light_energy=18
	root.veil.set_shader_parameter("sos",root.camera.unproject_position(warning.global_position)/Vector2(root.sea.size))
	root.veil.set_shader_parameter("blink",1.0 if warning.visible else 0.0)
	var ocean: ShaderMaterial=root.ocean
	ocean.set_shader_parameter("storm",wind)
	ocean.set_shader_parameter("dark",night+.13)
	ocean.set_shader_parameter("sun",key*(.7-.36*night))
	ocean.set_shader_parameter("deep",Color("085579").lerp(Color("071236"),night).lerp(Color("324e68"),fog))
	ocean.set_shader_parameter("shelf",Color("27babe").lerp(Color("155793"),night))
	ocean.set_shader_parameter("boat",Vector3(pos.x,pos.z,root.cutter.speed))
	ocean.set_shader_parameter("heading",root.cutter.course)
	ocean.set_shader_parameter("beam",Vector2(-sin(elapsed*.51),-cos(elapsed*.51)))
	ocean.set_shader_parameter("head",root.cutter.head.visible)
	ocean.set_shader_parameter("aurora",night if weather==9 else 0.0)
