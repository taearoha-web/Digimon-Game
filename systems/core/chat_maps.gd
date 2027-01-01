class_name ChatMaps
extends RefCounted
## What the world players know of the map plan (MapPlan): which map suits whom, where a thing
## is found, what a map drops and is hunted for, its hunt points and what they buy, the field
## events running now. ChatGuide hands it the lines about these (read, answers); ChatThreads
## takes its words (vars) for the players' own talk. Every name, chance, price and minute is
## read off MapPlan, MapLoot, HuntPoints and FieldEvents (MapLife) at the moment it is said;
## before MapPlan.OPEN_UNIX nobody speaks of it as running.

const MAX := 150

const ASK := ["ที่ไหน", "ตรงไหน", "แมพไหน", "แมพอะไร", "แผนที่ไหน", "สนามไหน", "จากไหน", "แถวไหน", "ไปไหน", "อยู่ไหน", "หายังไง", "หาไง"]
const GAIN := ["หา", "ดรอป", "ฟาร์ม", "เก็บ", "ล่า", "ได้จาก", "ออก", "มี"]
## Words of a plain thing and what it is here: a slot, the wings, the books, the forge jewels.
const THINGS := [["แหวน", "ring"], ["สร้อย", "amulet"], ["หมวก", "helm"], ["รองเท้า", "boots"], ["ชุดเกราะ", "armor"], ["เสื้อเกราะ", "armor"], ["เกราะ", "armor"], ["อาวุธ", "weapon"],
	["ปีก", "wing"], ["หนังสือสกิล", "book"], ["ตำราสกิล", "book"], ["สกิลบุ๊ค", "book"], ["หนังสือ", "book"], ["ตำรา", "book"]]
## A line with one of these asks of a particular set, a price or another trade (answered elsewhere).
const NOT_PLAIN := ["จตุรเทพ", "เทวาลัย", "เทพมังกร", "มังกรฟ้า", "มังกร", "เซต", "จิ้งจอก", "กิลด์", "ประจำอาชีพ", "ซื้อ", "ขาย", "ราคา", "กี่ทอง", "ร้าน", "ตีบวก", "หลอม", "อัปเกรด", "แก่น", "เกล็ด", "คอสตูม", "ใส่อะไร", "แต่งงาน"]
const BEST := ["ไปแมพไหน", "แมพไหนดี", "แมพไหนเหมาะ", "แมพไหนคุ้ม", "แมพอะไรดี", "ล่าแมพไหน", "ฟาร์มแมพไหน", "แมพไหนต่อ", "แมพต่อไป", "ควรไปแมพ", "เหมาะกับแมพ", "แผนที่ไหนดี", "ล่าที่ไหนดี", "ฟาร์มที่ไหนดี", "ฟาร์มไหนดี",
	"เก็บเวลที่ไหน", "เก็บเวลไหน", "เก็บเลเวลที่ไหน", "เก็บเลเวลไหน", "อัปเวลที่ไหน", "อัพเวลที่ไหน", "อัปเลเวลที่ไหน", "อัพเลเวลที่ไหน", "เก็บดาวที่ไหน", "ฟาร์มดาวที่ไหน", "เก็บดาวแมพไหน", "เก็บเลเวลแมพไหน", "เก็บเวลแมพไหน"]
const POINTS := ["แต้มล่า", "แต้มแมพ", "แต้มประจำแมพ", "แต้มในแมพ"]
const SWAP := ["แลกอะไรได้", "แลกไรได้", "แลกได้อะไร", "แลกอะไรดี", "แลกแต้ม", "เอาแต้มไปแลก", "แต้มแลก"]
## Points of other places (the league, the events, the dragon hunt).
const OTHER_POINTS := ["ลีก", "กิจกรรม", "เหรียญ", "ล่ามังกร", "มังกรแก้ว", "แต้มกิลด์", "แต้มสเตตัส", "แต้มสกิล", "สะสมประจำ", "ชิ้นส่วน"]
const EVENTS := ["หีบสมบัติ", "ฝูงบุก", "จ่าฝูง", "เหตุการณ์ในแมพ", "เหตุการณ์อะไร", "มีเหตุการณ์", "เหตุการณ์แมพ"]
const LOOT := ["ดรอปอะไร", "ดรอปไร", "มีอะไรดี", "ได้อะไรบ้าง", "เด่นอะไร", "เด่นเรื่อง", "ล่าอะไร", "หาอะไรได้", "ของเด่น"]


