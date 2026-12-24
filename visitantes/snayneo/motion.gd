extends RefCounted
## Procedural body animation. Builds a pose vector, smooths it and solves knees and elbows.
## WALK, RUN and SPRINT hold the gait settings. The field order is listed in enum G.

const P := "mixamorig_"
const Moves = preload("res://visitantes/snayneo/moves.gd")

const HIP := 0
const HIP_R := 3
const CHEST := 6
const HEAD := 9
const FOOT: Array[int] = [12, 19]
const ARM: Array[int] = [26, 35]
const BLADE := 44
const GRIP := 47
const SIZE := 48

const FLIP_TIME := 3.8
const ANKLE := .152
const ARM_REACH := .427
const BALL := Vector3(0., -ANKLE, .115)
const HEEL := Vector3(0., -ANKLE, -.07)

enum G { PERIOD, STANCE, CENTER, DROP, BOB, SWAY, LEAN, HIP_LEAN, HIP_YAW, CHEST_YAW, HIP_ROLL, CHEST_ROLL, STRIKE, PUSH, BACK, FRONT, WIDTH, ARM, ARM_BIAS, ARM_OUT, ELBOW, ELBOW_SWING, INWARD, FIST, SIZE }
const WALK: Array[float] = [1., .6, -.01, .04, -.016, .032, .5, 2., 9., 8., 6.5, 4.5, 15., 38., .25, .19, .05, 24., -4., 15., 20., 10., 4., .16]
const RUN: Array[float] = [.62, .31, -.05, .08, .045, .018, 19., 8., 15., 18., 6.5, 6., 4., 48., .56, .34, .036, 40., -29., 21., 70., 13., -20., .45]
const SPRINT: Array[float] = [.54, .26, -.07, .105, .045, .012, 28., 12., 16., 20., 6., 6., 0., 52., .6, .37, .03, 48., -33., 21., 74., 13., -18., .5]

var action: Moves.Move = null
var action_name := &""
var action_time := 0.
var airborne := false
var rise := 0.
var dash := -1.
var guard := false
var gesture := false
var speed := 0.
var intent := 4.7
var phase := 0.
var spin := 0.
var blade_pose := Transform3D.IDENTITY

var _rig: Skeleton3D
var _rest: Array[Quaternion] = []
var _at: Array[Vector3] = []
var _turned: Array[Quaternion] = []
var _joint: Array[Vector3] = []
var _parent := PackedInt32Array()
var _hips: int
var _spine: Array[int] = []
var _neck: int
var _head: int
var _legs: Array[PackedInt32Array] = []
var _arms: Array[PackedInt32Array] = []
var _fingers: Array[PackedInt32Array] = []
var _bent: Array[float] = [-1., -1.]

var _goal := PackedFloat32Array()
var _out := PackedFloat32Array()
var _old := PackedFloat32Array()
var _off := PackedFloat32Array()
var _vel := PackedFloat32Array()
var _gap: Array[float] = [0., 0.]
var _pace := 4.7
var _first := true
var _smooth := 0.
var _damping := 12.
var _last_dt := .016
var _time := 0.
var _guard := 0.
var _sink := 0.
var _sink_rate := 0.
var _float := 0.
var _float_rate := 0.
var _tilt := 0.
var _tilt_rate := 0.
var _bank := 0.
var _bank_rate := 0.
var _look := Vector2.ZERO
var _look_rate := Vector2.ZERO
var _drop: Array[float] = [0., 0.]
var _slope: Array[Quaternion] = [Quaternion.IDENTITY, Quaternion.IDENTITY]
var _hip_drop := 0.
var _twist: Array[float] = [0., 0.]
var _wrist := Quaternion.IDENTITY
var _lines: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _elbows: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _dt := .016

var gesture_time := 0.

func _init(sk: Skeleton3D) -> void:
	_rig = sk
	var n := sk.get_bone_count()
	for i in n:
		var g := sk.get_bone_global_rest(i)
		_rest.append(g.basis.get_rotation_quaternion())
		_at.append(g.origin)
		_turned.append(Quaternion.IDENTITY)
		_joint.append(g.origin)
		_parent.append(sk.get_bone_parent(i))
	_hips = sk.find_bone(P + "Hips")
	for key: String in ["Spine", "Spine1", "Spine2"]: _spine.append(sk.find_bone(P + key))
	_neck = sk.find_bone(P + "Neck")
	_head = sk.find_bone(P + "Head")
	for side: String in ["Left", "Right"]:
		var leg := PackedInt32Array()
		for key: String in ["UpLeg", "Leg", "Foot"]: leg.append(sk.find_bone(P + side + key))
		_legs.append(leg)
		var arm := PackedInt32Array()
		for key: String in ["Shoulder", "Arm", "ForeArm", "Hand"]: arm.append(sk.find_bone(P + side + key))
		_arms.append(arm)
		var hand := PackedInt32Array()
		for finger: String in ["Thumb", "Index", "Middle", "Ring", "Pinky"]:
			for k in 3: hand.append(sk.find_bone(P + side + "Hand" + finger + str(k + 1)))
		_fingers.append(hand)
	_goal.resize(SIZE)
	_out.resize(SIZE)
	_old.resize(SIZE)
	_off.resize(SIZE)
	_vel.resize(SIZE)

