extends RefCounted
## The summoner's regalia: the beast-spirit shaman. Horns or antlers over a fur band, a fur
## mantle with a pelt behind, hide skirts hung with charms, and spirit tails that light one
## by one as he climbs: a feathered headband at first, bone horns, the stag's antlers in
## leaf, crystal and gold, the fox mask and its flames, heaven's golden stag, and for the
## Chatur the Naga King of the ocean with his hood of nagas.

const Weaver := preload("res://characters/regalia/weaver.gd")
const OWN := {"tint": Color("1f7f7a"), "deep": Color("123a40"), "pale": Color("f1e6cf"), "heaven": Color("fff8ea"), "plain": 0.3, "star_mix": 0.45,
	"chatur": Color("0f9c8c"), "abyss": Color("08383f"), "royal": Color("ffc94a"), "star": Color("9dfff0")}
const IDENTITY := Basis.IDENTITY


static func dress(p: Dictionary, rank: int) -> Dictionary:
	var q := Weaver.dress(p, rank, OWN)
	var g: int = q.g
	# Fur, bone and the spirit's fire.
	q.fur = [[Color("4a3020"), Color("8a6240")], [Color("3a2a22"), Color("a08058")], [Color("4a4a52"), Color("c8c0b0")], [Color("c8d8d8"), Color("ffffff")],
		[Color("2c4a40"), Color("e8dcb8")], [Color("3a5478"), Color("e4f4ff")], [Color("8a6a48"), Color("fff4dc")], [Color("241c34"), Color("9a7ac8")],
		[Color("1c5460"), Color("dffcff")], [Color("6aa8c8"), Color("ffffff")], [Color("e8d4a0"), Color("ffffff")], [Color("0a5a58"), Color("7ff0dc")]][g]
	q.bone = [Color("d8c8a0"), Color("eadcb8"), Color("f0e6cc"), Color("ffffff"), Color("e8d8b0"), q.gem, Color("f4cf78"), Color("3a2a50"), Color("dff6f8"), Color("f2f8ff"), Color("ffe08a"), q.metal][g]
	q.fire = [Color("ffb45a"), Color("ff9a4a"), Color("7ad8ff"), Color("8affea"), Color("8affc8"), Color("7ae4ff"), Color("9ae8ff"), Color("d08aff"), Color("5af0ff"), Color("8ad8ff"), Color("7affd8"), Color("6affe8")][g]
	return q


static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void:
	var q := dress(p, rank)
	match part:
		"chest": _chest(b, q)
		"belt": _belt(b, q)
		"pauldron": _pauldron(b, q, side)
		"helm": _helm(b, q)
		"boots": _boots(b, q)
		"ring": _ring(b, q)
		"amulet": _amulet(b, q)


## A lick of spirit fire standing on [param at].
static func _fire(b: Dictionary, at: Vector3, basis: Basis, h: float, q: Dictionary, sway := 0.0) -> void:
	Weaver.flame(b, at, basis, h, h * 0.48, [(q.fire as Color).darkened(0.12), q.fire, (q.fire as Color).lightened(0.5)], sway, true, (q.fire as Color).lightened(0.72))


static func _feather(b: Dictionary, at: Vector3, basis: Basis, h: float, w: float, root: Color, tip: Color, rim: Variant = null) -> void:
	Tailor.panel(b, at, basis * Basis(Vector3.BACK, PI), h, w, [root, root, tip], rim, "leaf", -h * 0.12, 0.14, 0.004, 0.0, 0.003, false, 5)


## A bead charm: a claw or a bell on a short cord.
static func _charm(b: Dictionary, at: Vector3, basis: Basis, h: float, q: Dictionary, bell := false) -> void:
	Tailor.panel(b, at, basis, h * 0.5, 0.007, [q.dark, q.dark], null, "", 0.004, 0.0, 0.0, 0.0, 0.0, false, 1)
	Weaver.orb(b, at + basis * Vector3(0, -h * 0.45, 0.004), h * 0.11, q.gem, true, 6)
	if bell:
		Tailor.turn(b, at + basis * Vector3(0, -h * 0.75, 0.006), basis, [Vector2(h * 0.05, h * 0.2), Vector2(h * 0.17, h * 0.1), Vector2(h * 0.19, -h * 0.08), Vector2(h * 0.25, -h * 0.17)], [q.edge, q.metal], 8)
	else:
		Tailor.horn(b, [at + basis * Vector3(0, -h * 0.55, 0.004), at + basis * Vector3(h * 0.04, -h * 0.78, 0.008), at + basis * Vector3(h * 0.13, -h, 0.004)], [h * 0.1, h * 0.085, 0.001], [q.bone, (q.bone as Color).lightened(0.2)], false, 6)


# --- The headdress -------------------------------------------------------------------

## One antler: a beam curving up and out with its tines; [param n] tines.
static func _antler(b: Dictionary, root: Vector3, s: float, size: float, n: int, ramp: Array, thick := 0.02, glow := false) -> void:
	var beam := Tailor.curve([Vector3(0, 0, 0), Vector3(s * 0.32, 0.2, -0.08), Vector3(s * 0.56, 0.56, -0.12), Vector3(s * 0.52, 0.94, -0.04), Vector3(s * 0.38, 1.16, 0.05)], 3)
	var path := []
	var radii := []
	for i in beam.size():
		path.append(root + (beam[i] as Vector3) * size)
		radii.append(lerpf(thick, thick * 0.04, pow(float(i) / (beam.size() - 1), 1.9)))
	Tailor.horn(b, path, radii, ramp, glow, 7)
	for k in n:
		var i := 3 + k * (beam.size() - 5) / maxi(n - 1, 1)
		var at: Vector3 = path[i]
		var out := Vector3(s * (0.34 - 0.13 * k), 0.3 + 0.02 * k, 0.2 - 0.07 * k) * size * (1.0 - 0.13 * k)
		var up := at + Vector3(out.x * 0.75, out.y * 0.42, out.z)
		Tailor.horn(b, Tailor.curve([at, up, at + out + Vector3(0, size * 0.09, 0)], 2), [radii[i] * 0.85, radii[i] * 0.8, radii[i] * 0.66, radii[i] * 0.42, 0.0008], ramp, glow, 5)


