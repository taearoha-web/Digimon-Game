class_name GearUpgrade
extends RefCounted
## The blacksmith's tier upgrade (Game.upgrade_gear), the one place its rules are written
## down: the hero's own-class star piece (StarProgression.item: weapon, armour, helm, boots,
## ring or amulet) goes one step up the ladder of its slot,
##   ★50 → ★100 → ★150 → ★200 (StarProgression.TIERS, ชุดดาวอรุณพฤกษา → ... → สุริยคราส)
##   and the ★200 Eclipse piece → the class's ชุดประจำอาชีพ piece (DivineGearData).
## Every try costs its step's STEPS cost (purple / pink / chaos jewels), success or fail. The
## chance is BASE at +0 and rises evenly with the piece's + to a sure success at +SURE_PLUS
## (chance()); a ring or amulet is never enhanced (EnhanceFx.FIXED_SLOTS), so it always
## tries at BASE. A failed try leaves the piece exactly as it was; a success replaces it
## where it is (bag or worn) by the next tier's piece of the same slot, keeping its uid, +
## and lock. The grade carries over on the star steps: a legendary (purple) piece becomes
## the next tier's legendary piece, a mythic (red) one the next tier's mythic piece
## (StarProgression.item's mythic roll); a ชุดประจำอาชีพ piece is always mythic. The world
## players upgrade the pieces they wear the same way (WorldGear).

## The step from each star tier: [from, to (a star tier, or DIVINE for ชุดประจำอาชีพ),
## the jewels a try costs].
const DIVINE := 0
const STEPS := [
	[50, 100, {"purple": 4, "pink": 4, "chaos": 4}],
	[100, 150, {"purple": 6, "pink": 6, "chaos": 6}],
	[150, 200, {"purple": 8, "pink": 8, "chaos": 8}],
	[200, DIVINE, {"purple": 10, "pink": 10, "chaos": 10}],
]
const BASE := 0.2
const SURE_PLUS := 15
## The slots that go up the ladder (wings have no tiers to climb).
const SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet"]


## The step a piece of star tier [param from] takes ({} for none): {from, to, cost}.
static func step_from(from: int) -> Dictionary:
	for s in STEPS:
		if int(s[0]) == from:
			return {"from": int(s[0]), "to": int(s[1]), "cost": (s[2] as Dictionary).duplicate()}
	return {}


## The step [param item] takes ({} when it is no piece of the ladder).
static func step_of(item: Variant) -> Dictionary:
	if not item is Dictionary or DivineGearData.is_item(item) or not StarGearData.is_star(item):
		return {}
	if not SLOTS.has(String((item as Dictionary).get("slot", ""))):
		return {}
	return step_from(int((item as Dictionary).get("star_tier", 0)))


## The chance one try upgrades a piece at +[param plus]: 20% at +0, 100% from +15.
static func chance(plus: int) -> float:
	return clampf(BASE + float(maxi(plus, 0)) * (1.0 - BASE) / float(SURE_PLUS), 0.0, 1.0)


## Whether one try at [param odds] succeeds with [param roll] (0-1; a sure chance never misses).
static func hits(odds: float, roll: float) -> bool:
	return odds >= 1.0 or roll < odds


## The jewels one try on [param item] costs ({} for a piece that cannot go up).
static func cost_of(item: Variant) -> Dictionary:
	return step_of(item).get("cost", {})


## "เพชรม่วง 4 + เพชรชมพู 4 + เพชรชาออส 4".
static func cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id in cost:
		parts.append("%s %d" % [ItemData.JEWELS[id].name, int(cost[id])])
	return " + ".join(parts)


## The stars a hero needs to wear what a step makes (★ of the tier; ชุดประจำอาชีพ ★200).
static func stars_for(step: Dictionary) -> int:
	return DivineGearData.STARS if int(step.get("to", -1)) == DIVINE else int(step.get("to", 0))