func play(key: StringName, halflife := .07) -> void:
	action = Moves.get_move(key)
	action_name = key
	action_time = 0.
	blend(halflife)

func blend(halflife: float) -> void:
	_smooth = halflife

func thump(force: float) -> void:
	_sink_rate += force

func step_off(from := .15) -> void:
	phase = from
	_pace = intent

func flip() -> void:
	gesture = true
	gesture_time = 0.

func update(dt: float, pace: float, turn: float, push: float, look: Vector2, body: Transform3D, ground: Callable, planted: float) -> void:
	_time += dt
	_dt = dt
	speed = lerpf(speed, pace, 1. - exp(-16. * dt))
	_pace = lerpf(_pace, intent, 1. - exp(-6. * dt))
	if gesture:
		gesture_time += dt
		if gesture_time >= FLIP_TIME: gesture = false
	_guard = move_toward(_guard, 1. if guard else 0., dt * 1.9)
	if speed > .03: phase = fposmod(phase + dt / _mix(G.PERIOD), 1.)
	_target(_goal, 0.)
	_inertialize(dt)
	_springs(dt, turn, push, look)
	var pose := _out.duplicate()
	_soften(pose)
	_settle(pose, dt, body, ground, planted)
	_build(pose)


func _target(p: PackedFloat32Array, back: float) -> void:
	spin = 0.
	if action:
		spin = action.write(p, maxf(action_time - back, 0.))
	elif dash >= 0.: _dash_pose(p)
	elif airborne: _air_pose(p)
	else:
		var w := smoothstep(.05, .62 * _pace, speed)
		_idle_pose(p, _time - back)
		if gesture: _flip_pose(p, _time - back, maxf(gesture_time - back, 0.))
		if _guard > 0.:
			var ready := PackedFloat32Array()
			ready.resize(SIZE)
			_guard_pose(ready, _time - back)
			_lerp(p, ready, smoothstep(0., 1., _guard) * (1. - w))
		if w > 0.:
			var gait := PackedFloat32Array()
			gait.resize(SIZE)
			_gait(gait, fposmod(phase - back / _mix(G.PERIOD), 1.))
			_lerp(p, gait, w)

static func _lerp(a: PackedFloat32Array, b: PackedFloat32Array, w: float) -> void:
	for i in SIZE: a[i] = lerpf(a[i], b[i], w)

static func put(p: PackedFloat32Array, at: int, v: Vector3) -> void:
	p[at] = v.x
	p[at + 1] = v.y
	p[at + 2] = v.z

static func take(p: PackedFloat32Array, at: int) -> Vector3:
	return Vector3(p[at], p[at + 1], p[at + 2])

static func turn_of(v: Vector3) -> Quaternion:
	return Quaternion(Vector3.UP, v.x) * Quaternion(Vector3.RIGHT, v.y) * Quaternion(Vector3.BACK, v.z)

static func degrees(yaw: float, lean: float, roll: float) -> Vector3:
	return Vector3(deg_to_rad(yaw), deg_to_rad(lean), deg_to_rad(roll))

func _mix(i: int) -> float:
	return lerpf(lerpf(WALK[i], RUN[i], smoothstep(1.6, 4.2, _pace)), SPRINT[i], smoothstep(4.8, 6.4, _pace))

static func rolled(flat: Vector3, lean: float) -> Vector3:
	var pivot := BALL if lean > 0. else HEEL
	return flat + pivot - Quaternion(Vector3.RIGHT, lean) * pivot

static func put_foot(p: PackedFloat32Array, side: int, flat: Vector3, lean: float, yaw: float, free: float, knee: float) -> void:
	put(p, FOOT[side], rolled(flat, lean))
	p[FOOT[side] + 3] = lean
	p[FOOT[side] + 4] = yaw
	p[FOOT[side] + 5] = free
	p[FOOT[side] + 6] = knee

static func elbow_for(side: int, reach: Vector3) -> Vector3:
	var s := 1. if side == 0 else -1.
	return Quaternion(Vector3(0., -.5, .866), reach.normalized()) * Vector3(s * .5, -.75, -.433)