## A curved ox or ram horn.
static func _horn(b: Dictionary, root: Vector3, s: float, points: Array, size: float, thick: float, ramp: Array, rings: Variant = null) -> void:
	var line := []
	for v: Vector3 in points:
		line.append(root + Vector3(v.x * s, v.y, v.z) * size)
	var path := Tailor.curve(line, 4)
	var radii := []
	for i in path.size():
		radii.append(lerpf(thick, thick * 0.06, pow(float(i) / (path.size() - 1), 1.15)))
	Tailor.horn(b, path, radii, ramp, false, 9)
	if rings is Color:
		for k in 2:
			var i := 1 + k * 3
			var along: Vector3 = (path[i + 1] - path[i - 1]).normalized()
			var x: Vector3 = along.cross(Vector3.BACK).normalized()
			Weaver.hoop(b, path[i], Basis(x, along, x.cross(along)), Vector2(radii[i], radii[i]) * 1.08, Vector2(0.004, 0.007), rings, 0.0, 360.0, false, 10)


## The fox spirit's mask, worn up on the brow.
static func _mask(b: Dictionary, at: Vector3, basis: Basis, s: float, q: Dictionary) -> void:
	var face: Color = Color("fbf6ec") if q.g != 7 else Color("2c2140")
	var mark: Color = q.metal
	var v := func(x: float, y: float, z: float) -> Vector3: return at + basis * Vector3(x, y, z) * s
	Tailor.sheet(b, [[v.call(-0.5, 0.42, -0.18), v.call(-0.2, 0.5, 0.06), v.call(0, 0.42, 0.16), v.call(0.2, 0.5, 0.06), v.call(0.5, 0.42, -0.18)],
		[v.call(-0.56, 0.05, -0.2), v.call(-0.28, 0.1, 0.12), v.call(0, 0.14, 0.26), v.call(0.28, 0.1, 0.12), v.call(0.56, 0.05, -0.2)],
		[v.call(-0.32, -0.22, -0.06), v.call(-0.18, -0.2, 0.16), v.call(0, -0.12, 0.42), v.call(0.18, -0.2, 0.16), v.call(0.32, -0.22, -0.06)],
		[v.call(-0.06, -0.42, 0.24), v.call(-0.05, -0.42, 0.34), v.call(0, -0.38, 0.5), v.call(0.05, -0.42, 0.34), v.call(0.06, -0.42, 0.24)]],
		[[face, face, face, face, face], [face, face, face, face, face], [face, face, face, face, face], [face, face, face, face, face]], at - basis.z)
	Weaver.orb(b, v.call(0, -0.36, 0.5), s * 0.075, q.dark, false, 6)
	for e: float in [-1.0, 1.0]:
		# Ears, slanting eyes and painted cheeks.
		Tailor.panel(b, v.call(e * 0.36, 0.36, -0.08), basis * Basis(Vector3.BACK, PI - e * 0.3), s * 0.62, s * 0.4, [face, face, q.fur[1]], mark, "point", 0.0, 0.3, 0.0, 0.0, s * 0.045, false, 4)
		Tailor.panel(b, v.call(e * 0.36, 0.4, -0.015), basis * Basis(Vector3.BACK, PI - e * 0.3), s * 0.4, s * 0.2, [mark, q.fire], null, "point", 0.0, 0.2, 0.0, 0.0, 0.0, false, 3)
		Tailor.panel(b, v.call(e * 0.13, 0.05, 0.255), basis * Basis(Vector3.UP, e * 0.62) * Basis(Vector3.BACK, e * 2.0), s * 0.42, s * 0.22, [q.fire, (q.fire as Color).lightened(0.4)], null, "leaf", 0.0, 0.1, 0.0, 0.0, 0.0, true, 4)
	Tailor.panel(b, v.call(0, 0.44, 0.2), basis, s * 0.26, s * 0.15, [mark, q.fire], null, "flame", s * 0.05, 0.2, 0.0, 0.0, 0.0, false, 3)


