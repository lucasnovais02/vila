extends CharacterBody3D
## Character controller. Reads input, runs the state machine and feeds the animation modules.
## Call start(height, camera) once after the node is in the tree.
## height is a Callable(x, z) that returns the ground height under a point.

const Moves = preload("res://visitantes/snayneo/moves.gd")
const Motion = preload("res://visitantes/snayneo/motion.gd")
const Garment = preload("res://visitantes/snayneo/garment.gd")
const Blade = preload("res://visitantes/snayneo/blade.gd")
const Fx = preload("res://visitantes/snayneo/fx.gd")
const Face = preload("res://visitantes/snayneo/face.gd")
const FollowCamera = preload("res://visitantes/snayneo/follow_camera.gd")

enum State { GROUND, AIR, DASH, ATTACK }

const WALK := 1.45
const RUN := 4.7
const SPRINT := 6.8
const GRAVITY := 17.5
const LEAP := 6.2
const FIELD_RADIUS := 1000.
const DASH_TIME := .42
const SKILL_COOLDOWN := 4.

const COMBO: Array[StringName] = [&"Slash1", &"Slash2", &"Slash3", &"Slash4"]
const SKILL := &"Rush"

@onready var body: Node3D = $Hero

var camera: FollowCamera
var ground: Callable
var motion: Motion
var garment: Garment
var blade: Blade
var face: Face
var state := State.GROUND
var visual_position := Vector3.ZERO
var sprinting := false
var airborne: bool:
	get: return state == State.AIR
var skill_wait := 0.

var _before := Vector3.ZERO
var _time := 0.
var _time_before := 0.
var _heading := PI
var _aim := PI
var _spin := 0.
var _walk_only := false
var _dash_count := 0
var _dash_wait := 0.
var _dash_dir := Vector3.FORWARD
var _want_jump := 0.
var _want_attack := 0.
var _want_dash := 0.
var _want_skill := 0.
var _combo := 0
var _combo_memory := 0.
var _move: Moves.Move
var _rise := 0.
var _struck := false
var _rest_time := 0.
var _guard_time := 0.
var _coyote := 0.
var _push := 0.
var _flat := Vector3.ZERO
var _ghost_wait := 0.

func start(height: Callable, follow: FollowCamera) -> void:
	ground = height
	camera = follow
	camera.subject = self
	camera.ground = height
	position.y = float(height.call(0., 0.)) + .01
	_before = position
	visual_position = position
	floor_constant_speed = true
	body.top_level = true
	var rig: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	motion = Motion.new(rig)
	garment = Garment.new(rig, _heading)
	face = Face.new((body.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D).material_override)
	blade = Blade.new()
	blade.attach(rig)
	Fx.prepare_ghosts(self, body)
	_process(.016)
	camera.start()
	Fx.warm(self, blade.paints())
	for key: StringName in COMBO + [SKILL]: Moves.get_move(key)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED: press(&"attack")
			else: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.button_index == MOUSE_BUTTON_RIGHT: press(&"dash")
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_SPACE: press(&"jump")
			KEY_SHIFT: press(&"dash")
			KEY_CTRL: _walk_only = not _walk_only
			KEY_E: press(&"skill")
			KEY_F: press(&"flip")
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6: face.pick(event.physical_keycode - KEY_1)

func press(what: StringName) -> void:
	match what:
		&"attack": _want_attack = .32
		&"dash": _want_dash = .2
		&"jump": _want_jump = .16
		&"skill": _want_skill = .25
		&"flip":
			if state == State.GROUND and _flat.length() < .3:
				_enter(State.GROUND)
				motion.flip()

func _tick_timers(dt: float) -> void:
	_want_jump = maxf(0., _want_jump - dt)
	_want_attack = maxf(0., _want_attack - dt)
	_want_dash = maxf(0., _want_dash - dt)
	_want_skill = maxf(0., _want_skill - dt)
	_dash_wait = maxf(0., _dash_wait - dt)
	_combo_memory = maxf(0., _combo_memory - dt)
	_coyote = maxf(0., _coyote - dt)
	_guard_time = maxf(0., _guard_time - dt)
	skill_wait = maxf(0., skill_wait - dt)
	if _combo_memory == 0. and state != State.ATTACK: _combo = 0
	if _dash_wait == 0.: _dash_count = 0