func _hang(p: PackedFloat32Array, side: int, chest: Quaternion, swing: float, out: float, elbow: float, inward: float, flex: float, curl: float) -> void:
	var s := 1. if side == 0 else -1.
	var q := chest * Quaternion(Vector3.RIGHT, -deg_to_rad(swing)) * Quaternion(Vector3.BACK, s * deg_to_rad(out))
	var upper := q * Vector3.DOWN
	var hinge := q * (Quaternion(Vector3.UP, -s * deg_to_rad(inward)) * Vector3.LEFT)
	var fore := Quaternion(hinge, deg_to_rad(elbow)) * upper
	put(p, ARM[side], upper * .159 + fore * .268)
	put(p, ARM[side] + 3, upper - fore * .5)
	p[ARM[side] + 6] = deg_to_rad(flex)
	p[ARM[side] + 7] = 0.
	p[ARM[side] + 8] = curl

func _idle_pose(p: PackedFloat32Array, t: float) -> void:
	var breath := sin(t * 1.75)
	var sway := sin(t * .62)
	put(p, HIP, Vector3(.026 + .007 * sway, -.026 + .0025 * breath, -.008))
	put(p, HIP_R, degrees(5. + 1.2 * sway, 2., 4.2 + .7 * sway))
	var chest := degrees(-3. - 1.4 * sway, -1.5 - 1.3 * breath, -3.2 - .9 * sway)
	put(p, CHEST, chest)
	put(p, HEAD, degrees(1.5 * sin(t * .41), 1.5 + .8 * breath, 2.2 + .8 * sway))
	put_foot(p, 0, Vector3(.096, ANKLE, .0), 0., deg_to_rad(7.), 0., deg_to_rad(2.))
	put_foot(p, 1, Vector3(-.112, ANKLE, .075), 0., deg_to_rad(-17.), 0., deg_to_rad(-3.))
	var q := turn_of(chest)
	_hang(p, 0, q, -3. + 1.5 * sway, 15. + 1.3 * breath, 20. + 2. * breath, 16., -12., .28)
	_hang(p, 1, q, -2. - 1.5 * sway, 14. + 1.3 * breath, 24. + 2. * breath, 18., -10., .3)
	put(p, BLADE, Vector3(-.2, -.6, .7))
	p[GRIP] = 0.

func _flip_pose(p: PackedFloat32Array, t: float, s: float) -> void:
	var on := smoothstep(0., .75, s) * (1. - smoothstep(3., 3.8, s))
	var touch := smoothstep(.45, 1.05, s) * (1. - smoothstep(1.2, 1.5, s))
	var toss := smoothstep(1.2, 1.5, s) * (1. - smoothstep(1.6, 2.4, s))
	var sway := sin(t * 2.1) * on
	p[HIP] += .034 * on
	p[HIP + 1] -= .012 * on
	p[HIP_R] += deg_to_rad(-9.) * on
	p[HIP_R + 2] += deg_to_rad(5.5 + .8 * sway) * on
	var chest := take(p, CHEST) + degrees(9. * on + 5. * touch - 9. * toss, -3. * on + 5. * touch - 4. * toss, -6. * on - 3. * touch)
	put(p, CHEST, chest)
	put(p, HEAD, take(p, HEAD) + degrees(6. * on - 9. * touch + 17. * toss, 7. * touch - 8. * toss, 5. * on + 9. * touch - 5. * toss))
	var q := turn_of(chest)
	var hold := smoothstep(.05, .8, s) * (1. - smoothstep(2.95, 3.7, s))
	var out := .10 * sin(PI * hold)
	put(p, ARM[0], take(p, ARM[0]).lerp(q * Vector3(.045, -.275, .045), hold) + Vector3(out, 0., out * .4))
	put(p, ARM[0] + 3, take(p, ARM[0] + 3).normalized().lerp(q * Vector3(1., -.15, -.45), hold))
	p[ARM[0] + 6] = lerpf(p[ARM[0] + 6], deg_to_rad(38.), hold)
	p[ARM[0] + 8] = lerpf(p[ARM[0] + 8], .42, hold)
	var rest := take(p, ARM[1])
	var path: Array[Vector3] = [rest, rest, Vector3(-.2, -.16, .25), Vector3(-.135, .13, .09), Vector3(-.15, .145, .05), Vector3(-.35, .12, .04), Vector3(-.31, -.1, .16), rest, rest]
	const KEYS: Array[float] = [-.3, .2, .62, 1.0, 1.22, 1.5, 2.0, 2.75, 3.2]
	var k := 1
	while k < KEYS.size() - 3 and s > KEYS[k + 1]: k += 1
	var span := KEYS[k + 1] - KEYS[k]
	var u := clampf((s - KEYS[k]) / span, 0., 1.)
	var hand := path[k].cubic_interpolate_in_time(path[k + 1], path[k - 1], path[k + 2], u, span, KEYS[k - 1] - KEYS[k], KEYS[k + 2] - KEYS[k])
	var lifted := smoothstep(.2, .85, s) * (1. - smoothstep(1.75, 2.75, s))
	put(p, ARM[1], rest.lerp(q * hand, smoothstep(.2, .6, s) * (1. - smoothstep(2.2, 2.75, s))))
	put(p, ARM[1] + 3, take(p, ARM[1] + 3).normalized().lerp(q * Vector3(-.75, -.6, .25), lifted))
	p[ARM[1] + 6] = lerpf(p[ARM[1] + 6], deg_to_rad(20. * touch - 24. * toss), lifted)
	p[ARM[1] + 8] = lerpf(p[ARM[1] + 8], .12, lifted)

