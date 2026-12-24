class_name SantaBox
extends RefCounted
## กล่องซานต้า (the Santa box): a stackable bag item (a jewel stack, ID) got from the weekly
## rare collection's exchange (WeeklyCollect option "santa"). Opened from the bag (open),
## it gives ALL THREE boosts of KINDS at once for TIME seconds of REAL time (it keeps
## running while the game is closed, like the Halloween potion) —
##   "exp"   EXP gained ×N (Game.add_exp, with the other multipliers),
##   "gear"  every ITEM drop of the hero's own kills ×N (gear): equipment of every table
##           (fields, ★ regions, the endgame maps, the sky isle, ดินแดนเทวาลัย's ★500 gear,
##           boss chase pieces), wings, potions, the sky isle's chests and eggs, and the
##           event items (the weekly pieces, Christmas gift boxes, Loy Krathong materials,
##           Halloween potions),
##   "jewel" every JEWEL / MATERIAL drop ×N (jewel): forge jewels,
##           feathers, set cores, แก่นเทวาลัย, Lotus Scales, the Dragon God
##           fragments, mount materials and the tower's shards
## all at the same N, ×3, ×5 or ×10 (MULTS at MULT_ODDS: the only roll of a box). A boosted chance never goes above CHANCE_CAP
## (and a chance already above it stays as it was). Drops that are sure (a boss's, the
## golden monster's, the world boss's guaranteed counts) cannot be raised by a chance, so
## a stackable sure drop has its COUNT ×N (count / stack: items under the item boost,
## jewels and materials under the jewel boost), and ONE sure equipment piece gets N-1
## further rolls of COPY_CHANCE for an extra copy each (copies). Gold is no drop of either
## kind and stays as it is; so do the dungeon / raid clear rewards (no kill drops).
## Only one Santa boost runs at a time:
## a box opened while one runs is refused (the box is kept) with the time left.
##
## The world players open theirs too (ai_plan: see "The world players" below).
##
## The boost lives in Game.profile.flags (UNTIL: the unix time it ends, KIND: ALL (an
## index into KINDS: a box opened before the boxes gave all three), MULT: N), so it saves
## with the hero and survives a reload.

const ID := "santa_box"
const NAME := "กล่องซานต้า"
const TIME := 3600
const KINDS: Array[String] = ["exp", "gear", "jewel"]
const KIND_NAMES: Array[String] = ["EXP", "ดรอปไอเทม", "ดรอปเพชร"]
const MULTS: Array[int] = [3, 5, 10]
## The odds of each of MULTS (×10 one box in ten, ×3 and ×5 the rest half and half).
const MULT_ODDS: Array[float] = [0.45, 0.45, 0.10]
## The KIND of a box: every kind of KINDS at once.
const ALL := 3
const ALL_NAME := "EXP + ดรอปไอเทม + ดรอปเพชร"
## A boosted drop chance never goes past this.
const CHANCE_CAP := 0.95
## Each extra copy of a guaranteed equipment piece under an item boost (copies).
const COPY_CHANCE := 0.5
const UNTIL := "sb_until"
const KIND := "sb_kind"
const MULT := "sb_mult"


static func item(count := 1) -> Dictionary:
	return ItemData.jewel(ID, count)


static func is_box(it: Dictionary) -> bool:
	return String(it.get("kind", "")) == "jewel" and String(it.get("id", "")) == ID


# --- The running boost -------------------------------------------------------------------

## Seconds left on the running Santa boost (0 when none).
static func left() -> float:
	if not Game.has_profile:
		return 0.0
	return maxf(0.0, float((Game.profile.get("flags", {}) as Dictionary).get(UNTIL, 0)) - WorldPresence.clock())


## The running boost's kind ("all", or "exp" / "gear" / "jewel" of an old box), "" when
## none runs.
static func kind() -> String:
	if left() <= 0.0:
		return ""
	return _kind_of(int((Game.profile.flags as Dictionary).get(KIND, -1)))


static func _kind_of(k: int) -> String:
	if k == ALL:
		return "all"
	return KINDS[k] if k >= 0 and k < KINDS.size() else ""


## Whether a box of kind index `k` (ALL or a KINDS index) boosts KINDS index `of`.
static func covers(k: int, of: int) -> bool:
	return k == ALL or k == of