func _physics_process(dt: float) -> void:
	if motion == null: return
	_before = global_position
	_time_before = _time
	_tick_timers(dt)
	var stick := Input.get_vector(&"west", &"east", &"north", &"south")
	var wish := Vector3(stick.x, 0., stick.y).rotated(Vector3.UP, camera.yaw)
	_time += dt
	match state:
		State.GROUND: _on_ground(dt, wish)
		State.AIR: _in_air(dt, wish)
		State.DASH: _in_dash(wish)
		State.ATTACK: _in_attack(dt, wish)
	var last := Vector2(velocity.x, velocity.z)
	velocity.x = _flat.x
	velocity.z = _flat.z
	velocity.y = -1. if is_on_floor() and velocity.y <= 0. else velocity.y - GRAVITY * dt
	move_and_slide()
	var rim := Vector2(global_position.x, global_position.z).limit_length(FIELD_RADIUS)
	global_position.x = rim.x
	global_position.z = rim.y
	var forward := Vector2(sin(_heading), cos(_heading))
	_push = (Vector2(velocity.x, velocity.z) - last).dot(forward) / dt if state == State.GROUND else 0.
	if is_on_floor(): _coyote = .1

func _holding_dash() -> bool:
	return Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)

func _on_ground(dt: float, wish: Vector3) -> void:
	var moving := wish.length_squared() > .01
	if not moving or not _holding_dash(): sprinting = false
	var pace := SPRINT if sprinting else (WALK if _walk_only else RUN)
	if moving:
		motion.intent = pace
		_aim = atan2(wish.x, wish.z)
		if _flat.length() < .05 and motion.speed < .3:
			motion.step_off()
			motion.blend(.07)
		motion.gesture = false
	_flat = _flat.move_toward(wish * pace, (24. if moving else 17.) * dt)
	_abilities(wish)
	if state == State.GROUND and not is_on_floor() and _coyote == 0.:
		_enter(State.AIR, .1)

func _abilities(wish: Vector3) -> bool:
	if _want_skill > 0. and skill_wait == 0.:
		_want_skill = 0.
		skill_wait = SKILL_COOLDOWN
		_strike(SKILL, wish)
		return true
	if _want_dash > 0. and _dash_count < 2:
		_dash(wish)
		return true
	if _want_attack > 0.:
		_want_attack = 0.
		_strike(COMBO[_combo], wish)
		_combo = (_combo + 1) % COMBO.size()
		return true
	if _want_jump > 0. and _coyote > 0.:
		_want_jump = 0.
		_coyote = 0.
		velocity.y = LEAP
		_enter(State.AIR, .065)
		Fx.dust(self, global_position, 6)
		return true
	return false

func _in_air(dt: float, wish: Vector3) -> void:
	var moving := wish.length_squared() > .01
	_flat = _flat.move_toward(wish * clampf(_flat.length(), RUN, SPRINT), 11. * dt)
	if moving: _aim = atan2(wish.x, wish.z)
	if _want_dash > 0. and _dash_count < 1:
		_dash(wish)
	elif is_on_floor() and velocity.y <= 0. and _time > .08:
		motion.thump(clampf(-_rise * LEAP, 1., 9.) * (.36 if moving else .62))
		motion.step_off()
		_enter(State.GROUND, .085)
		Fx.dust(self, global_position, 8)

func _dash(wish: Vector3) -> void:
	_want_dash = 0.
	_dash_count += 1
	_dash_wait = .75
	if wish.length_squared() > .01: _dash_dir = wish.normalized()
	else: _dash_dir = Vector3(sin(_heading), 0., cos(_heading))
	_aim = atan2(_dash_dir.x, _dash_dir.z)
	velocity.y = maxf(velocity.y, 0.)
	_enter(State.DASH, .06)
	blade.sheathe()
	motion.guard = false
	_guard_time = 0.
	camera.kick(5.)
	Fx.dust(self, global_position, 8)
	_ghost_wait = 0.

func _in_dash(wish: Vector3) -> void:
	var t := _time / DASH_TIME
	_flat = _dash_dir * lerpf(13.5, 5.6, smoothstep(.1, 1., t))
	if velocity.y < 0.: velocity.y *= .5
	if _want_attack > 0. and t > .55:
		_want_attack = 0.
		_strike(COMBO[0], wish)
		_combo = 1
	elif _want_jump > 0. and t > .4 and is_on_floor(): _abilities(wish)
	elif t >= 1.:
		sprinting = _holding_dash() and wish.length_squared() > .01
		motion.step_off(.88)
		if is_on_floor(): _enter(State.GROUND, .1)
		else: _enter(State.AIR, .1)

func _strike(key: StringName, wish: Vector3) -> void:
	if wish.length_squared() > .01: _aim = atan2(wish.x, wish.z)
	sprinting = false
	_enter(State.ATTACK, .075 if motion.action else .085)
	_move = Moves.get_move(key)
	motion.play(key, .07)
	blade.draw_out()
	motion.guard = true
	_guard_time = 3.4
	_struck = false