func _guard_pose(p: PackedFloat32Array, t: float) -> void:
	var breath := sin(t * 2.3)
	put(p, HIP, Vector3(0., -.062 + .005 * breath, -.01))
	put(p, HIP_R, degrees(-20., 5., 1.))
	var chest := degrees(-26., 6. - 1.4 * breath, -1.)
	put(p, CHEST, chest)
	put(p, HEAD, degrees(-4., 3., 1.))
	put_foot(p, 0, Vector3(.095, ANKLE, .15), 0., deg_to_rad(4.), 0., deg_to_rad(2.))
	put_foot(p, 1, Vector3(-.115, ANKLE, -.17), deg_to_rad(6.), deg_to_rad(-34.), 0., deg_to_rad(-14.))
	_hang(p, 0, turn_of(chest), 24. + breath, 24., 62., 30., -8., .45)
	put(p, ARM[1], Vector3(-.17, -.335 + .006 * breath, .02))
	put(p, ARM[1] + 3, turn_of(chest) * elbow_for(1, turn_of(chest).inverse() * Vector3(-.17, -.335, .02)))
	p[ARM[1] + 6] = 0.
	p[ARM[1] + 7] = 0.
	p[ARM[1] + 8] = 1.
	put(p, BLADE, Vector3(-.42, -.42, .8 + .02 * breath).normalized())
	p[GRIP] = 1.

func _gait(p: PackedFloat32Array, f: float) -> void:
	var g := PackedFloat32Array()
	g.resize(G.SIZE)
	for i in G.SIZE: g[i] = _mix(i)
	var live := smoothstep(0., .8 * _pace, speed)
	var mid := g[G.STANCE] * .5
	var bob := cos(2. * TAU * (f - mid))
	var lead := cos(TAU * f)
	var load := cos(TAU * (f - mid))
	put(p, HIP, Vector3(g[G.SWAY] * load, -g[G.DROP] - g[G.BOB] * bob, .012 * sin(2. * TAU * (f - mid))))
	put(p, HIP_R, degrees(-g[G.HIP_YAW] * lead, g[G.HIP_LEAN], g[G.HIP_ROLL] * load))
	var late := cos(TAU * (f - .04))
	var chest := degrees(g[G.CHEST_YAW] * late, g[G.LEAN] + 1.6 * cos(2. * TAU * (f - mid - .07)), -g[G.CHEST_ROLL] * cos(TAU * (f - mid - .04)))
	put(p, CHEST, chest)
	put(p, HEAD, degrees(g[G.CHEST_YAW] * .12 * late, g[G.LEAN] * .2 + 1.5 * cos(2. * TAU * (f - mid - .14)), 0.))
	var q := turn_of(chest * Vector3(.8, .7, 1.))
	for side in 2:
		_step(p, side, fposmod(f + (0. if side == 0 else .5), 1.), g, live)
		var w := TAU * (f - .03 + (.5 if side == 0 else 0.))
		var swing := cos(w)
		_hang(p, side, q, g[G.ARM_BIAS] + g[G.ARM] * swing, g[G.ARM_OUT] - 4. * swing, g[G.ELBOW] + g[G.ELBOW_SWING] * cos(w - .5), g[G.INWARD] + 8. * swing, -4. - 16. * sin(w - .5), g[G.FIST])
	put(p, BLADE, Vector3(-.2, -.6, .7))
	p[GRIP] = 0.

