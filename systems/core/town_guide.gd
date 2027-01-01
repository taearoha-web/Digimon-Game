class_name TownGuide
extends RefCounted
## Where everything in Mistwood is, in the game's own words: what each villager is for, the
## quarter it stands in and which way that is from the Tree of Light, how to get there and
## which places are a sight. The town map (TownMapScreen) shows it and the world players tell
## it (ChatGuide, ChatTalks, WorldChat). Every spot is read off TownPlan and
## Zone._villagers, so a word here can't be about a place that is not there.

const TREE := "ต้นไม้แห่งแสง"
## Before a quarter's id among the places ("at_lake"), so no service is taken for a quarter.
const VIEW := "at_"

## What stands in the town to be used, by role: "name" (short, on the map), "for" (what one
## goes there for) and "words" a player asks for it by.
const SERVICES := {
	"elder": {"name": "ผู้ใหญ่บ้าน", "for": "รับและส่งเควสต์", "words": ["ผู้ใหญ่บ้าน", "ที่รับเควส", "ที่ส่งเควส", "npcเควส", "npc เควส"]},
	"healer": {"name": "รักษา", "for": "ฟื้น HP กับ MP เต็ม ฟรี", "words": ["ซิสเตอร์เมตตา", "ซิสเตอร์", "ที่ฟื้นเลือด", "ที่รักษา", "npcฮีล", "npc ฮีล"]},
	"storage": {"name": "คลัง", "for": "ฝากของ ขยายกระเป๋า", "words": ["เจ้าของคลัง", "คลังเก็บของ", "คลังฝากของ", "โกดัง", "ที่ฝากของ", "คลัง"]},
	"reward": {"name": "แลกรางวัล", "for": "แลกเหรียญลีกและแต้มอีเวนต์", "words": ["ร้านแลกของรางวัล", "ร้านแลกรางวัล", "ร้านรางวัล", "ที่แลกรางวัล", "ที่แลกของรางวัล"]},
	"guide": {"name": "ครูฝึก", "for": "แนะนำการเล่น", "words": ["ครูฝึก"]},
	"daily": {"name": "เควสต์รายวัน", "for": "กระดานงานประจำวัน", "words": ["กระดานเควส", "บอร์ดเควส", "กระดานรายวัน", "เควสรายวัน", "เควสต์รายวัน"]},
	"warp": {"name": "เสาวาร์ป", "for": "ไปทุกแมพที่เลเวลถึง ฟรี", "words": ["เสาวาร์ป", "จุดวาร์ป", "ที่วาร์ป", "คริสตัลวาร์ป"]},
	"shop": {"name": "ร้านค้า", "for": "ซื้อยา อาวุธ เกราะ และขายของ", "words": ["พ่อค้าเก่งกาจ", "ร้านขายยา", "ที่ซื้อยา", "ร้าน npc", "ร้านnpc", "ร้านค้า npc", "ร้านค้าnpc", "ร้านค้า", "พ่อค้า"]},
	"forge": {"name": "ตีบวก", "for": "ตีบวก ผสมชุดเซต อัปเกรดชุดดาว", "words": ["ช่างตีเหล็ก", "ช่างหนวดแดง", "ที่ตีบวก", "เตาตี", "โรงตีเหล็ก", "ร้านตีบวก"]},
	"registry": {"name": "ทะเบียน", "for": "ดูว่าใครออนไลน์อยู่ไหน", "words": ["นายทะเบียนเกม", "ทะเบียนผู้เล่น", "ทะเบียนเกม"]},
	"job": {"name": "เลื่อนอาชีพ", "for": "เลื่อนขั้นอาชีพ", "words": ["ผู้เปลี่ยนชะตา", "ที่เปลี่ยนอาชีพ", "ที่เลื่อนอาชีพ", "ที่เลื่อนขั้น", "npcเปลี่ยนอาชีพ", "npc เปลี่ยนอาชีพ"]},
	"skill": {"name": "สกิล", "for": "ซื้อตำราและฝึกสกิล", "words": ["ปรมาจารย์สกิล", "ที่เรียนสกิล", "ที่ฝึกสกิล", "ที่ซื้อตำรา", "npcสกิล", "npc สกิล"]},
	"sage": {"name": "เทวาลัย", "for": "บททดสอบเทวาลัย", "words": ["เทวฤๅษี", "ฤๅษี", "ฤาษี", "บททดสอบเทวาลัย", "npcเทวาลัย", "npc เทวาลัย"]},
	"scholar": {"name": "นักปราชญ์", "for": "เนื้อเรื่องบทที่ 2", "words": ["นักปราชญ์", "ปิ่นดารา", "npcบทที่ 2", "npc บทที่ 2"]},
	"tower": {"name": "หอคอย", "for": "ขึ้นหอคอยไม่รู้จบ", "words": ["ผู้เฝ้าหอคอย", "ทางเข้าหอคอย", "ประตูหอคอย", "หอคอย"]},
	"raid": {"name": "วิหารอสูร", "for": "ดันเจี้ยนปาร์ตี้วิหารอสูรโลหิต", "words": ["ผู้เฝ้าวิหารโลหิต", "ทางเข้าวิหารอสูร", "ประตูวิหารอสูร", "ทางเข้าดันเจี้ยน", "ทางเข้าดัน", "npcดัน", "npc ดัน"]},
	"dungeon": {"name": "สุสานมังกร", "for": "ดันเจี้ยนสุสานมังกรโบราณ", "words": ["ผู้เฝ้าสุสานมังกร", "ทางเข้าสุสานมังกร", "ประตูสุสานมังกร", "ทางเข้าสุสาน"]},
	"maze": {"name": "เขาวงกต", "for": "สงครามเขาวงกต", "words": ["ผู้เฝ้าเขาวงกต", "ทางเข้าเขาวงกต", "ประตูเขาวงกต"]},
	# (สนามประลองกล้าหาญ is leaving the game: on the map while its keeper stands, asked for no more.)
	"arena": {"name": "สนามประลอง", "for": "สู้มอนสเตอร์ 3 รอบ", "words": []},
	"pvp": {"name": "จัดอันดับ", "for": "ดวลไต่แรงก์", "words": ["ผู้จัดการลีก", "ที่ดวลจัดอันดับ", "npcจัดอันดับ", "npc จัดอันดับ"]},
	"guild": {"name": "กิลด์", "for": "ดูและสมัครกิลด์ ร้านแต้มกิลด์", "words": ["นายทะเบียนกิลด์", "ที่สมัครกิลด์", "ที่เข้ากิลด์", "npcกิลด์", "npc กิลด์"]},
	"guildwar": {"name": "สงครามกิลด์", "for": "สมัครชิงปราสาท", "words": ["ผู้บัญชาการสงคราม", "ผู้บัญชาการ", "ที่สมัครวอ", "ที่สมัครสงครามกิลด์", "ที่ลงวอ"]},
	"hall_door": {"name": "โถงกิลด์", "for": "ห้องของสมาชิกกิลด์", "words": ["ประตูโถงกิลด์", "ทางเข้าโถงกิลด์", "โถงกิลด์"]},
	"pet": {"name": "สัตว์เลี้ยง", "for": "เลือกและดูแลสัตว์เลี้ยง", "words": ["ผู้ดูแลสัตว์เลี้ยง", "คอกสัตว์เลี้ยง", "คอกสัตว์", "ที่เลือกสัตว์เลี้ยง", "ที่รับสัตว์เลี้ยง"]},
	"gate": {"name": "ประตูเมือง", "for": "เดินออกไปทุ่งหญ้ามิสต์วูด", "words": ["ประตูเมือง", "ทางออกเมือง", "ทางออกหมู่บ้าน", "ทางไปทุ่งหญ้า"]},
}

