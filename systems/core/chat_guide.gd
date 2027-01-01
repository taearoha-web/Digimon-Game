class_name ChatGuide
extends RefCounted
## What the world players can explain of today's game, subject by subject, and the part of
## it that was asked (its facet: when, where, how, the odds, what it gives, what it takes,
## who): the nine-tailed fox's moves and how to live through each, จตุรเทพ gear and its
## full-set skill, the parasol class and its ten-second beam, the auras of enhanced gear,
## the skill slots, the seven mounts, coming back to a guild war, the castle, the guild
## hall's blessing, the maze war, pets, the Santa box, Christmas and the New Year, ยมโลก,
## the world boss, the golden monster, what to raise and where to go for the hero's own
## class, level and stars, the map plan's maps, points and events (ChatMaps). Every number, name and hour is read off the game's data when it
## is said (ChatTruth checks them).
##
## ChatMind asks here first (answer). A subject has a plain name (TOPICS: "name"), so a
## later "มัน", "ที่นั่น" or "แล้วโอกาสล่ะ" can be read as that subject (ChatMind.resolve).

const MAX := 150

## Subjects, the more particular first: {name (how a later line would call it), words (any
## of them names it), with (one of these must stand beside a word), not (never with these)}.
const TOPICS := {
	"fox_claw": {"words": ["กรงเล็บฉีก", "กรงเล็บจิ้งจอก", "ท่ากรงเล็บ", "ท่าข่วน"]},
	"fox_tails": {"words": ["เก้าหางฟาด", "ฟาดหาง", "หางฟาด", "ท่าหาง"]},
	"fox_rain": {"words": ["ฝนเพลิง", "ฝนไฟ", "ไฟตกใส่", "ท่าฝน"]},
	"fox_beam": {"words": ["ลำแสงเก้าหาง", "ลำแสงล้างผลาญ", "ลำแสงจิ้งจอก", "จิ้งจอกยิงลำแสง", "จิ้งจอกยิงแสง"]},
	"fox_spirits": {"words": ["ปลุกวิญญาณ", "วิญญาณจิ้งจอก", "จิ้งจอกเรียกลูกน้อง", "ลูกน้องจิ้งจอก", "จิ้งจอกฟื้นเลือด", "จิ้งจอกฮีล", "วิญญาณตัวเล็ก"]},
	"fox_moon": {"words": ["จันทร์สีเลือด", "พระจันทร์เลือด", "พระจันทร์แดง", "จันทร์แดง", "วงแสง", "ท่าพระจันทร์", "ล้างภพ"], "not": ["สุสาน"]},
	"fox_how": {"words": ["จิ้งจอก", "เก้าหาง"], "with": ["หลบ", "วิธีตี", "วิธีสู้", "ตียังไง", "สู้ยังไง", "ปราบยังไง", "ชนะยังไง", "ผ่านยังไง", "มีท่า", "ท่าอะไร", "กี่ท่า", "ตายตลอด", "ตายทุกที", "ตีไม่ไหว", "เทคนิค", "ทริค", "สตัน"], "not": ["ลูกแก้ว", "ขี่"]},
	"strongest": {"words": ["สกิล", "ท่าไม้ตาย", "ท่าไหน", "อัลติ"], "with": ["แรงสุด", "แรงที่สุด", "ไหนแรง", "แรงกว่า", "ดาเมจเยอะสุด", "ดาเมจสูงสุด", "เรียงความแรง"], "not": ["จิ้งจอก", "บอส", "มอน", "อาชีพไหน"]},
	"chatur_skill": {"words": ["จตุรเทพ", "จตุเทพ", "จาตุรเทพ"], "with": ["สกิล", "ครบชุด", "เต็มชุด", "ท่า", "ครบ"]},
	"chatur": {"words": ["จตุรเทพ", "จตุเทพ", "จาตุรเทพ", "แก่นอาชีพ"]},
	"parasol_beam": {"words": ["ร่ม"], "with": ["ลำแสง", "เลเซอร์", "ยิง", "ค้าง", "กี่วิ", "ท่า", "สกิล", "แสง", "เดินได้"], "not": ["ร่มเงา", "ร่มโพธิ์"]},
	"parasol": {"words": ["จอมเวทย์ร่ม", "จอมเวทร่ม", "ร่มเวท", "นักร่ม", "สายร่ม", "อาชีพร่ม", "ถือร่ม", "คลาสร่ม"]},
	"aura": {"words": ["ออร่า", "เรืองแสง", "แสงรอบตัว", "แสงบนตัว", "สีแสง", "ตัวมีแสง"], "not": ["ออโรร่า", "ลำแสง"]},
	"slots": {"words": ["ช่องสกิล", "ช่องบัฟ", "ใส่สกิลได้กี่", "สกิลได้กี่ช่อง", "กี่ช่อง", "ช่องใส่สกิล"]},
	"steed": {"words": ["ม้าทมิฬ", "ม้าดำ", "ม้านรก", "ม้าสีดำ", "ม้ายมโลก", "เขาม้า"]},
	"mounts": {"words": ["สัตว์ขี่", "มอนท์", "มอนต์"], "with": ["ตัวไหน", "กี่ตัว", "เร็วสุด", "ไวสุด", "เก่งสุด", "ดีสุด", "อะไรบ้าง", "จากไหน", "ที่ไหน", "ทั้งหมด", "ต่างกัน", "เท่ากัน", "หายังไง", "ได้ยังไง", "โอกาส", "กี่เปอร์", "ติดยาก"]},
	"warback": {"words": ["หลุด", "กลับเข้าสงคราม", "กลับเข้าวอ", "กลับสงคราม", "กลับวอ", "คิลหาย", "คะแนนหาย"], "with": ["วอ", "สงคราม", "คิล", "กลับเข้า"]},
	"castle": {"words": ["ปราสาท"], "with": ["ใคร", "กิลด์ไหน", "ได้อะไร", "ยังไง", "เป็นของ", "ชิง", "ยึด", "ครอง"]},
	"hall": {"words": ["โถงกิลด์", "ห้องกิลด์", "พรกิลด์", "พรแห่งโถง", "บ้านกิลด์", "พ่อบ้านกิลด์"]},
	"maze": {"words": ["เขาวงกต", "ใต้หล้า", "สงครามเขาวงกต"]},
	"pets": {"words": ["สัตว์เลี้ยง", "เพ็ท", "เพท"], "with": ["ตัวไหน", "อะไรบ้าง", "มีกี่", "กี่ตัว", "ต่างกัน", "ฮีล", "ช่วยอะไร", "ดีสุด", "เลือก", "ได้ยังไง", "ทำอะไรได้"]},
	"santabox": {"words": ["กล่องซานต้า", "กล่องซานตา", "santa box"]},
	"newyear": {"words": ["ปีใหม่", "เคาท์ดาวน์", "เคานต์ดาวน์", "นับถอยหลัง", "พลุ", "สิ้นปี"], "with": ["กี่โมง", "เมื่อไหร่", "ที่ไหน", "อะไร", "ไหม", "ตอนไหน", "วันไหน", "ยังไง", "มีอะไร", "ดู"]},
	"snow": {"words": ["หิมะ"], "with": ["เมือง", "หมู่บ้าน", "ละลาย", "ทำไม", "เมื่อไหร่", "ถึงวันไหน", "ตก"], "not": ["ภูเขา", "มอน"]},
	"xmasend": {"words": ["คริสต์มาส", "คริสมาส", "คริสมาต", "xmas"], "with": ["ถึงวันไหน", "ถึงเมื่อไหร่", "หมดเมื่อไหร่", "หมดวันไหน", "จบวันไหน", "จบเมื่อไหร่", "กี่วัน"]},
	"underworld": {"words": ["ยมโลก", "ดินแดนนรก"]},
	"worldboss": {"words": ["บอสโลก"], "not": ["จิ้งจอก"]},
	"golden": {"words": ["มอนทอง", "มอนสเตอร์ทอง", "ตัวทอง"]},
	"weekjewel": {"words": ["เพชรคูณสอง", "เพชร x2", "ดรอปเพชร x2", "เพชรสองเท่า"], "with": ["วันไหน", "เมื่อไหร่", "ตอนไหน", "ไหม", "กี่", "ยัง"]},
	"statup": {"words": ["อัปค่าอะไร", "อัพค่าอะไร", "อัปสเตตัส", "อัพสเตตัส", "ลงค่าอะไร", "สเตตัสอะไร", "เน้นค่าอะไร", "ค่าไหนดี", "แต้มสเตตัส", "อัปอะไรดี", "อัพอะไรดี", "ลงสเตตัส"]},
	"nextset": {"words": ["ชุดต่อไป", "ชุดขั้นต่อไป", "ชุดถัดไป", "เปลี่ยนชุดตอนกี่ดาว", "ใส่ชุดใหม่"]},
	"fitzone": {"words": ["เก็บดาวที่ไหน", "ฟาร์มดาวที่ไหน", "ไปเก็บดาว", "เก็บดาวตรงไหน", "ที่เก็บดาว", "อัปดาวที่ไหน"]},
	"nextskill": {"words": ["สกิลต่อไป", "สกิลถัดไป", "สกิลใหม่"], "with": ["กี่", "เลเวล", "เมื่อไหร่", "ตอนไหน", "ได้"]},
	"entry": {"words": ["เข้าได้กี่ดาว", "เข้าตอนกี่ดาว", "เข้าได้ตอนไหน", "ต้องกี่ดาว", "กี่ดาวถึงเข้า", "กี่ดาวเข้า", "เข้ายังไง", "เข้าไง", "เลเวลเท่าไหร่ถึงเข้า", "เข้าได้กี่เลเวล", "ใช้กี่ดาว"]},
	"buyback": {"words": ["ซื้อคืน", "ขายผิด", "เผลอขาย", "เผลอกดขาย", "ขายพลาด", "ขายของพลาด"]},
	"gems": {"words": ["อัญมณี", "เจาะช่อง", "ใส่เจม", "ฝังเจม"]},
	"newmaps": {"words": ["แมพใหม่", "แผนที่ใหม่", "สนามใหม่", "แมพสวย", "แมพไหนสวย"]},
}
## What was asked of it, the first that fits.
const FACETS := [
	["when", ["กี่โมง", "เมื่อไหร่", "ตอนไหน", "เวลาไหน", "เวลา", "วันไหน", "รอบหน้า", "กี่รอบ", "นานไหม", "กี่นาที", "กี่วิ", "ถึงวันไหน"]],
	["odds", ["โอกาส", "เรท", "กี่เปอร์", "กี่%", "%", "ติดยาก", "ยากไหม", "ออกยาก", "ออกง่าย", "ติดกี่", "ดรอปยาก", "ดรอปง่าย", "ติดเท่าไหร่"]],
	["need", ["กี่ดาว", "กี่ชิ้น", "ใช้กี่", "ใช้อะไร", "กี่แก่น", "กี่อัน", "ต้องเลเวล", "เลเวลเท่าไหร่", "กี่เลเวล", "ต้องใช้", "ต้องมี", "เข้าได้ตอน", "กี่ลูก", "+เท่าไหร่", "บวกเท่าไหร่", "บวกกี่"]],
	["who", ["ใคร", "กิลด์ไหน", "คนไหน"]],
	["where", ["ที่ไหน", "อยู่ไหน", "ตรงไหน", "แถวไหน", "จากไหน", "หาได้", "ได้จาก", "ไปไหน", "แมพไหน"]],
	["gives", ["ได้อะไร", "ให้อะไร", "รางวัล", "ดรอปอะไร", "มีอะไร", "ข้างใน", "เพิ่มอะไร", "ช่วยอะไร", "ของอะไร"]],
	["how", ["ยังไง", "วิธี", "ทำไง", "หลอมไง", "หาไง", "หลบ", "แก้", "สู้", "ผ่าน", "เข้าไง", "เข้ายัง", "ไงอ่ะ"]],
]