func _step(p: PackedFloat32Array, side: int, f: float, g: PackedFloat32Array, live: float) -> void:
	var s := 1. if side == 0 else -1.
	var stance := g[G.STANCE]
	var stride := speed * g[G.PERIOD] * stance
	var strike := deg_to_rad(g[G.STRIKE]) * live
	var push := deg_to_rad(g[G.PUSH]) * live
	var front := Vector3(s * g[G.WIDTH], ANKLE, g[G.CENTER] + stride * .5)
	var rear := front - Vector3(0., 0., stride)
	var yaw := s * deg_to_rad(5.)
	if f < stance:
		var x := f / stance
		var lean := push * smoothstep(.4, 1., x) - strike * (1. - smoothstep(0., .28, x))
		put_foot(p, side, front.lerp(rear, x), lean, yaw, 0., s * deg_to_rad(2.))
		return
	var u := (f - stance) / (1. - stance)
	var from := rolled(rear, push)
	var to := rolled(front, -strike)
	var flow := -speed * g[G.PERIOD] * (1. - stance)
	var back := lerpf(ANKLE + .02, g[G.BACK], live)
	var fore := lerpf(ANKLE + .02, g[G.FRONT], live)
	var z := _curve(u, from.z, lerpf(from.z, to.z, .12), lerpf(from.z, to.z, .68), to.z, flow, flow)
	var y := _curve(u, from.y, back, fore, to.y, 0., 0.)
	put(p, FOOT[side], Vector3(s * (g[G.WIDTH] + .03 * sin(PI * u)), y, z))
	p[FOOT[side] + 3] = lerpf(push, -strike, smoothstep(.2, .9, u))
	p[FOOT[side] + 4] = yaw
	p[FOOT[side] + 5] = smoothstep(0., .3, u) * (1. - smoothstep(.6, 1., u))
	p[FOOT[side] + 6] = s * deg_to_rad(2.)

static func _curve(u: float, a: float, b: float, c: float, d: float, va: float, vd: float) -> float:
	const H0 := .3
	const H1 := .34
	const H2 := .36
	var r1 := 3. * ((b - a) * H1 / H0 + (c - b) * H0 / H1) - va * H1
	var r2 := 3. * ((c - b) * H2 / H1 + (d - c) * H1 / H2) - vd * H1
	var m11 := 2. * (H0 + H1)
	var m22 := 2. * (H1 + H2)
	var det := m11 * m22 - H0 * H2
	var vb := (r1 * m22 - H0 * r2) / det
	var vc := (m11 * r2 - H2 * r1) / det
	if u < H0: return hermite(a, b, va * H0, vb * H0, u / H0)
	if u < H0 + H1: return hermite(b, c, vb * H1, vc * H1, (u - H0) / H1)
	return hermite(c, d, vc * H2, vd * H2, (u - H0 - H1) / H2)

static func hermite(a: float, b: float, va: float, vb: float, t: float) -> float:
	var t2 := t * t
	var t3 := t2 * t
	return a * (2. * t3 - 3. * t2 + 1.) + va * (t3 - 2. * t2 + t) + b * (3. * t2 - 2. * t3) + vb * (t3 - t2)

func _air_pose(p: PackedFloat32Array) -> void:
	var up := smoothstep(-.1, 1., rise)
	var down := smoothstep(-.05, -1.1, rise)
	var apex := clampf(1. - up - down, 0., 1.)
	var run := smoothstep(1., 4.6, speed)
	put(p, HIP, Vector3(0., -.02 * apex, 0.))
	put(p, HIP_R, degrees(0., 3. + 5. * apex + 5. * run, 0.))
	var chest := degrees(0., 5. * up + 9. * apex + 3. * down + 5. * run, 0.)
	put(p, CHEST, chest)
	put(p, HEAD, degrees(0., -4. * up + 3. * apex + 7. * down, 0.))
	var tuck := .19 * apex + .03 * down + .02 * up
	var split := .035 + .075 * run
	put(p, FOOT[0], Vector3(.088, ANKLE + tuck + .05 * run * apex, split - .03 * up + .03 * down))
	put(p, FOOT[1], Vector3(-.088, ANKLE + tuck + .03 + .04 * up, -split - .05 * apex))
	for side in 2:
		p[FOOT[side] + 3] = deg_to_rad(34. * up + 22. * apex + 2. * down)
		p[FOOT[side] + 4] = 0.
		p[FOOT[side] + 5] = 1. - .9 * down
		p[FOOT[side] + 6] = 0.
	var q := turn_of(chest)
	_hang(p, 0, q, -16. * up + 8. * apex + 14. * down, 16. + 18. * apex + 34. * down, 34. + 16. * apex + 8. * down, 14., -18., .22)
	_hang(p, 1, q, -20. * up + 2. * apex + 8. * down, 16. + 18. * apex + 34. * down, 34. + 16. * apex + 8. * down, 14., -18., .22)
	put(p, BLADE, Vector3(-.2, -.6, .7))
	p[GRIP] = 0.