static func _helm(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var tilt := Basis(Vector3.RIGHT, deg_to_rad(-9.0))
	var c := Vector3(0, 0.208, 0.0)
	var r := Vector2(0.194, 0.19)
	if g == 11:
		_naga_crown(b, q, c, tilt, r)
		return
	# The band: hide and stitches, then a roll of fur with a metal plate.
	Weaver.hoop(b, c, tilt, r, Vector2(0.008, 0.021), q.deep if g < 3 else q.main, 0.0, 360.0, false, 26)
	if g < 3:
		for y: float in [-0.017, 0.017]:
			Weaver.hoop(b, c + Vector3(0, y, 0), tilt, r * 1.02, Vector2(0.004, 0.004), q.pale if g == 0 else q.metal, 0.0, 360.0, false, 24)
	else:
		Weaver.fur(b, c + Vector3(0, 0.022, 0), tilt, r * 1.01, 38.0, 322.0, 17, 0.05, q.fur, -20.0, 1)
		Weaver.hoop(b, c + Vector3(0, 0.022, 0), tilt, r * 1.03, Vector2(0.007, 0.008), q.metal, 0.0, 360.0, false, 26)
	var brow := c + tilt * Vector3(0, 0.006, r.y + 0.008)
	if g < 2 or g == 3 or g == 4:
		Weaver.star(b, brow, tilt, 0.036 + 0.003 * g, 4, q.metal, false, 0.5, 0.2, 1.0, 1.3)
		Tailor.jewel(b, brow + tilt * Vector3(0, 0, 0.004), tilt, Vector3(0.024, 0.034, 0.012), q.gem, null, "drop")
	# Feathers over the left ear.
	var plume := [3, 3, 3, 0, 3, 0, 4, 0, 0, 0, 0][g] as int
	for k in plume:
		var root := c + Vector3(0.196, 0.01, -0.03 - 0.018 * k)
		_feather(b, root, Basis(Vector3.UP, 1.2) * Basis(Vector3.RIGHT, 0.0) * Basis(Vector3.BACK, 0.35 + 0.42 * k), 0.17 - 0.018 * k, 0.05, [q.main, q.pale, q.metal, q.main][k], [q.pale, q.main, q.pale, q.edge][k])
	match g:
		0:
			# Two bone nubs: the first pact.
			for s: float in [-1.0, 1.0]:
				_horn(b, c + Vector3(s * 0.12, 0.03, 0.11), s, [Vector3.ZERO, Vector3(0.12, 0.45, 0.05), Vector3(0.1, 0.9, 0.16)], 0.08, 0.021, [q.bone.darkened(0.25), q.bone])
		1:
			for s: float in [-1.0, 1.0]:
				_horn(b, c + Vector3(s * 0.165, 0.02, 0.04), s, [Vector3.ZERO, Vector3(0.45, 0.25, 0.0), Vector3(0.75, 0.8, 0.08), Vector3(0.62, 1.35, 0.25)], 0.115, 0.032, [q.bone.darkened(0.35), q.bone, q.bone.lightened(0.2)], q.metal)
		2:
			_mask(b, c + Vector3(0, 0.088, 0.172), Basis(Vector3.RIGHT, -0.24), 0.125, q)
			for s: float in [-1.0, 1.0]:
				_horn(b, c + Vector3(s * 0.17, 0.03, 0.0), s, [Vector3.ZERO, Vector3(0.5, 0.2, -0.05), Vector3(0.85, 0.75, 0.0), Vector3(0.72, 1.45, 0.2)], 0.13, 0.036, [q.bone.darkened(0.4), q.bone, q.bone.lightened(0.2)], q.metal)
		3, 4, 5, 6, 7:
			var size := [0.0, 0.0, 0.0, 0.2, 0.225, 0.24, 0.262, 0.28][g] as float
			var ramp := [q.bone.darkened(0.3), q.bone, q.edge] if g != 5 else [q.metal, q.gem, (q.gem as Color).lightened(0.6)]
			if g == 7:
				ramp = [q.bone, q.bone.lightened(0.12), q.fire]
			for s: float in [-1.0, 1.0]:
				_antler(b, c + Vector3(s * 0.135, 0.045, 0.045), s, size, 3 if g < 6 else 4, ramp, 0.025 + 0.0012 * g)
				if g == 4:
					# In leaf.
					for k in 4:
						var at := c + Vector3(s * (0.19 + 0.028 * k), 0.09 + 0.045 * k, 0.03 - 0.012 * k)
						Tailor.panel(b, at, Basis(Vector3.BACK, s * (1.1 + 0.35 * k)), 0.062, 0.032, [Color("3f9a5a"), Color("a8e07a")], null, "leaf", 0.01, 0.2, 0.002, 0.0, 0.0, false, 3)
				if g == 6:
					# Gold bells and a sun disc between the beams.
					_charm(b, c + Vector3(s * 0.255, 0.1, 0.04), IDENTITY, 0.095, q, true)
				if g == 7:
					for k in 3:
						_fire(b, c + Vector3(s * (0.235 + 0.028 * k), 0.13 + 0.072 * k, 0.01), Basis(Vector3.BACK, -s * 0.25), 0.085 - 0.01 * k, q, s * 0.02)
			if g == 5:
				for k in 3:
					Weaver.crystal(b, brow + tilt * Vector3((k - 1) * 0.036, 0.0, -0.006 * absf(k - 1.0)), Basis(Vector3.BACK, -(k - 1) * 0.35), 0.03, 0.1 if k == 1 else 0.07, q.gem, true)
			if g >= 6:
				_mask(b, c + Vector3(0, 0.092, 0.172), Basis(Vector3.RIGHT, -0.24), 0.14, q)
				# A moon disc rises behind the head.
				var sun := c + Vector3(0, 0.185, -0.11)
				Weaver.ring(b, sun, IDENTITY, 0.155 + 0.012 * (g - 6), 0.013, q.metal, false, 0.0, 360.0, 24)
				Weaver.moon(b, sun, IDENTITY, 0.132 + 0.01 * (g - 6), 0.34, q.gem, true, 100.0, 0.08, null, 16)
		8:
			# ★250: the fox lord: a great mask, crystal antlers, a crown of nine flames behind.
			_mask(b, c + Vector3(0, 0.1, 0.172), Basis(Vector3.RIGHT, -0.24), 0.16, q)
			for s: float in [-1.0, 1.0]:
				_antler(b, c + Vector3(s * 0.14, 0.05, 0.035), s, 0.3, 4, [q.metal, q.bone, q.fire], 0.034)
				_charm(b, c + Vector3(s * 0.21, 0.0, 0.03), IDENTITY, 0.1, q, true)
			for k in 7:
				var a := (k - 3) * 0.36
				_fire(b, c + Vector3(sin(a) * 0.17, 0.07 + cos(a) * 0.13, -0.09), Basis(Vector3.BACK, -a), 0.15 - 0.012 * absf(k - 3.0), q, 0.015 * (k - 3))
		9:
			# ★350: the sky dragon's horns over a cloud mane.
			for s: float in [-1.0, 1.0]:
				_horn(b, c + Vector3(s * 0.12, 0.06, 0.09), s, [Vector3.ZERO, Vector3(0.3, 0.35, -0.25), Vector3(0.62, 0.62, -0.75), Vector3(0.7, 1.05, -1.05), Vector3(0.52, 1.42, -0.95)], 0.23, 0.036, [q.metal, q.bone, q.fire], q.metal)
				_horn(b, c + Vector3(s * 0.17, 0.03, 0.0), s, [Vector3.ZERO, Vector3(0.4, 0.12, -0.1), Vector3(0.75, 0.42, -0.2), Vector3(0.8, 0.85, -0.2)], 0.15, 0.026, [q.metal, q.bone, q.fire])
				_charm(b, c + Vector3(s * 0.212, 0.0, 0.03), IDENTITY, 0.1, q, true)
				for k in 3:
					Tailor.panel(b, c + Vector3(s * 0.2, 0.03 - 0.02 * k, -0.02 - 0.03 * k), Basis(Vector3.UP, s * 1.2) * Basis(Vector3.BACK, s * (2.2 - 0.35 * k)), 0.17 - 0.02 * k, 0.07, [q.fur[0], q.fur[1]], q.metal, "flame", 0.0, 0.2, 0.0, s * 0.05, 0.004, false, 5)
			_fire(b, brow + Vector3(0, 0.0, 0.0), tilt, 0.12, q)
			for k in 5:
				Weaver.crystal(b, c + Vector3(0, 0.09 + 0.05 * sin(PI * k / 4.0) + 0.045, 0.09 - 0.07 * k), Basis(Vector3.RIGHT, -0.2 - 0.3 * k), 0.038, 0.1, q.fire, true, 5)
		10:
			# ★500: heaven's golden stag, jade in leaf, a halo behind.
			var halo := c + Vector3(0, 0.17, -0.12)
			Weaver.ring(b, halo, IDENTITY, 0.2, 0.012, q.metal, false, 0.0, 360.0, 30)
			Weaver.ring(b, halo, IDENTITY, 0.175, 0.005, Star500Gear.GOLD_LIGHT, true, 0.0, 360.0, 28)
			for k in 9:
				var a := (k - 4) * 0.42
				Weaver.star(b, halo + Vector3(sin(a), cos(a), 0) * 0.235, Basis(Vector3.BACK, -a), 0.036, 4, q.metal if k % 2 == 0 else q.fire, k % 2 == 1, 0.3, 0.2, 1.0, 1.6)
			for s: float in [-1.0, 1.0]:
				_antler(b, c + Vector3(s * 0.135, 0.05, 0.045), s, 0.32, 4, [q.metal, q.bone, Color("fffbe4")], 0.036)
				for k in 5:
					var at := c + Vector3(s * (0.2 + 0.03 * k), 0.1 + 0.055 * k, 0.03 - 0.012 * k)
					Tailor.panel(b, at, Basis(Vector3.BACK, s * (1.1 + 0.35 * k)), 0.07, 0.036, [Star500Gear.JADE.darkened(0.15), Star500Gear.JADE.lightened(0.35)], null, "leaf", 0.01, 0.2, 0.002, 0.0, 0.0, false, 3)
				Tailor.wing(b, c + Vector3(s * 0.2, 0.0, -0.02), Basis(Vector3.UP, PI * 0.5 - s * PI * 0.5 + s * 0.6), 0.15, 4, [q.pale, Color.WHITE], q.metal, 60.0, -14.0)
				_charm(b, c + Vector3(s * 0.212, 0.0, 0.035), IDENTITY, 0.105, q, true)
			Weaver.star(b, brow, tilt, 0.055, 8, q.metal, false, 0.4, 0.2, 1.3)
			Tailor.jewel(b, brow + tilt * Vector3(0, 0, 0.007), tilt, Vector3(0.03, 0.04, 0.014), q.fire, q.metal, "drop")


## One naga: a long neck rising into a crested head, looking out along the basis' +z.
static func _naga(b: Dictionary, path: Array, thick: float, q: Dictionary, out: Vector3) -> void:
	var line: Array = Tailor.curve(path, 4)
	var radii := []
	for i in line.size():
		var u := float(i) / (line.size() - 1)
		radii.append(thick * (0.8 + 0.5 * sin(PI * clampf(u * 1.15 - 0.15, 0.0, 1.0))) * (1.0 if u < 0.95 else 0.8))
	Tailor.horn(b, line, radii, [q.deep, q.main, (q.main as Color).lightened(0.2)], false, 7)
	var head: Vector3 = line[-1]
	var z := out.normalized()
	var x := Vector3.UP.cross(z).normalized()
	var face := Basis(x, z.cross(x), z)
	# The throat's gold scales, the snout, the crest and the eyes.
	Tailor.panel(b, head + face * Vector3(0, -thick * 0.4, thick * 1.0), face, thick * 6.0, thick * 1.7, [q.edge, q.metal], null, "point", -thick * 1.0, 0.2, 0.0, 0.0, 0.0, false, 4)
	Tailor.horn(b, [head - z * thick * 0.6, head + z * thick * 0.9, head + face * Vector3(0, -thick * 0.25, thick * 2.5)], [thick * 1.15, thick * 1.2, thick * 0.35], [q.main, (q.main as Color).lightened(0.2), q.metal], false, 7)
	Tailor.panel(b, head + face * Vector3(0, thick * 0.4, -thick * 0.2), face * Basis(Vector3.BACK, PI) * Basis(Vector3.RIGHT, 0.25), thick * 5.0, thick * 2.2, [q.metal, q.edge], null, "flame", 0.0, 0.2, 0.0, 0.0, 0.0, false, 5)
	for e: float in [-1.0, 1.0]:
		Tailor.panel(b, head + face * Vector3(e * thick * 0.7, thick * 0.2, -thick * 0.3), face * Basis(Vector3.BACK, PI - e * 0.75) , thick * 3.4, thick * 1.5, [q.metal, q.fire], null, "flame", 0.0, 0.2, 0.0, e * thick * 0.4, 0.0, false, 4)
		Weaver.orb(b, head + face * Vector3(e * thick * 0.85, thick * 0.45, thick * 0.95), thick * 0.4, Color("fff4b8"), true, 5)


static func _naga_crown(b: Dictionary, q: Dictionary, c: Vector3, tilt: Basis, r: Vector2) -> void:
	Weaver.hoop(b, c, tilt, r, Vector2(0.01, 0.022), q.metal, 0.0, 360.0, false, 28)
	Weaver.hoop(b, c, tilt, r * 1.035, Vector2(0.006, 0.009), q.main, 0.0, 360.0, false, 28)
	Tailor.crown(b, c + tilt * Vector3(0, 0.02, 0), tilt, r * 1.0, 0.026, 9, 0.12, q.metal, q.main, "flame", -96.0, 96.0, 0.015)
	var brow := c + tilt * Vector3(0, 0.03, r.y + 0.018)
	Weaver.star(b, brow, tilt, 0.052, 8, q.edge, false, 0.4, 0.2, 1.3)
	Tailor.jewel(b, brow + tilt * Vector3(0, 0, 0.008), tilt, Vector3(0.036, 0.048, 0.016), q.fire, q.metal, "drop")
	# The hood: seven nagas fanned behind the head, the king in the middle.
	Tailor.panel(b, c + Vector3(0, 0.0, -0.17), Basis(Vector3.BACK, PI), 0.33, 0.4, [q.deep, q.main, q.main], q.metal, "leaf", -0.02, 0.1, 0.0, 0.0, 0.012, false, 8)
	for k in 7:
		var u := (k - 3) / 3.0
		var a := u * 1.12
		var long := 0.43 - 0.13 * absf(u)
		var root := c + Vector3(u * 0.12, -0.03, -0.165 - 0.008 * absf(k % 2))
		var tip := c + Vector3(sin(a) * long, cos(a) * long * 0.92 + 0.035, -0.085)
		var mid := root.lerp(tip, 0.55) + Vector3(sin(a) * 0.035, 0.0, -0.05)
		_naga(b, [root, mid, tip - Vector3(0, 0.02, 0.018), tip], 0.0195 if k == 3 else 0.0165, q, Vector3(u * 0.45, -0.12, 1.0))
	for s: float in [-1.0, 1.0]:
		_charm(b, c + Vector3(s * 0.215, 0.0, 0.035), IDENTITY, 0.12, q, true)


# --- Body ----------------------------------------------------------------------------

static func _chest(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.006)
	# A hide vest lacing over a woven shirt.
	Weaver.robe(b, c + Vector3(0, 0.07, 0.008), IDENTITY, Vector2(0.084, 0.09), Vector2(0.128, 0.11), 0.185, -60.0, 60.0, 3, [q.pale, (q.pale as Color).darkened(0.16)], null, "flat", 0.0, 0.002, 0.1, 4, 0.6)
	Weaver.robe(b, c + Vector3(0, 0.075, 0.006), IDENTITY, Vector2(0.088, 0.094), Vector2(0.137, 0.118), 0.19, 17.0, 343.0, 6, [q.main, q.main, q.deep], q.metal if g > 0 else q.pale, "flat", 0.0, 0.002, 0.045, 4, 0.6)
	for k in 3:
		var y := 0.012 - 0.036 * k
		var z := 0.107 + 0.008 * k
		for s: float in [-1.0, 1.0]:
			StarGearArt._line(b, [Vector3(s * 0.034, y, z), Vector3(-s * 0.034, y - 0.026, z + 0.002)], 0.0032, q.metal if g > 0 else Color("c9a878"))
	_pelt(b, q)
	# The fur mantle.
	var r := Vector2(0.092 + 0.001 * g, 0.082 + 0.001 * g)
	var long := 0.082 + 0.0045 * g
	Weaver.robe(b, c + Vector3(0, 0.108, -0.002), IDENTITY, Vector2(0.052, 0.052), Vector2(0.14, 0.12), 0.06, 24.0, 336.0, 6, [q.fur[0], q.fur[0]], null, "flat", 0.0, 0.0, 0.1, 3, 0.62)
	Weaver.fur(b, c + Vector3(0, 0.092, -0.002), IDENTITY, r, 26.0, 334.0, 15, long, q.fur, -52.0, 2)
	if g >= 3:
		Weaver.fur(b, c + Vector3(0, 0.118, -0.002), IDENTITY, Vector2(0.062, 0.06), 34.0, 326.0, 11, long * 0.72, [q.fur[1], (q.fur[1] as Color).lightened(0.4)], -48.0, 1)
	# The clasp: a beast's tooth, a medallion, a moon.
	var clasp := Vector3(0, 0.066, 0.105)
	if g < 2:
		for s: float in [-1.0, 1.0]:
			Tailor.horn(b, [clasp + Vector3(s * 0.05, 0.016, -0.006), clasp + Vector3(s * 0.02, 0.0, 0.006), clasp + Vector3(s * 0.004, -0.03, 0.008)], [0.007, 0.011, 0.001], [q.metal, q.bone], false, 6)
	else:
		Weaver.ring(b, clasp, IDENTITY, 0.03 + 0.0008 * g, 0.006, q.metal, false, 0.0, 360.0, 18)
		Weaver.moon(b, clasp, IDENTITY, 0.027, 0.4, q.edge, false, 110.0, 0.2)
	Tailor.jewel(b, clasp + Vector3(0, 0, 0.004), IDENTITY, Vector3(0.018, 0.022, 0.01), q.fire, null, "drop")
	if g >= 4:
		# A string of claws over the breast.
		for k in 5:
			var u := (k - 2) / 2.0
			var at := Vector3(u * 0.062, 0.034 - 0.03 * (1.0 - u * u), 0.12 - 0.012 * u * u)
			Tailor.horn(b, [at, at + Vector3(-u * 0.004, -0.018, 0.006), at + Vector3(-u * 0.012, -0.036 + 0.006 * absf(u), 0.002)], [0.0075, 0.0065, 0.0006], [q.metal, q.bone, (q.bone as Color).lightened(0.3)], false, 6)
	if g == 7 or g == 8 or g == 11:
		# The spirit smoulders in the mantle.
		for s: float in [-1.0, 1.0]:
			for k in 2:
				_fire(b, Vector3(s * (0.075 + 0.045 * k), 0.085 - 0.01 * k, -0.075 + 0.01 * k), Basis(Vector3.BACK, -s * (0.35 + 0.3 * k)), 0.105 - 0.015 * k, q, s * 0.015)


## The pelt behind: a short hide, a feathered cloak, and long spirit cloth over it.
static func _pelt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var back := Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, -0.13)
	var at := Vector3(0, 0.075, -0.106)
	var long := [0.19, 0.25, 0.29, 0.33, 0.35, 0.365, 0.38, 0.39, 0.4, 0.41, 0.42, 0.44][g] as float
	var hem := [0.22, 0.26, 0.29, 0.31, 0.33, 0.35, 0.37, 0.39, 0.41, 0.42, 0.44, 0.48][g] as float
	if g >= 5:
		Tailor.cape(b, at + Vector3(0, -0.01, 0.022), back, long + 0.025, 0.2, hem + 0.05, [q.pale, q.pale, (q.fire as Color).lerp(q.pale, 0.35)] if g < 11 else [q.pale, Color("c8fff2"), q.fire], null, 4, 0.06, "torn", 0.006)
	Tailor.cape(b, at, back, long, 0.19, hem, [q.deep, q.deep, q.main] if g > 0 else [q.fur[0], q.fur[0], q.fur[1]], q.metal if g >= 2 else null, 4, 0.07, "torn" if g < 4 else "round", 0.011)
	if g >= 1:
		# Long feathers laid down the cloak, a row more with each age.
		var rows := 1 if g < 3 else 2
		for row in rows:
			var n := 4 + row if g < 8 else 5 + row
			for k in n:
				var u := (k + 0.5) / n * 2.0 - 1.0
				var down := 0.08 + 0.085 * row
				var spread := lerpf(0.17, hem, pow(down / long, 0.8)) * 0.42
				var spot := at + back * Vector3(u * spread, -down, 0.022 + 0.05 * pow(down / long, 2.0) - 0.05 * u * u)
				Tailor.panel(b, spot, back * Basis(Vector3.BACK, u * 0.28), 0.105 + 0.005 * g, 0.05, [q.main, q.pale, q.metal if (k + row) % 2 == 0 else q.fire], null, "leaf", 0.012, 0.18, 0.003, 0.0, 0.0, false, 3)


