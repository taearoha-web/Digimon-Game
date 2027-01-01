class_name ChatTrade
extends RefCounted
## Buying through the chat, free and offline like ChatBrain. The hero (or a world player,
## wish) types a buy request ("หาซื้อเพชรม่วง", "มีใครขายแหวนเทวาลัยไหม", "WTB chaos"): parse
## (ChatItems) reads exactly which thing is wanted, offers looks through the stalls kept
## right now (every online world player whose state is doing "stall") for lots that are that
## thing, and answers makes the replies. Every reply names who asked and the thing itself:
## up to MAX_SELLERS keepers who have it tell the lot, the price and where their stall
## stands; when nobody has it, somebody says so and where it comes from, and at most one
## keeper offers the nearest thing it really has, openly as another thing (nearest). A line
## that may mean several things, or names none of the game's, is asked back with the real
## names; what no stall may sell (mounts, pets, costumes, the fox's orb...) gets how it is
## got. follow reads the hero's next line ("เท่าไหร่", "อยู่ตรงไหน", "เอา 10 เม็ด", "เขากวาง")
## as about the same thing and the same keeper.

## Keepers answering one request, at most.
const MAX_SELLERS := 3
## Seconds before the first answer, and between two answers.
const FIRST_WAIT := Vector2(1.6, 2.8)
const NEXT_WAIT := Vector2(1.4, 2.8)
## A request is talked about for this many seconds (follow), and no other opens before its
## answers are out and read (CLEAR seconds after the last).
const TALK_TIME := 120.0
const CLEAR := 4.0
const SELLER_COLOR := Color("8ff0ff")
const NOTE_NAME := "ระบบ"
const SELL_LINES := [
	"%hero มี%what ราคา %price อยู่%where",
	"มีจ้า %hero! %what ราคา %price อยู่%where",
	"%hero %what ราคา %price มาที่%whereได้เลย",
	"%hero ร้านเรามี%what %price อยู่%where",
	"%hero ทางนี้ ๆ มี%what %price ที่%where",
]
const NONE_LINES := [
	"%hero ตอนนี้ไม่มีใครขาย%whatเลย ลองใหม่ทีหลังนะ",
	"%hero ดูทุกแผงแล้ว ไม่มีใครขาย%whatเลยอ่ะ",
	"%hero ตอนนี้ไม่มีใครขาย%whatเลย แผงเติมของทุก %restock ชั่วโมงนะ",
]
const INSTEAD_LINES := [
	"ไม่มี%whatนะ %hero มีแต่%other ราคา %price อยู่%where ใช้แทนก่อนไหม",
	"%hero ร้านเราไม่มี%what มีแต่%other ราคา %price อยู่%where เอาแทนไหม",
]
const WHICH_LINES := ["%hero หมายถึง%choices?", "%hero เอาอันไหนนะ %choices?", "%hero อันไหนเอ่ย %choices?"]
const UNKNOWN_LINES := ["%hero ไม่รู้จัก%whatนะ หมายถึง%choicesหรือเปล่า?", "%hero %what ไม่มีในเกมนะ หมายถึง%choicesหรือเปล่า?"]
const NO_IDEA_LINES := ["%hero ไม่รู้จัก%whatนะ ขอชื่อเต็มอีกทีได้ไหม", "%hero %what คืออันไหนนะ พิมพ์ชื่อเต็มให้หน่อย"]
const NO_SUCH_LINES := ["%hero ในเกมไม่มี%whatนะ"]
## Things a stall of the village never lays out (StallStock): how they are got instead.
const NEVER_ON_STALLS := ["fox_orb", "dark_steed_horn", "santa_box", "town_scroll", "halloween"]
## The hero level from which the village shop sells a potion (ShopScreen._stock).
const SHOP_LEVEL := {"hp_s": 1, "mp_s": 1, "hp_m": 7, "mp_m": 7, "hp_l": 16, "mp_l": 16, "hp_xl": 40, "mp_xl": 40, "hp_war": 70, "hp_xxl": 70, "mp_xxl": 70, "hp_god": 100}

## The hero's request is open until this moment of the world chat's clock
## (WorldPresence.chat_clock): no world player asks for something meanwhile.
static var hero_until := -1.0
static var _stalls := {}
## The market being read a little at a time (read_stalls), and when it was last read whole.
static var _reading := {}
static var _read_at := -INF
## Microseconds a frame for it, and seconds after which its keepers may be strangers again.
const READ_USEC := 7000
const READ_KEEPS := 3600.0


## What a line asks to buy (ChatItems.parse): {label, kind, ids / slot / bases / class /
## family / names, level, text...}, or {} when it is not a buy request.
static func parse(text: String) -> Dictionary:
	return ChatItems.parse(text)


## Whether `item` is exactly what request `req` asks for.
static func matches(req: Dictionary, item: Dictionary) -> bool:
	return ChatItems.matches(req, item)


## Every stall kept at time t with what it still has: [{index, name, lots}] (read once for
## the same moment and the same things bought).
static func stalls(t: float) -> Array:
	var key := _market_key(t)
	if String(_stalls.get("key", "")) == key:
		return _stalls.list
	var out: Array = []
	for i in WorldPlayers.size():
		if WorldPlayers.session_at(i, t).is_empty():
			continue
		var s := WorldPlayers.state(i, t)
		if bool(s.online) and String(s.doing) == "stall":
			out.append({"index": i, "name": String(s.name), "lots": StallStock.stock(i, t)})
	_stalls = {"key": key, "list": out}
	_read_at = t
	return out


## Reads the stalls of about time t until Time.get_ticks_usec() reaches `until`, to be
## carried on next frame: the moment it read them at once it has them all (stalls, offers and
## answers of that moment are a look-up), -1.0 before. Right after a start the keepers'
## forging is not worked out yet (WorldGear): seconds of work a phone cannot do in a frame.
static func read_stalls(t: float, until: int) -> float:
	if String(_stalls.get("key", "")) == _market_key(t):
		return t
	if _reading.is_empty() or absf(t - float(_reading.t)) > 20.0 or String(_reading.key) != _market_key(float(_reading.t)):
		_reading = {"t": t, "key": _market_key(t), "next": 0, "list": []}
	t = float(_reading.t)
	while int(_reading.next) < WorldPlayers.size():
		var i := int(_reading.next)
		if not WorldPlayers.session_at(i, t).is_empty():
			var s := WorldPlayers.state(i, t)
			if bool(s.online) and String(s.doing) == "stall":
				if not SantaBox.prewarm(i, t, until) or not WorldGear.advance(i, WorldPlayers.work_at(i, t), until):
					return -1.0
				_reading.list.append({"index": i, "name": String(s.name), "lots": StallStock.stock(i, t)})
		_reading.next = i + 1
		if Time.get_ticks_usec() >= until and i + 1 < WorldPlayers.size():
			return -1.0
	_stalls = {"key": String(_reading.key), "list": _reading.list}
	_read_at = t
	_reading = {}
	return t


## Whether the market was read lately (reading it again costs little).
static func is_read(t: float) -> bool:
	return absf(t - _read_at) <= READ_KEEPS


static func _market_key(t: float) -> String:
	return "%d|%d|%d" % [int(t * 2.0), hash(Game.profile.get("flags", {})) if Game.has_profile else 0, StallSold._sold.size()]


