class_name ItemData
extends RefCounted
## Items: randomly generated equipment (6 slots, 4 rarities) and potions.
## An item is a plain Dictionary so it saves to JSON as-is.
##
## Equipment: { kind:"equip", uid, slot, base, name, rarity, level, class, stats{atk,def,hp,mp,crit}, price }
## Potions:   { kind:"potion", id, count }
## Costumes:  { kind:"costume", id (RewardShop.COSTUMES), rarity } a reward-shop costume (one piece, no
##            level or stats), worn in the costume slot (RewardShop.wear_from_bag); it goes
##            between the bag and the shared storage, never to a merchant, a trade or a stall
## Jewels:    { kind:"jewel", id ("purple" / "pink" / "chaos" / "feather"), count } spent at the forge (JEWELS);
##            the mount materials ("wolf_fang", ...) are jewels too, spent on mounts (MountData),
##            and so is the set core ("set_core") the forge makes 250★ set pieces from (SetGearData),
##            and so are the weekly rare collection's pieces ("wk<theme>_<rank>", WeeklyCollect)
##            and the Loy Krathong festival's materials, krathongs and costume piece ("lk_*", LoyKrathong)
## Books:     { kind:"book", id (a skill stage id), class, count } a skill book (SkillBook), read
##            by a hero of its class to learn that stage; stacks, sells, trades and stalls like a jewel

const SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet"]
const SLOT_NAMES := {"weapon": "อาวุธ", "armor": "เกราะ", "helm": "หมวก", "boots": "รองเท้า", "ring": "แหวน", "amulet": "สร้อย", "wings": "ปีก", "costume": "คอสตูม"}
## Every equipment slot on the paper doll (wings only drop from the Lv.100 boss).
const EQUIP_SLOTS: Array[String] = ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]

## Wings drop for the class being played: one model per class, a main stat
## that class fights with (rolled in a range) and one more bonus stat per rarity
## step (a common pair has the main stat only, a mythic pair has all four).
const WING_INFO := {
	"warrior": {"name": "ปีกใบมีด", "stat": "atk", "base": 210, "bonus": ["hp", "def", "crit", "mp"], "color": Color("c9d3e6")},
	"archer": {"name": "ปีกขนนกเอลฟ์", "stat": "atk", "base": 200, "bonus": ["crit", "hp", "mp", "def"], "color": Color("7fd66a")},
	"lancer": {"name": "ปีกมังกร", "stat": "atk", "base": 205, "bonus": ["crit", "hp", "def", "mp"], "color": Color("e0503a")},
	"mage": {"name": "ปีกอาร์เคน", "stat": "matk", "base": 215, "bonus": ["mp", "crit", "hp", "def"], "color": Color("9a6bff")},
	"summoner": {"name": "ปีกผีเสื้อวิญญาณ", "stat": "matk", "base": 205, "bonus": ["mp", "hp", "crit", "def"], "color": Color("5ad0e6")},
	"defender": {"name": "ปีกอีจิสเทพพิทักษ์", "stat": "atk", "base": 200, "bonus": ["def", "hp", "crit", "mp"], "color": Color("8fb8e0")},
	"assassin": {"name": "ปีกเงาราตรี", "stat": "atk", "base": 205, "bonus": ["crit", "hp", "def", "mp"], "color": Color("9a6bff")},
	# The Dark Lord wears a cape instead of wings: it floats the Lord like wings do.
	"darklord": {"name": "ผ้าคลุมราชันอีกา", "stat": "atk", "base": 205, "bonus": ["hp", "def", "crit", "mp"], "color": Color("b02a3a")},
	"priest": {"name": "ปีกนางฟ้า", "stat": "matk", "base": 195, "bonus": ["hp", "mp", "def", "crit"], "color": Color("f2d47a")},
	"bard": {"name": "ปีกโน้ตสวรรค์", "stat": "matk", "base": 205, "bonus": ["crit", "mp", "hp", "def"], "color": Color("ff8fcf")},
	# The Muay Thai fighter wears a ring robe instead of wings (CapeArt): satin red and gold.
	"muaythai": {"name": "ผ้าคลุมนักมวย", "stat": "atk", "base": 205, "bonus": ["hp", "crit", "def", "mp"], "color": Color("ff8a2a")},
	# The gunslinger's devil wings: the left white, the right black (GunslingerWingArt).
	"gunslinger": {"name": "ปีกเทพอสูรนักแม่นปืน", "stat": "matk", "base": 210, "bonus": ["crit", "mp", "hp", "def"], "color": Color("3ae0d8")},
}
## Old names of the Muay Thai fighter's wings, shown as their robes' names (name_of).
const RENAMED_WINGS := {"ปีกเพลิงประเจียด": "ผ้าคลุมนักมวย", "ปีกเพลิงมนตราดารา": "ผ้าคลุมมนตราดารา"}
## The Muay Thai fighter's weapon became knuckle dusters (สนับมือ, was นวม): pieces
## dropped before keep their stored name, shown under the new one (name_of). The tier
## names map one to one; star, set, divine and dragon names only change the word.
const RENAMED_WRAPS := {"นวมผ้าดิบ": "สนับมือเหล็กดิบ", "นวมผ้าแดง": "สนับมือเหล็กกล้า", "นวมผ้าคราม": "สนับมือเหล็กคราม", "นวมประเจียดเพลิง": "สนับมือหมุดเพลิง", "นวมหนังควายดำ": "สนับมือหมุดนิล", "นวมน้ำแข็ง": "สนับมือหมุดน้ำแข็ง", "นวมเงามืด": "สนับมือทองเงามืด", "นวมศักดิ์สิทธิ์": "สนับมือทองศักดิ์สิทธิ์", "นวมสายฟ้า": "สนับมือทองสายฟ้า", "นวมเทพมวย": "สนับมือทองเทพมวย"}
## Gear drops (monsters, bosses, the world boss, the arena prize, the star and divine
## regions, wings) come for every class, so pieces of other classes can be sold or set
## out on the hero's stall (PlayerStall): a piece is rolled for the hero's own class
## OWN_CLASS_DROP of the time, otherwise for one of the other classes, evenly
## (drop_class). Tune here. Boss chase pieces (BossLootData), quest, shop, forge and
## crafted pieces stay the hero's own class.
const OWN_CLASS_DROP := 0.3
## Bonus stat ranges a rarity step can add.
const WING_BONUS := {"hp": [300, 700], "mp": [150, 350], "crit": [0.02, 0.05], "def": [50, 120]}
## The priest's first wand names (old items are renamed to the modelled wands on load).
const LEGACY_WAND_NAMES := ["คทาไม้", "คทาเงิน", "คทาแสง", "คทาศักดิ์สิทธิ์", "คทาอรุณ", "คทามังกร", "คทาจันทราเงิน", "คทาเสราฟิม", "คทาเทวะ", "คทาเทพเจ้า"]
## Wing types from before class wings (old saves are converted on load).
const LEGACY_WING_KINDS: Array[String] = ["atk", "def", "hp", "matk"]
const WING_DROP_LEVEL := 100
## Legacy random drops remain capped at 20; authored star equipment reaches 200.
const MAX_GEAR_STAR := 200
const MAX_GEAR_LEVEL := 100 + MAX_GEAR_STAR
const RARITY_NAMES := ["ธรรมดา", "ดี", "หายาก", "ในตำนาน", "เทพนิยาย"]
const RARITY_COLORS := [Color("e6ecff"), Color("5ab8ff"), Color("ffc93c"), Color("c46bff"), Color("ff4a5e")]
const RARITY_ADJ := ["", "ชั้นดี", "ล้ำค่า", "แห่งตำนาน", "แห่งเทพนิยาย"]

