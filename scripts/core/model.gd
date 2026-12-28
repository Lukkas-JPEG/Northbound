class_name Model
extends Node3D

const SNOW := "edfaff"
const IRON := "243149"
const WOOD := "855039"
const GOLD := "ffba56"
var groups := {}
static var lit := StandardMaterial3D.new()
static var matte := StandardMaterial3D.new()


func part(parent: Node3D, p: Vector3, yaw := 0.0) -> Model:
	var m := Model.new()
	parent.add_child(m)
	m.position = p
	m.rotation.y = yaw
	return m

func tri(a: Vector3,b: Vector3,c: Vector3,col: String, glow := false) -> void:
	if not groups.has(glow):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		groups[glow] = st
	var t: SurfaceTool = groups[glow]
	t.set_normal((c-a).cross(b-a).normalized())
	t.set_color(Color(col).srgb_to_linear())
	t.add_vertex(a)
	t.add_vertex(b)
	t.add_vertex(c)

func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,col: String) -> void:
	tri(a,b,c,col)
	tri(a,c,d,col)

func solid(p: Vector3,s: Vector3,col: String,n := 4,taper := 1.0,rot := Vector3.ZERO,glow := false) -> void:
	var basis_local := Basis.from_euler(rot)
	var u := basis_local.y*s.y*0.5
	var x := basis_local.x*s.x*(0.707107 if n==4 else 0.5)
	var z := basis_local.z*s.z*(0.707107 if n==4 else 0.5)
	var a := Vector3.ZERO
	for i in n+1:
		var theta := (i+0.5)*TAU/n
		var b := x*cos(theta)+z*sin(theta)
		if i>0:
			tri(p-u+a,p+u+b*taper,p+u+a*taper,col,glow)
			tri(p-u+a,p-u+b,p+u+b*taper,col,glow)
			tri(p+u,p+u+a*taper,p+u+b*taper,col,glow)
			tri(p-u,p-u+b,p-u+a,col,glow)
		a=b

func pole(a: Vector3,b: Vector3,width: float,col: String) -> void:
	solid((a+b)*0.5,Vector3(width,a.distance_to(b),width),col,5,1,Quaternion(Vector3.UP,(b-a).normalized()).get_euler())

func finish() -> void:
	for key: bool in groups:
		var mi := MeshInstance3D.new()
		var st: SurfaceTool = groups[key]
		mi.mesh = st.commit()
		var mat := lit if key else matte
		mat.vertex_color_use_as_albedo = true
		mat.roughness = 0.87
		if key:
			mat.emission_enabled = true
			mat.emission = Color("ff9d35")
			mat.emission_energy_multiplier = 2
		mi.material_override = mat
		add_child(mi)
	groups.clear()

func lamp(p: Vector3,r: float,energy := 3.0) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = Color("ff9b42")
	light.omni_range = r
	light.omni_attenuation = 1.45
	light.position = p
	light.light_energy = energy
	light.set_meta("power",energy)
	add_child(light)
	light.add_to_group("bulbs")
	return light
