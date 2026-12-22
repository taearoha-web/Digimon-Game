class_name TwinPistols
extends RefCounted
## The gunslinger's twin pistols (ปืนคู่): one held in each hand (HeroVisual holds the same
## look in both). Built in code into one mesh per look (no downloaded models): the shapes and
## how they climb the tiers are PistolArms (characters/regalia/arms/pistol_arms.gd), the
## colours are here.
## Every look kind is handled here so the weapon reads the same whoever draws it:
##   pistol_<0-9>                   the ten gear tiers (ItemData)
##   star_pistol_<50..200>          star gear (StarGearData)
##   set_pistol_gunslinger          the 250-star class set (SetGearData)
##   sky_pistol_gunslinger          the 350-star class set (Star350Gear, its sky tint)
##   divine_pistol_gunslinger_200   the divine weapon (DivineGearData)
##   dragon_pistol_gunslinger       the Dragon God weapon (DragonGearData)
##   heaven_pistol_gunslinger       the ★500 heaven weapon (Star500Gear)
##   chatur_pistol_gunslinger       the Chatur weapon (ChaturGear)
## Model convention (WeaponGrip.mount "pistol" is the identity, like the knuckle dusters):
## the grip at the origin with its handle along Y (the thumb side, where the frame sits,
## +Y), the barrel pointing +X (the way a fist's knuckles face, HandWraps), the sights up.

const KIND := "pistol"
const Arms := preload("res://characters/regalia/arms/pistol_arms.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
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
	if look.begins_with("chatur_"):
		return [Cuts.GOLD, ChaturGear.color_of("gunslinger"), ChaturGear.color_of("gunslinger"), 1.8]
	var tier := tier_of(look)
	var row: Array = TIERS[tier]
	return [row[0], row[1], row[2], 0.5 if tier >= 3 else 0.25]


## The colours of a look for PistolArms: metal, edge, body (barrel and frame), grip, blade,
## wing, gem and glow, from its palette and its rank.
static func tones(look: String) -> Dictionary:
	var p := palette(look)
	var metal: Color = p[0]
	var accent: Color = p[1]
	var gem: Color = p[2]
	var out := {"metal": metal, "edge": metal.lightened(0.55), "body": metal.darkened(0.12), "grip": accent, "blade": metal.lightened(0.2), "wing": accent.lightened(0.15), "gem": gem, "glow": gem}
	match rank(look):
		0, 1, 2, 3:
			out.body = accent.darkened(0.1)
			out.grip = accent.darkened(0.4)
			out.wing = gem.lerp(accent, 0.4)
		Regalia.DIVINE:
			out.metal = Color("f0c24a")
			out.body = Color("f8fbff")
			out.grip = Color("24406a")
			out.wing = Color("ffffff")
		Regalia.SET:
			out.body = accent.lightened(0.06)
			out.grip = accent.darkened(0.3)
			out.wing = gem.darkened(0.25)
		Regalia.SKY:
			out.body = Color("f4fbff")
			out.grip = Color("2f6aa8")
			out.wing = Color("8fe3ff")
		Regalia.DRAGON:
			out.body = Color("16705c")
			out.wing = Color("2fc79a")
		Regalia.HEAVEN:
			out.body = Color("fffaf0")
			out.grip = Color("1f7a70")
			out.wing = Color("3fd6c0")
		Regalia.CHATUR:
			out.body = Color("222a34")
			out.grip = Color("161b22")
			out.wing = Color("86d818")
			out.blade = Color("d8ff9a")
		_:
			if tier_of(look) in [3, 4, 6, 8, 9]:
				out.body = accent.lightened(0.05)
	return out


static func tier_of(look: String) -> int:
	return clampi(int(look.rsplit("_", true, 1)[-1]), 0, TIERS.size() - 1)


## Regalia's rank of a look.
static func rank(look: String) -> int:
	match look.get_slice("_", 0):
		"star": return Regalia.STAR + StarGearData.index(StarGearData.stars_from_look(look))
		"divine": return Regalia.DIVINE
		"set": return Regalia.SET
		"sky": return Regalia.SKY
		"dragon": return Regalia.DRAGON
		"heaven": return Regalia.HEAVEN
		"chatur": return Regalia.CHATUR
	return Regalia.PLAIN + tier_of(look)


## One pistol of [param look] (the same look in both hands): one mesh, a solid and a glow
## surface.
static func build(look: String) -> Node3D:
	var top := Node3D.new()
	top.name = look
	var key := "pistol|" + look
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		into(b, look)
		StarGearArt._store(key, b)
	StarGearArt._attach(top, key)
	return top


## The pistol of [param look] into a StarGearArt builder, at the held size: the Dragon
## God's pistols (DragonGearArt) coil their dragon round them.
static func into(b: Dictionary, look: String) -> void:
	var r := rank(look)
	Arms.draw(b, tones(look), Cuts.grade(r), r)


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