## The stalls kept at time t that have what `req` asks for: [{index, name, lots, count,
## price, asks, enough}] (count: pieces or units in all its lots, price: its cheapest lot,
## asks: the price of the lot it would offer (best_lot), enough: that lot holds as many as
## asked for): those with enough first, the cheapest offer first.
static func offers(req: Dictionary, t: float = -1.0) -> Array[Dictionary]:
	if t < 0.0:
		t = WorldPresence.clock()
	var out: Array[Dictionary] = []
	var need := int(req.get("count", 1))
	for stall in stalls(t):
		var lots: Array = (stall.lots as Array).filter(func(e): return matches(req, e.item))
		if lots.is_empty():
			continue
		lots.sort_custom(func(a, b): return int(a.price) < int(b.price))
		var count := 0
		for e in lots:
			count += int(e.item.get("count", 1))
		var o := {"index": int(stall.index), "name": String(stall.name), "lots": lots, "count": count, "price": int(lots[0].price)}
		var lot := best_lot(o, req)
		o["enough"] = int(lot.item.get("count", 1)) >= need
		o["asks"] = int(lot.price)
		out.append(o)
	out.sort_custom(_first_offer)
	return out


static func _first_offer(a: Dictionary, b: Dictionary) -> bool:
	if bool(a.enough) != bool(b.enough):
		return bool(a.enough)
	if int(a.asks) != int(b.asks):
		return int(a.asks) < int(b.asks)
	return int(a.index) < int(b.index)


## The world chat's answers to `req` at time t: [{index (-1: the system), speaker, text,
## delay}], delay counted from the request. Up to MAX_SELLERS keepers who have it (they
## also carry `seller`: true), or one who keeps no stall (the system when there is none)
## saying nobody sells it now and where it comes from, asking which thing is meant, or
## telling how a thing no stall sells is got; after "nobody", maybe one keeper with the
## nearest thing (`instead`: true). `seed_value` picks the wording and who speaks; `hero`
## is who asked (named in every answer), `asker` its world index (never answers).
static func answers(req: Dictionary, t: float = -1.0, seed_value := 0, hero := "", asker := -1) -> Array[Dictionary]:
	if t < 0.0:
		t = WorldPresence.clock()
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("trade|%s|%d" % [String(req.get("text", req.get("label", ""))), seed_value])
	if hero == "":
		hero = String(Game.profile.get("name", "")) if Game.has_profile else ""
	var out: Array[Dictionary] = []
	var wait := rng.randf_range(FIRST_WAIT.x, FIRST_WAIT.y)
	var talk := plain_answer(req, hero, rng)
	if talk != "":
		out.append(_someone(talk, t, asker, wait, rng))
		return out
	# Several things ("แหวนกับสร้อย"): each its own answer.
	var wants: Array = (req.get("any", req.get("each", [req])) as Array).map(func(w): return _counted(w, req))
	var each := MAX_SELLERS if wants.size() == 1 else maxi(1, MAX_SELLERS / wants.size())
	var missing: Array[Dictionary] = []
	for want in wants.slice(0, MAX_SELLERS):
		var one := plain_answer(want, hero, rng)
		if one != "":
			out.append(_someone(one, t, asker, wait, rng))
			wait += rng.randf_range(NEXT_WAIT.x, NEXT_WAIT.y)
			continue
		var found := offers(want, t).filter(func(f): return int(f.index) != asker)
		for o in found.slice(0, each):
			out.append({"index": int(o.index), "speaker": String(o.name), "text": offer_line(o, want, hero, rng), "delay": wait, "seller": true})
			wait += rng.randf_range(NEXT_WAIT.x, NEXT_WAIT.y)
		if found.is_empty():
			missing.append(want)
	for want in missing:
		out.append(_someone(none_line(want, hero, rng), t, asker, wait, rng))
		wait += rng.randf_range(NEXT_WAIT.x, NEXT_WAIT.y)
	if missing.size() == 1 and out.size() == 1:
		var other := nearest(missing[0], t, asker)
		if not other.is_empty():
			out.append({"index": int(other.index), "speaker": String(other.name), "text": instead_line(other, missing[0], hero, rng), "delay": wait, "seller": true, "instead": true, "req": request_for(other.lots[0].item)})
	return out


static func _counted(want: Dictionary, req: Dictionary) -> Dictionary:
	if want == req or not req.has("count"):
		return want
	var out := want.duplicate()
	out["count"] = req.count
	return out


## `text` said by an online player who keeps no stall (not `asker`), or by the system.
static func _someone(text: String, t: float, asker: int, wait: float, rng: RandomNumberGenerator) -> Dictionary:
	# From a random place in the roster on: the first who can speak (a state costs a little).
	var n := WorldPlayers.size()
	var from := rng.randi() % maxi(1, n)
	for k in n:
		var i := (from + k * 7) % n if n % 7 != 0 else (from + k) % n
		if i == asker or WorldPlayers.in_town_style(i) or WorldPlayers.session_at(i, t).is_empty():
			continue
		var s := WorldPlayers.state(i, t)
		if bool(s.online) and String(s.doing) != "stall":
			return {"index": i, "speaker": String(s.name), "text": text, "delay": wait}
	return {"index": -1, "speaker": NOTE_NAME, "text": text, "delay": wait}


## The answer to a request no stall can answer, whoever says it: which thing is meant, that
## the game has no such thing, or how a thing nobody may sell is got. "" for the others.
static func plain_answer(req: Dictionary, hero: String, rng: RandomNumberGenerator) -> String:
	var choices: Array = req.get("choices", [])
	var line := ""
	match String(req.get("ask", "")):
		"which":
			var pool: Array = NO_IDEA_LINES if choices.is_empty() else (UNKNOWN_LINES if bool(req.get("unknown", false)) else WHICH_LINES)
			line = String(pool[rng.randi() % pool.size()])
		"none":
			line = String(NO_SUCH_LINES[rng.randi() % NO_SUCH_LINES.size()])
			if not choices.is_empty():
				line += " มีแต่%choices"
			elif String(req.get("family", "")) != "":
				line += " " + _family_slots(String(req.family))
		_:
			line = _never_sold(req)
	return "" if line == "" else _put(_fill(line, req, hero), "%choices", choice_text(choices))


## "เขาม้าทมิฬ หรือเขากวางเรืองแสง".
static func choice_text(choices: Array) -> String:
	if choices.size() < 2:
		return "" if choices.is_empty() else String(choices[0])
	return "%s หรือ%s" % [" ".join(PackedStringArray(choices.slice(0, choices.size() - 1))), String(choices[-1])]


static func _fill(line: String, req: Dictionary, hero: String) -> String:
	return _put(_put(line, "%what", String(req.get("label", "ของ"))), "%hero", hero if hero != "" else "เพื่อน")


## `value` in the place of `key`: glued to the Thai around it like the words of a sentence,
## with a space where a digit or a Latin letter would touch a Thai one.
static func _put(line: String, key: String, value: String) -> String:
	var at := line.find(key)
	while at >= 0 and value != "":
		var left := line.left(at)
		var right := line.substr(at + key.length())
		if left != "" and _thai(left[-1]) and not _thai(value[0]):
			left += " "
		if right != "" and _thai(right[0]) and not _thai(value[-1]):
			right = " " + right
		line = left + value + right
		at = line.find(key, left.length() + value.length())
	return line


static func _thai(ch: String) -> bool:
	var c := ch.unicode_at(0)
	return c >= 0x0E01 and c <= 0x0E5B


## Which pieces a set has ("เทพมังกรมีแค่อาวุธกับปีก").
static func _family_slots(family: String) -> String:
	var slots: PackedStringArray = []
	for slot in ItemData.EQUIP_SLOTS:
		if not ChatItems.pieces({"slot": slot, "family": family}).is_empty():
			slots.append(String(ItemData.SLOT_NAMES[slot]))
	return "%sมีแค่%s" % [String(ChatItems.FAMILY_TAGS.get(family, "ชุดนั้น")), " ".join(slots)]


