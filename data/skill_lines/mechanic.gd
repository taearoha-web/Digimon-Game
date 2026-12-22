extends RefCounted

const TUNE := [[1.9, 1.2], [2.2, 0.9], [1.75, 0.95], [1.3, 0.9]]

const LINES := [
	["spark_hammer", "thunder_hammer", "forge_breaker"],
	["steel_plating", "reinforced_frame", "titan_plating"],
	["gear_bomb", "cluster_bomb", "furnace_blast"],
	["steam_cannon", "pressure_cannon", "siege_cannon"],
	["magnet_spark", "magnetic_storm"],
	["overdrive", "redline_engine", "god_engine"],
	["iron_golem", "titan_golem"],
	["grand_hammer", "world_forge"],
]

const OLD_IDS := {}

const PASSIVES := [
	{"id": "machine_mastery", "name": "ชำนาญเครื่องจักร", "desc": "พลังโจมตี +5% ต่อดาว", "level": 1, "bonus": {"atk": 0.05}},
	{"id": "iron_frame", "name": "โครงเหล็กกล้า", "desc": "HP สูงสุด +6% และพลังป้องกัน +5% ต่อดาว", "level": 20, "bonus": {"hp": 0.06, "def": 0.05}},
	{"id": "riveted_armor", "name": "เกราะหมุดย้ำ", "desc": "พลังป้องกัน +6% และคริติคอล +1% ต่อดาว", "level": 40, "bonus": {"def": 0.06, "crit": 0.01}},
]


static func _golem(id: String, name: String, desc: String, level: int, mp: int, cd: float, mult: float, count: int, interval: float, color: Color) -> Dictionary:
	var spec := {"kind": "mech_golem", "count": count, "secs": 120.0, "interval": interval}
	return ClassData._sk(&"mechanic", id, name, desc + " (นาน 2 นาทีหรือจนกว่าจะถูกทำลาย ใหญ่ขึ้นตามดาวสกิล)", level, mp, cd, "summon", mult, {"summon": spec, "color": color, "icon": "triple", "anim": "2H_Melee_Attack_Slice"})


