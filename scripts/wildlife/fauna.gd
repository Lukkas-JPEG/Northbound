class_name Fauna
extends Model
signal breath
var climate: Climate
var cutter: Cutter
var flock: Array[Model]=[]
var seals: Array[Model]=[]
var whale: Model
var tail: Model
var t := 0.0
var start := Vector3(6,0,-202)
var flee := 0.0
var cycle := 23.0
var dives := [0.0,0.0,0.0]

func populate(weather: Climate,ship: Cutter) -> void:
	climate=weather
	cutter=ship
	climate.cleared.connect(surface)
	cutter.horn.connect(func() -> void: flee=7)
	for i in 8:
		var bird := part(self,Vector3.ZERO)
		flock.append(bird)
		for k in [-1,1]:
			var wing := part(bird,Vector3.ZERO)
			wing.pole(Vector3.ZERO,Vector3(.47*k,.27,0),.137,SNOW)
			wing.pole(Vector3(.47*k,.27,0),Vector3(.84*k,.1,.13),.108,IRON)
			wing.finish()
		bird.solid(Vector3.ZERO,Vector3(.24,.23,.63),SNOW,6)
		bird.solid(Vector3(0,.09,-.33),Vector3(.13,.09,.25),GOLD)
		bird.finish()
	for i in 3:
		var p := Vector3([-7,7,11][i],0,[7,-12,10][i])
		var raft := part(self,p)
		raft.solid(Vector3.ZERO,Vector3(4.4,.53,3.38),"b6e7f9",8,.91)
		raft.solid(Vector3.UP*.28,Vector3(4,.13,3.1),SNOW,8,.81)
		raft.finish()
		var seal := part(raft,Vector3.UP*.5,i-1.2)
		seals.append(seal)
		var face := part(seal,Vector3(0,.32,-.7))
		face.solid(Vector3.ZERO,Vector3(.68,.56,.61),"9d9999",8,.78)
		for k in [-1,1]:
			face.solid(Vector3(.19*k,.09,-.26),Vector3(.107,.13,.12),"111623",7)
			seal.solid(Vector3(.41*k,-.05,-.26),Vector3(.37,.12,.69),"425061",6)
		face.solid(Vector3(0,-.04,-.31),Vector3(.2,.12,.14),IRON)
		face.finish()
		seal.solid(Vector3.ZERO,Vector3(.91,.64,1.96),"717d89",9,.67)
		seal.finish()
	whale=part(self,start,-1.02)
	whale.solid(Vector3.ZERO,Vector3(3.74,2.34,11.4),"25394e",14,.73)
	whale.solid(Vector3(0,.57,-.25),Vector3(2.68,1.56,8.63),"394d61",11,.6)
	whale.solid(Vector3(0,1.31,2.53),Vector3(.32,.89,1.22),IRON,6,.26,Vector3(.42,0,0))
	tail=part(whale,Vector3(0,0,4))
	for k in [-1,1]:
		whale.solid(Vector3(k*1.94,-.13,-1),Vector3(2.4,.34,1.15),IRON,6,.73,Vector3(0,-k*.64,0))
		tail.solid(Vector3(1.18*k,0,2.4),Vector3(3.36,.45,1.58),IRON,7,.65,Vector3(0,-k*.43,0))
	tail.solid(Vector3(0,0,1),Vector3(1.52,.83,3.45),IRON,8,.75)
	tail.finish()
	whale.finish()

func surface() -> void:
	start=Vector3(clampf(cutter.position.x-10,-13,6),0,minf(-180,cutter.position.z-8))
	cycle=0

func _process(dt: float) -> void:
	t+=dt
	flee=maxf(0,flee-dt)
	for i in flock.size():
		var bird := flock[i]
		var angle := t*(.2+i*.013)+i*1.7
		var glide := Vector3(-11+cos(angle)*(9+i),5+sin(angle*3)+flee+climate.air.z*34,5*sin(angle)+i*.9-7)
		var perch := Vector3(-13,1.83,1-i*.82) if i%2==0 else Vector3(-15,7.23,-15)
		var rest := smoothstep(.79,.99,sin(t*.21+i)) if flee<=0 and climate.air.z<.25 else 0.0
		bird.position=glide.lerp(perch,rest)
		bird.visible=climate.air.z<.58
		bird.rotation.y=-angle-PI/2
		for k in 2:
			var wing := bird.get_child(k) as Model
			wing.rotation.z=(1-2*k)*(.46*sin(t*8+i)*maxf(0,sin(angle*3))-.67*rest)
	for i in seals.size():
		var seal := seals[i]
		var alarm := cutter.position.distance_to(seal.get_parent_node_3d().position)<5 or flee>0 or climate.air.y>.55
		dives[i]=move_toward(dives[i],1 if alarm or sin(t*.23+i*2)>.59 else 0,dt*.57)
		var d: float=dives[i]
		seal.position=Vector3(sin(t*.79)*3*d,.55-smoothstep(.33,.57,d)*(.84+.72*maxf(0,sin(t))),-d*(4+sin(t*.34)))
		seal.get_child(0).rotation.y=.72*sin(t*1.5+i)
	cycle=fmod(cycle+dt,39)
	var a := smoothstep(0,3,cycle)*(1-smoothstep(9,14,cycle))
	whale.position=start+Vector3(cycle*.94-2,-2.83+2.92*a,-cycle*.42)
	whale.rotation.x=-.34*smoothstep(8,12,cycle)
	tail.rotation.x=.23*sin(t*2)-.6*smoothstep(9,12,cycle)
	if cycle>=4 and cycle-dt<4:
		breath.emit()
		climate.spray(whale.to_global(Vector3(0,1,-2)),1)
		if cycle<5: climate.spray(whale.to_global(Vector3(0,2,-2)),0)