## The quarters people go to look at: what there is to see (as world/town/quarters/* builds
## it, town_plan_test looks), and what one asks for it by.
const VIEWS := {
	"plaza": {"see": "%sต้นยักษ์ ดอกไม้สีม่วงชมพูห้อยเป็นสาย" % TREE, "words": ["ลานพฤกษา", "ต้นไม้แห่งแสง", "ต้นไม้ยักษ์", "ต้นไม้ใหญ่", "ลานกลางเมือง"]},
	"market": {"see": "โคมสายรุ้งทั้งถนนกับแผงร้านผู้เล่น", "words": ["ถนนตลาด", "ตลาดโคม", "ตลาดผู้เล่น", "ตลาด"]},
	"academy": {"see": "สถาบันใหญ่หลังคาสีน้ำเงินที่ปลายถนน", "words": ["สถาบัน"]},
	"temple": {"see": "โดมลายดาวกับบันไดคริสตัลลอยขึ้นฟ้า", "words": ["วิหารดวงดาว", "วิหารดาว", "บันไดคริสตัล"]},
	"portals": {"see": "ประตูมิติใหญ่สี่บานรอบลาน", "words": ["ลานประตูมิติ", "ประตูมิติ"]},
	"arena": {"see": "ลานประลองหน้าปราสาทกิลด์", "words": ["ปราสาทกิลด์", "ลานประลอง"]},
	"lake": {"see": "บ้านเห็ดรอบทะเลสาบกับเห็ดแดงยักษ์", "words": ["บ้านเห็ด", "หมู่บ้านเห็ด", "ทะเลสาบ", "น้ำตก", "เห็ดแดงยักษ์"]},
	"forest": {"see": "ต้นไม้ยักษ์เรืองแสงกับกวางขาวข้างบ่อน้ำ", "words": ["ป่าเรืองแสง", "กวางขาว", "บ้านต้นไม้"]},
	"avenue": {"see": "ต้นไม้ดอกบานสองข้างทางยาวถึงประตูเมือง", "words": ["ถนนประตูเมือง", "ถนนดอกไม้"]},
	"harbour": {"see": "เรือเหาะลำใหญ่ลอยอยู่เหนือทะเลเมฆ", "words": ["ท่าเรือเหาะ", "ท่าเรือ", "เรือเหาะ"]},
	"lavender": {"see": "ลาเวนเดอร์สีม่วงเต็มทุ่งกับกังหันลม", "words": ["ลาเวนเดอร์", "กังหันลม"]},
	"orchard": {"see": "ต้นแอปเปิลสีทองต้นใหญ่กลางสวน", "words": ["สวนผลไม้", "ผลไม้ทองคำ", "แอปเปิลทอง", "แอปเปิลสีทอง"]},
	"flowers": {"see": "ดอกไม้เป็นแถบสีรุ้งกับซุ้มกุหลาบรูปหัวใจ", "words": ["ทุ่งดอกไม้", "ดอกไม้สายรุ้ง", "ซุ้มกุหลาบ"]},
}
## The quarters a player names first when asked for a pretty place.
const PRETTY: Array[String] = ["temple", "lake", "forest", "lavender", "flowers", "orchard", "harbour", "plaza"]