func _dash_pose(p: PackedFloat32Array) -> void:
	var deep := smoothstep(0., .22, dash) * (1. - .55 * smoothstep(.55, 1., dash))
	put(p, HIP, Vector3(0., lerpf(-.09, -.215, deep), .05 * deep))
	put(p, HIP_R, degrees(-10. * deep, lerpf(9., 22., deep), 0.))
	var chest := degrees(12. * deep, lerpf(13., 36., deep), 0.)
	put(p, CHEST, chest)
	put(p, HEAD, degrees(0., 6. * deep, 0.))
	put_foot(p, 0, Vector3(.07, ANKLE + .012, .24), 0., 0., 0., 0.)
	put_foot(p, 1, Vector3(-.07, ANKLE + .02, -.40), deg_to_rad(46.), deg_to_rad(-4.), .25, 0.)
	var q := turn_of(chest)
	_hang(p, 0, q, lerpf(-20., -52., deep), 20., 22., 10., -14., .35)
	_hang(p, 1, q, lerpf(-20., -62., deep), 24., 20., 10., -14., .35)
	put(p, BLADE, Vector3(-.2, -.6, .7))
	p[GRIP] = 0.


func _inertialize(dt: float) -> void:
	if _first:
		_out = _goal.duplicate()
		_old = _goal.duplicate()
		_first = false
		_smooth = 0.
	if _smooth > 0.:
		const STEP := .012
		var was := PackedFloat32Array()
		was.resize(SIZE)
		var held := spin
		_target(was, STEP)
		spin = held
		_damping = 1.678 / _smooth
		for i in SIZE:
			_off[i] = _out[i] - _goal[i]
			_vel[i] = clampf((_out[i] - _old[i]) / _last_dt - (_goal[i] - was[i]) / STEP, -9., 9.)
		for side in 2: _gap[side] = Vector2(_off[FOOT[side]], _off[FOOT[side] + 2]).length()
		_smooth = 0.
	var fade := exp(-_damping * dt)
	_old = _out.duplicate()
	for i in SIZE:
		var j := _vel[i] + _off[i] * _damping
		_off[i] = fade * (_off[i] + j * dt)
		_vel[i] = fade * (_vel[i] - j * _damping * dt)
		_out[i] = _goal[i] + _off[i]
	_last_dt = maxf(dt, .001)

func _springs(dt: float, turn: float, push: float, look: Vector2) -> void:
	var lean := clampf(push, -22., 22.) * .0068
	var roll := clampf(turn, -5., 5.) * smoothstep(2., 6., speed) * .045
	var steps := ceili(dt * 180.)
	var h := dt / steps
	for k in steps:
		_sink_rate += (-_sink * 190. - _sink_rate * 15.5) * h
		_sink += _sink_rate * h
		_float_rate += ((clampf(_sink_rate * .035, -.06, .06) + _sink * .2 - _float) * 420. - _float_rate * 34.) * h
		_float += _float_rate * h
		_tilt_rate += ((lean - _tilt) * 130. - _tilt_rate * 13.) * h
		_tilt += _tilt_rate * h
		_bank_rate += ((roll - _bank) * 90. - _bank_rate * 13.) * h
		_bank += _bank_rate * h
		_look_rate += ((look - _look) * 95. - _look_rate * 19.5) * h
		_look += _look_rate * h
	_sink = clampf(_sink, -.05, .26)

func _soften(p: PackedFloat32Array) -> void:
	p[HIP + 1] -= _sink
	p[HIP + 2] -= _sink * .22
	p[HIP_R + 1] += _sink * 1.1 + _tilt * .55
	p[CHEST + 1] += _sink * 1.7 + _tilt
	p[HEAD + 1] += _sink * .5 + _tilt * .3
	p[HIP_R + 2] -= _bank * .7
	p[CHEST + 2] -= _bank
	p[HIP] += _bank * .06
	for side in 2:
		p[ARM[side] + 1] += _float
		if _gap[side] > .03:
			var left := Vector2(_off[FOOT[side]], _off[FOOT[side] + 2]).length() / _gap[side]
			var arch := 4. * clampf(left * (1. - left), 0., .25)
			p[FOOT[side] + 1] += arch * arch * minf(_gap[side] * .3, .08) * (1. - clampf(p[FOOT[side] + 5], 0., 1.))

func _settle(p: PackedFloat32Array, dt: float, body: Transform3D, ground: Callable, weight: float) -> void:
	var k := 1. - exp(-17. * dt)
	var low := 0.
	var whirl := Quaternion(Vector3.UP, spin)
	for side in 2:
		var at := body * (whirl * take(p, FOOT[side]))
		var h: float = ground.call(at.x, at.z)
		var want := clampf(h - body.origin.y, -.34, .34) * weight
		_drop[side] = lerpf(_drop[side], want, k)
		if weight > 0.: _drop[side] = maxf(_drop[side], want - .04)
		low = minf(low, _drop[side] * (1. - .7 * clampf(p[FOOT[side] + 5], 0., 1.)))
		var normal := Vector3(h - float(ground.call(at.x + .14, at.z)), .14, h - float(ground.call(at.x, at.z + .14))).normalized()
		var contact := weight * (1. - p[FOOT[side] + 5]) * (1. - smoothstep(.2, .36, p[FOOT[side] + 1]))
		var flat := whirl.inverse() * (body.basis.inverse() * normal).normalized()
		_slope[side] = _slope[side].slerp(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, flat), contact), k)
		p[FOOT[side] + 1] += _drop[side]
	_hip_drop = lerpf(_hip_drop, maxf(low, -.22), k)
	p[HIP + 1] += _hip_drop


