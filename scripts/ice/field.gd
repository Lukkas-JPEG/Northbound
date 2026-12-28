class_name IceField
extends Node3D

signal fracture(p: Vector3,kind: int)
var glaze := ShaderMaterial.new()
var patches: Array[Sheet] = []
var debris: Array[Chip] = []
var pool: Array[Model] = []
var debug := false
var broken := 0
var rng := RandomNumberGenerator.new()
var ship := Vector2.ZERO
var sea_time := 0.0
const TINT := ["9edee9","d4eef6","eef7ff"]
const HP := [.31,1.45,4.9]
const THICK := [.19,.39,.69]

class Cell:
	var center: Vector2
	var verts: PackedVector2Array
	var links: Array[Cell] = []
	var edge := false
	var damage := 0.0
	var seen := false
	var split := false

class Sheet:
	var mesh: Model
	var cells: Array[Cell] = []
	var kind := 0
	var free := false
	var radius := 0.0
	var motion := Vector2.ZERO
	var spin := 0.0
	var pivot := Vector2.ZERO
	var dirty := false

class Chip:
	var mesh: Model
	var vel: Vector2
	var spin: float
	var life := 17.0
	var radius: float

func v3(p: Vector2,h := 0.0) -> Vector3:
	return Vector3(p.x,h,p.y)

func xz(p: Vector3) -> Vector2:
	return Vector2(p.x,p.z)

func _ready() -> void:
	glaze.shader=preload("res://shaders/ice.gdshader")
	reset()

func reset() -> void:
	_exit_tree()
	for child in get_children(): child.queue_free()
	debris.clear()
	pool.clear()
	patches.clear()
	broken=0
	rng.seed=117
	for i in 7:
		generate(Vector2(0,-32-i*22),[0,1,1,2,1,2,0][i])
	for i in 32:
		var p := Vector2(rng.randf_range(-22,22),rng.randf_range(-17,18))
		if absf(p.x)<5 and absf(p.y)<8: continue
		var m := Model.new()
		add_child(m)
		m.position=v3(p)
		var w := rng.randf_range(.48,2.45)
		m.solid(Vector3.ZERO,Vector3(w,.36,w*.69),"bfeffe",7,.89,Vector3(.04,rng.randf()*6,.04))
		m.finish()

func generate(p: Vector2,kind: int) -> void:
	var s := Sheet.new()
	s.kind=kind
	s.mesh=Model.new()
	add_child(s.mesh)
	s.mesh.position=v3(p)
	s.radius=32
	patches.append(s)
	var step: float = [2.2,3.1,4.3][kind]
	var cols := roundi(54/step)
	var rows := roundi(21/step)
	for j in rows:
		for i in cols:
			var c := Cell.new()
			c.center=Vector2((i+.5+rng.randf_range(-.38,.38))*54/cols-27,(j+.5+rng.randf_range(-.38,.38))*21/rows-10.5)
			c.edge=i==0 or j==0 or i==cols-1 or j==rows-1
			s.cells.append(c)
	for c in s.cells:
		var poly := PackedVector2Array([Vector2(-27,-10.5),Vector2(27,-10.5),Vector2(27,10.5),Vector2(-27,10.5)])
		var near: Array[Cell]=[]
		for other in s.cells:
			var normal := other.center-c.center
			if other==c or normal.length_squared()>step*step*10: continue
			near.append(other)
			var mid := (other.center+c.center)*.5
			var out := PackedVector2Array()
			for j in poly.size():
				var a := poly[j-1]
				var b := poly[j]
				var da := normal.dot(a-mid)
				var db := normal.dot(b-mid)
				if (da>0)!=(db>0): out.append(a.lerp(b,da/(da-db)))
				if db<=0: out.append(b)
			poly=out
		c.verts=poly
		for j in poly.size():
			var mid := (poly[j-1]+poly[j])*.5
			for other in near:
				if absf(mid.distance_squared_to(other.center)-mid.distance_squared_to(c.center))<.001:
					c.links.append(other)
					break
	# Every bisector must use the original sites. Deform only once the graph is complete.
	for c in s.cells:
		for j in c.verts.size(): c.verts[j]=warp(c.verts[j],p.y)
		c.center=warp(c.center,p.y)
	rebuild(s)

