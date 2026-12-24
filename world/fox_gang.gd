class_name FoxGang
extends RefCounted
## The people against the nine-tailed fox (FoxRaid): where each world player stands, whom
## it goes for, how it gets out of a warning and what it says. A dodge is a person's: it
## sees the warning after a moment of its own (REACT), some misread it (skill_of, one per
## name, the same everywhere), and it runs to the nearest free ground, for the blood moon
## to the nearest circle of light. The hero's party dodges by the same rules; whoever is
## caught takes the same blow as the hero (FoxRaid.blow).

## Seconds until a player answers a warning, from the best to the slowest.
const REACT := Vector2(0.4, 1.0)
## The share of warnings a player misreads: the best, the slowest; for the blood moon less.
const MISREAD := Vector2(0.05, 0.34)
const MISREAD_MOON := 0.5
const DODGE_PACE := 1.25
const MARGIN := 0.9
const DIRS := 12
const STEPS := [2.0, 4.0, 6.5, 9.5, 13.0, 17.0]
## The loose ring round the stone while it is sealed.
const RING := Vector2(9.5, 17.0)
## How far to either side of the south they stand in the fight: before it and at its
## flanks, nobody behind its tails.
const ARC := deg_to_rad(100.0)
## How many go for one spirit, and at most this share of the crowd in all.
const PER_SPIRIT := 2
const HUNT_SHARE := 0.6
## Whom a healer or buffer reaches here besides itself (a party's worth), within reach.
const MATES := 4
const SAY_GAP := Vector2(6.0, 11.0)

const TIPS := [
	"ตอนพระจันทร์แดง วิ่งเข้าวงแสงให้ทันนะ",
	"อย่ายืนหน้ามันนาน กรงเล็บกวาดกว้างมาก",
	"วิญญาณจิ้งจอกถึงตัวมันเมื่อไหร่ มันฟื้นเลือด ช่วยกันฆ่าก่อน",
	"มันไม่เดิน แต่หันตามคนที่มันแค้น",
	"เลือดต่ำกว่า 15 เปอร์เซ็นต์ มันจะคลั่ง ท่าถี่ขึ้นอีก",
	"ใครล้มก็ลุกที่ทางเข้า แล้ววิ่งกลับมาต่อได้",
	"ฝนเพลิงตกใส่ที่เรายืน เห็นวงแดงก็ขยับออก",
	"ทำให้มันมึนหรือแช่แข็งไม่ได้นะ ตีล้วน ๆ",
]
const READY := ["ยาพร้อมแล้ว รอผนึกแตก", "มาครบกันยัง", "จองที่ยืนก่อน", "รอบนี้ต้องล้มให้ได้!"]
const CALLS := ["อีก %min นาทีจิ้งจอกเก้าหางตื่น ใครดาวถึง %star มารวมกันที่ศาลเจ้า", "ใครจะไปตีจิ้งจอกเก้าหางบ้าง เรารออยู่ที่ศาลเจ้าแล้ว", "ศาลเจ้าจิ้งจอก อีก %min นาทีผนึกแตก"]
const FIGHT := ["ลุย!", "ตีต่อ อย่าหยุด!", "ดูวงแดงที่พื้นด้วย!", "หางมันยาวมาก ระวังด้านหน้า", "รุมมันเลย!"]
const MOON := ["พระจันทร์แดง! เข้าวงแสงเร็ว!", "วิ่งเข้าวงแสง!!", "เข้าวงแสงกัน เร็ว ๆ"]
const SPIRITS := ["วิญญาณมาแล้ว ฆ่าก่อน!", "อย่าให้วิญญาณถึงตัวมัน!"]
const BACK := ["กลับมาแล้ว ลุยต่อ!", "ลุกแล้ว รอด้วย!", "โดนเต็ม ๆ เลยเมื่อกี้"]
const ROAR := ["", "มันโกรธแล้ว! ระวังพระจันทร์แดง", "เหลือไม่ถึง 33 เปอร์เซ็นต์แล้ว สู้ ๆ!", "มันคลั่งแล้ว! อีกนิดเดียว!"]
const WON := ["ล้มแล้ว!!", "เก่งมากทุกคน!", "ปราบได้แล้ว ขอบคุณที่มาช่วยกัน", "สุดยอด ล้มจนได้!"]
const LOST := ["หมดเวลาแล้ว... ไว้รอบหน้า", "มันกลับเข้าผนึกไปแล้ว"]
const CLOSE := "เสียดาย! อีกนิดเดียวเอง"

