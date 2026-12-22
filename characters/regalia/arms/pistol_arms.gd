extends RefCounted
## The duelist's twin rune pistols (TwinPistols holds them): a plain six-shooter that gains
## a moon for a sight, engraving that glows, swept wings on its frame, a blade under the
## barrel and, from the sets on, a ring of runes round the barrel. Held size: the grip at the
## origin with its handle along Y, the barrel along +X at y 0.16, its mouth at
## TwinPistols.MUZZLE.
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const BARREL := 0.16


## [param tone] {metal, edge, body, grip, blade, wing, gem, glow}.
static func draw(b: Dictionary, tone: Dictionary, g: int, rank: int) -> void:
	var metal: Color = tone.metal
	var bright: Color = metal.lightened(0.35)
	var body: Color = tone.body
	var grip: Color = tone.grip
	var gem: Color = tone.gem
	var glow: Color = tone.glow
	var wing: Color = tone.wing
	var blade: Color = tone.blade
	var along := Basis(Vector3.BACK, -PI * 0.5)
	var end: float = TwinPistols.MUZZLE.x
	var fat := 0.034 + 0.0017 * g
	# The grip: a curved handle, a pale inlay in it, a cap at the butt.
	Tailor.horn(b, Tailor.curve([Vector3(0.0, 0.11, 0), Vector3(-0.012, 0.02, 0), Vector3(-0.05, -0.1, 0), Vector3(-0.1, -0.185, 0)], 2), Cuts.spread([1.0, 0.86, 1.0, 1.06], 7, 0.046), [grip, grip.lightened(0.12), grip], false, 8)
	for side: float in [-1.0, 1.0]:
		Cuts.blade(b, [Vector3(0.0, 0.07, side * 0.036), Vector3(-0.022, -0.03, side * 0.038), Vector3(-0.07, -0.14, side * 0.036)], [0.012, 0.022, 0.012], [0.012, 0.022, 0.012], 0.014, [tone.edge], [grip.darkened(0.2)])
	var butt := Vector3(-0.106, -0.195, 0)
	Tailor.horn(b, [butt + Vector3(0.012, 0.022, 0), butt, butt + Vector3(-0.016, -0.026, 0), butt + Vector3(-0.02, -0.034, 0)], [0.05, 0.058, 0.046, 0.0], [bright, metal, metal.darkened(0.15)], false, 8)
	# The frame over the hand, the hammer, the trigger in its guard.
	Cuts.blade(b, [Vector3(-0.085, 0.13, 0), Vector3(-0.02, 0.145, 0), Vector3(0.12, 0.15, 0), Vector3(0.22, 0.15, 0)], [0.03, 0.055, 0.062, 0.05], [0.03, 0.05, 0.06, 0.05], 0.052, [body], [metal])
	Cuts.blade(b, Tailor.curve([Vector3(-0.07, 0.15, 0), Vector3(-0.115, 0.2, 0), Vector3(-0.105, 0.265 + 0.004 * g, 0)], 2), [0.022, 0.022, 0.018, 0.012, 0.0], [0.022, 0.022, 0.018, 0.012, 0.0], 0.02, [bright], [metal.darkened(0.2)])
	Tailor.horn(b, Tailor.curve([Vector3(0.0, 0.09, 0), Vector3(0.03, 0.022, 0), Vector3(0.095, 0.03, 0), Vector3(0.115, 0.1, 0)], 2), Cuts.spread([1, 1], 7, 0.0105), [metal], false, 5)
	Tailor.horn(b, [Vector3(0.05, 0.1, 0), Vector3(0.058, 0.065, 0), Vector3(0.048, 0.042, 0)], [0.009, 0.008, 0.004], [metal.darkened(0.3)], false, 4)
	# The cylinder, six rounds of light round it.
	var drum := 0.074 + 0.0018 * g
	Tailor.turn(b, Vector3(0.125, BARREL, 0), along, [Vector2(0.03, 0.078), Vector2(drum * 0.9, 0.07), Vector2(drum, 0.052), Vector2(drum, -0.052), Vector2(drum * 0.9, -0.066), Vector2(0.03, -0.07)], [bright, bright, metal, metal, metal.darkened(0.2), metal.darkened(0.3)], 12)
	for k in 6:
		var a := TAU * k / 6.0 + PI / 6.0
		var d := Vector3(0, cos(a), sin(a))
		Tailor.horn(b, [Vector3(0.09, BARREL, 0) + d * drum * 0.94, Vector3(0.16, BARREL, 0) + d * drum * 0.94, Vector3(0.2, BARREL, 0) + d * drum * 0.7], [0.015, 0.015, 0.0], [gem, gem.lightened(0.35)], true, 4)
	# The barrel and its mouth.
	Tailor.turn(b, Vector3(0, BARREL, 0), along, [Vector2(fat * 0.62, end), Vector2(fat * 1.42, end - 0.004), Vector2(fat * 1.5, end - 0.03), Vector2(fat, end - 0.05), Vector2(fat, 0.29), Vector2(fat * 1.3, 0.265), Vector2(fat * 1.3, 0.2)], [bright, bright, metal, body, body.lightened(0.12), metal, metal], 10)
	var mouth: Color = glow if g >= 4 else Color("10141c")
	Tailor.turn(b, Vector3(0, BARREL, 0), along, [Vector2(0.0, end - 0.02), Vector2(fat * 0.64, end + 0.001)], [mouth, mouth.darkened(0.3)], 8, g >= 4)
	Cuts.blade(b, [Vector3(0.2, BARREL + fat, 0), Vector3(0.38, BARREL + fat, 0), Vector3(end - 0.05, BARREL + fat, 0)], [0.024, 0.017, 0.01], [0.01, 0.01, 0.01], 0.012, [metal], [bright])
	# The sight: a stud, then the moon.
	if g < 2:
		Cuts.blade(b, [Vector3(end - 0.05, BARREL + fat, 0), Vector3(end - 0.04, BARREL + fat + 0.035, 0)], [0.018, 0.0], [0.012, 0.0], 0.01, [bright], [metal])
	else:
		_moon(b, Vector3(end - 0.06, BARREL + fat + 0.036 + 0.0024 * g, 0), 0.03 + 0.0026 * g, metal, 50.0)
	if g >= 1:
		# The class's rune set in the frame, both sides.
		for side: float in [-1.0, 1.0]:
			var turned := Basis.IDENTITY if side > 0.0 else Basis(Vector3.UP, PI)
			Tailor.jewel(b, Vector3(-0.012, 0.145, side * 0.05), turned, Vector3(0.05, 0.05, 0.022), gem, bright)
			if g >= 3:
				# A line of light down the barrel.
				Cuts.blade(b, [Vector3(0.3, BARREL, side * fat * 0.9), Vector3(0.4, BARREL, side * fat * 0.94), Vector3(end - 0.06, BARREL, side * fat * 0.9)], [0.0, 0.011, 0.0], [0.0, 0.011, 0.0], 0.01, [glow], [glow], Vector3.BACK, true)
	if g >= 3:
		# Swept wings on the frame.
		for side: float in [-1.0, 1.0]:
			for k in mini(2 + int(g >= 5) + int(g >= 8), 4):
				var a := deg_to_rad(158.0 - 24.0 * k)
				var dir := Vector3(cos(a), sin(a), side * 0.3).normalized()
				Cuts.quill(b, Vector3(0.1 + 0.03 * k, BARREL + 0.03 + 0.008 * k, side * 0.074), Cuts.aim(dir, Vector3(0, 0, side)), (0.15 + 0.01 * g) * (1.0 - 0.1 * k), 0.056 + 0.0012 * g, [wing, wing.lightened(0.3)] if k % 2 == 0 else [body, glow], metal, 0.0, 0.0, false, 5)
	if g >= 5:
		# The blade under the barrel.
		var long := 0.3 + 0.014 * (g - 5)
		var path := Tailor.curve([Vector3(0.19, 0.09, 0), Vector3(0.19 + long * 0.45, 0.066, 0), Vector3(0.19 + long * 0.85, 0.036, 0), Vector3(0.19 + long * 1.12, 0.05, 0)], 3)
		Cuts.blade(b, path, Cuts.spread([0.7, 0.8, 0.6, 0.0], 10, 0.024), Cuts.spread([0.7, 1.2, 1.4, 0.0], 10, 0.034 + 0.001 * g), 0.017, [blade, blade.lightened(0.2)], [tone.edge])
	if g >= 7:
		# The mouth's crown.
		for k in 5:
			var a := TAU * k / 5.0
			var d := Vector3(0, cos(a), sin(a))
			var root := Vector3(end - 0.03, BARREL, 0) + d * fat * 1.35
			Cuts.blade(b, [root, root + d * 0.026 - Vector3(0.012, 0, 0), root + d * 0.05 - Vector3(0.062, 0, 0)], [0.016, 0.017, 0.0], [0.016, 0.017, 0.0], 0.01, [bright], [metal], Vector3(0, -sin(a), cos(a)))
	if g >= 8:
		# The ring of runes round the barrel, and the charm at the butt.
		var hub := Vector3(0.43, BARREL, 0)
		var r := 0.098 + 0.007 * (g - 8)
		Cuts.band(b, hub, along * Basis(Vector3.RIGHT, 0.12), Vector2(r, r), [Vector2(0.004, 0.011), Vector2(0.012, 0.0), Vector2(0.004, -0.011)], [bright, metal, metal.darkened(0.15)], -180, 180, 18)
		for k in 6:
			var a := TAU * k / 6.0
			var d := Vector3(0, cos(a), sin(a))
			Cuts.blade(b, [hub + d * (r + 0.008) - Vector3(0.028, 0, 0), hub + d * (r + 0.02), hub + d * (r + 0.008) + Vector3(0.04, 0, 0)], [0.0, 0.016, 0.0], [0.0, 0.016, 0.0], 0.012, [glow.lightened(0.4)], [glow], Vector3(0, -sin(a), cos(a)), true)
		_moon(b, butt + Vector3(-0.012, -0.075, 0), 0.036 + 0.002 * (g - 8), metal, 35.0)
		Tailor.jewel(b, butt + Vector3(-0.012, -0.075, 0.004), Basis.IDENTITY, Vector3(0.036, 0.036, 0.012), gem, null, "star")
	if rank == Regalia.CHATUR:
		for side: float in [-1.0, 1.0]:
			ChaturGearArt._ga_zap(b, Vector3(0.2, BARREL + 0.05, side * 0.066), 0.36, 0.08, -PI * 0.5 + 0.12, glow, side, true, 0.01)
			ChaturGearArt._ga_zap(b, Vector3(0.18, BARREL + 0.055, side * 0.06), 0.42, 0.11, -PI * 0.5 + 0.12, metal, side, false, 0.007)


static func _moon(b: Dictionary, at: Vector3, r: float, metal: Color, open: float) -> void:
	var pts := []
	for k in 9:
		var a := deg_to_rad(lerpf(open + 20.0, open + 290.0, float(k) / 8.0))
		pts.append(at + Vector3(cos(a), sin(a), 0) * r)
	Cuts.blade(b, pts, Cuts.spread([0.0, 0.7, 1.0, 0.7, 0.0], 9, r * 0.32), Cuts.spread([0.0, 0.3, 0.4, 0.3, 0.0], 9, r * 0.32), r * 0.24, [metal.lightened(0.45)], [metal])