## The subject and facet of normalized line `n` ({id, facet}), {} for none.
## `t`: the moment it is asked (now when left out): the map plan's subjects begin with it.
static func read(n: String, t := -1.0) -> Dictionary:
	# Where something is in the town, how to get about it, its pretty places.
	var place := TownGuide.read(n)
	if not place.is_empty():
		return place
	# Which map, what it gives, hunt points, the events in the maps.
	var maps := ChatMaps.read(n, t if t >= 0.0 else WorldPresence.clock())
	if not maps.is_empty():
		return maps
	for id: String in TOPICS:
		var topic: Dictionary = TOPICS[id]
		if not _has(n, topic.words):
			continue
		if topic.has("with") and not _has(n, topic.with):
			continue
		if topic.has("not") and _has(n, topic["not"]):
			continue
		return {"id": id, "facet": facet_of(n)}
	return {}


static func facet_of(n: String) -> String:
	for row in FACETS:
		if _has(n, row[1]):
			return String(row[0])
	return ""


## The words of `n` that ask its facet ("กี่โมง"), "" for none: a "แล้ว ... ล่ะ" after it asks
## the same of another thing.
static func facet_word(n: String) -> String:
	for row in FACETS:
		for w in row[1]:
			if n.contains(String(w)):
				return String(w)
	return ""