## The subject of normalized line `n` here ({id: "map:...", facet}), {} for none.
static func read(n: String, t: float) -> Dictionary:
	var other := _has(n, OTHER_POINTS)
	var id := ""
	if not other and (_has(n, SWAP) or (_has(n, POINTS) and n.contains("แลก"))):
		id = "swap"
	elif not other and _has(n, POINTS):
		id = "points"
	elif _has(n, EVENTS) and not n.contains("จิ้งจอก"):
		id = "event"
	elif not MapPlan.open(t):
		# The rest is the plan's: until it opens the old answers hold.
		return {}
	elif _has(n, LOOT) and zone_in(n) != &"":
		id = "loot"
	elif thing_in(n) != "":
		id = "find"
	elif _has(n, BEST):
		id = "best"
	return {} if id == "" else {"id": "map:" + id, "facet": ""}


## What a later line calls it by.
static func name_of(id: String) -> String:
	match id:
		"map:points", "map:swap":
			return "แต้มล่า"
		"map:event":
			return "หีบสมบัติ"
	return ""


## The plain thing line `n` asks the place of ("ring", "wing", "book"...), "" for none.
static func thing_in(n: String) -> String:
	if not _has(n, ASK) or _has(n, NOT_PLAIN) or not _has(n, GAIN):
		return ""
	for row: Array in THINGS:
		if n.contains(String(row[0])):
			return String(row[1])
	return ""


## The map of the plan line `n` names, &"" for none.
static func zone_in(n: String) -> StringName:
	for f in ChatLexicon.find(n, false):
		if String(f.kind) == "zone" and MapPlan.has(StringName(f.id)):
			return StringName(f.id)
	return &""