static func skills() -> Array:
	var m := &"mechanic"
	var spark := Color("ffd25a")
	var brass := Color("e0a050")
	var steel := Color("b8c8d8")
	var fire := Color("ff7a2a")
	var steam := Color("e8f0f4")
	var blue := Color("7ad8ff")
	var hammer := {"anim": "1H_Melee_Attack_Chop", "vfx": &"impact"}
	return [
		ClassData._sk(m, "spark_hammer", "ค้อนประกายไฟ", "ฟาดค้อนกลไกใส่ศัตรูตัวเดียว ประกายไฟแตกกระจายจากหัวค้อน", 1, 10, 3.0, "single", 2.7, _x(hammer, {"color": spark, "icon": "fist"})),
		ClassData._sk(m, "thunder_hammer", "ค้อนสายฟ้ากลไก", "เฟืองในหัวค้อนหมุนอัดไฟฟ้าแล้วฟาดลงศัตรูตัวเดียว มึนงง 1 วินาที", 60, 58, 8.0, "single", 7.6, _x(hammer, {"range": 3.2, "fx": {"stun": 1.0}, "color": blue, "icon": "fist"})),
		ClassData._sk(m, "forge_breaker", "ค้อนพิฆาตเตาหลอม", "หัวค้อนร้อนแดงเหมือนเหล็กในเตาหลอม ฟาดสุดแรงใส่ศัตรูตัวเดียว เกราะแตก 20% นาน 6 วินาที", 90, 92, 10.0, "single", 17.5, _x(hammer, {"range": 3.4, "anim": "2H_Melee_Attack_Slice", "fx": {"shred": [0.2, 6.0]}, "vfx": &"light", "color": fire, "icon": "fist"})),
		ClassData._sk(m, "steel_plating", "เกราะเหล็กกล้า", "แผ่นเหล็กกล้าประกบรอบตัว พลังป้องกัน +40% โล่ดูดซับ 10% ของ HP นาน 1 นาที (ตัวเองและเพื่อนในปาร์ตี้)", 5, 18, 30.0, "self", 0.0, {"fx": {"buff": {"def": 0.4, "shield": 0.1, "secs": 60.0}}, "anim": "Blocking", "vfx": &"aura", "color": steel, "icon": "shield"}),
		ClassData._sk(m, "reinforced_frame", "เกราะกลไกเสริมแรง", "โครงเกราะกลไกล็อกเข้าที่ พลังป้องกัน +60% ลดความเสียหาย 10% โล่ดูดซับ 15% ของ HP นาน 1 นาที (ตัวเองและเพื่อนในปาร์ตี้)", 60, 60, 36.0, "self", 0.0, {"fx": {"buff": {"def": 0.6, "guard": 0.1, "shield": 0.15, "secs": 60.0}}, "anim": "Blocking", "vfx": &"aura", "color": brass, "icon": "shield"}),
		ClassData._sk(m, "titan_plating", "เกราะไททาเนียม", "เกราะไททาเนียมหุ้มทั้งตัว ฟื้นฟู HP 20% พลังป้องกัน +80% ลดความเสียหาย 15% โล่ดูดซับ 20% ของ HP นาน 1 นาที (ตัวเองและเพื่อนในปาร์ตี้)", 88, 90, 44.0, "self", 0.0, {"fx": {"heal": 0.2, "buff": {"def": 0.8, "guard": 0.15, "shield": 0.2, "secs": 60.0}}, "anim": "Blocking", "vfx": &"aura", "color": Color("f0f4ff"), "icon": "shield"}),
		ClassData._sk(m, "gear_bomb", "ระเบิดเฟือง", "โยนระเบิดเฟืองลงรอบตัวแล้วระเบิดพร้อมกัน ศัตรูรอบตัวติดไฟ 4 วินาที", 10, 16, 8.0, "burst", 2.6, {"radius": 4.5, "hit_delay": 0.5, "anim": "2H_Melee_Attack_Spin", "fx": {"burn": [0.3, 4.0]}, "vfx": &"impact", "color": fire, "icon": "nova"}),
		ClassData._sk(m, "cluster_bomb", "ระเบิดลูกโซ่", "ระเบิดลูกใหญ่แตกเป็นระเบิดลูกเล็กกระจายรอบตัวเป็นวง ศัตรูรอบตัวติดไฟ 5 วินาที ช้าลง 2 วินาที", 60, 60, 11.0, "burst", 7.2, {"radius": 6.0, "hit_delay": 0.55, "anim": "2H_Melee_Attack_Spin", "fx": {"burn": [0.35, 5.0], "slow": 2.0}, "vfx": &"impact", "color": fire, "icon": "nova"}),
		ClassData._sk(m, "furnace_blast", "ระเบิดเตาหลอม", "ปลดแกนเตาหลอมให้ระเบิดเป็นลูกไฟรอบตัว ศัตรูมึนงง 1 วินาที ติดไฟ 6 วินาที", 85, 90, 13.0, "burst", 10.5, {"radius": 7.0, "hit_delay": 0.6, "anim": "2H_Melee_Attack_Spin", "fx": {"stun": 1.0, "burn": [0.4, 6.0]}, "vfx": &"impact", "color": Color("ffb03a"), "icon": "nova"}),
		ClassData._sk(m, "steam_cannon", "ปืนใหญ่ไอน้ำ", "ประกอบปืนใหญ่ไอน้ำบนไหล่ ยิงลูกเหล็กลงพื้นที่เป้าหมาย", 15, 20, 10.0, "blast", 3.2, {"radius": 4.5, "range": 11.0, "hit_delay": 0.55, "anim": "2H_Melee_Attack_Slice", "vfx": &"impact", "color": steam, "icon": "meteor"}),
		ClassData._sk(m, "pressure_cannon", "ปืนใหญ่แรงดันสูง", "อัดไอน้ำเต็มหม้อแล้วยิงลูกเหล็กสามลูกถล่มพื้นที่กว้าง ศัตรูช้าลง 3 วินาที", 70, 74, 15.0, "blast", 11.0, {"radius": 7.0, "range": 12.0, "hit_delay": 0.6, "anim": "2H_Melee_Attack_Slice", "fx": {"slow": 3.0}, "vfx": &"impact", "color": steam, "icon": "meteor"}),
		ClassData._sk(m, "siege_cannon", "ปืนใหญ่ทลายป้อม", "ปืนใหญ่ลำกล้องยักษ์ยิงกระสุนทลายป้อมลงพื้นที่เป้าหมาย ศัตรูมึนงง 1 วินาที เกราะแตก 20% นาน 8 วินาที", 90, 104, 17.0, "blast", 13.5, {"radius": 8.0, "range": 12.5, "hit_delay": 0.8, "anim": "2H_Melee_Attack_Slice", "fx": {"stun": 1.0, "shred": [0.2, 8.0]}, "vfx": &"impact", "color": brass, "icon": "meteor"}),
		ClassData._sk(m, "magnet_spark", "ประกายแม่เหล็ก", "ปล่อยลูกไฟฟ้าแม่เหล็กกระโดดไปหาศัตรู 4 ตัว ศัตรูช้าลง 2 วินาที", 20, 24, 9.0, "chain", 3.0, {"hits": 4, "range": 10.0, "hit_delay": 0.3, "anim": "2H_Melee_Attack_Slice", "fx": {"slow": 2.0}, "vfx": &"thunder", "color": blue, "icon": "bolt"}),
		ClassData._sk(m, "magnetic_storm", "พายุแม่เหล็ก", "ลูกแม่เหล็กยักษ์ดึงประกายไฟฟ้ากระโดดไปหาศัตรู 7 ตัว ศัตรูมึนงง 0.5 วินาที ช้าลง 3 วินาที", 80, 86, 12.0, "chain", 5.8, {"hits": 7, "range": 11.0, "hit_delay": 0.35, "anim": "2H_Melee_Attack_Slice", "fx": {"stun": 0.5, "slow": 3.0}, "vfx": &"thunder", "color": blue, "icon": "bolt"}),
		ClassData._sk(m, "overdrive", "เร่งเครื่อง", "เร่งเครื่องยนต์ในเกราะจนไอน้ำพวยพุ่ง พลังโจมตี +25% วิ่งเร็ว +10% นาน 1 นาที (ตัวเองและเพื่อนในปาร์ตี้)", 30, 24, 30.0, "self", 0.0, {"fx": {"buff": {"atk": 0.25, "speed": 0.1, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": brass, "icon": "bless"}),
		ClassData._sk(m, "redline_engine", "เครื่องยนต์ทะลุขีด", "เร่งเครื่องยนต์ทะลุขีดแดง พลังโจมตี +40% คริติคอล +8% วิ่งเร็ว +10% นาน 1 นาที (ตัวเองและเพื่อนในปาร์ตี้)", 60, 50, 34.0, "self", 0.0, {"fx": {"buff": {"atk": 0.4, "crit": 0.08, "speed": 0.1, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": fire, "icon": "bless"}),
		ClassData._sk(m, "god_engine", "แกนพลังเทพกลไก", "จุดแกนพลังเทพกลไกกลางอก เฟืองทองหมุนรอบตัว พลังโจมตี +55% คริติคอล +12% วิ่งเร็ว +15% พลังป้องกัน +20% นาน 1 นาที (ตัวเองและเพื่อนในปาร์ตี้)", 90, 96, 44.0, "self", 0.0, {"fx": {"buff": {"atk": 0.55, "crit": 0.12, "speed": 0.15, "def": 0.2, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": spark, "icon": "bless"}),
		_golem("iron_golem", "หุ่นเหล็กผู้ช่วย", "ประกอบหุ่นเหล็กกลไก 1 ตัวมาสู้ข้างตัว ทุบศัตรูด้วยแขนเหล็ก", 40, 50, 30.0, 2.4, 1, 1.6, brass),
		_golem("titan_golem", "หุ่นไททันเหล็ก", "ประกอบหุ่นไททันเหล็กกลไก 2 ตัวมาสู้ข้างตัว ทุบศัตรูด้วยแขนเหล็กยักษ์", 76, 90, 36.0, 4.2, 2, 1.5, spark),
		ClassData._sk(m, "grand_hammer", "ค้อนยักษ์ถล่มพสุธา", "ค้อนกลไกขยายร่างเป็นค้อนยักษ์ แล้วกระโดดทุบลงกลางฝูงศัตรู มึนงง 1.2 วินาที", 50, 50, 14.0, "blast", 13.5, {"radius": 7.0, "range": 11.0, "hit_delay": 0.6, "anim": "1H_Melee_Attack_Chop", "fx": {"stun": 1.2}, "vfx": &"impact", "color": brass, "icon": "meteor"}),
		ClassData._sk(m, "world_forge", "ค้อนเทพหลอมโลก", "ค้อนเทพยักษ์ทุบลงพสุธาจนแผ่นดินแตกเป็นร่องลาวาเหล็กหลอมรอบตัว ศัตรูมึนงง 2 วินาที ติดไฟ 6 วินาที", 100, 130, 18.0, "burst", 22.0, {"radius": 9.0, "hit_delay": 0.7, "anim": "1H_Melee_Attack_Chop", "fx": {"stun": 2.0, "burn": [0.4, 6.0]}, "vfx": &"light", "color": spark, "icon": "meteor"}),
	]


static func _x(base: Dictionary, more: Dictionary) -> Dictionary:
	var out := base.duplicate()
	out.merge(more, true)
	return out