## What a later line calls subject `id` by, in words that read as that subject again.
static func name_of(id: String) -> String:
	if id.begins_with("town:"):
		return TownGuide.name_of(id)
	if id.begins_with("map:"):
		return ChatMaps.name_of(id)
	match id:
		"fox_claw", "fox_tails", "fox_rain", "fox_beam", "fox_spirits", "fox_moon":
			return FoxMoves.title(id.trim_prefix("fox_"))
		"fox_how":
			return FoxShrineData.BOSS_NAME
		"chatur", "chatur_skill":
			return ChaturGear.TAG
		"parasol", "parasol_beam":
			return "ร่มเวทย์"
		"aura":
			return "ออร่า"
		"slots":
			return "ช่องสกิล"
		"strongest":
			return "สกิลแรงสุด"
		"steed":
			return String(MountData.info("dark_steed").get("name", ""))
		"mounts":
			return "สัตว์ขี่"
		"castle":
			return "ปราสาท"
		"hall":
			return GuildHallData.TITLE
		"xmasend":
			return "คริสต์มาส"
		"maze":
			return "เขาวงกต"
		"pets":
			return "สัตว์เลี้ยง"
		"santabox":
			return "กล่องซานต้า"
		"newyear":
			return "ปีใหม่"
		"underworld":
			return UnderworldData.TITLE
		"worldboss":
			return "บอสโลก"
		"golden":
			return "มอนทอง"
		"buyback":
			return "ซื้อคืน"
	return ""


## The place a subject is met at ("ที่นั่น"), &"" for none.
static func zone_of(id: String) -> StringName:
	if id.begins_with("fox_"):
		return FoxShrineData.ID
	return {"chatur": UnderworldData.ID, "steed": UnderworldData.ID, "underworld": UnderworldData.ID}.get(id, &"")


## The answer to line `n` about a subject here ({reply, topic, slot}), {} when it is about
## none. `h`: the hero's public sheet, `p`: who answers.
## The same thing is said in one of several ways, one not in `heard` (the last lines) first.
static func answer(n: String, h: Dictionary, p: Dictionary, t: float, rng: RandomNumberGenerator, heard: Array = []) -> Dictionary:
	var got := read(n, t)
	if got.is_empty():
		return {}
	var id := String(got.id)
	if id.begins_with("town:"):
		return _way_of_saying(TownGuide.answers(id), id, rng, heard)
	if id.begins_with("map:"):
		return _way_of_saying(ChatMaps.answers(id, n, h, p, t), id, rng, heard)
	var said := text_of(id, String(got.facet), n, h, p, t)
	if said == "":
		return {}
	return _way_of_saying([said] + other_ways(id, String(got.facet), n), id, rng, heard)


## One of the `ways` to say the answer about subject `id`, one not heard lately first.
static func _way_of_saying(ways: Array, id: String, rng: RandomNumberGenerator, heard: Array) -> Dictionary:
	if ways.is_empty():
		return {}
	var fresh := ways.filter(func(w): return not heard.any(func(x): return String(x).contains(String(w).left(24))))
	if not fresh.is_empty():
		ways = fresh
	var said := String(ways[rng.randi() % ways.size()])
	return {"reply": ChatMind.cut(said), "action": "none", "topic": id, "slot": {"kind": "guide", "id": id, "name": name_of(id)}}


