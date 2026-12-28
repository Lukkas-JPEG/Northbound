class_name Cutter
extends Model
signal horn
@export var spec: HullSpec = preload("res://resources/kittiwake.tres")
var speed := 0.0
var turn := 0.0
var drive := 0.0
var boost := 0.0
var cooldown := 0.0
var kick := 0.0
var wind := 0.0
var hull: Model
var pennant: Model
var radar: Model
var head: SpotLight3D
var velocity := Vector2.ZERO
var course := Vector2.UP
var harbor: Harbor
var ice: IceField

func _ready() -> void:
	rotation.y = -.71
	hull = part(self,Vector3.ZERO)
	for i in 4:
		var col: String = [IRON,"b42e17","fa4821","e6aa6a"][i]
		var y: float = [-.14,.32,.92,1.29][i]
		var w: float = [2.86,3.06,3.35,3.27][i]
		var h: float = [.68,.52,.74,.11][i]
		hull.solid(Vector3(0,y,0),Vector3(w,h,9.15),col,10,1.08 if i<3 else 1.0)
	hull.solid(Vector3(0,1.42,-3.61),Vector3(1.68,.29,1.78),IRON,7,.8)
	hull.solid(Vector3(0,1.65,-3.5),Vector3(.42,.34,.42),WOOD,8)
	hull.solid(Vector3(0,1.87,-.32),Vector3(2.63,1.13,3.7),"ffefbf")
	hull.solid(Vector3(0,2.85,-.58),Vector3(2.49,.98,2.94),"fff0ca")
	hull.solid(Vector3(0,3.42,-.58),Vector3(2.88,.24,3.32),"a82d16")
	hull.solid(Vector3(0,3.58,-.58),Vector3(2.72,.13,3.11),SNOW)
	for k in [-1,1]:
		for j in [-1,0,1]:
			hull.solid(Vector3(k*1.26,2.85,-.58+j*.9),Vector3(.08,.68,.72),GOLD,4,1,Vector3.ZERO,true)
			hull.solid(Vector3(j*.73,2.85,-.58+k*1.48),Vector3(.59,.68,.08),GOLD,4,1,Vector3.ZERO,true)
			var tire := MeshInstance3D.new()
			var ring := TorusMesh.new()
			ring.inner_radius=.195
			ring.outer_radius=.405
			ring.rings=14
			ring.ring_segments=7
			tire.mesh=ring
			var rubber := StandardMaterial3D.new()
			rubber.albedo_color=Color("1b202d")
			tire.material_override=rubber
			hull.add_child(tire)
			tire.position=Vector3(k*(1.72-absf(j)*.24),.81,j*2.17)
			tire.rotation.z=PI/2
		hull.solid(Vector3(k*1.27,3.78,-1.63),Vector3(.25,.28,.25),"ff3224" if k<0 else "32ff8c",6)
		for j in 9:
			var z := j*.91-3.64
			var end := Vector3(k*(1.55-.06*z*z),1.97,z)
			hull.pole(end-Vector3.UP*.65,end,.064,IRON)
			if j>0: hull.pole(end,Vector3(k*(1.55-.06*(z-.91)*(z-.91)),1.97,z-.91),.073,"faf6d7")
	hull.solid(Vector3(0,2.56,1.88),Vector3(1.16,2.53,1.17),"e85d21",9)
	hull.solid(Vector3(0,3.66,1.88),Vector3(1.24,.64,1.26),IRON,9)
	hull.solid(Vector3(0,1.73,3.07),Vector3(1.45,.81,1.07),WOOD)
	hull.pole(Vector3(0,3.5,0),Vector3(0,6.13,0),.13,IRON)
	hull.pole(Vector3(-.91,3.42,0),Vector3(-.91,5.11,0),.07,IRON)
	radar = part(hull,Vector3(0,4.63,0))
	radar.solid(Vector3.ZERO,Vector3(1.91,.21,.32),SNOW)
	radar.finish()
	pennant = part(hull,Vector3(0,5.8,0))
	pennant.solid(Vector3(0,0,.57),Vector3(.08,.62,1.14),"ff3a1f")
	pennant.solid(Vector3(0,0,.36),Vector3(.1,.64,.15),SNOW)
	pennant.finish()
	hull.lamp(Vector3(0,2.88,-2.34),4,2)
	head=SpotLight3D.new()
	hull.add_child(head)
	head.position=Vector3(0,3.27,-2.29)
	head.rotation.x=-.32
	head.light_color=Color("fff2c1")
	head.light_energy=14
	head.spot_range=23
	head.spot_angle=23
	for slot in ["Bow","Bridge","Stern"]:
		var marker := Marker3D.new()
		marker.name=slot
		marker.position=Vector3(0,1.5,{"Bow":-3.4,"Bridge":0,"Stern":3.1}[slot])
		hull.add_child(marker)
	hull.finish()

func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("lamps"): head.visible = not head.visible
	if e.is_action_pressed("horn"): horn.emit()
	if e.is_action_pressed("ram"): ram()

func ram() -> void:
	if cooldown<=0:
		boost=spec.ram_seconds
		cooldown=spec.recovery

func _physics_process(dt: float) -> void:
	move(dt,Input.get_axis("astern","ahead"),Input.get_axis("starboard","port"))

func move(dt: float,throttle: float,steer: float) -> void:
	boost=maxf(0,boost-dt)
	cooldown=maxf(0,cooldown-dt)
	drive=move_toward(drive,throttle,dt*1.7)
	speed+=(drive*(spec.ahead_force if drive>0 else spec.reverse_force)+(spec.ram_extra if boost>0 else 0.0)-speed*(.33+.041*absf(speed)+wind*.12))*dt
	turn=lerpf(turn,steer*(spec.helm_rate+minf(.38,absf(speed)*.07)),dt*4)
	var yaw := rotation.y+turn*dt
	var dir := Vector2(-sin(yaw),-cos(yaw))
	var pos := Vector2(position.x,position.z)
	velocity=velocity.lerp(dir*speed,dt*5)
	var dest := pos+velocity*dt
	for offset in [-3.8,-1.6,0,1.6,3.9]:
		for side in [-1,1]:
			var probe: Vector2 = dest+dir*float(offset)+dir.orthogonal()*side*(1.52-absf(offset)*.24)
			if harbor.blocked(probe):
				speed *= -.24
				velocity=Vector2.ZERO
				kick=.065
				return
	var resistance := ice.contact(dest,dir,speed,boost>0,dt)
	if resistance>0:
		kick=maxf(kick,minf(.14,resistance*.014))
		speed=move_toward(speed,0,resistance*dt)
		velocity*=.95 if boost>0 else .86
		if is_zero_approx(speed): velocity=Vector2.ZERO
		dest=pos+velocity*dt
	rotation.y=yaw
	course=dir
	position=Vector3(dest.x,0,dest.y)

func _process(dt: float) -> void:
	var t := Time.get_ticks_msec()*.001
	kick=move_toward(kick,0,dt*.34)
	hull.position.y=.063*sin(t*1.73)
	hull.rotation=Vector3(.021*sin(t*1.48)+kick+speed*.004,0,.035*sin(t*1.94)+turn*.054)
	pennant.rotation.y=.35*sin(t*6.3)+.16*cos(t*9)
	radar.rotation.y+=dt*1.6
