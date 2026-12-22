class_name ChaturWeaponStyles

const NAMES := ["แบบเดิม", "ไททัน", "ราชศาสตรา", "พลังธาตุ"]

const DIVINE := {"warrior": "ChaturDivineWarrior", "gunslinger": "ChaturDivineGunslinger", "archer": "ChaturDivineArcher", "mage": "ChaturDivineMage", "assassin": "ChaturDivineAssassin", "bard": "ChaturDivineBard", "defender": "ChaturDivineDefender"}
const MELEE: Array[String] = ["sword", "spear", "dagger", "scepter", "wraps", "hammer", "greatshield", "shield"]


static func build(b: Dictionary, p: Dictionary, kind: String, cls: String, style: int) -> bool:
	if style == GOD:
		var god := god_script(cls)
		return god != null and bool(god.call("build", b, p, kind))
	if style >= 4:
		return _divine(b, p, kind, cls, style)
	var melee := kind in MELEE
	match style:
		1: return ChaturTitanMelee.build(b, p, kind, cls) if melee else ChaturTitanRanged.build(b, p, kind, cls)
		2: return ChaturRoyalMelee.build(b, p, kind, cls) if melee else ChaturRoyalRanged.build(b, p, kind, cls)
		3: return ChaturElementMelee.build(b, p, kind, cls) if melee else ChaturElementRanged.build(b, p, kind, cls)
	return false

const GOD := 7
static var _gods := {}


static func god_script(cls: String) -> Script:
	if not _gods.has(cls):
		var path := "res://characters/chatur_styles/god_%s.gd" % cls
		_gods[cls] = load(path) if ResourceLoader.exists(path) else null
	return _gods[cls]


static func _divine(b: Dictionary, p: Dictionary, kind: String, cls: String, style: int) -> bool:
	match cls:
		"warrior": return ChaturDivineWarrior.build(b, p, kind, style)
		"gunslinger": return ChaturDivineGunslinger.build(b, p, kind, style)
		"archer": return ChaturDivineArcher.build(b, p, kind, style)
		"mage": return ChaturDivineMage.build(b, p, kind, style)
		"assassin": return ChaturDivineAssassin.build(b, p, kind, style)
		"bard": return ChaturDivineBard.build(b, p, kind, style)
		"defender": return ChaturDivineDefender.build(b, p, kind, style)
	return false


static func style_name(cls: String, style: int) -> String:
	if style < NAMES.size():
		return NAMES[style]
	if style == GOD:
		var god := god_script(cls)
		return String(god.get("NAME")) if god != null else "แบบ 7"
	match cls:
		"warrior": return ChaturDivineWarrior.NAMES[style - 4]
		"gunslinger": return ChaturDivineGunslinger.NAMES[style - 4]
		"archer": return ChaturDivineArcher.NAMES[style - 4]
		"mage": return ChaturDivineMage.NAMES[style - 4]
		"assassin": return ChaturDivineAssassin.NAMES[style - 4]
		"bard": return ChaturDivineBard.NAMES[style - 4]
		"defender": return ChaturDivineDefender.NAMES[style - 4]
	return "แบบ %d" % style