func warp(v: Vector2,origin: float) -> Vector2:
	var phase := v.y+origin
	var surge := 2.65*sin(.167*v.x+.066*phase)+1.26*sin(.29*v.x-.054*phase)
	v.y-=smoothstep(6.0,10.5,absf(v.y))*signf(v.y)*(.58+.51*sin(v.x*.63+origin))
	v.y+=surge
	v.x*=.95+.073*sin(phase*.19)+.023*cos(phase*.34)
	return v

func slab(m: Model,poly: PackedVector2Array,center: Vector2,k: int,crack: float) -> void:
	var h: float=THICK[k]*.6
	var inset := minf(.11,crack*.093)
	for i in poly.size():
		var a := poly[i-1].lerp(center,inset)
		var b := poly[i].lerp(center,inset)
		m.tri(v3(center,h),v3(a,h),v3(b,h),TINT[k])
		m.quad(v3(a,h),v3(a,-.44),v3(b,-.44),v3(b,h),"69bdcf")
		if crack>.01 and i%3==0:
			m.tri(v3(a,h+.014),v3(a.lerp(b,.056),h+.014),v3(a.lerp(center,minf(1,crack*2)),h+.014),"39748a")

func rebuild(s: Sheet) -> void:
	for child in s.mesh.get_children(): child.queue_free()
	for c in s.cells:
		slab(s.mesh,c.verts,c.center,s.kind,1.0 if debug else c.damage)
	s.mesh.finish()
	if s.mesh.get_child_count()>0: s.mesh.get_child(-1).material_override=glaze
	s.dirty=false

func contact(pos: Vector2,dir: Vector2,speed: float,ramming: bool,dt: float) -> float:
	ship=pos
	var drag := 0.0
	var forward := dir if speed>=0 else -dir
	for s in patches:
		if pos.distance_squared_to(xz(s.mesh.position))>pow(s.radius+6,2): continue
		var local := (pos-xz(s.mesh.position)).rotated(s.mesh.rotation.y)
		if not s.free and absf(local.y)>19: continue
		var axis := forward.rotated(s.mesh.rotation.y)
		for c in s.cells:
			if c.split or c.center.distance_squared_to(local)>93: continue
			var touched := false
			for side in [-1,0,1]:
				if Geometry2D.is_point_in_polygon(local+axis*(4.26-absf(side)*1.18)+axis.orthogonal()*side*1.3,c.verts):
					touched=true
					break
			if not touched: continue
			if s.free:
				s.motion=s.motion.lerp(forward*speed*.88,.18)
				s.spin=clampf((c.center-s.pivot).cross(axis)*.13,-.43,.43)
				if absf(speed)<3 and not ramming: continue
			drag=maxf(drag,[2.6,6.2,14.0][s.kind]*(.54 if ramming else 1.0))
			var before := c.damage
			c.damage+=dt*(absf(speed)*.64+(9.0 if ramming else (1.1 if s.kind==1 and absf(speed)>.03 else 0.0)))
			if s.kind==2 and not ramming and absf(speed)<1.65: c.damage=before
			if (before==0 and c.damage>0) or int(before*2)!=int(c.damage*2):
				s.dirty=true
				for neighbor in c.links:
					neighbor.damage=maxf(neighbor.damage,minf(.32,c.damage*.43))
			if c.damage>=HP[s.kind]:
				c.split=true
				s.dirty=true
				scatter(s,c,forward)
	return drag

