extends RefCounted
## Gunslinger (นักแม่นปืน, "มือปืนมนตรา"): its 8 skill lines (see "Skill lines" in
## data/class_data.gd). A magic damage class (main stat INT: it fights with magic attack
## and sapphires, HeroStats.magic_class) who fires rune rounds from twin pistols. Apart
## from the archer (physical arrows, crit) and the mage (great elemental areas), its kit
## turns on the Rune Chamber (combat/rune_chamber.gd), which reads these fx keys:
##   rune         every loaded rune round the cast spends adds this share to its
##                multiplier (a cast spends the whole chamber, up to 6 rounds)
##   rune_bounce  each round spent adds this many ricochets (chain) / half as many shots (fan)
##   load         rounds loaded at once (the draw buffs fill the chamber)
##   execute      [below, bonus]: +bonus damage on a target under that share of its HP
## Every stage keeps its line's identity (rail, ricochet, spin, glyph rain, kata, draw,
## bullet time, the six rounds).

## [single-target, area] damage factors (ClassData.skill_tune) of the stages available
## at Lv.1-35 / Lv.36-75 / Lv.76-100 (and the star skills: the fourth pair). Set with
## tests/tools/class_dps_probe.tscn (probe_gunslinger) to the damage band (0.85-1.15 of
## M, the median of the eight damage classes, ClassData.TUNE) at Lv.60, ★200, ★300 and
## ★500, single and pack. Measured 1 Dec 2026 (60 s a stage; M from the same runs: Lv.60
## swamp 5867 / 11678, ★200 91135 / 186743, ★300 210951 / 557434, ★500 429961 / 1298801),
## gunslinger single / pack x M:
##   Lv.60 1.04 / 0.95   ★200 1.05 / 0.94   ★300 1.10 / 0.94   ★500 1.14 / 1.00
## (the god skill's StarSkillData.GOD_MULT 56, the ultimate's AscendSkillData.ULT_TUNE 0.7: its
## floor, and the ★500 buff's twin round 0.1 are the ★300 / ★500 levers).
const TUNE := [[0.6, 0.75], [0.5, 0.75], [0.95, 0.62], [1.05, 1.12]]

## The 8 lines in bar order, each its stage ids, first stage first.
const LINES := [
	["rune_shot", "rune_railshot", "astral_railgun"],  # single, the rail pierces
	["ricochet_shot", "ricochet_storm", "infinite_ricochet"],  # chain, rounds add ricochets
	["twin_spin", "barrage_waltz", "cyclone_requiem"],  # spinning twin-gun barrage
	["glyph_rain", "glyph_downpour", "triple_glyph"],  # bullet rain from glyph circles
	["gun_kata", "phantom_kata"],  # gun-kata dash through the pack (fan)
	["quick_draw", "deadeye_focus", "gunslinger_soul"],  # draw buff, fills the chamber
	["time_mark", "bullet_time_execution"],  # bullet time: mark, then execute
	["six_rune_judgment", "revolver_apocalypse"],  # ultimate: all six rounds
]

const OLD_IDS := {}

## The 3 passives: always on once the level is reached, +bonus per star (atk, def,
## hp, mp fractions; crit, speed, dodge added).
const PASSIVES := [
	{"id": "rune_gunnery", "name": "ศาสตร์กระสุนมนตรา", "desc": "พลังโจมตีเวท +5% ต่อดาว", "level": 1, "bonus": {"atk": 0.05}},
	{"id": "steady_hands", "name": "มือนิ่ง", "desc": "คริติคอล +1.5% ต่อดาว", "level": 20, "bonus": {"crit": 0.015}},
	{"id": "gun_dancer", "name": "ฝีเท้านักแม่นปืน", "desc": "วิ่งเร็ว +3% หลบหลีก +1% และ MP สูงสุด +4% ต่อดาว", "level": 40, "bonus": {"speed": 0.03, "dodge": 0.01, "mp": 0.04}},
]


