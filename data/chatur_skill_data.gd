class_name ChaturSkillData
extends RefCounted

const KEY := "chatur"
const STAR := 500

const CHATUR_TIER := 5
const FULL := 7

const MP := 480
const CD := 120.0
const REACH := 12.0

const WAVES := [0.7, 1.1, 1.5]
const FINALE_AT := 2.2
const WAVE := 0.12
const FINALE := 0.64
const MAX_FOES := 12

const LEAD := 1.0

const IDS := {
	&"warrior": "chatur_infernal_sovereign", &"muaythai": "chatur_kalpa_tiger", &"priest": "chatur_brahma_radiance",
	&"gunslinger": "chatur_thunderbolt", &"archer": "chatur_emerald_garuda", &"summoner": "chatur_naga_king",
	&"lunar": "chatur_moon_goddess", &"lancer": "chatur_indra_vajra", &"mage": "chatur_infinite_arcana",
	&"assassin": "chatur_shadow_reaper", &"bard": "chatur_gandharva", &"defender": "chatur_four_guardians",
	&"darklord": "chatur_lord_yama", &"mechanic": "chatur_vishvakarman", &"parasol": "chatur_mekhala",
}
const NAMES := {
	&"warrior": "ดาบราชันโลกันตร์", &"muaythai": "พยัคฆ์เพลิงล้างกัลป์", &"priest": "พรหมรังสีจตุรพักตร์",
	&"gunslinger": "อสนีบาตพิฆาตสวรรค์", &"archer": "ครุฑมรกตถล่มฟ้า", &"summoner": "นาคราชเจ็ดเศียร",
	&"lunar": "จันทรเทวีจุติ", &"lancer": "ร่างเทพสงครามสี่กร", &"mage": "มหาเวทอนันตจักรวาล",
	&"assassin": "เคียวมัจจุราชเงา", &"bard": "คีตาคนธรรพ์สวรรค์", &"defender": "จตุโลกบาลผนึกฟ้า",
	&"darklord": "บัลลังก์พญายมราช", &"mechanic": "จักรวิษณุกรรม", &"parasol": "เมขลาล่อแก้ว",
}