## Asked where something is, or the way to it.
const ASKS := ["อยู่ไหน", "อยู่ที่ไหน", "อยู่ตรงไหน", "อยู่แถวไหน", "ตรงไหน", "ไปยังไง", "ไปทางไหน", "ทางไหน", "เดินไปไง", "ไปไง", "หาไม่เจอ", "หาไม่เจอเลย", "อยู่ทิศไหน", "ทิศไหน"]
## Asked for a fast way through the town.
const FAST := ["เมืองใหญ่", "เมืองกว้าง", "หมู่บ้านใหญ่", "หมู่บ้านกว้าง", "แผนที่เมือง", "แผนที่หมู่บ้าน", "ไปเร็ว", "ไปไว", "ไปทันที", "เดินไกล", "วาร์ปในเมือง", "วาร์ปในหมู่บ้าน", "ทางลัด", "หลงทาง", "เดินนาน"]
const FAST_ASK := ["ยังไง", "ไหม", "ไง", "มีวิธี", "ทำไง", "ตรงไหน", "อยู่ไหน", "หลงทาง", "เดินไกล", "เดินนาน", "กดตรง", "เปิด"]
## Asked for a pretty place in the town.
const PHOTO := ["ถ่ายรูป", "ที่สวย", "ตรงไหนสวย", "มุมสวย", "ที่ไหนสวย", "วิวสวย", "น่าเที่ยว", "ที่เที่ยว", "เดินเล่นที่ไหน", "เดินเล่นตรงไหน"]
## A line about somewhere else (a field, a monster): not the town's business.
const ELSEWHERE := ["แมพ", "สนาม", "มอน", "บอส", "ดรอป", "ล่า", "ฟาร์ม", "เก็บเวล", "ผู้เล่น", "กี่ชิ้น"]

static var _places: Array[Dictionary] = []