var raid: FoxRaid
## Body id -> its answer to the move under way: {cast, sees, react, goal}.
var _minds := {}
## Body id -> {ring (its place round the stone), angle (before the fox), far, until, walk};
## angles from the south.
var _slots := {}
## Body id -> the spirit it goes for.
var _hunts := {}
var _arrived := 0
var _think_in := 0.0
var _say_in := 3.0
var _said: Array[String] = []
var _next_line := ""
var _rng := RandomNumberGenerator.new()


func _init(p_raid: FoxRaid) -> void:
	raid = p_raid
	_rng.randomize()


func reset() -> void:
	_minds.clear()
	_hunts.clear()


## How well a player reads the fox, 0 to 1: its own, by its name.
static func skill_of(who: Companion) -> float:
	return float(posmod(hash("fox_skill|%s" % String(who.member.get("name", ""))), 1000)) / 999.0


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


## The world players in this map (the hero's party is not among them).
func people() -> Array[FieldPlayer]:
	var out: Array[FieldPlayer] = []
	if raid.zone == null or not raid.is_inside_tree():
		return out
	for node in raid.get_tree().get_nodes_in_group("world_players"):
		var p := node as FieldPlayer
		if p != null and p.zone == raid.zone and not p.is_queued_for_deletion():
			out.append(p)
	return out


static func _up(p: FieldPlayer) -> bool:
	return p.visible and not p._dead and not p._away


# --- Out of the warnings --------------------------------------------------------------------

## What `who` does about the move under way: INF nothing (it has not seen it, or nothing
## threatens where it wants to be), otherwise its speed out of it; on safe ground it stays
## there and fights from the spot until the last blow has landed.
func dodge(who: Companion, delta: float) -> Vector3:
	var c := _pending()
	if c.is_empty():
		return Vector3.INF
	var id := who.get_instance_id()
	var mind: Dictionary = _minds.get(id, {})
	if int(mind.get("cast", -1)) != int(c.id):
		mind = _new_mind(who, c)
		_minds[id] = mind
	if not bool(mind.sees) or float(c.t) < float(mind.react):
		return Vector3.INF
	var at := who.global_position
	var goal: Vector3 = mind.goal
	if not goal.is_finite():
		goal = safe_spot(c, at, who)
		mind.goal = goal
	var to := _flat(goal - at)
	if to.length() < 0.5:
		return who.strike_in_place(delta)
	who._face(to, delta, 14.0)
	return to.normalized() * minf(float(who.stats.speed) * DODGE_PACE, to.length() * 8.0)


## The move whose blow comes next (nothing to run from: {}).
func _pending() -> Dictionary:
	var best := {}
	var soonest := INF
	for c in raid.casts:
		if String(c.kind) == "spirits" or int(c.next) >= (c.shapes as Array).size():
			continue
		var left := float(c.lead) - float(c.t)
		if left < soonest:
			soonest = left
			best = c
	return best


func _new_mind(who: Companion, c: Dictionary) -> Dictionary:
	var skill := skill_of(who)
	var miss := lerpf(MISREAD.y, MISREAD.x, skill) * (MISREAD_MOON if String(c.kind) == "moon" else 1.0)
	return {"cast": int(c.id), "sees": _rng.randf() >= miss, "react": lerpf(REACT.y, REACT.x, skill) + _rng.randf_range(-0.05, 0.12), "goal": Vector3.INF}


## Whether a blow still to come of the move `c` lands within `margin` of `p`.
static func danger(c: Dictionary, p: Vector3, margin: float) -> bool:
	var shapes: Array = c.shapes
	for k in range(int(c.next), shapes.size()):
		if FoxMoves.near(shapes[k], p, margin):
			return true
	return false


