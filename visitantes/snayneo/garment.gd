extends RefCounted
## Spring physics for the skirt, hair, jacket and tail. Call step after motion.update.

const P := "mixamorig_"
const STEP := 1. / 150.

class Link:
	var bone: int
	var parent: int
	var above: Link
	var tail: Vector3
	var length: float
	var pull: float
	var damp: float
	var reach: float
	var drag: float
	var wave := 0.
	var at := Vector3.ZERO
	var rate := Vector3.ZERO
	var joint := Vector3.ZERO
	var goal := Vector3.ZERO
	var turn := Quaternion.IDENTITY
	var shift := Vector3.ZERO
	var top: Array[float] = [0., 0.]
	var rim: Array[float] = [0., 0.]
	var pressed := 0.

var _rig: Skeleton3D
var _links: Array[Link] = []
var _skirt: Array[Link] = []
var _facing := PackedVector3Array()
var _hips: int
var _legs: Array[PackedInt32Array] = []
var _heading := 0.
var _velocity := Vector3.ZERO
var _force := Vector3.ZERO
var _clock := 0.
var _dt := .016
var _first := true
var _local := Quaternion.IDENTITY

func _init(sk: Skeleton3D, heading: float) -> void:
	_rig = sk
	_heading = heading
	_hips = sk.find_bone(P + "Hips")
	for side: String in ["Left", "Right"]:
		_legs.append(PackedInt32Array([sk.find_bone(P + side + "UpLeg"), sk.find_bone(P + side + "Leg")]))
	for i in 8:
		var a := i * TAU / 8.
		var out := Vector3(sin(a), 0., cos(a))
		_facing.append(out)
		_skirt.append(_add("Hem_%02d" % i, null, out * .052 + Vector3.DOWN * .175, 16., .5, .30, .42))
	for i in 8:
		for side in 2:
			var hip := sk.get_bone_global_rest(_legs[side][0]).origin
			var knee := sk.get_bone_global_rest(_legs[side][1]).origin
			var from := sk.get_bone_global_rest(_skirt[i].bone).origin - hip
			var normal := _outward(i, side, (knee - hip).normalized(), Quaternion.IDENTITY)
			_skirt[i].top[side] = from.dot(normal)
			_skirt[i].rim[side] = (from + _skirt[i].tail).dot(normal)
	for s: String in ["L", "R"]:
		_add("Jacket_" + s, null, Vector3(.02 if s == "L" else -.02, -.13, 0.), 19., .45, .13, .4)
		var strand: Link = null
		for i in 3: strand = _add("Braid_%02d_%s" % [i + 1, s], strand, _tail("Braid", i, 3, s), 15. - i * 1.5, .3, .34, .55)
		for lock: Array in [["Bob", 15.], ["Nape", 14.], ["Temple", 16.], ["Fringe", 21.]]:
			strand = null
			for i in 2: strand = _add("%s_%02d_%s" % [lock[0], i + 1, s], strand, _tail(lock[0], i, 2, s), float(lock[1]) - i * 2., .34, .24 if lock[0] != "Fringe" else .13, .5)
	var link: Link = null
	for i in 9:
		link = _add("Tail_%02d" % (i + 1), link, _tail("Tail", i, 9, ""), 11. - i * .35, .34, .3, .5)
		link.wave = .05 + i * .012

func _add(key: String, above: Link, tail: Vector3, pull: float, damp: float, reach: float, drag: float) -> Link:
	var link := Link.new()
	link.bone = _rig.find_bone(key)
	assert(link.bone >= 0, key)
	link.parent = _rig.get_bone_parent(link.bone)
	link.above = above
	link.tail = tail
	link.length = tail.length()
	link.pull = pull
	link.damp = damp
	link.reach = reach
	link.drag = drag
	_links.append(link)
	return link

func _tail(chain: String, i: int, count: int, side: String) -> Vector3:
	var suffix := "_" + side if side != "" else ""
	var k := mini(i, count - 2)
	var a := _rig.get_bone_global_rest(_rig.find_bone("%s_%02d%s" % [chain, k + 1, suffix])).origin
	var b := _rig.get_bone_global_rest(_rig.find_bone("%s_%02d%s" % [chain, k + 2, suffix])).origin
	return b - a