## The running boost's N (1 when none runs).
static func mult() -> int:
	if kind() == "":
		return 1
	var n := int((Game.profile.flags as Dictionary).get(MULT, 1))
	return n if MULTS.has(n) else 1


## The multiplier of boost kind `k` now: N while a boost of that kind runs, else 1.
static func mult_of(k: String) -> float:
	var now := kind()
	return float(mult()) if now != "" and (now == "all" or now == k) else 1.0


## EXP gained ×N under an EXP boost (Game.add_exp).
static func exp_mult() -> float:
	return mult_of("exp")


## (gear and jewel below also take the running festival's drop x3, WorldEvents.drop_multiplier.)
## A drop chance `c` under a boost of kind `k`: c×N capped at CHANCE_CAP (never lowered).
static func scaled(c: float, n: float) -> float:
	if n <= 1.0 or c <= 0.0:
		return c
	return maxf(c, minf(CHANCE_CAP, c * n))


## An equipment / wing drop chance of the hero's own kill.
static func gear(c: float) -> float:
	return scaled(c, mult_of("gear") * Candy.drop_mult() * WorldEvents.drop_multiplier(WorldPresence.clock()))


## A forge jewel / material drop chance of the hero's own kill.
static func jewel(c: float) -> float:
	return scaled(c, mult_of("jewel") * Candy.drop_mult() * WorldEvents.drop_multiplier(WorldPresence.clock()))


## A guaranteed count of stackable drops under a boost of kind `k` ("gear": items such as
## potions, chests, eggs and event items; "jewel": jewels and materials): n×N
## (a chance multiplier cannot raise a sure drop, so its count is multiplied).
static func count(n: int, k: String) -> int:
	return n * int(mult_of(k))


## gear_n / jewel_n: count() of the two drop kinds.
static func gear_n(n: int) -> int:
	return count(n, "gear")


static func jewel_n(n: int) -> int:
	return count(n, "jewel")


## A stackable drop (`item`, a {count} dictionary) with its count ×N under boost kind `k`.
static func stack(item: Dictionary, k: String) -> Dictionary:
	if mult_of(k) > 1.0 and not item.is_empty():
		item["count"] = count(int(item.get("count", 1)), k)
	return item


## Copies of ONE guaranteed equipment piece (a boss's sure piece) to drop: 1, and under an
## item boost N-1 more rolls of COPY_CHANCE each (a further roll per extra copy, so ×3
## gives 1-3 pieces, 2 on average, and ×5 1-5, 3 on average). No roll is drawn without
## the boost, so the zone's seeded dice stay as they were.
static func copies(r: RandomNumberGenerator) -> int:
	var n := int(mult_of("gear"))
	var out := 1
	for k in n - 1:
		if r.randf() < COPY_CHANCE:
			out += 1
	return out


static func kind_name(k: String) -> String:
	if k == "all":
		return ALL_NAME
	var i := KINDS.find(k)
	return KIND_NAMES[i] if i >= 0 else ""


## "42 นาที" left.
static func minutes_text(seconds: float) -> String:
	return "%d นาที" % maxi(1, int(ceil(seconds / 60.0)))


## The HUD's line of a running boost ("" when none): "กล่องซานต้า: ดรอปไอเทม x5 เหลือ 42 นาที".
static func text() -> String:
	var k := kind()
	if k == "":
		return ""
	return "%s: %s x%d เหลือ %s" % [NAME, kind_name(k), mult(), minutes_text(left())]


# --- Opening a box -----------------------------------------------------------------------

## One roll of a box: [ALL (every kind, no roll), N (MULTS at MULT_ODDS)]. The first
## draw (the kind's, when a box gave one) is still drawn, so the dice stay in step.
static func roll(r: RandomNumberGenerator) -> Array:
	r.randi()
	var f := r.randf()
	for j in MULTS.size():
		f -= MULT_ODDS[j]
		if f < 0.0:
			return [ALL, MULTS[j]]
	return [ALL, MULTS[0]]


## Boxes opened before a box gave all three boosts (one kind each, ×3 / ×5) are given
## back once, to be opened again: the boxes this hero exchanged in the week they were
## (WeeklyCollect's record of that week, REFUND_WEEK) less those still in the bag and
## the storage, and
## at least the one whose boost is on the hero (that old boost is ended). Kept from
## running twice by REFUND_FLAG. Returns the boxes given back.
const REFUND_FLAG := "sb_refund_all3"
const REFUND_WEEK := 1