## The closest ground the move `c` leaves free, in reach of the fox when it can be.
func safe_spot(c: Dictionary, at: Vector3, who: Companion) -> Vector3:
	if String(c.kind) == "moon":
		return _light(c, at)
	if not danger(c, at, MARGIN * 0.6):
		return at
	var fox := raid.mob.global_position if raid.alive() else FoxShrineArt.BOSS_POS
	var near_most := float(raid.mob.body_radius()) + 0.8 if raid.alive() else 5.8
	var want := near_most + float((who.data.attack as Dictionary).range) * 0.7
	var turn := _rng.randf() * TAU
	for step in STEPS:
		var best := Vector3.INF
		var best_cost := INF
		for k in DIRS:
			var p := at + Vector3.BACK.rotated(Vector3.UP, turn + TAU * float(k) / float(DIRS)) * float(step)
			p.y = at.y
			var off := _flat(p - fox).length()
			if off < near_most or Vector2(p.x, p.z).length() > FoxShrineArt.RADIUS - 4.0:
				continue
			var cost := absf(off - want) + _rng.randf()
			if cost >= best_cost or danger(c, p, MARGIN):
				continue
			best_cost = cost
			best = p
		if best.is_finite():
			return best
	return at + _flat(at - fox).normalized() * 12.0


## Into the nearest circle of light, each at a place of its own in it.
func _light(c: Dictionary, at: Vector3) -> Vector3:
	var best := at
	var best_d := INF
	for s in (c.shapes[0] as Dictionary).get("safe", []):
		var spot: Vector3 = s[0]
		var r := float(s[1])
		var d := _flat(at - spot).length()
		if d < r - 1.4:
			return at
		if d - r < best_d:
			best_d = d - r
			best = spot + _flat(at - spot).normalized().rotated(Vector3.UP, _rng.randf_range(-0.7, 0.7)) * r * _rng.randf_range(0.15, 0.68)
	return Vector3(best.x, at.y, best.z)


# --- The fight ---------------------------------------------------------------------------------

## Twice a second: who goes for which spirit.
func think(delta: float) -> void:
	_think_in -= delta
	if _think_in > 0.0:
		return
	_think_in = 0.5
	for id in _hunts.keys():
		var s: Variant = _hunts[id]
		if not is_instance_valid(s) or (s as Mob).is_dead():
			_hunts.erase(id)
	var spirits := raid.living_spirits()
	if spirits.is_empty():
		_hunts.clear()
		return
	var crowd := people().filter(func(p: FieldPlayer): return _up(p) and not p.puppet)
	var room := int(ceil(float(crowd.size()) * HUNT_SHARE)) - _hunts.size()
	for s in spirits:
		var on := 0
		for id in _hunts:
			on += 1 if _hunts[id] == s else 0
		while on < PER_SPIRIT and room > 0:
			var best: FieldPlayer = null
			var best_d := INF
			for p in crowd:
				if _hunts.has(p.get_instance_id()):
					continue
				var d := _flat(p.global_position - s.global_position).length() * (0.7 if _ranged(p) else 1.0)
				if d < best_d:
					best_d = d
					best = p
			if best == null:
				break
			_hunts[best.get_instance_id()] = s
			on += 1
			room -= 1


static func _ranged(who: Companion) -> bool:
	return bool((who.data.attack as Dictionary).get("projectile", false))


static func _tank(who: Companion) -> bool:
	return String(who.member.get("class", "")) == "defender"


## A world player's target in this map: the spirit it was sent after, else the fox.
func target_for(who: FieldPlayer) -> Mob:
	var s: Variant = _hunts.get(who.get_instance_id())
	if s != null and is_instance_valid(s) and not (s as Mob).is_dead():
		return s as Mob
	return raid.mob if raid.alive() else null


## A world player walks to its place round the fox before it fights: INF once it stands there.
func approach(who: FieldPlayer, delta: float) -> Vector3:
	if not raid.alive() or who.target != raid.mob:
		return Vector3.INF
	var place := _slot(who)
	if GameClock.now() > float(place.until):
		_shift(who, place)
	var fox := raid.mob.global_position
	var spot := fox + Vector3.BACK.rotated(Vector3.UP, float(place.angle)) * (raid.mob.body_radius() + float(place.far))
	var here := _flat(who.global_position - fox)
	var to := _flat(spot - who.global_position)
	if to.length() < (0.7 if bool(place.walk) else 2.4):
		place.walk = false
		return Vector3.INF
	place.walk = true
	# Round the body, not through it.
	if here.length() < raid.mob.body_radius() + 4.0 and here.length() > 0.1 and here.normalized().dot(_flat(spot - fox).normalized()) < 0.55:
		var way := signf(here.signed_angle_to(_flat(spot - fox), Vector3.UP))
		to = here.normalized().rotated(Vector3.UP, (way if way != 0.0 else 1.0) * PI * 0.5) + here.normalized() * 0.15
	who._face(to, delta, 12.0)
	return to.normalized() * float(who.stats.speed) * 1.05


