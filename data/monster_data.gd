class_name MonsterData
extends RefCounted
## Monster templates (Quaternius models). Stats scale with level in [method stats_for].
##
##   model  path under assets/models/monsters
##   height target model height in metres
##   hp / atk / def  multipliers on the level curve
##   speed  walk speed (m/s); chase speed is faster
##   aggro  true = attacks on sight, false = fights back when hit
##   attack "melee" or "ranged"; color = projectile/ring colour
##   boss   boss monsters are bigger, tougher and hit harder
##   behavior / behavior2  field boss signature move, and its phase-2 variant (see BossAttack)
##   behavior on a normal monster: its signature move (see MobAttack)

const MONSTERS := {
	&"pink_slime": {"toon": "pink_slime", "name": "สไลม์ชมพู", "model": "blob/PinkBlob", "height": 1.0, "hp": 0.8, "atk": 0.8, "def": 0.8, "speed": 1.8, "aggro": false, "attack": "melee", "behavior": "pounce"},
	&"green_slime": {"toon": "green_slime", "name": "สไลม์เขียว", "model": "blob/GreenBlob", "height": 1.1, "hp": 1.0, "atk": 0.9, "def": 0.9, "speed": 1.9, "aggro": false, "attack": "melee", "behavior": "pounce"},
	&"wild_chicken": {"toon": "wild_chicken", "name": "ไก่ป่าจอมเกรี้ยวกราด", "model": "blob/Chicken", "height": 1.0, "hp": 0.9, "atk": 1.0, "def": 0.8, "speed": 2.6, "aggro": true, "attack": "melee", "behavior": "lunge"},
	&"yellow_frog": {"toon": "yellow_frog", "name": "กบพิษสีเหลือง", "model": "big/Frog", "height": 1.2, "hp": 1.1, "atk": 1.0, "def": 1.0, "speed": 2.2, "aggro": false, "attack": "melee", "behavior": "pounce"},
	&"cactus_hat": {"toon": "cactus_hat", "name": "กระบองเพชรหมวกใหญ่", "model": "blob/Cactoro", "height": 1.3, "hp": 1.2, "atk": 1.1, "def": 1.2, "speed": 1.8, "aggro": true, "attack": "ranged", "color": Color("6fe36b"), "behavior": "volley"},
	&"mush_baby": {"toon": "mush_baby", "name": "เห็ดน้อยจอมซน", "model": "blob/Mushnub", "height": 1.2, "hp": 1.0, "atk": 1.0, "def": 1.0, "speed": 1.9, "aggro": false, "attack": "melee", "behavior": "spin"},
	&"mush_king": {"toon": "mush_king", "name": "ราชาเห็ดยักษ์", "model": "big/MushroomKing", "height": 2.9, "hp": 9.0, "atk": 1.7, "def": 1.6, "speed": 2.0, "aggro": true, "attack": "melee", "boss": true, "behavior": "spore_bloom", "behavior2": "cap_stomp"},
	&"forest_orc": {"toon": "forest_orc", "name": "ออร์คป่า", "model": "big/Orc", "height": 1.8, "hp": 1.3, "atk": 1.2, "def": 1.2, "speed": 2.3, "aggro": true, "attack": "melee", "behavior": "cleave"},
	&"skull_orc": {"toon": "skull_orc", "name": "ออร์คกะโหลก", "model": "big/Orc_Skull", "height": 1.9, "hp": 1.5, "atk": 1.3, "def": 1.3, "speed": 2.3, "aggro": true, "attack": "melee", "behavior": "spin"},
	&"shadow_ninja": {"toon": "shadow_ninja", "name": "นินจาเงา", "model": "big/Ninja", "height": 1.7, "hp": 1.0, "atk": 1.5, "def": 1.0, "speed": 3.2, "aggro": true, "attack": "melee", "behavior": "lunge"},
	&"poison_bee": {"toon": "poison_bee", "name": "ผึ้งพิษ", "model": "flying/Armabee", "height": 1.0, "hp": 0.9, "atk": 1.1, "def": 0.9, "speed": 2.8, "aggro": true, "attack": "ranged", "hover": 1.2, "color": Color("c9e84a"), "behavior": "volley"},
	&"ghost": {"toon": "ghost", "name": "ผีเงาม่วง", "model": "flying/Ghost", "height": 1.5, "hp": 1.1, "atk": 1.3, "def": 0.9, "speed": 2.4, "aggro": true, "attack": "ranged", "hover": 1.0, "color": Color("b08aff"), "behavior": "mortar"},
	&"fire_dragon": {"toon": "fire_dragon", "name": "มังกรเพลิงผู้พิทักษ์", "model": "flying/Dragon_Evolved", "height": 3.5, "hp": 11.0, "atk": 1.9, "def": 1.7, "speed": 2.6, "aggro": true, "attack": "ranged", "boss": true, "hover": 0.8, "color": Color("ff6a2a"), "behavior": "flame_breath", "behavior2": "flame_fan"},
	# Desert
	&"sand_dino": {"toon": "sand_dino", "name": "ไดโนทราย", "model": "big/Dino", "height": 1.9, "hp": 1.4, "atk": 1.2, "def": 1.2, "speed": 2.4, "aggro": true, "attack": "melee", "tint": Color(1.25, 1.05, 0.7), "behavior": "pounce"},
	&"giant_cactus": {"toon": "giant_cactus", "name": "กระบองเพชรยักษ์", "model": "big/Cactoro", "height": 2.1, "hp": 1.5, "atk": 1.2, "def": 1.4, "speed": 1.9, "aggro": true, "attack": "ranged", "color": Color("8fe36b"), "behavior": "volley"},
	&"sand_wolf": {"toon": "sand_wolf", "name": "หมาป่าทราย", "model": "blob/Dog", "height": 1.2, "hp": 1.0, "atk": 1.3, "def": 1.0, "speed": 3.5, "aggro": true, "attack": "melee", "tint": Color(1.2, 1.0, 0.75), "behavior": "lunge"},
	&"desert_wizard": {"toon": "desert_wizard", "name": "พ่อมดทะเลทราย", "model": "blob/Wizard", "height": 1.6, "hp": 1.0, "atk": 1.5, "def": 1.0, "speed": 2.2, "aggro": true, "attack": "ranged", "color": Color("ffb04a"), "behavior": "mortar"},
	&"sand_birb": {"toon": "sand_birb", "name": "นกทรายจอมจิก", "model": "blob/Birb", "height": 1.3, "hp": 0.9, "atk": 1.3, "def": 0.9, "speed": 3.1, "aggro": true, "attack": "melee", "tint": Color(1.3, 1.0, 0.6), "behavior": "lunge"},
	&"sand_dragon": {"toon": "sand_dragon", "name": "มังกรทะเลทราย", "model": "flying/Dragon", "height": 3.4, "hp": 11.0, "atk": 1.9, "def": 1.7, "speed": 2.6, "aggro": true, "attack": "ranged", "boss": true, "hover": 0.8, "color": Color("ffc24a"), "tint": Color(1.4, 1.1, 0.6), "behavior": "quicksand", "behavior2": "sand_cross"},
	# Snow
	&"snow_bunny": {"toon": "snow_bunny", "name": "กระต่ายหิมะ", "model": "big/Bunny", "height": 1.4, "hp": 1.2, "atk": 1.2, "def": 1.1, "speed": 3.0, "aggro": false, "attack": "melee", "tint": Color(0.95, 1.0, 1.2), "behavior": "pounce"},
	&"yeti": {"toon": "yeti", "name": "เยติ", "model": "big/Yeti", "height": 2.4, "hp": 1.7, "atk": 1.4, "def": 1.3, "speed": 2.3, "aggro": true, "attack": "melee", "behavior": "cleave"},
	&"ice_fish": {"toon": "ice_fish", "name": "ปลาน้ำแข็งลอยฟ้า", "model": "big/Fish", "height": 1.3, "hp": 1.0, "atk": 1.4, "def": 1.0, "speed": 2.6, "aggro": true, "attack": "ranged", "hover": 1.0, "color": Color("7fe3ff"), "tint": Color(0.7, 1.0, 1.4), "behavior": "beam"},
	&"snow_pigeon": {"toon": "snow_pigeon", "name": "นกพิราบหิมะ", "model": "flying/Pigeon", "height": 1.1, "hp": 0.9, "atk": 1.3, "def": 0.9, "speed": 3.0, "aggro": true, "attack": "ranged", "hover": 1.3, "color": Color("e8f6ff"), "tint": Color(1.0, 1.05, 1.25), "behavior": "volley"},
	&"ice_bee": {"toon": "ice_bee", "name": "ผึ้งน้ำแข็ง", "model": "flying/Armabee_Evolved", "height": 1.3, "hp": 1.1, "atk": 1.4, "def": 1.0, "speed": 3.0, "aggro": true, "attack": "ranged", "hover": 1.2, "color": Color("8fe8ff"), "tint": Color(0.7, 0.95, 1.4), "behavior": "volley"},
	&"yeti_king": {"toon": "yeti_king", "name": "ราชายักษ์หิมะ", "model": "remaster/big/Yeti_yeti_king", "height": 4.0, "hp": 12.0, "atk": 2.0, "def": 1.8, "speed": 2.2, "aggro": true, "attack": "melee", "boss": true, "tint": Color(0.8, 0.95, 1.4), "behavior": "freeze_ring", "behavior2": "avalanche"},
	# Volcano
	&"fire_orc": {"toon": "fire_orc", "name": "ออร์คลาวา", "model": "blob/Orc", "height": 2.1, "hp": 1.5, "atk": 1.4, "def": 1.3, "speed": 2.4, "aggro": true, "attack": "melee", "tint": Color(1.5, 0.6, 0.5), "behavior": "cleave"},
	&"lava_dino": {"toon": "lava_dino", "name": "มังกรน้อยลาวา", "model": "big/Birb", "height": 2.2, "hp": 1.55, "atk": 1.4, "def": 1.3, "speed": 2.5, "aggro": true, "attack": "melee", "tint": Color(2.4, 1.0, 0.6), "behavior": "lunge"},
	&"ember_ghost": {"toon": "ember_ghost", "name": "วิญญาณถ่านเพลิง", "model": "flying/Glub_Evolved", "height": 1.6, "hp": 1.2, "atk": 1.5, "def": 1.0, "speed": 2.5, "aggro": true, "attack": "ranged", "hover": 1.0, "color": Color("ff7a2a"), "tint": Color(1.6, 0.8, 0.4), "behavior": "mortar"},
	&"magma_wizard": {"toon": "magma_wizard", "name": "จอมเวทแมกมา", "model": "flying/Hywirl", "height": 1.7, "hp": 1.2, "atk": 1.6, "def": 1.1, "speed": 2.2, "aggro": true, "attack": "ranged", "color": Color("ff5a2a"), "tint": Color(1.6, 0.6, 0.4), "hover": 1.0, "behavior": "beam"},
	&"flame_bee": {"toon": "flame_bee", "name": "ค้างคาวเปลวไฟ", "model": "flying/Goleling_Evolved", "height": 1.4, "hp": 1.1, "atk": 1.5, "def": 1.0, "speed": 3.0, "aggro": true, "attack": "ranged", "hover": 1.2, "color": Color("ffa03a"), "tint": Color(1.6, 0.8, 0.4), "behavior": "volley"},
	&"magma_dragon": {"toon": "magma_dragon", "name": "มังกรแมกมาจ้าวภูเขาไฟ", "model": "remaster/flying/Dragon_Evolved_magma_dragon", "height": 4.7, "hp": 14.0, "atk": 2.2, "def": 2.0, "speed": 2.6, "aggro": true, "attack": "ranged", "boss": true, "hover": 0.9, "color": Color("ff4a2a"), "tint": Color(1.05, 1.0, 0.95), "behavior": "lava_lines", "behavior2": "magma_geysers"},
	# Bloody graveyard
	&"bone_knight": {"toon": "bone_knight", "name": "อัศวินกระดูก", "model": "big/Tribal", "height": 2.3, "hp": 2.0, "atk": 1.7, "def": 1.6, "speed": 2.6, "aggro": true, "attack": "melee", "tint": Color(1.3, 1.3, 1.2), "behavior": "cleave"},
	&"grave_ghost": {"toon": "grave_ghost", "name": "วิญญาณสุสาน", "model": "flying/Ghost_Skull", "height": 1.7, "hp": 1.6, "atk": 1.9, "def": 1.1, "speed": 2.8, "aggro": true, "attack": "ranged", "hover": 1.0, "color": Color("8aa0ff"), "tint": Color(0.9, 1.0, 1.4), "behavior": "mortar"},
	&"blood_bat": {"toon": "blood_bat", "name": "ค้างคาวเลือด", "model": "flying/Goleling", "height": 1.5, "hp": 1.4, "atk": 1.9, "def": 1.1, "speed": 3.4, "aggro": true, "attack": "ranged", "hover": 1.3, "color": Color("ff4a5a"), "tint": Color(1.6, 0.5, 0.5), "behavior": "volley"},
	&"ghoul_hound": {"toon": "ghoul_hound", "name": "แมวผีดิบ", "model": "remaster/blob/CatGhoul", "height": 1.6, "hp": 1.7, "atk": 1.8, "def": 1.3, "speed": 3.9, "aggro": true, "attack": "melee", "tint": Color(0.7, 1.2, 0.8), "behavior": "lunge"},
	&"grave_witch": {"toon": "grave_witch", "name": "แม่มดสุสาน", "model": "flying/Squidle", "height": 1.8, "hp": 1.5, "atk": 2.1, "def": 1.2, "speed": 2.4, "aggro": true, "attack": "ranged", "color": Color("b06aff"), "tint": Color(0.9, 0.6, 1.4), "hover": 1.0, "behavior": "beam"},
	&"bone_lord": {"toon": "bone_lord", "name": "ราชาโครงกระดูกเลือด", "model": "remaster/big/Orc_Skull_bone_lord", "height": 4.4, "hp": 16.0, "atk": 2.6, "def": 2.2, "speed": 2.6, "aggro": true, "attack": "melee", "boss": true, "tint": Color(1.2, 0.7, 0.7), "behavior": "bone_spikes", "behavior2": "bone_rain"},
	# Poison swamp
	&"toxic_frog": {"toon": "toxic_frog", "name": "กบพิษมรณะ", "model": "remaster/big/FrogToxic", "height": 1.8, "hp": 2.1, "atk": 1.9, "def": 1.5, "speed": 2.8, "aggro": true, "attack": "melee", "tint": Color(0.7, 1.4, 0.6), "behavior": "pounce"},
	&"swamp_dino": {"toon": "swamp_dino", "name": "อสุรกายหนอง", "model": "big/Alien", "height": 2.5, "hp": 2.3, "atk": 2.0, "def": 1.7, "speed": 2.7, "aggro": true, "attack": "melee", "tint": Color(0.7, 1.3, 0.7), "behavior": "spin"},
	&"mud_fish": {"toon": "mud_fish", "name": "ปลาโคลนพิษ", "model": "blob/Fish", "height": 1.6, "hp": 1.7, "atk": 2.1, "def": 1.2, "speed": 2.9, "aggro": true, "attack": "ranged", "hover": 1.0, "color": Color("9ae04a"), "tint": Color(0.8, 1.2, 0.5), "behavior": "beam"},
	&"venom_mush": {"toon": "venom_mush", "name": "เห็ดพิษร้าย", "model": "blob/Mushnub_Evolved", "height": 1.9, "hp": 2.0, "atk": 1.9, "def": 1.6, "speed": 2.3, "aggro": true, "attack": "melee", "tint": Color(1.3, 0.7, 1.3), "behavior": "spin"},
	&"plague_bee": {"toon": "plague_bee", "name": "แมลงโรคระบาด", "model": "flying/Glub", "height": 1.4, "hp": 1.5, "atk": 2.2, "def": 1.2, "speed": 3.4, "aggro": true, "attack": "ranged", "hover": 1.2, "color": Color("b8e04a"), "tint": Color(0.8, 1.4, 0.5), "behavior": "volley"},
	&"toad_king": {"toon": "toad_king", "name": "ราชากบพิษ", "model": "remaster/big/FrogKing", "height": 4.4, "hp": 18.0, "atk": 2.8, "def": 2.4, "speed": 2.4, "aggro": true, "attack": "melee", "boss": true, "tint": Color(1.2, 0.6, 1.3), "behavior": "tongue_lash", "behavior2": "poison_pools"},
	# Storm peaks
	&"thunder_golem": {"toon": "thunder_golem", "name": "ยักษ์หินสายฟ้า", "model": "big/BlueDemon", "height": 3.0, "hp": 2.6, "atk": 2.2, "def": 2.0, "speed": 2.5, "aggro": true, "attack": "melee", "tint": Color(1.4, 1.4, 0.7), "behavior": "spin"},
	&"volt_pigeon": {"toon": "volt_pigeon", "name": "นกสายฟ้า", "model": "blob/Pigeon", "height": 1.4, "hp": 1.7, "atk": 2.4, "def": 1.3, "speed": 3.7, "aggro": true, "attack": "ranged", "hover": 1.4, "color": Color("fff06a"), "tint": Color(0.7, 1.3, 2.2), "behavior": "beam"},
	&"storm_ninja": {"toon": "storm_ninja", "name": "นินจาพายุ", "model": "blob/Ninja", "height": 2.1, "hp": 1.9, "atk": 2.6, "def": 1.4, "speed": 3.9, "aggro": true, "attack": "melee", "tint": Color(0.7, 0.9, 1.5), "behavior": "lunge"},
	&"volt_bunny": {"toon": "volt_bunny", "name": "ลิงสายฟ้า", "model": "big/Monkroose", "height": 1.8, "hp": 2.0, "atk": 2.3, "def": 1.6, "speed": 3.5, "aggro": true, "attack": "melee", "tint": Color(1.4, 1.3, 0.6), "behavior": "pounce"},
	&"storm_wizard": {"toon": "storm_wizard", "name": "จอมเวทพายุ", "model": "flying/Alpaking", "height": 1.9, "hp": 1.8, "atk": 2.7, "def": 1.4, "speed": 2.5, "aggro": true, "attack": "ranged", "color": Color("7ab8ff"), "tint": Color(0.6, 0.9, 1.6), "hover": 1.0, "behavior": "beam"},
	&"storm_dragon": {"toon": "storm_dragon", "name": "มังกรสายฟ้าคำราม", "model": "remaster/flying/Dragon_storm_dragon", "height": 4.6, "hp": 20.0, "atk": 3.0, "def": 2.7, "speed": 2.8, "aggro": true, "attack": "ranged", "boss": true, "hover": 0.9, "color": Color("7ab8ff"), "tint": Color(1.0, 1.05, 1.15), "behavior": "chain_lightning", "behavior2": "thunder_cage"},
	# Sunken sky city
	&"fallen_angel": {"toon": "fallen_angel", "name": "ทูตสวรรค์ตกต่ำ", "model": "flying/Demon", "height": 2.0, "hp": 2.3, "atk": 2.9, "def": 1.6, "speed": 3.0, "aggro": true, "attack": "ranged", "hover": 1.1, "color": Color("ffd84a"), "tint": Color(1.15, 1.08, 0.95), "behavior": "mortar"},
	&"gold_birb": {"toon": "gold_birb", "name": "นกทองคำ", "model": "remaster/blob/Birb_gold_birb", "height": 1.8, "hp": 2.2, "atk": 2.8, "def": 1.6, "speed": 3.8, "aggro": true, "attack": "melee", "tint": Color(1.8, 1.5, 0.6), "behavior": "lunge"},
	&"sun_dino": {"toon": "sun_dino", "name": "มังกรน้อยสุริยะ", "model": "cute/YellowDragon", "height": 2.8, "hp": 3.0, "atk": 2.7, "def": 2.2, "speed": 2.9, "aggro": true, "attack": "melee", "tint": Color(1.8, 1.6, 0.9), "behavior": "pounce"},
	&"sky_hound": {"toon": "sky_hound", "name": "กวางเมฆา", "model": "cute/Deer", "height": 1.9, "hp": 2.6, "atk": 2.9, "def": 1.9, "speed": 4.2, "aggro": true, "attack": "melee", "tint": Color(1.8, 1.8, 2.0), "behavior": "lunge"},
	&"sky_priest": {"toon": "sky_priest", "name": "นักบวชมืดเมฆา", "model": "flying/Alpaking_Evolved", "height": 2.0, "hp": 2.3, "atk": 3.2, "def": 1.7, "speed": 2.6, "aggro": true, "attack": "ranged", "color": Color("fff0a0"), "tint": Color(1.6, 1.5, 0.9), "hover": 1.0, "behavior": "mortar"},
	&"gold_dragon": {"toon": "gold_dragon", "name": "มังกรทองเทพเจ้า", "model": "remaster/flying/Dragon_Evolved_gold_dragon", "height": 5.4, "hp": 24.0, "atk": 3.3, "def": 3.0, "speed": 2.9, "aggro": true, "attack": "ranged", "boss": true, "hover": 1.0, "color": Color("ffd84a"), "tint": Color(1.1, 1.05, 0.95), "behavior": "solar_wedge", "behavior2": "sun_pillars"},
	# Abyss of hell
	&"hell_orc": {"toon": "hell_orc", "name": "ออร์คปีศาจ", "model": "big/Demon", "height": 2.8, "hp": 3.4, "atk": 3.2, "def": 2.5, "speed": 2.9, "aggro": true, "attack": "melee", "tint": Color(1.2, 0.5, 0.5), "behavior": "cleave"},
	&"abyss_ghost": {"toon": "abyss_ghost", "name": "ผีนรกอเวจี", "model": "remaster/flying/Ghost_abyss_ghost", "height": 2.2, "hp": 2.8, "atk": 3.6, "def": 1.8, "speed": 3.1, "aggro": true, "attack": "ranged", "hover": 1.1, "color": Color("ff4a6a"), "tint": Color(1.8, 0.4, 0.6), "behavior": "mortar"},
	&"demon_ninja": {"toon": "demon_ninja", "name": "นักรบเผ่าปีศาจ", "model": "remaster/big/Tribal_demon_ninja", "height": 2.4, "hp": 2.6, "atk": 3.9, "def": 1.9, "speed": 4.3, "aggro": true, "attack": "melee", "tint": Color(1.4, 0.5, 0.6), "behavior": "lunge"},
	&"hell_dino": {"toon": "hell_dino", "name": "สัตว์ประหลาดนรก", "model": "blob/GreenSpikyBlob", "height": 3.2, "hp": 3.6, "atk": 3.3, "def": 2.6, "speed": 3.0, "aggro": true, "attack": "melee", "tint": Color(1.6, 0.4, 0.4), "behavior": "spin"},
	&"hell_wizard": {"toon": "hell_wizard", "name": "ปีศาจหนวดนรก", "model": "remaster/cute/Cthulhu_hell_wizard", "height": 2.2, "hp": 2.8, "atk": 4.0, "def": 2.0, "speed": 2.7, "aggro": true, "attack": "ranged", "color": Color("ff3a5a"), "tint": Color(2.0, 0.7, 0.8), "behavior": "beam"},
	&"abyss_dragon": {"toon": "abyss_dragon", "name": "ราชามังกรอเวจี", "model": "remaster/flying/Dragon_Evolved_abyss_dragon", "height": 6.8, "hp": 30.0, "atk": 3.8, "def": 3.5, "speed": 3.0, "aggro": true, "attack": "ranged", "boss": true, "hover": 1.1, "color": Color("ff2a4a"), "tint": Color(1.0, 1.0, 1.05), "behavior": "inferno_spiral", "behavior2": "inferno_twin"},
	# Void of calamity (Lv.100 endgame farm): huge HP, heavy hits, rich drops.
	&"void_golem": {"toon": "void_golem", "name": "ยักษ์หินห้วงว่างเปล่า", "model": "remaster/big/BlueDemon_void_golem", "height": 3.6, "hp": 6.5, "atk": 4.6, "def": 4.6, "speed": 3.0, "aggro": true, "attack": "melee", "tint": Color(0.7, 0.5, 1.9), "exp": 4.0, "gold": 5.0, "behavior": "spin"},
	&"star_wraith": {"toon": "star_wraith", "name": "วิญญาณดาวดับ", "model": "remaster/flying/Ghost_Skull_star_wraith", "height": 2.8, "hp": 5.5, "atk": 5.6, "def": 3.4, "speed": 3.4, "aggro": true, "attack": "ranged", "hover": 1.2, "color": Color("9a7aff"), "tint": Color(0.9, 0.8, 1.6), "exp": 4.0, "gold": 5.0, "behavior": "mortar"},
	&"rift_stalker": {"toon": "rift_stalker", "name": "นักล่าช่องมิติ", "model": "remaster/big/Ninja_rift_stalker", "height": 3.0, "hp": 6.0, "atk": 6.0, "def": 3.8, "speed": 4.8, "aggro": true, "attack": "melee", "tint": Color(0.5, 1.7, 1.9), "exp": 4.0, "gold": 5.0, "behavior": "lunge"},
	&"tentacle_horror": {"toon": "tentacle_horror", "name": "อสูรหนวดอนันต์", "model": "cute/Cthulhu", "height": 3.2, "hp": 7.0, "atk": 5.2, "def": 4.0, "speed": 3.0, "aggro": true, "attack": "ranged", "color": Color("ff5af0"), "tint": Color(1.7, 0.5, 1.9), "exp": 4.0, "gold": 5.0, "behavior": "beam"},
	&"nova_drake": {"toon": "nova_drake", "name": "มังกรน้อยซูเปอร์โนวา", "model": "remaster/cute/YellowDragon_nova_drake", "height": 3.6, "hp": 7.5, "atk": 5.0, "def": 4.4, "speed": 3.4, "aggro": true, "attack": "melee", "tint": Color(1.9, 0.5, 0.9), "exp": 4.0, "gold": 5.0, "behavior": "pounce"},
	# The rare dragon of the zones flagged "rare_dragon" (RareDragon: its strength comes from
	# the field it visits, its crystal look from RareDragon.dress).
	&"prism_dragon": {"toon": "prism_dragon", "name": "มังกรแก้วเจ็ดสี", "celestial": "prism", "model": "remaster/flying/Dragon_Evolved_prism_dragon", "height": 4.8, "hp": 20.0, "atk": 3.0, "def": 2.7, "speed": 3.0, "aggro": true, "attack": "ranged", "boss": true, "hover": 1.0, "color": Color("9df7ff"), "behavior": "chain_lightning", "behavior2": "thunder_cage", "alternate": true, "slam_every": 5.0},
	&"void_emperor": {"toon": "void_emperor", "name": "จักรพรรดิแห่งห้วงวิบัติ", "model": "remaster/big/Demon_void_emperor", "height": 7.2, "hp": 45.0, "atk": 6.4, "def": 6.0, "speed": 3.4, "aggro": true, "attack": "melee", "boss": true, "tint": Color(0.8, 0.4, 2.2), "color": Color("b05aff"), "exp": 3.0, "gold": 6.0, "behavior": "rift_trail", "behavior2": "event_horizon"},
}


