class_name TownSky
extends RefCounted
## What the town floats in: trees on the hills beyond its edge, two ranges of soft blue
## mountains with a white castle on each side, seven floating islands, painted clouds, a
## rainbow, a few birds. Two meshes (what is solid, what is seen through) and the sun; the
## shaders move it all (town_sky, town_veil), a timer tells them when it is night.

## The floating islands: [angle in degrees (0 east, 90 south), distance, height of its grass,
## radius, depth of its rock, what stands on it, length of its waterfall].
const ISLANDS := [
	[-112.0, 172.0, 40.0, 13.0, 21.0, "castle", 34.0],
	[-58.0, 190.0, 31.0, 10.0, 16.0, "tree", 26.0],
	[-18.0, 176.0, 54.0, 9.0, 15.0, "crystal", 30.0],
	[28.0, 184.0, 27.0, 11.0, 17.0, "tower", 22.0],
	[118.0, 178.0, 36.0, 10.0, 17.0, "tree", 28.0],
	[163.0, 186.0, 29.0, 12.0, 19.0, "tower", 24.0],
	[206.0, 170.0, 60.0, 8.0, 14.0, "crystal", 32.0],
]
## The town's sky, light and air (Zone._build_town): rich azure overhead, pale turquoise low
## down; the cream at the horizon is painted before it (the veil's haze).
const LOOK := {"theme": &"village", "palette": [Color("1f7ff0"), Color("8fdcf5"), Color("b8f1f3")], "sun_size": 1.1, "sun_color": Color("fff0d5"),
	"cloud_range": Vector2(100.0, 150.0), "cloud_height": Vector2(12.0, 24.0)}
const ROCK := Color("eec8ae")
const ROCK_DEEP := Color("9474d0")


## The town's WorldEnvironment and sun.
static func air(parent: Node3D) -> WorldEnvironment:
	var env := Scenery.environment(parent, Color("8fd8f5"), Color("def5f0"), Color("c2d2df"), Color("fff0d5"), LOOK)
	# The land beyond has its own blue air: the sky itself stays clear.
	env.environment.fog_sky_affect = 0.0
	return env


static func build(parent: Node3D, look: Dictionary) -> void:
	var holder := Node3D.new()
	# (DayNight finds the sun and hangs the night's stars in here.)
	holder.name = "SkyDressing"
	holder.set_meta("visual_only", true)
	parent.add_child(holder)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4107
	var k := TownKit.new()
	_mountains(k)
	_hill_trees(k, rng)
	for side: Array in [[-131.0, 268.0, 1.15], [21.0, 276.0, 0.95]]:
		_castle(k, side)
	for i in ISLANDS.size():
		_island(k, ISLANDS[i], i, rng)
	if GameSettings.quality > 0:
		_birds(k)
	var solid := MeshInstance3D.new()
	solid.name = "FarLand"
	solid.mesh = k.mesh()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/town_sky.gdshader")
	solid.material_override = mat
	_far(solid)
	holder.add_child(solid)
	var veil := _veil(rng)
	holder.add_child(veil)
	_sun(holder, look)
	# The one thing the shaders have to be told, now and then: the hour's air (DayNight grades
	# the fog) and whether it is night.
	var clock := Timer.new()
	clock.name = "Clock"
	clock.wait_time = 0.5
	clock.autostart = true
	var env := parent.get_children().filter(func(n: Node) -> bool: return n is WorldEnvironment)
	var tell := func() -> void:
		(veil.material_override as ShaderMaterial).set_shader_parameter("night", DayNight.night_light(DayNight.hour()))
		if not env.is_empty():
			var fog: Color = (env[0] as WorldEnvironment).environment.fog_light_color
			mat.set_shader_parameter("air", Color(fog.r * 0.82, fog.g * 0.98, minf(fog.b * 1.10, 1.0)))
	clock.timeout.connect(tell)
	tell.call()
	holder.add_child(clock)


## Drawn from everywhere, casting nothing.
static func _far(mi: MeshInstance3D) -> void:
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.custom_aabb = AABB(Vector3(-480, -60, -480), Vector3(960, 300, 960))


