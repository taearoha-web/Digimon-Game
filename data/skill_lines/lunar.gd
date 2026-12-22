extends RefCounted

const TUNE := [[0.9, 0.75], [0.85, 0.8], [1.0, 0.8], [0.95, 0.9]]

const LINES := [
	["crescent_throw", "twin_crescent", "crescent_reaper"],
	["moonlight_balm", "lunar_dew", "fullmoon_revival"],
	["crescent_dance", "lunar_orbit", "satellite_waltz"],
	["moonbeam", "moonlight_rain", "moonfall"],
	["moon_moth", "night_moth_swarm"],
	["moon_flip", "eternal_night", "moon_goddess_form"],
	["night_field", "new_moon_dominion"],
	["dark_moon_slash", "lunar_cataclysm"],
]

const OLD_IDS := {}

const PASSIVES := [
	{"id": "lunar_grace", "name": "พรแห่งจันทรา", "desc": "พลังโจมตีเวท +5% ต่อดาว", "level": 1, "bonus": {"atk": 0.05}},
	{"id": "silver_tide", "name": "กระแสแสงเงิน", "desc": "HP สูงสุด +6% และ MP สูงสุด +5% ต่อดาว", "level": 20, "bonus": {"hp": 0.06, "mp": 0.05}},
	{"id": "night_veil", "name": "ม่านราตรี", "desc": "หลบหลีก +1% คริติคอล +1% และพลังป้องกัน +3% ต่อดาว", "level": 40, "bonus": {"dodge": 0.01, "crit": 0.01, "def": 0.03}},
]