static func _pauldron(b: Dictionary, q: Dictionary, side: float) -> void:
	var g: int = q.g
	var arm := Basis(Vector3.BACK, side * 0.5)
	Weaver.robe(b, Vector3(side * 0.004, 0.016, 0.0), arm, Vector2(0.036, 0.046), Vector2(0.052, 0.062), 0.1, 0.0, 360.0, 6, [q.pale, q.main], q.metal if g > 0 else null, "points", 0.0, 0.003, 0.14, 3, 0.9)
	var top := Vector3(side * 0.012, 0.012, 0.0)
	var out := Basis(Vector3.UP, side * PI * 0.5)
	var lean := Basis(Vector3.BACK, -side * 0.42)
	var grow := 1.0 + 0.026 * g
	# Fur under a plate of hide, bone or gold.
	Weaver.fur(b, top + Vector3(0, 0.022, 0), lean, Vector2(0.034, 0.034) * grow, 0.0, 360.0, 11, 0.072 * grow, q.fur, -46.0, 1 if g < 4 else 2)
	Tailor.plate(b, top + Vector3(0, 0.004, 0), out, Vector3(0.062, 0.052, 0.058) * grow, 100.0, 88.0, 12.0, [q.main if g < 3 else q.metal, q.deep if g < 3 else q.main], q.metal, 24.0, 0.06, 0.2, 0.08, false, 8, 4)
	if g >= 2:
		# Claws standing off the shoulder.
		var n := 1 if g < 4 else (2 if g < 8 else 3)
		for k in n:
			var a := lerpf(0.55, 1.15, float(k) / maxi(n - 1, 1)) if n > 1 else 0.8
			var d := Vector3(side * sin(a), cos(a), 0)
			var root := top + d * 0.045 * grow + Vector3(0, 0, 0.012 - 0.02 * k)
			var tall := (0.082 + 0.0055 * g) * (1.0 - 0.14 * k)
			Tailor.horn(b, Tailor.curve([root, root + d * tall * 0.55 + Vector3(side * 0.008, 0, 0), root + d * tall + Vector3(-side * 0.012, tall * 0.28, 0)], 3), [0.018, 0.0175, 0.016, 0.013, 0.009, 0.005, 0.0005], [q.metal, q.bone, q.bone if g != 7 else q.fire], false, 7)
	var badge := top + Vector3(side * 0.046 * grow, 0.03 * grow, 0.036)
	var face := Basis(Vector3.UP, side * 0.85) * Basis(Vector3.RIGHT, -0.5)
	Tailor.jewel(b, badge, face, Vector3(0.02, 0.026, 0.011) * (0.9 + 0.03 * g), q.fire, q.metal, "drop")
	if g >= 6:
		_fire(b, top + Vector3(-side * 0.004, 0.06 * grow, -0.022), Basis(Vector3.BACK, -side * 0.16), 0.115 + 0.007 * (g - 6), q, side * 0.02)
	if g >= 8:
		for s: float in [-1.0, 1.0]:
			_fire(b, top + Vector3(side * 0.03, 0.048 * grow, s * 0.045), Basis(Vector3.BACK, -side * 0.6) * Basis(Vector3.RIGHT, s * 0.35), 0.082, q, side * 0.015)
	if g >= 1:
		_charm(b, top + Vector3(side * 0.052 * grow, 0.0, 0.034), Basis(Vector3.UP, side * 0.9), 0.07 + 0.002 * g, q, g >= 5)