## How a thing that is on no stall is got ("" when stalls may have it).
static func _never_sold(req: Dictionary) -> String:
	var id := String(req.get("id", ""))
	match String(req.get("kind", "")):
		"mount":
			if id == "":
				return "%hero สัตว์ขี่ซื้อขายกันไม่ได้นะ ต้องสร้างเองที่เมนูสัตว์ขี่ จะหาซื้อวัตถุดิบของตัวไหนบอกชื่อมาได้"
			return "%%hero %%what ซื้อขายกันไม่ได้นะ ต้องสร้างเองที่เมนูสัตว์ขี่ ใช้%s 1 กับเพชรชาออส %d" % [String(ItemData.JEWELS[MountData.mat_of(id)].name), int(MountData.info(id).chaos)]
		"pet":
			return "%hero %what ซื้อขายกันไม่ได้นะ เลือกได้ตัวละหนึ่งตัวที่ผู้ดูแลสัตว์เลี้ยงในหมู่บ้าน"
		"costume":
			var c: Dictionary = RewardShop.COSTUMES.get(id, {})
			if id == "":
				return "%hero คอสตูมซื้อขายกันไม่ได้นะ แลกเองที่ร้านแลกของรางวัล"
			if RewardShop.fragments_of(c) > 0:
				return "%%hero %%what ซื้อขายกันไม่ได้นะ ใช้%s %d ชิ้นแลกที่ร้านแลกของรางวัล" % [String(ItemData.JEWELS[RewardShop.fragment_id(c)].name), RewardShop.fragments_of(c)]
			if id == MazeCrown.COSTUME_ID:
				return "%hero %what ซื้อขายกันไม่ได้นะ เป็นของแชมป์เขาวงกตหนึ่งในใต้หล้าประจำสัปดาห์"
			if int(c.get("lc", 0)) > 0:
				return "%hero %what ซื้อขายกันไม่ได้นะ แลกเองที่ร้านแลกของรางวัล"
			return "%hero %what ซื้อขายกันไม่ได้นะ ต้องได้มาเอง"
		"book":
			return "%hero %what ซื้อที่ปรมาจารย์สกิลในหมู่บ้านนะ ขายเฉพาะของอาชีพตัวเอง หรือลุ้นดรอปจากมอนก็ได้"
		"legend":
			return "%hero %what ซื้อขายกันไม่ได้นะ เป็นของหัวหน้ากิลด์แชมป์ลีกตอนจบฤดูกาล"
		"jewel", "potion":
			var ids: Array = req.get("ids", [])
			if ids.size() == 1 and NEVER_ON_STALLS.has(String(ids[0])):
				return "%hero %what ตามแผงไม่มีขายนะ " + source(req)
		"equip":
			if String(req.get("slot", "")) in ["ring", "amulet"] and int(req.get("plus", 0)) > 0:
				return "%%hero %sตีบวกไม่ได้นะ ไม่มีใครมี%%whatหรอก" % String(ItemData.SLOT_NAMES[String(req.slot)])
			var family := String(req.get("family", ""))
			if family == "dragon" or (family == "chatur" and not String(req.get("slot", "")) in ["", "ring", "amulet"]):
				return "%hero %what ตามแผงไม่มีขายนะ " + source(req)
	return ""


## Nobody sells what `req` asks for now, and where it comes from.
static func none_line(req: Dictionary, hero: String, rng: RandomNumberGenerator) -> String:
	var line := _fill(String(NONE_LINES[rng.randi() % NONE_LINES.size()]), req, hero).replace("%restock", str(int(StallStock.RESTOCK / 3600.0)))
	var tip := source(req)
	return line if tip == "" else line + " " + tip


## The nearest thing to `req` some stall has now, one lot: {index, name, lots, count,
## price}, {} when nothing is near enough to speak of. Gear: the same slot (a weapon of the
## same kind), wearable by whoever could wear the one asked for and not far below it;
## potions: the same kind, the next size. Never for jewels and materials: each is its own.
static func nearest(req: Dictionary, t: float, asker := -1) -> Dictionary:
	var kind := String(req.get("kind", ""))
	var sizes: Array = []
	if kind == "potion" and (req.ids as Array).size() == 1:
		sizes = ChatItems.HP_ALL if ChatItems.HP_ALL.has(req.ids[0]) else (ChatItems.MP_ALL if ChatItems.MP_ALL.has(req.ids[0]) else [])
	if sizes.is_empty() and (kind != "equip" or String(req.get("slot", "")) == ""):
		return {}
	var grade := _grade_of(req)
	var pool := ChatItems.pieces(req) if kind == "equip" else []
	var best := {}
	var best_far := INF
	for stall in stalls(t):
		if int(stall.index) == asker:
			continue
		for lot in stall.lots:
			var item: Dictionary = lot.item
			if String(item.get("kind", "")) != kind:
				continue
			var far := 0.0
			if kind == "potion":
				if not sizes.has(String(item.id)):
					continue
				far = absf(float(sizes.find(String(item.id)) - sizes.find(String(req.ids[0]))))
				if far > 1.0:
					continue
			else:
				if String(item.slot) != String(req.slot):
					continue
				if String(item.slot) == "weapon" and not pool.any(func(e): return String(e.base) == String(item.get("base", ""))):
					continue
				var cls := String(item.get("class", ""))
				if cls != "" and not pool.any(func(e): return String(e.cls) == cls or String(e.cls) == ""):
					continue
				var level := int(item.get("level", 1))
				if grade > 0 and (level > grade or level < int(float(grade) * 0.6)):
					continue
				far = absf(float(grade - level)) if grade > 0 else 0.0
				far += 2.0 * absf(float(int(req.get("plus", 0)) - int(item.get("plus", 0)))) if int(req.get("plus", 0)) > 0 else 0.0
				far += 5.0 * absf(float(int(req.rarity) - int(item.get("rarity", 0)))) if req.has("rarity") else 0.0
				far += 0.0 if String(req.get("class", "")) == "" or cls == String(req["class"]) else 8.0
			if far < best_far:
				best_far = far
				best = {"index": int(stall.index), "name": String(stall.name), "lots": [lot], "count": int(item.get("count", 1)), "price": int(lot.price)}
	return best


## The item level request `req` speaks of: its own, its set's, its name's (0: any).
static func _grade_of(req: Dictionary) -> int:
	if int(req.get("level", 0)) > 0:
		return int(req.level)
	if int(req.get("stars", 0)) > 0:
		return Game.MAX_LEVEL + int(req.stars)
	var names: Array = req.get("names", [])
	var family := String(req.get("family", ""))
	if names.size() == 1:
		var e := ChatItems.entry_named(String(names[0]))
		family = String(e.get("family", family))
		if family == "tier":
			return (int(e.tier) + 1) * 10
	if ChatItems.FAMILY_STARS.has(family) and family != "tier":
		return Game.MAX_LEVEL + int(ChatItems.FAMILY_STARS[family])
	return 0


## The request for exactly the thing `item` is.
static func request_for(item: Dictionary) -> Dictionary:
	var kind := String(item.get("kind", ""))
	if kind != "equip":
		return {"kind": kind, "ids": [String(item.get("id", ""))], "label": ItemData.name_of(item), "level": 0}
	return {"kind": kind, "slot": String(item.slot), "bases": [], "names": [ChatItems.plain_name(item)], "level": int(item.get("level", 0)), "plus": int(item.get("plus", 0)), "label": ItemData.name_of(item)}


