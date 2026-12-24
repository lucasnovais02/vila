extends Camera3D
## Third person camera with smooth follow, zoom and collision.

const NEAR := 1.15
const FAR := 8.
const RADIUS := .17

var yaw := 0.
var pitch := .12
var subject: Node3D
var ground: Callable

var _yaw := 0.
var _pitch := .12
var _zoom_goal := 4.1
var _zoom := 4.1
var _zoom_rate := 0.
var _clear := 1.
var _clear_rate := 0.
var _pivot := Vector3.ZERO
var _pivot_rate := Vector3.ZERO
var _idle_mouse := 0.
var _boost := 0.
var _trauma := 0.
var _kick := 0.
var _clock := 0.
var _probe := SphereShape3D.new()

func _ready() -> void:
	_probe.radius = RADIUS

func start() -> void:
	_pivot = subject.visual_position
	_yaw = yaw
	_process(.016)

func shake(amount: float) -> void:
	_trauma = minf(1., _trauma + amount)

func kick(amount: float) -> void:
	_kick = maxf(_kick, amount)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.screen_relative.x * .0027
		pitch = clampf(pitch + event.screen_relative.y * .0024, -.5, 1.2)
		_idle_mouse = 0.
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP: zoom_by(.87)
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN: zoom_by(1.15)

func zoom_by(factor: float) -> void:
	_zoom_goal = clampf(_zoom_goal * factor, NEAR, FAR)

func _process(delta: float) -> void:
	if subject == null: return
	var dt := minf(delta, .05)
	_clock += dt
	_idle_mouse += dt
	if _idle_mouse > .9 and subject.sprinting:
		yaw -= Input.get_axis(&"west", &"east") * .55 * dt
	_yaw = lerpf(_yaw, yaw, 1. - exp(-34. * dt))
	_pitch = lerpf(_pitch, pitch, 1. - exp(-34. * dt))
	_zoom_rate = _rate(_zoom, _zoom_goal, _zoom_rate, .20, dt)
	_zoom += _zoom_rate * dt
	var goal: Vector3 = subject.visual_position
	if subject.airborne: goal.y = lerpf(minf(float(ground.call(goal.x, goal.z)), goal.y), goal.y, .5)
	var side := _rate3(_pivot, goal, _pivot_rate, .07, dt)
	_pivot_rate = Vector3(side.x, _rate(_pivot.y, goal.y, _pivot_rate.y, .15, dt), side.z)
	_pivot += _pivot_rate * dt
	var close := 1. - smoothstep(1.2, 3.4, _zoom)
	var look := _pivot + Vector3.UP * lerpf(1.16, 1.5, close)
	var arm := Vector3(0., sin(_pitch), cos(_pitch)).rotated(Vector3.UP, _yaw)
	var free := _sweep(look, arm * _zoom)
	_clear_rate = _rate(_clear, free, _clear_rate, .06 if free < _clear else .4, dt)
	_clear = clampf(_clear + _clear_rate * dt, minf(1., .75 / _zoom), 1.)
	var at := look + arm * _zoom * _clear
	at.y = maxf(at.y, float(ground.call(at.x, at.z)) + .22)
	_boost = lerpf(_boost, 1. if subject.sprinting else 0., 1. - exp(-3.5 * dt))
	_kick = lerpf(_kick, 0., 1. - exp(-7. * dt))
	_trauma = maxf(0., _trauma - dt * 2.6)
	fov = 45. + _boost * 7. + _kick
	var basis_now := Basis.looking_at(look - at)
	var force := _trauma * _trauma
	basis_now *= Basis.from_euler(Vector3(sin(_clock * 71.) * .022, sin(_clock * 59. + 1.3) * .022, sin(_clock * 47. + 2.1) * .03) * force)
	global_transform = Transform3D(basis_now, at)

func _sweep(from: Vector3, motion: Vector3) -> float:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = _probe
	query.transform.origin = from
	query.motion = motion
	query.collision_mask = 1
	query.exclude = [(subject as CollisionObject3D).get_rid()]
	var hit := get_world_3d().direct_space_state.cast_motion(query)
	return hit[0] if not hit.is_empty() and hit[0] > 0. else 1.

func _rate(x: float, goal: float, v: float, time: float, dt: float) -> float:
	var w := 2. / time
	var e := exp(-w * dt)
	var d := x - goal
	var next := (d + (v + w * d) * dt) * e
	return (next - d) / dt

func _rate3(x: Vector3, goal: Vector3, v: Vector3, time: float, dt: float) -> Vector3:
	return Vector3(_rate(x.x, goal.x, v.x, time, dt), 0., _rate(x.z, goal.z, v.z, time, dt))