func scatter(s: Sheet,c: Cell,dir: Vector2) -> void:
	var k := s.kind
	broken+=1
	fracture.emit(s.mesh.to_global(v3(c.center,.28)),k)
	for i in range(0,c.verts.size(),2):
		if debris.size()>=110: recycle(0)
		var d := Chip.new()
		d.mesh=Model.new() if pool.is_empty() else pool.pop_back()
		if not d.mesh.get_parent(): add_child(d.mesh)
		d.mesh.visible=true
		var poly := PackedVector2Array([c.center,c.verts[i-1],c.verts[i]])
		if i+1<c.verts.size(): poly.append(c.verts[i+1])
		var center := Vector2.ZERO
		for v in poly: center+=v
		center/=poly.size()
		for j in poly.size(): poly[j]=(poly[j]-center)*.84
		slab(d.mesh,poly,Vector2.ZERO,k,0)
		d.mesh.finish()
		d.mesh.position=s.mesh.to_global(v3(center))
		d.mesh.rotation=s.mesh.rotation
		d.radius=.51+.16*k
		var side := signf(dir.orthogonal().dot(xz(d.mesh.position)-ship))
		d.vel=dir*rng.randf_range(.5,2.4)+dir.orthogonal()*side*rng.randf_range(2,5)
		d.spin=rng.randf_range(-1.4,1.4)
		debris.append(d)

func recycle(i: int) -> void:
	var m := debris[i].mesh
	for child in m.get_children(): child.queue_free()
	m.visible=false
	pool.append(m)
	debris.remove_at(i)

func partition(s: Sheet) -> void:
	var rest: Array[Cell]=[]
	for c in s.cells:
		c.seen=false
		if not c.split: rest.append(c)
		else: c.links.clear()
	s.cells=rest
	var kept: Array[Cell]=[]
	for c in rest:
		if c.seen: continue
		var chunk: Array[Cell]=[c]
		c.seen=true
		var anchor := false
		var pivot := Vector2.ZERO
		var idx := 0
		while idx<chunk.size():
			var item := chunk[idx]
			idx+=1
			anchor=anchor or item.edge
			pivot+=item.center
			for other in item.links:
				if not other.split and not other.seen:
					other.seen=true
					chunk.append(other)
		if (anchor and not s.free) or (s.free and kept.is_empty()):
			kept.append_array(chunk)
			continue
		var f := Sheet.new()
		f.cells=chunk
		f.free=true
		f.pivot=pivot/chunk.size()
		f.radius=36
		f.mesh=Model.new()
		add_child(f.mesh)
		f.mesh.transform=s.mesh.transform
		f.kind=s.kind
		f.motion=Vector2(.22,.11)
		f.spin=.041
		patches.append(f)
		rebuild(f)
	s.cells=kept
	rebuild(s)

func _physics_process(dt: float) -> void:
	sea_time+=dt
	for i in range(patches.size()-1,-1,-1):
		var s := patches[i]
		if s.dirty: partition(s)
		if s.cells.is_empty():
			s.mesh.queue_free()
			patches.remove_at(i)
		elif s.free:
			var pivot := s.mesh.to_global(v3(s.pivot))
			s.mesh.rotate_y(s.spin*dt)
			s.mesh.position+=pivot-s.mesh.to_global(v3(s.pivot))+v3(s.motion*dt)
			s.motion=s.motion.lerp(Vector2(.087,.049),dt*.43)
			s.spin=lerpf(s.spin,.024,dt*.33)
	for i in range(debris.size()-1,-1,-1):
		var d := debris[i]
		d.life-=dt
		var p := xz(d.mesh.position)
		if d.life<0 or p.distance_squared_to(ship)>1250:
			recycle(i)
			continue
		if p.distance_squared_to(ship)<7: d.vel+=(p-ship).normalized()*dt*13
		for j in i:
			var b := debris[j]
			var delta := p-xz(b.mesh.position)
			if delta.length_squared()<pow(d.radius+b.radius,2):
				var shove := delta.normalized()*dt*4
				d.vel+=shove
				b.vel-=shove
		d.mesh.position+=v3(d.vel*dt)
		d.mesh.position.y=.06*sin(sea_time*3+p.x)-maxf(0,1-d.life)
		d.mesh.rotation.y+=dt*d.spin
		d.mesh.rotation.x=.13*sin(p.y+sea_time*2)
		d.spin*=1-dt*.45
		d.vel*=1-dt*.76

func _exit_tree() -> void:
	for s in patches:
		for c in s.cells: c.links.clear()