## A spirit's tail: from the small of the back out and down, its tip curling up alight.
static func _tail(b: Dictionary, a: float, long: float, thick: float, q: Dictionary, rise: float) -> void:
	var root := Vector3(sin(a) * 0.05, 0.055, -0.125)
	var d := Vector3(sin(a), 0, -0.5 * cos(a))
	var path := Tailor.curve([root, root + d * long * 0.42 + Vector3(0, -long * 0.34, -0.03), root + d * long * 0.92 + Vector3(0, -long * (0.5 - rise * 0.5), -0.04), root + d * long * 1.18 + Vector3(0, -long * (0.2 - rise), -0.02), root + d * long * 1.12 + Vector3(0, long * (0.12 + rise), 0.0)], 4)
	var radii := []
	for i in path.size():
		var u := float(i) / (path.size() - 1)
		radii.append(maxf(0.0008, thick * (0.35 + 0.95 * sin(PI * pow(u, 0.72) * 0.94)) * (1.0 if u < 0.7 else 1.0 - (u - 0.7) / 0.3)))
	var cut := path.size() - 6
	Tailor.horn(b, path.slice(0, cut + 1), radii.slice(0, cut + 1), [q.fur[0], q.fur[0], q.fur[1]], false, 7)
	Tailor.horn(b, path.slice(cut), radii.slice(cut), [q.fur[1], q.fire, (q.fire as Color).lightened(0.5)], true, 7)