## Names by base type, one per tier (a tier is 10 levels: Lv.1-10, 11-20 ... 91-100).
const NAMES := {
	"sword": ["ดาบอัศวิน", "ดาบเหล็กกล้า", "ดาบมิธริล", "ดาบราชวงศ์", "ดาบมังกรเพลิง", "ดาบน้ำแข็ง", "ดาบเงามืด", "ดาบศักดิ์สิทธิ์", "ดาบสายฟ้า", "ดาบเทพเจ้า"],
	"spear": ["หอกฝึกหัด", "หอกเหล็กกล้า", "หอกมิธริล", "หอกราชวงศ์", "หอกมังกรเพลิง", "หอกน้ำแข็ง", "หอกเงามืด", "หอกศักดิ์สิทธิ์", "หอกสายฟ้า", "หอกเทพเจ้า"],
	"dagger": ["มีดคู่ฝึกหัด", "มีดคู่เหล็กกล้า", "มีดคู่มิธริล", "มีดคู่ราชวงศ์", "มีดคู่เขี้ยวมังกรเพลิง", "มีดคู่น้ำแข็ง", "มีดคู่เงามืด", "มีดคู่ศักดิ์สิทธิ์", "มีดคู่สายฟ้า", "มีดคู่เทพเจ้า"],
	"scepter": ["คทาราชันฝึกหัด", "คทาราชันเหล็กกล้า", "คทาราชันมิธริล", "คทาราชันราชวงศ์", "คทาราชันมังกรเพลิง", "คทาราชันน้ำแข็ง", "คทาราชันเงามืด", "คทาราชันศักดิ์สิทธิ์", "คทาราชันสายฟ้า", "คทาจักรพรรดิเทพ"],
	"wraps": ["สนับมือเหล็กดิบ", "สนับมือเหล็กกล้า", "สนับมือเหล็กคราม", "สนับมือหมุดเพลิง", "สนับมือหมุดนิล", "สนับมือหมุดน้ำแข็ง", "สนับมือทองเงามืด", "สนับมือทองศักดิ์สิทธิ์", "สนับมือทองสายฟ้า", "สนับมือทองเทพมวย"],
	"pistol": ["ปืนคู่ฝึกหัด", "ปืนคู่เหล็กกล้า", "ปืนคู่มิธริล", "ปืนคู่ราชวงศ์", "ปืนคู่มังกรเพลิง", "ปืนคู่น้ำแข็ง", "ปืนคู่เงามืด", "ปืนคู่ศักดิ์สิทธิ์", "ปืนคู่สายฟ้า", "ปืนคู่เทพเจ้า"],
	"lute": ["พิณฝึกหัด", "พิณเหล็กกล้า", "พิณมิธริล", "พิณราชวงศ์", "พิณมังกรเพลิง", "พิณน้ำแข็ง", "พิณเงามืด", "พิณศักดิ์สิทธิ์", "พิณสายฟ้า", "พิณเทพเจ้า"],
	"greatshield": ["โล่ปราการไม้เหล็ก", "โล่ป้อมปราการเหล็กกล้า", "โล่กำแพงมิธริลคมใบ", "โล่ปราการราชองครักษ์", "โล่ป้อมเกล็ดมังกรเพลิง", "โล่ป้อมธารน้ำแข็ง", "โล่ปราการเงาอเวจี", "โล่กำแพงตะวันศักดิ์สิทธิ์", "โล่ป้อมอัสนีบาต", "โล่อีจิสเทพพิทักษ์"],
	"bow": ["ธนูล่าสัตว์", "ธนูเหล็กกล้า", "ธนูมิธริล", "ธนูราชวงศ์", "ธนูมังกรเพลิง", "ธนูน้ำแข็ง", "ธนูเงามืด", "ธนูศักดิ์สิทธิ์", "ธนูสายฟ้า", "ธนูเทพเจ้า"],
	"wand": ["คทาสามเณร", "คทาเหล็กศรัทธา", "คทาจันทร์มิธริล", "คทาราชาผู้ทรงศีล", "คทาสุริยะเพลิง", "คทาเกล็ดหิมะ", "คทาสุริยุปราคา", "คทากางเขนเทวา", "คทาดาราสายฟ้า", "คทาบัวสวรรค์"],
	"lantern": ["โคมกระดาษวิญญาณ", "โคมเหล็กผูกวิญญาณ", "โคมผลึกมิธริล", "โคมเจดีย์ราชันย์", "โคมกรงเล็บมังกร", "โคมวิญญาณน้ำแข็ง", "โคมยมโลก", "โคมเทวาผู้นำทาง", "โคมพายุอสนี", "โคมดวงดาวสวรรค์"],
	"staff": ["คทาฝึกหัด", "คทาเหล็กกล้า", "คทามิธริล", "คทาราชวงศ์", "คทามังกรเพลิง", "คทาน้ำแข็ง", "คทาเงามืด", "คทาศักดิ์สิทธิ์", "คทาสายฟ้า", "คทาเทพเจ้า"],
	"armor": ["เสื้อผ้าหนา", "เสื้อหนัง", "เสื้อเกราะโซ่", "เสื้อเกราะเหล็ก", "เสื้อเกราะอัศวิน", "เสื้อเกราะมังกร", "เสื้อเกราะอสูรสายฟ้า", "เสื้อเกราะทูตสวรรค์", "เสื้อเกราะเทพสงคราม", "เสื้อเกราะตำนานนิรันดร์"],
	"helm": ["หมวกผ้า", "หมวกหนัง", "หมวกเหล็ก", "หมวกอัศวิน", "หมวกเพลิง", "หมวกมังกร", "หมวกอสูรสายฟ้า", "มงกุฎทูตสวรรค์", "มงกุฎเทพสงคราม", "มงกุฎตำนานนิรันดร์"],
	"boots": ["รองเท้าผ้า", "รองเท้าหนัง", "รองเท้าเหล็ก", "รองเท้าลมพัด", "รองเท้าเพลิง", "รองเท้ามังกร", "รองเท้าสายฟ้า", "รองเท้าปีกทูตสวรรค์", "รองเท้าเทพสงคราม", "รองเท้าตำนานนิรันดร์"],
	"ring": ["แหวนทองแดง", "แหวนเงิน", "แหวนทอง", "แหวนทับทิม", "แหวนมรกต", "แหวนมังกร", "แหวนสายฟ้า", "แหวนทูตสวรรค์", "แหวนเทพสุริยะ", "แหวนตำนานนิรันดร์"],
	"amulet": ["สร้อยเชือก", "สร้อยเงิน", "สร้อยทอง", "สร้อยไข่มุก", "สร้อยอัญมณี", "สร้อยมังกร", "สร้อยสายฟ้า", "สร้อยเสราฟิม", "สร้อยเทพสงคราม", "สร้อยตำนานนิรันดร์"],
}

const POTIONS := {
	"hp_s": {"name": "ยาเลือดเล็ก", "desc": "ฟื้นฟู HP 120", "hp": 120, "price": 25, "color": Color("ff5a6e")},
	"hp_m": {"name": "ยาเลือดกลาง", "desc": "ฟื้นฟู HP 350", "hp": 350, "price": 70, "color": Color("ff3a5a")},
	"hp_l": {"name": "ยาเลือดใหญ่", "desc": "ฟื้นฟู HP 900", "hp": 900, "price": 180, "color": Color("e0203f")},
	"hp_xl": {"name": "ยาเลือดยักษ์", "desc": "ฟื้นฟู HP 3,000", "hp": 3000, "price": 600, "color": Color("c0102f")},
	"hp_war": {"name": "ยาเลือดสงคราม", "desc": "ฟื้นฟู HP 5,000", "hp": 5000, "price": 1500, "color": Color("d8142f")},
	"hp_xxl": {"name": "ยาเลือดเทพ", "desc": "ฟื้นฟู HP 9,000", "hp": 9000, "price": 1800, "color": Color("a00828")},
	"hp_god": {"name": "ยาเลือดมหาเทพ", "desc": "ฟื้นฟู HP 20,000", "hp": 20000, "price": 4000, "color": Color("7a0a2a")},
	"mp_xl": {"name": "ยามานายักษ์", "desc": "ฟื้นฟู MP 1,200", "mp": 1200, "price": 600, "color": Color("1038c0")},
	"mp_xxl": {"name": "ยามานาเทพ", "desc": "ฟื้นฟู MP 3,600", "mp": 3600, "price": 1800, "color": Color("0828a0")},
	"mp_s": {"name": "ยามานาเล็ก", "desc": "ฟื้นฟู MP 60", "mp": 60, "price": 25, "color": Color("5a9bff")},
	"mp_m": {"name": "ยามานากลาง", "desc": "ฟื้นฟู MP 180", "mp": 180, "price": 70, "color": Color("3a7bff")},
	"mp_l": {"name": "ยามานาใหญ่", "desc": "ฟื้นฟู MP 450", "mp": 450, "price": 180, "color": Color("2050e0")},
	"town_scroll": {"name": "ใบวาร์ปกลับเมือง", "desc": "วาร์ปกลับหมู่บ้านทันที", "town": true, "price": 120, "color": Color("c9ffb0")},
	# Halloween event drop only (WorldEvents.HALLOWEEN_DROP), never sold in shops.
	# Every map's monsters drop it (Candy.DROP_CHANCE), never sold in shops.
	"candy": {"name": "ลูกกวาด", "desc": "EXP x2 + โอกาสดรอปไอเท็มและเพชรทุกชนิด x1.5 นาน 1 ชั่วโมง (นับเวลาจริง ออกจากเกมเวลาก็ยังเดิน · กินได้ทีละเม็ด · ใช้ร่วมกับกล่องซานต้าได้ คูณกัน) · มอนทุกตัวทุกแมพดรอป 1%", "candy": true, "price": 200, "color": Color("ff5f9e")},
	"halloween": {"name": "น้ำยาฮาโลวีน", "desc": "สุ่ม EXP x2 หรือ x3 + โจมตี 10% + ดรอป 10% นาน 1 ชั่วโมง (นับเวลาจริง ออกจากเกมเวลาก็ยังเดิน)", "exp_boost": true, "price": 500, "color": Color("ff8a1f")},
}
## The Halloween potion: EXP x2 or x3 (an even roll) for EXP_BOOST_TIME seconds.
const EXP_BOOST_MULTS := [2, 3]
const EXP_BOOST_TIME := 3600