## Everything the map can take the hero to: {id, kind ("npc", "view"), name, title, for, at
## (where it stands), stand (where one stops before it), look, district}. The services first,
## in the order of SERVICES, then the quarters.
static func places() -> Array[Dictionary]:
	if not _places.is_empty():
		return _places
	var spots := {}
	for v in Zone._villagers():
		var ahead: Vector3 = ((v[6] as Vector3) - (v[4] as Vector3)) * Vector3(1, 0, 1)
		spots["sage" if v[0] == AscensionData.ROLE else String(v[0])] = [v[4], ahead.normalized(), String(v[1])]
	var south := TownPlan.START - TownPlan.NOTICE
	spots["daily"] = [TownPlan.NOTICE, south.normalized(), "กระดานเควสต์รายวัน"]
	spots["warp"] = [TownPlan.WARP, (TownPlan.START - TownPlan.WARP).normalized(), "เสาวาร์ป"]
	spots["hall_door"] = [TownPlan.HALL_DOOR, Vector3(sin(TownPlan.HALL_DOOR_YAW), 0, cos(TownPlan.HALL_DOOR_YAW)), "ประตูโถงกิลด์"]
	spots["gate"] = [TownPlan.GATE, (TownPlan.ARRIVAL - TownPlan.GATE).normalized(), "ประตูเมืองสู่ทุ่งหญ้ามิสต์วูด"]
	for id: String in SERVICES:
		if not spots.has(id):
			continue
		var at: Vector3 = spots[id][0]
		var stand := TownPlan.ARRIVAL if id == "gate" else at + (spots[id][1] as Vector3) * 2.4
		_places.append({"id": id, "kind": "npc", "name": SERVICES[id].name, "title": spots[id][2], "for": SERVICES[id]["for"],
			"at": at, "stand": stand, "look": at, "district": String(district_near(at).id)})
	for d in TownPlan.DISTRICTS:
		var id: String = d.id
		var middle := Vector3(d.center.x, 0, d.center.y)
		_places.append({"id": VIEW + id, "kind": "view", "name": d.name, "title": d.name, "for": VIEWS[id].see,
			"at": middle, "stand": d.spot, "look": middle if id != "avenue" else TownPlan.GATE, "district": id})
	return _places


static func place(id: String) -> Dictionary:
	for p in places():
		if p.id == id:
			return p
	return {}


## The quarter `spot` is in, or the nearest one.
static func district_near(spot: Vector3) -> Dictionary:
	var d := TownPlan.district_at(spot)
	if not d.is_empty():
		return d
	var best := {}
	var near := INF
	for e in TownPlan.DISTRICTS:
		var far := Vector2(spot.x, spot.z).distance_to(e.center)
		if far < near:
			near = far
			best = e
	return best


# --- Directions ---------------------------------------------------------------------------

const COMPASS := ["ทิศตะวันออก", "ทิศตะวันออกเฉียงใต้", "ทิศใต้", "ทิศตะวันตกเฉียงใต้", "ทิศตะวันตก", "ทิศตะวันตกเฉียงเหนือ", "ทิศเหนือ", "ทิศตะวันออกเฉียงเหนือ"]
## The same as somebody sees it who has just come into the town and looks at the tree.
const SIDES := ["ขวามือ", "ขวามือค่อนไปข้างหลัง", "ข้างหลัง", "ซ้ายมือค่อนไปข้างหลัง", "ซ้ายมือ", "ซ้ายมือเลยต้นไม้ไป", "ตรงไปหลังต้นไม้", "ขวามือเลยต้นไม้ไป"]


## Which of the eight ways `spot` lies from the Tree of Light (0 east, then clockwise).
static func octant(spot: Vector3) -> int:
	return posmod(roundi(atan2(spot.z, spot.x) / (PI * 0.25)), 8)


## "ทิศเหนือ" and so on: the way to `spot` from the Tree of Light.
static func compass(spot: Vector3) -> String:
	return COMPASS[octant(spot)]


## Where a place is, in one phrase: its quarter and the way there.
static func where_text(p: Dictionary) -> String:
	var at: Vector3 = p.at
	if String(p.district) == "plaza" and p.kind == "npc":
		return "%s ข้าง%s ฝั่ง%s" % [TownPlan.district("plaza").name, TREE, compass(at).trim_prefix("ทิศ")]
	if String(p.district) == "plaza":
		return "กลางเมืองเลย"
	var way := "ทาง%sของเมือง" % compass(at)
	return way if p.kind == "view" else "%s %s" % [TownPlan.district(String(p.district)).name, way]