const SCENES := {
	&"warrior": "ราชันเพลิงยักษ์ผงาดขึ้นหลังผู้ร่าย ดาบเพลิงโลกันตร์ร่วงจากฟ้า 3 ระลอก แล้วราชันปักดาบยักษ์ลงกลางผนึก",
	&"muaythai": "พยัคฆ์เพลิงยักษ์คำรามลงมา ตะปบเล็บเพลิง 3 ระลอก แล้วกระโจนทะยานกระแทกกลางผนึก",
	&"priest": "พรหมสี่หน้าปรากฏบนฟ้า รังสีศักดิ์สิทธิ์สาดลง 3 ระลอก แล้วบัวแก้วยักษ์บานระเบิดแสง",
	&"gunslinger": "เทพอสนีกางวงเวทสายฟ้า อสนีบาตฟาดลง 3 ระลอก แล้วยิงลำแสงสายฟ้ายักษ์ลงกลางผนึก",
	&"archer": "พญาครุฑมรกตยักษ์กางปีก ขนครุฑศรมรกตโปรยลง 3 ระลอก แล้วครุฑโฉบดิ่งลงกลางผนึก",
	&"summoner": "นาคราชเจ็ดเศียรผุดจากวังวนสมุทร เศียรนาคฉกลง 3 ระลอก แล้วคลื่นยักษ์ถล่มทั้งผนึก",
	&"lunar": "จันทรเทวียักษ์ลอยเหนือสนาม ใบมีดเสี้ยวจันทร์หมุนกวาด 3 ระลอก แล้วจันทร์เพ็ญดวงยักษ์ร่วงลงกลางผนึก",
	&"lancer": "แปลงร่างเป็นเทพสงครามเกราะทองสี่กร แทงหอกไฟ น้ำแข็ง สายฟ้า และแสงสลับกัน แล้วแทงหอกทั้งสี่พร้อมกันส่งท้าย",
	&"mage": "วงเวทอนันต์ซ้อนกันหลายชั้น ลูกเวทธาตุถล่ม 3 ระลอก แล้วดาวเวทยักษ์ระเบิดเป็นซูเปอร์โนวา",
	&"assassin": "มัจจุราชเงายักษ์ยกเคียว เงาเคียวตัดผ่าน 3 ระลอก แล้วเคียวยักษ์ตวัดผ่าทั้งผนึก",
	&"bard": "เหล่าคนธรรพ์บรรเลงบนฟ้า วงคลื่นเสียงตัวโน้ตกระหน่ำ 3 ระลอก แล้วคอร์ดสวรรค์ระเบิดเป็นคลื่นใหญ่",
	&"defender": "ท้าวจตุโลกบาลทั้งสี่ยืนเฝ้าสี่ทิศ โล่ยักษ์ทุบลง 3 ระลอก แล้วโล่ทั้งสี่ประกบกดทับกลางผนึก",
	&"darklord": "พญายมราชผงาดจากประตูนรก โซ่นรกฟาดลง 3 ระลอก แล้วตราพิพากษายมโลกระเบิดทั้งผนึก",
	&"mechanic": "วิษณุกรรมหมุนจักรเทพยักษ์ เฟืองแสงพุ่งตัด 3 ระลอก แล้วจักรเทพทุบลงกลางผนึก",
	&"parasol": "นางมณีเมขลายักษ์ลอยเหนือสมุทรเมฆ ชูแก้ววิเศษส่องสายฟ้าสายรุ้งฟาดลง 3 ระลอก แล้วฉัตรแก้วยักษ์ร่วงลงกลางผนึก",
}

## A class whose skill has a shape of its own (ChaturUlt.stage_*: no seal, no four pillars, no
## three waves): its blows in order, [seconds after the release, share of the whole
## multiplier, which of its FX it carries (its place in FX)]. The shares add up to 1.
const BEATS := {
	# The stamp, twelve thrusts (fire, ice, lightning, light in turn), the last fourfold one
	# (chatur_indra_vajra.gd runs them by its own clock: a thrust waits for a foe in reach).
	&"lancer": [[0.8, 0.12, 0], [1.37, 0.04, 2], [2.03, 0.04, 3], [2.69, 0.04, 4], [3.35, 0.04, 5], [4.01, 0.04, 2], [4.67, 0.04, 3], [5.33, 0.04, 4],
		[5.99, 0.04, 5], [6.65, 0.04, 2], [7.31, 0.04, 3], [7.97, 0.04, 4], [8.63, 0.04, 5], [10.3, 0.4, 1]],
}
## What such a skill does, in its own words (desc).
const HOW := {
	&"lancer": "แปลงร่างเป็นเทพสงครามเกราะทองสี่กร ร่างสูงสามเท่าตัว ถือหอกสี่ธาตุ นาน 10 วิ • ลงสนามกระทืบพื้น ศัตรูในระยะ 6 เมตรโดน 12% ของพลังสกิล (มึน 0.8 วิ) • แทงหอกเองแทนการโจมตีปกติ ทุก 0.66 วิ เมื่อมีศัตรูในระยะ 8.5 เมตร สูงสุด 12 ครั้ง ครั้งละ 4% โดนทุกตัวตรงหน้า วนหอกไฟ (ติดไฟ 3 วิ) น้ำแข็ง (ช้าลง 1.5 วิ) สายฟ้า (กระโดดต่อไปหาตัวข้างเคียง) และแสง (เกราะแตก 20% นาน 6 วิ) เป้าหมายหลักโดนแรงตีปกติของช่วงนั้นรวมไปด้วย • ก่อนหมดเวลาแทงหอกทั้งสี่พร้อมกัน ศัตรูรอบตัว 12 เมตรโดน 40% (มึน 1.5 วิ เกราะแตก 30% นาน 10 วิ) • แต่ละครั้งโดนศัตรูสูงสุด 12 ตัว ระหว่างแปลงร่างใช้สกิลอื่นและยาได้ แต่ขี่สัตว์ไม่ได้",
}