## The sun's disc and its halo (DayNight moves them with the hour).
static func _sun(holder: Node3D, look: Dictionary) -> void:
	var size := float(look.get("sun_size", 1.0))
	var warm: Color = look.get("sun_color", Color("fff1c8"))
	var at := Basis.from_euler(Vector3(deg_to_rad(-42.0), deg_to_rad(-32.0), 0)).z * (TownPlan.RADIUS + 50.0)
	var places: Array[Transform3D] = [Transform3D(Basis.from_scale(Vector3.ONE * 9.0 * size), at), Transform3D(Basis.from_scale(Vector3.ONE * 36.0 * size), at)]
	var tints: Array[Color] = [Color(warm.lightened(0.3), 1.0), Color(warm, 0.28)]
	Scenery._billboards(holder, "SkyDots", places, tints, true)


# --- The land beyond --------------------------------------------------------------------------

## Two ranges: wooded foothills, and behind them blue peaks with snow on them, folded like
## paper (every face its own light).
static func _mountains(k: TownKit) -> void:
	var noise := FastNoiseLite.new()
	noise.seed = 77
	noise.frequency = 0.9
	noise.fractal_octaves = 3
	var ranges := [
		# [inner radius, how deep, foot, peaks, points round, rows, colours from the foot up]
		[310.0, 70.0, 10.0, 26.0, 76, 3, [Color("8cc79c"), Color("6fae9c"), Color("5f9fae")]],
		[384.0, 110.0, 26.0, 104.0, 128, 5, [Color("68a6c8"), Color("4c7ed0"), Color("5a6cd6"), Color("7c80e4")]],
	]
	for l in ranges.size():
		var spec: Array = ranges[l]
		var n: int = spec[4]
		var rows: int = spec[5]
		var cols: Array = spec[6]
		var grid := PackedVector3Array()
		var snow := PackedFloat32Array()
		for j in rows + 1:
			var t := float(j) / rows
			for i in n:
				var a := TAU * float(i) / n
				var way := Vector2(cos(a), sin(a))
				var big := noise.get_noise_2dv(way * (3.4 + l * 2.2) + Vector2(l * 9.0, 0)) * 0.5 + 0.5
				# Sharp ridges running down from every peak.
				var ridge := 1.0 - absf(noise.get_noise_2dv(way * 9.0 + Vector2(0, l * 7.0))) * 1.9
				var fold := noise.get_noise_2d(i * 0.9 + l * 31.0, 40.0 + j * 0.35)
				var peak := float(spec[2]) + float(spec[3]) * clampf(big * 1.7 - 0.42, 0.04, 1.0) * clampf(ridge, 0.25, 1.0)
				var r := float(spec[0]) + float(spec[1]) * t + fold * float(spec[1]) * 0.34 * (1.0 - t)
				grid.append(Vector3(way.x * r, -8.0 + (peak + 8.0) * pow(t, 1.15) * (1.0 + fold * 0.5 * (1.0 - t)), way.y * r))
				snow.append(fold)
		var top := float(spec[2]) + float(spec[3])
		for j in rows:
			for i in n:
				var q := [j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i]
				for f: Array in ([[0, 1, 2], [0, 2, 3]] if grid[q[0]].distance_to(grid[q[2]]) < grid[q[1]].distance_to(grid[q[3]]) else [[0, 1, 3], [1, 2, 3]]):
					var p: Array[Vector3] = []
					var tint: Array[Color] = []
					for v: int in f:
						var spot := grid[q[v]]
						p.append(spot)
						var at := clampf(spot.y / top, 0.0, 1.0) * (cols.size() - 1)
						var low := mini(int(at), cols.size() - 2)
						tint.append((cols[low] as Color).lerp(cols[low + 1], at - low))
					# Snow lies where a whole face stands high, on the gentler faces further down.
					if l == 1 and minf(p[0].y, minf(p[1].y, p[2].y)) + snow[q[f[0]]] * 26.0 > 50.0:
						tint = [Color("ffffff"), Color("ffffff"), Color("fbfaff")]
					k.tri(p[2], p[1], p[0], tint[2], tint[1], tint[0])