## Gems that go into equipment sockets. Stat gems raise a stat by a share of it (so a
## gem matters at Lv.10 and at ★200 alike; topaz adds crit chance); special gems give
## an ability (crit damage, lifesteal, cooldown, EXP and drops). values = by size.
## Five sizes; three of a size fuse into the next at the forge (Game.fuse_gem).
const GEMS := {
	"ruby": {"name": "ทับทิม", "stat": "atk", "values": [0.01, 0.02, 0.035, 0.05, 0.07], "color": Color("ff4a5a"), "special": false},
	"emerald": {"name": "มรกต", "stat": "hp", "values": [0.015, 0.03, 0.05, 0.07, 0.10], "color": Color("4ae07a"), "special": false},
	"amethyst": {"name": "อเมทิสต์", "stat": "def", "values": [0.015, 0.03, 0.05, 0.07, 0.10], "color": Color("c46bff"), "special": false},
	"sapphire": {"name": "ไพลิน", "stat": "matk", "values": [0.01, 0.02, 0.035, 0.05, 0.07], "color": Color("4a9bff"), "special": false},
	"topaz": {"name": "บุษราคัม", "stat": "crit", "values": [0.005, 0.01, 0.015, 0.02, 0.03], "color": Color("ffd23c"), "special": false},
	"onyx": {"name": "นิลดำ", "stat": "crit_dmg", "values": [0.05, 0.10, 0.15, 0.22, 0.30], "color": Color("6b6b8a"), "special": true},
	"pearl": {"name": "มุกจันทรา", "stat": "lifesteal", "values": [0.005, 0.01, 0.015, 0.025, 0.035], "color": Color("f2f0ff"), "special": true},
	"opal": {"name": "โอปอลกาลเวลา", "stat": "cdr", "values": [0.02, 0.04, 0.06, 0.09, 0.12], "color": Color("7ff0e0"), "special": true},
	"tourmaline": {"name": "ทัวร์มาลีนนำโชค", "stat": "fortune", "values": [0.03, 0.06, 0.10, 0.15, 0.20], "color": Color("ff8fd8"), "special": true},
}
const STAT_GEMS: Array[String] = ["ruby", "emerald", "amethyst", "sapphire", "topaz"]
const SPECIAL_GEMS: Array[String] = ["onyx", "pearl", "opal", "tourmaline"]
## The order gems are listed in (the bag grid, the forge's ใส่อัญมณี picker): by the stat
## they give, attack first (ATK, magic ATK, DEF, HP, crit), then the ability gems.
const GEM_ORDER: Array[String] = ["ruby", "sapphire", "amethyst", "emerald", "topaz", "onyx", "pearl", "opal", "tourmaline"]
const GEM_SIZES := ["เล็ก", "กลาง", "ใหญ่", "สมบูรณ์แบบ", "ตำนาน"]
const GEM_MAX_SIZE := 4
## Fusing three gems of a size into the next: chance by the size fused from, and gold.
const GEM_FUSE_CHANCE := [1.0, 1.0, 0.7, 0.4]
const GEM_FUSE_GOLD := [200, 800, 3000, 12000]
## Sockets: rare gear comes with 1, epic 2, legendary 3; a drill (สว่านเจาะ) opens one
## more on any piece up to MAX_SOCKETS, and +15 opens a fourth.
const MAX_SOCKETS := 3
## Three gems of one type filling a piece's sockets resonate: those gems count this much more.
const GEM_RESONANCE := 0.2
## Twelve or more of one stat gem worn give its set ability (HeroStats.gem_set).
const GEM_SET_COUNT := 12
const GEM_SETS := {
	"ruby": {"name": "เลือดเดือด", "desc": "HP ต่ำกว่า 30%: พลังโจมตี +25% (สายกายภาพเท่านั้น)"},
	"amethyst": {"name": "ป้อมปราการ", "desc": "HP ต่ำกว่า 50%: พลังป้องกัน +20%"},
	"emerald": {"name": "ชีวิตอมตะ", "desc": "ฟื้น HP 2% ทุก 5 วินาที"},
	"sapphire": {"name": "สายน้ำมนตรา", "desc": "ฟื้น MP 2% ทุก 3 วินาที"},
	"topaz": {"name": "ตาเหยี่ยว", "desc": "คริติคอล +5%"},
}
const STAT_LABELS := {"atk": "พลังโจมตี", "def": "พลังป้องกัน", "hp": "HP", "mp": "MP", "crit": "คริติคอล", "matk": "พลังโจมตีเวทย์",
	"crit_dmg": "ดาเมจคริติคอล", "lifesteal": "ดูดเลือด", "cdr": "ลดคูลดาวน์", "fortune": "EXP และของดรอป"}