static func refund_old() -> int:
	if not Game.has_profile:
		return 0
	var flags: Dictionary = Game.profile.flags
	if flags.has(REFUND_FLAG):
		return 0
	flags[REFUND_FLAG] = 1
	var n := 0
	var rec: Variant = Game.profile.get(WeeklyCollect.KEY)
	if rec is Dictionary and int((rec as Dictionary).get("week", -2)) == REFUND_WEEK and (rec as Dictionary).get("ex") is Dictionary:
		var held := Game.jewel_count(ID)
		var store: Variant = Game.profile.get("storage")
		if store is Array:
			for it in store:
				if it is Dictionary and is_box(it):
					held += int((it as Dictionary).get("count", 1))
		n = maxi(0, int((rec.ex as Dictionary).get(WeeklyCollect.SANTA, 0)) - held)
	var k := int(flags.get(KIND, -1))
	if flags.has(UNTIL) and k >= 0 and k < KINDS.size():
		n = maxi(n, 1)
		flags.erase(UNTIL)
		flags.erase(KIND)
		flags.erase(MULT)
	if n > 0:
		Game.add_item(item(n))
		Game.inventory_changed.emit()
	Game.mark_dirty()
	return n


## Opens one Santa box from the bag: {ok, kind, mult, text}. Refused (the box kept) without
## a box or while a Santa boost still runs.
static func open(r: RandomNumberGenerator = null) -> Dictionary:
	var out := {"ok": false, "kind": "", "mult": 1, "text": ""}
	if not Game.has_profile:
		out.text = "ยังไม่มีตัวละคร"
		return out
	if Game.jewel_count(ID) <= 0:
		out.text = "ไม่มี%s" % NAME
		return out
	if left() > 0.0:
		out.text = "%sยังทำงานอยู่ (%s x%d เหลือ %s) เปิดกล่องใหม่ได้เมื่อหมดเวลา" % [NAME, kind_name(kind()), mult(), minutes_text(left())]
		return out
	var got := roll(r if r != null else Game.rng)
	Game._spend_jewels(ID, 1)
	Game.profile.flags[UNTIL] = int(round(WorldPresence.clock())) + TIME
	Game.profile.flags[KIND] = int(got[0])
	Game.profile.flags[MULT] = int(got[1])
	out.ok = true
	out.kind = _kind_of(int(got[0]))
	out.mult = int(got[1])
	out.text = "เปิด%s ได้ %s x%d นาน 1 ชั่วโมง!" % [NAME, kind_name(out.kind), int(got[1])]
	Game.inventory_changed.emit()
	Game.mark_dirty()
	return out


## The bag's line for the box ("" for anything else).
static func help(id: String) -> String:
	if id != ID:
		return ""
	var line := "เปิดแล้วได้บัฟครบทั้ง 3 อย่างพร้อมกัน นาน 1 ชั่วโมง นับเวลาจริง (ออกจากเกมเวลาก็ยังเดิน): EXP ที่ได้รับ, ดรอปไอเทมทุกชนิด (อุปกรณ์ทุกแบบรวมอุปกรณ์ 500 ดาว ปีก ยา หีบสมบัติ ไข่มังกร และของอีเว้นทั้งหมด เช่น ของสะสมประจำสัปดาห์ กล่องของขวัญคริสต์มาส) และดรอปเพชรทุกชนิด (เพชรตีบวก ขนนก แก่นเทพ เกล็ดบัวดารา ชิ้นส่วนชุดคอสตูมมังกรหยก วัตถุดิบสัตว์ขี่) · ครอบคลุมทุกการดรอปจากมอนสเตอร์ที่เราล้มเอง รวมบอส มอนทองคำ และบอสโลก · ที่สุ่มคือตัวคูณ: x3 โอกาส 45%%, x5 โอกาส 45%%, x10 โอกาส 10%% (ทั้ง 3 อย่างคูณเท่ากัน) · โอกาสดรอปที่คูณแล้วไม่เกิน %d%% · ของที่บอสดรอปแน่นอนได้จำนวนคูณ x3/x5/x10 ส่วนอุปกรณ์ชิ้นที่ได้แน่นอนสุ่มได้เพิ่มอีกสูงสุด 2/4/9 ชิ้น (ชิ้นละ %d%%) · มีบัฟกล่องซานต้าได้ทีละอัน เปิดกล่องใหม่ระหว่างบัฟยังไม่หมดไม่ได้ (กล่องไม่หาย) · ได้จากการแลกที่เมนู \"%s\"" % [int(round(CHANCE_CAP * 100.0)), int(round(COPY_CHANCE * 100.0)), WeeklyCollect.NAME]
	if left() > 0.0:
		line += " · ตอนนี้: %s" % text()
	return line