## The same answers in other words, for what is asked most.
static func other_ways(id: String, facet: String, n: String) -> Array:
	var v := ChatThreads.fixed_vars()
	match id:
		"fox_claw":
			return ["พอเห็นวงแดงรูปพัดตรงหน้ามัน นั่นแหละ%s อ้อมไปข้างหลังมันเลย ไม่โดนแน่" % v["%mvclaw"]]
		"fox_tails":
			return ["%s เล็งช่องระหว่างเส้นแดงแล้วไปยืนตรงช่องนั้น หรืออยู่ข้างหลังมันก็รอด" % v["%mvtails"]]
		"fox_rain":
			return ["ตอน%s ให้เดินไปเรื่อย ๆ วงมันขึ้นตรงที่เรายืน ออกจากวงทันก็ไม่โดน" % v["%mvrain"]]
		"fox_beam":
			return ["%s เห็นมันชาร์จปุ๊บวิ่งออกด้านข้างเลย มันยิงตรงไปข้างหน้าทางเดียว" % v["%mvbeam"]]
		"fox_spirits":
			return ["ตอน%s อย่าปล่อยให้วิญญาณเดินไปถึงมัน ทั้งหมด %d ตัว ช่วยกันเก็บให้หมด ไม่งั้นมันฟื้นเลือด" % [v["%mvspirits"], FoxMoves.SPIRITS]]
		"fox_moon":
			return ["ท่านี้แหละตัวจบ %s จำไว้เลยต้องยืนในวงแสง มี %s วง เลือกวงใกล้สุดแล้ววิ่ง" % [v["%mvmoon"], v["%moonsafe"]]]
		"chatur":
			if facet == "where":
				return ["ไปฟาร์มที่%sเลย แก่น แหวน กับสร้อย%s ออกตัวละ %s%% ใจเย็น ๆ นะ มันหายาก" % [v["%chzone"], ChaturGear.TAG, v["%chjewel"]]]
			if facet == "how":
				return ["ต้องมีชุดเทวาลัย +%s ก่อน แล้วเอาแก่น%sจาก%sไปหลอมที่ช่างตีเหล็ก ลุ้นติด %s%%" % [v["%chplus"], ChaturGear.TAG, v["%chzone"], v["%chforge"]]]
		"parasol":
			if facet == "":
				return ["%s ถือร่มสู้ ท่าเด็ดคือ%s ยิงค้าง %s วิ มอนยืนเรียงแถวนี่ละลายหมด" % [v["%umb"], v["%beam"], v["%beamsecs"]]]
		"aura":
			if not n.contains("สี"):
				return ["บวกให้ถึง +%s ก่อน ของจะเริ่มเรืองแสง แล้วดันอาวุธ เกราะ หมวก รองเท้าให้ครบ +%s จะมีออร่ารอบตัวเลย" % [v["%glow"], v["%bodyfx"]]]
		"slots":
			return ["ใส่สกิลได้ %s ช่อง แล้วบัฟมีช่องของตัวเองอีก %s ช่อง ไม่ต้องแย่งกัน" % [v["%slots"], v["%bslots"]]]
		"steed":
			if _has(n, ["เก่ง", "แรง", "กว่า", "ดีไหม"]):
				return ["%s แค่เลเวล 1 ก็แรงกว่าตัวทั่วไปเลเวล %s แล้ว แพ้แค่%s ส่วนความเร็วเท่ากันทุกตัว" % [v["%steed"], v["%mountmax"], v["%foxmount"]]]
			if facet != "odds":
				return ["%sต้องไปหา%sที่%s ★%d ก่อน แล้วเอามาทำในเมนูสัตว์ขี่ ติด %s%% ต่อครั้ง" % [v["%steed"], v["%steedmat"], MountData.drop_place("dark_steed"), UnderworldData.ENTRY_STAR, v["%mountpct"]]]
		"mounts":
			if not facet in ["where", "how", "odds"]:
				return ["แรงสุดคือ%s รองมาก็%s แค่เลเวล 1 ก็ชนะตัวทั่วไปเลเวล %s แล้ว ส่วนความเร็ว %s ตัวเท่ากันหมด" % [v["%foxmount"], v["%steed"], v["%mountmax"], v["%mountn"]]]
		"buyback":
			return ["เปิดกระเป๋าแล้วกดซื้อคืนเลย ได้ของเดิมกลับมาในราคาที่ขายไป แต่ถ้าขายให้ร้านของผู้เล่นจะเอาคืนไม่ได้นะ"]
		"warback":
			return ["ยังกลับเข้าไปได้นะ มีเวลา %s นาที เข้าเกมมาแล้วกดปุ่มกลับเข้าสงคราม คิลเดิมไม่หาย นับต่อเลย" % v["%gwback"]]
	return []