const SET_NAMES := ["", "ชุดนักเดินทาง", "ชุดนักล่า", "ชุดอัศวิน", "ชุดเพลิงฟ้า", "ชุดมังกร", "ชุดอสูรสายฟ้า", "ชุดเทวทูต", "ชุดเทพสงคราม", "ชุดตำนานนิรันดร์"]
const SET_SLOTS := ["weapon", "armor", "helm", "boots"]
const MAX_PLUS := 15
## Forge jewels, dropped by monsters in every levelling field (JEWEL_DROP per kill):
## a purple jewel takes a piece from +0 to +6 and never fails, a pink jewel takes it on
## to +7, +8 and +9 at 50%, and +10 to +15 take a purple, a pink and a chaos jewel
## each, one more of each every step, at falling odds (ENHANCE_HIGH: +10 at 50% down
## to +15 at 25%). A failed try
## uses up the jewels and the piece keeps its grade. A chaos jewel and a feather craft
## Lv.100 wings into the class's 100★ wings (StarWingData.CRAFT_CHANCE).
const JEWELS := {
	"purple": {"name": "เพชรม่วง", "color": Color("b06bff"), "price": 400},
	"pink": {"name": "เพชรชมพู", "color": Color("ff79c6"), "price": 900},
	"chaos": {"name": "เพชรชาออส", "color": Color("ffd23f"), "price": 1500},
	"feather": {"name": "ขนนก", "color": Color("bfe6ff"), "price": 4000},
	"drill": {"name": "สว่านเจาะ", "color": Color("c9d4e0"), "price": 3000},
	# Mount materials (MountData: each mount's own, dropped per kill, MountData.DROP).
	"wolf_fang": {"name": "เขี้ยวหมาป่าสายฟ้า", "color": Color("8fb0ff"), "price": 3000},
	"stag_antler": {"name": "เขากวางเรืองแสง", "color": Color("7fe7d8"), "price": 5000},
	"griffin_plume": {"name": "ขนปีกกริฟฟิน", "color": Color("f2c35a"), "price": 8000},
	"drake_scale": {"name": "เกล็ดมังกรเพลิง", "color": Color("ff6a3d"), "price": 20000},
	# The one material of every 250-star set piece (SetGearData.CRAFT_COST), dropped
	# in the 200-300 star fields.
	"set_core": {"name": "แก่นเทพหลอมเซต", "color": Color("5cf2e6"), "price": 50000},
	# The 250-star set's ring and amulet need these (SetGearData.recipe), dropped in
	# the two 200-300 star fields (EndgameFields.SCALE_*).
	"lotus_scale": {"name": "เกล็ดบัวดารา", "color": Color("f8a8dc"), "price": 30000},
	# The 500-star set's material (Star500Gear.CRAFT_CORES), dropped in ดินแดนเทวาลัย
	# (Star500Gear.drop) and forged with gold into any piece of the hero's own set.
	"heaven_core": {"name": "แก่นเทวาลัย", "color": Color("ffe07a"), "price": 80000},
	# The mechanics dungeon's material (DungeonData.SCALE): dropped by its boss only and
	# exchanged at the tomb keeper for dungeon-only gear.
	"dragon_scale": {"name": "เกล็ดมังกรโบราณ", "color": Color("5cf28a"), "price": 40000},
	# เกาะลอยฟ้าเทพมังกร only (SkyIsleLoot): the treasure chest (opened from the bag), the
	# costume fragment (50 make ชุดเทพมังกร) and the egg of the mount มังกรฟ้าเทพ.
	"dragon_chest": {"name": "กล่องสมบัติเทพมังกร", "color": Color("ffc93c"), "price": 20000},
	"dragon_fragment": {"name": "ชิ้นส่วนชุดเทพมังกร", "color": Color("4fe0b0"), "price": 60000},
	"sky_dragon_egg": {"name": "ไข่มังกรฟ้าเทพ", "color": Color("9af0e0"), "price": 300000},
	# The weekly rare collection (WeeklyCollect): wk<theme>_<rank>, eight themes of five
	# pieces from common (0) to legendary (4), coloured by rank (WeeklyCollect.RANK_COLORS / PRICES).
	"wk0_0": {"name": "ดอกดาวเรือง", "color": Color("9fe8a0"), "price": 3000}, "wk0_1": {"name": "เทียนหอมพราย", "color": Color("6fc0ff"), "price": 8000}, "wk0_2": {"name": "กระทงจิ๋วนำโชค", "color": Color("ffd23a"), "price": 20000}, "wk0_3": {"name": "โคมลอยทองคำ", "color": Color("c46bff"), "price": 50000}, "wk0_4": {"name": "จันทร์เพ็ญแก้ว", "color": Color("ff5a7a"), "price": 150000},
	"wk1_0": {"name": "ฝุ่นดาว", "color": Color("9fe8a0"), "price": 3000}, "wk1_1": {"name": "เศษดาวตก", "color": Color("6fc0ff"), "price": 8000}, "wk1_2": {"name": "ผลึกดาวหาง", "color": Color("ffd23a"), "price": 20000}, "wk1_3": {"name": "หัวใจอุกกาบาต", "color": Color("c46bff"), "price": 50000}, "wk1_4": {"name": "ดาวเหนือนิรันดร์", "color": Color("ff5a7a"), "price": 150000},
	"wk2_0": {"name": "ขี้เถ้าเพลิง", "color": Color("9fe8a0"), "price": 3000}, "wk2_1": {"name": "ขนนกฟีนิกซ์", "color": Color("6fc0ff"), "price": 8000}, "wk2_2": {"name": "เปลวไฟนิรันดร์", "color": Color("ffd23a"), "price": 20000}, "wk2_3": {"name": "น้ำตาฟีนิกซ์", "color": Color("c46bff"), "price": 50000}, "wk2_4": {"name": "ไข่ฟีนิกซ์ทองคำ", "color": Color("ff5a7a"), "price": 150000},
	"wk3_0": {"name": "เปลือกหอยสังข์", "color": Color("9fe8a0"), "price": 3000}, "wk3_1": {"name": "เกล็ดนางเงือก", "color": Color("6fc0ff"), "price": 8000}, "wk3_2": {"name": "ปะการังเลือด", "color": Color("ffd23a"), "price": 20000}, "wk3_3": {"name": "ไข่มุกราตรี", "color": Color("c46bff"), "price": 50000}, "wk3_4": {"name": "ตรีศูลจ้าวสมุทร", "color": Color("ff5a7a"), "price": 150000},
	"wk4_0": {"name": "ใบไม้เรืองแสง", "color": Color("9fe8a0"), "price": 3000}, "wk4_1": {"name": "ปีกผีเสื้อพราย", "color": Color("6fc0ff"), "price": 8000}, "wk4_2": {"name": "น้ำค้างจันทรา", "color": Color("ffd23a"), "price": 20000}, "wk4_3": {"name": "ดอกบัวแก้ว", "color": Color("c46bff"), "price": 50000}, "wk4_4": {"name": "มงกุฎราชินีภูต", "color": Color("ff5a7a"), "price": 150000},
	"wk5_0": {"name": "เกล็ดหิมะคริสตัล", "color": Color("9fe8a0"), "price": 3000}, "wk5_1": {"name": "เขี้ยวหมาป่าน้ำแข็ง", "color": Color("6fc0ff"), "price": 8000}, "wk5_2": {"name": "ผลึกน้ำแข็งพันปี", "color": Color("ffd23a"), "price": 20000}, "wk5_3": {"name": "หัวใจธารน้ำแข็ง", "color": Color("c46bff"), "price": 50000}, "wk5_4": {"name": "มงกุฎราชันหิมะ", "color": Color("ff5a7a"), "price": 150000},
	"wk6_0": {"name": "เหรียญทองโบราณ", "color": Color("9fe8a0"), "price": 3000}, "wk6_1": {"name": "ด้วงสคารับ", "color": Color("6fc0ff"), "price": 8000}, "wk6_2": {"name": "ม้วนปาปิรุส", "color": Color("ffd23a"), "price": 20000}, "wk6_3": {"name": "ดวงตาเทพสุริยะ", "color": Color("c46bff"), "price": 50000}, "wk6_4": {"name": "หน้ากากฟาโรห์ทองคำ", "color": Color("ff5a7a"), "price": 150000},
	"wk7_0": {"name": "ประกายสายฟ้า", "color": Color("9fe8a0"), "price": 3000}, "wk7_1": {"name": "ขนอินทรีพายุ", "color": Color("6fc0ff"), "price": 8000}, "wk7_2": {"name": "ผลึกเมฆฝน", "color": Color("ffd23a"), "price": 20000}, "wk7_3": {"name": "กลองเทพสายฟ้า", "color": Color("c46bff"), "price": 50000}, "wk7_4": {"name": "หัวใจพายุนิรันดร์", "color": Color("ff5a7a"), "price": 150000},
	# The Loy Krathong festival (LoyKrathong): its materials (lk_leaf .. lk_scale, dropped
	# during the festival), the four krathongs made of them (lk_k0 .. lk_k3, floated at the
	# pier) and the festival costume's piece (lk_piece).
	"lk_leaf": {"name": "ใบตอง", "color": Color("7ad06a"), "price": 2000}, "lk_lotus": {"name": "ดอกบัว", "color": Color("ff8fc8"), "price": 5000},
	"lk_candle": {"name": "เทียนทอง", "color": Color("ffd23a"), "price": 15000}, "lk_scale": {"name": "เกล็ดพญานาค", "color": Color("5cf2d0"), "price": 60000},
	"lk_k0": {"name": "กระทงใบตอง", "color": Color("7ad06a"), "price": 8000}, "lk_k1": {"name": "กระทงดอกบัว", "color": Color("ff8fc8"), "price": 20000},
	"lk_k2": {"name": "กระทงทองคำ", "color": Color("ffd23a"), "price": 50000}, "lk_k3": {"name": "กระทงเทพนาคา", "color": Color("5cf2d0"), "price": 150000},
	"lk_piece": {"name": "ชิ้นส่วนชุดลอยกระทง", "color": Color("ffc24a"), "price": 20000},
	# The Christmas and New Year festival (Christmas): the gift box monsters drop during it
	# (opened from the bag) and the Santa costume's piece (xm_piece).
	"xm_gift": {"name": "กล่องของขวัญ", "color": Color("ff4a5a"), "price": 500},
	"xm_piece": {"name": "ชิ้นส่วนชุดซานต้า", "color": Color("f4f4ff"), "price": 10000},
	# The Santa box (SantaBox): from the weekly collection's exchange; opened from the bag it
	# rolls an hour of EXP / item drop / jewel drop x3 or x5.
	"santa_box": {"name": "กล่องซานต้า", "color": Color("e3263a"), "price": 5000},
}
## Drop chance per kill in every levelling field.
const JEWEL_DROP := {"purple": 0.01, "pink": 0.005, "chaos": 0.01}
## Feathers drop only in fields of FEATHER_STARS stars and up: 0.1% in the
## first such field, +0.1% for every further field (every 50 stars).
const FEATHER_DROP := 0.001
const FEATHER_STARS := 50