static func instead_line(o: Dictionary, req: Dictionary, hero: String, rng: RandomNumberGenerator) -> String:
	var line := String(INSTEAD_LINES[rng.randi() % INSTEAD_LINES.size()])
	var said := lot_text(o.lots[0], (o.lots as Array).size())
	return _put(_put(_put(_fill(line, req, hero), "%other", String(said.what)), "%price", String(said.price)), "%where", where_text(int(o.index)))


## A lot in words: {what: "เพชรม่วง 20 เม็ด" / "+9 ดาบ… (หายาก Lv.80)", price: "9,200 ทอง"}.
static func lot_text(lot: Dictionary, _lots := 1) -> Dictionary:
	var item: Dictionary = lot.item
	var what := ItemData.name_of(item)
	if String(item.get("kind", "")) == "equip":
		what = "%s (%s %s)" % [what, ItemData.RARITY_NAMES[clampi(int(item.get("rarity", 2)), 0, 4)], ItemData.level_text(int(item.get("level", 1)))]
	else:
		what = "%s %d %s" % [what, int(item.get("count", 1)), _unit(item)]
	return {"what": what, "price": StallStock._thousands(int(lot.price)) + " ทอง"}


## The lot of offer `o` that suits `req` best: the cheapest that holds as many as asked for.
static func best_lot(o: Dictionary, req: Dictionary) -> Dictionary:
	var need := int(req.get("count", 0))
	var most: Dictionary = o.lots[0]
	for lot in o.lots:
		if need > 1 and int(lot.item.get("count", 1)) >= need:
			return lot
		if int(lot.item.get("count", 1)) > int(most.item.get("count", 1)):
			most = lot
	return most if need > 1 else o.lots[0]


## A keeper's line about offer `o` (offers) for `req`.
static func offer_line(o: Dictionary, req: Dictionary, hero: String, rng: RandomNumberGenerator) -> String:
	var lots: Array = o.lots
	var lot := best_lot(o, req)
	var said := lot_text(lot)
	var what := String(said.what)
	var price := String(said.price)
	if lots.size() > 1:
		if String(lot.item.get("kind", "")) == "equip":
			what += " (มีอีก %d ชิ้น)" % (lots.size() - 1)
		elif lots.all(func(e): return String(e.item.id) == String(lot.item.id)):
			what += " (มีอีก %d กอง)" % (lots.size() - 1)
	var line := String(SELL_LINES[rng.randi() % SELL_LINES.size()])
	return _put(_put(_put(_put(line, "%what", what), "%price", price), "%where", where_text(int(o.index))), "%hero", hero if hero != "" else "เพื่อน")


static func _unit(item: Dictionary) -> String:
	match String(item.get("kind", "")):
		"potion":
			return "ขวด"
	return "เม็ด" if String(item.get("id", "")) in ["purple", "pink", "chaos"] else "ชิ้น"


## Where stall keeper i sits in the village, in words ("ถนนตลาดโคมรุ้งฝั่งเหนือ"):
## the stall its body stands at here, otherwise its own favourite stall.
static func where_text(i: int) -> String:
	return place_words(stall_spot(i))


## The stall of keeper i: its body's here (WorldPresence gave it one), otherwise the stall
## it asks for first (WorldPresence._give_stall).
static func stall_spot(i: int) -> Vector3:
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		for node in tree.get_nodes_in_group("world_players"):
			var p := node as FieldPlayer
			if p != null and is_instance_valid(p) and p.world_index == i and p.stall_at.is_finite():
				return p.stall_at
	var n := TownPlan.STALLS.size()
	return TownPlan.STALLS[hash("stall|%s" % WorldPlayers.entry(i).name) % n]


## A spot of the town in words, by the name its quarter goes by: the market street and its
## side (where every stall is), the plaza and its side, another quarter's name, or the
## quarter it is near.
static func place_words(spot: Vector3) -> String:
	var here := TownPlan.district_at(spot)
	if here.is_empty():
		return "แถว" + String(TownGuide.district_near(spot).name)
	match String(here.id):
		"market":
			return "%sฝั่ง%s" % [here.name, "เหนือ" if spot.z < 0.0 else "ใต้"]
		"plaza":
			return "%sฝั่ง%s" % [here.name, TownGuide.compass(spot).trim_prefix("ทิศ")]
	return String(here.name)


# --- Where things come from ---------------------------------------------------------------

## Where what `req` asks for comes from, for the "nobody sells it" answer (the short words;
## ChatFacts tells the rates).
static func hint(req: Dictionary) -> String:
	return source(req)


static func source(req: Dictionary) -> String:
	var ids: Array = req.get("ids", [])
	match String(req.get("kind", "")):
		"potion":
			return _potion_source(ids)
		"jewel":
			if ids.size() == 1:
				return _jewel_source(String(ids[0]))
			if ids.size() > 1 and not ids.any(func(id): return ItemData.JEWEL_DROP.has(id)):
				return "ดรอปจากมอนตอนล่า บอกชื่อมาอันเดียวจะบอกที่ให้"
			return _jewels_source()
		"equip":
			return _gear_source(req)
	return ""


static func _potion_source(ids: Array) -> String:
	if ids.size() == 1:
		var id := String(ids[0])
		match id:
			"hp_god":
				return "%sร้านค้าขายตอน Lv.%d หรือแลกที่ร้านแต้มกิลด์ก็ได้" % [ItemData.POTIONS.hp_god.name, Game.MAX_LEVEL]
			"town_scroll":
				return "ซื้อที่ร้านค้าในหมู่บ้าน ใบละ %d ทอง" % int(ItemData.POTIONS.town_scroll.price)
			"halloween":
				return "ดรอปเฉพาะช่วงอีเวนต์ฮาโลวีน ร้านไม่ขาย"
			Candy.ID:
				return "มอนทุกตัวทุกแมพมีโอกาสดรอป ร้านค้าไม่ขาย"
		if int(SHOP_LEVEL.get(id, 1)) > 1:
			return "ร้านค้าในหมู่บ้านก็มีขายนะ ตั้งแต่ Lv.%d" % int(SHOP_LEVEL[id])
	return "ร้านค้าในหมู่บ้านก็มีขายนะ"