func _turn(bone: int, d: Quaternion) -> void:
	var parent := _parent[bone]
	_turned[bone] = d
	_joint[bone] = _joint[parent] + _turned[parent] * (_at[bone] - _at[parent])
	_rig.set_bone_pose_rotation(bone, ((_turned[parent] * _rest[parent]).inverse() * d * _rest[bone]).normalized())

static func _frame(dir: Vector3, hinge: Vector3) -> Quaternion:
	var h := (hinge - dir * hinge.dot(dir)).normalized()
	return Basis(dir, h, dir.cross(h)).get_rotation_quaternion()

func _build(p: PackedFloat32Array) -> void:
	var whirl := Quaternion(Vector3.UP, spin)
	var hips := turn_of(take(p, HIP_R))
	var chest := turn_of(take(p, CHEST)) * Quaternion(Vector3.UP, _look.x * .14)
	var head := turn_of(take(p, HEAD)) * Quaternion(Vector3.UP, _look.x) * Quaternion(Vector3.RIGHT, _look.y)
	_turned[_hips] = hips
	_joint[_hips] = _at[_hips] + take(p, HIP)
	_turn(_spine[0], hips.slerp(chest, .34))
	_turn(_spine[1], hips.slerp(chest, .7))
	_turn(_spine[2], chest)
	_turn(_neck, chest.slerp(head, .42))
	_turn(_head, head)
	for side in 2: _leg(p, side)
	for side in 2: _arm(p, side)
	_rig.set_bone_pose_rotation(_hips, (whirl * hips * _rest[_hips]).normalized())
	_rig.set_bone_pose_position(_hips, whirl * _joint[_hips])

func _bend(from: Vector3, goal: Vector3, pole: Vector3, a: float, b: float, soft: float, least: float) -> Array[Vector3]:
	var line := goal - from
	var d := maxf(line.length(), .001)
	var n := line / d
	var full := a + b - .0015
	if d > full - soft: d = full - soft * exp(-(d - full + soft) / soft)
	if d < least * 1.3: d = least + least * .3 * exp((d - least * 1.3) / (least * .3))
	var side := pole - n * pole.dot(n)
	side = side.normalized() if side.length_squared() > .000001 else n.cross(Vector3.RIGHT).normalized()
	var c := clampf((a * a + d * d - b * b) / (2. * a * d), -1., 1.)
	var upper := n * c + side * sqrt(1. - c * c)
	var lower := (n * d - upper * a) / b
	return [upper.normalized(), lower.normalized(), side.cross(n).normalized()]

func _leg(p: PackedFloat32Array, side: int) -> void:
	var leg := _legs[side]
	var at := FOOT[side]
	var a := _at[leg[0]].distance_to(_at[leg[1]])
	var b := _at[leg[1]].distance_to(_at[leg[2]])
	var from := _joint[_hips] + _turned[_hips] * (_at[leg[0]] - _at[_hips])
	var pole := Quaternion(Vector3.UP, p[at + 6]) * Vector3(0., .12, 1.)
	var bend := _bend(from, take(p, at), pole, a, b, .022, .29)
	var rest_a := (_at[leg[1]] - _at[leg[0]]).normalized()
	var rest_b := (_at[leg[2]] - _at[leg[1]]).normalized()
	_turn(leg[0], _frame(bend[0], bend[2]) * _frame(rest_a, Vector3.RIGHT).inverse())
	_turn(leg[1], _frame(bend[1], bend[2]) * _frame(rest_b, Vector3.RIGHT).inverse())
	var shin := atan2(-bend[1].z, -bend[1].y)
	var lean := lerpf(p[at + 3], shin + .24, clampf(p[at + 5], 0., 1.))
	lean = shin + _limit(lean - shin, -.52, .62)
	_turn(leg[2], _slope[side] * Quaternion(Vector3.UP, p[at + 4]) * Quaternion(Vector3.RIGHT, lean))

static func _limit(x: float, low: float, high: float) -> float:
	if x > 0.: return high * tanh(x / high)
	return low * tanh(x / low)

func _elbow(side: int, line: Vector3, want: Vector3) -> Vector3:
	var goal := want - line * want.dot(line)
	var last := _elbows[side]
	last -= line * last.dot(line)
	if last.length_squared() < .0001: last = goal
	if goal.length_squared() < .0001: goal = last
	last = last.normalized()
	var angle := last.signed_angle_to(goal.normalized(), line)
	last = last.rotated(line, clampf(angle, -16. * _dt, 16. * _dt))
	_elbows[side] = last
	return last