## Why [param item] is no piece a hero of [param cls] can upgrade ("" when it is).
static func piece_problem(item: Variant, cls: String) -> String:
	if not item is Dictionary or String((item as Dictionary).get("kind", "")) != "equip":
		return "เลือกชิ้นชุดดาว 50-200 ดาวของอาชีพตัวเอง"
	if DivineGearData.is_item(item):
		return "ชิ้นนี้เป็นชุดประจำอาชีพอยู่แล้ว (ขั้นสูงสุดของการอัปเกรด)"
	if not StarGearData.is_star(item):
		return "อัปเกรดได้เฉพาะชุดดาว 50-200 ดาว"
	if not SLOTS.has(String(item.get("slot", ""))):
		return "ปีกอัปเกรดขั้นไม่ได้"
	if String(item.get("star_class", "")) != cls or not StarGearData.CLASSES.has(cls):
		return "ใช้ได้เฉพาะชุดดาวของอาชีพตัวเอง"
	var step := step_of(item)
	if step.is_empty():
		return "อัปเกรดได้เฉพาะชุดดาว 50-200 ดาว"
	if int(step.to) == DIVINE and not DivineGearData.THEMES.has(cls):
		return "อาชีพนี้ไม่มีชุดประจำอาชีพ"
	return ""


static func can_upgrade(item: Variant, cls: String) -> bool:
	return piece_problem(item, cls) == ""


## What [param item]'s step makes, by name: "ชุดราชสีห์ผลึกคราม (100 ดาว)" / "ชุดประจำอาชีพ".
static func target_label(item: Dictionary) -> String:
	var step := step_of(item)
	if step.is_empty():
		return ""
	if int(step.to) == DIVINE:
		return "ชุดประจำอาชีพ"
	return "%s (%d ดาว)" % [StarGearData.set_label(String(item.get("star_class", "")), int(step.to)), int(step.to)]


## The piece [param old] (one that can go up) becomes: the next tier's piece of its slot
## and class (rolled on [param rng]; on a star step in [param old]'s own grade), with the
## old one's uid, + and lock, priced as the forge prices a + (12% a grade). {} for none.
static func upgraded(old: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var step := step_of(old)
	if step.is_empty():
		return {}
	var cls := StringName(String(old.get("star_class", "")))
	var slot := String(old.get("slot", ""))
	var piece := {}
	if int(step.to) == DIVINE:
		piece = DivineGearData.item(cls, slot, rng)
	else:
		var grade := StarProgression.MYTHIC_RARITY if int(old.get("rarity", 0)) >= StarProgression.MYTHIC_RARITY else StarProgression.GEAR_RARITY
		piece = StarProgression.item(cls, int(step.to), slot, rng, grade)
	if piece.is_empty():
		return {}
	# Rings and amulets are never enhanced: they stay at +0.
	var plus := clampi(int(old.get("plus", 0)), 0, ItemData.MAX_PLUS) if EnhanceFx.can_enhance(piece) else 0
	piece["plus"] = plus
	for k in plus:
		piece["price"] = int(int(piece.price) * 1.12)
	if old.has("uid"):
		piece["uid"] = old.uid
	if ItemData.is_locked(old):
		piece[ItemData.LOCK_KEY] = true
	return piece


## What [param old] would become, for the forge's preview (a fixed roll: the real one is
## rolled on success).
static func preview(old: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("gear_up|%s|%s|%d|%d" % [String(old.get("star_class", "")), String(old.get("slot", "")), int(old.get("star_tier", 0)), int(old.get("rarity", 0))])
	return upgraded(old, rng)


## "โอกาส 20% ที่ +0 เพิ่มตาม + จนติดแน่นอนที่ +15", or for a ring / amulet (never raised)
## "โอกาส 20% ทุกครั้ง (แหวน/สร้อยตีบวกไม่ได้)".
static func odds_text(item: Dictionary) -> String:
	if not EnhanceFx.can_enhance(item):
		return "โอกาส %d%% ทุกครั้ง (แหวน/สร้อยตีบวกไม่ได้)" % int(round(BASE * 100.0))
	return "โอกาส %d%% ที่ +0 เพิ่มตาม + จนติดแน่นอนที่ +%d" % [int(round(BASE * 100.0)), SURE_PLUS]


## One line for help texts: "50→100 ดาว เพชรม่วง/ชมพู/ชาออส อย่างละ 4 · ... · 200 ดาว→ชุดประจำอาชีพ อย่างละ 10".
static func ladder_text() -> String:
	var parts: PackedStringArray = []
	for s in STEPS:
		var to := "ชุดประจำอาชีพ" if int(s[1]) == DIVINE else "%d ดาว" % int(s[1])
		parts.append("%d ดาว→%s อย่างละ %d" % [int(s[0]), to, int((s[2] as Dictionary).purple)])
	return " · ".join(parts)