static func get_monster(id: StringName) -> Dictionary:
	if DivineRegionData.has_monster(id): return DivineRegionData.monster(id)
	if DrownedAbyssData.has_monster(id): return DrownedAbyssData.monster(id)
	if SkyIsleData.has_monster(id): return SkyIsleData.monster(id)
	if HeavenMonsters.has_monster(id): return HeavenMonsters.monster(id)
	if UnderworldMonsters.has_monster(id): return UnderworldMonsters.monster(id)
	if FoxShrineData.has_monster(id): return FoxShrineData.monster(id)
	if StoryChapter2.has_monster(id): return StoryChapter2.monster(id)
	if AscensionData.has_monster(id): return AscensionData.monster(id)
	if StarMonsters.has(id): return StarMonsters.get_monster(id)
	return MONSTERS.get(id, MONSTERS[&"pink_slime"])


## Per-field balance, measured with tests/tools/balance_probe.tscn against a
## hero in the middle of the field's levels wearing gear fit for it:
## [normal HP, normal attack, boss HP, boss attack] multipliers. Aims: a normal
## monster falls to 3 (meadow) .. 14 (void) basic hits, 25-35 in the star
## regions; it needs about 25 .. 14 hits to bring the hero down, a boss 8 .. 5;
## a boss takes 12 .. 90 strongest-skill hits.
const ZONE_TUNING := {
	&"meadow": [0.8427, 0.9152, 0.1354, 0.5725],
	&"dark_forest": [0.5666, 0.8712, 0.1904, 0.765],
	&"desert": [0.5263, 1.6776, 0.238, 1.7212],
	&"snow": [0.3953, 2.185, 0.2123, 2.3275],
	&"volcano": [0.3648, 2.9296, 0.1736, 3.3829],
	&"graveyard": [0.254, 3.0382, 0.1726, 3.8443],
	&"swamp": [0.1936, 4.1495, 0.1662, 5.2171],
	&"storm": [0.2138, 4.7835, 0.2019, 6.5071],
	&"sky": [0.1834, 6.5075, 0.2146, 11.2283],
	&"abyss": [0.1246, 6.7121, 0.1692, 12.0917],
	&"void": [0.0398, 4.6806, 0.147, 7.24],
	&"dawn_forest": [0.0978, 23.2094, 0.1348, 20.1817],
	&"crystal_valley": [0.094, 35.4653, 0.1497, 31.8467],
	&"sky_citadel": [0.1095, 48.1081, 0.186, 42.37],
	&"eclipse_realm": [0.1033, 65.8753, 0.134, 63.786],
	# The two ★200-300 fields share one band (EndgameFields).
	&"lotus_sanctum": EndgameFields.TUNING,
	&"drowned_abyss": EndgameFields.TUNING,
	# เกาะลอยฟ้าเทพมังกร: its own band, above them (SkyIsleData).
	&"sky_dragon_isle": SkyIsleData.TUNING,
	# ดินแดนเทวาลัย: above the isle (HeavenRealmData).
	&"heaven_realm": HeavenRealmData.TUNING,
	&"underworld": UnderworldData.TUNING,
	&"fox_shrine": FoxShrineData.TUNING,
}
## Late bosses gained boss health (index 2) when single-target skills began to
## out-hit area skills (ClassData.SINGLE_EDGE), so boss fights keep their length.
## From Lv.100 on monsters carry more health on top of ZONE_TUNING, growing from
## the Lv.100 void to the 200-star Lotus Sanctum (x2 .. x5 of what they had).
const LATE_HP := {
	&"void": 2.0, &"dawn_forest": 2.5, &"crystal_valley": 3.0,
	&"sky_citadel": 3.5, &"eclipse_realm": 4.0, &"lotus_sanctum": EndgameFields.LATE_HP, &"drowned_abyss": EndgameFields.LATE_HP,
	&"sky_dragon_isle": SkyIsleData.LATE_HP, &"heaven_realm": HeavenRealmData.LATE_HP,
	&"underworld": UnderworldData.LATE_HP,
	&"fox_shrine": FoxShrineData.LATE_HP,
}
## Gold in the ★ fields, [normal, boss] times the level curve's: a star hero kills far
## slower than in the Lv.100 void (WorldGear.kills_per_minute), so each kill pays more and an
## hour of plain hunting never pays less than one in the void. The void's own monsters and
## the underworld's carry their pay in their templates.
const STAR_GOLD := {
	&"dawn_forest": [5.0, 6.0], &"crystal_valley": [5.0, 6.0], &"sky_citadel": [5.5, 7.0], &"eclipse_realm": [6.0, 8.0],
	&"lotus_sanctum": [7.0, 3.0], &"drowned_abyss": [7.0, 3.0], &"sky_dragon_isle": [5.8, 3.0], &"heaven_realm": [4.8, 3.0],
}
static var _home_zone := {}
## The gems' share of the heroes' fighting, given back to the monsters when the gem system
## was removed, so a fight lasts as long as it did with gems: [monster level, what gems
## multiplied a hero's damage by (ATK x crit), what they multiplied its staying power by
## (HP x (100 + DEF))]. Measured with tests/tools/gem_share_probe.tscn: the world players of
## each band (by level up to Lv.100, then by stars), today's gear and set bonuses, against
## the time to kill and the hits to fall they had with gems (commit 344e10c) on their
## band's field: Lv.10 dark forest .. Lv.100 void, ★50 crystal valley (116, boss 125), ★150
## eclipse (140, boss 155), ★250 lotus (195, boss 210), ★400 / ★500 the realm of the gods
## (255 / 270, boss 285: shared, so between the two). A band's normal monsters and its boss
## take the same share (flat rows across both levels). The isle (★300) needs its own
## factors on top (SkyIsleData.TUNING). Linear between rows, flat past the last. stats_for
## divides monster HP by the damage factor and monster attack by the staying-power factor.
const GEM_SHARE := [
	[1, 1.0, 1.0], [10, 0.924, 0.926], [16, 0.924, 0.928], [20, 1.336, 1.353], [24, 1.336, 1.355],
	[40, 1.358, 1.308], [42, 1.358, 1.311], [60, 1.194, 1.294], [66, 1.194, 1.294],
	[80, 1.689, 1.283], [90, 1.689, 1.284], [100, 1.465, 1.301], [116, 1.475, 1.432],
	[125, 1.475, 1.433], [140, 1.806, 1.727], [155, 1.806, 1.728], [180, 2.367, 1.642],
	[210, 2.367, 1.642], [255, 2.833, 1.649], [270, 2.721, 2.264], [285, 2.777, 2.16],
]


