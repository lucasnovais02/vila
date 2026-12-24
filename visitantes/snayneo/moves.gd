extends RefCounted
## Sword moves as key poses over time. Angles are in degrees, distances in meters.
## cancel is the moment the next move may start, cut is when the trail is visible, weight is the camera shake.

##

const Pose = preload("res://visitantes/snayneo/motion.gd")

const CHANNELS := {"go": 1, "spin": 1, "hip": 3, "hr": 3, "ch": 3, "hd": 3, "l": 4, "r": 4, "up": 2, "h": 3, "b": 2, "lh": 3}
const WIDTH := 32
const READY := {"go": [0.], "spin": [0.], "hip": [0., -.062, -.01], "hr": [-20., 5., 1.], "ch": [-26., 6., -1.], "hd": [-4., 3., 1.],
	"l": [.095, .15, 0., 4.], "r": [-.115, -.17, 6., -34.], "up": [0., 0.],
	"h": [-83., -63., .88], "b": [-28., -25.], "lh": [8., -42., .72]}

const LIST := {
	&"Slash1": {"cancel": .56, "cut": [[.22, .56]], "weight": .05, "keys": [
		{"t": 0.},
		{"t": .22, "hip": [-.03, -.09, -.05], "hr": [-40., 4., 0.], "ch": [-64., 5., -5.], "hd": [-14., 2., 0.], "r": [-.12, -.17, 0., -46.], "h": [-124., 2., .80], "b": [-200., 26.], "lh": [10., -6., .85]},
		{"t": .38, "go": [.42], "hip": [.01, -.13, .04], "hr": [6., 8., 2.], "ch": [2., 12., 3.], "hd": [0., 4., 0.], "r": [-.10, .80, 0., 0.], "h": [-22., -6., .97], "b": [-64., 6.], "lh": [70., -22., .72]},
		{"t": .49, "go": [.55], "hr": [34., 8., 3.], "ch": [48., 12., 5.], "hd": [10., 4., 0.], "l": [.10, .15, 22., 10.], "h": [50., -14., .95], "b": [44., -4.], "lh": [118., -32., .76]},
		{"t": .68, "go": [.60], "hip": [.01, -.12, .03], "hr": [42., 7., 3.], "ch": [60., 9., 5.], "l": [.11, .15, 32., 14.], "h": [80., -20., .84], "b": [128., 6.], "lh": [128., -38., .76]},
		{"t": 1.02, "go": [.61], "hip": [.01, -.10, .02], "hr": [38., 6., 2.], "ch": [54., 8., 4.], "h": [82., -28., .82], "b": [138., 2.]},
	]},
	&"Slash2": {"cancel": .54, "cut": [[.2, .56]], "weight": .05, "keys": [
		{"t": 0., "hip": [.01, -.12, .03], "hr": [42., 7., 3.], "ch": [60., 9., 5.], "hd": [10., 4., 0.], "l": [.11, -.45, 32., 14.], "r": [-.10, .20, 0., 0.], "h": [80., -20., .84], "b": [128., 6.], "lh": [128., -38., .76]},
		{"t": .19, "hip": [.03, -.15, 0.], "hr": [48., 9., 4.], "ch": [70., 14., 7.], "h": [92., -36., .80], "b": [166., -20.], "lh": [124., -44., .72]},
		{"t": .35, "go": [.40], "hip": [0., -.11, .04], "hr": [4., 7., 0.], "ch": [6., 9., -1.], "hd": [2., 2., 0.], "l": [.11, .68, 0., 6.], "h": [26., -6., .97], "b": [70., -8.], "lh": [72., -40., .70]},
		{"t": .46, "go": [.52], "hr": [-28., 5., -2.], "ch": [-42., 3., -6.], "hd": [-8., 0., 0.], "r": [-.11, .20, 20., -18.], "h": [-52., 18., .96], "b": [-40., 20.], "lh": [44., -36., .74]},
		{"t": .66, "go": [.57], "hip": [0., -.09, .02], "hr": [-38., 4., -2.], "ch": [-58., 1., -7.], "r": [-.12, .20, 32., -32.], "h": [-86., 30., .88], "b": [-128., 40.], "lh": [28., -30., .78]},
		{"t": 1., "go": [.58], "hip": [0., -.08, .01], "hr": [-34., 4., -1.], "ch": [-50., 2., -5.], "h": [-88., 18., .86], "b": [-134., 30.]},
	]},
	&"Slash3": {"cancel": .62, "cut": [[.26, .62]], "weight": .16, "keys": [
		{"t": 0., "hip": [0., -.09, .02], "hr": [-38., 4., -2.], "ch": [-58., 1., -7.], "hd": [-8., 0., 0.], "l": [.11, .11, 0., 6.], "r": [-.12, -.37, 32., -32.], "h": [-86., 30., .88], "b": [52., 140.], "lh": [28., -30., .78]},
		{"t": .25, "go": [.06], "hip": [0., -.04, -.03], "hr": [-18., -2., 0.], "ch": [-26., -8., -3.], "hd": [-4., -3., 0.], "h": [-34., 66., .80], "b": [4., 146.], "lh": [30., 52., .74]},
		{"t": .41, "go": [.42], "hip": [0., -.12, .05], "hr": [-2., 9., 0.], "ch": [-2., 16., 0.], "hd": [0., 3., 0.], "r": [-.10, .82, 0., 0.], "h": [-12., 16., .97], "b": [0., 66.], "lh": [26., 2., .84]},
		{"t": .51, "go": [.55], "hip": [0., -.19, .06], "hr": [5., 15., 0.], "ch": [8., 27., 2.], "hd": [0., 8., 0.], "l": [.11, .11, 26., 10.], "h": [2., -34., .96], "b": [0., -8.], "lh": [58., -46., .72]},
		{"t": .72, "go": [.59], "hip": [0., -.205, .05], "hr": [7., 16., 0.], "ch": [13., 30., 3.], "l": [.11, .11, 36., 12.], "h": [12., -47., .90], "b": [8., -36.], "lh": [82., -52., .74]},
		{"t": 1.08, "go": [.60], "hip": [0., -.13, .02], "hr": [6., 11., 0.], "ch": [10., 18., 2.], "h": [14., -48., .88], "b": [12., -30.]},
	]},
	&"Slash4": {"cancel": .96, "cut": [[.26, .98]], "weight": .2, "keys": [
		{"t": 0., "hip": [0., -.205, .05], "hr": [7., 16., 0.], "ch": [13., 30., 3.], "hd": [0., 8., 0.], "l": [.11, -.48, 36., 12.], "r": [-.10, .23, 0., 0.], "h": [12., -47., .90], "b": [8., -36.], "lh": [82., -52., .74]},
		{"t": .26, "go": [.06], "hip": [0., -.15, 0.], "hr": [-26., 7., 0.], "ch": [-48., 9., -4.], "hd": [-12., 3., 0.], "l": [.10, -.20, 10., 6.], "h": [-104., -16., .88], "b": [-150., -8.], "lh": [6., -18., .80]},
		{"t": .48, "go": [.30], "spin": [150.], "hip": [0., -.08, 0.], "hr": [-12., 5., 0.], "ch": [-28., 7., -4.], "hd": [10., 2., 0.], "l": [.07, .30, 14., 0.], "r": [-.09, .30, 10., 0.], "up": [0., .10], "h": [-82., -4., .97], "b": [-106., 2.], "lh": [84., -14., .84]},
		{"t": .70, "go": [.52], "spin": [330.], "hip": [0., -.12, .03], "hr": [2., 7., 1.], "ch": [2., 10., 1.], "hd": [6., 3., 0.], "l": [.10, .30, 12., 4.], "r": [-.10, .78, 0., 0.], "up": [0., 0.], "h": [-30., -6., .97], "b": [-48., 2.], "lh": [100., -24., .80]},
		{"t": .84, "go": [.60], "spin": [360.], "hip": [0., -.15, .05], "hr": [30., 8., 3.], "ch": [46., 12., 5.], "l": [.10, .30, 26., 10.], "h": [50., -12., .95], "b": [56., -2.], "lh": [122., -32., .78]},
		{"t": 1.06, "go": [.64], "hip": [0., -.14, .04], "hr": [40., 7., 3.], "ch": [62., 9., 5.], "h": [84., -18., .85], "b": [142., 10.]},
		{"t": 1.5, "go": [.65], "hip": [0., -.10, .02], "hr": [34., 6., 2.], "ch": [52., 8., 4.], "h": [84., -28., .82], "b": [146., 2.]},
	]},
	&"Rush": {"cancel": 1., "cut": [[.34, .84]], "weight": .3, "glide": true, "keys": [
		{"t": 0.},
		{"t": .30, "hip": [0., -.19, -.04], "hr": [26., 12., 0.], "ch": [58., 24., 4.], "hd": [4., 8., 0.], "l": [.10, -.36, 38., 12.], "r": [-.10, .20, 0., 0.], "h": [88., -46., .74], "b": [158., -12.], "lh": [52., -58., .66]},
		{"t": .42, "go": [1.3], "hip": [0., -.21, .06], "hr": [14., 16., 0.], "ch": [34., 26., 2.], "l": [.10, .90, 42., 10.], "r": [-.10, 1.56, 0., 0.], "h": [54., -30., .9], "b": [112., -8.]},
		{"t": .54, "go": [3.1], "hip": [0., -.19, .07], "hr": [-12., 14., 0.], "ch": [-20., 18., -3.], "hd": [-4., 5., 0.], "l": [.10, 2.68, 44., 10.], "r": [-.10, 3.40, 0., 0.], "h": [-28., -2., .97], "b": [8., 2.], "lh": [86., -36., .78]},
		{"t": .66, "go": [3.9], "hr": [-30., 12., -2.], "ch": [-52., 13., -6.], "hd": [-8., 3., 0.], "l": [.10, 3.47, 44., 10.], "r": [-.10, 4.20, 0., 0.], "h": [-84., 10., .97], "b": [-78., 10.], "lh": [70., -30., .84]},
		{"t": .98, "go": [4.05], "hip": [0., -.18, .05], "hr": [-34., 10., -2.], "ch": [-60., 10., -7.], "l": [.10, 3.62, 42., 10.], "r": [-.10, 4.35, 0., 0.], "h": [-98., 14., .95], "b": [-106., 15.]},
		{"t": 1.4, "go": [4.06], "hip": [0., -.10, .01], "hr": [-28., 7., 0.], "ch": [-44., 7., -3.], "l": [.10, 3.78, 12., 6.], "r": [-.11, 4.18, 0., -8.], "h": [-92., -26., .9], "b": [-74., -8.]},
	]},
}