func _slot(who: FieldPlayer) -> Dictionary:
	var id := who.get_instance_id()
	if not _slots.has(id):
		var reach := float((who.data.attack as Dictionary).range)
		var far := reach * 0.55 if not _ranged(who) else reach * _rng.randf_range(0.55, 0.8)
		# The golden angle: every newcomer stands in the widest gap of the ring round the
		# stone, and of the arc before the fox.
		var ring := wrapf(float(_arrived) * 2.39996 + _rng.randf_range(-0.2, 0.2), -PI, PI)
		_slots[id] = {"ring": ring, "angle": ring * ARC / PI, "far": far, "until": GameClock.now() + _rng.randf_range(8.0, 18.0), "walk": false}
		_arrived += 1
	return _slots[id]


## Now and then a player changes its place a little; one who knows better does not stay
## before its claws (a Defender does: that is its work).
func _shift(who: FieldPlayer, place: Dictionary) -> void:
	place.until = GameClock.now() + _rng.randf_range(9.0, 19.0)
	place.angle = float(place.angle) + _rng.randf_range(-0.45, 0.45)
	var front := wrapf(float(place.angle) - raid.mob._yaw, -PI, PI)
	if _tank(who):
		place.angle = raid.mob._yaw + clampf(front, -0.5, 0.5)
	elif absf(front) < 0.7 and skill_of(who) > 0.35 and raid.mob._victim != who:
		var side := 1.0 if front >= 0.0 else -1.0
		var out := raid.mob._yaw + side * _rng.randf_range(0.95, 1.5)
		if absf(out) > ARC:
			# That flank is out of the arc: over to the other.
			out = raid.mob._yaw - side * _rng.randf_range(0.95, 1.5)
		place.angle = out
	place.angle = clampf(wrapf(float(place.angle), -PI, PI), -ARC, ARC)


## The fighters round a healer it can reach (its own party first come from the caller).
func mates_of(who: FieldPlayer, reach: float) -> Array[FieldPlayer]:
	var near: Array = []
	for p in people():
		if p == who or not _up(p) or p.puppet:
			continue
		var d := _flat(p.global_position - who.global_position).length()
		if d <= reach:
			near.append([d + 20.0 * float(p.hp) / float(maxi(1, p.max_hp)), p])
	near.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var out: Array[FieldPlayer] = []
	for k in mini(MATES, near.size()):
		out.append(near[k][1])
	return out


# --- Before and after ------------------------------------------------------------------------------

## The spot in the loose ring round the stone where a player waits.
func waiting_spot(who: FieldPlayer) -> Vector3:
	var place := _slot(who)
	var h := posmod(hash("fox_ring|%s" % String(who.member.get("name", ""))), 1000)
	var far := lerpf(RING.x, RING.y, float(h) / 999.0)
	return FoxShrineArt.BOSS_POS + Vector3.BACK.rotated(Vector3.UP, float(place.ring)) * far


## Nothing to fight: it walks to its place in the ring and stands facing the stone, now
## and then a step to the side.
func wait(who: FieldPlayer, delta: float) -> Vector3:
	var place := _slot(who)
	if GameClock.now() > float(place.until):
		place.until = GameClock.now() + _rng.randf_range(10.0, 24.0)
		place.ring = float(place.ring) + _rng.randf_range(-0.12, 0.12)
	var to := _flat(waiting_spot(who) - who.global_position)
	if to.length() < 0.7:
		who._face(_flat(FoxShrineArt.BOSS_POS - who.global_position), delta, 5.0)
		return Vector3.ZERO
	who._face(to, delta, 9.0)
	return to.normalized() * minf(float(who.stats.speed) * (1.0 if to.length() > 6.0 else 0.55), to.length() * 4.0)


