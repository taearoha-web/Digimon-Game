class_name TwinPistols
extends RefCounted
## The gunslinger's twin pistols (ปืนคู่): one held in each hand (HeroVisual holds the same
## look in both). Built in code from toon parts and merged into one mesh per look (no
## downloaded models): a revolver-style rune pistol (a long octagonal barrel with a muzzle
## crown, a six-chamber cylinder whose chambers glow with loaded runes, a frame with a
## hammer, a trigger guard and a curved grip), rising in grandeur by tier: blued iron and
## walnut (Lv.1-30), engraved steel with a rune gem in the frame (Lv.31-60), gilt with glowing
## rune inlays down the barrel (Lv.61-100), and for the top weapons (Lv.91-100, star 150+,
## set, divine, dragon, heaven) a winged muzzle crown, a glyph ring round the barrel and a
## second rune line.
## Every look kind is handled here so the weapon reads the same whoever draws it:
##   pistol_<0-9>                   the ten gear tiers (ItemData)
##   star_pistol_<50..200>          star gear (StarGearData)
##   set_pistol_gunslinger          the 250-star class set (SetGearData)
##   sky_pistol_gunslinger          the 350-star class set (Star350Gear, its sky tint)
##   divine_pistol_gunslinger_200   the divine weapon (DivineGearData)
##   dragon_pistol_gunslinger       the Dragon God weapon (DragonGearData)
##   heaven_pistol_gunslinger       the ★500 heaven weapon (Star500Gear)
## Model convention (WeaponGrip.mount "pistol" is the identity, like the knuckle dusters):
## the grip at the origin with its handle along Y (the thumb side, where the frame sits,
## +Y), the barrel pointing +X (the way a fist's knuckles face, HandWraps), the sights up.

const KIND := "pistol"
## [metal, accent (grip, trims), gem / rune glow] of the ten tiers.
const TIERS := [
	[Color("6e7884"), Color("7a4a2a"), Color("8fd8ff")],
	[Color("a3abb4"), Color("5a3a24"), Color("8fe8ff")],
	[Color("6f8fb8"), Color("2a3a5a"), Color("9ff0ff")],
	[Color("c0c6ce"), Color("8a2a1a"), Color("ffd25a")],
	[Color("3a3e48"), Color("c0392b"), Color("ff8a3a")],
	[Color("d6eaf6"), Color("3a6ab0"), Color("8fe0ff")],
	[Color("c9a44a"), Color("2a1f3a"), Color("b07aff")],
	[Color("f0d070"), Color("f6f0e0"), Color("fff6c0")],
	[Color("ffd84a"), Color("1e2a4a"), Color("8fd8ff")],
	[Color("ffcf3a"), Color("0e3a4a"), Color("5ae8f0")],
]
## The pieces are authored at a real pistol's size and drawn this much bigger, cartoon-chunky.
const SIZE := 1.6
## Where the muzzle is from the grip (held units, before the hero's gear scale): the shots
## leave here (HeroVisual's emission point).
const MUZZLE := Vector3(0.36, 0.1, 0.0) * SIZE
## The icon's turn: the barrel to the right, the grip down, a little from the side.
const ICON_ROTATION := Vector3(0, 20, 0)


static func is_look(look: String) -> bool:
	return StarGearData.kind_from_look(look) == KIND


## [metal, accent, glow colour, glow strength (0 none)] for a look.
static func palette(look: String) -> Array:
	if look.begins_with("star_"):
		var stars := StarGearData.stars_from_look(look)
		var p := StarGearData.palette(stars, "gunslinger")
		return [p.metal, p.cloth, p.gem, 0.8 + float(stars) / 200.0]
	if look.begins_with("divine_"):
		return [Color("f4f8ff"), Color("ffd24a"), Color("5ae8f0"), 1.8]
	if look.begins_with("set_"):
		var s: Dictionary = SetGearData.PALETTES.get("gunslinger", SetGearData.PALETTES.warrior)
		return [s.metal, s.cloth, s.glow, 1.3]
	if look.begins_with("sky_"):
		var k := Star350Gear.palette("gunslinger")
		return [k.metal, k.cloth, k.glow, 1.45]
	if look.begins_with("dragon_"):
		return [DragonGearData.GOLD, DragonGearData.JADE_DEEP, DragonGearData.GLOW, 1.4]
	if look.begins_with("heaven_"):
		return [Star500Gear.GOLD, Star500Gear.PEARL, Color("5ae8f0"), 1.6]
	var tier := clampi(int(look.rsplit("_", true, 1)[-1]), 0, TIERS.size() - 1)
	var row: Array = TIERS[tier]
	return [row[0], row[1], row[2], 0.5 if tier >= 3 else 0.25]


