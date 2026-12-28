class_name Harbor
extends Model

var rng := RandomNumberGenerator.new()
var land: Array[PackedVector2Array] = []
var chimneys: Array[Vector3] = []
var beacon: SpotLight3D
var colors := ["b63727","efab32","428478","44729b","962f2a"]

func coast(points: Array, h := 1.25, forest := false) -> void:
	var poly := PackedVector2Array()
	var center := Vector2.ZERO
	for i in range(0,points.size(),2):
		var v := Vector2(points[i],points[i+1])
		poly.append(v)
		center += v
	center /= poly.size()
	land.append(poly)
	var ids := Geometry2D.triangulate_polygon(poly)
	for i in range(0,ids.size(),3):
		tri(at(poly[ids[i]],h),at(poly[ids[i+1]],h),at(poly[ids[i+2]],h),SNOW)
	for i in poly.size():
		var a := poly[i-1]
		var b := poly[i]
		var da := (a-center).normalized()
		var db := (b-center).normalized()
		quad(at(a,h),at(b,h),at(b+db*.32,h-.42),at(a+da*.32,h-.42),"cfebfa")
		quad(at(a+da*.32,h-.42),at(b+db*.32,h-.42),at(b,h),at(a,h),"cfebfa")
		quad(at(a+da*.32,h-.42),at(b+db*.32,h-.42),at(b+db*2,-1.6),at(a+da*2,-1.6),"485675")
		quad(at(a+da*2,-1.6),at(b+db*2,-1.6),at(b+db*.32,h-.42),at(a+da*.32,h-.42),"485675")
		quad(at(a+da*2,-1.6),at(b+db*2,-1.6),at(b+db*8,-6),at(a+da*8,-6),"27899a")
		quad(at(a+da*8,-6),at(b+db*8,-6),at(b+db*2,-1.6),at(a+da*2,-1.6),"27899a")
		for j in ceili(a.distance_to(b)/1.6):
			var v := a.lerp(b,rng.randf())+da*rng.randf_range(.15,2.3)
			var r := rng.randf_range(.5,2.25)
			var y := rng.randf_range(-.7,.32)
			solid(at(v,y),Vector3(r*1.6,r,r),["354763","566581","75829a"][rng.randi()%3],6,.68)
			if y+r*.5>.12:
				solid(at(v,y+r*.48),Vector3(r*1.17,.26,r*.76),SNOW,7,.77)
	if forest:
		for i in 160:
			var v := center+Vector2(rng.randf_range(-13,13),rng.randf_range(-12,12))
			if Geometry2D.is_point_in_polygon(v,poly): pine(at(v,h),rng.randf_range(1.4,6.6))

func at(v: Vector2,h: float) -> Vector3:
	return Vector3(v.x,h,v.y)

func pine(p: Vector3,h: float) -> void:
	solid(p+Vector3.UP*h*.21,Vector3(.27,h*.45,.27),WOOD,5)
	for i in 4:
		var w := (.54-.085*i)*h*(.97+.12*sin(p.x+float(i)*2.4))
		var top := p+Vector3.UP*h*(.33+.155*i)+Vector3(.031*sin(p.z)*i,0,.02*cos(p.x)*i)
		if h>3.7 and i<3:
			for j in 5:
				var phi := j*TAU/5+p.z+i
				var tip := Vector3(cos(phi),0,sin(phi))
				var bough := top+tip*w*.31-Vector3.UP*h*.093
				solid(bough,Vector3(w*.39,h*.19,w*.43),"154250",5,.12,Vector3(.12,phi,.18))
				solid(bough+Vector3.UP*h*.038,Vector3(w*.36,h*.142,w*.41),"d0e6ee",6,.28,Vector3(.1,phi,.23))
		solid(top,Vector3(w,.39*h,w),["103748","18505a","216065","317576"][i],7,.055)
		solid(top+Vector3.UP*h*.077,Vector3(w*.89,.34*h,w*.89),["a7d3e6","c3e3f0","deeff6",SNOW][i],7,.035)
	solid(p,Vector3(h*.5,.47,h*.43),SNOW,8,.45)