## The ways to answer subject `id` of line `n`: one of them is said. `h`: the hero's public
## sheet, `p`: who answers (its index and place).
static func answers(id: String, n: String, h: Dictionary, p: Dictionary, t: float) -> Array:
	var level := maxi(1, int(h.get("level", 1)))
	var stars := int(h.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	var out: Array = []
	match id:
		"map:points":
			out = _points(t)
		"map:swap":
			out = _swap(zone_in(n), level, stars, t)
		"map:event":
			out = _events(n, level, stars, p, t)
		"map:loot":
			out = [loot_text(zone_in(n), t)]
		"map:find":
			out = _find(thing_in(n), level, stars, t)
		"map:best":
			var asked := ChatMind._level_in(n)
			if asked > 0:
				level = mini(asked, Game.MAX_LEVEL)
				stars = stars if level == int(h.get("level", 1)) else 0
			out = _best(level, stars, t)
	return out.map(func(x): return spaced(String(x))).filter(func(x): return x != "" and x.length() <= MAX)


## `text` with the gap Thai leaves between a number and the word after it ("ปีก Lv.100 ไปล่า").
static func spaced(text: String) -> String:
	var out := ""
	for k in text.length():
		var c := text.unicode_at(k)
		if k > 0 and c >= 0x0E01 and c <= 0x0E4E and text.unicode_at(k - 1) >= 48 and text.unicode_at(k - 1) <= 57:
			out += " "
		out += text[k]
	return out


## When the plan opens, in words ("2 ม.ค. 06:00").
static func start_text() -> String:
	var at := WorldEvents.time_of_day(float(MapPlan.OPEN_UNIX))
	return "2 ม.ค. %02d:%02d" % [at / 3600, (at % 3600) / 60]


static func title(zone: StringName) -> String:
	return String(ZoneData.get_zone(zone).get("name", ""))


# --- The answers ------------------------------------------------------------------------

static func _best(level: int, stars: int, t: float) -> Array:
	var zone := MapPlan.best_for(level, stars)
	var who := "★%d" % stars if MapPlan.by_stars(zone) else "Lv.%d" % level
	var out := ["%s ไป%sเลย กำลังพอดีมือ แมพนี้เด่นเรื่อง%s" % [who, title(zone), MapPlan.say(zone)],
		"%s ล่าที่%sคุ้มสุด ได้ลุ้น%sด้วย" % [who, title(zone), MapPlan.say(zone)]]
	var offer := first_offer(zone)
	if not offer.is_empty() and MapLife.has_points(t):
		out.append("%s เหมาะกับ%s เด่นเรื่อง%s แถมเก็บ%sแลก%sได้ด้วย" % [who, title(zone), MapPlan.say(zone), _points_name(), offer.name])
	return out


static func _points_name() -> String:
	return String(MapLife.part("points").NAME) if MapLife.part("points") != null else "แต้มล่า"


static func _points(t: float) -> Array:
	if MapLife.part("points") == null:
		return []
	if not MapPlan.open(t):
		return ["แต้มล่าเริ่ม %s นะ ล่ามอนแมพไหนได้แต้มของแมพนั้น แล้วเอาไปแลกของเด่นของแมพได้" % start_text()]
	var p := MapPlan.POINTS
	return ["ล่ามอนในแมพไหนก็ได้แต้มล่าของแมพนั้น มอนธรรมดา %d เอลีท %d บอส %d เอาไว้แลกของเด่นของแมพแบบชัวร์ ๆ ไม่หมดอายุ" % [p.normal, p.elite, p.boss],
		"แต้มล่าแยกเป็นของแต่ละแมพ มอนตัวละ %d เอลีท %d บอส %d เหตุการณ์ในแมพ %d ถึง %d แต้ม สะสมครบก็แลกของได้เลย" % [p.normal, p.elite, p.boss, mini(p.chest, mini(p.horde, p.leader)), maxi(p.chest, maxi(p.horde, p.leader))]]


## The offers of `zone` worth a word ([{name, cost}]): the page's small change left out.
static func big_offers(zone: StringName) -> Array:
	var out: Array = []
	for e: Dictionary in MapLife.offers(zone):
		if String(e.id) != "small":
			out.append({"name": MapLife.offer_name(zone, String(e.id)), "cost": int(MapLife.cost(zone, String(e.id)))})
	return out


static func first_offer(zone: StringName) -> Dictionary:
	var list := big_offers(zone)
	return {} if list.is_empty() else list[0]


static func _swap(named: StringName, level: int, stars: int, t: float) -> Array:
	if MapLife.part("points") == null:
		return []
	if not MapPlan.open(t):
		return ["ยังแลกไม่ได้นะ แต้มล่าเริ่ม %s ล่าแมพไหนก็ได้แต้มของแมพนั้นไว้แลกของ" % start_text()]
	var zone := named if named != &"" else MapPlan.best_for(level, stars)
	var list := big_offers(zone)
	if list.is_empty():
		return []
	var out: Array = []
	for head: String in ["แต้มล่า%sแลกได้ " % title(zone), "ถ้าเป็นแต้มล่าของ%s มี " % title(zone)]:
		var said := head
		for k in list.size():
			var bit := "%s%s %s แต้ม" % [" · " if k > 0 else "", list[k].name, ChatFacts.thousands(int(list[k].cost))]
			if (said + bit).length() > MAX - 14:
				break
			said += bit
		out.append(said)
	out[1] += " ใช้ข้ามแมพไม่ได้นะ"
	return out


## Minutes as people say them, to stand after a word (" 3 นาที", "ไม่ถึงนาที").
static func minutes(seconds: float) -> String:
	return "ไม่ถึงนาที" if seconds < 60.0 else " %d นาที" % int(seconds / 60.0)


static func _events(n: String, level: int, stars: int, p: Dictionary, t: float) -> Array:
	if MapLife.part("events") == null:
		return []
	if not MapPlan.open(t):
		return ["เหตุการณ์ในแมพเริ่ม %s นะ จะมีหีบสมบัติ ฝูงบุก กับจ่าฝูง สลับกันมาทุกแมพล่า" % start_text()]
	var every := "ทุกแมพมีเหตุการณ์รอบละ %d นาที อยู่ %d นาที" % [MapPlan.EVENT_PERIOD / 60, MapPlan.EVENT_LENGTH / 60]
	var kind := ""
	for k: String in MapPlan.EVENT_KINDS:
		if n.contains(MapLife.event_name(k)):
			kind = k
	# The map it names, the hero's own, then the others it may enter, the nearest to it first.
	var named := zone_in(n)
	var zones: Array[StringName] = []
	if named != &"":
		zones.append(named)
	else:
		zones = MapPlan.order().filter(func(z): return may_enter(z, level, stars))
		zones.reverse()
		var fit := MapPlan.best_for(level, stars)
		zones.erase(fit)
		zones.push_front(fit)
	var on: PackedStringArray = []
	for zone in zones:
		var e := MapLife.event_now(zone, t)
		# (Not one that is over before anybody gets there.)
		if e.is_empty() or (kind != "" and String(e.kind) != kind) or float(e.until) - t < 30.0:
			continue
		on.append("%sมี%s เหลือ%s" % [title(zone), e.name, minutes(float(e.until) - t)])
		if on.size() >= 2:
			break
	if not on.is_empty():
		var said := "ตอนนี้" + " · ".join(on)
		return [said + " ดูจุดบนแผนที่เล็กในแมพได้เลย", said + (" เดินไปเปิดได้เลย" if kind == "chest" else " รีบไปนะ")]
	var what := MapLife.event_name(kind) if kind != "" else "เหตุการณ์"
	var next := MapLife.event_next(zones[0], t)
	var out := ["ตอนนี้แมพที่คุณไปได้ยังไม่มี%sเลย %s" % [what, every]]
	if not next.is_empty():
		out.append("ตอนนี้%sยังไม่มี%s รอบต่อไปเป็น%s อีก%s" % [title(zones[0]), what, next.name, minutes(float(next.start) - t)])
	return out


## Whether a hero of `level` and `stars` may hunt in `zone`, and it is no field far below it.
static func may_enter(zone: StringName, level: int, stars: int) -> bool:
	if MapPlan.by_stars(zone):
		return level >= Game.MAX_LEVEL and stars >= int(ZoneData.get_zone(zone).get("star", 0))
	return level >= int(MapPlan.MAPS[zone].from)


## What `zone` drops best, with the chances of now (MapLoot), or what it is hunted for.
static func loot_text(zone: StringName, t: float) -> String:
	if zone == &"":
		return ""
	var said := "%s (%s) เด่นเรื่อง%s" % [title(zone), MapPlan.band(zone).replace("–", "-"), MapPlan.say(zone)]
	var k := 0
	for r: Dictionary in MapLife.rows(zone, t):
		if float(r.chance) <= 0.0 or k >= 3:
			continue
		var bit := "%s%s %s%%" % [" ดรอป" if k == 0 else " · ", r.name, ChatFacts.pct(float(r.chance))]
		if (said + bit).length() > MAX - 8:
			break
		said += bit
		k += 1
	return spaced(said + (" ต่อตัว" if k > 0 else ""))


## Where the plain `thing` is hunted, by who asks: the map whose feature it is, and for a
## starred hero the map of its own stars.
static func _find(thing: String, level: int, stars: int, t: float) -> Array:
	var maps := maps_for(thing)
	var parts: PackedStringArray = []
	for zone in maps:
		parts.append("%s (%s)" % [title(zone), MapPlan.band(zone).replace("–", "-")])
	var places := " กับ".join(parts)
	var word := String(ItemData.SLOT_NAMES.get(thing, {"wing": "ปีก Lv.%d" % ItemData.WING_DROP_LEVEL, "book": "หนังสือสกิล"}.get(thing, "")))
	var out: Array = []
	var own := MapPlan.best_for(level, stars)
	if stars >= 1:
		out.append_array(_find_starred(thing, word, own, stars))
	if thing == "book":
		out.append("หนังสือสกิลไปหาที่%s ดรอปบ่อยกว่าแมพอื่น x%d เลย" % [places, int(MapPlan.feature(maps[0]).times)])
	elif out.is_empty() and ItemData.SLOTS.has(thing) and thing != "wings" and not maps.is_empty() and not maps.has(own):
		# Gear of its own level falls in its own map; the map hunted for it is another's.
		out.append("%sเลเวลคุณหาที่%s ได้เลย มอนดรอปทุกช่อง ส่วนที่ดรอป%sเพิ่ม %s%% คือ%s" % [word, title(own), word, ChatFacts.pct(float(MapPlan.feature(maps[0]).chance)), places])
	elif not maps.is_empty() and (out.is_empty() or thing == "wing"):
		out.append("%sไปล่าที่%s เลย แมพนั้นดรอป%sเพิ่มอีก %s%% ต่อตัว" % [word, places, word, ChatFacts.pct(float(MapPlan.feature(maps[0]).chance))])
	return out


## The maps hunted for `thing`: a slot, "wing", "book", or a find that rolls twice there
## ("jewel", "core", "scale", "divine").
static func maps_for(thing: String) -> Array[StringName]:
	var out: Array[StringName] = []
	for zone in MapPlan.order():
		var f := MapPlan.feature(zone)
		if String(f.get("slot", "")) == thing or String(f.kind) == thing or (f.get("what", []) as Array).has(thing):
			out.append(zone)
	return out


## The names of maps_for(`thing`) from the plan's opening on ("A กับ B"), "" before it.
static func places(thing: String, t: float) -> String:
	return " กับ".join(PackedStringArray(maps_for(thing).map(func(z): return title(z)))) if MapPlan.open(t) else ""


static func _find_starred(thing: String, word: String, own: StringName, stars: int) -> Array:
	var out: Array = []
	if thing == "book":
		return out
	if StarProgression.is_region(own) and thing != "wing":
		out.append("★%d หา%sที่%s ได้เลย ดรอปอุปกรณ์ดาว %d ทุกช่อง" % [stars, word, title(own), int(ZoneData.get_zone(own).gear_star)])
	elif thing == "wing":
		if stars >= SkyIsleData.ENTRY_STAR:
			out.append("ปีกเทพมังกรลุ้นที่%s %s%% ต่อตัว เข้าได้ตอน ★%d" % [SkyIsleData.TITLE, ChatFacts.pct(SkyIsleLoot.WING_DROP), SkyIsleData.ENTRY_STAR])
	elif thing in ["ring", "amulet"]:
		if stars >= UnderworldData.ENTRY_STAR:
			out.append("%s%sลุ้นที่%s %s%% ต่อตัว" % [word, ChaturGear.TAG, UnderworldData.TITLE, ChatFacts.pct(ChaturGear.RING_CHANCE if thing == "ring" else ChaturGear.AMULET_CHANCE)])
		out.append("%sดาว 200 ดรอปที่%sกับ%s %s%% ต่อตัว" % [word, DivineRegionData.TITLE, DrownedAbyssData.TITLE, ChatFacts.pct(EndgameFields.JEWELRY_NORMAL * 0.5)])
	else:
		if thing == "weapon" and stars >= SkyIsleData.ENTRY_STAR:
			out.append("อาวุธเทพมังกรลุ้นที่%s %s%% ต่อตัว เข้าได้ตอน ★%d" % [SkyIsleData.TITLE, ChatFacts.pct(SkyIsleLoot.WEAPON_DROP), SkyIsleData.ENTRY_STAR])
		if stars >= DivineGearData.STARS and DivineGearData.SLOTS.has(thing):
			out.append("%sชุดประจำอาชีพหาที่%s ดีสุด แมพนั้นดรอป x2" % [word, DivineRegionData.TITLE])
	return out


# --- The players' own words ---------------------------------------------------------------

## The event player state `me` is at now: one running in the map it hunts in, that it goes to
## (MapLife.joins) and has had the time to come to ({} for none).
static func event_of(me: Dictionary, t: float) -> Dictionary:
	if not String(me.get("doing", "")) in ["hunt", "boss"]:
		return {}
	var zone := StringName(me.get("place", ""))
	var e := MapLife.event_now(zone, t)
	if e.is_empty() or t < float(e.start) + MapLife.EVENT_COMING or not MapLife.joins(String(me.get("name", "")), zone, int(e.n)):
		return {}
	return e


## What player state `me` (news `mine`) can say of the plan at t: of the map it is really on
## (%mapsay, %mapband, %mapoffer, %mapcost), of the event it is at (%evname, %evleft) and of an
## exchange it made lately (%myswap, %swapzone). Nothing before the plan opens.
static func vars(me: Dictionary, mine: Dictionary, t: float) -> Dictionary:
	if not MapPlan.open(t):
		return {}
	var out := {"%evevery": str(MapPlan.EVENT_PERIOD / 60), "%ptelite": str(MapPlan.POINTS.elite), "%ptboss": str(MapPlan.POINTS.boss)}
	var zone := StringName(me.get("place", ""))
	if MapPlan.has(zone):
		out["%mapsay"] = MapPlan.say(zone)
		out["%mapband"] = MapPlan.band(zone)
		var offer := first_offer(zone)
		if not offer.is_empty():
			out["%mapoffer"] = offer.name
			out["%mapcost"] = ChatFacts.thousands(int(offer.cost))
		var e := event_of(me, t)
		if not e.is_empty() and float(e.until) - t >= 60.0:
			out["%evname"] = e.name
			out["%evleft"] = str(int((float(e.until) - t) / 60.0))
	var swap: Dictionary = mine.get("swap", {})
	if not swap.is_empty() and String(swap.get("item", "")) != "":
		out["%myswap"] = String(swap.item)
		out["%swapzone"] = title(StringName(swap.zone))
	return out


static func _has(n: String, words: Array) -> bool:
	return words.any(func(w): return n.contains(String(w)))