## Feather drop chance per kill in a field of `stars` stars (0 below FEATHER_STARS).
static func feather_chance(stars: int) -> float:
	if stars < FEATHER_STARS:
		return 0.0
	return FEATHER_DROP * float(1 + (stars - FEATHER_STARS) / FEATHER_STARS)

static var _uid := 0


## "Lv.80", or "Lv.100 ดาว2" for gear above Lv.100 (worn with paragon levels).
static func level_text(level: int) -> String:
	if level <= 100:
		return "Lv.%d" % level
	return "Lv.100 ดาว%d" % (level - 100)


static func tier_for(level: int) -> int:
	return clampi((level - 1) / 10, 0, 9)


static func base_for(slot: String, class_id: StringName) -> String:
	if slot == "weapon":
		return String(ClassData.get_class_data(class_id).weapon_kind)
	return slot


## The class a dropped piece is made for (OWN_CLASS_DROP): [param own] or, otherwise,
## one of the other ClassData.IDS evenly.
static func drop_class(own: StringName, rng: RandomNumberGenerator) -> StringName:
	if rng.randf() < OWN_CLASS_DROP:
		return own
	var others: Array[StringName] = []
	for id in ClassData.IDS:
		if id != own:
			others.append(id)
	return others[rng.randi() % others.size()]


## The class a piece of gear is locked to ("" = any class): its "class", "star_class"
## or "set_gear". Potions, gems and jewels belong to everyone.
static func gear_class(item: Dictionary) -> String:
	if item.get("kind", "") != "equip":
		return ""
	for key in ["class", "star_class", "set_gear"]:
		var cls := String(item.get(key, ""))
		if cls != "":
			return cls
	return ""


## "ของอาชีพ <ชื่ออาชีพ>" for gear locked to a class other than [param cls] ("" when
## anyone of [param cls] can wear it). Shown in a muted colour (CLASS_TAG_COLOR) in the
## bag, the shops, the storage, the stall and the loot pickup text.
static func class_tag(item: Dictionary, cls: String) -> String:
	# A skill book is read only by its class ("ตำราอาชีพ ..." for another class's).
	var locked := String(item.get("class", "")) if SkillBook.is_item(item) else gear_class(item)
	if locked == "" or locked == cls:
		return ""
	var data: Variant = ClassData.CLASSES.get(StringName(locked))
	return "ของอาชีพ %s" % (String(data.name) if data is Dictionary else locked)


const CLASS_TAG_COLOR := UIPalette.TEXT_MUTED
## A skill book's name / tile colour (parchment gold).
const BOOK_COLOR := Color(0.93, 0.8, 0.5)


static func make_uid() -> String:
	_uid += 1
	return "%x%04x" % [int(Time.get_unix_time_from_system()), (_uid * 7919 + randi()) % 0xFFFF]


static func potion(id: String, count := 1) -> Dictionary:
	return {"kind": "potion", "id": id, "count": count}


static func is_stackable(item: Dictionary) -> bool:
	return item.get("kind", "") in ["potion", "gem", "jewel", SkillBook.KIND]


## A reward-shop costume item (RewardShop.costume_item).
static func is_costume(item: Variant) -> bool:
	return item is Dictionary and item.get("kind", "") == "costume"


# --- item lock ("ล็อก") ------------------------------------------------------------
## The field a locked item carries ("lock": true; gone when unlocked). A locked item is
## never sold (one, a count, multi-select, the merchant's bulk buttons, auto-sell), set on
## the stall, traded, or used up as a material (forging, fusing, set crafting, sockets);
## it still moves to and from the storage with its lock.
const LOCK_KEY := "lock"
const LOCK_TEXT := "ไอเทมนี้ล็อกอยู่ (ปลดล็อกก่อน)"
const LOCK_BADGE_COLOR := Color(1.0, 0.82, 0.3)
## The line the detail panel and the tile tooltip show for a locked item.
const LOCK_NOTE := "ล็อกอยู่ · ขาย ตั้งแผง แลกเปลี่ยน หรือใช้เป็นวัตถุดิบไม่ได้"


static func is_locked(item: Variant) -> bool:
	return item is Dictionary and (item as Dictionary).get(LOCK_KEY, false) == true


## Whether the player may lock [param item]: anything in the bag or storage but a costume
## (a costume is never sold or traded anyway).
static func can_lock(item: Variant) -> bool:
	return item is Dictionary and not is_costume(item) and String((item as Dictionary).get("kind", "")) in ["equip", "potion", "gem", "jewel", SkillBook.KIND]


## Sets or clears the lock on [param item] (a live bag/storage entry).
static func set_locked(item: Dictionary, on: bool) -> void:
	if on and can_lock(item):
		item[LOCK_KEY] = true
	else:
		item.erase(LOCK_KEY)


## The small gold padlock drawn on a locked item's bag tile / storage row (drawn, not a
## glyph: the game's fonts carry no emoji).
static func lock_badge(px := 22.0) -> Control:
	var c := Control.new()
	c.name = "LockBadge"
	c.custom_minimum_size = Vector2(px, px)
	c.size = Vector2(px, px)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.tooltip_text = LOCK_NOTE
	c.draw.connect(func():
		var s := c.size.x
		var edge := Color(0, 0, 0, 0.85)
		var top := Vector2(s * 0.5, s * 0.44)
		c.draw_arc(top, s * 0.25, PI, TAU, 18, edge, s * 0.21, true)
		c.draw_arc(top, s * 0.25, PI, TAU, 18, LOCK_BADGE_COLOR, s * 0.11, true)
		var body := Rect2(s * 0.14, s * 0.44, s * 0.72, s * 0.5)
		c.draw_rect(body.grow(s * 0.06), edge)
		c.draw_rect(body, LOCK_BADGE_COLOR)
		c.draw_circle(Vector2(s * 0.5, s * 0.64), s * 0.08, Color(0.3, 0.2, 0.05))
		c.draw_rect(Rect2(s * 0.46, s * 0.66, s * 0.08, s * 0.16), Color(0.3, 0.2, 0.05)))
	return c


## A stack joining another keeps the lock of either (a locked pile stays locked).
static func merge_lock(into: Dictionary, from: Dictionary) -> void:
	if is_locked(from):
		into[LOCK_KEY] = true


## The text on a bag / slot tile under the icon: "×5" for a stack, the level ("Lv.80",
## "ดาว50" above Lv.100) for gear, "คอสตูม" for a costume and nothing for anything else
## (a thing without a level never reads "Lv.0").
static func tile_text(item: Dictionary) -> String:
	if is_stackable(item):
		return "×%d" % int(item.get("count", 1))
	if is_costume(item):
		# The crown's costume (MazeCrown) counts down on its tile.
		return MazeCrown.tile_left(int(item.get("expires", 0))) if MazeCrown.is_crown_item(item) else "คอสตูม"
	if item.get("kind", "") == "equip" and int(item.get("level", 0)) > 0:
		return level_text(int(item.level)).replace("Lv.100 ", "")
	return ""


static func jewel(id: String, count := 1) -> Dictionary:
	return {"kind": "jewel", "id": id, "count": count}


static func gem(gem_id: String, size: int, count := 1) -> Dictionary:
	return {"kind": "gem", "id": "%s_%d" % [gem_id, size], "count": count}


## {name, stat, value, color, size, type, special} of a gem item.
static func gem_info(item: Dictionary) -> Dictionary:
	var bits := String(item.id).split("_")
	var base: Dictionary = GEMS[bits[0]]
	var size := clampi(int(bits[1]), 0, GEM_MAX_SIZE)
	return {"name": "%s%s" % [base.name, GEM_SIZES[size]], "stat": base.stat, "value": base.values[size], "color": base.color,
		"size": size, "type": bits[0], "special": bool(base.special)}