## Round trees in groves on the hills all round, so the meadow does not end in bare green.
static func _hill_trees(k: TownKit, rng: RandomNumberGenerator) -> void:
	var groves: int = [16, 26, 36][clampi(GameSettings.quality, 0, 2)]
	var tints: Array[Color] = [Color("8cc97c"), Color("6cba88"), Color("a9d680"), Color("78bfa8"), Color("ffb8d0"), Color("f7d888")]
	k.kind = TownKit.LEAF
	k.leaf = Vector2(8, 5)
	for g in groves:
		# A little wood: a few crowns pressed together, the tallest in the middle.
		var a := TAU * (g + rng.randf_range(-0.35, 0.35)) / groves
		var r := rng.randf_range(156.0, 228.0)
		var middle := Vector2(cos(a), sin(a)) * r
		var along := Vector2(-sin(a), cos(a))
		var col: Color = tints[g % 4]
		var tall := rng.randf_range(7.5, 11.5) * (0.85 + (r - 150.0) * 0.004)
		for i in rng.randi_range(4, 7):
			var share := 1.0 - 0.11 * i
			var p := middle + along * tall * 0.52 * (float((i + 1) / 2) * (1.0 if i % 2 else -1.0)) + Vector2(cos(a), sin(a)) * rng.randf_range(-3.0, 3.0)
			var size := tall * share * rng.randf_range(0.85, 1.1)
			var tint := col if rng.randf() < 0.82 else tints[4 + (g + i) % 2]
			k.ball(Vector3(p.x, TownHills.height(p) + size * 0.44, p.y), Vector3(size * 0.86, size * 1.1, size * 0.86), tint.lightened(0.14), tint.darkened(0.24), 7, 4, Basis(Vector3.UP, rng.randf() * TAU), 0.12, rng.randf() * 6.0)
	k.leaf = Vector2.ZERO
	k.kind = TownKit.PAINT


## A white castle far off on a spur of the mountains: `spec` [angle, distance, size].
static func _castle(k: TownKit, spec: Array) -> void:
	var a := deg_to_rad(spec[0])
	var r: float = spec[1]
	var s: float = float(spec[2])
	var foot := Vector3(cos(a) * r, 17.0, sin(a) * r)
	var white := Color("f3f0ff")
	var blue := [Color("6f8fd8"), Color("a9c6ff")]
	k.on(foot, -a - PI * 0.5, func() -> void:
		# The crag it stands on.
		k.of(TownKit.PAINT, func() -> void:
			k.lathe(Vector3.ZERO, [[34.0, -22.0], [25.0, -10.0], [19.0, -2.5], [15.0, 0.0], [0.0, 0.6]], Color("7fae9a"), 11, Color("b7d7b4"), true)
			for w: Array in [[Vector3(0, 0, 6), Vector3(19, 5.5, 1.4)], [Vector3(-9.5, 0, 0), Vector3(1.4, 5.5, 12)], [Vector3(9.5, 0, 0), Vector3(1.4, 5.5, 12)], [Vector3(0, 0, -1), Vector3(11, 11, 8)]]:
				k.box(w[0] + Vector3(0, w[1].y * 0.5, 0), w[1], white, Basis.IDENTITY, 0.12))
		# [x, z, radius, height, roof].
		for t: Array in [[0.0, -2.0, 2.7, 25.0, 11.0], [-4.6, 0.5, 1.9, 17.0, 8.0], [4.8, -0.5, 2.0, 19.5, 8.5], [-9.5, 6.0, 1.7, 9.0, 6.0], [9.5, 6.0, 1.7, 9.0, 6.0], [-2.2, 3.4, 1.1, 13.5, 5.5], [2.7, 3.2, 1.0, 11.5, 5.0]]:
			k.tower(Vector3(t[0], 0, t[1]), [[t[2] * 1.12, 0.0], [t[2], t[3] * 0.85], [t[2] * 1.3, t[3] * 0.95], [t[2] * 1.3, t[3]]], white, TownKit.PAINT, 9)
			k.of(TownKit.SHINGLE, func() -> void:
				k.lathe(Vector3(t[0], t[3], t[1]), [[t[2] * 1.6, 0.0], [t[2] * 0.62, float(t[4]) * 0.42], [0.0, t[4]]], blue[0], 9, blue[1]))
			k.of(TownKit.WINDOW, func() -> void:
				k.quad(Vector3(t[0] - 0.4, t[3] * 0.62, t[1] + t[2] * 1.06), Vector3(t[0] + 0.4, t[3] * 0.62, t[1] + t[2] * 1.06), Vector3(t[0] + 0.4, t[3] * 0.62 - 1.8, t[1] + t[2] * 1.06), Vector3(t[0] - 0.4, t[3] * 0.62 - 1.8, t[1] + t[2] * 1.06), TownKit.WARM_LIGHT)), s)


