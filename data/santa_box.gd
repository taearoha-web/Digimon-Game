class_name SantaBox
extends RefCounted
## กล่องซานต้า (the Santa box): a stackable bag item (a jewel stack, ID) got from the weekly
## rare collection's exchange (WeeklyCollect option "santa"). Opened from the bag (open),
## it rolls one boost for TIME seconds of REAL time (it keeps running while the game is
## closed, like the Halloween potion): its kind is one of KINDS, each 1/3 —
##   "exp"   EXP gained ×N (Game.add_exp, with the other multipliers),
##   "gear"  equipment / wing drop chance ×N (Zone's drop rolls: gear),
##   "jewel" forge jewel / gem / drill / feather / set core drop chance ×N (jewel)
## and N is ×3 or ×5 (MULTS, an even roll). A boosted chance never goes above CHANCE_CAP
## (and a chance already above it stays as it was). Only one Santa boost runs at a time:
## a box opened while one runs is refused (the box is kept) with the time left.
##
## The boost lives in Game.profile.flags (UNTIL: the unix time it ends, KIND: the index
## into KINDS, MULT: N), so it saves with the hero and survives a reload.

const ID := "santa_box"
const NAME := "กล่องซานต้า"
const TIME := 3600
const KINDS: Array[String] = ["exp", "gear", "jewel"]
const KIND_NAMES: Array[String] = ["EXP", "ดรอปไอเท็ม", "ดรอปเพชร/อัญมณี"]
const MULTS: Array[int] = [3, 5]
## A boosted drop chance never goes past this.
const CHANCE_CAP := 0.95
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


## The running boost's kind ("exp", "gear", "jewel"), "" when none runs.
static func kind() -> String:
	if left() <= 0.0:
		return ""
	var k := int((Game.profile.flags as Dictionary).get(KIND, -1))
	return KINDS[k] if k >= 0 and k < KINDS.size() else ""


## The running boost's N (1 when none runs).
static func mult() -> int:
	if kind() == "":
		return 1
	var n := int((Game.profile.flags as Dictionary).get(MULT, 1))
	return n if MULTS.has(n) else 1


## The multiplier of boost kind `k` now: N while a boost of that kind runs, else 1.
static func mult_of(k: String) -> float:
	return float(mult()) if kind() == k else 1.0


## EXP gained ×N under an EXP boost (Game.add_exp).
static func exp_mult() -> float:
	return mult_of("exp")


## A drop chance `c` under a boost of kind `k`: c×N capped at CHANCE_CAP (never lowered).
static func scaled(c: float, n: float) -> float:
	if n <= 1.0 or c <= 0.0:
		return c
	return maxf(c, minf(CHANCE_CAP, c * n))


## An equipment / wing drop chance of the hero's own kill.
static func gear(c: float) -> float:
	return scaled(c, mult_of("gear"))


## A forge jewel / gem drop chance of the hero's own kill.
static func jewel(c: float) -> float:
	return scaled(c, mult_of("jewel"))


static func kind_name(k: String) -> String:
	var i := KINDS.find(k)
	return KIND_NAMES[i] if i >= 0 else ""


## "42 นาที" left.
static func minutes_text(seconds: float) -> String:
	return "%d นาที" % maxi(1, int(ceil(seconds / 60.0)))


## The HUD's line of a running boost ("" when none): "กล่องซานต้า: ดรอปไอเท็ม x5 เหลือ 42 นาที".
static func text() -> String:
	var k := kind()
	if k == "":
		return ""
	return "%s: %s x%d เหลือ %s" % [NAME, kind_name(k), mult(), minutes_text(left())]


# --- Opening a box -----------------------------------------------------------------------

## One roll of a box: [kind index (1/3 each), N (×3 or ×5, 50/50)].
static func roll(r: RandomNumberGenerator) -> Array:
	return [r.randi() % KINDS.size(), MULTS[r.randi() % MULTS.size()]]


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
	out.kind = KINDS[int(got[0])]
	out.mult = int(got[1])
	out.text = "เปิด%s ได้ %s x%d นาน 1 ชั่วโมง!" % [NAME, KIND_NAMES[int(got[0])], int(got[1])]
	Game.inventory_changed.emit()
	Game.mark_dirty()
	return out


## The bag's line for the box ("" for anything else).
static func help(id: String) -> String:
	if id != ID:
		return ""
	var line := "เปิดแล้วสุ่มบัฟ 1 อย่าง นาน 1 ชั่วโมง นับเวลาจริง (ออกจากเกมเวลาก็ยังเดิน) · สุ่มได้ 1 ใน 3 อย่างเท่า ๆ กัน: EXP ที่ได้รับ, โอกาสดรอปไอเท็ม (อุปกรณ์และปีก) หรือโอกาสดรอปเพชร (เพชรตีบวก อัญมณี สว่านเจาะ ขนนก แก่นเทพ) · คูณ x3 หรือ x5 อย่างละครึ่ง · โอกาสดรอปที่คูณแล้วไม่เกิน %d%% · มีบัฟกล่องซานต้าได้ทีละอัน เปิดกล่องใหม่ระหว่างบัฟยังไม่หมดไม่ได้ (กล่องไม่หาย) · ได้จากการแลกที่เมนู \"%s\"" % [int(round(CHANCE_CAP * 100.0)), WeeklyCollect.NAME]
	if left() > 0.0:
		line += " · ตอนนี้: %s" % text()
	return line