# --- The world players ---------------------------------------------------------------------
## The AI world players play by the same rules (nothing saved: all worked out from the
## roster and the clock, the same on every device):
## * The exchange: of the weekly pieces it finds (WeeklyCollect.ai_counts) a world player
##   exchanges only Santa boxes (the other options are not modelled for them), as soon as
##   it holds the cost (WeeklyCollect option SANTA: 2 common, 1 rare, 1 precious; the
##   pieces it has found this week, less the boxes it already took) and at most the
##   option's limit (3) a week. Box n of week w comes at the played minute its pieces
##   reach n times the cost (worked out backwards from ai_counts' own formula: exact,
##   no search), and never before AI_FROM, when the box came into the game.
## * The opening: it opens each box as it gets it, one at a time (a box got while one runs
##   waits for its end), and each runs AI_MINUTES of its own PLAY (a sensible player opens
##   one when it sits down to hunt), so every boosted minute is a minute it plays. The kind
##   and the N are rolled as the hero's (roll), the week's boxes in turn on a rng seeded
##   by its name and the week.
## * The boost, while its hour runs:
##   "exp"   its progress (WorldPlayers.santa_work: (N-1) times its own and its parties'
##           share for those minutes, FESTIVAL3_EXP times more inside the third festival,
##           as the hero's multipliers multiply); its kills stay as many, so WorldGear
##           reads a 1/N share of the kills for that work (santa_shares);
##   "gear"  its item finds: WorldGear's divine pieces, Lv.100 wings and the Dragon God's
##           weapon and wings ×N in those minutes, and its weekly pieces (ai_hunt_minutes:
##           those minutes count N times);
##   "jewel" its forge jewels, set cores, Lotus Scales, feathers and mount materials
##           ×N in those minutes (WorldGear).
## ai_plan(i, w) is the week's boxes; they only depend on the schedule, so a moment read
## later never changes what an earlier one said.
const AI_MINUTES := 60.0
## The moment the Santa box came into the game (29 Nov 2026, 08:00 Thai time): no world
## player exchanged one before it (the option was not there), so what they had reached
## before stays as it was; pieces found earlier in the week count towards the cost.
const AI_FROM := 1795914000
## The played minutes past the cost's exact minute it is exchanged at (rounding room).
const AI_EPS := 0.001
static var _ai_plans := {}
## The exchange's cost and limit (WeeklyCollect option SANTA), read once; the rng the
## plans roll on (seeded afresh for each week).
static var _need: Array = []
static var _limit := 0
static var _rng := RandomNumberGenerator.new()
## Whether the world players use Santa boxes at all (tests compare a world without them).
static var ai_on := true