static var _ready: Dictionary[StringName, Move] = {}

static func get_move(key: StringName) -> Move:
	if not _ready.has(key): _ready[key] = Move.new(LIST[key])
	return _ready[key]

class Move:
	var length: float
	var cancel: float
	var weight: float
	var glide: bool
	var cuts: Array
	var _times := PackedFloat32Array()
	var _keys: Array[PackedFloat32Array] = []
	var _slopes: Array[PackedFloat32Array] = []
	var _at: Dictionary[String, int] = {}

	func _init(data: Dictionary) -> void:
		cancel = data.cancel
		weight = data.weight
		glide = data.get("glide", false)
		cuts = data.cut
		var n := 0
		for key: String in CHANNELS:
			_at[key] = n
			n += CHANNELS[key]
		assert(n == WIDTH)
		var pose: Dictionary = READY.duplicate()
		for key: Dictionary in data.keys:
			pose.merge(key, true)
			_times.append(key.t)
			var row := PackedFloat32Array()
			for name: String in CHANNELS:
				assert(pose[name].size() == CHANNELS[name], name)
				row.append_array(PackedFloat32Array(pose[name]))
			_keys.append(row)
		length = _times[-1]
		for k in _keys.size():
			var row := PackedFloat32Array()
			row.resize(WIDTH)
			if k > 0 and k < _keys.size() - 1:
				var h0 := _times[k] - _times[k - 1]
				var h1 := _times[k + 1] - _times[k]
				for i in WIDTH:
					var d0 := (_keys[k][i] - _keys[k - 1][i]) / h0
					var d1 := (_keys[k + 1][i] - _keys[k][i]) / h1
					if d0 * d1 <= 0.: continue
					var w0 := 2. * h1 + h0
					var w1 := h1 + 2. * h0
					row[i] = (w0 + w1) / (w0 / d0 + w1 / d1)
			_slopes.append(row)

	func _span(t: float) -> int:
		var k := 0
		while k < _times.size() - 2 and t >= _times[k + 1]: k += 1
		return k

	func _value(i: int, k: int, u: float, h: float) -> float:
		return Pose.hermite(_keys[k][i], _keys[k + 1][i], _slopes[k][i] * h, _slopes[k + 1][i] * h, u)

	func travel(t: float) -> float:
		var at := clampf(t, 0., length)
		var k := _span(at)
		var h := _times[k + 1] - _times[k]
		return _value(0, k, (at - _times[k]) / h, h)

	func cutting(t: float) -> bool:
		for span: Array in cuts:
			if t >= span[0] and t <= span[1]: return true
		return false

	func write(p: PackedFloat32Array, time: float) -> float:
		var t := clampf(time, 0., length)
		var k := _span(t)
		var h := _times[k + 1] - _times[k]
		var u := (t - _times[k]) / h
		var v := PackedFloat32Array()
		v.resize(WIDTH)
		for i in WIDTH: v[i] = _value(i, k, u, h)
		Pose.put(p, Pose.HIP, _three(v, "hip"))
		Pose.put(p, Pose.HIP_R, _angles(v, "hr"))
		Pose.put(p, Pose.CHEST, _angles(v, "ch"))
		Pose.put(p, Pose.HEAD, _angles(v, "hd"))
		for side in 2:
			var i := _at["l" if side == 0 else "r"]
			var moved := Vector2(_keys[k + 1][i] - _keys[k][i], _keys[k + 1][i + 1] - _keys[k][i + 1]).length()
			var air := 0. if glide and k > 0 and k < _times.size() - 2 else smoothstep(.03, .12, moved) * pow(sin(PI * u), 2.)
			var lift := air * minf(.05 + .11 * moved, .15) + v[_at["up"] + side]
			Pose.put_foot(p, side, Vector3(v[i], Pose.ANKLE + lift, v[i + 1] - v[0]), deg_to_rad(v[i + 2]), deg_to_rad(v[i + 3]), .6 * air, deg_to_rad(v[i + 3] * .55))
		_hand(p, 1, v, "h", 1.)
		_hand(p, 0, v, "lh", .35)
		Pose.put(p, Pose.BLADE, _aim(v[_at["b"]], v[_at["b"] + 1]))
		p[Pose.GRIP] = 1.
		return deg_to_rad(v[1])

	func _hand(p: PackedFloat32Array, side: int, v: PackedFloat32Array, key: String, curl: float) -> void:
		var i := _at[key]
		var at := Pose.ARM[side]
		var aim := _aim(v[i], v[i + 1])
		var chest := Pose.turn_of(_angles(v, "ch"))
		Pose.put(p, at, aim * v[i + 2] * Pose.ARM_REACH)
		Pose.put(p, at + 3, chest * Pose.elbow_for(side, chest.inverse() * aim))
		p[at + 6] = -.12 if side == 0 else 0.
		p[at + 7] = 0.
		p[at + 8] = curl

	func _three(v: PackedFloat32Array, key: String) -> Vector3:
		var i := _at[key]
		return Vector3(v[i], v[i + 1], v[i + 2])

	func _angles(v: PackedFloat32Array, key: String) -> Vector3:
		return _three(v, key) * (PI / 180.)

	static func _aim(azimuth: float, height: float) -> Vector3:
		var a := deg_to_rad(azimuth)
		var e := deg_to_rad(height)
		return Vector3(sin(a) * cos(e), sin(e), cos(a) * cos(e))
