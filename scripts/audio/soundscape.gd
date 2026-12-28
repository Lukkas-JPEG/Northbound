class_name Soundscape
extends Node

var loops: Dictionary = {}
var clips: Dictionary = {}
var climate: Climate
var ship: Cutter
var time := 0.0
var next := 5.0
var note := 1.0
var song := 0
var last := -1.0
var random := RandomNumberGenerator.new()
const RATE := 16000

func voice(id: String,freq: float,seconds: float,repeat := false) -> void:
	var wav := AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=RATE
	var size := int(seconds*RATE)
	var bytes := PackedByteArray()
	bytes.resize(size*2)
	var low := 0.0
	var slow := 0.0
	for i in size:
		var t := float(i)/RATE
		var a := t*TAU*freq
		var hiss := random.randf_range(-1,1)
		low+=.15*(hiss-low)
		slow+=.017*(hiss-slow)
		var y := 0.0
		match id:
			"engine": y=(sin(a)*.39+.17*sin(a*2)+.09*sin(a*4))*(.77+.22*sin(a*.25))+slow
			"wash": y=(low*.52+slow)*(.65+.24*sin(PI*t)+.11*sin(t*TAU*3))
			"gale": y=(slow*2.8+.08*low+.035*sin(a+sin(t*4)))*(.76+.2*cos(t*PI))
			"horn": y=.28*sin(a)+.19*sin(a*1.498)+.13*sin(a*2.01)+.07*sin(a*3)
			"crack": y=(.57*hiss+.29*sin(a*exp(-t*2)))*exp(-t*27)+(slow*2+low)*exp(-t*4)*(.6+.4*sin(t*61))
			"creak": y=(.26*sin(a+7*sin(t*17))+.39*low)*sin(PI*t/seconds)
			"gull": y=.31*sin(a+38*sin(t*13))*(.58+.41*cos(t*21))
			"breath": y=(low+.25*hiss)*sin(PI*t/seconds)
			"key": y=(.36*sin(a)+.13*sin(a*2.003)+.05*sin(a*3.02))*exp(-t*1.07)
			"bow": y=(.25*sin(a)+.13*sin(a*1.502)+.11*sin(a*2.01))*sin(PI*t/seconds)
			"bell": y=(.27*sin(a)+.11*sin(a*2.55))*exp(-4*t)
		var attack := .002 if id=="crack" else .034
		var env := minf(1,t/attack)*minf(1,(seconds-t)/minf(.35,seconds*.3))
		bytes.encode_s16(i*2,int(clampf(y*env,-1,1)*30600))
	wav.data=bytes
	clips[id]=wav
	if repeat:
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_end=size
		loops[id]=play(id,-60)

func play(id: String,db: float,pitch := 1.0) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	add_child(player)
	player.stream=clips[id]
	player.volume_db=db
	player.pitch_scale=pitch*random.randf_range(.96,1.04)
	player.finished.connect(player.queue_free)
	player.play()
	return player

func initialize(c: Climate,s: Cutter,animals: Fauna) -> void:
	random.seed=824
	climate=c
	ship=s
	voice("engine",48,2,true)
	voice("wash",0,4,true)
	voice("gale",214,6,true)
	voice("horn",139,2.8)
	voice("crack",346,.82)
	voice("creak",111,2)
	voice("gull",887,.72)
	voice("breath",0,2)
	voice("key",261.63,4)
	voice("bow",130.81,6)
	voice("bell",635,1.7)
	s.horn.connect(func() -> void: play("horn",-10))
	c.distant.connect(func() -> void: play("horn",-17,.58))
	animals.breath.connect(func() -> void:
		if animals.whale.position.distance_to(ship.position)<34: play("breath",-9))
	s.ice.fracture.connect(func(_p: Vector3,k: int) -> void:
		if time-last>.077:
			play("crack",-6,[1.32,.84,.47][k])
			last=time)

func _process(dt: float) -> void:
	time+=dt
	var speed := absf(ship.speed)
	for v: AudioStreamPlayer in get_children():
		if v.stream==clips.key or v.stream==clips.bow: v.volume_db=move_toward(v.volume_db,-64.0 if climate.storm>.13 else (-21.0 if v.stream==clips.key else -26.0),dt*8)
	loops.engine.pitch_scale=.73+speed*.061+absf(ship.drive)*.13
	loops.engine.volume_db=-30+speed*.91
	loops.wash.volume_db=-21+speed*.62
	loops.gale.volume_db=-38+climate.air.y*26
	if time>next:
		next=time+random.randf_range(4,10)
		if ship.position.z< -22: play("creak",-26+climate.storm*11,random.randf_range(.63,1.2))
		elif climate.air.z<.4: play("gull" if random.randf()<.62 else "bell",-25)
	if time>note:
		var semis: int=[0,7,14,16,9,4,7,-3,4,11,14,7][song%12]
		var pitch := pow(2,semis/12.0)
		if climate.storm<.6:
			play("key",-21-climate.storm*35,pitch)
			if song%4==0: play("bow",-26-climate.storm*35,pitch)
		song+=1
		note=time+(22.0 if song%12==0 else random.randf_range(1.47,3.8))