static func text_of(id: String, facet: String, n: String, h: Dictionary, p: Dictionary, t: float) -> String:
	var v := ChatThreads.fixed_vars()
	match id:
		"fox_claw":
			return "%s มันกางเล็บฟาดเป็นรูปพัดข้างหน้า เห็นวงแดงแล้ววิ่งไปข้าง ๆ หรือด้านหลังมัน มีเวลาราว %s วิ" % [v["%mvclaw"], _secs("claw")]
		"fox_tails":
			return "%s หางฟาดเป็นแนวยาวเก้าเส้นข้างหน้า มีช่องระหว่างหาง ยืนในช่องหรืออ้อมไปหลังมัน มีเวลาราว %s วิ" % [v["%mvtails"], _secs("tails")]
		"fox_rain":
			return "%s ไฟตกเป็นวงใส่ตัวผู้เล่น อย่ายืนนิ่ง เห็นวงใต้เท้าให้เดินออกเลย" % v["%mvrain"]
		"fox_beam":
			return "%s ยิงเป็นเส้นตรงไปข้างหน้า มันชาร์จก่อนราว %s วิ วิ่งออกด้านข้าง อย่าถอยตรง ๆ" % [v["%mvbeam"], _secs("beam")]
		"fox_spirits":
			return "%s มันเรียกวิญญาณมา %d ตัว ตัวไหนเดินถึงมัน มันฟื้นเลือด %s%% ทิ้งบอสไปเก็บวิญญาณก่อนเลย" % [v["%mvspirits"], FoxMoves.SPIRITS, v["%spiritheal"]]
		"fox_moon":
			return "%s โดนทั้งสนาม ต้องวิ่งเข้าไปยืนในวงแสง มี %s วง วงไหนก็ได้ มีเวลาราว %s วิ" % [v["%mvmoon"], v["%moonsafe"], _secs("moon")]
		"fox_how":
			if n.contains("สตัน") or n.contains("แช่แข็ง"):
				return "%sติดสตันกับแช่แข็งไม่ได้นะ มันไม่เดินด้วย เน้นหลบวงแล้วตีต่อ" % FoxShrineData.BOSS_NAME
			return "อย่ายืนหน้ามันตอนง้าง เห็น%sให้วิ่งเข้าวงแสง วิญญาณออกมาตีวิญญาณก่อน ล้มแล้วลุกใหม่ที่ประตูได้" % v["%mvmoon"]
		"strongest":
			# (The order of SkillLadder: the longer the cooldown, the harder it hits.)
			return "สกิล%sแรงสุดของทุกอาชีพ ต้องใส่ครบ %s ชิ้น รองมาคือสกิล ★%d แล้วก็ ★%d กับ ★200 ยิ่งคูลดาวน์นานยิ่งแรง" % [ChaturGear.TAG, v["%chfull"], AscendSkillData.STAR, StarSkillData.GOD_STAR]
		"chatur_skill":
			var cls := _hero_class(n, h)
			var skill := String(ChaturSkillData.NAMES.get(cls, ""))
			var whose := "ของ%sชื่อ%s " % [String(ClassData.get_class_data(cls).get("name", "")), skill] if skill != "" else ""
			return "ใส่%sครบ %s ชิ้นได้สกิลพิเศษประจำอาชีพ %sคูลดาวน์ %s วิ ถอดชิ้นเดียวก็ใช้ไม่ได้" % [ChaturGear.TAG, v["%chfull"], whose, v["%chcd"]]
		"chatur":
			match facet:
				"odds":
					if _has(n, ["หลอม", "ติด", "ตี"]):
						return "หลอม%sติด %s%% พลาดเสียแก่น แต่ถ้าติดได้ของ +%s เลย" % [ChaturGear.TAG, v["%chforge"], v["%chplus"]]
					return "แก่น แหวน กับสร้อย%s ดรอปที่%s อย่างละ %s%% ต่อตัว หลอมติด %s%%" % [ChaturGear.TAG, v["%chzone"], v["%chjewel"], v["%chforge"]]
				"need":
					if _has(n, ["ดาว"]):
						return "%sใส่ได้ตอน ★%s นะ ครบชุดมี %s ชิ้น" % [ChaturGear.TAG, v["%chstar"], v["%chfull"]]
					return "หลอม%s อาวุธใช้ %s แก่น เกราะ หมวก รองเท้าช่องละ %s ปีก %s ใส่ได้ตอน ★%s" % [ChaturGear.TAG, v["%chcorew"], v["%chcorea"], v["%chcoreg"], v["%chstar"]]
				"where":
					return "แก่น แหวน สร้อย%s ดรอปที่%s ตัวละ %s%% บอส%sก็ให้ลุ้นได้" % [ChaturGear.TAG, v["%chzone"], v["%chjewel"], FoxShrineData.BOSS_NAME]
				"how":
					return "เอาชุดเทวาลัย +%s ไปหลอมกับแก่น%sที่ช่างตีเหล็ก ติด %s%% แก่นหาที่%s ส่วนแหวนสร้อยดรอปอย่างเดียว" % [v["%chplus"], ChaturGear.TAG, v["%chforge"], v["%chzone"]]
			return "%sเป็นชุดขั้นสูงสุดของ ★%s มี %s ชิ้น หลอมจากชุดเทวาลัยกับแก่นจาก%s ครบชุดได้สกิลพิเศษด้วย" % [ChaturGear.TAG, v["%chstar"], v["%chfull"], v["%chzone"]]
		"parasol_beam":
			if _has(n, ["เดิน", "ขยับ", "หยุด"]):
				return "ระหว่างยิงเดินได้แต่ช้าลง กดซ้ำหรือใช้สกิลอื่นก็หยุดยิงได้เลย"
			return "%sมีท่า%s ยิงลำแสงค้าง %s วิเป็นแนวตรงทะลุทุกตัวในแนว ให้มอนเรียงแถวก่อนยิงจะคุ้มสุด" % [v["%umb"], v["%beam"], v["%beamsecs"]]
		"parasol":
			if facet == "how" or _has(n, ["ยาก", "เล่นไง"]):
				return "%sเล่นไม่ยาก ยืนห่าง ๆ ให้มอนเรียงแถวแล้วยิง%sค้าง %s วิ เน้นอัป %s" % [v["%umb"], v["%beam"], v["%beamsecs"], StatBuild.main_stat(&"parasol").to_upper()]
			return "%s ใช้ร่มเป็นอาวุธ เด่นที่%s ค้าง %s วิทะลุทั้งแถว แถมกางร่มกันตัวเองได้ด้วย" % [v["%umb"], v["%beam"], v["%beamsecs"]]
		"aura":
			if n.contains("สี"):
				return "สีแสงไปตามสีชุดที่ใส่อยู่เลย เปลี่ยนชุดแสงก็เปลี่ยนตาม ของต้อง +%s ขึ้นไปถึงจะเรืองแสง" % v["%glow"]
			return "ของ +%s ขึ้นไปเรืองแสง ถ้าอาวุธ เกราะ หมวก รองเท้าถึง +%s ครบจะมีออร่ารอบตัว สีตามชุดที่ใส่ ยิ่งบวกยิ่งสวย" % [v["%glow"], v["%bodyfx"]]
		"entry":
			for f in ChatLexicon.find(n, false):
				if String(f.kind) == "zone" and int(ZoneData.get_zone(StringName(f.id)).get("star", 0)) > 0:
					return "%sเข้าได้ตอน Lv.%d ★%d เดินไปวาร์ปจากในหมู่บ้านได้เลย" % [String(f.name), Game.MAX_LEVEL, int(ZoneData.get_zone(StringName(f.id)).star)]
			return ""
		"xmasend":
			if not Christmas.on(t):
				return "ช่วงนี้ไม่ใช่เทศกาลคริสต์มาสนะ ไว้รอปลายปีมาเล่นด้วยกัน"
			return "เทศกาลคริสต์มาสกับปีใหม่อยู่ถึง %s เลย ยังมีเวลาเก็บกล่องของขวัญอีกเยอะ" % v["%xmend"]
		"slots":
			return "ช่องสกิลมี %s ช่อง กับช่องบัฟแยกอีก %s ช่อง บัฟไม่กินช่องท่าตี" % [v["%slots"], v["%bslots"]]
		"steed":
			if facet == "odds":
				return "%sทำติด %s%% ต่อครั้ง ส่วน%sดรอป%s ก็ยากเหมือนกัน เผื่อใจไว้" % [v["%steed"], v["%mountpct"], v["%steedmat"], MountData.drop_text("dark_steed").trim_prefix("ดรอป").replace("ที่ ", "ที่")]
			return "%sทำจาก%s ดรอปที่%s เข้าได้ตอน ★%d ทำติด %s%% เลเวล 1 ก็ชนะตัวทั่วไปเลเวล %s เป็นรองแค่%s" % [v["%steed"], v["%steedmat"], MountData.drop_place("dark_steed"), UnderworldData.ENTRY_STAR, v["%mountpct"], v["%mountmax"], v["%foxmount"]]
		"mounts":
			if facet in ["where", "how"]:
				return "วัตถุดิบดรอปในสนามล่าทั่วไป %d ตัว ที่เหลือ%s" % [MountData.ALL.filter(func(m): return MountData.drop_place(m) == "ทุกแผนที่ล่า").size(), _far_mounts()]
			if facet == "odds":
				return "ทุกตัวทำติดครั้งละ %s%% เท่ากันหมด อัปได้ถึงเลเวล %s พลาดเสียวัตถุดิบ" % [v["%mountpct"], v["%mountmax"]]
			return "มี %s ตัว เร็วเท่ากันหมด ทำติด %s%% ทุกตัว พลัง%sแรงสุด รองมาคือ%s ที่เหลือเท่ากัน เลือกตัวที่ชอบได้เลย" % [v["%mountn"], v["%mountpct"], v["%foxmount"], v["%steed"]]
		"warback":
			return "หลุดกลางกิลด์วอไม่เป็นไร เข้าเกมใหม่กดปุ่มกลับเข้าสงคราม ภายใน %s นาที คิลที่ทำไว้นับต่อจากเดิม" % v["%gwback"]
		"castle":
			var king := ChatFacts.castle_king(t)
			if facet in ["how", "when"] or _has(n, ["ชิง", "ยึด"]):
				return "ปราสาทชิงกันในกิลด์วอ รอบหน้า %s ลงชื่อกับทีมกิลด์ก่อนเริ่ม %d นาที" % [GuildLeague.clock_text(GuildLeague.next_slot(t)), GuildLeague.REGISTER_CLOSE / 60]
			return "ตอนนี้กิลด์ %s ครองปราสาทอยู่ รอบหน้าชิงกันอีก %s" % [WorldPlayers.guild_name(king), GuildLeague.clock_text(GuildLeague.next_slot(t))] if king > 0 else "ตอนนี้ยังไม่มีกิลด์ไหนครองปราสาท รอบหน้า %s" % GuildLeague.clock_text(GuildLeague.next_slot(t))
		"hall":
			if facet == "when":
				return "พรจาก%sอยู่ %s นาที หมดแล้วเดินไปรับใหม่ได้เลย" % [GuildHallData.STEWARD, v["%hallmin"]]
			var best: Array = GuildHallData.TIERS[0]
			var least: Array = GuildHallData.TIERS[-1]
			return "คุยกับ%sในโถงกิลด์รับพร EXP เพิ่ม %s-%s%% โจมตีเพิ่ม %s-%s%% ตามอันดับกิลด์ อยู่นาน %s นาที" % [GuildHallData.STEWARD,
				ChatFacts.pct(float(least[0])), ChatFacts.pct(float(best[0])), ChatFacts.pct(float(least[1])), ChatFacts.pct(float(best[1])), v["%hallmin"]]
		"maze":
			return _maze(facet, n, t)
		"pets":
			var names: PackedStringArray = [v["%petfire"], v["%petwater"], v["%petearth"]]
			if _has(n, ["ฮีล", "ดีสุด", "ตัวไหน", "เลือก"]):
				return "ตายบ่อยเอา%s มันฮีลเราได้ ชอบแรงเอา%s ชอบถึกเอา%s" % [names[1], names[0], names[2]]
			return "สัตว์เลี้ยงมี %d ตัว %s กับ %s ช่วยตีและมีท่าเพิ่มตามเลเวลเรา" % [PetData.PETS.size(), " ".join(names.slice(0, 2)), names[2]]
		"santabox":
			return _santa(facet)
		"newyear":
			if t >= float(Christmas.END):
				return "ปีใหม่ผ่านไปแล้วนะ ไว้ปีหน้ามานับถอยหลังด้วยกันใหม่"
			return "นับถอยหลังปีใหม่ที่ลานพฤกษาแสง %s ถึง %s มีพลุด้วย ช่วงนั้น EXP เพิ่ม %s%%" % [Christmas.date_text(float(Christmas.COUNT_START)), Christmas.date_text(float(Christmas.COUNT_END)), v["%xmexp"]]
		"snow":
			if not Christmas.on(t):
				return "ช่วงนี้ในหมู่บ้านไม่มีหิมะนะ มีหิมะตลอดที่%s" % String(ZoneData.get_zone(&"snow").get("name", ""))
			return "หิมะในหมู่บ้านเป็นของเทศกาลคริสต์มาส อยู่ถึง %s ไปเดินเล่นถ่ายรูปได้เลย" % v["%xmend"]
		"underworld":
			if facet == "need" or facet == "how":
				return "%sเข้าได้ตอน ★%d เดินทางจากจุดวาร์ปในหมู่บ้าน ของต้องแน่นหน่อยนะ" % [UnderworldData.TITLE, UnderworldData.ENTRY_STAR]
			var boss := String(MonsterData.get_monster(UnderworldMonsters.BOSS).get("name", ""))
			if n.contains("บอส") or n.contains(boss.get_slice(" ", 0)):
				return "บอส%sคือ%s ล้มแล้วเกิดใหม่ราว %d นาที ให้แก่น%s %d ชิ้น" % [UnderworldData.TITLE, boss, UnderworldData.BOSS_RESPAWN / 60, ChaturGear.TAG, UnderworldData.BOSS_CORES]
			return "%s ★%d ขึ้นไป ดรอปแก่น แหวน สร้อย%s อย่างละ %s%% %s แล้วก็เพชรเพียบ บอสคือ%s" % [UnderworldData.TITLE, UnderworldData.ENTRY_STAR, ChaturGear.TAG, v["%chjewel"], v["%steedmat"], boss]
		"worldboss":
			var now := WorldEvents.boss_now(t)
			var head := "ตอนนี้บอสโลกอยู่ที่%s รีบไปเลย" % String(ZoneData.get_zone(StringName(now.zone)).get("name", "")) if not now.is_empty() else ""
			if head == "":
				var today := WorldEvents.time_of_day(t) < WorldEvents.BOSS_START
				var next := t if today else t + 86400.0
				head = ("วันนี้ที่%s" if today else "พรุ่งนี้ที่%s") % String(ZoneData.get_zone(WorldEvents.boss_zone(next)).get("name", ""))
			return "บอสโลกมาทุกวัน %s อยู่ %s นาที %s Lv.100 ได้ทอง %s กับเพชรด้วย" % ["%02d:%02d" % [WorldEvents.BOSS_START / 3600, (WorldEvents.BOSS_START % 3600) / 60], v["%wbmin"], head, ChatFacts.thousands(WorldEvents.BOSS_GOLD)]
		"golden":
			return ChatFacts.golden(t)
		"weekjewel":
			return "เพชรดรอป x%d มีทุกเสาร์อาทิตย์นะ %s" % [int(WorldEvents.WEEKEND_JEWEL), "วันนี้มีเลย รีบฟาร์ม" if WorldEvents.is_weekend(t) else "วันนี้ยังไม่ใช่ เก็บแรงไว้ก่อน"]
		"statup":
			var who := _hero_class(n, h)
			return "%sเน้น %s เลย ตีแรงขึ้นชัดสุด ที่เหลือแบ่งลง VIT ไว้กันตายบ้าง" % [String(ClassData.get_class_data(who).get("name", "")), StatBuild.main_stat(who).to_upper()]
		"nextset":
			var stars := int(h.get("stars", 0)) if int(h.get("level", 1)) >= Game.MAX_LEVEL else 0
			for tier in [50, 100, 150, 200, SetGearData.STARS, Star350Gear.STARS, Star500Gear.STARS]:
				if stars < tier:
					return "ชุดขั้นต่อไปของคุณคือ ★%d ตอนนี้ ★%d อีก %d ดาวเอง สู้ ๆ" % [tier, stars, tier - stars]
			return "★%d แล้วไม่มีขั้นดาวต่อไปแล้ว เหลือแค่%sที่เป็นสุดยอด" % [stars, ChaturGear.TAG]
		"fitzone":
			var lv := int(h.get("level", 1))
			var st := int(h.get("stars", 0)) if lv >= Game.MAX_LEVEL else 0
			if lv < Game.MAX_LEVEL:
				return "ดาวเริ่มเก็บได้หลัง Lv.%d ตอนนี้คุณ Lv.%d ไป%sก่อนเลย" % [Game.MAX_LEVEL, lv, String(ZoneData.get_zone(ChatThreads.fit_zone(lv, 0)).name)]
			return "★%d แบบคุณไป%sกำลังดีเลย ช่วง %s ทุกวันได้ %s ด้วย" % [st, String(ZoneData.get_zone(ChatThreads.fit_zone(lv, st)).name), "%02d:00-%02d:00" % [WorldEvents.EXP_START / 3600, WorldEvents.EXP_END / 3600], WorldEvents.NAME_EXP]
		"nextskill":
			var cls := _hero_class(n, h)
			var next := ChatThreads.next_skill(cls, int(h.get("level", 1)))
			if next.is_empty():
				return "สกิลตามเลเวลของ%sได้ครบแล้วนี่ ที่เหลือเป็นสกิลดาว" % String(ClassData.get_class_data(cls).get("name", ""))
			return "สกิลต่อไปของ%sคือ %s ได้ตอน Lv.%d" % [String(ClassData.get_class_data(cls).get("name", "")), String(next.name), int(next.level)]
		"buyback":
			return "ของที่ขายให้พ่อค้าซื้อคืนได้นะ กดปุ่มซื้อคืนที่ร้านค้าหรือในกระเป๋า จ่ายเท่าที่ขายได้ เก็บไว้ %d รายการ ของดีอยู่นานกว่า" % Buyback.MAX
		"gems":
			return "ระบบอัญมณีไม่มีแล้วนะ ตอนนี้อัปของด้วยตีบวกกับหลอมชุดแทน"
		"newmaps":
			return "ที่ใหม่ ๆ มี%s ★%d %s ★%d กับ%s ★%d สวยคนละแบบ ไปถ่ายรูปได้เลย" % [HeavenRealmData.TITLE, HeavenRealmData.ENTRY_STAR, FoxShrineData.TITLE, FoxShrineData.ENTRY_STAR, UnderworldData.TITLE, UnderworldData.ENTRY_STAR]
	return ""