const FX := {
	&"warrior": [{"burn": [0.3, 4.0]}, {"stun": 2.0, "shred": [0.3, 10.0]}],
	&"muaythai": [{"burn": [0.4, 4.0]}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"priest": [{"slow": 1.0}, {"stun": 1.5, "shred": [0.2, 8.0]}],
	&"gunslinger": [{"slow": 1.0}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"archer": [{"slow": 1.0}, {"stun": 1.5, "shred": [0.3, 10.0]}],
	&"summoner": [{"slow": 1.5}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"lunar": [{"slow": 1.0}, {"stun": 2.5, "shred": [0.25, 8.0]}],
	# The lancer: the stamp, the last thrust, then the four spears.
	&"lancer": [{"stun": 0.8}, {"stun": 1.5, "shred": [0.3, 10.0]}, {"burn": [0.3, 3.0]}, {"slow": 1.5}, {}, {"shred": [0.2, 6.0]}],
	&"mage": [{"burn": [0.3, 3.0], "slow": 1.0}, {"stun": 1.5, "shred": [0.25, 8.0]}],
	&"assassin": [{"burn": [0.4, 6.0]}, {"stun": 1.5, "shred": [0.35, 10.0]}],
	&"bard": [{"slow": 1.5}, {"stun": 2.5, "shred": [0.2, 8.0]}],
	&"defender": [{"slow": 1.0}, {"stun": 2.5, "taunt": 5.0}],
	&"darklord": [{"burn": [0.5, 6.0]}, {"stun": 1.5, "shred": [0.3, 10.0]}],
	&"mechanic": [{"burn": [0.4, 6.0]}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"parasol": [{"slow": 1.0}, {"stun": 2.0, "shred": [0.25, 8.0]}],
}

const COLORS := {
	"chatur_infernal_sovereign": ["ff2a40", "fff0c8", "3a0610"], "chatur_kalpa_tiger": ["ff8a1a", "fff2c0", "4a1606"],
	"chatur_brahma_radiance": ["ffd93d", "ffffff", "6a4a10"], "chatur_thunderbolt": ["b0ff2a", "f8ffe0", "1a3a08"],
	"chatur_emerald_garuda": ["2ad04a", "f0ffe8", "063a14"], "chatur_naga_king": ["1ab8a6", "e8fffb", "04302c"],
	"chatur_moon_goddess": ["6ad0ff", "f4fbff", "10284a"], "chatur_indra_vajra": ["ffc02e", "fff8dc", "14246e"],
	"chatur_infinite_arcana": ["9a48ff", "f6eeff", "1e0a4a"], "chatur_shadow_reaper": ["e02aa0", "ffe6f6", "24041c"],
	"chatur_gandharva": ["ffa8e0", "fff8fc", "5a1a4a"], "chatur_four_guardians": ["a8d8ff", "ffffff", "1a3060"],
	"chatur_lord_yama": ["d0183a", "ffb8b0", "140208"], "chatur_vishvakarman": ["ffb43c", "fff4d8", "3a2008"],
	"chatur_mekhala": ["5affc8", "f4fffa", "06363a"],
}

static var _pools := {}


static func pool(cls: StringName) -> Array:
	if _pools.has(cls):
		return _pools[cls]
	var out: Array = []
	if not IDS.has(cls):
		return out
	var star_pool := StarSkillData.pool(cls)
	var god: Dictionary = star_pool[star_pool.size() - 1]
	var id: String = IDS[cls]
	var skill := god.duplicate(true)
	skill.erase("dash")
	skill.merge({"id": id, "name": NAMES[cls], "desc": desc(cls), "star": STAR, "ascend": true, KEY: true,
		"mp": MP, "cd": CD, "mult": SkillLadder.great(cls, SkillLadder.CHATUR), SkillLadder.PVP_KEY: SkillLadder.pvp(cls, SkillLadder.CHATUR), "shape": "burst", "radius": REACH, "range": REACH,
		"art": String(AscendSkillData.GOD_OF.get(cls, god.get("id", ""))), "icon": "star", "color": Color(COLORS[id][0]),
		"fx": (FX[cls][1] as Dictionary).duplicate(true)}, true)
	out.append(skill)
	_pools[cls] = out
	return out


## The blows of a class's skill (BEATS; without an entry the seal's three waves and finale).
static func beats(cls: StringName) -> Array:
	if BEATS.has(cls):
		return BEATS[cls]
	var out := WAVES.map(func(at): return [at, WAVE, 0])
	out.append([FINALE_AT, FINALE, 1])
	return out


## Seconds from the release to the last blow.
static func ends_at(cls: StringName) -> float:
	return float(beats(cls).back()[0])


static func desc(cls: StringName) -> String:
	if HOW.has(cls):
		return "สกิลจตุรเทพ (ใช้ได้เมื่อสวมชุดจตุรเทพของอาชีพตัวเองครบ %d ชิ้น) • %s" % [FULL, HOW[cls]]
	var fx: Array = FX[cls]
	return "สกิลจตุรเทพ (ใช้ได้เมื่อสวมชุดจตุรเทพของอาชีพตัวเองครบ %d ชิ้น) • ผนึกมณฑลจตุรเทพกางรัศมี %d เมตรรอบตัว เสาเทพทั้งสี่ทิศปักลง %s · ศัตรูในผนึกโดน 3 ระลอก ระลอกละ %d%% (%s) ระลอกสุดท้าย %d%% ของพลังสกิล (%s) ศัตรูสูงสุด %d ตัว" % [
		FULL, int(REACH), SCENES[cls], int(round(WAVE * 100.0)), fx_text(fx[0]), int(round(FINALE * 100.0)), fx_text(fx[1]), MAX_FOES]


static func fx_text(fx: Dictionary) -> String:
	var parts: Array[String] = []
	if fx.has("stun"):
		parts.append("มึน %s วิ" % _num(float(fx.stun)))
	if fx.has("taunt"):
		parts.append("ศัตรูหันมาโจมตีคุณ %s วิ" % _num(float(fx.taunt)))
	if fx.has("shred"):
		parts.append("เกราะแตก %d%% นาน %s วิ" % [int(round(float(fx.shred[0]) * 100.0)), _num(float(fx.shred[1]))])
	if fx.has("burn"):
		parts.append("ติดไฟ %s วิ" % _num(float(fx.burn[1])))
	if fx.has("slow"):
		parts.append("ช้าลง %s วิ" % _num(float(fx.slow)))
	return " ".join(parts)


static func _num(v: float) -> String:
	return str(int(v)) if is_equal_approx(v, roundf(v)) else "%.1f" % v


static func is_chatur(skill: Dictionary) -> bool:
	return bool(skill.get(KEY, false))


static func wears_full(profile: Dictionary) -> bool:
	return worn(profile) >= FULL


static func worn(profile: Dictionary) -> int:
	return ChaturGear.worn_count(profile.get("equip", {}), String(profile.get("class", "")))


static func id_of(cls: StringName) -> String:
	return String(IDS.get(cls, ""))


static func script_path(id: String) -> String:
	return "res://combat/chatur_ult/%s.gd" % id


static func all_ids() -> Array:
	return IDS.values()


static func class_of(id: String) -> StringName:
	for cls in IDS:
		if IDS[cls] == id:
			return cls
	return &""
