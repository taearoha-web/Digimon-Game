extends RefCounted
## จอมเวทย์ร่ม (Parasol): a caster whose magic umbrella flings petals and rainbow light,
## shelters its bearer and, opened wide, fires a straight beam held for ten seconds
## ("beam": ParasolBeam). [single, area] tuning per level band, the last for the star skills.
const TUNE := [[1.15, 0.85], [1.1, 0.85], [1.05, 0.85], [0.95, 0.9]]

const LINES := [
	["petal_bolt", "rainbow_bolt", "celestial_petal"],
	["umbrella_shade", "silken_canopy", "heavenly_canopy"],
	["petal_whirl", "blossom_tempest", "hundred_blossom_vortex"],
	["flying_parasol", "twin_parasols", "nine_parasols"],
	["petal_rain", "star_petal_rain"],
	["rain_dance", "rainbow_waltz", "sky_dancer"],
	["prism_ray", "aurora_ray"],
	["grand_parasol", "blossom_heaven"],
]

const OLD_IDS := {}

const PASSIVES := [
	{"id": "parasol_mastery", "name": "ชำนาญร่มเวทย์", "desc": "พลังโจมตีเวท +5% ต่อดาว", "level": 1, "bonus": {"atk": 0.05}},
	{"id": "rain_blessing", "name": "พรแห่งสายฝน", "desc": "HP สูงสุด +5% และ MP สูงสุด +6% ต่อดาว", "level": 20, "bonus": {"hp": 0.05, "mp": 0.06}},
	{"id": "shade_step", "name": "ก้าวใต้ร่มเงา", "desc": "หลบหลีก +1% คริติคอล +1% และพลังป้องกัน +3% ต่อดาว", "level": 40, "bonus": {"dodge": 0.01, "crit": 0.01, "def": 0.03}},
]