func cottage(x: float,z: float,yaw: float,col: String,s := 1.0) -> void:
	var m := part(self,Vector3(x,1.25,z),yaw)
	m.scale *= s
	m.solid(Vector3(0,1.55,0),Vector3(5,3.25,5.5),col)
	for i in [-1,1]:
		var k := float(i)
		m.solid(Vector3(0,3.1,k*2.74),Vector3(3.52,3.52,.16),col,4,1,Vector3(0,0,PI/4))
		m.solid(Vector3(k*1.49,4,0),Vector3(3.85,.32,6.45),IRON,4,1,Vector3(0,0,-k*.66))
		m.solid(Vector3(k*1.49,4.29,0),Vector3(4.13,.55,6.55),SNOW,4,.98,Vector3(0,0,-k*.66))
		m.solid(Vector3(k*2.44,1.5,2.77),Vector3(.22,3.2,.16),SNOW)
		for j in [-1,1]:
			var win := part(m,Vector3(k*2.53,1.67,j*1.32),k*PI/2)
			window(win)
		window(part(m,Vector3(k*1.55,1.59,2.8)))
	for i in 14:
		m.solid(Vector3(-2.32+i*.355,1.54,2.765),Vector3(.044,3,.055),Color(col).darkened(.15).to_html(false))
	m.solid(Vector3(0,1.17,2.84),Vector3(1.25,2.35,.16),IRON)
	m.solid(Vector3(0,1.74,2.95),Vector3(.67,.65,.1),GOLD,4,1,Vector3.ZERO,true)
	m.solid(Vector3(0,3.72,2.91),Vector3(.85,.85,.15),GOLD,4,1,Vector3.ZERO,true)
	m.solid(Vector3(0,.14,3.18),Vector3(1.68,.26,.86),WOOD)
	m.solid(Vector3(-1.28,5,-1),Vector3(.77,2.45,.84),"633c3b")
	m.solid(Vector3(-1.28,6.25,-1),Vector3(.94,.3,1),IRON)
	chimneys.append(m.to_global(Vector3(-1.28,6.5,-1)))
	m.lamp(Vector3(0,1.76,3.7),6,4)
	m.finish()

func window(m: Model) -> void:
	m.solid(Vector3.ZERO,Vector3(1.17,1.36,.16),"fff1c7")
	m.solid(Vector3(0,0,.1),Vector3(.96,1.12,.1),GOLD,4,1,Vector3.ZERO,true)
	m.solid(Vector3(0,0,.17),Vector3(.092,1.16,.06),WOOD)
	m.solid(Vector3(0,.1,.17),Vector3(1,.09,.06),WOOD)
	m.solid(Vector3(0,-.65,.2),Vector3(1.32,.17,.44),SNOW)
	m.finish()

func pier(x: float,z: float,n: int) -> void:
	land.append(PackedVector2Array([Vector2(x-1.4,z),Vector2(x+1.4,z),Vector2(x+1.4,z+n*.52),Vector2(x-1.4,z+n*.52)]))
	for i in n:
		var p := Vector3(x,.98,z+i*.52)
		solid(p,Vector3(3.05,.37,.49),["996244","ab7650","bc865a"][rng.randi()%3])
		if i%6==0:
			for k in [-1,1]:
				var post := p+Vector3(k*1.42,.64,0)
				solid(post-Vector3.UP,Vector3(.36,2.2,.36),WOOD,7)
				solid(post+Vector3.UP*.14,Vector3(.4,.13,.4),SNOW,7)
				if i>0 and k==-1:
					var mid := post+Vector3(0,-.36,-1.56)
					pole(post,mid,.08,"dfaf74")
					pole(mid,post-Vector3(0,0,3.12),.08,"dfaf74")
		if i%11==3:
			solid(p+Vector3(-.82,.71,0),Vector3(.85,1.05,.85),WOOD,9)
			for y in [.4,1.02]: solid(p+Vector3(-.82,y,0),Vector3(.91,.12,.91),IRON,9)
		if i%13==2:
			solid(p+Vector3(.74,.68,0),Vector3(1,.98,1),"bf854f")
			pole(p+Vector3(.25,.22,.52),p+Vector3(1.22,1.15,.52),.12,WOOD)
	var end := Vector3(x+1.31,1,z+(n-1)*.52)
	solid(end+Vector3.UP*1.55,Vector3(.17,3.1,.17),IRON)
	solid(end+Vector3.UP*3,Vector3(.58,.8,.58),GOLD,4,1,Vector3.ZERO,true)
	solid(end+Vector3.UP*3.54,Vector3(.95,.37,.95),IRON,6,.23)
	lamp(end+Vector3.UP*2.92,7,5)
	var skiff := part(self,end+Vector3(1.64,-.74,-3),-.09)
	skiff.solid(Vector3.ZERO,Vector3(1.9,.84,5.35),"b5502d",8,1.17)
	skiff.solid(Vector3.UP*.44,Vector3(1.82,.08,5.4),IRON,8)
	for k in [-1,0,1]: skiff.solid(Vector3(0,.52,k*1.25),Vector3(1.5,.15,.47),WOOD)
	skiff.finish()