## How grand a look is (0 plain .. 3 the top weapons).
static func grade(look: String) -> int:
	if look.begins_with("divine_") or look.begins_with("dragon_") or look.begins_with("set_") or look.begins_with("heaven_") or look.begins_with("sky_"):
		return 3
	if look.begins_with("star_"):
		return 2 if StarGearData.stars_from_look(look) < 150 else 3
	var tier := int(look.rsplit("_", true, 1)[-1])
	return 0 if tier < 3 else (1 if tier < 6 else (2 if tier < 9 else 3))


static func _add(out: Array, mesh: Mesh, color: Color, pos: Vector3, size: Vector3, rot := Vector3.ZERO, light := 0.0) -> void:
	out.append([mesh, color, pos, size, rot, light])


## The pieces of one pistol: [mesh, colour, position, size, rotation (degrees), glow]
## (pre-scale, real pistol size), for [param g] its grade (0 plain .. 3 the top weapons).
static func parts(metal: Color, accent: Color, gem: Color, glow: float, g: int) -> Array:
	var out := []
	var dark := metal.darkened(0.45)
	# Grip: a curved handle down and a little back from the frame, capped at its butt.
	_add(out, MeshKit.box(), accent, Vector3(-0.012, -0.012, 0.0), Vector3(0.05, 0.15, 0.042), Vector3(0, 0, -14))
	_add(out, MeshKit.box(), accent.darkened(0.25), Vector3(-0.004, -0.012, 0.0), Vector3(0.036, 0.13, 0.046), Vector3(0, 0, -14))
	_add(out, MeshKit.sphere_low(), metal, Vector3(-0.03, -0.09, 0.0), Vector3(0.06, 0.03, 0.05))
	# Frame over the hand, hammer at its back, trigger and guard in front of the grip.
	_add(out, MeshKit.box(), metal, Vector3(0.03, 0.085, 0.0), Vector3(0.16, 0.055, 0.04))
	_add(out, MeshKit.box(), dark, Vector3(-0.045, 0.11, 0.0), Vector3(0.025, 0.05, 0.02), Vector3(0, 0, 25))
	_add(out, MeshKit.torus(), metal, Vector3(0.045, 0.035, 0.0), Vector3(0.08, 0.06, 0.08), Vector3(90, 0, 0))
	_add(out, MeshKit.box(), dark, Vector3(0.04, 0.045, 0.0), Vector3(0.008, 0.03, 0.01), Vector3(0, 0, -10))
	# The six-chamber cylinder (along the barrel, X), its chambers lit with rune light.
	_add(out, MeshKit.cylinder(), metal.lightened(0.08), Vector3(0.07, 0.1, 0.0), Vector3(0.085, 0.075, 0.085), Vector3(0, 0, 90))
	for k in 6:
		var a := TAU * float(k) / 6.0
		_add(out, MeshKit.sphere_low(), gem, Vector3(0.11, 0.1 + cos(a) * 0.026, sin(a) * 0.026), Vector3(0.016, 0.016, 0.016), Vector3.ZERO, 1.2 + glow)
	# The barrel: long and octagonal-ish (a cylinder of 14 sides), a rib and the front sight.
	var length := 0.24 + 0.012 * float(g)
	_add(out, MeshKit.cylinder(), metal, Vector3(0.12 + length * 0.5, 0.1, 0.0), Vector3(0.042, length, 0.042), Vector3(0, 0, 90))
	_add(out, MeshKit.box(), metal.darkened(0.15), Vector3(0.12 + length * 0.5, 0.124, 0.0), Vector3(length, 0.012, 0.016))
	_add(out, MeshKit.box(), gem if g >= 1 else dark, Vector3(0.11 + length, 0.132, 0.0), Vector3(0.014, 0.018, 0.008), Vector3.ZERO, glow if g >= 1 else 0.0)
	# The muzzle crown.
	_add(out, MeshKit.cylinder(), accent if g >= 2 else metal.lightened(0.15), Vector3(0.12 + length, 0.1, 0.0), Vector3(0.056, 0.022, 0.056), Vector3(0, 0, 90))
	_add(out, MeshKit.cylinder(), Color(0.05, 0.06, 0.08), Vector3(0.125 + length, 0.1, 0.0), Vector3(0.026, 0.012, 0.026), Vector3(0, 0, 90))
	if g >= 1:
		# A rune gem set in the frame.
		_add(out, MeshKit.sphere_low(), gem, Vector3(0.0, 0.085, 0.022), Vector3(0.03, 0.03, 0.016), Vector3.ZERO, 1.2 + glow)
		_add(out, MeshKit.sphere_low(), gem, Vector3(0.0, 0.085, -0.022), Vector3(0.03, 0.03, 0.016), Vector3.ZERO, 1.2 + glow)
	if g >= 2:
		# Glowing rune inlays down both sides of the barrel.
		for side in [1.0, -1.0]:
			_add(out, MeshKit.box(), gem, Vector3(0.12 + length * 0.5, 0.1, side * 0.022), Vector3(length * 0.8, 0.008, 0.004), Vector3.ZERO, 1.4 + glow)
		_add(out, MeshKit.torus(), accent, Vector3(0.02, -0.04, 0.0), Vector3(0.05, 0.05, 0.05), Vector3(0, 0, 90))
	if g >= 3:
		# The top weapons: a glyph ring round the barrel and a winged muzzle crown.
		_add(out, MeshKit.torus(), gem, Vector3(0.12 + length * 0.62, 0.1, 0.0), Vector3(0.1, 0.1, 0.1), Vector3(0, 0, 90), 1.6 + glow)
		for side in [1.0, -1.0]:
			_add(out, MeshKit.prism(), accent, Vector3(0.1 + length, 0.12, side * 0.03), Vector3(0.05, 0.07, 0.008), Vector3(side * 25.0, 0, -60))
		_add(out, MeshKit.sphere_low(), gem, Vector3(-0.03, -0.1, 0.0), Vector3(0.03, 0.03, 0.03), Vector3.ZERO, 1.6 + glow)
	return out