static func _belt(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.005)
	var grow := 0.004 * g
	var rim: Variant = q.metal if g > 0 else null
	if g >= 2:
		Weaver.robe(b, c + Vector3(0, 0.085, 0), IDENTITY, Vector2(0.136, 0.116), Vector2(0.2 + grow, 0.186 + grow), 0.205 + grow, 40.0, 320.0, 8, [q.deep, q.deep.lerp(q.pale, 0.55), q.pale if g < 5 else (q.pale as Color).lerp(q.fire, 0.35)], q.metal if g >= 4 else null, "flat", 0.1, 0.006, 0.05)
	# The hide skirt: overlapping pointed leaves, hair on their hems.
	var n := 7
	for k in n:
		var deg := lerpf(46.0, 314.0, float(k) / (n - 1))
		var yaw := deg_to_rad(deg)
		var turn := Weaver.turned(deg, -13.5)
		var out := 0.142 if k % 2 == 0 else 0.15
		var long := (0.15 if k % 2 == 0 else 0.172) + grow * 1.4
		var at := Vector3(sin(yaw) * out, 0.088, cos(yaw) * (out - 0.018) - 0.005)
		Tailor.panel(b, at, turn, long, 0.142, [q.main, q.main, q.deep] if k % 2 == 1 else [q.deep, q.deep, q.main], rim if k % 2 == 1 or g >= 4 else q.fur[1], "point", 0.03, 0.12, 0.0, 0.0, 0.0055 if g > 0 else 0.007, false, 5)
	if g >= 3:
		Weaver.fur(b, c + Vector3(0, 0.104, 0), IDENTITY, Vector2(0.142, 0.124), 62.0, 298.0, 11, 0.06 + 0.002 * g, q.fur, -20.0, 1)
	Weaver.hoop(b, c + Vector3(0, 0.092, 0), IDENTITY, Vector2(0.143, 0.125), Vector2(0.012, 0.021), q.dark if g > 0 else Color("5a3a24"), 0.0, 360.0, false, 26)
	if g >= 1:
		for y: float in [0.112, 0.072]:
			Weaver.hoop(b, c + Vector3(0, y, 0), IDENTITY, Vector2(0.148, 0.13), Vector2(0.0065, 0.005), q.metal, 0.0, 360.0, false, 26)
	# The totem cloth in front.
	var fall := 0.13 + 0.007 * mini(g, 10)
	Tailor.panel(b, Vector3(0, 0.076, 0.126), Weaver.turned(0.0, -6.0), fall, 0.088, [q.pale, q.pale, q.main] if g < 7 else [q.deep, q.main, q.fire], q.metal if g > 0 else q.deep, "point", 0.02, 0.12, 0.0, 0.0, 0.0055, false, 5)
	var spot := Vector3(0, 0.076, 0.126) + Weaver.turned(0.0, -6.0) * Vector3(0, -fall * 0.5, 0.02)
	Weaver.moon(b, spot, Weaver.turned(0.0, -12.0), 0.022, 0.4, q.metal if g > 0 else q.deep, false, 110.0, 0.15)
	Weaver.orb(b, spot + Vector3(0, 0.003, 0.003), 0.007, q.fire, true, 6)
	# The buckle: a beast's face of metal.
	var buckle := Vector3(0, 0.092, 0.138)
	Weaver.star(b, buckle, IDENTITY, 0.036 + 0.001 * g, 6, q.metal, false, 0.6, 0.22)
	Tailor.jewel(b, buckle + Vector3(0, 0, 0.005), IDENTITY, Vector3(0.022, 0.026, 0.011), q.fire, null, "drop")
	for s: float in [-1.0, 1.0]:
		for k in 1 + mini(g / 5, 1):
			var deg: float = s * (30.0 + 15.0 * k)
			_charm(b, Weaver.turned(deg) * Vector3(0, 0, 0.153 - 0.004 * k) + Vector3(0, 0.078, 0), Weaver.turned(deg, -10.0), 0.085 - 0.012 * k, q, (k + g) % 2 == 1)
	# The spirit tails.
	var tails := [0, 1, 1, 2, 2, 3, 3, 5, 5, 5, 7, 7][g] as int
	for k in tails:
		var u := 0.0 if tails == 1 else (float(k) / (tails - 1) * 2.0 - 1.0)
		var a := u * (0.5 + 0.14 * tails) if tails > 1 else 0.35
		_tail(b, a, (0.2 + 0.007 * g) * (1.0 - 0.1 * absf(u)), 0.024 + 0.0012 * g, q, 0.12 + 0.3 * (1.0 - absf(u)) if tails > 2 else 0.1)