## Every stage: ClassData._sk(class, id, name, desc, LEVEL, mp, cd, shape, mult, extra).
## LEVEL is when the stage is available (unlock / evolution level); the damage curve
## and the TUNE band follow it. Must be in the same order as LINES within a line.
static func skills() -> Array:
	var g := &"gunslinger"
	var rune := Color("5ae8f0")  # the class's rune cyan
	var gold := Color("ffd25a")  # muzzle gold
	var star := Color("b8f4ff")  # the rail's white-blue
	var violet := Color("a88bff")  # bullet time
	var glyph := Color("7ad8ff")  # glyph circles
	var shot := {"projectile": true, "anim": "Spellcast_Shoot", "vfx": &"impact"}
	return [
		# 1 single, the rail: กระสุนมนตรา -> กระสุนรางมนตรา (60) -> ปืนรางดารา (90)
		ClassData._sk(g, "rune_shot", "กระสุนมนตรา", "ยิงกระสุนรูนจากปืนคู่ใส่ศัตรูตัวเดียว (ใช้กระสุนรูนในลูกโม่: +8% ต่อนัด)", 1, 9, 3.0, "single", 3.2, _x(shot, {"range": 10.5, "fx": {"rune": 0.08}, "color": rune, "icon": "arrow"})),
		ClassData._sk(g, "rune_railshot", "กระสุนรางมนตรา", "ยิงกระสุนรางมนตราเป็นลำแสงทะลุแนวศัตรู โดนเป้าหมายแล้วทะลุไปอีก 3 ตัว (ใช้กระสุนรูน: +8% ต่อนัด)", 60, 46, 7.0, "single", 6.6, {"range": 12.0, "projectile": false, "hit_delay": 0.4, "anim": "Spellcast_Shoot", "pierce": {"n": 3, "len": 16.0, "w": 1.1, "k": 0.6}, "fx": {"rune": 0.08}, "vfx": &"light", "color": star, "icon": "bolt"}),
		ClassData._sk(g, "astral_railgun", "ปืนรางดารา", "รวมพลังปืนคู่เป็นปืนรางดารา ยิงลำแสงทะลุทุกสิ่ง โดนเป้าหมายแล้วทะลุไปอีก 4 ตัว (ใช้กระสุนรูน: +8% ต่อนัด)", 90, 96, 10.0, "single", 19.0, {"range": 14.0, "projectile": false, "hit_delay": 0.7, "anim": "Spellcast_Long", "pierce": {"n": 4, "len": 18.0, "w": 1.3, "k": 0.6}, "fx": {"rune": 0.08}, "vfx": &"light", "color": star, "icon": "bolt"}),
		# 2 chain, ricochet: กระสุนสะท้อน -> พายุกระสุนสะท้อน (60) -> กระสุนสะท้อนไร้สิ้นสุด (90)
		ClassData._sk(g, "ricochet_shot", "กระสุนสะท้อน", "กระสุนรูนสะท้อนกระโดดไปหาศัตรู 3 ตัว (กระสุนรูนในลูกโม่: สะท้อนเพิ่มนัดละ 1 ตัว)", 5, 12, 6.0, "chain", 2.6, {"hits": 3, "range": 11.0, "hit_delay": 0.25, "anim": "Spellcast_Shoot", "fx": {"rune": 0.03, "rune_bounce": 1}, "vfx": &"impact", "color": gold, "icon": "bolt"}),
		ClassData._sk(g, "ricochet_storm", "พายุกระสุนสะท้อน", "กระสุนรูนคู่สะท้อนไปหาศัตรู 5 ตัว (กระสุนรูนในลูกโม่: สะท้อนเพิ่มนัดละ 1 ตัว)", 60, 58, 10.0, "chain", 5.2, {"hits": 5, "range": 12.0, "hit_delay": 0.28, "anim": "Spellcast_Shoot", "fx": {"rune": 0.03, "rune_bounce": 1}, "vfx": &"impact", "color": gold, "icon": "bolt"}),
		ClassData._sk(g, "infinite_ricochet", "กระสุนสะท้อนไร้สิ้นสุด", "กระสุนรูนสะท้อนไม่รู้จบ กระโดดไปหาศัตรู 7 ตัว ศัตรูเกราะแตก 15% นาน 6 วินาที (กระสุนรูนในลูกโม่: สะท้อนเพิ่มนัดละ 1 ตัว)", 90, 98, 12.0, "chain", 6.4, {"hits": 7, "range": 13.0, "hit_delay": 0.3, "anim": "Spellcast_Shoot", "fx": {"rune": 0.03, "rune_bounce": 1, "shred": [0.15, 6.0]}, "vfx": &"impact", "color": gold, "icon": "bolt"}),
		# 3 spinning barrage: ระบำปืนคู่ -> วอลทซ์ห่ากระสุน (60) -> เรเควียมพายุลูกโม่ (85)
		ClassData._sk(g, "twin_spin", "ระบำปืนคู่", "หมุนตัวกระหน่ำยิงปืนคู่รอบทิศ (ใช้กระสุนรูน: +5% ต่อนัด)", 10, 16, 8.0, "burst", 2.8, {"radius": 4.5, "special": "spin", "hit_delay": 0.35, "anim": "2H_Melee_Attack_Spin", "fx": {"rune": 0.05}, "color": rune, "icon": "spin"}),
		ClassData._sk(g, "barrage_waltz", "วอลทซ์ห่ากระสุน", "หมุนตัววอลทซ์ยิงห่ากระสุนรอบตัว ศัตรูช้าลง 2 วินาที (ใช้กระสุนรูน: +5% ต่อนัด)", 60, 60, 11.0, "burst", 6.6, {"radius": 6.0, "special": "spin", "hit_delay": 0.4, "anim": "2H_Melee_Attack_Spin", "fx": {"rune": 0.05, "slow": 2.0}, "color": rune, "icon": "spin"}),
		ClassData._sk(g, "cyclone_requiem", "เรเควียมพายุลูกโม่", "หมุนเป็นพายุลูกโม่กลางวงรูน ยิงทุกทิศจนศัตรูรอบตัวช้าลง 3 วินาที (ใช้กระสุนรูน: +5% ต่อนัด)", 85, 92, 13.0, "burst", 9.6, {"radius": 7.0, "special": "spin", "hit_delay": 0.45, "anim": "2H_Melee_Attack_Spin", "fx": {"rune": 0.05, "slow": 3.0}, "color": rune, "icon": "spin"}),
		# 4 glyph rain: ฝนกระสุนวงเวท -> วงเวทห่ากระสุน (70) -> สามวงเวทถล่ม (90)
		ClassData._sk(g, "glyph_rain", "ฝนกระสุนวงเวท", "ยิงขึ้นฟ้าเปิดวงเวท กระสุนรูนตกลงมาเป็นฝนถล่มพื้นที่เป้าหมาย", 15, 20, 10.0, "blast", 3.4, {"radius": 4.5, "range": 11.0, "special": "rain", "hit_delay": 0.45, "anim": "Spellcast_Raise", "vfx": &"impact", "color": glyph, "icon": "rain"}),
		ClassData._sk(g, "glyph_downpour", "วงเวทห่ากระสุน", "วงเวทยักษ์กลางฟ้าเทห่ากระสุนรูนลงพื้นที่กว้าง ศัตรูช้าลง 3 วินาที", 70, 74, 15.0, "blast", 12.0, {"radius": 8.0, "range": 12.0, "special": "rain", "hit_delay": 0.5, "anim": "Spellcast_Raise", "fx": {"slow": 3.0}, "vfx": &"impact", "color": glyph, "icon": "rain"}),
		ClassData._sk(g, "triple_glyph", "สามวงเวทถล่ม", "วงเวทสามชั้นซ้อนกลางฟ้า เทห่ากระสุนรูนถล่มพื้นที่กว้าง ศัตรูเกราะแตก 20% นาน 8 วินาที", 90, 104, 17.0, "blast", 14.5, {"radius": 8.5, "range": 12.0, "special": "rain", "hit_delay": 0.55, "anim": "Spellcast_Long", "fx": {"shred": [0.2, 8.0]}, "vfx": &"impact", "color": glyph, "icon": "rain"}),
		# 5 gun kata, the dash: ปืนกาตะ -> กาตะเงามนตรา (80)
		ClassData._sk(g, "gun_kata", "ปืนกาตะ", "ร่างมนตราพุ่งทะลวงฝูงศัตรูด้วยท่าปืนกาตะ ยิงใส่ศัตรู 4 ตัวที่ผ่าน (กระสุนรูน: ยิงเพิ่มทุก 2 นัด)", 20, 24, 9.0, "fan", 3.6, {"hits": 4, "range": 10.0, "hit_delay": 0.3, "anim": "Dualwield_Melee_Attack_Chop", "fx": {"rune": 0.03, "rune_bounce": 1}, "vfx": &"impact", "color": violet, "icon": "triple"}),
		ClassData._sk(g, "phantom_kata", "กาตะเงามนตรา", "ร่างเงามนตราสามร่างพุ่งร่ายกาตะทะลวงฝูงศัตรู ยิงใส่ศัตรู 7 ตัว ศัตรูช้าลง 2 วินาที (กระสุนรูน: ยิงเพิ่มทุก 2 นัด)", 80, 86, 12.0, "fan", 6.0, {"hits": 7, "range": 12.0, "hit_delay": 0.35, "anim": "Dualwield_Melee_Attack_Chop", "fx": {"rune": 0.03, "rune_bounce": 1, "slow": 2.0}, "vfx": &"impact", "color": violet, "icon": "triple"}),
		# 6 the draw: ชักปืนไว -> สมาธิตาเหยี่ยว (60) -> วิญญาณนักแม่นปืน (90)
		ClassData._sk(g, "quick_draw", "ชักปืนไว", "ชักปืนไวดั่งสายฟ้า บรรจุกระสุนรูนเต็มลูกโม่ทันที โจมตี +20% คริติคอล +10% นาน 1 นาที (เฉพาะตัว)", 30, 24, 28.0, "self", 0.0, {"fx": {"load": 6, "buff": {"atk": 0.2, "crit": 0.1, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": gold, "icon": "boots"}),
		ClassData._sk(g, "deadeye_focus", "สมาธิตาเหยี่ยว", "จิตนิ่งดั่งเหยี่ยว บรรจุกระสุนรูนเต็มลูกโม่ โจมตี +45% คริติคอล +15% นาน 1 นาที (เฉพาะตัว)", 60, 50, 34.0, "self", 0.0, {"fx": {"load": 6, "buff": {"atk": 0.45, "crit": 0.15, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": gold, "icon": "boots"}),
		ClassData._sk(g, "gunslinger_soul", "วิญญาณนักแม่นปืน", "ปลุกวิญญาณนักแม่นปืน บรรจุกระสุนรูนเต็มลูกโม่ โจมตี +60% คริติคอล +20% วิ่งเร็ว +15% นาน 1 นาที (เฉพาะตัว)", 90, 96, 44.0, "self", 0.0, {"fx": {"load": 6, "buff": {"atk": 0.6, "crit": 0.2, "speed": 0.15, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": gold, "icon": "boots"}),
		# 7 bullet time: ตราหยุดเวลา -> ประหารกาลเวลา (76)
		ClassData._sk(g, "time_mark", "ตราหยุดเวลา", "ยิงกระสุนหยุดเวลาประทับตราศัตรูตัวเดียว ช้าลง 3 วินาที เกราะแตก 15% นาน 6 วินาที ถ้า HP ศัตรูต่ำกว่า 35% แรงขึ้น 40% (ใช้กระสุนรูน: +6% ต่อนัด)", 40, 40, 9.0, "single", 7.0, _x(shot, {"range": 11.0, "hit_delay": 0.35, "fx": {"rune": 0.06, "slow": 3.0, "shred": [0.15, 6.0], "execute": [0.35, 0.4]}, "vfx": &"light", "color": violet, "icon": "light"})),
		ClassData._sk(g, "bullet_time_execution", "ประหารกาลเวลา", "หยุดกาลเวลาแล้วยิงประหารศัตรูตัวเดียว มึนงง 1 วินาที ถ้า HP ศัตรูต่ำกว่า 35% แรงขึ้น 80% (ใช้กระสุนรูน: +6% ต่อนัด)", 76, 80, 11.0, "single", 15.0, {"range": 12.0, "projectile": false, "hit_delay": 0.55, "anim": "Spellcast_Shoot", "fx": {"rune": 0.06, "stun": 1.0, "execute": [0.35, 0.8]}, "vfx": &"light", "color": violet, "icon": "light"}),
		# 8 ultimate, all six rounds: พิพากษาหกนัด (50) -> ลูกโม่วันสิ้นโลก (100)
		ClassData._sk(g, "six_rune_judgment", "พิพากษาหกนัด", "รัวกระสุนรูนหกนัดใส่ศัตรูตัวเดียวในพริบตา ยิ่งบรรจุไว้มากยิ่งแรง (ใช้กระสุนรูน: +10% ต่อนัด)", 50, 60, 15.0, "single", 24.0, _x(shot, {"range": 12.0, "hit_delay": 0.6, "anim": "Spellcast_Long", "fx": {"rune": 0.1}, "vfx": &"light", "color": rune, "icon": "meteor"})),
		ClassData._sk(g, "revolver_apocalypse", "ลูกโม่วันสิ้นโลก", "ลูกโม่มนตรายักษ์หมุนกลางฟ้า ยิงกระสุนรูนถล่มพื้นที่กว้างมาก ศัตรูมึนงง 1 วินาที (ใช้กระสุนรูน: +10% ต่อนัด)", 100, 170, 20.0, "blast", 20.0, {"radius": 10.0, "range": 13.0, "hit_delay": 0.9, "anim": "Spellcast_Long", "fx": {"rune": 0.1, "stun": 1.0}, "vfx": &"light", "color": rune, "icon": "meteor"}),
	]


static func _x(base: Dictionary, more: Dictionary) -> Dictionary:
	var out := base.duplicate()
	out.merge(more, true)
	return out