func tower() -> void:
	var m := part(self,Vector3(16,1.25,-9))
	for i in 3:
		var r := 5.1-i*.68
		m.solid(Vector3.UP*(i*3+1.5),Vector3(r,3,r), "c43221" if i==1 else "fff1d2",12,(r-.68)/r)
		m.solid(Vector3(0,i*3+1.55,r*.47),Vector3(.72,1.23,.28),IRON)
	m.solid(Vector3.UP*9,Vector3(4.98,.55,4.98),IRON,12)
	m.solid(Vector3.UP*10.48,Vector3(3,2.42,3),GOLD,12,1,Vector3.ZERO,true)
	for i in 12:
		var d := Vector3(cos(i*PI/6),0,sin(i*PI/6))
		m.solid(d*1.52+Vector3.UP*10.5,Vector3(.16,2.5,.16),IRON)
		m.solid(d*2.32+Vector3.UP*9.7,Vector3(.11,1,.11),IRON)
		m.pole(d*2.32+Vector3.UP*10.2,d.rotated(Vector3.UP,PI/6)*2.32+Vector3.UP*10.2,.105,IRON)
	m.solid(Vector3.UP*12.3,Vector3(4.4,1.59,4.4),"be342a",12,.28)
	m.solid(Vector3.UP*13.5,Vector3(.19,1.3,.19),IRON)
	m.lamp(Vector3.UP*10.5,10,7)
	beacon=SpotLight3D.new()
	m.add_child(beacon)
	beacon.position.y=10.5
	beacon.spot_range=45
	beacon.spot_angle=14
	beacon.light_color=Color("ffe3a4")
	beacon.light_energy=32
	beacon.rotation.x=-.31
	m.finish()