static func _boots(b: Dictionary, q: Dictionary) -> void:
	var g: int = q.g
	var c := Vector3(0, 0, -0.008)
	Weaver.fur(b, c + Vector3(0, 0.012, 0), IDENTITY, Vector2(0.055, 0.058), 0.0, 360.0, 9, 0.055 + 0.0015 * g, q.fur, -20.0, 1)
	Weaver.hoop(b, c + Vector3(0, 0.01, 0), IDENTITY, Vector2(0.057, 0.06), Vector2(0.007, 0.009), q.metal if g > 0 else q.deep, 0.0, 360.0, false, 14)
	for k in 2:
		Weaver.hoop(b, c + Vector3(0, -0.072 - 0.026 * k, 0.003), Basis(Vector3.BACK, 0.25 * (1.0 if k == 0 else -1.0)), Vector2(0.054, 0.056), Vector2(0.004, 0.005), q.metal if g >= 2 else q.pale, 0.0, 360.0, false, 12)
	if g >= 3:
		Tailor.plate(b, c + Vector3(0, -0.06, 0), IDENTITY, Vector3(0.063, 0.085, 0.068), 48.0, 44.0, -34.0, [q.metal, q.main], q.edge, 16.0, 0.08, 0.16, 0.06, false, 6, 4)
	if g >= 1:
		Tailor.jewel(b, c + Vector3(0, -0.004, 0.071), IDENTITY, Vector3(0.017, 0.022, 0.009), q.fire, q.metal, "drop")
	if g >= 6:
		_fire(b, c + Vector3(0.0, -0.075, -0.062), Basis(Vector3.RIGHT, -0.5), 0.085 + 0.004 * (g - 6), q)