# --- What the players answer (ChatGuide) ------------------------------------------------------

## What normalized line `n` asks of the town: {id "town:<place>" / "town:fast" / "town:photo",
## facet "where"}, {} for nothing.
static func read(n: String) -> Dictionary:
	var asks := _has(n, ASKS)
	if _has(n, PHOTO) and not _has(n, ELSEWHERE) and (n.contains("เมือง") or n.contains("หมู่บ้าน") or n.contains("ถ่ายรูป")):
		return {"id": "town:photo", "facet": "where"}
	var id := find(n) if asks else ""
	if id != "" and not _has(n, ELSEWHERE.filter(func(w): return not String(w) in ["สนาม", "ผู้เล่น"])):
		return {"id": "town:" + id, "facet": "where"}
	if _has(n, FAST) and _has(n, FAST_ASK) and not _has(n, ELSEWHERE):
		return {"id": "town:fast", "facet": "how"}
	return {}


## The place line `n` names (the longest of the words it is asked for by), "" for none.
static func find(n: String) -> String:
	var best := ""
	var length := 0
	for table: Dictionary in [SERVICES, VIEWS]:
		for id: String in table:
			for w: String in table[id].words:
				if w.length() > length and n.contains(w):
					best = id if table == SERVICES else VIEW + id
					length = w.length()
	return best


## What a later line calls it by.
static func name_of(id: String) -> String:
	var p := place(id.trim_prefix("town:"))
	return "" if p.is_empty() else String(p.name)


## The ways to say the answer to `id` (read's).
static func answers(id: String) -> Array:
	var what := id.trim_prefix("town:")
	if what == "fast":
		return ["ในเมืองแตะแผนที่เล็กมุมขวาบน เลือกที่ที่จะไปแล้วกดไปทันที ฟรีด้วย หรือกดเดินไปก็มีลูกศรทองพาไป",
			"เปิดแผนที่เมืองสิ แตะแผนที่เล็กมุมขวาบนตอนอยู่ในเมือง หรือกดจากเสาวาร์ปก็ได้ เลือกที่แล้วไปทันทีได้เลย",
			"เมืองกว้างแต่ไม่ต้องเดินเอง แผนที่เมืองมีปุ่มไปทันทีกับปุ่มเดินไป ไม่เสียเหรียญ"]
	if what == "photo":
		var out: Array = []
		for k in PRETTY.size():
			var a := place(VIEW + PRETTY[k])
			var b := place(VIEW + PRETTY[(k + 3) % PRETTY.size()])
			out.append("ลองไป%sสิ มี%s หรือ%sก็สวย กลางคืนในเกมโคมไฟสว่างด้วย" % [a.name, a["for"], b.name])
		return out
	var p := place(what)
	if p.is_empty():
		return []
	var at: Vector3 = p.at
	if p.kind == "view":
		if String(p.district) == "plaza":
			return ["%sอยู่กลางเมืองเลย %s เสาวาร์ปก็อยู่ในลานนั้นแหละ" % [p.name, p["for"]]]
		return ["%sอยู่%s เข้าเมืองมาแล้วหันหน้าหา%s ก็คือ%s" % [p.name, where_text(p), TREE, SIDES[octant(at)]],
			"จาก%sเดินไปทาง%s ถึง%sเลย หรือกดไปทันทีในแผนที่เมืองก็ได้" % [TREE, compass(at), p.name]]
	return ["%sอยู่%s แตะแผนที่เล็กมุมขวาบนแล้วกดไปทันทีได้เลย" % [p.title, where_text(p)],
		"%s อยู่ที่%s นะ %s" % [p.title, where_text(p), p["for"]]]


## Placeholders of the talks and single lines (ChatThreads.fixed_vars): "%tn<quarter>" its
## name, "%tw<quarter>" the way to it, "%ts<quarter>" what there is to see.
static func vars() -> Dictionary:
	var out := {"%ttree": TREE, "%ttownmap": "แผนที่เมือง"}
	for p in places():
		if p.kind == "view":
			out["%tn" + String(p.district)] = String(p.name)
			out["%tw" + String(p.district)] = compass(p.at)
			out["%ts" + String(p.district)] = String(p["for"])
	return out


static func _has(n: String, words: Array) -> bool:
	return words.any(func(w): return n.contains(String(w)))
