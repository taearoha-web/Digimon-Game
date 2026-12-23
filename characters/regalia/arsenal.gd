class_name Arsenal
extends RefCounted
## The arms drawn for one weapon kind: res://characters/regalia/arms/<kind>_arms.gd, a script with
##   static func draw(b: Dictionary, p: Dictionary, rank: int, cls: String) -> void
## draws the held weapon of a rank (Regalia's ranks) into StarGearArt's builder, in
## WeaponKit's grip frame: the hand at the origin, the weapon along +Y, its face to +Z,
## in the raw size the star weapons use (SCALE turns it into the held size). Every weapon
## family's build() asks here first; a kind without a file keeps its old shapes.
const PATH := "res://characters/regalia/arms/%s_arms.gd"
const CLASS_OF := {"sword": "warrior", "shield": "warrior", "bow": "archer", "spear": "lancer", "staff": "mage", "wand": "priest", "book": "priest", "tome": "priest", "lantern": "summoner", "greatshield": "defender", "dagger": "assassin", "scepter": "darklord", "lute": "bard"}

static var _arts := {}


static func art(kind: String) -> Script:
	if not CLASS_OF.has(kind):
		return null
	if not _arts.has(kind):
		_arts[kind] = load(PATH % kind) if ResourceLoader.exists(PATH % kind) else null
	return _arts[kind]


## [kind, class, rank, palette] of a weapon look, [] for any other look.
static func parse(look: String) -> Array:
	var bits := look.split("_")
	match bits[0]:
		"star":
			if bits.size() >= 3 and CLASS_OF.has(bits[1]):
				var stars := int(bits[-1])
				return [bits[1], CLASS_OF[bits[1]], Regalia.STAR + StarGearData.index(stars), StarGearData.palette(stars)]
		"set", "sky":
			if bits.size() >= 3 and CLASS_OF.has(bits[1]):
				return [bits[1], bits[2], Regalia.SET if bits[0] == "set" else Regalia.SKY, SetGearArt._palette(bits[2], bits[0] == "sky")]
		"heaven":
			if bits.size() >= 3 and CLASS_OF.has(bits[1]):
				return [bits[1], bits[2], Regalia.HEAVEN, Star500GearArt.palette(bits[2])]
		"dragon":
			var d := DragonGearArt._bits(look)
			if CLASS_OF.has(d[0]):
				return [d[0], d[1], Regalia.DRAGON, DragonGearArt.palette(d[1])]
		"chatur":
			if bits.size() >= 3 and CLASS_OF.has(bits[1]):
				return [bits[1], bits[2], Regalia.CHATUR, ChaturGearArt.palette(bits[2])]
		_:
			if bits.size() == 2 and CLASS_OF.has(bits[0]) and bits[1].is_valid_int():
				var tier := clampi(int(bits[1]), 0, 9)
				return [bits[0], CLASS_OF[bits[0]], Regalia.PLAIN + tier, Regalia.plain_palette(tier)]
	return []


## The weapon of [param look], or null when its kind has no arms file (or the file's
## optional `static func draws(rank: int) -> bool` leaves that rank to the old shapes).
static func build(look: String) -> Node3D:
	var spec := parse(look)
	if spec.is_empty():
		return null
	var script := art(spec[0])
	if script == null or (script.has_method("draws") and not script.draws(spec[2])):
		return null
	var root := Node3D.new()
	root.name = look
	var key := "arms_%s_%s_%d" % [spec[0], spec[1], spec[2]]
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		b["motif"] = spec[1]
		script.draw(b, GearFinish.palette(spec[3]), spec[2], spec[1])
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	match String(spec[0]):
		"greatshield": root.scale = Vector3.ONE * 1.55
		"dagger": root.scale = Vector3.ONE * 0.62
		"lute": root.scale = Vector3.ONE * float(WeaponKit.MODELS.lute.scale) / 1.5
	root.set_meta("star_gear", true)
	root.set_meta("weapon_kind", spec[0])
	match int(spec[2]):
		Regalia.SET, Regalia.SKY:
			root.set_meta("set_gear", true)
		Regalia.HEAVEN:
			root.set_meta("set_gear", true)
			root.set_meta("star500", true)
		Regalia.CHATUR:
			root.set_meta("chatur", true)
			root.set_meta("chatur_style", 0)
		Regalia.DRAGON:
			root.set_meta("dragon_gear", true)
			var made := root.get_child(0) as MeshInstance3D
			if made.mesh.get_surface_count() > 1:
				made.set_surface_override_material(1, DragonGearArt.glow_material())
	return root
