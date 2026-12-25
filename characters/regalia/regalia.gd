class_name Regalia
extends RefCounted
## The outfits cut for one class: res://characters/regalia/<class>_regalia.gd, a script with
##   static func draw(b: Dictionary, part: String, p: Dictionary, rank: int, side: float) -> void
## draws one worn piece (chest, pauldron, belt, helm, boots, ring, amulet) into
## StarGearArt's builder, in ChibiGear's bone frames, with the family's palette [param p].
## The gear families ask here first and keep their old shapes for a class without a file.
## Ranks, each grander than the last: the plain tiers, then STAR (★50, 100, 150, 200),
## DIVINE, SET (★250), SKY (★350), HEAVEN (★500), CHATUR.
const PLAIN := 10  ## + the gear tier, 0-9
const STAR := 0    ## + StarGearData.index, 0-3
const SET := 4
const SKY := 5
const HEAVEN := 6
const CHATUR := 7
const DIVINE := 8
const DRAGON := 9  ## weapons only

const PATH := "res://characters/regalia/%s_regalia.gd"

static var _arts := {}


static func art(cls: String) -> Script:
	if not _arts.has(cls):
		_arts[cls] = load(PATH % cls) if ResourceLoader.exists(PATH % cls) else null
	return _arts[cls]


static func wears(cls: String) -> bool:
	return art(cls) != null


static func draw(b: Dictionary, cls: String, part: String, p: Dictionary, rank: int, side := 1.0) -> void:
	b["motif"] = cls
	if SlimFit.takes(part):
		b["worn"] = part
		b["side"] = side
	art(cls).draw(b, part, GearFinish.palette(p), rank, side)


## 0..1 up the whole ladder, for shapes that simply grow with it.
static func height(rank: int) -> float:
	if rank >= PLAIN:
		return 0.032 * (rank - PLAIN)
	return [0.36, 0.44, 0.52, 0.6, 0.72, 0.8, 0.9, 1.0, 0.64, 0.76][rank]


## The palette of a plain tier (Lv.1-100).
static func plain_palette(tier: int) -> Dictionary:
	var t := clampi(tier, 0, GearKit.MAX_TIER)
	var metal: Color = GearKit.TIERS_METAL[t]
	return {"metal": metal, "edge": metal.lightened(0.4), "cloth": ChibiGear.cloth(t), "gem": GearKit.GEMS[t], "dark": ChibiGear.cloth(t).darkened(0.45)}


## A plain or divine piece as a node (the star families build theirs in armor_piece).
static func piece(cls: String, part: String, p: Dictionary, rank: int, side := 1.0) -> Node3D:
	var key := "regalia_%s_%s_%d_%d" % [cls, part, rank, int(side)]
	var root := Node3D.new()
	root.name = "Regalia_" + part
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		draw(b, cls, part, p, rank, side)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	return root