static func _jewel_source(id: String) -> String:
	match id:
		"set_core":
			return "แก่นเทพดรอปที่%s กับ%s (★%d ขึ้นไป)" % [DrownedAbyssData.TITLE, DivineRegionData.TITLE, DrownedAbyssData.ENTRY_STAR]
		"lotus_scale":
			return "เกล็ดบัวดาราดรอปที่%s กับ%s (★%d ขึ้นไป) ใช้หลอมแหวนกับสร้อยชุดเซต ชิ้นละ %d เกล็ด" % [DrownedAbyssData.TITLE, DivineRegionData.TITLE, EndgameFields.ENTRY_STAR, SetGearData.SCALES]
		"feather":
			return "ขนนกดรอปในสนามดาว %d ขึ้นไป" % ItemData.FEATHER_STARS
		"heaven_core":
			return "แก่นเทวาลัยดรอปที่%s บอสดรอปบ่อยกว่า" % Star500Gear.FIELD
		"chatur_core":
			return "ดรอปที่%s หรือได้จากบอสโลก%sตอน ★%d ขึ้นไป" % [ChaturGear.ZONE_TITLE, FoxShrineData.BOSS_NAME, ChaturGear.STARS]
		"dragon_scale":
			return "ได้จากบอสดันเจี้ยน %s เข้าได้ตั้งแต่ ★%d" % [DungeonData.TITLE, DungeonData.MIN_STARS]
		"dragon_chest", "dragon_fragment", "sky_dragon_egg":
			return "ดรอปที่%s (★%d)" % [SkyIsleData.TITLE, SkyIsleData.ENTRY_STAR]
		"dark_steed_horn":
			return "ดรอปที่%s (★%d)" % [UnderworldData.TITLE, UnderworldData.ENTRY_STAR]
		"santa_box":
			return "ได้จากการแลกของสะสมประจำสัปดาห์"
		FoxLoot.ORB:
			return ChatFacts.jewel_source(FoxLoot.ORB, WorldPresence.clock())
		"wolf_fang", "stag_antler", "griffin_plume", "drake_scale":
			return "%sดรอปจากมอนตอนล่า โอกาสน้อยหน่อย" % String(ItemData.JEWELS[id].name)
	if ItemData.JEWEL_DROP.has(id):
		return _jewels_source()
	if id.begins_with("wk"):
		return "เป็นของสะสมประจำสัปดาห์ ดรอปจากมอนทุกสนามเฉพาะสัปดาห์ที่เป็นธีมของมัน"
	if Christmas.is_own_id(id):
		return "ได้ในช่วง%sเท่านั้น" % Christmas.TITLE
	return ""


static func _jewels_source() -> String:
	var twice := ChatMaps.places("jewel", WorldPresence.clock())
	return "เพชรดรอปจากมอนทุกสนาม ที่%s กับ%s ดรอปเยอะกว่าสนามทั่วไป" % [DrownedAbyssData.TITLE, DivineRegionData.TITLE] + (" โดยเฉพาะ%s x2" % twice if twice != "" else "")


## Where a piece of gear comes from, by its set.
static func _gear_source(req: Dictionary) -> String:
	var slot := String(req.get("slot", ""))
	var family := String(req.get("family", ""))
	var names: Array = req.get("names", [])
	var cls := String(req.get("class", ""))
	if names.size() == 1:
		var e := ChatItems.entry_named(String(names[0]))
		family = String(e.get("family", family))
		slot = String(e.get("slot", slot))
		cls = String(e.get("cls", cls))
	match family:
		"chatur":
			if ChaturGear.DROP_SLOTS.has(slot):
				return "ดรอปที่%s หรือลุ้นจากบอสโลก%s หลอมไม่ได้" % [ChaturGear.ZONE_TITLE, FoxShrineData.BOSS_NAME]
			if slot == "":
				return "แหวนกับสร้อยดรอปที่%s ชิ้นอื่นหลอมจากชุดเทวาลัย +%d ที่ช่างตีเหล็ก" % [ChaturGear.ZONE_TITLE, ChaturGear.FORGE_PLUS]
			return "ต้องหลอมเองที่ช่างตีเหล็กจาก%sเทวาลัย +%d ใช้%s %d โอกาส %s" % [String(ItemData.SLOT_NAMES[slot]), ChaturGear.FORGE_PLUS, ChaturGear.CORE_NAME, int(ChaturGear.FORGE_CORES[slot]), ChaturGear._pct(ChaturGear.FORGE_CHANCE)]
		"heaven":
			if slot == "wings":
				return "ดรอปที่%s หรือผสมที่ช่างตีเหล็กด้วยแก่นเทวาลัย %d" % [Star500Gear.FIELD, int(Star500Gear.CRAFT_CORES.wings)]
			return "ดรอปที่%s หรืออัปเกรดจากชุดมังกรฟ้า ★%d ที่ช่างตีเหล็ก" % [Star500Gear.FIELD, Star350Gear.STARS]
		"sky":
			return "ดรอปที่%s หรืออัปเกรดจากชุดเซต ★%d ที่ช่างตีเหล็ก" % [Star350Gear.FIELD, SetGearData.STARS]
		"dragon":
			return "ดรอปที่%s (★%d) เท่านั้น" % [DragonGearData.FIELD, SkyIsleData.ENTRY_STAR]
		"setgear":
			return "ต้องผสมเองที่ช่างตีเหล็ก ใช้แก่นเทพหลอมเซตกับเพชร"
		"divine":
			return "ดรอปที่%s กับ%s หรืออัปเกรดจากชุดสุริยคราส ★%d ที่ช่างตีเหล็ก" % [DivineRegionData.TITLE, DrownedAbyssData.TITLE, DivineGearData.STARS]
		"star50", "star100", "star150", "star200":
			return "ดรอปที่%s" % String(StarProgression.TITLES[StarGearData.index(int(ChatItems.FAMILY_STARS[family]))])
		"starwing":
			return "หลอมจากปีก Lv.%d ที่ช่างตีเหล็ก ใช้เพชรชาออส 1 กับขนนก 1" % ItemData.WING_DROP_LEVEL
	if slot == "wings":
		var fields := ChatMaps.places("wing", WorldPresence.clock())
		return "ปีกดรอปจากบอส Lv.%d นะ" % ItemData.WING_DROP_LEVEL + (" หรือลุ้นจากมอนที่%s ก็ได้" % fields if fields != "" else "")
	if int(req.get("stars", 0)) > 0:
		return ""
	var best := ChatMaps.places(slot, WorldPresence.clock()) if slot != "" else ""
	return "%sดรอปจากมอนทุกสนาม ที่%s ดรอปเยอะกว่าที่อื่น" % [String(ItemData.SLOT_NAMES[slot]), best] if best != "" else "อุปกรณ์ดรอปจากมอนกับบอสในสนาม ลองล่าดูนะ"


# --- The talk after an answer ------------------------------------------------------------

const ASK_PRICE := ["เท่าไหร่", "เท่าไร", "กี่ทอง", "กี่เหรียญ", "ราคา", "กี่ตัง"]
const ASK_WHERE := ["อยู่ไหน", "ตรงไหน", "ที่ไหน", "ร้านไหน", "แผงไหน", "แถวไหน", "ไปยังไง", "ฝั่งไหน"]
const ASK_CHEAPER := ["ถูกกว่า", "ลดได้", "ลดหน่อย", "ลดให้", "ลดไหม", "ลดมั้ย", "ลดราคา", "ต่อได้", "ต่อราคา", "แพงไป", "แพงจัง", "แพงอ่ะ", "แพงอะ"]
const ASK_MORE := ["มีอีก", "อีกไหม", "อีกมั้ย", "เหลือ", "มีกี่", "กี่เม็ด", "กี่ขวด", "กี่ชิ้น", "กี่อัน", "หมดยัง", "มีเยอะ", "ยังมี", "ยังอยู่"]
const TAKING := ["เอา", "รับ", "จอง", "ตกลง", "ซื้อ", "ขอซื้อ", "โอเคเอา", "งั้นเอา", "ขอ"]
const ORDINALS := [["อันแรก", "อันที่ 1", "อันที่1", "ตัวแรก", "แรก", "1"], ["อันที่สอง", "อันสอง", "อันที่ 2", "อันที่2", "ตัวที่สอง", "2"], ["อันที่สาม", "อันสาม", "อันที่ 3", "อันที่3", "3"]]
const PICK_LAST := ["อันหลัง", "อันสุดท้าย", "อันท้าย"]
## Words a follow-up is made of beside the ones above (what is left over is another talk).
const FOLLOW_WORDS := ["โอเค", "งั้น", "แล้ว", "ครับ", "ค่ะ", "คะ", "คับ", "จ้า", "นะ", "อ่ะ", "อะ", "ล่ะ", "หน่อย", "ไหม", "มั้ย", "บ้าง", "ด้วย", "เลย", "ขาย", "อยู่", "ร้าน", "แผง", "นี้", "นั้น", "นี่", "ที่", "ของ", "มี", "เดี๋ยว", "ไป", "มา", "เม็ด", "ขวด", "ชิ้น", "อัน", "ลูก", "กอง", "ทั้งหมด", "หมด", "สัก", "ทอง", "ละ", "ต่อ", "กว่า", "ได้", "เธอ", "คุณ", "พี่", "น้อง", "ตัว", "ให้", "ไง", "ป่าว", "ปะ", "อีก", "กี่", "ถูก", "แพง", "ลด", "จัง", "จะ", "ตอนนี้", "ยัง", "ผม", "เรา", "ไหน"]


