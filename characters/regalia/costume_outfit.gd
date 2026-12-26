class_name CostumeOutfit
extends RefCounted
## The outfit a reward-shop costume is: worn, it is seen INSTEAD of the armour, helm, boots
## and amulet (whose power stays), so a costume always looks as it was designed, over any
## gear. The weapon and the wings stay in sight. One script a costume,
## res://characters/regalia/costumes/<id>_costume.gd:
##   const PALETTE := {"metal", "edge", "cloth", "gem", "dark", ... any more colours}
##   const PARTS := ["chest", "belt", "pauldron", "helm", "boots", "shoe", "back"]
##   const MOTIF := "..."          (GearFinish's embroidery; "" plain)
##   static func draw(b: Dictionary, part: String, p: Dictionary, side: float) -> void
## draws one worn piece into StarGearArt's builder, in ChibiGear's bone frames, with the
## same kits as the class outfits (Regalia). "back" is worn only without wings or a cape.
## What sways (tails, long capes, ribbons) and the drifting motes are CostumeArt's.
const PATH := "res://characters/regalia/costumes/%s_costume.gd"
## The villagers' outfits (Npc) are worn the same way: costume id "npc_<role>", one script a
## villager, res://characters/npc/<role>.gd. Beside PALETTE, PARTS, MOTIF and draw it has
##   const LOOK := {"gender": 0, "body": 1, "npc_paint": {"skin_tone": Color, "hair_tint": Color, "eye_tint": Color}}
##   const CLOTH := {"cloth": Color, "sheen": 0.2, "glow": Color}   (the body's own clothes)
##   const SIZE := 1.0       (a child .8, a giant 1.15)
##   const IDLE := "Idle"    (the clip it stands in)
## and may use the parts "held_r" and "held_l": what the hands hold.
const NPC := "npc_"
const NPC_PATH := "res://characters/npc/%s.gd"
const BONES := {"chest": ["Chest"], "belt": ["Hips"], "helm": ["Head"], "back": ["Chest"],
	"pauldron": ["LeftUpperArm", "RightUpperArm"], "boots": ["LeftLowerLeg", "RightLowerLeg"], "shoe": ["LeftFoot", "RightFoot"],
	"held_r": ["RightHand"], "held_l": ["LeftHand"]}

static var _arts := {}


static func art(id: String) -> Script:
	if not _arts.has(id):
		var path := NPC_PATH % id.trim_prefix(NPC) if id.begins_with(NPC) else PATH % id
		_arts[id] = load(path) if id != "" and ResourceLoader.exists(path) else null
	return _arts[id]


static func has(id: String) -> bool:
	return art(id) != null


## The palette of costume [param id] ({} for one without an outfit).
static func palette(id: String) -> Dictionary:
	return art(id).PALETTE if has(id) else {}


## [[bone, part, side], ...] of the [param wanted] parts this costume has.
static func mounts(id: String, wanted: Array) -> Array:
	var out := []
	for part in wanted:
		if part in art(id).PARTS:
			for bone in BONES[part]:
				out.append([bone, part, -1.0 if String(bone).begins_with("Right") else 1.0])
	return out


static func piece(id: String, part: String, side := 1.0) -> Node3D:
	var key := "garb_%s_%s_%d" % [id, part, int(side)]
	var root := Node3D.new()
	root.name = "Garb_" + part
	if not StarGearArt._cache.has(key):
		var b := StarGearArt._builder()
		b["motif"] = art(id).MOTIF
		if SlimFit.takes(part):
			b["worn"] = part
			b["side"] = side
		art(id).draw(b, part, GearFinish.palette(art(id).PALETTE), side)
		StarGearArt._store(key, b)
	StarGearArt._attach(root, key)
	return root


## The first-time builds of a costume, one a step (HeroVisual.dress_ahead).
static func ahead(id: String, winged: bool) -> Array[Callable]:
	var out: Array[Callable] = []
	if has(id):
		for m in mounts(id, ["chest", "belt", "pauldron", "helm", "boots", "shoe"] + ([] if winged else ["back"])):
			out.append(func() -> Variant: return piece(id, m[1], m[2]))
	return out