func step(delta: float, heading: float, velocity: Vector3) -> void:
	var dt := clampf(delta, .0001, .05)
	_clock += dt
	_dt = dt
	var world := Quaternion(Vector3.UP, heading)
	var local := world.inverse()
	_local = local
	if _first: _velocity = velocity
	var push := ((velocity - _velocity) / dt).limit_length(26.)
	_velocity = velocity
	_force = _force.lerp(-push * .5 - velocity.limit_length(9.) * 1.15, 1. - exp(-20. * dt))
	var steps := maxi(1, ceili(dt / STEP))
	var h := dt / steps
	var hips := _rig.get_bone_global_pose(_hips)
	var hang := hips.basis.get_rotation_quaternion()
	var thighs: Array[Vector3] = []
	var knees: Array[Vector3] = []
	for leg in _legs:
		thighs.append(world * _rig.get_bone_global_pose(leg[0]).origin)
		knees.append(world * _rig.get_bone_global_pose(leg[1]).origin)
	for link in _links:
		var base := link.above.turn if link.above else _turn_of(link.parent)
		var from := _rig.get_bone_global_pose(link.parent) * _rig.get_bone_rest(link.bone).origin
		var joint := world * from
		var aim := base * link.tail
		var skirt := link in _skirt
		if skirt: aim = hang.slerp(Quaternion(Vector3.UP, _yaw_of(hang)), .45) * link.tail
		if link.wave > 0.:
			var phase := _clock * 2.1 - (_links.size() - _links.find(link)) * -.55
			aim = Quaternion(Vector3.UP, link.wave * sin(phase * .8)) * Quaternion(Vector3.RIGHT, link.wave * .7 * cos(phase)) * aim
		var goal := world * aim
		if _first:
			link.joint = joint
			link.goal = goal
			link.at = goal
		for k in steps:
			var t := (k + 1.) / steps
			var dir := link.goal.lerp(goal, t)
			link.at -= (joint - link.joint) / steps * .8
			link.rate += ((dir - link.at) * link.pull * link.pull - link.rate * 2. * link.damp * link.pull + _force * link.drag) * h
			link.at += link.rate * h
			_hold(link, dir.normalized())
		if skirt: _drape(link, _skirt.find(link), world, joint, thighs, knees)
		link.joint = joint
		link.goal = goal
		_pose(link, base, local)
	_mix_skirt(local)
	_first = false

func _turn_of(bone: int) -> Quaternion:
	return _rig.get_bone_global_pose(bone).basis.get_rotation_quaternion() * _rig.get_bone_global_rest(bone).basis.get_rotation_quaternion().inverse()

static func _yaw_of(q: Quaternion) -> float:
	var f := q * Vector3.BACK
	return atan2(f.x, f.z)

func _hold(link: Link, dir: Vector3) -> void:
	var n := link.at.normalized()
	var angle := dir.angle_to(n)
	if angle > link.reach:
		var axis := dir.cross(n).normalized()
		n = dir.rotated(axis, link.reach)
		link.rate *= .9
	link.at = n * link.length
	link.rate -= n * link.rate.dot(n)

func _outward(i: int, side: int, axis: Vector3, world: Quaternion) -> Vector3:
	var s := 1. if side == 0 else -1.
	var ahead := world * Vector3.BACK
	ahead = (ahead - axis * ahead.dot(axis)).normalized()
	var aside := axis.cross(ahead) * -s
	if aside.dot(world * Vector3(s, 0., 0.)) < 0.: aside = -aside
	return (ahead * _facing[i].z + aside * maxf(_facing[i].x * s, 0.)).normalized()

func _drape(link: Link, i: int, world: Quaternion, joint: Vector3, thighs: Array[Vector3], knees: Array[Vector3]) -> void:
	var held := link.shift
	link.shift = Vector3.ZERO
	link.pressed = 0.
	var normals: Array[Vector3] = []
	var share := .48 if i == 0 else 1.
	for side in 2:
		normals.append(_outward(i, side, (knees[side] - thighs[side]).normalized(), world))
		if _facing[i].x * (1. if side == 0 else -1.) < -.1: continue
		var lack := link.top[side] - (joint + link.shift - thighs[side]).dot(normals[side])
		if lack > 0.: link.shift += normals[side] * minf(lack, .11) * share
	link.shift = held.lerp(link.shift, 1. - exp(-40. * _dt))
	for pass_index in 4:
		if i == 0 and pass_index > 0: break
		for side in 2:
			if _facing[i].x * (1. if side == 0 else -1.) < -.1: continue
			var lack := share * (link.rim[side] + .014 * smoothstep(0., .5, absf((knees[side] - thighs[side]).normalized().dot(world * Vector3.BACK))) - (joint + link.shift + link.at - thighs[side]).dot(normals[side]))
			if lack <= 0.: continue
			link.pressed = maxf(link.pressed, smoothstep(0., .03, lack))
			link.at = (link.at + normals[side] * lack).normalized() * link.length
			link.rate -= normals[side] * minf(link.rate.dot(normals[side]), 0.)

func _pose(link: Link, base: Quaternion, local: Quaternion) -> void:
	link.turn = _swing((base * link.tail).normalized(), (local * link.at).normalized()) * base
	_write(link)

func _write(link: Link) -> void:
	var rest := _rig.get_bone_global_rest(link.bone).basis.get_rotation_quaternion()
	var parent := _rig.get_bone_global_pose(link.parent).basis.get_rotation_quaternion()
	_rig.set_bone_pose_rotation(link.bone, (parent.inverse() * link.turn * rest).normalized())
	if link.top[0] != 0.: _rig.set_bone_pose_position(link.bone, _rig.get_bone_rest(link.bone).origin + parent.inverse() * (_local * link.shift))

static func _swing(a: Vector3, b: Vector3) -> Quaternion:
	return Quaternion(a, b) if a.dot(b) > -.999 else Quaternion.IDENTITY

func _mix_skirt(local: Quaternion) -> void:
	var base := _turn_of(_hips)
	var raw: Array[Vector3] = []
	for link in _skirt: raw.append(base.inverse() * (local * link.at) - link.tail)
	for i in 8:
		var link := _skirt[i]
		var near := (raw[(i + 7) % 8] + raw[(i + 1) % 8]) * .5
		var mixed := raw[i].lerp(near, .26 * (1. - link.pressed))
		link.turn = base * _swing(link.tail.normalized(), (link.tail + mixed).normalized())
		_write(link)