## AI player i's Santa boxes of week w (the exchange's week): [{n (1..limit), x (the
## played minute it was exchanged), p0, p1 (the played minutes of its hour), k (KINDS
## index), m (N), w}], in order. [] outside the weekly collection.
static func ai_plan(i: int, w: int) -> Array:
	if w < 0 or not ai_on or not WeeklyCollect.on(WeeklyCollect.week_start(w)):
		return []
	# (The plans know the festival's finds: worked out anew when a test switches it.)
	if _ai_fest_on != WorldEvents.festival_enabled:
		_ai_fest_on = WorldEvents.festival_enabled
		ai_reset()
	var name := String(WorldPlayers.entry(i).name)
	var mine: Variant = _ai_plans.get(name)
	if mine is Dictionary:
		var hit: Variant = (mine as Dictionary).get(w)
		if hit is Array:
			return hit
	var out: Array = []
	var t1 := WeeklyCollect.week_end(w)
	if t1 <= float(AI_FROM) or WorldPlayers.joined_at(i) >= t1:
		_keep(name, w, out)
		return out
	# One at a time: the last box of the week before may still run (read first: its end
	# minutes start this week's count).
	var prev := ai_plan(i, w - 1) if w > 0 else []
	var key := "%s|%d" % [name, w]
	var week := WeeklyCollect.ai_week(i, w)
	if float(week.rate) <= 0.0:
		_keep(name, w, out)
		return out
	var base := float(week.base)
	var end_p := WorldPlayers.played_minutes(i, t1, false)
	week["end"] = end_p
	var from_p := _from_minutes(i) if float(week.from) < float(AI_FROM) else -INF
	var free := base
	# The item boosts so far (the week before's spill too): their minutes count N times.
	var boosts: Array = []
	if not prev.is_empty():
		var last: Dictionary = prev[prev.size() - 1]
		free = maxf(free, float(last.p1))
		for b in prev:
			if covers(int(b.k), 1) and float(b.p1) > base:
				boosts.append([maxf(base, float(b.p0)), float(b.p1), float(b.m)])
	if _need.is_empty():
		var opt := WeeklyCollect.option(WeeklyCollect.SANTA)
		_need = opt.need
		_limit = int(opt.limit)
	var need: Array = _need
	var u: Array = week.u
	var rate := float(week.rate)
	# The week's boxes roll in turn on one rng of the player and the week.
	var r := _rng
	r.seed = hash("santa_ai|%s" % key)
	for n in range(1, _limit + 1):
		# The hunting minutes (ai_counts' `minutes`) at which every piece of the cost is in.
		var e := 0.0
		for k in WeeklyCollect.PIECES:
			if int(need[k]) <= 0:
				continue
			var m := float(int(need[k]) * n)
			e = maxf(e, (m - float(u[k])) * float(WeeklyCollect.RATE[k]) / WeeklyCollect.REF_PACE / rate)
		var x := maxf(_minute_of(base, _fested(i, boosts), e) + AI_EPS, from_p + AI_EPS)
		if x > end_p:
			break
		var p0 := maxf(x, free)
		var got := roll(r)
		var box := {"n": n, "x": x, "p0": p0, "p1": p0 + AI_MINUTES, "k": int(got[0]), "m": int(got[1]), "w": w}
		# The box before it (this week's or the last one of the week before), for its times.
		var lastbox: Variant = out[out.size() - 1] if not out.is_empty() else (prev[prev.size() - 1] if not prev.is_empty() else null)
		if lastbox != null:
			box["after"] = lastbox
		out.append(box)
		free = float(box.p1)
		if covers(int(box.k), 1):
			boosts.append([p0, float(box.p1), float(box.m)])
	_keep(name, w, out)
	return out


## Player i's played minutes when the box came into the game (AI_FROM), kept per player.
static func _from_minutes(i: int) -> float:
	var hit: Variant = _ai_from.get(i)
	if hit == null:
		hit = WorldPlayers.played_minutes(i, float(AI_FROM))
		_ai_from[i] = hit
	return float(hit)


static var _ai_from := {}


## Kept per player (by name) and week: a player's weeks hang together (one at a time), so
## they are kept and dropped together.
static func _keep(name: String, w: int, plan: Array) -> void:
	var mine: Variant = _ai_plans.get(name)
	if not mine is Dictionary:
		if _ai_plans.size() > 6000:
			_ai_plans.clear()
		mine = {}
		_ai_plans[name] = mine
	(mine as Dictionary)[w] = plan


## Forgets the worked-out plans (tests that change the roster or the events).
static func ai_reset() -> void:
	_ai_plans.clear()
	_ai_exp.clear()
	_ai_from.clear()
	_ai_fest.clear()
	WorldPlayers._sb_fest.clear()
	WorldGear._fest.clear()


## Works AI player i's Santa boxes out week by week up to the week of t, until
## Time.get_ticks_usec() reaches `until`: true once they are (a read is then a look-up),
## false to be carried on later. For the frame-budgeted loops (WorldGear.warm, MazeWar's
## slots, the guild war's sides ahead), so a long history is never worked out in one frame.
static func prewarm(i: int, t: float, until: int) -> bool:
	if not ai_on or not WeeklyCollect.on(t):
		return true
	var target := WeeklyCollect.week_of(t)
	ai_exp_boxes(i, -1)
	var d: Variant = _ai_exp.get(i)
	if d == null:
		return true
	while int(d.next) >= 0 and int(d.next) <= target:
		ai_exp_boxes(i, int(d.next))
		if Time.get_ticks_usec() >= until and int(d.next) <= target:
			return false
	return true


