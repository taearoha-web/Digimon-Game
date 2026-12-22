class_name GearUpgrade
extends RefCounted
## The blacksmith's tier upgrade (Game.upgrade_gear), the one place its rules are written
## down: the hero's own-class piece of the ladder (weapon, armour, helm, boots, ring or
## amulet) goes one step up the ladder of its slot,
##   ★50 → ★100 → ★150 → ★200 (StarProgression.TIERS, ชุดดาวอรุณพฤกษา → ... → สุริยคราส)
##   and the ★200 Eclipse piece → the class's ชุดประจำอาชีพ piece (DivineGearData) (STEPS);
##   the ★250 ชุดเซต piece (SetGearData) → the ★350 ชุดมังกรฟ้า piece (Star350Gear) → the
##   ★500 ชุดเทวาลัย piece (Star500Gear) (SET_STEPS). (The divine piece goes on to the
##   ★250 one at the forge's ผสมชุดเซต: SetGearData.recipe.)
## Every try costs its step's cost (purple / pink / chaos jewels, and on the set steps the
## isle's egg or แก่นเทวาลัย: cost_of), success or fail. The
## chance is BASE at +0 and rises evenly with the piece's + to a sure success at +SURE_PLUS
## (chance()); a ring or amulet is never enhanced (EnhanceFx.FIXED_SLOTS), so it always
## tries at BASE. A failed try leaves the piece exactly as it was; a success replaces it
## where it is (bag or worn) by the next tier's piece of the same slot, keeping its uid
## and lock but starting again at +0: the + is not carried up (the new piece is enhanced
## anew, so the next step's chance starts again at BASE). The grade carries over on the star steps: a legendary (purple) piece becomes
## the next tier's legendary piece, a mythic (red) one the next tier's mythic piece
## (StarProgression.item's mythic roll); a ชุดประจำอาชีพ piece and every set piece above it
## is always mythic. The world players upgrade the pieces they wear the same way (WorldGear).

## The step from each star tier: [from, to (a star tier, or DIVINE for ชุดประจำอาชีพ),
## the jewels a try costs].
const DIVINE := 0
const STEPS := [
	[50, 100, {"purple": 4, "pink": 4, "chaos": 4}],
	[100, 150, {"purple": 6, "pink": 6, "chaos": 6}],
	[150, 200, {"purple": 8, "pink": 8, "chaos": 8}],
	[200, DIVINE, {"purple": 10, "pink": 10, "chaos": 10}],
]
## The set rungs above the class set: [from, to, the jewels a try costs]; the ★250 → ★350
## step adds EGGS of the isle's egg (SkyIsleLoot.EGG, ไข่มังกรฟ้าเทพ: 0.5% a kill there, so
## two eggs a try are about 400 isle kills), the ★350 → ★500 step HEAVEN_CORES[slot] of
## แก่นเทวาลัย (Star500Gear.CORE): four fifths of the old ★500 craft's cores a try, so at
## +0 (20%) the cores a success costs are the old craft's at its 25%.
const S250 := 250
const S350 := 350
const S500 := 500
const SET_STEPS := [
	[S250, S350, {"purple": 12, "pink": 12, "chaos": 12}],
	[S350, S500, {"purple": 15, "pink": 15, "chaos": 15}],
]
const EGGS := 2
const HEAVEN_CORES := {"weapon": 24, "armor": 16, "helm": 16, "boots": 16, "ring": 12, "amulet": 12}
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


## The step a set piece of [param from] stars (S250 the ชุดเซต, S350 the ชุดมังกรฟ้า) in
## [param slot] takes ({} for none): {from, to, cost} with the step's egg / cores.
static func set_step_from(from: int, slot: String) -> Dictionary:
	for s in SET_STEPS:
		if int(s[0]) == from:
			var cost := (s[2] as Dictionary).duplicate()
			if from == S250:
				cost[SkyIsleLoot.EGG] = EGGS
			else:
				cost[Star500Gear.CORE] = int(HEAVEN_CORES.get(slot, 0))
			return {"from": from, "to": int(s[1]), "cost": cost}
	return {}


## The ladder tier of [param item]: its star tier for a star piece, 200 for a divine one,
## S250 / S350 / S500 for a set piece, 0 for anything else.
static func tier_of(item: Variant) -> int:
	if not item is Dictionary:
		return 0
	if Star500Gear.is_item(item):
		return S500
	if Star350Gear.is_item(item):
		return S350
	if SetGearData.is_item(item):
		return S250
	if StarGearData.is_star(item):
		return int((item as Dictionary).get("star_tier", 0))
	return 0


