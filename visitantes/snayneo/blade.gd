extends Node3D
## The sword in the right hand and its trail.

const LENGTH := 1.04
const LIFE := .24
const ROOT := .30

var _out := 0.
var _goal := 0.
var _force := 0.
var _points: Array[Dictionary] = []
var _ribbon := ImmediateMesh.new()
var _trail := MeshInstance3D.new()
var _steel := ShaderMaterial.new()
var _glow := ShaderMaterial.new()
var _rig: Skeleton3D

func attach(rig: Skeleton3D) -> void:
	_rig = rig
	rig.add_child(self)
	_steel.shader = preload("res://visitantes/snayneo/blade.gdshader")
	_steel.set_shader_parameter("span", LENGTH)
	var shape := MeshInstance3D.new()
	shape.mesh = _forge()
	shape.material_override = _steel
	add_child(shape)
	_trail.mesh = _ribbon
	_trail.top_level = true
	_trail.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glow.shader = preload("res://visitantes/snayneo/slash.gdshader")
	_trail.material_override = _glow
	_trail.custom_aabb = AABB(Vector3.ONE * -60., Vector3.ONE * 120.)
	add_child(_trail)
	_trail.global_transform = Transform3D.IDENTITY
	visible = false

func paints() -> Array[Material]:
	return [_steel, _glow]

func draw_out() -> void:
	_goal = 1.
	visible = true

func sheathe() -> void:
	_goal = 0.

func follow(dt: float, pose: Transform3D, cutting: bool) -> void:
	transform = pose
	_out = move_toward(_out, _goal, dt * (6.5 if _goal > _out else 2.6))
	_steel.set_shader_parameter("reveal", smoothstep(0., 1., _out))
	_force = move_toward(_force, 1. if cutting else 0., dt * (14. if cutting else 9.))
	for point in _points: point.age += dt
	while not _points.is_empty() and _points[0].age > LIFE: _points.pop_front()
	_ribbon.clear_surfaces()
	if _out == 0. and _points.is_empty():
		visible = false
		return
	if _force > 0.:
		var now := _rig.global_transform * pose
		_points.append({"at": now.origin, "dir": now.basis.y.normalized(), "age": 0., "force": _force})
	if _points.size() < 3: return
	_ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := _points.size()
	for i in n - 1:
		var p0 := _points[maxi(i - 1, 0)]
		var p1 := _points[i]
		var p2 := _points[i + 1]
		var p3 := _points[mini(i + 2, n - 1)]
		for k in 7 if i == n - 2 else 6:
			var t := k / 6.
			var life := 1. - lerpf(p1.age, p2.age, t) / LIFE
			var force := lerpf(p1.force, p2.force, t)
			var at := (p1.at as Vector3).cubic_interpolate(p2.at, p0.at, p3.at, t)
			var dir := (p1.dir as Vector3).cubic_interpolate(p2.dir, p0.dir, p3.dir, t).normalized()
			_ribbon.surface_set_uv(Vector2(life, 0.))
			_ribbon.surface_set_uv2(Vector2(force, 0.))
			_ribbon.surface_add_vertex(at + dir * lerpf(LENGTH * .8, ROOT, smoothstep(0., .9, life)))
			_ribbon.surface_set_uv(Vector2(life, 1.))
			_ribbon.surface_set_uv2(Vector2(force, 0.))
			_ribbon.surface_add_vertex(at + dir * LENGTH * 1.02)
	_ribbon.surface_end()

func _forge() -> ArrayMesh:
	var pen := SurfaceTool.new()
	pen.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark := Color("2a1a26")
	var body := Color("8f1630")
	var edge := Color("ffd9d2")
	var gold := Color("d8a24a")
	const N := 28
	const BASE := .115
	var rows: Array[PackedVector3Array] = []
	for i in N + 1:
		var t := float(i) / N
		var bow := -.085 * t * t
		var wide := .027 * (1. - .22 * t) * sqrt(clampf((1. - t) / .12, 0., 1.))
		var y := lerpf(BASE, LENGTH, t)
		var thick := .0075 * (1. - .55 * t)
		rows.append(PackedVector3Array([Vector3(-.019 * (1. - .3 * t) * minf(1., (1. - t) * 14.) + bow, y, 0.), Vector3(wide * .25 + bow, y, thick), Vector3(wide + bow, y, 0.)]))
	for i in N:
		for s: float in [1., -1.]:
			var flip := Vector3(1., 1., s)
			_quad(pen, rows[i][0], rows[i][1] * flip, rows[i + 1][0], rows[i + 1][1] * flip, dark, body)
			_quad(pen, rows[i][1] * flip, rows[i][2], rows[i + 1][1] * flip, rows[i + 1][2], body.lightened(.12), edge)
	_tube(pen, -.105, .10, .0125, .0125, dark)
	_tube(pen, .098, .112, .041, .041, gold)
	_tube(pen, .112, .128, .019, .016, gold)
	_tube(pen, -.122, -.104, .016, .0145, gold)
	for i in 6: _tube(pen, -.09 + i * .031, -.079 + i * .031, .0142, .0142, body)
	return pen.commit()

func _quad(pen: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, left: Color, right: Color) -> void:
	for pair: Array in [[a, left], [b, right], [c, left], [b, right], [d, right], [c, left]]:
		pen.set_color(pair[1])
		pen.add_vertex(pair[0])

func _tube(pen: SurfaceTool, low: float, high: float, r0: float, r1: float, tint: Color) -> void:
	const SIDES := 14
	for i in SIDES:
		var a := i * TAU / SIDES
		var b := (i + 1) * TAU / SIDES
		var da := Vector3(cos(a), 0., sin(a) * .8)
		var db := Vector3(cos(b), 0., sin(b) * .8)
		var shade := tint.lerp(tint.lightened(.35), .5 + .5 * sin(a))
		var up := Vector3.UP
		_quad(pen, da * r0 + up * low, db * r0 + up * low, da * r1 + up * high, db * r1 + up * high, shade, shade)
		for pair: Array in [[low, r0], [high, r1]]:
			for v: Vector3 in [up * pair[0], da * pair[1] + up * pair[0], db * pair[1] + up * pair[0]]:
				pen.set_color(tint)
				pen.add_vertex(v)