func _in_attack(dt: float, wish: Vector3) -> void:
	var forward := (_move.travel(_time) - _move.travel(_time_before)) / maxf(dt, .0001)
	_flat = Vector3(sin(_aim), 0., cos(_aim)) * forward
	if not _struck and _time >= float(_move.cuts[0][0]) + .1:
		_struck = true
		camera.shake(_move.weight)
		camera.kick(_move.weight * 14.)
	if _time >= _move.cancel:
		_combo_memory = .6
		if _abilities(wish): return
		if wish.length_squared() > .01:
			motion.step_off()
			_enter(State.GROUND, .11)
			return
	elif _want_dash > 0. and _time > float(_move.cuts[0][0]) + .12 and _dash_count < 2:
		_dash(wish)
		return
	if _time >= _move.length: _enter(State.GROUND, .19)

func _enter(next: State, halflife := .1) -> void:
	_heading = wrapf(_heading + motion.spin, -PI, PI)
	motion.spin = 0.
	motion.action = null
	motion.gesture = false
	motion.airborne = next == State.AIR
	motion.dash = 0. if next == State.DASH else -1.
	motion.blend(halflife)
	state = next
	_time = 0.
	_time_before = 0.

func _process(delta: float) -> void:
	if motion == null: return
	var dt := clampf(delta, .0005, .05)
	var part := Engine.get_physics_interpolation_fraction()
	visual_position = _before.lerp(global_position, part)
	var w := 2. / (.1 if state == State.ATTACK or state == State.DASH else .15)
	var off := angle_difference(_aim, _heading)
	var next := (off + (_spin + w * off) * dt) * exp(-w * dt)
	_spin = (next - off) / dt
	_heading = wrapf(_aim + next, -PI, PI)
	body.global_position = visual_position
	body.rotation.y = _heading
	if _guard_time <= 0. and motion.guard:
		motion.guard = false
		blade.sheathe()
	var moment := lerpf(_time_before, _time, part)
	motion.action_time = moment
	if state == State.DASH: motion.dash = clampf(moment / DASH_TIME, 0., 1.)
	if state != State.AIR: _rise = 0.
	elif not is_on_floor() or velocity.y > 0.: _rise = lerpf(_rise, velocity.y / LEAP, 1. - exp(-32. * dt))
	motion.rise = _rise
	var pace := Vector2(get_real_velocity().x, get_real_velocity().z).length() if state == State.GROUND else _flat.length()
	motion.update(dt, pace, _spin, _push, _gaze(), body.global_transform, ground, 0. if state == State.AIR else 1.)
	var drift := velocity
	if state != State.AIR: drift.y = 0.
	garment.step(dt, _heading + motion.spin, drift)
	blade.follow(dt, motion.blade_pose, state == State.ATTACK and _move.cutting(moment))
	face.update(dt, _mood(moment))
	_idle_gesture(dt)
	if state == State.DASH:
		_ghost_wait -= dt
		if _ghost_wait <= 0.:
			_ghost_wait = .075
			Fx.ghost(body)

func _mood(moment: float) -> StringName:
	if motion.gesture: return &"wink" if motion.gesture_time > 1.5 and motion.gesture_time < 2.7 else &"smile"
	match state:
		State.ATTACK: return &"shout" if _move.cutting(moment) else &"angry"
		State.AIR: return &"surprised"
		State.DASH: return &"angry"
	return &"angry" if motion.guard else &"calm"

func _idle_gesture(dt: float) -> void:
	var calm := state == State.GROUND and _flat.length() < .1 and not motion.gesture and not motion.guard
	_rest_time = _rest_time + dt if calm else 0.
	if _rest_time > 14.: press(&"flip")

func _gaze() -> Vector2:
	if motion.gesture or state == State.DASH or state == State.ATTACK: return Vector2.ZERO
	var eyes := visual_position + Vector3.UP * 1.5
	var still := _flat.length() < .5
	var lens := camera.global_position - eyes
	var a := angle_difference(_heading, atan2(lens.x, lens.z))
	if still and absf(a) < 1.35:
		return Vector2(clampf(a, -1.05, 1.05), clampf(-atan2(lens.y, Vector2(lens.x, lens.z).length()), -.42, .3))
	var ahead := -camera.global_basis.z
	var b := angle_difference(_heading, atan2(ahead.x, ahead.z))
	if absf(b) > 2.1: return Vector2(clampf(_spin * .06, -.4, .4), 0.)
	var gain := 1. if still else .55
	return Vector2(clampf(b * gain + _spin * .05, -1.05, 1.05), clampf(-asin(ahead.y) * gain * .6, -.35, .3))