## The step [param item] takes ({} when it is no piece of the ladder that can go up).
static func step_of(item: Variant) -> Dictionary:
	if not item is Dictionary or DivineGearData.is_item(item):
		return {}
	var slot := String((item as Dictionary).get("slot", ""))
	if not SLOTS.has(slot):
		return {}
	if SetGearData.is_item(item):
		return set_step_from(S250, slot)
	if Star350Gear.is_item(item):
		return set_step_from(S350, slot)
	if not StarGearData.is_star(item):
		return {}
	return step_from(int((item as Dictionary).get("star_tier", 0)))


## The class [param item] belongs to on the ladder ("" for none).
static func class_of(item: Dictionary) -> String:
	if SetGearData.is_item(item):
		return SetGearData.item_class(item)
	if Star350Gear.is_item(item) or Star500Gear.is_item(item):
		return String(item.get("class", ""))
	return String(item.get("star_class", ""))


## The chance one try upgrades a piece at +[param plus]: 20% at +0, 100% from +15.
static func chance(plus: int) -> float:
	return clampf(BASE + float(maxi(plus, 0)) * (1.0 - BASE) / float(SURE_PLUS), 0.0, 1.0)


## Whether one try at [param odds] succeeds with [param roll] (0-1; a sure chance never misses).
static func hits(odds: float, roll: float) -> bool:
	return odds >= 1.0 or roll < odds


## The jewels one try on [param item] costs ({} for a piece that cannot go up).
static func cost_of(item: Variant) -> Dictionary:
	return step_of(item).get("cost", {})


## "เพชรม่วง 4 + เพชรชมพู 4 + เพชรชาออส 4" (+ "ไข่มังกรฟ้าเทพ 2" / "แก่นเทวาลัย 16").
static func cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id in cost:
		parts.append("%s %d" % [ItemData.JEWELS[id].name, int(cost[id])])
	return " + ".join(parts)


## The stars a hero needs to wear what a step makes (★ of the tier; ชุดประจำอาชีพ ★200,
## the ★350 / ★500 set pieces ★350 / ★500).
static func stars_for(step: Dictionary) -> int:
	return DivineGearData.STARS if int(step.get("to", -1)) == DIVINE else int(step.get("to", 0))


## Why [param item] is no piece a hero of [param cls] can upgrade ("" when it is).
static func piece_problem(item: Variant, cls: String) -> String:
	if not item is Dictionary or String((item as Dictionary).get("kind", "")) != "equip":
		return "เลือกชิ้นชุดดาว 50-200 ดาว ชุดเซต 250 ดาว หรือชุดมังกรฟ้า 350 ดาวของอาชีพตัวเอง"
	if DivineGearData.is_item(item):
		return "ชิ้นนี้เป็นชุดประจำอาชีพอยู่แล้ว (ต่อเป็นชุดเซต 250 ดาวได้ที่ปุ่มผสมชุดเซต)"
	if Star500Gear.is_item(item):
		return "ชิ้นนี้เป็นชุดเทวาลัย 500 ดาวแล้ว (ขั้นสูงสุดของการอัปเกรด · ตีบวกถึง +%d แล้วหลอมเป็น%sได้ในหน้าผสมชุดเซต)" % [ChaturGear.FORGE_PLUS, "ชุด" + ChaturGear.TAG]
	if ChaturGear.is_item(item):
		return "ชิ้นนี้เป็น%sแล้ว (ขั้นสูงสุด)" % ("ชุด" + ChaturGear.TAG)
	var set_piece := SetGearData.is_item(item) or Star350Gear.is_item(item)
	if not StarGearData.is_star(item) and not set_piece:
		return "อัปเกรดได้เฉพาะชุดดาว 50-200 ดาว ชุดเซต 250 ดาว และชุดมังกรฟ้า 350 ดาว"
	if not SLOTS.has(String(item.get("slot", ""))):
		return "ปีกอัปเกรดขั้นไม่ได้"
	if class_of(item) != cls or not StarGearData.CLASSES.has(cls):
		return "ใช้ได้เฉพาะชุดของอาชีพตัวเอง" if set_piece else "ใช้ได้เฉพาะชุดดาวของอาชีพตัวเอง"
	var step := step_of(item)
	if step.is_empty():
		return "อัปเกรดได้เฉพาะชุดดาว 50-200 ดาว ชุดเซต 250 ดาว และชุดมังกรฟ้า 350 ดาว"
	if int(step.to) == DIVINE and not DivineGearData.THEMES.has(cls):
		return "อาชีพนี้ไม่มีชุดประจำอาชีพ"
	return ""