# --- The islands ------------------------------------------------------------------------------

## How far the rim is at angle `a`, for an island of radius 1.
static func _rim(a: float, own: float) -> float:
	return 1.0 + 0.13 * sin(a * 2.0 + own) + 0.08 * sin(a * 3.0 + own * 2.3) + 0.05 * sin(a * 5.0 + own * 1.7)


## Where an island hangs, and the number it bobs by (below 1: see town_sky).
static func _place(spec: Array) -> Vector3:
	var a := deg_to_rad(spec[0])
	return Vector3(cos(a) * float(spec[1]), spec[2], sin(a) * float(spec[1]))


static func _phase(i: int) -> float:
	return 0.04 + 0.13 * i


## One island: a meadow with a grass lip over folded rock that runs to a point.
static func _island(k: TownKit, spec: Array, i: int, rng: RandomNumberGenerator) -> void:
	var from := k.v.size()
	var r: float = spec[3]
	var deep: float = spec[4]
	var own := i * 1.9 + 0.7
	var n := 15
	var grass := [Color("8fd06c"), Color("a9dc72"), Color("7fcf90")][i % 3] as Color
	k.on(_place(spec), 0.0, func() -> void:
		k.kind = TownKit.PAINT
		var ring := func(j: int, share: float, y: float) -> Vector3:
			var a := TAU * float(j % n) / n
			var out := r * _rim(a, own) * share
			return Vector3(cos(a) * out, y, sin(a) * out)
		var hill := func(share: float) -> float: return r * 0.13 * (1.0 - share * share)
		for j in n:
			# The meadow, in three rings, and the lip of turf hanging over.
			var tops := [0.0, 0.45, 0.8, 1.0]
			for q in 3:
				var a: Vector3 = ring.call(j, tops[q], hill.call(tops[q]))
				var b: Vector3 = ring.call(j + 1, tops[q], hill.call(tops[q]))
				var c: Vector3 = ring.call(j + 1, tops[q + 1], hill.call(tops[q + 1]))
				var d: Vector3 = ring.call(j, tops[q + 1], hill.call(tops[q + 1]))
				if q == 0:
					k.tri(a, c, d, grass.lightened(0.12), grass.lightened(0.05), grass.lightened(0.05))
				else:
					k.quad(a, b, c, d, grass.lightened(0.05) if q == 1 else grass, grass if q == 1 else grass.lightened(0.10))
			var lip := 0.09 + 0.05 * sin(j * 2.4 + own)
			k.quad(ring.call(j, 1.0, 0.0), ring.call(j + 1, 1.0, 0.0), ring.call(j + 1, 1.02, -r * (0.09 + 0.05 * sin((j + 1) % n * 2.4 + own))), ring.call(j, 1.02, -r * lip), grass, grass.darkened(0.28))
			# The rock, row under row.
			var rows := [[0.94, -0.03], [0.90, -0.16], [0.70, -0.40], [0.44, -0.66], [0.17, -0.88], [0.0, -1.0]]
			for q in rows.size() - 1:
				var turn := func(j2: int, row: int) -> Vector3:
					var lump := 1.0 + 0.17 * sin(float(j2 % n) * 2.1 + row * 1.7 + own) * (1.0 if row > 0 else 0.0)
					return ring.call(j2, float(rows[row][0]) * lump, deep * float(rows[row][1]) * (1.0 + 0.10 * sin(float(j2 % n) * 1.3 + row)))
				var ca := ROCK.lerp(ROCK_DEEP, float(q) / 5.0)
				var cb := ROCK.lerp(ROCK_DEEP, float(q + 1) / 5.0)
				if (j + q) % 3 == 0:
					ca = ca.lightened(0.10)
				if q < rows.size() - 2:
					k.quad(turn.call(j, q), turn.call(j + 1, q), turn.call(j + 1, q + 1), turn.call(j, q + 1), ca, cb)
				else:
					k.tri(turn.call(j, q), turn.call(j + 1, q), turn.call(j, q + 1), ca, ca, cb)
		# Crystals grown out of the rock, where the light underneath comes from.
		for w in 3:
			var a := own * 2.0 + w * 2.2
			var way := Vector3(cos(a), 0, sin(a))
			k.crystal(way * r * 0.52 + Vector3(0, -deep * 0.40, 0), r * 0.055, r * (0.30 + 0.06 * w), [Color("8ff0ff"), Color("d2a6ff"), Color("ffb4dc")][(i + w) % 3], Basis(way.cross(Vector3.UP).normalized(), -2.2), 5)
		var up := r * 0.10
		match String(spec[5]):
			"tree":
				k.tree(Vector3(0, up, 0), r * 1.35, Color("e87fae") if i % 2 else Color("e0a23c"), Color("ffc3dc") if i % 2 else Color("ffe48a"), own, 5)
				k.mushroom(Vector3(r * 0.5, up * 0.4, r * 0.35), r * 0.12, r * 0.22, Color("ff7f8e"))
			"tower":
				k.tower(Vector3(0, up * 0.6, 0), [[r * 0.25, 0.0], [r * 0.20, r * 0.8], [r * 0.27, r * 0.9], [r * 0.27, r * 1.0]], TownKit.IVORY, TownKit.PAINT, 10)
				k.hat(Vector3(0, up * 0.6 + r, 0), r * 0.36, r * 0.85, TownKit.ROOFS["plum" if i % 2 else "rose"], r * 0.08, own, 10)
				for w in 4:
					var turn := Basis(Vector3.UP, w * PI * 0.5 + 0.5)
					k.of(TownKit.WINDOW, func() -> void: k.panel(turn * Vector3(0, r * 0.55, r * 0.235), turn, r * 0.09, r * 0.17, TownKit.WARM_LIGHT))
				k.foliage(Vector3(-r * 0.5, up + r * 0.18, r * 0.2), Vector3(r * 0.5, r * 0.46, r * 0.5), Color("9adf83"), Color("4fa267"), 1.2, 0.4, 8, 5)
				k.foliage(Vector3(r * 0.48, up + r * 0.14, -r * 0.25), Vector3(r * 0.42, r * 0.38, r * 0.42), Color("ffc0d6"), Color("e0799f"), 1.2, 1.4, 8, 5)
			"crystal":
				k.crystal(Vector3(0, up * 0.6, 0), r * 0.17, r * 1.05, Color("7be6f2") if i % 2 else Color("c79bff"))
				for w in 4:
					var a := own + w * 1.7
					k.crystal(Vector3(cos(a) * r * 0.34, up * 0.5, sin(a) * r * 0.34), r * 0.09, r * (0.35 + 0.1 * w), Color("9fe9ff") if w % 2 else Color("d9b6ff"), Basis(Vector3(sin(a), 0, -cos(a)), 0.3))
				k.foliage(Vector3(r * 0.55, up + r * 0.1, 0), Vector3(r * 0.4, r * 0.34, r * 0.4), Color("a5e6b0"), Color("4a9f86"), 1.2, 0.4, 8, 5)
			_:
				_keep(k, r, up)
		)
	var phase := _phase(i)
	for j in range(from, k.v.size()):
		k.c[j].a = phase


