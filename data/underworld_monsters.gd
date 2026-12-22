class_name UnderworldMonsters
extends RefCounted

const TOUGH_HP := 10.0

const MONSTERS := {
	&"hell_reaper": {"toon": "hell_reaper", "name": "ยมทูตเคียวโซ่", "shade": "reaper", "model": "remaster/star/Skeleton_Mage_eclipse_reaper", "height": 3.3, "hover": 0.45, "hp": 2.5, "atk": 2.7, "def": 1.5, "speed": 3.3, "aggro": true, "attack": "melee",
		"color": Color("6ff2e0"), "behavior": "spin", "exp": 90.0, "gold": 110.0},
	&"hungry_preta": {"toon": "hungry_preta", "name": "เปรตปากเข็ม", "shade": "preta", "model": "remaster/flying/Ghost_Skull", "height": 5.4, "hp": 2.7, "atk": 2.6, "def": 1.4, "speed": 2.7, "aggro": true, "attack": "ranged",
		"color": Color("9be870"), "behavior": "mortar", "exp": 92.0, "gold": 112.0},
	&"hell_hound": {"toon": "hell_hound", "name": "สุนัขนรกเขี้ยวเพลิง", "shade": "hound", "model": "remaster/star/Wolf", "height": 2.5, "hp": 2.5, "atk": 2.8, "def": 1.6, "speed": 4.2, "aggro": true, "attack": "melee",
		"color": Color("ff7a2a"), "behavior": "pounce", "exp": 90.0, "gold": 110.0},
	&"bone_warden": {"toon": "bone_warden", "name": "ผู้คุมกระดูกเฝ้าตรวน", "shade": "warden", "model": "remaster/star/Skeleton_Warrior_eclipse_dreadknight", "height": 3.2, "hp": 2.6, "atk": 2.6, "def": 2.0, "speed": 3.0, "aggro": true, "attack": "melee",
		"color": Color("f0e2c0"), "behavior": "cleave", "exp": 91.0, "gold": 112.0},
	&"ox_guard": {"toon": "ox_guard", "name": "ยมบาลหัววัว", "shade": "ox", "model": "remaster/star/Bull", "height": 4.0, "hp": 3.0, "atk": 2.7, "def": 2.2, "speed": 2.9, "aggro": true, "attack": "melee",
		"color": Color("ff5a3a"), "behavior": "cleave", "exp": 96.0, "gold": 118.0},
	&"horse_guard": {"toon": "horse_guard", "name": "ยมบาลหัวม้า", "shade": "horse", "model": "remaster/star/Horse_White_sky_pegasus", "height": 4.1, "hp": 2.8, "atk": 2.8, "def": 1.9, "speed": 3.4, "aggro": true, "attack": "melee",
		"color": Color("5fa8ff"), "behavior": "lunge", "exp": 95.0, "gold": 116.0},
	&"lava_spirit": {"toon": "lava_spirit", "name": "ภูตลาวาเดือด", "shade": "lava", "model": "remaster/flying/Goleling", "height": 2.7, "hover": 0.55, "hp": 2.5, "atk": 2.9, "def": 1.3, "speed": 3.0, "aggro": true, "attack": "ranged",
		"color": Color("ffb02a"), "behavior": "volley", "exp": 90.0, "gold": 110.0},
	&"soul_wisp": {"toon": "soul_wisp", "name": "ดวงวิญญาณต้องโทษ", "shade": "wisp", "model": "remaster/flying/Ghost", "height": 1.7, "hover": 0.6, "hp": 0.12, "atk": 1.5, "def": 0.8, "speed": 3.6, "aggro": true, "attack": "ranged",
		"color": Color("7ff5e6"), "exp": 2.0, "gold": 3.0},
	&"judge_king": {"toon": "judge_king", "name": "พญามัจจุราช จอมตุลาการยมโลก", "shade": "judge", "model": "remaster/big/Demon", "height": 9.0, "hp": 25.0, "atk": 12.0, "def": 3.4, "speed": 3.0, "aggro": true, "attack": "melee", "boss": true, "cleave": 7.5,
		"color": Color("ff3b2f"), "behavior": "soul_chains", "behavior2": "copper_cauldron", "behavior3": "final_verdict", "alternate": true, "slam_every": 7.0,
		"exp": 400.0, "gold": 300.0},
}
const NORMALS: Array[StringName] = [&"hell_reaper", &"hungry_preta", &"hell_hound", &"bone_warden", &"ox_guard", &"horse_guard", &"lava_spirit"]
const HELPER: StringName = &"soul_wisp"
const BOSS: StringName = &"judge_king"

const BOSS_MOVES: Array[String] = ["soul_chains", "copper_cauldron", "final_verdict"]


static func has_monster(id: StringName) -> bool:
	return MONSTERS.has(id)


static func monster(id: StringName) -> Dictionary:
	var m: Dictionary = MONSTERS.get(id, {}).duplicate(true)
	if not m.is_empty():
		m.hp = float(m.hp) * TOUGH_HP
	return m