func _arm(p: PackedFloat32Array, side: int) -> void:
	var s := 1. if side == 0 else -1.
	var arm := _arms[side]
	var at := ARM[side]
	var reach := take(p, at)
	var chest := _turned[_spine[2]]
	var local := chest.inverse() * reach / ARM_REACH
	var lift := clampf(local.y + .75, 0., 1.7) * .2
	var fore := clampf(local.z, -1., 1.) * .2
	_turn(arm[0], chest * Quaternion(Vector3.UP, -s * fore) * Quaternion(Vector3.BACK, s * lift))
	var from := _joint[arm[0]] + _turned[arm[0]] * (_at[arm[1]] - _at[arm[0]])
	var base := _joint[_spine[2]] + chest * (_at[arm[1]] - _at[_spine[2]])
	var goal := base.lerp(from, .5) + reach
	var line := goal - from
	if _lines[side] != Vector3.ZERO and line.length_squared() > .000001:
		var span := _lines[side].length()
		var last := _lines[side] / span
		var off := last.angle_to(line)
		var dir := last.slerp(line.normalized(), minf(1., 26. * _dt / maxf(off, .0001))).normalized()
		line = dir * clampf(line.length(), span - 5. * _dt, span + 5. * _dt)
		goal = from + line
	_lines[side] = line
	var bend := _bend(from, goal, _elbow(side, (goal - from).normalized(), take(p, at + 3)), _at[arm[1]].distance_to(_at[arm[2]]), _at[arm[2]].distance_to(_at[arm[3]]), .02, .15)
	var palm := Vector3(0., -s, 0.)
	var rest_a := (_at[arm[2]] - _at[arm[1]]).normalized()
	var rest_b := (_at[arm[3]] - _at[arm[2]]).normalized()
	_turn(arm[1], _frame(bend[0], bend[2]) * _frame(rest_a, palm).inverse())
	var plain := _frame(bend[1], bend[2]) * _frame(rest_b, palm).inverse()
	var hand := Quaternion(bend[2], p[at + 6]) * plain
	if side == 1 and p[GRIP] > 0.:
		hand = hand.slerp(_grip(bend[1], take(p, BLADE)), smoothstep(0., 1., p[GRIP]))
	if side == 1:
		var want := plain.inverse() * hand
		var gap := _wrist.angle_to(want)
		if gap > .0001: _wrist = _wrist.slerp(want, minf(1. - exp(-38. * _dt), 19. * _dt / gap)).normalized()
		hand = plain * _wrist
	var dir := bend[1]
	var flat := plain * Vector3.UP
	var now := hand * Vector3.UP
	now = now - dir * now.dot(dir)
	var twist := 0.
	if now.length_squared() > .0004: twist = flat.signed_angle_to(now.normalized(), dir)
	var near := _twist[side] + angle_difference(_twist[side], twist)
	if absf(near) > 3.5: near = twist
	_twist[side] = move_toward(_twist[side], near, 15. * _dt)
	_turn(arm[2], Quaternion(dir, _twist[side] * .6) * plain)
	_turn(arm[3], hand)
	if side == 1:
		var whirl := Quaternion(Vector3.UP, spin)
		blade_pose = Transform3D(Basis(whirl * hand) * Basis(Vector3.LEFT, Vector3.BACK, Vector3.UP), whirl * (_joint[arm[3]] + hand * Vector3(-.085, -.028, 0.)))
	_curl(side, clampf(lerpf(p[at + 8], 1., p[GRIP] if side == 1 else 0.), 0., 1.))

static func _grip(fore: Vector3, aim: Vector3) -> Quaternion:
	var blade := aim.normalized()
	var angle := fore.angle_to(blade)
	var axis := fore.cross(blade)
	axis = axis.normalized() if axis.length_squared() > .0001 else Vector3.UP
	blade = fore.rotated(axis, clampf(angle, .5, 2.25))
	var edge := (fore - blade * fore.dot(blade)).normalized()
	return Basis(-edge, edge.cross(blade), blade).get_rotation_quaternion()

func _curl(side: int, amount: float) -> void:
	if absf(_bent[side] - amount) < .004: return
	_bent[side] = amount
	var s := 1. if side == 0 else -1.
	for i in 15:
		var bone := _fingers[side][i]
		var thumb := i < 3
		var angle: float = amount * (.6 if thumb else [1.25, 1.5, 1.][i % 3]) + (0. if thumb else float(i / 3 - 1) * .035)
		var axis := Vector3(0., s * .75, -s).normalized() if thumb else Vector3(0., 0., -s)
		_rig.set_bone_pose_rotation(bone, _rig.get_bone_rest(bone).basis.get_rotation_quaternion() * Quaternion((_rest[bone].inverse() * axis).normalized(), angle))