## The biggest island's little palace.
static func _keep(k: TownKit, r: float, up: float) -> void:
	k.kind = TownKit.PAINT
	k.box(Vector3(0, up + r * 0.16, 0), Vector3(r * 0.78, r * 0.44, r * 0.5), TownKit.IVORY)
	k.gable(Vector3(0, up + r * 0.38, 0), r * 0.5, r * 0.8, r * 0.36, TownKit.ROOFS["azure"])
	for t: Array in [[-0.44, 0.0, 0.13, 0.92], [0.44, 0.0, 0.13, 0.78], [0.0, -0.26, 0.17, 1.25]]:
		k.tower(Vector3(r * t[0], 0, r * t[1]), [[r * t[2] * 1.1, 0.0], [r * t[2], r * t[3] * 0.86], [r * t[2] * 1.25, r * t[3] * 0.94], [r * t[2] * 1.25, r * t[3]]], TownKit.IVORY, TownKit.PAINT, 9)
		k.hat(Vector3(r * t[0], r * t[3], r * t[1]), r * t[2] * 1.55, r * t[2] * 3.6, TownKit.ROOFS["azure"], 0.0, 0.0, 9)
	for s: float in [-1.0, 1.0]:
		k.foliage(Vector3(s * r * 0.62, up * 0.6 + r * 0.14, r * 0.36), Vector3.ONE * r * 0.40, Color("ffc0d6"), Color("e0799f"), 1.2, s, 8, 5)
	k.kind = TownKit.PAINT


