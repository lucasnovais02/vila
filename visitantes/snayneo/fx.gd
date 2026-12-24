extends RefCounted
## Short effects: dust and dash afterimages.

static var _ghosts: Array[Node3D] = []
static var _next := 0
static var _puff: SphereMesh
static var _shrink: Curve

static func prepare_ghosts(owner: Node, source: Node3D) -> void:
	_ghosts.clear()
	_next = 0
	for i in 4:
		var copy := (preload("res://visitantes/snayneo/Demon.glb") as PackedScene).instantiate() as Node3D
		copy.top_level = true
		copy.visible = false
		owner.add_child(copy)
		var tint := ShaderMaterial.new()
		tint.shader = preload("res://visitantes/snayneo/ghost.gdshader")
		for part: MeshInstance3D in copy.find_children("*", "MeshInstance3D", true, false):
			part.material_override = tint
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		copy.set_meta("tint", tint)
		copy.set_meta("rig", copy.find_children("*", "Skeleton3D", true, false)[0])
		_ghosts.append(copy)
	source.set_meta("rig", source.find_children("*", "Skeleton3D", true, false)[0])

static func warm(owner: Node3D, paints: Array[Material]) -> void:
	var low := owner.global_position + Vector3.DOWN * 2.2
	dust(owner, low, 4)
	var samples: Array[Node3D] = []
	for paint in paints:
		var sample := MeshInstance3D.new()
		sample.mesh = QuadMesh.new()
		sample.material_override = paint
		sample.top_level = true
		owner.add_child(sample)
		sample.global_position = low
		samples.append(sample)
	for copy in _ghosts:
		copy.global_position = low
		copy.visible = true
	for i in 4: await owner.get_tree().process_frame
	for copy in _ghosts: copy.hide()
	for sample in samples: sample.queue_free()

static func ghost(source: Node3D) -> void:
	var copy := _ghosts[_next]
	_next = (_next + 1) % _ghosts.size()
	var from: Skeleton3D = source.get_meta("rig")
	var to: Skeleton3D = copy.get_meta("rig")
	for b in from.get_bone_count():
		to.set_bone_pose_rotation(b, from.get_bone_pose_rotation(b))
		to.set_bone_pose_position(b, from.get_bone_pose_position(b))
	copy.global_transform = source.global_transform
	copy.visible = true
	var tint: ShaderMaterial = copy.get_meta("tint")
	var tween := copy.create_tween()
	tween.tween_method(func(v: float) -> void: tint.set_shader_parameter("power", v), 0., .3, .06)
	tween.tween_method(func(v: float) -> void: tint.set_shader_parameter("power", v), .3, 0., .26)
	tween.tween_callback(copy.hide)

static func _particles(owner: Node3D, at: Vector3, amount: int, life: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 1.
	p.top_level = true
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	owner.add_child(p)
	p.global_position = at
	p.finished.connect(p.queue_free)
	if _shrink == null:
		_shrink = Curve.new()
		_shrink.add_point(Vector2(0., 1.))
		_shrink.add_point(Vector2(1., 0.))
	p.scale_amount_curve = _shrink
	return p

static func _flat_material(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = tint
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func dust(owner: Node3D, at: Vector3, amount: int) -> void:
	var p := _particles(owner, at + Vector3.UP * .06, amount, .5)
	if _puff == null:
		_puff = SphereMesh.new()
		_puff.radius = .085
		_puff.height = .17
		_puff.radial_segments = 10
		_puff.rings = 5
		_puff.material = _flat_material(Color(.97, .95, .86, .34))
	p.mesh = _puff
	p.direction = Vector3.UP
	p.spread = 84.
	p.gravity = Vector3.UP * .5
	p.initial_velocity_min = .7
	p.initial_velocity_max = 2.1
	p.damping_min = 3.
	p.damping_max = 4.
	p.emitting = true