## What the hero's next line `text` is about the open request `last` ({} when it is about
## something else): {do: "price" / "where" / "cheaper" / "more" / "take" (count), or "new"
## (req: the thing it picked, or another thing it asks for)}.
static func follow(text: String, last: Dictionary) -> Dictionary:
	if last.is_empty():
		return {}
	var line := ChatItems.prep(text)
	# The answer to "which one?".
	var choices: Array = last.get("choices", [])
	if last.has("ask") and not choices.is_empty():
		var bare := line
		for w in ["เอา", "ครับ", "ค่ะ", "คะ", "จ้า", "นะ", "หมายถึง", "ที่", "ของ"]:
			bare = bare.replace(w, "").strip_edges()
		if PICK_LAST.any(func(w): return line.contains(String(w))):
			return {"do": "new", "req": _picked(String(choices[-1]), last)}
		for k in mini(ORDINALS.size(), choices.size()):
			if (ORDINALS[k] as Array).any(func(w): return bare == String(w).replace("ที่", "") or (String(w).length() > 3 and line.contains(String(w)))):
				return {"do": "new", "req": _picked(String(choices[k]), last)}
		var typed := ChatItems.skeleton(bare.replace(" ", ""))
		if typed.length() >= 2:
			var hits := choices.filter(func(c):
				var name := ChatItems.skeleton(String(c).to_lower().replace(" ", ""))
				return name.contains(typed) or typed.contains(name))
			if hits.size() == 1:
				return {"do": "new", "req": _picked(String(hits[0]), last)}
	# Another thing named: asked for now ("แล้วเพชรชมพูล่ะ").
	var opened := line
	for w in ["แล้ว", "งั้น", "เอา", "โอเค"]:
		opened = opened.trim_prefix(w).strip_edges()
	var fresh := ChatItems.parse(opened, true)
	if ChatItems.parse(opened).is_empty():
		fresh = _same_set(fresh, last)
	if not fresh.is_empty():
		if fresh.has("ask") and bool(fresh.get("unknown", false)):
			return {}
		if String(fresh.get("label", "")) != String(last.get("label", "")) or fresh.has("ask"):
			fresh["text"] = text
			return {"do": "new", "req": fresh}
	var out := {}
	var word := ""
	for rule in [["cheaper", ASK_CHEAPER], ["price", ASK_PRICE], ["where", ASK_WHERE], ["more", ASK_MORE]]:
		for w in rule[1]:
			if line.contains(String(w)):
				out = {"do": String(rule[0])}
				word = String(w)
				break
		if not out.is_empty():
			break
	if out.is_empty():
		for w in TAKING:
			if opened.begins_with(String(w)) or line.begins_with(String(w)):
				out = {"do": "take"}
				word = String(w)
				break
	if out.is_empty():
		return {}
	# A line with much else in it is another talk ("เอาไงดีวันนี้ไปตีบอสกัน").
	var numbers := {}
	var rest := ChatItems._numbers(line, numbers).replace(word, " ")
	if not fresh.is_empty():
		rest = rest.replace(String(fresh.label).to_lower(), " ")
	for names in [ASK_PRICE, ASK_WHERE, ASK_MORE, ASK_CHEAPER, FOLLOW_WORDS]:
		for w in names:
			rest = rest.replace(String(w), " ")
	if last.has("sellers"):
		for i in last.sellers:
			rest = rest.replace(String(WorldPlayers.entry(int(i)).name).to_lower(), " ")
	if ChatItems.skeleton(rest.replace(" ", "")).length() > 3:
		return {}
	out["count"] = int(numbers.get("count", numbers.get("bare", 0)))
	if out.do == "take" and int(out.count) == 0 and line.length() > 24:
		return {}
	return out


## "แล้วสร้อยล่ะ" after a ring of a set: the amulet of that set, for the same class.
static func _same_set(fresh: Dictionary, last: Dictionary) -> Dictionary:
	if String(fresh.get("kind", "")) != "equip" or String(last.get("kind", "")) != "equip" or fresh.has("ask") or last.has("ask"):
		return fresh
	if ["names", "family", "class", "set"].any(func(k): return fresh.has(k)) or int(fresh.get("stars", 0)) > 0 or int(fresh.get("level", 0)) > 0 or String(fresh.slot) == String(last.get("slot", "")):
		return fresh
	var out := fresh.duplicate(true)
	var names: Array = last.get("names", [])
	var e := ChatItems.entry_named(String(names[0])) if names.size() == 1 else {}
	var family := String(e.get("family", last.get("family", "")))
	var cls := String(e.get("cls", last.get("class", "")))
	if family != "" and family != "tier":
		out["family"] = family
	if cls != "":
		out["class"] = cls
	if int(last.get("stars", 0)) > 0:
		out["stars"] = int(last.stars)
	var pool := ChatItems.pieces(out)
	if pool.is_empty():
		return fresh
	if pool.size() == 1:
		out["names"] = [String(pool[0].name)]
	out["label"] = ChatItems.label_of(out)
	return out


static func _picked(name: String, last: Dictionary) -> Dictionary:
	var req := ChatItems.parse("หาซื้อ" + name)
	for key in ["count", "budget"]:
		if last.has(key):
			req[key] = last[key]
	return req