## The hunting minutes (counting the item-boosted ones N times) of `p` played minutes,
## from `base`, under `boosts` ([[p0, p1, N]], in order).
static func _hunt_of(base: float, boosts: Array, p: float) -> float:
	var e := maxf(0.0, p - base)
	for b in boosts:
		var ov := minf(p, float(b[1])) - maxf(base, float(b[0]))
		if ov > 0.0:
			e += ov * (float(b[2]) - 1.0)
	return e


## The played minute at which the hunting minutes (_hunt_of) reach `e`.
static func _minute_of(base: float, boosts: Array, e: float) -> float:
	var p := base
	var left := maxf(0.0, e)
	for b in boosts:
		var a := maxf(base, float(b[0]))
		var z := float(b[1])
		if z <= p:
			continue
		if a > p:
			if left <= a - p:
				return p + left
			left -= a - p
			p = a
		var fast := (z - p) * float(b[2])
		if left <= fast:
			return p + left / float(b[2])
		left -= fast
		p = z
	return p + left


## ai_counts' hunting minutes of week w at played minute `p`: its minutes since the week
## began, those under its own item boost N times and the New Year festival's three times.
static func ai_hunt_minutes(i: int, w: int, p: float) -> float:
	var week := WeeklyCollect.ai_week(i, w)
	var base := float(week.base)
	var boosts: Array = []
	if w > 0:
		for b in ai_plan(i, w - 1):
			if covers(int(b.k), 1) and float(b.p1) > base:
				boosts.append([float(b.p0), float(b.p1), float(b.m)])
	for b in ai_plan(i, w):
		if covers(int(b.k), 1):
			boosts.append([float(b.p0), float(b.p1), float(b.m)])
	return _hunt_of(base, _fested(i, boosts), p)


## `boosts` ([[p0, p1, N]], in order, one at a time) with the New Year festival's drop x3
## (WorldEvents.FESTIVAL3_DROP) on player i's minutes inside it, times a box's N where they
## meet, as on the hero's rolls (gear): again stretches in order that never overlap.
static func _fested(i: int, boosts: Array) -> Array:
	if not WorldEvents.festival_enabled:
		return boosts
	var f: Variant = _ai_fest.get(i)
	if f == null:
		f = [WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_START)), WorldPlayers.played_minutes(i, float(WorldEvents.FESTIVAL3_END))]
		_ai_fest[i] = f
	var fa := float(f[0])
	var fb := float(f[1])
	if fb <= fa:
		return boosts
	var x := WorldEvents.FESTIVAL3_DROP
	var out: Array = []
	var at := fa
	for b in boosts:
		var a := float(b[0])
		var z := float(b[1])
		var n := float(b[2])
		if minf(a, fb) > at:
			out.append([at, minf(a, fb), x])
		if minf(z, fa) > a:
			out.append([a, minf(z, fa), n])
		if minf(z, fb) > maxf(a, fa):
			out.append([maxf(a, fa), minf(z, fb), n * x])
		if z > maxf(a, fb):
			out.append([maxf(a, fb), z, n])
		at = maxf(at, minf(z, fb))
	if fb > at:
		out.append([at, fb, x])
	return out


## Per player: its played minutes at the festival's start and end (_fested).
static var _ai_fest := {}
static var _ai_fest_on := true


## Santa boxes AI player i has exchanged this week by t.
static func ai_exchanged(i: int, t: float) -> int:
	var w := WeeklyCollect.week_of(t)
	if w < 0:
		return 0
	var p := WorldPlayers.played_minutes(i, t)
	var n := 0
	for b in ai_plan(i, w):
		if float(b.x) <= p:
			n += 1
	return n


## Every box of AI player i from the first week to week `upto`, in order.
static func ai_boxes(i: int, upto: int) -> Array:
	var out: Array = []
	var first := WeeklyCollect.week_of(maxf(float(WeeklyCollect.START), WorldPlayers.joined_at(i)))
	if first < 0:
		return out
	for w in range(first, upto + 1):
		out.append_array(ai_plan(i, w))
	return out


## The box of AI player i running at real time t ({} when none): one of ai_plan's, with
## its real start and end (t0, t1: when its played minutes p0 / p1 were reached).
static func ai_running(i: int, t: float) -> Dictionary:
	var w := WeeklyCollect.week_of(t)
	if w < 0:
		return {}
	var p := WorldPlayers.played_minutes(i, t)
	for wk in [w - 1, w]:
		if wk < 0:
			continue
		for b in ai_plan(i, wk):
			if float(b.p0) <= p and p < float(b.p1):
				ai_times(i, b)
				return b
	return {}