static func skills() -> Array:
	var p := &"parasol"
	var red := Color("f0485a")
	var petal := Color("ff9ab8")
	var gold := Color("ffd878")
	var sky := Color("7ad8ff")
	var violet := Color("b48aff")
	var bolt := {"projectile": true, "anim": "Spellcast_Shoot", "vfx": &"impact"}
	return [
		ClassData._sk(p, "petal_bolt", "กลีบเวทบุปผา", "สะบัดร่มเวทย์ยิงกลีบดอกไม้เวทใส่ศัตรูตัวเดียว", 1, 9, 3.0, "single", 3.0, _x(bolt, {"range": 9.5, "color": petal, "icon": "bolt"})),
		ClassData._sk(p, "rainbow_bolt", "ศรสายรุ้ง", "หุบร่มแล้วยิงศรแสงสายรุ้งจากปลายร่มใส่ศัตรูตัวเดียว ศัตรูช้าลง 2 วินาที", 60, 46, 7.0, "single", 7.4, _x(bolt, {"range": 11.0, "hit_delay": 0.35, "fx": {"slow": 2.0}, "color": sky, "icon": "bolt"})),
		ClassData._sk(p, "celestial_petal", "บุปผาเวทพิฆาต", "รวมกลีบนับร้อยเป็นดอกไม้เวทยักษ์พุ่งบานใส่ศัตรูตัวเดียว เกราะแตก 15% นาน 6 วินาที", 90, 96, 10.0, "single", 17.0, _x(bolt, {"range": 12.0, "hit_delay": 0.45, "fx": {"shred": [0.15, 6.0]}, "color": red, "icon": "bolt"})),
		ClassData._sk(p, "umbrella_shade", "ร่มกันภัย", "กางร่มเวทย์คุ้มตัว พลังป้องกัน +35% โล่ดูดซับ 10% ของ HP นาน 1 นาที (เฉพาะตัว)", 5, 18, 30.0, "self", 0.0, {"fx": {"buff": {"def": 0.35, "shield": 0.1, "secs": 60.0}}, "anim": "Spellcast_Raise", "vfx": &"aura", "color": sky, "icon": "shield"}),
		ClassData._sk(p, "silken_canopy", "ม่านร่มไหมสวรรค์", "ม่านไหมเวทคลุมรอบตัว พลังป้องกัน +55% หลบหลีก +6% โล่ดูดซับ 15% ของ HP นาน 1 นาที (เฉพาะตัว)", 60, 60, 34.0, "self", 0.0, {"fx": {"buff": {"def": 0.55, "dodge": 0.06, "shield": 0.15, "secs": 60.0}}, "anim": "Spellcast_Raise", "vfx": &"aura", "color": violet, "icon": "shield"}),
		ClassData._sk(p, "heavenly_canopy", "ฉัตรแก้วคุ้มฟ้า", "ฉัตรแก้วเก้าชั้นลอยเหนือหัว ฟื้นฟู HP 20% พลังป้องกัน +75% หลบหลีก +8% โล่ดูดซับ 20% ของ HP นาน 1 นาที (เฉพาะตัว)", 88, 96, 40.0, "self", 0.0, {"fx": {"heal": 0.2, "buff": {"def": 0.75, "dodge": 0.08, "shield": 0.2, "secs": 60.0}}, "anim": "Spellcast_Raise", "vfx": &"aura", "color": gold, "icon": "shield"}),
		ClassData._sk(p, "petal_whirl", "ร่มหมุนกลีบร่วง", "กางร่มหมุนรอบตัว กลีบดอกไม้เวทเฉือนศัตรูรอบตัว", 10, 16, 8.0, "burst", 2.8, {"radius": 4.5, "hit_delay": 0.35, "anim": "2H_Melee_Attack_Spin", "vfx": &"light", "color": petal, "icon": "spin"}),
		ClassData._sk(p, "blossom_tempest", "พายุบุปผา", "ร่มหมุนเรียกพายุกลีบดอกไม้รอบตัว ศัตรูช้าลง 2 วินาที", 60, 60, 11.0, "burst", 6.6, {"radius": 6.0, "hit_delay": 0.4, "anim": "2H_Melee_Attack_Spin", "fx": {"slow": 2.0}, "vfx": &"light", "color": red, "icon": "spin"}),
		ClassData._sk(p, "hundred_blossom_vortex", "วังวนร้อยบุปผา", "วังวนดอกไม้ร้อยพันธุ์หมุนขึ้นฟ้ารอบตัว ศัตรูมึนงง 1 วินาที ช้าลง 3 วินาที", 85, 92, 13.0, "burst", 9.6, {"radius": 7.0, "hit_delay": 0.45, "anim": "2H_Melee_Attack_Spin", "fx": {"stun": 1.0, "slow": 3.0}, "vfx": &"light", "color": violet, "icon": "spin"}),
		ClassData._sk(p, "flying_parasol", "ร่มบินวน", "ปล่อยร่มเวทย์บินหมุนไปชนศัตรู 4 ตัวแล้ววนกลับเข้ามือ", 15, 20, 9.0, "chain", 3.3, {"hits": 4, "range": 11.0, "hit_delay": 0.3, "anim": "Spellcast_Shoot", "vfx": &"light", "color": red, "icon": "bolt"}),
		ClassData._sk(p, "twin_parasols", "ร่มคู่ร่ายรำ", "ร่มเวทย์คู่แดงฟ้าบินไขว้ชนศัตรู 6 ตัว ศัตรูอ่อนแรง 10% นาน 6 วินาที", 70, 70, 11.0, "chain", 5.6, {"hits": 6, "range": 12.0, "hit_delay": 0.32, "anim": "Spellcast_Shoot", "fx": {"weaken": [0.1, 6.0]}, "vfx": &"light", "color": sky, "icon": "bolt"}),
		ClassData._sk(p, "nine_parasols", "นพเก้าร่มสวรรค์", "ร่มเวทย์เก้าสีบินกวาดศัตรู 9 ตัว ศัตรูอ่อนแรง 15% นาน 8 วินาที", 90, 96, 13.0, "chain", 7.0, {"hits": 9, "range": 12.5, "hit_delay": 0.35, "anim": "Spellcast_Raise", "fx": {"weaken": [0.15, 8.0]}, "vfx": &"light", "color": gold, "icon": "bolt"}),
		ClassData._sk(p, "petal_rain", "ฝนบุปผาเวท", "โยนร่มขึ้นฟ้าโปรยฝนกลีบดอกไม้เวทลงพื้นที่เป้าหมาย ศัตรูช้าลง 2 วินาที", 20, 24, 10.0, "blast", 3.5, {"radius": 5.0, "range": 11.0, "hit_delay": 0.5, "anim": "Spellcast_Raise", "fx": {"slow": 2.0}, "vfx": &"light", "color": petal, "icon": "meteor"}),
		ClassData._sk(p, "star_petal_rain", "ฝนดาวบุปผา", "ร่มยักษ์บนฟ้าโปรยดาวและกลีบดอกไม้ถล่มพื้นที่กว้าง ศัตรูมึนงง 1 วินาที ช้าลง 3 วินาที", 80, 86, 15.0, "blast", 11.8, {"radius": 7.5, "range": 12.0, "hit_delay": 0.6, "anim": "Spellcast_Raise", "fx": {"stun": 1.0, "slow": 3.0}, "vfx": &"light", "color": violet, "icon": "meteor"}),
		ClassData._sk(p, "rain_dance", "ระบำเรียกฝน", "ร่ายรำกับร่มเรียกพลังสายฝน พลังโจมตี +25% วิ่งเร็ว +10% นาน 1 นาที (เฉพาะตัว)", 30, 24, 30.0, "self", 0.0, {"fx": {"buff": {"atk": 0.25, "speed": 0.1, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": sky, "icon": "bless"}),
		ClassData._sk(p, "rainbow_waltz", "วอลทซ์สายรุ้ง", "สายรุ้งพันรอบร่ม พลังโจมตี +40% คริติคอล +8% วิ่งเร็ว +10% นาน 1 นาที (เฉพาะตัว)", 60, 50, 34.0, "self", 0.0, {"fx": {"buff": {"atk": 0.4, "crit": 0.08, "speed": 0.1, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": petal, "icon": "bless"}),
		ClassData._sk(p, "sky_dancer", "นางรำเหนือเมฆา", "ร่ายรำเหนือเมฆ พลังโจมตี +55% คริติคอล +12% วิ่งเร็ว +15% นาน 1 นาที (เฉพาะตัว)", 84, 84, 40.0, "self", 0.0, {"fx": {"buff": {"atk": 0.55, "crit": 0.12, "speed": 0.15, "secs": 60.0}}, "anim": "Cheer", "vfx": &"aura", "color": gold, "icon": "bless"}),
		ClassData._sk(p, "prism_ray", "ลำแสงร่มสายรุ้ง", "กางร่มเล็งไปข้างหน้าแล้วยิงลำแสงสายรุ้งค้าง 10 วินาที เป็นแนวตรงทะลุศัตรูทุกตัวในแนว (เดินช้าลงขณะยิง กดซ้ำหรือใช้สกิลอื่นเพื่อหยุด)", 40, 50, 22.0, "beam", 14.0, {"range": 12.0, "beam": {"secs": 10.0, "tick": 0.5, "len": 13.0, "w": 1.1}, "hit_delay": 0.4, "anim": "Spellcasting", "vfx": &"light", "color": sky, "icon": "bolt"}),
		ClassData._sk(p, "aurora_ray", "มหาลำแสงออโรร่า", "ร่มเวทย์กางเต็มวง ยิงลำแสงออโรร่าขนาดยักษ์ค้าง 10 วินาที เป็นแนวตรงทะลุศัตรูทุกตัวในแนว เกราะแตก 15% ตลอดที่โดนยิง (เดินช้าลงขณะยิง กดซ้ำหรือใช้สกิลอื่นเพื่อหยุด)", 76, 100, 24.0, "beam", 36.0, {"range": 14.0, "beam": {"secs": 10.0, "tick": 0.5, "len": 16.0, "w": 1.7}, "hit_delay": 0.5, "anim": "Spellcasting", "fx": {"shred": [0.15, 2.0]}, "vfx": &"light", "color": violet, "icon": "bolt"}),
		ClassData._sk(p, "grand_parasol", "ร่มยักษ์ครอบฟ้า", "ร่มเวทย์ยักษ์หล่นจากฟ้าครอบศัตรูในพื้นที่เป้าหมาย มึนงง 1.2 วินาที", 50, 54, 14.0, "blast", 11.0, {"radius": 7.0, "range": 11.0, "hit_delay": 0.6, "anim": "Spellcast_Raise", "fx": {"stun": 1.2}, "vfx": &"light", "color": red, "icon": "meteor"}),
		ClassData._sk(p, "blossom_heaven", "สวรรค์หมื่นบุปผา", "ฟ้าทั้งผืนกลายเป็นร่มสวรรค์ กลีบดอกไม้หมื่นกลีบกับแสงรุ้งถล่มพื้นที่กว้างมาก ศัตรูมึนงง 1.5 วินาที อ่อนแรง 15% นาน 8 วินาที", 100, 160, 20.0, "blast", 19.0, {"radius": 10.0, "range": 13.0, "hit_delay": 0.9, "anim": "Spellcast_Long", "fx": {"stun": 1.5, "weaken": [0.15, 8.0]}, "vfx": &"light", "color": gold, "icon": "meteor"}),
	]


static func _x(base: Dictionary, more: Dictionary) -> Dictionary:
	var out := base.duplicate()
	out.merge(more, true)
	return out