static func _maze(facet: String, n: String, t: float) -> String:
	var board := MazeWar.standings(MazeWar.week_of(t), t) if MazeWar.ai_on() and t >= float(MazeWar.OPEN_UNIX) else []
	if (facet == "who" or _has(n, ["นำ", "ที่หนึ่ง", "อันดับ"])) and not board.is_empty():
		return "สัปดาห์นี้ %s นำอยู่ %d คิล จบสัปดาห์เมื่อไหร่ที่หนึ่งได้ยศหนึ่งในใต้หล้า" % [String(board[0].name), int(board[0].kills)]
	if facet == "who" or _has(n, ["ที่หนึ่ง", "อันดับ"]):
		return "สัปดาห์นี้ยังไม่มีใครขึ้นนำเลย ใครคิลเยอะสุดในสัปดาห์ได้ยศหนึ่งในใต้หล้า"
	if _has(n, ["หลบ", "ปลอดภัย", "ตาย"]):
		return "ในเขาวงกตมีที่หลบภัย หลบได้ครั้งละ %d วิ ตายแล้วเกิดใหม่ใน %d วิ อย่าวิ่งทางเดิมซ้ำ" % [int(MazeWar.SAFE_MAX), int(MazeWar.RESPAWN)]
	if facet == "gives":
		return "ที่หนึ่งของสัปดาห์ได้ยศหนึ่งในใต้หล้ากับชุดพิเศษ นับจากคิลในเขาวงกต"
	return "%s เข้าได้ตอน Lv.%d ใครคิลเยอะสุดในสัปดาห์ได้ยศหนึ่งในใต้หล้า ข้างในตีกันได้หมด" % [MazeWar.TITLE, MazeWar.MIN_LEVEL]


