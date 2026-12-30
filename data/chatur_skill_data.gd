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
	&"gunslinger": "อสนีบาตพิฆาตสวรรค์", &"archer": "ครุฑมรกตถล่มฟ้า", &"summoner": "อัญเชิญจิ้งจอกเก้าหาง",
	&"lunar": "จันทรเทวีจุติ", &"lancer": "วชิระอินทราพิโรธ", &"mage": "มหาเวทอนันตจักรวาล",
	&"assassin": "เคียวมัจจุราชเงา", &"bard": "คีตาคนธรรพ์สวรรค์", &"defender": "จตุโลกบาลผนึกฟ้า",
	&"darklord": "บัลลังก์พญายมราช", &"mechanic": "จักรวิษณุกรรม", &"parasol": "เมขลาล่อแก้ว",
}

const SCENES := {
	&"warrior": "ราชันเพลิงยักษ์ผงาดขึ้นหลังผู้ร่าย ดาบเพลิงโลกันตร์ร่วงจากฟ้า 3 ระลอก แล้วราชันปักดาบยักษ์ลงกลางผนึก",
	&"muaythai": "พยัคฆ์เพลิงยักษ์คำรามลงมา ตะปบเล็บเพลิง 3 ระลอก แล้วกระโจนทะยานกระแทกกลางผนึก",
	&"priest": "พรหมสี่หน้าปรากฏบนฟ้า รังสีศักดิ์สิทธิ์สาดลง 3 ระลอก แล้วบัวแก้วยักษ์บานระเบิดแสง",
	&"gunslinger": "เทพอสนีกางวงเวทสายฟ้า อสนีบาตฟาดลง 3 ระลอก แล้วยิงลำแสงสายฟ้ายักษ์ลงกลางผนึก",
	&"archer": "พญาครุฑมรกตยักษ์กางปีก ขนครุฑศรมรกตโปรยลง 3 ระลอก แล้วครุฑโฉบดิ่งลงกลางผนึก",
	&"summoner": "โคมไฟจิ้งจอกเก้าดวงเปิดประตูศาลแห่งแสง จิ้งจอกเก้าหางกระโจนลงกลางศัตรู แล้วอยู่สู้เคียงข้าง",
	&"lunar": "จันทรเทวียักษ์ลอยเหนือสนาม ใบมีดเสี้ยวจันทร์หมุนกวาด 3 ระลอก แล้วจันทร์เพ็ญดวงยักษ์ร่วงลงกลางผนึก",
	&"lancer": "เทพอินทราชูวชิระเหนือช้างเอราวัณ หอกสายฟ้าพุ่งลง 3 ระลอก แล้ววชิระยักษ์ฟาดลงกลางผนึก",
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
## multiplier, which of its two FX it carries (0 or 1)]. The shares add up to 1.
## (The Summoner's is a creature: its entry is the blow of the fox's landing alone, half of the
## whole; the rest comes over the minute it fights, FoxSummon.SHARE.)
const BEATS := {
	&"summoner": [[0.55, 0.5, 1]],
}
## What such a skill does, in its own words (desc).
const HOW := {
	&"summoner": "ไฟจิ้งจอกเก้าดวงเปิดประตูศาลข้างตัว จิ้งจอกเก้าหางตัวเดียวกับบอสโลกแต่ตัวเท่าคนกระโจนลงกลางศัตรู กระแทกศัตรูในรัศมี 8 ม. จากจุดที่ลง (สูงสุด 12 ตัว) ดาเมจ 50% ของพลังสกิล มึน 2 วิ เกราะแตก 25% นาน 8 วิ • แล้วอยู่สู้เคียงข้าง 60 วิ (มีได้ทีละ 1 ตัว) กัดศัตรูและใช้ท่าของบอสโลกสลับกัน 5 ท่า โดนได้ท่าละไม่เกิน 12 ตัว ท่าละ 4-6% ของพลังสกิล: กรงเล็บฉีกจันทร์ ฝนเพลิงจิ้งจอก เก้าหางฟาดพสุธา (ช้าลง 1.5 วิ) ปลุกวิญญาณจิ้งจอก ลำแสงเก้าหางล้างผลาญ • ก่อนจากไปร่ายจันทร์สีเลือดล้างภพใส่ศัตรูรอบตัว 35% ของพลังสกิล • ตัวโตขึ้นตามดาวสกิล สูงสุด 1.5 เท่า สู้กับผู้เล่นอื่นได้ และถูกโจมตีจนล้มก่อนเวลาได้",
}

const FX := {
	&"warrior": [{"burn": [0.3, 4.0]}, {"stun": 2.0, "shred": [0.3, 10.0]}],
	&"muaythai": [{"burn": [0.4, 4.0]}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"priest": [{"slow": 1.0}, {"stun": 1.5, "shred": [0.2, 8.0]}],
	&"gunslinger": [{"slow": 1.0}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"archer": [{"slow": 1.0}, {"stun": 1.5, "shred": [0.3, 10.0]}],
	&"summoner": [{"slow": 1.5}, {"stun": 2.0, "shred": [0.25, 8.0]}],
	&"lunar": [{"slow": 1.0}, {"stun": 2.5, "shred": [0.25, 8.0]}],
	&"lancer": [{"slow": 1.0}, {"stun": 1.5, "shred": [0.3, 10.0]}],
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
	"chatur_emerald_garuda": ["2ad04a", "f0ffe8", "063a14"], "chatur_naga_king": ["ff6e48", "fff3dc", "4a0e1c"],
	"chatur_moon_goddess": ["6ad0ff", "f4fbff", "10284a"], "chatur_indra_vajra": ["3a78ff", "f0f6ff", "0a1a5a"],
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