static func skills() -> Array:
	var l := &"lunar"
	var silver := Color("dbe8ff")
	var blue := Color("8fb8ff")
	var violet := Color("9a7aff")
	var night := Color("5a4aa8")
	var gold := Color("ffe9a8")
	var throw := {"projectile": true, "anim": "Spellcast_Shoot", "vfx": &"impact"}
	return [
		ClassData._sk(l, "crescent_throw", "ใบจันทร์เสี้ยว", "ขว้างใบจันทร์เสี้ยวทะลุแนวศัตรูแล้วบินวนกลับเข้ามือ โดนทั้งขาไปและขากลับ (จันทร์เพ็ญ: ฟื้น HP ทีม 2% · จันทร์ดับ: แรงขึ้น 20%)", 1, 9, 3.0, "single", 3.0, _x(throw, {"range": 9.5, "pierce": {"n": 1, "len": 12.0, "w": 1.0, "k": 0.6}, "fx": {"moon_heal": 0.02, "moon_edge": 0.2}, "color": silver, "icon": "arrow"})),
		ClassData._sk(l, "twin_crescent", "จันทร์เสี้ยวคู่", "ขว้างใบจันทร์คู่ไขว้กันทะลุแนวศัตรู โดนเป้าหมายแล้วทะลุไปอีก 2 ตัว บินวนกลับเข้ามือ (จันทร์เพ็ญ: ฟื้น HP ทีม 3% · จันทร์ดับ: แรงขึ้น 20%)", 60, 46, 7.0, "single", 6.4, _x(throw, {"range": 11.0, "hit_delay": 0.35, "pierce": {"n": 2, "len": 14.0, "w": 1.2, "k": 0.6}, "fx": {"moon_heal": 0.03, "moon_edge": 0.2}, "color": silver, "icon": "arrow"})),
		ClassData._sk(l, "crescent_reaper", "จันทร์เสี้ยวพิฆาต", "รวมใบจันทร์เป็นจันทร์เสี้ยวยักษ์ เฉือนทะลุแนวศัตรูไปอีก 4 ตัวแล้วกวาดกลับ ศัตรูเกราะแตก 15% นาน 6 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 4% · จันทร์ดับ: แรงขึ้น 25%)", 90, 96, 10.0, "single", 18.0, {"range": 12.5, "projectile": false, "hit_delay": 0.6, "anim": "Spellcast_Long", "pierce": {"n": 4, "len": 16.0, "w": 1.6, "k": 0.6}, "fx": {"moon_heal": 0.04, "moon_edge": 0.25, "shred": [0.15, 6.0]}, "vfx": &"light", "color": silver, "icon": "bolt"}),
		ClassData._sk(l, "moonlight_balm", "แสงจันทร์ชโลม", "แสงจันทร์ส่องลงมาที่ตัวเองและปาร์ตี้ ฟื้นฟู HP 30%", 5, 14, 9.0, "self", 0.0, {"fx": {"heal": 0.3}, "vfx": &"heal", "anim": "Spellcast_Raise", "color": silver, "icon": "heal"}),
		ClassData._sk(l, "lunar_dew", "น้ำค้างจันทรา", "น้ำค้างแสงจันทร์โปรยลงทั้งปาร์ตี้ ฟื้นฟู HP 55% และพลังป้องกัน +25% นาน 1 นาที", 60, 70, 22.0, "self", 0.0, {"fx": {"heal": 0.55, "buff": {"def": 0.25, "secs": 60.0}}, "vfx": &"heal", "anim": "Spellcast_Raise", "color": blue, "icon": "heal"}),
		ClassData._sk(l, "fullmoon_revival", "จันทร์เพ็ญคืนชีพ", "จันทร์เต็มดวงส่องลำแสงลงที่ทุกคนในปาร์ตี้ ฟื้นฟู HP 85% ล้างสถานะผิดปกติ และพลังป้องกัน +35% นาน 1 นาที", 90, 120, 40.0, "self", 0.0, {"fx": {"heal": 0.85, "cleanse": true, "buff": {"def": 0.35, "secs": 60.0}}, "vfx": &"heal", "anim": "Spellcast_Raise", "color": gold, "icon": "heal"}),
		ClassData._sk(l, "crescent_dance", "ระบำจันทร์เสี้ยว", "ใบจันทร์ 3 ใบโคจรรอบตัวแล้ววงกว้างออกเฉือนศัตรูรอบตัว (จันทร์เพ็ญ: ฟื้น HP ทีม 2% · จันทร์ดับ: แรงขึ้น 20%)", 10, 16, 8.0, "burst", 2.8, {"radius": 4.5, "special": "orbit", "hit_delay": 0.35, "anim": "Spellcast_Raise", "fx": {"moon_heal": 0.02, "moon_edge": 0.2}, "color": blue, "icon": "spin"}),
		ClassData._sk(l, "lunar_orbit", "วงโคจรจันทรา", "ใบจันทร์ 5 ใบโคจรสองวงซ้อนรอบตัว ขยายวงเฉือนศัตรู ศัตรูช้าลง 2 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 3% · จันทร์ดับ: แรงขึ้น 20%)", 60, 60, 11.0, "burst", 6.4, {"radius": 6.0, "special": "orbit", "hit_delay": 0.4, "anim": "Spellcast_Raise", "fx": {"moon_heal": 0.03, "moon_edge": 0.2, "slow": 2.0}, "color": blue, "icon": "spin"}),
		ClassData._sk(l, "satellite_waltz", "ระบำดาวบริวาร", "ใบจันทร์ 6 ใบกับดาวบริวารโคจรสามวงซ้อน หมุนกว้างออกเป็นระลอก ศัตรูรอบตัวช้าลง 3 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 4% · จันทร์ดับ: แรงขึ้น 25%)", 85, 92, 13.0, "burst", 9.4, {"radius": 7.0, "special": "orbit", "hit_delay": 0.45, "anim": "Spellcast_Raise", "fx": {"moon_heal": 0.04, "moon_edge": 0.25, "slow": 3.0}, "color": blue, "icon": "spin"}),
		ClassData._sk(l, "moonbeam", "ลำแสงจันทร์", "ดวงจันทร์เหนือสนามส่องเสาแสงลงพื้นที่เป้าหมาย (จันทร์เพ็ญ: ฟื้น HP ทีม 2% · จันทร์ดับ: แรงขึ้น 20%)", 15, 20, 10.0, "blast", 3.4, {"radius": 4.5, "range": 11.0, "special": "moonbeam", "hit_delay": 0.5, "anim": "Spellcast_Raise", "fx": {"moon_heal": 0.02, "moon_edge": 0.2}, "vfx": &"light", "color": silver, "icon": "light"}),
		ClassData._sk(l, "moonlight_rain", "สายฝนแสงจันทร์", "แสงจันทร์แตกเป็นสายฝนเสาแสงถล่มพื้นที่กว้าง ศัตรูช้าลง 3 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 3% · จันทร์ดับ: แรงขึ้น 20%)", 70, 74, 15.0, "blast", 11.6, {"radius": 8.0, "range": 12.0, "special": "rain", "hit_delay": 0.55, "anim": "Spellcast_Raise", "fx": {"moon_heal": 0.03, "moon_edge": 0.2, "slow": 3.0}, "vfx": &"light", "color": silver, "icon": "rain"}),
		ClassData._sk(l, "moonfall", "จันทราถล่มฟ้า", "ดวงจันทร์ทั้งดวงหล่นลงพื้นที่เป้าหมาย แตกเป็นเสี่ยงแสง ศัตรูมึนงง 1 วินาที เกราะแตก 20% นาน 8 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 4% · จันทร์ดับ: แรงขึ้น 25%)", 90, 104, 17.0, "blast", 14.0, {"radius": 8.5, "range": 12.0, "special": "meteor", "hit_delay": 0.8, "anim": "Spellcast_Long", "fx": {"moon_heal": 0.04, "moon_edge": 0.25, "stun": 1.0, "shred": [0.2, 8.0]}, "vfx": &"light", "color": gold, "icon": "meteor"}),
		ClassData._sk(l, "moon_moth", "ผีเสื้อจันทรา", "ผีเสื้อแสงจันทร์บินกระโดดไปหาศัตรู 4 ตัว ศัตรูอ่อนแรง 10% นาน 6 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 2% · จันทร์ดับ: แรงขึ้น 20%)", 20, 24, 9.0, "chain", 3.2, {"hits": 4, "range": 11.0, "hit_delay": 0.3, "anim": "Spellcast_Shoot", "fx": {"moon_heal": 0.02, "moon_edge": 0.2, "weaken": [0.1, 6.0]}, "vfx": &"light", "color": violet, "icon": "bolt"}),
		ClassData._sk(l, "night_moth_swarm", "ฝูงผีเสื้อราตรี", "ฝูงผีเสื้อราตรีบินกระโดดไปหาศัตรู 7 ตัว ศัตรูอ่อนแรง 15% นาน 8 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 3% · จันทร์ดับ: แรงขึ้น 25%)", 80, 86, 12.0, "chain", 6.0, {"hits": 7, "range": 12.0, "hit_delay": 0.35, "anim": "Spellcast_Shoot", "fx": {"moon_heal": 0.03, "moon_edge": 0.25, "weaken": [0.15, 8.0]}, "vfx": &"light", "color": violet, "icon": "bolt"}),
		ClassData._sk(l, "moon_flip", "พลิกจันทรา", "พลิกดวงจันทร์ไปอีกข้าง (จันทร์เพ็ญ ↔ จันทร์ดับ) แล้วรับพรของข้างนั้น: จันทร์เพ็ญ ฟื้นฟู HP ต่อเนื่อง 1% ทุก 2 วินาที · จันทร์ดับ โจมตี +20% คริติคอล +8% นาน 1 นาที (เฉพาะตัว)", 30, 24, 12.0, "self", 0.0, {"fx": {"moon_flip": true, "moon_split": true, "buff": {"atk": 0.2, "crit": 0.08, "regen": 0.005, "secs": 60.0, "self_only": true}}, "anim": "Spellcast_Raise", "vfx": &"aura", "color": violet, "icon": "bless"}),
		ClassData._sk(l, "eternal_night", "ราตรีนิรันดร์", "พลิกดวงจันทร์ไปอีกข้างด้วยพลังราตรีนิรันดร์: โจมตี +40% คริติคอล +12% พลังป้องกัน +20% ฟื้นฟู HP ต่อเนื่อง นาน 1 นาที (เฉพาะตัว)", 60, 50, 12.0, "self", 0.0, {"fx": {"moon_flip": true, "buff": {"atk": 0.4, "crit": 0.12, "def": 0.2, "regen": 0.007, "secs": 60.0, "self_only": true}}, "anim": "Spellcast_Raise", "vfx": &"aura", "color": violet, "icon": "bless"}),
		ClassData._sk(l, "moon_goddess_form", "ร่างเทพธิดาจันทรา", "พลิกดวงจันทร์ไปอีกข้างแล้วแปลงร่างเป็นเทพธิดาจันทรา ลอยตัวกางปีกแสงจันทร์ ผลของจันทร์เพ็ญและจันทร์ดับแรงขึ้น 50% โจมตี +55% คริติคอล +15% วิ่งเร็ว +15% นาน 1 นาที (เฉพาะตัว)", 90, 96, 44.0, "self", 0.0, {"fx": {"moon_flip": true, "buff": {"moon_form": 0.5, "atk": 0.55, "crit": 0.15, "speed": 0.15, "regen": 0.008, "secs": 60.0, "self_only": true}}, "anim": "Spellcast_Raise", "vfx": &"aura", "color": gold, "icon": "bless"}),
		ClassData._sk(l, "night_field", "สนามราตรี", "เปลี่ยนพื้นที่เป้าหมายเป็นกลางคืน ดวงดาวระยิบใต้เท้า ศัตรูในวงช้าลง 4 วินาที เกราะแตก 15% นาน 6 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 4% · จันทร์ดับ: แรงขึ้น 20%)", 40, 40, 12.0, "blast", 6.0, {"radius": 6.5, "range": 11.0, "special": "night", "hit_delay": 0.5, "anim": "Spellcast_Raise", "fx": {"moon_heal": 0.04, "moon_edge": 0.2, "slow": 4.0, "shred": [0.15, 6.0]}, "vfx": &"light", "color": night, "icon": "light"}),
		ClassData._sk(l, "new_moon_dominion", "อาณาจักรจันทร์ดับ", "ราตรีกลืนพื้นที่กว้าง จันทร์ดับลอยกลางฟ้า ศัตรูในวงมึนงง 1 วินาที ช้าลง 4 วินาที เกราะแตก 20% นาน 8 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 6% · จันทร์ดับ: แรงขึ้น 25%)", 76, 80, 16.0, "blast", 13.0, {"radius": 9.0, "range": 12.0, "special": "night", "hit_delay": 0.6, "anim": "Spellcast_Long", "fx": {"moon_heal": 0.06, "moon_edge": 0.25, "stun": 1.0, "slow": 4.0, "shred": [0.2, 8.0]}, "vfx": &"light", "color": night, "icon": "light"}),
		ClassData._sk(l, "dark_moon_slash", "จันทร์ทมิฬ", "จันทร์ดับยักษ์ผุดหลังเป้าหมาย แล้วใบจันทร์ทมิฬฟันผ่ากลางตัวเดียว มึนงง 1 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 5% · จันทร์ดับ: แรงขึ้น 30%)", 50, 60, 15.0, "single", 22.0, _x(throw, {"range": 11.0, "projectile": false, "hit_delay": 0.6, "anim": "Spellcast_Long", "fx": {"moon_heal": 0.05, "moon_edge": 0.3, "stun": 1.0}, "vfx": &"light", "color": violet, "icon": "meteor"})),
		ClassData._sk(l, "lunar_cataclysm", "จันทราวินาศ", "ดวงจันทร์ยักษ์ลงมากลางสนามแล้วแตกเป็นใบจันทร์นับพันถล่มพื้นที่กว้างมาก ศัตรูมึนงง 1.5 วินาที (จันทร์เพ็ญ: ฟื้น HP ทีม 8% · จันทร์ดับ: แรงขึ้น 30%)", 100, 170, 20.0, "blast", 19.0, {"radius": 10.0, "range": 13.0, "special": "meteor", "hit_delay": 0.9, "anim": "Spellcast_Long", "fx": {"moon_heal": 0.08, "moon_edge": 0.3, "stun": 1.5}, "vfx": &"light", "color": gold, "icon": "meteor"}),
	]


static func _x(base: Dictionary, more: Dictionary) -> Dictionary:
	var out := base.duplicate()
	out.merge(more, true)
	return out