# --- What they say ----------------------------------------------------------------------------------

## A line now and then from someone standing here: a bubble, sometimes the world chat too.
func talk(delta: float) -> void:
	_say_in -= delta
	if _say_in > 0.0:
		return
	_say_in = _rng.randf_range(SAY_GAP.x, SAY_GAP.y)
	if raid.served() or not WorldPresence.enabled:
		return
	var crowd := people().filter(func(p: FieldPlayer): return _up(p) and not p.puppet)
	if crowd.is_empty():
		return
	var text := _next_line if _next_line != "" else _line(crowd.size())
	_next_line = ""
	if text == "" or _said.has(text):
		return
	_said.append(text)
	if _said.size() > 9:
		_said.pop_front()
	_speak(crowd[_rng.randi() % crowd.size()], text, _rng.randf() < 0.35)


func _speak(p: FieldPlayer, text: String, wide: bool) -> void:
	p.bubble(text)
	if wide:
		var g := WorldPlayers.guild_at(p.world_index, int(p.member.level))
		Game.world_chat.emit(String(p.member.name), text, WorldPlayers.GUILD_COLORS.get(g, Color("bfe8ff")))


## What someone at the shrine says in the world chat at `t` (WorldChat.line_for).
static func world_line(t: float, rng: RandomNumberGenerator) -> String:
	var w := FoxShrineData.window_at(t)
	var pool: Array = TIPS
	if t < float(w.from):
		pool = CALLS
	elif FoxRaid.is_down(int(w.window)):
		pool = WON
	var text := String(pool[rng.randi() % pool.size()])
	text = text.replace("%star", str(FoxShrineData.ENTRY_STAR))
	return text.replace("%min", str(maxi(1, int(ceil((float(w.from) - t) / 60.0)))))


## Something true to say now.
func _line(crowd: int) -> String:
	var t := WorldPresence.clock()
	if raid.alive():
		var left := int(ceil(100.0 * float(raid.mob.hp) / float(maxi(1, raid.mob.max_hp))))
		if left < 95 and _rng.randf() < 0.4:
			return "เลือดมันเหลือ %d เปอร์เซ็นต์แล้ว!" % left
		return FIGHT[_rng.randi() % FIGHT.size()]
	if FoxRaid.is_down(int(FoxShrineData.window_at(t).window)):
		return WON[_rng.randi() % WON.size()]
	var secs := FoxShrineData.opens_in(t)
	if secs <= 0.0 or not FoxShrineData.gathering(t):
		return ""
	match _rng.randi() % 4:
		0:
			return "อีก %d นาทีผนึกจะแตก" % int(ceil(secs / 60.0)) if secs > 60.0 else "อีกไม่ถึงนาทีแล้ว เตรียมตัว!"
		1:
			return "มากัน %d คนแล้ว" % (crowd + 1)
		2:
			return READY[_rng.randi() % READY.size()]
	return TIPS[_rng.randi() % TIPS.size()]


## Somebody calls out the move under way (FoxRaid.begin).
func call_move(kind: String) -> void:
	if kind == "moon":
		_shout(MOON)
	elif kind == "spirits":
		_shout(SPIRITS)


func phase_talk(p: int) -> void:
	_shout([ROAR[clampi(p, 0, 3)]])


## A fallen player is back from the entrance.
func came_back(who: FieldPlayer) -> void:
	if _rng.randf() < 0.3:
		_speak(who, BACK[_rng.randi() % BACK.size()], false)


## The fight is over: the fox fell (`won`) or slept again.
func over(won: bool) -> void:
	_minds.clear()
	_hunts.clear()
	if won:
		_shout(WON)
		return
	var close := raid.mob == null and raid.last_left > 0.0 and raid.last_left < 0.2
	_shout([CLOSE] if close else LOST)


func _shout(lines: Array) -> void:
	if raid.served() or not WorldPresence.enabled:
		return
	var crowd := people().filter(func(p: FieldPlayer): return _up(p) and not p.puppet)
	if crowd.is_empty():
		return
	_speak(crowd[_rng.randi() % crowd.size()], String(lines[_rng.randi() % lines.size()]), true)
	_say_in = maxf(_say_in, 4.0)