static func _santa(facet: String) -> String:
	var need: Array = WeeklyCollect.option(WeeklyCollect.SANTA).need
	var price := "แลกที่เมนู%s ใช้ของธรรมดา %d หายาก %d ล้ำค่า %d แลกได้ไม่จำกัด" % [WeeklyCollect.NAME, int(need[0]), int(need[1]), int(need[2])]
	if facet in ["where", "how", "need", "price"]:
		return "กล่องซานต้า%s" % price
	return "กล่องซานต้าเปิดแล้วได้ %s ครบทั้ง 3 อย่าง สุ่มคูณ %s นาน %d ชั่วโมง" % [" ".join(SantaBox.KIND_NAMES), " หรือ ".join(SantaBox.MULTS.map(func(x): return str(int(x)))), SantaBox.TIME / 3600]


## The seconds between a fox move's warning and its blow ("1.5").
static func _secs(kind: String) -> String:
	return String.num(FoxMoves.lead(kind), 1).trim_suffix(".0")


## The mounts whose material drops in one place only: "ม้าทมิฬ ที่ยมโลก ...".
static func _far_mounts() -> String:
	var out: PackedStringArray = []
	for id in MountData.ALL:
		var place := MountData.drop_place(id)
		if place != "ทุกแผนที่ล่า":
			out.append("%sจาก%s" % [String(MountData.info(id).name), place])
	return " ".join(out)


## The class a line is about: one it names, else the hero's own.
static func _hero_class(n: String, h: Dictionary) -> StringName:
	for f in ChatLexicon.find(n, false):
		if String(f.kind) == "class":
			return StringName(f.id)
	for id in ClassData.IDS:
		if String(ClassData.get_class_data(id).get("name", "")) == String(h.get("class", "")):
			return id
	return ClassData.DEFAULT


static func _has(n: String, words: Array) -> bool:
	# ("เท่าไหร่" holds no "ท่า")
	var bare := n.replace("เท่า", "") if n.contains("เท่า") else n
	return words.any(func(w): return (bare if String(w).begins_with("ท่า") else n).contains(String(w)))