## Player i's answer to follow-up `f` (follow) about request `req` at time t: the same thing
## at the same stall, as they are now. `keeper`: whose stall is talked of (-1: i's own; i
## may have named another's, answer_of).
static func follow_line(i: int, f: Dictionary, req: Dictionary, t: float, hero: String, keeper := -1) -> String:
	hero = hero if hero != "" else "เพื่อน"
	keeper = i if keeper < 0 else keeper
	var shop := "ร้านเรา" if keeper == i else "ร้าน %s " % String(WorldPlayers.entry(keeper).name)
	var want := req.duplicate()
	if int(f.get("count", 0)) > 0:
		want["count"] = int(f.count)
	var all := offers(want, t)
	var own := all.filter(func(o): return int(o.index) == keeper)
	var rest := all.filter(func(o): return int(o.index) != keeper)
	var line := ""
	var values := {"%shop": shop, "%what": String(req.get("label", "ของ"))}
	if own.is_empty():
		line = "%hero %whatที่%shopหมดแล้วนะ ตอนนี้แผงอื่นก็ไม่มี"
		if not rest.is_empty():
			line = "%hero %whatที่%shopหมดแล้วนะ ร้าน %name ยังมี อยู่%where"
			values.merge({"%name": String(rest[0].name), "%where": where_text(int(rest[0].index))})
	else:
		var lots: Array = own[0].lots
		var lot := best_lot(own[0], want)
		var said := lot_text(lot)
		var equip := String(lot.item.get("kind", "")) == "equip"
		values.merge({"%what": String(said.what), "%price": String(said.price), "%where": where_text(keeper)}, true)
		match String(f.get("do", "")):
			"price":
				line = "%hero %what ราคา %priceนะ"
			"where":
				line = "%hero %shopอยู่%where มี%whatอยู่"
			"more":
				line = "%hero %shopเหลือ%what แค่%unitเดียว"
				if lots.size() > 1:
					var next := lot_text(lots[1] if lot == lots[0] else lots[0])
					line = "%hero มีอีก %what ราคา %price"
					values.merge({"%what": String(next.what), "%price": String(next.price)}, true)
				elif not rest.is_empty():
					line += " แต่ร้าน %name ก็มีนะ"
					values["%name"] = String(rest[0].name)
				values["%unit"] = "ชิ้น" if equip else "กอง"
			"cheaper":
				line = "%hero %what %price ตอนนี้ไม่มีแผงไหนถูกกว่านี้แล้ว"
				if int(lot.item.get("count", 1)) > 1:
					# Stacks are compared by the piece.
					var each := _each(lot)
					line = "%%hero %%what ตก%sละ%s %s ทอง ตอนนี้ไม่มีแผงไหนถูกกว่านี้แล้ว" % [_unit(lot.item), "" if is_equal_approx(each, roundf(each)) else "ราว", StallStock._thousands(int(roundf(each)))]
				for o in all:
					var deal := _cheapest_lot(o)
					if _each(deal) < _each(lot) - 0.5:
						lot = deal
						keeper = int(o.index)
				if lot != best_lot(own[0], want):
					var better := lot_text(lot)
					line = "%hero ร้าน %name ถูกกว่านะ %what ราคา %price อยู่%where"
					values.merge({"%name": String(WorldPlayers.entry(keeper).name), "%what": String(better.what), "%price": String(better.price), "%where": where_text(keeper)}, true)
				elif int(all[0].index) != keeper and bool(all[0].enough) and int(all[0].asks) < int(lot.price):
					# As dear by the piece, but a smaller lot to pay for.
					var small := lot_text(best_lot(all[0], want))
					line += " แต่ร้าน %name มีกองเล็กกว่า %small ราคา %less"
					values.merge({"%name": String(all[0].name), "%small": String(small.what), "%less": String(small.price)}, true)
				elif keeper == i and StallStock.can_haggle(i, int(lot.k), t):
					line += " ลองกดต่อราคาที่แผงดูได้"
			"take":
				line = "%hero ได้เลย %what ราคา %price มาซื้อที่%whereได้เลย"
				if not equip and int(f.get("count", 0)) > 0 and int(lot.item.get("count", 1)) != int(f.count):
					line = "%hero ขายยกกองนะ %what ราคา %price มาซื้อที่%whereได้เลย"
	for key in values:
		line = _put(line, String(key), String(values[key]))
	return _put(line, "%hero", hero).replace("  ", " ")


static func _cheapest_lot(o: Dictionary) -> Dictionary:
	var best: Dictionary = o.lots[0]
	for lot in o.lots:
		if _each(lot) < _each(best):
			best = lot
	return best


## What one piece of a lot costs.
static func _each(lot: Dictionary) -> float:
	return float(lot.price) / maxf(1.0, float(lot.item.get("count", 1)))


## Player i's own answer to `req`, asked by the hero directly, in the party or the guild:
## its stall's lot when it keeps one with that thing, otherwise who has it, or that nobody
## does and where it comes from.
static func answer_of(i: int, req: Dictionary, t: float, hero: String, rng: RandomNumberGenerator) -> String:
	var talk := plain_answer(req, hero, rng)
	if talk != "":
		return talk
	var found := offers(req, t)
	for o in found:
		if int(o.index) == i:
			return offer_line(o, req, hero, rng)
	if found.is_empty():
		return none_line(req, hero, rng)
	var said := lot_text(best_lot(found[0], req))
	var line := _put("%hero เราไม่ได้ขายนะ แต่ร้าน %name มี%what ราคา %price อยู่%where", "%what", String(said.what))
	line = _put(_put(line, "%price", String(said.price)), "%where", where_text(int(found[0].index)))
	return _put(_put(line, "%name", String(found[0].name)), "%hero", hero if hero != "" else "เพื่อน")


## Whose stall answer_of names for `req`: i's own when it has the thing, the first other's
## that has, -1 for none.
static func keeper_for(i: int, req: Dictionary, t: float) -> int:
	if req.has("ask") or String(req.get("kind", "")) == "any":
		return -1
	var found := offers(req, t)
	if found.is_empty() or found.any(func(o): return int(o.index) == i):
		return -1 if found.is_empty() else i
	return int(found[0].index)


# --- What a world player looks for -------------------------------------------------------

## What world player s (WorldPlayers.state) wants to buy now: something for its own class,
## level and stars that beats what it wears, or the potions, jewels and materials of its
## level; seven times in ten something a stall has. {name, count, price (its fair price,
## of the lot or the piece), req} or {}.
static func wish(s: Dictionary, t: float, rng: RandomNumberGenerator) -> Dictionary:
	var i := int(s.get("index", -1))
	if i < 0:
		return {}
	var gear := WorldGear.gear(i, t)
	var wants: Array = []
	# Gear is what players talk of most: half of those who miss a piece ask for that.
	var piece := _missing(s, gear)
	if not piece.is_empty() and rng.randf() < 0.5:
		wants = [piece]
	elif rng.randf() < 0.7:
		# Of what the stalls have: gear first of all, then materials, then potions; each thing
		# once however many sell it.
		var by_kind := {"equip": {}, "jewel": {}, "potion": {}}
		for stall in stalls(t):
			if int(stall.index) == i:
				continue
			for lot in stall.lots:
				if suits(s, gear, lot.item):
					by_kind[String(lot.item.kind)][ItemData.name_of(lot.item)] = lot.item
		var roll := rng.randf()
		var order := ["equip", "jewel", "potion"] if roll < 0.5 else (["jewel", "equip", "potion"] if roll < 0.8 else ["potion", "jewel", "equip"])
		for kind in order:
			if wants.is_empty():
				wants = by_kind[kind].values()
	if wants.is_empty():
		wants = _lacks(s, gear)
	while not wants.is_empty():
		var item: Dictionary = wants.pop_at(rng.randi() % wants.size())
		var name := ChatItems.plain_name(item) if String(item.get("kind", "")) == "equip" else ItemData.name_of(item)
		var count := 1
		if String(item.kind) in ["jewel", "potion"]:
			count = _handful(String(item.kind), String(item.id), rng)
		var req := ChatItems.parse("หาซื้อ" + name)
		var asked := item.duplicate(true)
		asked["count"] = count
		if req.is_empty() or req.has("ask") or not matches(req, item):
			continue
		var fair := StallStock.gear_price(item) if String(item.kind) == "equip" else (int(round(float(ItemData.POTIONS[item.id].price) * float(count))) if String(item.kind) == "potion" else StallStock.goods_price(asked))
		return {"name": name, "count": count, "unit": _unit(item) if String(item.kind) != "equip" else "ชิ้น", "price": fair, "req": req}
	return {}


static func _handful(kind: String, id: String, rng: RandomNumberGenerator) -> int:
	if kind == "potion":
		return [10, 20, 30][rng.randi() % 3]
	return [5, 10, 20][rng.randi() % 3] if id in ["purple", "pink", "chaos"] else 1