## Three small flocks: each bird two bent wings on a body.
static func _birds(k: TownKit) -> void:
	k.kind = 10.0
	for flock in 3:
		for b in [5, 4, 3][flock]:
			var rank := float((b + 1) / 2)
			var at := Vector3(rank * 2.6 * (1.0 if b % 2 else -1.0), rank * 0.25, -rank * 2.3)
			var own := fmod(0.1 + b * 0.17 + flock * 0.29, 0.9)
			var white := Color(1.0, 0.99, 0.96, own)
			var grey := Color(0.72, 0.76, 0.90, own)
			for s: float in [-1.0, 1.0]:
				for part: Array in [[Vector3(0, 0, 0.55), Vector3(s * 0.8, 0, 0.22), Vector3(0, 0, -0.35), 0.0, 0.8, 0.0], [Vector3(s * 0.8, 0, 0.22), Vector3(s * 1.7, 0, -0.35), Vector3(s * 0.55, 0, -0.22), 0.8, 1.25, 0.5]]:
					var base := k.v.size()
					for c in 3:
						k._p(at + (part[c] as Vector3), Vector3.UP, white if c < 2 else grey, Vector2(s * float(part[3 + c]), flock))
					k.ix.append_array(PackedInt32Array([base, base + 1, base + 2]))
	k.kind = TownKit.PAINT


# --- What is seen through ---------------------------------------------------------------------