## The real times box `b` of AI player i starts and ends (its played minutes p0 / p1
## reached; kept in the box): sets b.t0 and b.t1 and returns b.
static func ai_times(i: int, b: Dictionary) -> Dictionary:
	if b.has("t0"):
		return b
	var lo := maxf(WeeklyCollect.week_start(int(b.w)), WorldPlayers.joined_at(i))
	# Queued behind the box before (it opened as that one ran out): its end.
	var before: Variant = b.get("after")
	if before is Dictionary:
		ai_times(i, before)
	if before is Dictionary and float((before as Dictionary).p1) == float(b.p0):
		b["t0"] = float(before.t1)
	else:
		b["t0"] = real_of_minute(i, float(b.p0), maxf(lo, float(before.t0)) if before is Dictionary else lo)
	# Most hours are played in one stretch: then it ends an hour later.
	var guess := float(b.t0) + AI_MINUTES * 60.0
	if absf(WorldPlayers.played_minutes(i, guess) - float(b.p1)) < 1e-6 and WorldPlayers.played_minutes(i, guess - 1.0) < float(b.p1):
		b["t1"] = guess
	else:
		b["t1"] = real_of_minute(i, float(b.p1), float(b.t0))
	return b


## The real time AI player i's played minutes reach `p`, from `lo` on.
static func real_of_minute(i: int, p: float, lo: float) -> float:
	return WorldPlayers.real_of_played(i, p, lo)


## The extra probe minutes EXP boxes `boxes` (ai_exp_boxes) have earned by played minute
## `upto` (before the player's efficiency and its parties' share: WorldPlayers.santa_work):
## (N-1) times the boosted minutes, FESTIVAL3_EXP times that inside the third festival
## (fa..fb: its played minutes at the festival's start and end).
static func ai_exp_minutes(boxes: Array, upto: float, fa: float, fb: float) -> float:
	var extra := 0.0
	for b in boxes:
		var a := float(b[0])
		var z := minf(float(b[1]), upto)
		if z <= a:
			break
		var inside := maxf(0.0, minf(z, fb) - maxf(a, fa))
		extra += (float(b[2]) - 1.0) * ((z - a) + inside * (WorldEvents.FESTIVAL3_EXP - 1.0))
	return extra


## AI player i's EXP boxes, [[p0, p1, N]] in order, read at least up to week `upto_week`
## (kept per player and read on as later weeks are asked for; a later week's boxes start
## after every moment of the weeks before, so they add nothing to a read there).
static func ai_exp_boxes(i: int, upto_week: int) -> Array:
	if not ai_on:
		return []
	var d: Variant = _ai_exp.get(i)
	if d == null:
		d = {"next": WeeklyCollect.week_of(maxf(float(WeeklyCollect.START), WorldPlayers.joined_at(i))), "list": []}
		_ai_exp[i] = d
	if int(d.next) < 0:
		return d.list
	while int(d.next) <= upto_week:
		for b in ai_plan(i, int(d.next)):
			if covers(int(b.k), 0):
				(d.list as Array).append([float(b.p0), float(b.p1), float(b.m)])
		d.next = int(d.next) + 1
	return d.list


static var _ai_exp := {}


## A line of AI player `s` (WorldPlayers.state) about its Santa box, "" when it has
## nothing true to say: only while its own box runs (the kind, the N, the minutes left of
## its hour, read off ai_plan).
static func chat_line(s: Dictionary, seed_value: int, t: float) -> String:
	if not s.has("index"):
		return ""
	var b := ai_running(int(s.index), t)
	if b.is_empty():
		return ""
	var what := kind_name(_kind_of(int(b.k)))
	var mins := maxi(1, int(ceil(float(b.p1) - WorldPlayers.played_minutes(int(s.index), t))))
	var lines := [
		"เปิด%sได้%s x%d ฟาร์มยาว ๆ เลย" % [NAME, what, int(b.m)],
		"%s x%d จาก%s เหลืออีก %d นาที" % [what, int(b.m), NAME, mins],
		"บัฟ%sยังเหลือ %d นาที รีบฟาร์มก่อนหมด" % [NAME, mins],
	]
	return String(lines[absi(hash(seed_value * 13 + 7)) % lines.size()])