## One pistol of [param look] (the same look in both hands).
static func build(look: String) -> Node3D:
	if ChaturGearArt.is_look(look):
		return ChaturGearArt.build(look)
	var top := Node3D.new()
	top.name = look
	var root := Node3D.new()
	root.name = "Pistol"
	root.scale = Vector3.ONE * SIZE
	top.add_child(root)
	var p := palette(look)
	for part in parts(p[0], p[1], p[2], p[3], grade(look)):
		var opts := {}
		if float(part[5]) > 0.0:
			opts["emission"] = float(part[5])
		var mi := MeshKit.part(root, part[0], MeshKit.toon(part[1], opts), part[2], part[3], part[4])
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	MeshMerge.merge(top, "pistol|" + look)
	return top


## The pistol's pieces into a StarGearArt builder (its solid and glow surfaces), at the held
## size: the Dragon God's pistols (DragonGearArt) coil their dragon round them.
static func into(b: Dictionary, metal: Color, accent: Color, gem: Color, g: int) -> void:
	for part in parts(metal, accent, gem, 1.0, g):
		StarGearArt._part(b, part[0], part[1], (part[2] as Vector3) * SIZE, (part[3] as Vector3) * SIZE, part[4], float(part[5]) > 0.0)


## Sits a built pistol's grip in the fist of the hand holding it: [param hand] the hand bone's
## root in the grip space (HeroVisual._hand_in_grip, written for a right hand), as the knuckle
## dusters are fitted (HandWraps.fit): the grip moves to the closed fist's centre. The
## barrel keeps its way (+X).
static func fit(item: Node3D, hand: Vector3, left: bool, kaykit := false) -> void:
	if hand == Vector3.ZERO:
		return
	var k := clampf(hand.length() / HandWraps.REF_HAND, 0.5, 3.0) * (HandWraps.KAYKIT_SIZE if kaykit else 1.0)
	var fist := hand + (HandWraps.KAYKIT_FIST if kaykit else HandWraps.CHIBI_FIST) * k
	# The left slot already sits in its fist along the barrel's axis (measured on every body):
	# only its height and depth move.
	if left:
		fist.x = 0.0
	# Every piece moves (merging leaves the mesh beside the emptied build node).
	for child in item.get_children():
		(child as Node3D).position = fist


## Every look of the ten tiers (icons, previews).
static func all_looks() -> Array[String]:
	var out: Array[String] = []
	for i in TIERS.size():
		out.append("%s_%d" % [KIND, i])
	return out