## Where a gem id sorts in GEM_ORDER then by size (small first): type * 10 + size.
static func gem_sort_key(gem_id: String) -> int:
	var bits := gem_id.split("_")
	var at := GEM_ORDER.find(bits[0])
	return (at if at >= 0 else GEM_ORDER.size()) * 10 + (int(bits[1]) if bits.size() > 1 else 0)


## "+3.5%": a gem's value as a share (no stat name).
static func gem_value_text(info: Dictionary, scale := 1.0) -> String:
	return "+%s%%" % String.num(float(info.value) * scale * 100.0, 1).trim_suffix(".0")


## "พลังโจมตี +3.5%" for a gem (every gem value is a share).
static func gem_effect_text(info: Dictionary, scale := 1.0) -> String:
	return "%s +%s%%" % [STAT_LABELS.get(info.stat, info.stat), String.num(float(info.value) * scale * 100.0, 1).trim_suffix(".0")]


## Who a stat gem works for (HeroStats.gem_works): physical attack and magic attack are
## apart, so a ruby gives a magic class nothing and a sapphire's attack is a magic
## class's only (its MP share counts for everyone). "" for the other gems.
const GEM_CLASS_NOTES := {
	"atk": "สายกายภาพเท่านั้น · ไม่มีผลกับสายเวทย์",
	"matk": "โจมตีเวทย์ใช้กับสายเวทย์เท่านั้น · MP เพิ่มเท่ากันทุกอาชีพ",
}


static func gem_class_note(info: Dictionary) -> String:
	return String(GEM_CLASS_NOTES.get(String(info.get("stat", "")), ""))


## A gem's tooltip: its effect and, for ruby and sapphire, who it works for.
static func gem_tooltip(info: Dictionary, scale := 1.0) -> String:
	var note := gem_class_note(info)
	return "%s: %s%s" % [info.name, gem_effect_text(info, scale), "" if note == "" else " (%s)" % note]


## Whether the hero being played is a magic class (HeroStats.is_magic; false with none).
static func viewer_magic() -> bool:
	return Game.has_profile and HeroStats.is_magic(Game.profile)


## How many sockets a piece can have (MAX_SOCKETS, one more at +15).
static func max_sockets(item: Dictionary) -> int:
	return MAX_SOCKETS + (1 if int(item.get("plus", 0)) >= 15 else 0)


## True when a piece's sockets are all filled by one gem type (3 or more): resonance.
static func resonates(item: Dictionary) -> bool:
	var gems: Array = item.get("gems", [])
	if gems.size() < 3 or gems.size() < int(item.get("sockets", 0)):
		return false
	var first := String(gems[0]).split("_")[0]
	for g in gems:
		if String(g).split("_")[0] != first:
			return false
	return true


static func sockets_for(rarity: int) -> int:
	return [0, 0, 1, 2, 3][clampi(rarity, 0, 4)]


static func set_id_for(slot: String, rarity: int, tier: int) -> String:
	return "set%d" % tier if (slot in SET_SLOTS and rarity >= 1 and tier >= 1) else ""


static func set_label(set_id: String) -> String:
	if set_id.begins_with("setgear_"):
		return SetGearData.set_label(set_id.get_slice("_", 1))
	if set_id.begins_with("divine_"):
		return DivineGearData.set_label(set_id.get_slice("_", 1))
	if set_id.begins_with("star_"):
		var parts := set_id.split("_")
		return StarGearData.set_label(parts[1], int(parts[2])) if parts.size() == 3 else ""
	return SET_NAMES[clampi(int(set_id.trim_prefix("set")), 0, 9)] if set_id != "" else ""


## Chance (0-1) of the next +1 at the forge from grade `plus` (see JEWELS): +11 to +15
## get harder each step (ENHANCE_HIGH).
static func enhance_chance(plus: int) -> float:
	if plus < 6:
		return 1.0
	if plus < 9:
		return 0.5
	return float(ENHANCE_HIGH[clampi(plus - 9, 0, ENHANCE_HIGH.size() - 1)][0])


## +10 .. +15: [chance, jewels of each kind] for the step from +9, +10, ... : a purple,
## a pink and a chaos jewel for +10, one more of each every step up to six of each for +15.
const ENHANCE_HIGH := [[0.5, 1], [0.45, 2], [0.4, 3], [0.35, 4], [0.3, 5], [0.25, 6]]


## The jewels the next +1 takes, {"purple": n, "pink": n} (and "chaos" from +10).
static func enhance_cost(item: Dictionary) -> Dictionary:
	var plus := int(item.get("plus", 0))
	if plus < 6:
		return {"purple": 1, "pink": 0}
	if plus < 9:
		return {"purple": 0, "pink": 1}
	var n := int(ENHANCE_HIGH[clampi(plus - 9, 0, ENHANCE_HIGH.size() - 1)][1])
	return {"purple": n, "pink": n, "chaos": n}