func _ready() -> void:
	rng.seed=7281
	coast([-52,-42,-23,-41,-19,-34,-11,-31,-7,-24,-3,-20,-5,-15,-11,-13,-10,-9,-17,-6,-21,-7,-26,-2,-29,2,-39,6,-52,5])
	coast([10,-14,13,-20,23,-24,26,-20,34,-19,42,-9,39,2,28,4,23,0,18,-2,12,-3,9,-8])
	coast([-36,12,-25,10,-18,14,-17,18,-11,22,-9,31,-39,33],2.2,true)
	coast([16,21,20,15,26,13,30,10,42,14,41,32,24,32],2.4,true)
	for i in 210:
		var v := Vector2(rng.randf_range(-43,39),rng.randf_range(-39,-6))
		if (v.y < -25 or v.x < -30 or v.x>27 or (v.x>10 and v.y< -16)) and (Geometry2D.is_point_in_polygon(v,land[0]) or Geometry2D.is_point_in_polygon(v,land[1])):
			pine(at(v,1.25),rng.randf_range(2,7.9))
	for v in [Vector2(-9,-21),Vector2(-11,-23),Vector2(-20,-9),Vector2(-25,-7),Vector2(12,-12),Vector2(20,-14),Vector2(26,-7),Vector2(28,-4)]:
		pine(at(v,1.25),rng.randf_range(3.4,5.7))
	cottage(-15,-15,.27,colors[0])
	cottage(-23,-14,.57,colors[1],1.08)
	cottage(-20,-22,-.15,colors[2])
	cottage(-28,-21,.32,colors[3],1.21)
	cottage(-8,-18,.51,colors[3],.64)
	cottage(-28,-7,.65,colors[4],.69)
	cottage(23,-9,-.42,colors[0],.85)
	for i in 35:
		var x := -29+i*.56
		solid(Vector3(x,1.25,-10.8+sin(x*.64)),Vector3(2.31,.074,1.67),"c5d5de",8)
		if i%3==0 and i<18:
			var a := Vector3(x,1.85,-9+sin(x*.64))
			solid(a,Vector3(.2,1.4,.19),WOOD)
			pole(a,a+Vector3(1.68,0,sin((x+1.68)*.64)-sin(x*.64)),.15,WOOD)
	pier(-13,-12,29)
	pier(-23,-8,26)
	pier(20,-4,19)
	tower()
	for i in 41:
		var a := Vector3(rng.randf_range(11.7,25.3),1.24,rng.randf_range(-12,-4.8))
		if a.distance_to(Vector3(16,1,-9))<3: continue
		if not Geometry2D.is_point_in_polygon(Vector2(a.x,a.z),land[1]): continue
		solid(a,Vector3(1.83,rng.randf_range(.25,.73),1.13),"e5f3ff",9,.47)
		if i%4==0:
			for j in 7:
				pole(a,a+Vector3(rng.randf_range(-.49,.49),rng.randf_range(.36,.95),rng.randf_range(-.27,.27)),.074,"755047")
	for i in 9:
		var a := Vector3(13+i*.89,1.76,-4.76+sin(i*.73)*.39)
		solid(a,Vector3(.19,1.18,.21),WOOD)
		if i<8:
			for y in [0,.35]: pole(a+Vector3.UP*y,a+Vector3(.89,y,(sin((i+1)*.73)-sin(i*.73))*.39),.135,"a87150")
	var crane := Vector3(-21.7,1,-4)
	pole(crane,crane+Vector3.UP*4.4,.34,WOOD)
	pole(crane+Vector3.UP*2.5,crane+Vector3(3,4.7,0),.27,WOOD)
	pole(crane+Vector3.UP*4.4,crane+Vector3(3,4.7,0),.091,IRON)
	for i in 8:
		pole(crane+Vector3(3,4.7,0),crane+Vector3(2.2+i*.2,1.42,.38*sin(i*2)),.045,"af976a")
	for j in 5:
		solid(crane+Vector3(2.95,1.4+.32*j,0),Vector3(1.54-.19*j,.062,.71-.1*j),WOOD,8)
	for i in 12:
		var z := -38.0-i*16
		var x := (1 if i%2==0 else -1)*rng.randf_range(23,33)
		coast([x-9,z-3,x-6,z-11,x+2,z-8,x+10,z-4,x+7,z+5,x+1,z+9,x-8,z+4],rng.randf_range(1.5,4),i<4)
		if i>=4:
			for j in 6:
				var h := rng.randf_range(4,15)
				var base := Vector3(x+rng.randf_range(-5,5),1.3,z+rng.randf_range(-4,4))
				var rot := Vector3(.11,j*.41,rng.randf_range(-.23,.23))
				var up := Basis.from_euler(rot).y
				var w := rng.randf_range(5,11)
				solid(base+up*h*.48,Vector3(w,h,w*.83),"2c4859" if j%2==0 else "42677c",7,.61,rot)
				solid(base+up*h*.98,Vector3(w*.65,.92,w*.55),SNOW,7,.84,rot)
				solid(base+up*h*.72,Vector3(w*.78,.34,w*.63),"b7d7e4",7,.91,rot)
	finish()

func blocked(v: Vector2) -> bool:
	if absf(v.x)>49 or v.y>37 or v.y< -239: return true
	for poly in land:
		if Geometry2D.is_point_in_polygon(v,poly): return true
	return false