static func can_upgrade(item: Variant, cls: String) -> bool:
	return piece_problem(item, cls) == ""


## What [param item]'s step makes, by name: "ชุดราชสีห์ผลึกคราม (100 ดาว)" / "ชุดประจำอาชีพ" /
## "ชุดมังกรฟ้าพายุเพลิง (350 ดาว)" / "ชุดเทวาลัยสุริยราชันย์ (500 ดาว)".
static func target_label(item: Dictionary) -> String:
	var step := step_of(item)
	if step.is_empty():
		return ""
	if int(step.to) == DIVINE:
		return "ชุดประจำอาชีพ"
	if int(step.to) == S350:
		return "%s (%d ดาว)" % [Star350Gear.set_label(class_of(item)), S350]
	if int(step.to) == S500:
		return "%s (%d ดาว)" % [Star500Gear.set_label(class_of(item)), S500]
	return "%s (%d ดาว)" % [StarGearData.set_label(String(item.get("star_class", "")), int(step.to)), int(step.to)]


## The piece [param old] (one that can go up) becomes: the next tier's piece of its slot
## and class (rolled on [param rng]; on a star step in [param old]'s own grade), with the
## old one's uid and lock, at +0 (the + does not carry over: the new piece is enhanced
## anew). {} for none.
static func upgraded(old: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var step := step_of(old)
	if step.is_empty():
		return {}
	var cls := StringName(class_of(old))
	var slot := String(old.get("slot", ""))
	var piece := {}
	if int(step.to) == S350:
		piece = Star350Gear.item(String(cls), slot)
	elif int(step.to) == S500:
		piece = Star500Gear.item(String(cls), slot)
	elif int(step.to) == DIVINE:
		piece = DivineGearData.item(cls, slot, rng)
	else:
		var grade := StarProgression.MYTHIC_RARITY if int(old.get("rarity", 0)) >= StarProgression.MYTHIC_RARITY else StarProgression.GEAR_RARITY
		piece = StarProgression.item(cls, int(step.to), slot, rng, grade)
	if piece.is_empty():
		return {}
	# The + is not carried up: the new piece starts at +0 and is enhanced anew.
	piece["plus"] = 0
	if old.has("uid"):
		piece["uid"] = old.uid
	if ItemData.is_locked(old):
		piece[ItemData.LOCK_KEY] = true
	return piece


## What [param old] would become, for the forge's preview (a fixed roll: the real one is
## rolled on success).
static func preview(old: Dictionary) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("gear_up|%s|%s|%d|%d" % [class_of(old), String(old.get("slot", "")), tier_of(old), int(old.get("rarity", 0))])
	return upgraded(old, rng)


## "โอกาส 20% ที่ +0 เพิ่มตาม + จนติดแน่นอนที่ +15", or for a ring / amulet (never raised)
## "โอกาส 20% ทุกครั้ง (แหวน/สร้อยตีบวกไม่ได้)".
static func odds_text(item: Dictionary) -> String:
	if not EnhanceFx.can_enhance(item):
		return "โอกาส %d%% ทุกครั้ง (แหวน/สร้อยตีบวกไม่ได้)" % int(round(BASE * 100.0))
	return "โอกาส %d%% ที่ +0 เพิ่มตาม + จนติดแน่นอนที่ +%d" % [int(round(BASE * 100.0)), SURE_PLUS]


## One line for help texts: "50→100 ดาว เพชรม่วง/ชมพู/ชาออส อย่างละ 4 · ... · 200 ดาว→ชุดประจำอาชีพ
## อย่างละ 10 · 250→350 ดาว อย่างละ 12 + ไข่มังกรฟ้าเทพ 2 · 350→500 ดาว อย่างละ 15 + แก่นเทวาลัย 12-24".
static func ladder_text() -> String:
	var parts: PackedStringArray = []
	for s in STEPS:
		var to := "ชุดประจำอาชีพ" if int(s[1]) == DIVINE else "%d ดาว" % int(s[1])
		parts.append("%d ดาว→%s อย่างละ %d" % [int(s[0]), to, int((s[2] as Dictionary).purple)])
	parts.append("%d→%d ดาว อย่างละ %d + %s %d" % [S250, S350, int(SET_STEPS[0][2].purple), String(ItemData.JEWELS[SkyIsleLoot.EGG].name), EGGS])
	parts.append("%d→%d ดาว อย่างละ %d + %s %d-%d" % [S350, S500, int(SET_STEPS[1][2].purple), String(ItemData.JEWELS[Star500Gear.CORE].name), int(HEAVEN_CORES.ring), int(HEAVEN_CORES.weapon)])
	return " · ".join(parts)