## [damage, staying power] the gems once gave a hero who fights monsters of `level`
## (GEM_SHARE, linear between its rows).
static func gem_share(level: int) -> Vector2:
	var last: Array = GEM_SHARE[GEM_SHARE.size() - 1]
	if level >= int(last[0]):
		return Vector2(float(last[1]), float(last[2]))
	for k in range(1, GEM_SHARE.size()):
		var hi: Array = GEM_SHARE[k]
		if level <= int(hi[0]):
			var lo: Array = GEM_SHARE[k - 1]
			var f := clampf(float(level - int(lo[0])) / float(int(hi[0]) - int(lo[0])), 0.0, 1.0)
			return Vector2(lerpf(float(lo[1]), float(hi[1]), f), lerpf(float(lo[2]), float(hi[2]), f))
	return Vector2.ONE


## The field a monster lives in (its first camp or boss slot), for ZONE_TUNING.
static func home_zone(id: StringName) -> StringName:
	# The chapter 2 bosses fight with the tuning of the field they appear in.
	if StoryChapter2.has_monster(id):
		return StoryChapter2.home_of(id)
	# The trial guardian of บททดสอบเทวาลัย (AscensionData) fights as the top star field's boss.
	if AscensionData.has_monster(id):
		return AscensionData.home_of(id)
	if UnderworldMonsters.has_monster(id):
		return UnderworldData.ID
	if FoxShrineData.has_monster(id):
		return FoxShrineData.ID
	if _home_zone.is_empty():
		ZoneData.ensure()
		for zone_id in ZoneData.ZONES:
			if not ZONE_TUNING.has(zone_id):
				continue
			var zone: Dictionary = ZoneData.ZONES[zone_id]
			for camp in zone.get("camps", []):
				for mid in camp.monsters:
					if not _home_zone.has(mid): _home_zone[mid] = zone_id
			if zone.has("boss") and not _home_zone.has(zone.boss.monster):
				_home_zone[zone.boss.monster] = zone_id
	return _home_zone.get(id, &"")