## Whether `item` is something player s (wearing `gear`, WorldGear.gear) would buy.
static func suits(s: Dictionary, gear: Dictionary, item: Dictionary) -> bool:
	var level := int(s.get("level", 1))
	var stars := int(s.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	match String(item.get("kind", "")):
		"potion":
			return StallStock._potions_for(level).has(String(item.id))
		"jewel":
			var id := String(item.id)
			if id in ["purple", "pink", "chaos"]:
				return StallStock.jewels_for(level, stars).has(id)
			if id == "feather":
				return int((gear.get("wings", {}) as Dictionary).get("tier", 0)) == 1 and stars >= StarWingData.REQUIRED_STARS
			if id == "set_core" or id == "lotus_scale":
				return stars >= SetGearData.STARS and stars < Star350Gear.STARS
			if id == "heaven_core":
				return stars >= Star500Gear.STARS and int((gear.get("wings", {}) as Dictionary).get("tier", 0)) < WorldGear.WTIER_HEAVEN
			if id == "chatur_core":
				return stars >= ChaturGear.STARS and int(gear.get("chatur_pieces", 0)) < ItemData.EQUIP_SLOTS.size()
			var mount: Dictionary = gear.get("mount", {})
			return mount.is_empty() and id in ["wolf_fang", "stag_antler", "griffin_plume", "drake_scale"] and level >= 35
		"equip":
			var cls := String(item.get("class", ""))
			if cls != "" and cls != String(s.get("class", "")):
				return false
			if String(item.slot) == "weapon" and cls == "":
				return false
			if int(item.get("level", 1)) > level + stars:
				return false
			var worn: Dictionary = gear.get(String(item.slot), {})
			if String(item.slot) == "wings":
				return int(worn.get("tier", 0)) < (2 if ChatItems.family_of(item) == "starwing" else 1)
			if int(item.get("level", 1)) == int(worn.get("grade", 0)):
				# As high: the step above it (จตุรเทพ over เทวาลัย), or the same forged further.
				if ChatItems.family_of(item) == "chatur" and String(worn.get("kind", "")) != "chatur":
					return true
				return int(item.get("plus", 0)) > int(worn.get("plus", 0)) and int(item.get("rarity", 0)) >= int(worn.get("rarity", 0)) and String(worn.get("kind", "")) != "chatur"
			return int(item.get("level", 1)) > int(worn.get("grade", 0))
	return false


## The potions, jewels and materials player s could use at its level.
static func _lacks(s: Dictionary, gear: Dictionary) -> Array:
	var level := int(s.get("level", 1))
	var out: Array = []
	for id in StallStock._potions_for(level):
		out.append(ItemData.potion(id))
	for id in ["purple", "pink", "chaos", "wolf_fang", "stag_antler", "griffin_plume", "drake_scale", "feather", "set_core", "heaven_core", "chatur_core"]:
		if suits(s, gear, ItemData.jewel(id)):
			out.append(ItemData.jewel(id))
	return out


## The piece of the best set player s may wear in the slot it is worst in ({} when it wears
## as good already).
static func _missing(s: Dictionary, gear: Dictionary) -> Dictionary:
	var level := int(s.get("level", 1))
	var stars := int(s.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	var cls := StringName(s.get("class", ClassData.DEFAULT))
	var worst := ""
	for slot in ItemData.SLOTS:
		if worst == "" or int((gear.get(slot, {}) as Dictionary).get("grade", 0)) < int((gear.get(worst, {}) as Dictionary).get("grade", 0)):
			worst = slot
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("wish|%s|%d" % [s.get("name", ""), level + stars])
	var piece := {}
	if stars >= Star500Gear.STARS:
		piece = Star500Gear.item(String(cls), worst)
	elif stars >= Star350Gear.STARS:
		piece = Star350Gear.item(String(cls), worst)
	elif stars >= SetGearData.STARS:
		piece = SetGearData.item(String(cls), worst)
	elif stars >= int(StarProgression.TIERS[0]):
		piece = StarProgression.item(cls, int(StarProgression.TIERS.filter(func(x): return stars >= int(x))[-1]), worst, rng)
	elif level >= 10:
		piece = ItemData.generate(level, cls, rng, 2, worst)
	return piece if not piece.is_empty() and suits(s, gear, piece) else {}


## The ways of asking for wish `w`, and the most its buyer says it pays (0: not said).
static func wish_lines(w: Dictionary, rng: RandomNumberGenerator) -> Dictionary:
	var what := String(w.name) + (" %d %s" % [int(w.count), String(w.unit)] if int(w.count) > 1 else "")
	var budget := 0
	var lines: Array = ["หาซื้อ%what ใครมีบ้าง", "ใครขาย%whatบ้าง", "มีใครขาย%whatไหม", "อยากได้%what ใครมีบ้าง", "WTB %what", "รับซื้อ%whatจ้า", "ใครมี%whatขายบ้าง", "มีแผงไหนขาย%whatบ้าง"]
	if rng.randf() < 0.35:
		var pay := float(w.price) * rng.randf_range(0.85, 1.25)
		var step := pow(10.0, maxf(0.0, floor(log(maxf(pay, 1.0)) / log(10.0)) - 1.0))
		budget = int(round(pay / step) * step)
		lines = ["หาซื้อ%what งบ %gold ทอง", "รับซื้อ%what ให้ %gold ทอง", "ใครขาย%whatบ้าง งบ %gold ทองนะ", "อยากได้%what มีงบ %gold ทอง ใครมีบ้าง"]
	return {"budget": budget, "lines": lines.map(func(x): return _put(String(x), "%what", what).replace("%gold", StallStock._thousands(budget)))}


## What the buyer (state s) says when the answers `said` to its request are in: it comes to
## a stall that answered within its budget, finds it dear, or lets it be. The options, the
## best first; [] to say nothing.
static func closing(s: Dictionary, w: Dictionary, budget: int, said: Array, t: float) -> Array:
	var sellers := said.filter(func(a): return bool(a.get("seller", false)) and not bool(a.get("instead", false)))
	if sellers.is_empty():
		if said.any(func(a): return bool(a.get("instead", false))):
			return ["ไม่เป็นไร ขอรอ%s ดีกว่า ขอบคุณนะ" % String(w.name), "ขอบคุณนะ แต่อยากได้%s จริง ๆ ไว้รอบหน้า" % String(w.name)]
		return ["โอเค ขอบคุณนะ %s ไว้รอบหน้าก็ได้" % String(w.name), "งั้นไว้รอบหน้า ขอบคุณที่บอกนะ", "ขอบคุณนะ เดี๋ยวลองหา%s เอง" % String(w.name)]
	var best := {}
	for o in offers(w.req, t):
		if best.is_empty() and sellers.any(func(a): return int(a.index) == int(o.index)):
			best = {"name": String(o.name), "price": int(o.asks)}
	if best.is_empty():
		return []
	var who := String(best.name)
	if budget > 0 and int(best.price) > budget:
		return ["%s แพงไปนิด งบเรามี %s ทอง ไว้รอบหน้านะ" % [who, StallStock._thousands(budget)], "เกินงบไปหน่อย ไว้รอบหน้านะ %s" % who]
	if String(s.get("place", "")) == "town":
		return ["โอเค %s เดี๋ยวแวะไปดูนะ" % who, "ขอบคุณ %s เดี๋ยวเดินไปดู" % who, "%s โอเค ไว้แวะไปที่ร้านนะ" % who]
	return ["ขอบคุณ %s กลับหมู่บ้านแล้วจะแวะไปดูนะ" % who, "โอเค %s ไว้กลับหมู่บ้านก่อนนะ" % who]