## "เพชรม่วง 3 + เพชรชมพู 2" for a cost.
static func jewel_cost_text(cost: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id in ["purple", "pink", "chaos"]:
		if int(cost.get(id, 0)) > 0:
			parts.append("%s %d เม็ด" % [JEWELS[id].name, int(cost[id])])
	return " + ".join(parts)


## Stat multiplier of a rarity; the mythic tier jumps well above legendary.
static func rarity_mult(rarity: int, per: float) -> float:
	return 1.0 + per * rarity + (per * 1.5 if rarity >= 4 else 0.0)


## Rolls rarity. [param boost] shifts odds towards better items (bosses).
static func roll_rarity(rng: RandomNumberGenerator, boost := 0.0) -> int:
	var r := rng.randf() - boost
	if r < 0.0008 - boost * 0.8:
		return 4
	if r < 0.012:
		return 3
	if r < 0.07:
		return 2
	if r < 0.30:
		return 1
	return 0


## Base stat power of gear. Up to Lv.100 it grows 2.2 per level; star gear
## (Lv.101-300, worn with ★) grows 0.9 per level so a 200-star piece is about
## 1.8x a Lv.100 one, not 3x: damage numbers stay readable at the top.
static func gear_power(level: int) -> float:
	if level <= 100:
		return 4.0 + float(level) * 2.2
	return 224.0 + float(level - 100) * 0.9

## The slot's own stats before any bonus line. [param roll] only scales the
## attack of a weapon and the defence of an armour, as it always has.
static func main_stats(slot: String, level: int, rarity: int, roll := 1.0) -> Dictionary:
	var power := gear_power(level)
	var stats := {}
	match slot:
		"weapon":
			stats["atk"] = int(round(power * rarity_mult(rarity, 0.22) * roll))
		"armor":
			stats["def"] = int(round(power * 0.75 * rarity_mult(rarity, 0.2) * roll))
			stats["hp"] = int(round(level * 5.0 * rarity_mult(rarity, 0.2)))
		"helm":
			stats["def"] = int(round(power * 0.4 * rarity_mult(rarity, 0.2)))
			stats["hp"] = int(round(level * 3.0 * rarity_mult(rarity, 0.2)))
		"boots":
			stats["def"] = int(round(power * 0.3 * rarity_mult(rarity, 0.2)))
			stats["hp"] = int(round(level * 2.0 * rarity_mult(rarity, 0.2)))
		"ring":
			stats["atk"] = int(round(power * 0.3 * rarity_mult(rarity, 0.2)))
			stats["crit"] = snappedf(0.01 + level * 0.0004 * (1.0 + rarity * 0.3), 0.001)
		"amulet":
			stats["mp"] = int(round(level * 4.0 * rarity_mult(rarity, 0.2)))
			stats["hp"] = int(round(level * 4.0 * rarity_mult(rarity, 0.2)))
	return stats


## What one bonus line adds to [param key].
static func bonus_line(key: String, level: int) -> Variant:
	var power := gear_power(level)
	match key:
		"hp": return int(level * 4.0 + 6)
		"mp": return int(level * 2.0 + 4)
		"crit": return snappedf(0.006 + level * 0.0002, 0.001)
		"atk": return int(power * 0.12 + 1)
		_: return int(power * 0.1 + 1)


## Stats of a piece whose grade is fixed by its tier instead of by luck: the
## slot's own stats plus the bonus lines spread evenly over all five stats
## ([param lines] of them, the average a random piece would carry), then one
## shared [param roll] on everything. Every stat therefore grows with the
## level, so a piece of a higher tier is better in each stat as long as the
## roll spread (about 8%) is smaller than the gap between the tiers.
static func tiered_stats(slot: String, level: int, rarity: int, lines: float, roll: float) -> Dictionary:
	var stats := main_stats(slot, level, rarity)
	for key in ["hp", "mp", "crit", "atk", "def"]:
		var extra: float = float(bonus_line(key, level)) * lines / 5.0
		stats[key] = float(stats.get(key, 0)) + extra
	for key in stats:
		stats[key] = snappedf(float(stats[key]) * roll, 0.001) if key == "crit" else int(round(float(stats[key]) * roll))
	return stats


static func generate(level: int, class_id: StringName, rng: RandomNumberGenerator, rarity := -1, slot := "") -> Dictionary:
	level = clampi(level, 1, MAX_GEAR_LEVEL)
	if slot == "":
		var weights := [28.0, 26.0, 14.0, 14.0, 9.0, 9.0]
		var roll := rng.randf() * 100.0
		for i in SLOTS.size():
			roll -= weights[i]
			if roll <= 0.0:
				slot = SLOTS[i]
				break
		if slot == "":
			slot = "weapon"
	if rarity < 0:
		rarity = roll_rarity(rng)
	var base := base_for(slot, class_id)
	var tier := tier_for(level)
	var power := gear_power(level)
	var stats := main_stats(slot, level, rarity, rng.randf_range(0.92, 1.08) if slot in ["weapon", "armor"] else 1.0)
	var bonus_pool := ["hp", "mp", "crit", "atk", "def"]
	for i in rarity:
		var key: String = bonus_pool[rng.randi() % bonus_pool.size()]
		var total: Variant = stats.get(key, 0) + bonus_line(key, level)
		stats[key] = snappedf(float(total), 0.001) if key == "crit" else total
	var names: Array = NAMES[base]
	var base_name: String = names[tier]
	var adjective: String = RARITY_ADJ[rarity]
	return {
		"kind": "equip", "uid": make_uid(), "slot": slot, "base": base,
		"plus": 0, "sockets": sockets_for(rarity), "gems": [], "set": set_id_for(slot, rarity, tier),
		"name": (base_name + " " + adjective).strip_edges(), "rarity": rarity, "level": level,
		"class": String(class_id) if slot == "weapon" else "",
		"stats": stats, "price": int(power * 5.0 * (1.0 + rarity * 1.1)),
	}


## A level-100 pair of class wings. The main stat rolls in a range; each rarity
## step adds one bonus stat (HP, MP, crit, def) from the class's pool.
static func wings(rng: RandomNumberGenerator, class_id := "", rarity := -1) -> Dictionary:
	if not WING_INFO.has(class_id):
		class_id = "warrior" if class_id != "" else WING_INFO.keys()[rng.randi() % WING_INFO.size()]
	var info: Dictionary = WING_INFO[class_id]
	if rarity < 0:
		var r := rng.randf()
		rarity = 4 if r < 0.03 else (3 if r < 0.12 else (2 if r < 0.30 else (1 if r < 0.60 else 0)))
	rarity = clampi(rarity, 0, 4)
	var roll := rng.randf_range(0.8, 1.2) * (1.0 + 0.04 * rarity)
	var stats := {}
	stats[info.stat] = int(round(float(info.base) * roll))
	var pool: Array = (info.bonus as Array).duplicate()
	for i in rarity:
		var key: String = pool.pop_at(rng.randi() % pool.size())
		var span: Array = WING_BONUS[key]
		stats[key] = snappedf(rng.randf_range(span[0], span[1]), 0.001) if key == "crit" else rng.randi_range(span[0], span[1])
	return {
		"kind": "equip", "uid": make_uid(), "slot": "wings", "base": "wings", "wing": class_id,
		"plus": 0, "sockets": sockets_for(rarity), "gems": [], "set": "",
		"name": ("%s %s" % [info.name, RARITY_ADJ[rarity]]).strip_edges(), "rarity": rarity, "level": WING_DROP_LEVEL,
		"class": class_id, "stats": stats, "price": int(20000.0 * roll * (1.0 + 0.5 * rarity)),
	}


## Old (pre-class) wings become the class wings of [param class_id] with a fresh
## roll at the same rarity; plus and gems carry over.
## Physical and magic attack apart (HeroStats.gem_works): a ruby gives a magic class
## nothing, so every ruby socketed in a magic class's worn gear becomes a sapphire of the
## same size (Game.migrate_gem_split once per save; Rival for the sheets it fights with).
## Loose rubies in the bag stay as they are. Returns how many were changed.
## [param magic]: whether the wearer is a magic class (null: read from the profile).
static func magic_rubies_to_sapphires(profile: Dictionary, magic: Variant = null) -> int:
	if not (HeroStats.is_magic(profile) if magic == null else bool(magic)) or not profile.get("equip") is Dictionary:
		return 0
	var changed := 0
	for slot in profile.equip:
		var item: Variant = profile.equip[slot]
		if not item is Dictionary or not (item as Dictionary).get("gems") is Array:
			continue
		var gems: Array = item.gems
		for i in gems.size():
			var bits := String(gems[i]).split("_")
			if bits.size() == 2 and bits[0] == "ruby":
				gems[i] = "sapphire_" + bits[1]
				changed += 1
	return changed


static func migrate_wings(item: Dictionary, class_id: String) -> void:
	if item.get("slot", "") != "wings" or WING_INFO.has(String(item.get("wing", ""))):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(String(item.get("uid", "")))
	var fresh := wings(rng, class_id, clampi(int(item.get("rarity", 2)), 0, 4))
	for key in ["wing", "class", "stats", "name", "price"]:
		item[key] = fresh[key]
	item["sockets"] = maxi(int(fresh.sockets), (item.get("gems", []) as Array).size())


static func name_of(item: Dictionary) -> String:
	if item.get("kind", "") == "potion":
		return POTIONS[item.id].name
	if item.get("kind", "") == "jewel":
		return JEWELS[item.id].name
	if item.get("kind", "") == "gem":
		return gem_info(item).name
	if SkillBook.is_item(item):
		return SkillBook.name_of(item)
	if is_costume(item):
		return String(RewardShop.COSTUMES.get(String(item.get("id", "")), {}).get("name", "คอสตูม"))
	var plus := int(item.get("plus", 0))
	var label := str(item.get("name", "?"))
	if String(item.get("wing", "")) == "muaythai":
		# The Muay Thai fighter's wings became robes: pieces dropped before keep their old name.
		for old in RENAMED_WINGS:
			label = label.replace(old, String(RENAMED_WINGS[old]))
	elif String(item.get("base", "")) == "wraps" and label.begins_with("นวม"):
		var head := label.get_slice(" ", 0)
		label = String(RENAMED_WRAPS.get(head, "สนับมือ" + head.trim_prefix("นวม"))) + label.substr(head.length())
	return ("+%d " % plus if plus > 0 else "") + label


static func color_of(item: Dictionary) -> Color:
	if LegendWings.is_item(item):
		return LegendWings.COLOR
	if DragonGearData.is_item(item):
		return DragonGearData.COLOR
	if Star500Gear.is_item(item):
		return Star500Gear.COLOR
	if item.get("kind", "") == "potion":
		return POTIONS[item.id].color
	if item.get("kind", "") == "jewel":
		return JEWELS[item.id].color
	if item.get("kind", "") == "gem":
		return gem_info(item).color
	if SkillBook.is_item(item):
		return BOOK_COLOR
	return RARITY_COLORS[clampi(int(item.get("rarity", 0)), 0, RARITY_COLORS.size() - 1)]


## Price of one unit (stackables) or the whole item.
static func unit_sell_price(item: Dictionary) -> int:
	if not is_stackable(item):
		return sell_price(item)
	var single := item.duplicate()
	single["count"] = 1
	return sell_price(single)


static func sell_price(item: Dictionary) -> int:
	# The Legendary Guild Wings have no price: never sold, consigned or set out on a stall.
	if LegendWings.is_item(item):
		return 0
	# A reward-shop costume is never sold (no merchant, stall or consignment takes it).
	if is_costume(item):
		return 0
	if item.get("kind", "") == "jewel":
		return int(JEWELS[item.id].price * 0.4) * int(item.get("count", 1))
	if item.get("kind", "") == "gem":
		var g := gem_info(item)
		return (40 if g.special else 20) * int(pow(3.0, g.size)) * int(item.get("count", 1))
	if item.get("kind", "") == "potion":
		return int(POTIONS[item.id].price * 0.4) * int(item.get("count", 1))
	if SkillBook.is_item(item):
		return SkillBook.sell_price(item) * int(item.get("count", 1))
	return int(int(item.get("price", 1)) * (0.35 + 0.15 * int(item.get("plus", 0))))


static func buy_price(item: Dictionary) -> int:
	if item.get("kind", "") == "potion":
		return int(POTIONS[item.id].price)
	if item.get("kind", "") == "jewel":
		return int(JEWELS[item.id].price)
	if SkillBook.is_item(item):
		return SkillBook.price(SkillBook.stage(String(item.get("id", ""))))
	return int(int(item.get("price", 1)) * 1.2)


const COSTUME_NOTE := "ใส่ในช่องคอสตูม · ไม่แทนชุดเกราะ"
const COSTUME_MOVE_NOTE := "ไม่มีค่าพลัง ใส่ได้ทุกอาชีพ · ฝากคลังส่งให้ตัวละครอื่นได้ · ขาย แลกเปลี่ยน หรือวางแผงไม่ได้"


## Lines like "ATK +24" for tooltips.
static func stat_lines(item: Dictionary) -> Array[String]:
	var lines: Array[String] = []
	if item.get("kind", "") == "potion":
		lines.append(POTIONS[item.id].desc)
		return lines
	if SkillBook.is_item(item):
		lines.append(SkillBook.desc_of(item))
		return lines
	if is_costume(item):
		var e: Dictionary = RewardShop.COSTUMES.get(String(item.get("id", "")), {})
		if MazeCrown.is_crown_item(item):
			# The crown's costume ends with the crown: the countdown first.
			lines.append("จำกัดเวลา · %s" % MazeCrown.left_text(int(item.get("expires", 0))))
		if e.has("desc"):
			lines.append(String(e.desc))
		lines.append(COSTUME_NOTE)
		lines.append(MazeCrown.NOTE if MazeCrown.is_crown_item(item) else COSTUME_MOVE_NOTE)
		return lines
	if item.get("kind", "") == "gem":
		var info := gem_info(item)
		lines.append("ใส่ช่องอัญมณี: " + gem_effect_text(info))
		if gem_class_note(info) != "":
			lines.append(gem_class_note(info))
		if info.size < GEM_MAX_SIZE:
			lines.append("รวม 3 เม็ดเป็น%s ที่ช่างตีเหล็ก (สำเร็จ %d%%)" % [GEM_SIZES[info.size + 1], int(GEM_FUSE_CHANCE[info.size] * 100.0)])
		if GEM_SETS.has(info.type):
			lines.append("ใส่ครบ %d เม็ดทั้งตัว: %s (%s)" % [GEM_SET_COUNT, GEM_SETS[info.type].name, GEM_SETS[info.type].desc])
		return lines
	var stats: Dictionary = item.get("stats", {})
	# Physical and magic attack apart (HeroStats.offence_key): an item with both lines
	# gives a magic class its matk only; an atk-only item gives it its atk as magic attack.
	if stats.has("atk"):
		var note := " (สายกายภาพ · ไม่มีผลกับสายเวทย์)" if stats.has("matk") else (" (สายเวทย์ได้เป็นพลังโจมตีเวทย์)" if viewer_magic() else "")
		lines.append("พลังโจมตี +%d%s" % [int(stats.atk), note])
	if stats.has("def"): lines.append("พลังป้องกัน +%d" % int(stats.def))
	if stats.has("hp"): lines.append("HP +%d" % int(stats.hp))
	if stats.has("matk"): lines.append("พลังโจมตีเวทย์ +%d (ใช้กับสายเวทย์เท่านั้น: จอมเวทย์ นักบวช ผู้อัญเชิญ นักดนตรี)" % int(stats.matk))
	if stats.has("mp"): lines.append("MP +%d" % int(stats.mp))
	if stats.has("crit"): lines.append("คริติคอล +%.1f%%" % (float(stats.crit) * HeroStats.GEAR_CRIT_SCALE * 100.0))
	# The stat points it needs (StatBuild.need), for the one looking.
	if Game.has_profile:
		var need := StatBuild.need_text(item, Game.profile)
		if need != "":
			lines.append(need)
	return lines


## Stat lines of the whole item including +N and gems, and set / socket info.
static func detail_lines(item: Dictionary) -> Array[String]:
	var lines := stat_lines(item)
	if item.get("kind", "") != "equip":
		return lines
	if LegendWings.is_item(item):
		lines.append_array(LegendWings.detail_lines(item))
	if DragonGearData.is_item(item):
		lines.append_array(DragonGearData.detail_lines(item))
	if Star500Gear.is_item(item):
		lines.append_array(Star500Gear.detail_lines(item))
	if SetGearData.is_item(item):
		lines.append("%s · อุปกรณ์ 250 ดาว (ผสมที่ช่างตีเหล็ก)" % SetGearData.set_label(SetGearData.item_class(item)))
		lines.append("โบนัสเซต: " + SetGearData.bonus_text())
	if StarGearData.is_star(item):
		lines.append("อุปกรณ์แห่งดวงดาว %d" % int(item.star_tier))
		if DivineGearData.is_item(item):
			lines.append("ดรอปที่วิหารบัวดาราและห้วงสมุทรอสูร • เลเวล 100 และ 200 ดาว")
			lines.append("ตีถึง +%d แล้วใช้ผสม%sชุดเซต 250 ดาวที่ช่างตีเหล็ก" % [SetGearData.DIVINE_PLUS, String(SLOT_NAMES.get(String(item.slot), ""))])
			if item.slot == "armor": lines.append("ชุดครบเสื้อ กางเกง และถุงมือ • ใช้ได้ทั้งตัวละครชายและหญิง")
		if String(item.get("set", "")).begins_with("star_") or DivineGearData.is_item(item): lines.append(StarProgression.set_bonus_text(String(item.star_class)))
	var plus := int(item.get("plus", 0))
	if plus > 0:
		var slot := String(item.get("slot", ""))
		var look_name: String = EnhanceFx.look_name(plus, slot)
		var look := ("เอฟเฟกต์: " + look_name) if look_name != "" else "เรืองแสงตั้งแต่ +%d" % EnhanceFx.GLOW_FROM
		# An outfit piece from +10: what the whole set shows when every piece is this high.
		if slot in ["armor", "helm", "boots"] and plus >= EnhanceFx.BODY_FROM:
			look += " · ทั้งชุด +%d: %s" % [plus, EnhanceFx.look_name(plus)]
		lines.append("ตีบวก +%d (ค่าพลังเพิ่ม %d%%) · %s" % [plus, int(round(plus * HeroStats.PLUS_BONUS * 100.0)), look])
	if String(item.get("slot", "")) in HeroStats.OUTFIT_SLOTS:
		lines.append("ชุดครบ เกราะ+หมวก+รองเท้า: +10 ป้องกัน/HP +10% · +11 15% · +12 20% · +13 25% · +14 30% · +15 50% (นับจาก + ต่ำสุดของ 3 ชิ้น)")
	var sockets := int(item.get("sockets", 0))
	var gems: Array = item.get("gems", [])
	var ring := 1.0 + GEM_RESONANCE if resonates(item) else 1.0
	for i in sockets:
		if i < gems.size():
			var info := gem_info({"id": gems[i]})
			var note := gem_class_note(info)
			lines.append("ใส่แล้ว %s: %s%s" % [info.name, gem_effect_text(info, ring), "" if note == "" else " (%s)" % note])
		else:
			lines.append("ช่องอัญมณีว่าง")
	if ring > 1.0:
		lines.append("อัญมณีสีเดียวกันครบทุกช่อง: พลังอัญมณี +%d%%" % int(GEM_RESONANCE * 100.0))
	if item.get("kind", "") == "equip" and EnhanceFx.can_enhance(item) and sockets < max_sockets(item):
		lines.append("เจาะช่องเพิ่มได้ด้วยสว่านเจาะ (%d/%d)" % [sockets, max_sockets(item)])
	if str(item.get("set", "")) != "":
		lines.append("เซ็ต: %s (ใส่ 2/3/4 ชิ้นได้โบนัส)" % set_label(item.set))
	return lines