static func _veil(rng: RandomNumberGenerator) -> MeshInstance3D:
	var v := PackedVector3Array()
	var c := PackedColorArray()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ix := PackedInt32Array()
	var quad := func(p: Array, tints: Array, at: Array, kind: float, own: float) -> void:
		var base := v.size()
		for i in 4:
			v.append(p[i])
			c.append(tints[i])
			uv.append(at[i])
			uv2.append(Vector2(kind, own))
		ix.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))
	# The warm haze low over the horizon, behind the mountains.
	var ring := 24
	for i in ring:
		for band: Array in [[-24.0, 22.0, 1.0, 1.0], [22.0, 56.0, 1.0, 0.34], [56.0, 104.0, 0.34, 0.0]]:
			var p := []
			for q: Array in [[i, 0], [i + 1, 0], [i + 1, 1], [i, 1]]:
				var a := TAU * float(q[0]) / ring
				p.append(Vector3(cos(a) * 530.0, band[q[1]], sin(a) * 530.0))
			var low := Color(1.0, 0.955, 0.84, float(band[2]) * 0.80)
			var top := Color(1.0, 0.975, 0.90, float(band[3]) * 0.80)
			quad.call(p, [low, low, top, top], [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO], 4.0, 1.0)
	# The rainbow, from the lake over to the glowing wood.
	var middle := Vector3(-214.0, -22.0, -40.0)
	var across := Vector3(0.18, 0, -0.98).normalized()
	var steps := 28
	for i in steps:
		var ends := []
		for j in 2:
			var a := PI * float(i + j) / steps
			var way := across * cos(a) + Vector3.UP * sin(a)
			var fade := smoothstep(0.05, 0.40, sin(a)) * 0.42
			ends.append([middle + way * 104.0, middle + way * 118.0, Color(1, 1, 1, fade)])
		quad.call([ends[0][0], ends[0][1], ends[1][1], ends[1][0]], [ends[0][2], ends[0][2], ends[1][2], ends[1][2]],
			[Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(1, 1)], 3.0, 1.0)
	# The clouds: a far bank low over the mountains, then a few great ones higher up.
	var many: int = [8, 13, 18][clampi(GameSettings.quality, 0, 2)]
	for i in many:
		var high := i % 3 == 2
		var a := TAU * (i + rng.randf_range(-0.3, 0.3)) / many
		var r := rng.randf_range(205.0, 235.0) if high else rng.randf_range(300.0, 345.0)
		var wide := rng.randf_range(62.0, 92.0) if high else rng.randf_range(100.0, 170.0)
		var y := rng.randf_range(112.0, 168.0) if high else rng.randf_range(24.0, 58.0)
		var way := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-way.z, 0, way.x) * wide * 0.5 * (1.0 if rng.randf() < 0.5 else -1.0)
		var tall := Vector3(0, wide * 0.25, 0)
		var at := way * r + Vector3(0, y, 0)
		var cell := Vector2(rng.randi() % 2, rng.randi() % 2) * 0.5
		var tint := Color(1, 1, 1, 0.94) if high else Color(0.95, 0.96, 1.0, 0.86)
		quad.call([at - side + tall, at + side + tall, at + side - tall, at - side - tall], [tint, tint, tint, tint],
			[cell + Vector2(0.004, 0.004), cell + Vector2(0.496, 0.004), cell + Vector2(0.496, 0.496), cell + Vector2(0.004, 0.496)], 0.0, 1.0)
	# The waterfalls, each off its island's side toward the town, and the mist they fall into.
	for i in ISLANDS.size():
		var spec: Array = ISLANDS[i]
		var place := _place(spec)
		var toward := Vector2(-place.x, -place.z).normalized().rotated(0.55 if i % 2 else -0.5)
		var a := toward.angle()
		var r := float(spec[3]) * _rim(a, i * 1.9 + 0.7)
		var out := Vector3(toward.x, 0, toward.y)
		var side := Vector3(-out.z, 0, out.x) * (0.9 + 0.05 * float(spec[3]))
		var long: float = spec[6]
		var phase := _phase(i)
		var rows := 7
		var prev := []
		for j in rows + 1:
			var t := float(j) / rows
			var down := long * t * t * 0.72 + long * 0.28 * t
			var p := place + out * (r * 0.90 + 1.6 * minf(1.0, t * 3.0)) + Vector3(0, 0.35 - down, 0)
			var here := [p - side * (1.0 + t * 0.6), p + side * (1.0 + t * 0.6), Color(0.80, 0.94, 1.0, 0.92 * (1.0 - smoothstep(0.55, 1.0, t))), down]
			if j > 0:
				quad.call([prev[0], prev[1], here[1], here[0]], [prev[2], prev[2], here[2], here[2]],
					[Vector2(0, prev[3]), Vector2(1, prev[3]), Vector2(1, here[3]), Vector2(0, here[3])], 1.0, phase)
			prev = here
		for m in 3:
			var wide := float(spec[3]) * (0.55 + 0.25 * m)
			var at := place + out * (r + 1.2 + m * 0.4) + Vector3(0, -long * (0.72 + 0.13 * m), 0) + side * (m - 1) * 0.9
			var x := side.normalized() * wide
			var y := Vector3(0, wide * 0.62, 0)
			var tint := Color(0.93, 0.97, 1.0, 0.34)
			quad.call([at - x + y, at + x + y, at + x - y, at - x - y], [tint, tint, tint, tint], [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)], 2.0, phase)
	# Mist lying in the valleys before the mountains.
	for i in 16:
		var a := TAU * (i + 0.4 * sin(i * 2.7)) / 16.0
		var way := Vector3(cos(a), 0, sin(a))
		var at := way * 288.0 + Vector3(0, 13.0 + 4.0 * sin(i * 1.9), 0)
		var x := Vector3(-way.z, 0, way.x) * 74.0
		var y := Vector3(0, 13.0, 0)
		var tint := Color(0.95, 0.97, 1.0, 0.55)
		quad.call([at - x + y, at + x + y, at + x - y, at - x - y], [tint, tint, tint, tint], [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)], 2.0, 1.0)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = v
	arrays[Mesh.ARRAY_COLOR] = c
	arrays[Mesh.ARRAY_TEX_UV] = uv
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	arrays[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mi := MeshInstance3D.new()
	mi.name = "Veil"
	mi.mesh = mesh
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/town_veil.gdshader")
	mat.set_shader_parameter("clouds", load("res://assets/textures/town/clouds.png"))
	# Behind everything else that is seen through.
	mat.render_priority = -10
	mi.material_override = mat
	_far(mi)
	return mi