static func _ring(b: Dictionary, q: Dictionary) -> void:
	Weaver.ring(b, Vector3.ZERO, Basis(Vector3.UP, PI * 0.5), 0.024, 0.0045, q.metal, false, 0.0, 360.0, 14)
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, [Vector3(0, s * 0.009, 0.026), Vector3(0, s * 0.018, 0.033), Vector3(0, s * 0.016, 0.045)], [0.0042, 0.0038, 0.0004], [q.metal, q.bone], false, 5)
	Tailor.jewel(b, Vector3(0, 0, 0.028), IDENTITY, Vector3(0.014, 0.018, 0.009) * (0.9 + 0.04 * q.g), q.fire, q.metal, "drop")


static func _amulet(b: Dictionary, q: Dictionary) -> void:
	var at := Vector3(0, -0.012, 0.127)
	Weaver.ribbon(b, Tailor.curve([Vector3(-0.06, 0.085, 0.066), Vector3(-0.036, 0.026, 0.112), at + Vector3(0, 0.014, 0), Vector3(0.036, 0.026, 0.112), Vector3(0.06, 0.085, 0.066)], 3), Vector3(0, 1, 0.3), 0.007, 0.007, [q.metal])
	for s: float in [-1.0, 1.0]:
		Tailor.horn(b, [at + Vector3(0, 0.012, 0), at + Vector3(s * 0.018, 0.004, 0.003), at + Vector3(s * 0.017, -0.022, 0.002)], [0.0055, 0.0065, 0.0005], [q.metal, q.bone], false, 6)
	Tailor.jewel(b, at + Vector3(0, -0.004, 0.002), IDENTITY, Vector3(0.02, 0.028, 0.01) * (0.9 + 0.03 * q.g), q.fire, q.metal, "drop")