## Level curve shared by every monster; the template and its field's tuning
## multiply it.
static func stats_for(id: StringName, level: int) -> Dictionary:
	var m := get_monster(id)
	var boss := bool(m.get("boss", false))
	var tune: Array = ZONE_TUNING.get(home_zone(id), [1.0, 1.0, 1.0, 1.0])
	var hp_tune := float(tune[2] if boss else tune[0]) * float(LATE_HP.get(home_zone(id), 1.0))
	var atk_tune := float(tune[3] if boss else tune[1])
	# Past Lv.50 the stat curve climbs at 60% speed so Lv.100 stays playable.
	var eff := float(level) if level <= 50 else 50.0 + float(level - 50) * 0.55
	# The gems' share given back (GEM_SHARE): heroes hit and last less without them.
	# The trial guardian keeps its own strength: it is a gate meant to stop some heroes.
	var gem := Vector2.ONE if AscensionData.has_monster(id) else gem_share(level)
	var pay: Array = STAR_GOLD.get(home_zone(id), [1.0, 1.0])
	return {
		"hp": maxi(1, int(round((38.0 + eff * eff * 3.0 + eff * 26.0) * float(m.hp) * 1.3 * hp_tune / gem.x))),
		"atk": maxi(1, int(round((5.0 + eff * 3.1) * float(m.atk) * 1.45 * atk_tune / gem.y))),
		"def": int(round((1.0 + eff * 1.5) * float(m.def))),
		"exp": int(round((10.0 + level * 9.0) * 1.15 * (8.0 if boss else 1.0) * float(m.get("exp", 1.0)))),
		"gold": int(round((3.0 + level * 3.0) * (10.0 if boss else 1.0) * float(m.get("gold", 1.0)) * float(pay[1 if boss else 0]))),
	}
