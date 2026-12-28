class_name Lookout
extends Camera3D
var pixel_lock := false
var zoom := 32.0
var focus := Vector3.ZERO
var target: Node3D

func _ready() -> void:
	size = zoom
	rotation.x = deg_to_rad(-40)
	position = transform.basis.z * 65

func _process(dt: float) -> void:
	if target == null: return
	size = lerpf(size, zoom, 1-exp(-6*dt))
	focus = focus.lerp(target.position - target.transform.basis.z*2.7 + Vector3(0,0,-2.4), 1-exp(-4*dt))
	var step: float = size/get_viewport().size.y
	var eye := focus + transform.basis.z*65
	if not pixel_lock:
		position=eye
		return
	position = eye + transform.basis.x*(snappedf(eye.x,step)-eye.x) + transform.basis.y*(snappedf(eye.dot(transform.basis.y),step)-eye.dot(transform.basis.y))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("closer"): zoom = maxf(19,zoom-3)
	if event.is_action_pressed("farther"): zoom = minf(46,zoom+3)
