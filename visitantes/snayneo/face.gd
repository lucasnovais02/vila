extends RefCounted
## Facial expressions, blinking and eye movement. Use show(mood, seconds) to play an expression.

const MOODS := {
	&"calm": [0., 0., 0., 0., 0., 1., .62, 2.],
	&"smile": [.12, .12, 0., 5., 4., 1.16, 1., 12.],
	&"joy": [1., 1., 1., 16., 6., 1.12, 1.42, 12.],
	&"angry": [.2, .2, 0., -8., -13., .92, .4, -10.],
	&"shout": [.08, .08, 0., -6., -13., 1., 1.45, -3.],
	&"surprised": [0., 0., 0., 28., 4., .5, 1.35, 0.],
	&"sad": [.34, .34, 0., 8., 22., .72, .35, -22.],
	&"wink": [0., 1., 1., 12., 2., 1.14, 1.2, 13.],
	&"sleepy": [.92, .92, 0., 14., 10., .6, 1.3, 0.],
}
const PICKS: Array[StringName] = [&"smile", &"joy", &"angry", &"surprised", &"sad", &"wink"]

var _paint: ShaderMaterial
var _now := PackedFloat32Array(MOODS[&"calm"])
var _rate := PackedFloat32Array()
var _held := &""
var _left := 0.
var _wait := 1.6
var _blink := -1.
var _gaze := Vector2.ZERO
var _aim := Vector2.ZERO
var _glance := 1.

func _init(paint: ShaderMaterial) -> void:
	_paint = paint
	_rate.resize(_now.size())

func pick(i: int) -> void:
	show(PICKS[i])

func show(mood: StringName, time := 2.5) -> void:
	_held = mood
	_left = time

func update(dt: float, mood: StringName) -> void:
	_left = maxf(0., _left - dt)
	var goal: Array = MOODS[_held if _left > 0. else mood]
	for i in _now.size():
		var w := 22. if i < 3 else 15.
		var off := _now[i] - float(goal[i])
		var j := _rate[i] + w * off
		var fade := exp(-w * dt)
		_now[i] = float(goal[i]) + (off + j * dt) * fade
		_rate[i] = (_rate[i] - w * j * dt) * fade
	_wait -= dt
	if _wait <= 0.:
		_wait = randf_range(2.2, 5.) if randf() > .18 else .28
		_blink = 0.
	var lid := 0.
	if _blink >= 0.:
		_blink += dt
		lid = smoothstep(0., .07, _blink) * (1. - smoothstep(.1, .24, _blink))
		if _blink > .24: _blink = -1.
	_glance -= dt
	if _glance <= 0.:
		_glance = randf_range(.8, 2.6)
		_aim = Vector2(randf_range(-9., 9.), randf_range(-4., 4.)) if randf() < .5 else Vector2.ZERO
	_gaze = _gaze.lerp(_aim, 1. - exp(-28. * dt))
	_paint.set_shader_parameter("blink", Vector2(maxf(clampf(_now[0], 0., 1.), lid), maxf(clampf(_now[1], 0., 1.), lid)))
	_paint.set_shader_parameter("cheer", clampf(_now[2], 0., 1.) * clampf(maxf(_now[0], _now[1]) * 1.2, 0., 1.))
	_paint.set_shader_parameter("gaze", _gaze)
	_paint.set_shader_parameter("brow", _now[3])
	_paint.set_shader_parameter("tilt", _now[4])
	_paint.set_shader_parameter("mouth", Vector3(_now[5], maxf(_now[6], .1), _now[7]))
