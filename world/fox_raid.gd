class_name FoxRaid
extends Node
## Runs the nine-tailed fox in its map (FoxShrineData): its hours, the fight, the prizes.
## The clock breaks the seal and closes it again (tick, once a second). While the fox is
## up this node makes its moves (FoxMoves: a warning on the ground, then the blows, each a
## share of the victim's own max HP after its guards), answers its phases, sends its
## spirits to it and keeps who dealt how much (board). The world players' part of the
## fight (where they stand, how they dodge) is FoxGang.
## Online the zone's host runs all of it; the other games show its moves (EntitySync event
## "fox"), each judges its own hero and party against the shapes, reads the host's board,
## and pays its own hero. When the host leaves, the next one carries the fox on (adopt).

## The body stays this long after its fall (FoxFx.fall), and the moon calms then.
const FALL_SECS := 4.5
## Coming out of the seal: it does nothing yet.
const EMERGE_SECS := 3.6
## Within this many seconds of the hour a hero in the map sees the seal break.
const FRESH := 20.0
## Who comes late finds a fox already fought (when world players are here): all its health
## at the hour, down to LATE_LEAST of it at LATE_SPAN seconds.
const LATE_SPAN := 900.0
const LATE_LEAST := 0.4
const LATE_CROWD := 4
## Seconds between two words of the host to the other games about the fight.
const TELL_EVERY := 2.0
const TELL_ROWS := 6

const WAKE_TEXT := "ผนึกแตก! จิ้งจอกเก้าหางตื่นแล้ว!"
const PHASE_TEXT := ["", "จิ้งจอกเก้าหางคำราม! พระจันทร์กำลังแดง", "จิ้งจอกเก้าหางเดือดดาล! พระจันทร์แดงอีกครั้ง", "จิ้งจอกเก้าหางคลั่งสุดขีด!"]
const SEAL_TEXT := "หมดเวลา! จิ้งจอกเก้าหางกลับเข้าผนึก"
const FALL_TEXT := "ปราบจิ้งจอกเก้าหางสำเร็จ!"

## A blow of the move `kind` reached `victim` (before its guards).
signal struck(victim: Node3D, kind: String)

## The raid of the zone the hero is in (null elsewhere).
static var active: FoxRaid
## The last window whose fox fell in front of this game.
static var _fallen := -1
## The fight the hero walked out of: {window, at, ratio, board, fought}. Back in the same
## window it goes on from there, with its own place on the board.
static var _left := {}

var zone: Zone
var mob: Mob
var window := -1
## key -> {name, dealt, kind}: "me" the hero, "p:" its party, "w:" world players,
## "o:" other real players (their whole side).
var board := {}
## The moves under way: {id, kind, shapes, lead, t, next, dir, hits (body id -> blows)}.
var casts: Array[Dictionary] = []
var spirits: Array[Mob] = []
var gang: FoxGang
## Whether the hero stood in this fight (it hit the fox, or the fox hit it).
var fought := false
## What the hero was paid for this window ({} before): {items, gold, ep, rank, share}.
var paid := {}
## The share of its health it took back into the stone (0: it fell, or no fight yet).
var last_left := 0.0

var _mirrored := false
var _look_in := 0.0
var _rest := 0.0
var _turn := 0
var _ids := 0
var _first: Array[String] = []
var _grace := 0.0
var _tell_in := 0.0
var _awake := -1
var _calm_in := -1.0
var _told_board: Array = []
var _told_fighters := -1
var _down_told := -1
var _rng := RandomNumberGenerator.new()


## The node of a zone flagged "fox_raid" (made when missing), null elsewhere.
static func attach(p_zone: Zone) -> FoxRaid:
	if p_zone == null or not bool(p_zone.data.get("fox_raid", false)):
		return null
	var old := of(p_zone)
	if old != null:
		return old
	var node := FoxRaid.new()
	node.name = "FoxRaid"
	node.zone = p_zone
	p_zone.add_child(node)
	return node


static func of(p_zone: Node) -> FoxRaid:
	if p_zone == null or not is_instance_valid(p_zone):
		return null
	return p_zone.get_node_or_null("FoxRaid") as FoxRaid


func _enter_tree() -> void:
	active = self
	if gang == null:
		gang = FoxGang.new(self)
	_rng.randomize()


func _exit_tree() -> void:
	if active == self:
		active = null
	if window >= 0 and mob != null and is_instance_valid(mob) and not mob.is_dead():
		if _mirrored:
			_keep_told_board()
		_left = {"window": window, "at": WorldPresence.clock(), "ratio": float(mob.hp) / float(maxi(1, mob.max_hp)), "board": board.duplicate(true), "fought": fought}


func _process(delta: float) -> void:
	_look_in -= delta
	if _look_in <= 0.0:
		_look_in = 1.0
		tick()
	if _calm_in >= 0.0:
		_calm_in -= delta
		if _calm_in < 0.0:
			_show_awake(false)
	gang.talk(delta)


# --- The hours -------------------------------------------------------------------------

## The clock's word on the fox, once a second.
func tick() -> void:
	if zone == null or not is_instance_valid(zone) or not zone.is_built or not Game.has_profile:
		return
	var t := WorldPresence.clock()
	var open := FoxShrineData.now(t)
	if not alive():
		mob = _find()
		if mob != null:
			_meet(mob)
	if alive():
		if open.is_empty() or int(mob.get_meta(FoxShrineData.META, -1)) != int(open.window):
			_back_to_stone()
		else:
			window = int(open.window)
			_show_awake(true)
		return
	if not open.is_empty() and not is_down(int(open.window)) and not served() and is_instance_valid(zone.hero):
		_wake(open, t)
	elif _calm_in < 0.0:
		_show_awake(false)


## Whether the fox stands here now.
func alive() -> bool:
	return mob != null and is_instance_valid(mob) and not mob.is_dead() and not mob.is_queued_for_deletion()


## Another real player's game runs this zone: its fox comes as a mirror.
func served() -> bool:
	return zone != null and EntitySync.mirror_zone(zone.zone_id)


## This game makes the fox's moves.
func leads() -> bool:
	return alive() and not (mob is MirrorMob)


## This window's fox already fell in front of this hero.
static func is_down(w: int) -> bool:
	return w >= 0 and (_fallen == w or (Game.has_profile and int(Game.profile.flags.get(FoxShrineData.DOWN, -1)) == w))


## A fox (or its mirror) already standing in the zone.
func _find() -> Mob:
	for node in get_tree().get_nodes_in_group("mobs"):
		var m := node as Mob
		if m != null and m.has_meta(FoxShrineData.META) and not m.is_dead() and not m.is_queued_for_deletion() and m.get_parent() == zone:
			return m
	return null


## The stone and the moon, told once per change.
func _show_awake(on: bool) -> void:
	var now := 1 if on else 0
	if now == _awake:
		return
	var instant := _awake < 0
	_awake = now
	FoxShrineArt.set_awake(zone, on, instant)


## The seal breaks: with its whole show when the hero saw the hour strike, otherwise the
## fox is simply there, already fought by whoever came before.
func _wake(open: Dictionary, t: float) -> void:
	window = int(open.window)
	_new_fight()
	var late := t - float(open.from)
	var fresh := late < FRESH
	var m := Mob.new()
	m.setup(FoxShrineData.BOSS, FoxShrineData.BOSS_LEVEL, FoxShrineArt.BOSS_POS, zone.hero)
	m.set_meta(FoxShrineData.META, window)
	m.position = FoxShrineArt.BOSS_POS + Vector3(0, 0.05, 0)
	mob = m
	zone.add_child(m)
	m.phase_changed.connect(_on_phase)
	if int(_left.get("window", -1)) == window:
		_go_on(t)
	elif not fresh:
		_already_fought(late)
	_show_awake(true)
	_grace = EMERGE_SECS + 0.8 if fresh else 2.0
	_rest = 0.4
	if fresh:
		_emerge()
	else:
		Game.say(FoxShrineData.state_text(t), &"warning")
	_tell(true)


func _emerge() -> void:
	FoxFx.emerge(zone, FoxShrineArt.BOSS_POS)
	var v := body()
	if v != null:
		v.emerge(EMERGE_SECS)
	zone.banner_requested.emit(WAKE_TEXT)
	Game.say(WAKE_TEXT, &"warning")
	AudioManager.play_sfx(&"cry_roar", 2.0, 0.0, 0.7)
	AudioManager.play_sfx(&"drum_boom", 0.0, 0.0, 0.8)


## Back in a fight walked out of: the fox as it was left, less what the crowd took since
## (the pace of _already_fought), and the same board.
func _go_on(t: float) -> void:
	var kept := _left
	_left = {}
	board = (kept.board as Dictionary).duplicate(true)
	fought = bool(kept.fought)
	var ratio := float(kept.ratio)
	var people := gang.people()
	var left := ratio
	if people.size() >= LATE_CROWD:
		left = maxf(minf(ratio, 0.08), ratio - (t - float(kept.at)) * (1.0 - LATE_LEAST) / LATE_SPAN)
	mob.hp = clampi(int(float(mob.max_hp) * left), 1, mob.max_hp)
	mob.others_damage = mob.max_hp - mob.hp
	mob.phase = FoxMoves.phase_at(left)
	if mob.phase >= 3:
		_rage()
	var gone := int(float(mob.max_hp) * (ratio - left))
	for p in people:
		var name := String(p.member.get("name", ""))
		_row("w:" + name, name, "world").dealt += gone / maxi(1, people.size())


## Who comes late: the world players here have been at it since the hour.
func _already_fought(late: float) -> void:
	var people := gang.people()
	if people.size() < LATE_CROWD:
		return
	var left := lerpf(1.0, LATE_LEAST, clampf(late / LATE_SPAN, 0.0, 1.0))
	var gone := int(float(mob.max_hp) * (1.0 - left))
	mob.hp = maxi(1, mob.max_hp - gone)
	mob.others_damage = gone
	mob.phase = FoxMoves.phase_at(left)
	if mob.phase >= 3:
		_rage()
	var weights: Array[float] = []
	var sum := 0.0
	for p in people:
		var w := 0.6 + 0.8 * FoxGang.skill_of(p)
		weights.append(w)
		sum += w
	for k in people.size():
		_row("w:" + String(people[k].member.get("name", "")), String(people[k].member.get("name", "")), "world").dealt = int(float(gone) * weights[k] / sum)


func _new_fight() -> void:
	board.clear()
	_told_board.clear()
	_told_fighters = -1
	_mirrored = false
	last_left = 0.0
	casts.clear()
	spirits.clear()
	_first.clear()
	gang.reset()
	fought = false
	paid = {}
	_turn = 0
	_calm_in = -1.0


## The hour is over and it still stands: back into its stone, and everyone who fought
## hears what they did.
func _back_to_stone() -> void:
	var gone := mob
	mob = null
	last_left = float(gone.hp) / float(maxi(1, gone.max_hp))
	_drop_casts()
	_drop_spirits()
	FoxFx.seal(zone, FoxShrineArt.BOSS_POS)
	_show_awake(false)
	zone.banner_requested.emit(SEAL_TEXT)
	Game.say(SEAL_TEXT, &"warning")
	if fought:
		var mine := dealt_of("me")
		Game.say("เหลือเลือดอีก %.0f%% · คุณทำดาเมจ %s · รอบนี้ไม่มีรางวัล กลับมาใหม่ในอีก %s" % [maxf(1.0, 100.0 * last_left), short(mine), FoxShrineData.span(FoxShrineData.opens_in(WorldPresence.clock()))], &"info")
	gang.over(false)
	gone._dead = true
	gone.set_targeted(false)
	gone.remove_from_group("mobs")
	gone.collision_layer = 0
	var tween := gone.create_tween()
	tween.tween_property(gone.visual, "scale", Vector3.ONE * 0.01, 1.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(gone.queue_free)


## A fox this node did not make: the host's (mirror), or one already standing.
func _meet(m: Mob) -> void:
	var w := int(m.get_meta(FoxShrineData.META, -1))
	if w != window:
		window = w
		_new_fight()
	_mirrored = m is MirrorMob
	if not m.phase_changed.is_connected(_on_phase):
		m.phase_changed.connect(_on_phase)
	if m.phase >= 3:
		_rage()
	var open := FoxShrineData.now(WorldPresence.clock())
	if _awake == 0 and not open.is_empty() and WorldPresence.clock() - float(open.from) < FRESH:
		_emerge()
	_show_awake(true)


## EntitySync: this game took the zone over with the fox alive.
func adopt(p_mob: Mob) -> void:
	mob = p_mob
	window = int(p_mob.get_meta(FoxShrineData.META, window))
	if not p_mob.phase_changed.is_connected(_on_phase):
		p_mob.phase_changed.connect(_on_phase)
	if p_mob.phase >= 3:
		_rage()
	_keep_told_board()
	_mirrored = false
	# (Its spirits are handed over in the same breath: they are counted when all are here.)
	_gather_spirits.call_deferred()
	_grace = 0.0
	_rest = 1.2
	_show_awake(true)


# --- The fight ---------------------------------------------------------------------------

func body() -> NineTailFoxVisual:
	return mob.visual as NineTailFoxVisual if alive() else null


func _physics_process(delta: float) -> void:
	if zone == null or not is_instance_valid(zone):
		return
	if not casts.is_empty():
		_run_casts(delta)
	if not alive():
		return
	gang.think(delta)
	_keep_out()
	_tell_in -= delta
	if _tell_in <= 0.0:
		_tell(false)
	if not leads():
		return
	_run_spirits()
	if _grace > 0.0:
		_grace -= delta
		return
	if casts.is_empty():
		_rest -= delta
		if _rest <= 0.0 and mob._victim != null:
			_next_move()


func _next_move() -> void:
	var kind := ""
	if not _first.is_empty():
		kind = _first.pop_front()
	else:
		kind = FoxMoves.pick(mob.phase, _turn)
		_turn += 1
		if kind == "spirits" and not spirits.is_empty():
			kind = "claw"
	start(kind)


## The fox starts `kind` now: planned here, warned, wound up, and told to the other games.
func start(kind: String) -> Dictionary:
	if not alive():
		return {}
	var dir := _aim(kind)
	var shapes := FoxMoves.plan(kind, mob.global_position, dir, _places(kind), _rng)
	shapes.sort_custom(func(a, b): return float(a.at) < float(b.at))
	var lead := FoxMoves.lead(kind) * float(FoxMoves.HASTE[clampi(mob.phase, 0, 3)])
	var c := begin(kind, shapes, lead, dir)
	_rest = float(FoxMoves.REST[clampi(mob.phase, 0, 3)]) * _rng.randf_range(0.85, 1.15)
	_send({"k": kind, "s": pack(shapes), "l": snappedf(lead, 0.01), "x": snappedf(dir.x, 0.001), "z": snappedf(dir.z, 0.001)})
	return c


## A move under way, on the host and on a mirror alike.
func begin(kind: String, shapes: Array, lead: float, dir: Vector3) -> Dictionary:
	_ids += 1
	var c := {"id": _ids, "kind": kind, "shapes": shapes, "lead": lead, "t": 0.0, "next": 0, "dir": dir, "hits": {}, "span": FoxMoves.span(shapes)}
	c["art"] = FoxFx.telegraph(zone, kind, shapes, lead)
	casts.append(c)
	if alive():
		FoxFx.windup(mob, kind, shapes, lead)
		mob.face_dir = dir
		mob._winding = true
		mob._anim_lock = GameClock.msec() + int((lead + float(c.span) + 0.5) * 1000.0)
		var v := body()
		if v != null:
			v.move_windup(kind, lead)
		BattleVfx.floating_text(zone, mob.top_point() + Vector3(0, 2.0, 0), FoxMoves.title(kind) + "!", Color("ffb3a0"), 1.5)
	AudioManager.play_sfx(&"cry_roar" if kind == "moon" else &"star_charge", -2.0, 0.05, 0.75)
	gang.call_move(kind)
	return c


func _run_casts(delta: float) -> void:
	var over: Array[Dictionary] = []
	for c in casts:
		c.t = float(c.t) + delta
		var shapes: Array = c.shapes
		while int(c.next) < shapes.size() and float(c.t) >= float(c.lead) + float((shapes[int(c.next)] as Dictionary).at):
			var shape: Dictionary = shapes[int(c.next)]
			c.next = int(c.next) + 1
			_land(c, shape, int(c.next) == 1)
			if casts.is_empty():
				# The fox fell (or slept) meanwhile.
				return
		if int(c.next) >= shapes.size() and float(c.t) >= float(c.lead) + float(c.span) + 0.2:
			over.append(c)
	for c in over:
		casts.erase(c)
	if casts.is_empty() and alive() and not over.is_empty():
		mob.face_dir = _crowd_way() if leads() and String(over.back().kind) in AT_ALL else Vector3.INF
		mob._winding = false


func _land(c: Dictionary, shape: Dictionary, first: bool) -> void:
	var kind := String(c.kind)
	if first and alive():
		var v := body()
		if v != null:
			v.move_release(kind, float(c.span) + 0.5)
	FoxFx.strike(zone, mob if alive() else null, kind, shape)
	if first:
		AudioManager.play_sfx(&"thunder" if kind in ["beam", "moon"] else (&"fire" if kind == "rain" else &"drum_boom"), 0.0, 0.05, 0.8)
	if kind == "spirits":
		if leads():
			_call_spirit(shape.c)
		return
	if not alive():
		return
	var share := FoxMoves.share(kind) * float(FoxMoves.FURY[clampi(mob.phase, 0, 3)])
	if kind == "moon":
		share = FoxMoves.share(kind)
	var hits: Dictionary = c.hits
	for victim in victims():
		if not FoxMoves.hits(shape, victim.global_position):
			continue
		var id := victim.get_instance_id()
		if int(hits.get(id, 0)) >= FoxMoves.most_hits(kind):
			continue
		hits[id] = int(hits.get(id, 0)) + 1
		blow(victim, share)
		struck.emit(victim, kind)
		if not alive():
			return


## Whom this game answers for: its hero, party and summons, and on the host the world
## players. Another real player's game judges its own (it runs the same shapes).
func victims() -> Array[Node3D]:
	var out: Array[Node3D] = []
	if not alive():
		return out
	for v in mob._targets():
		if v.is_in_group("remote_players") or (v is FieldPlayer and (v as FieldPlayer).puppet) or at_gate(v):
			continue
		out.append(v)
	return out


## The landing before the gate is quiet ground: whoever arrives, or gets up again after a
## fall, looks round there in peace (nothing reaches the fox from there either).
const GATE_PEACE := 7.0


func at_gate(who: Node3D) -> bool:
	var d := who.global_position - zone.entrance()
	return Vector2(d.x, d.z).length() <= GATE_PEACE


## A blow of `share` of the victim's own max HP: raw enough that its DEF leaves that much,
## then its dodge, guards and shields do what they do against any monster.
func blow(victim: Node3D, share: float) -> void:
	var most := 1.0
	var def := 0.0
	if victim is Hero:
		var h := victim as Hero
		most = float(h.stats.max_hp)
		def = h.effective_def()
		fought = true
	elif victim is Companion:
		var c := victim as Companion
		most = float(c.max_hp)
		def = float(c.stats.def) * (1.0 + c._book.total("def") + c.legend_aura())
	elif victim is Summon:
		var s := victim as Summon
		most = float(s.max_hp)
		def = float(s._summoner_stats().def) * (0.8 if bool(s._kind.get("legend", false)) else 0.6) * (1.0 + s._book.total("def")) * (1.0 + s.ascend_boost)
	elif "max_hp" in victim:
		most = float(victim.get("max_hp"))
	Mob.strike(victim, share * most * (100.0 + maxf(def, 0.0)) / 100.0, mob)


## How far to either side of the south (+Z: the gate, where everyone comes from) the fox
## looks, so that its people see its face and not a wall of tails.
const LOOK := deg_to_rad(80.0)
## A player this far round stands behind it: then it may turn all the way.
const BEHIND := deg_to_rad(105.0)
## The beam seeks someone this near the south first.
const BEAM_LOOK := deg_to_rad(55.0)
## After these it looks at everyone, not at one.
const AT_ALL := ["rain", "spirits", "moon"]
## Its eyes stay on whom they are on until another's threat is this much more, and the
## hero's side (a real player, the hero's party) weighs this much more than its due.
const HOLD := 1.35
const OURS := 1.5


## The yaw it takes when it wants to look `yaw`.
static func look(m: Mob, yaw: float) -> float:
	yaw = wrapf(yaw, -PI, PI)
	if absf(yaw) <= LOOK:
		return yaw
	var people: Array = [m.hero]
	if m.is_inside_tree():
		people.append_array(m.get_tree().get_nodes_in_group("remote_players"))
	for who in people:
		if m._alive(who):
			var to: Vector3 = (who as Node3D).global_position - m.global_position
			if absf(atan2(to.x, to.z)) > BEHIND:
				return yaw
	return clampf(yaw, -LOOK, LOOK)


static func way(yaw: float) -> Vector3:
	return Vector3(sin(yaw), 0.0, cos(yaw))


## How much the threat of `node` weighs with it (Mob._pick_victim).
static func favour(m: Mob, node: Node3D) -> float:
	return (1.0 if node.is_in_group("world_players") else OURS) * (HOLD if node == m._victim else 1.0)


## The size of the number of a blow by `by` over the fox: a world player's are small, and
## only a few a second are shown at all.
static var _hushed_at := -1.0

static func loudness(by: Node) -> float:
	var who: Node = by if by != null and is_instance_valid(by) else null
	if who is Summon:
		who = (who as Summon).summoner
	if who == null or not is_instance_valid(who) or not who.is_in_group("world_players"):
		return 1.0
	var now := GameClock.now()
	if now >= _hushed_at and now - _hushed_at < 0.3:
		return 0.0
	_hushed_at = now
	return 0.42


## The way to the middle of the crowd.
func _crowd_way() -> Vector3:
	var sum := Vector3.ZERO
	for v in mob._targets():
		var d := v.global_position - mob.global_position
		d.y = 0.0
		sum += d.normalized()
	return way(look(mob, atan2(sum.x, sum.z))) if sum.length() > 0.5 else way(look(mob, mob._yaw))


## The way a move points: the claw at its victim, the beam at anyone before it, the tails
## and the rain where most of the fighters stand; the moon rises over a fox that faces the
## gate.
func _aim(kind: String) -> Vector3:
	var here := mob.global_position
	if kind == "moon":
		return Vector3.BACK
	if kind in ["tails", "rain", "spirits"]:
		return _crowd_way()
	var who: Node3D = mob._victim if mob._alive(mob._victim) else null
	if kind == "beam":
		var before := mob._targets().filter(func(v: Node3D) -> bool:
			var d := v.global_position - here
			return absf(atan2(d.x, d.z)) <= BEAM_LOOK)
		if not before.is_empty():
			who = before[_rng.randi() % before.size()]
	if who == null:
		return way(look(mob, mob._yaw))
	var to := who.global_position - here
	return way(look(mob, atan2(to.x, to.z))) if Vector2(to.x, to.z).length() > 0.2 else way(look(mob, mob._yaw))


## Where the rain falls first: on everyone fighting, in no order.
func _places(kind: String) -> Array:
	var out: Array = []
	if kind != "rain":
		return out
	for v in mob._targets():
		if not v.is_in_group("summons") and not at_gate(v):
			out.append(v.global_position)
	for i in range(out.size() - 1, 0, -1):
		var k := _rng.randi() % (i + 1)
		var swap: Vector3 = out[i]
		out[i] = out[k]
		out[k] = swap
	return out


## A step of its health (FoxMoves.PHASES): a roar and the blood moon, then the last rage.
func _on_phase(m: Mob, p: int) -> void:
	if m != mob or p <= 0:
		return
	FoxFx.roar(m, p)
	var v := body()
	if v != null:
		v.roar()
	if p >= 3:
		_rage()
	zone.banner_requested.emit(PHASE_TEXT[clampi(p, 0, 3)])
	Game.say(PHASE_TEXT[clampi(p, 0, 3)], &"warning")
	AudioManager.play_sfx(&"cry_roar", 3.0, 0.0, 0.62)
	gang.phase_talk(p)
	if not leads():
		return
	if casts.is_empty():
		mob.face_dir = _crowd_way()
	_turn = 0
	if p < 3:
		_first = ["moon"]
		_rest = 2.0
	else:
		_rest = minf(_rest, 1.0)


func _rage() -> void:
	var v := body()
	if v != null:
		v.set_enraged(true)


## Nobody stands inside the fox: a body in its legs is pushed out to its flank (nobody is
## moved who only passes near).
func _keep_out() -> void:
	var at := mob.global_position
	var reach := mob.body_radius() * 0.8
	for v in victims():
		var d := v.global_position - at
		d.y = 0.0
		var far := d.length()
		if far >= reach:
			continue
		var out := d / far if far > 0.05 else Vector3.BACK
		v.global_position += out * (reach - far)


# --- The spirits ----------------------------------------------------------------------------

func _call_spirit(at: Vector3) -> void:
	var s := Mob.new()
	s.setup(FoxShrineData.SPIRIT, FoxShrineData.BOSS_LEVEL, at, zone.hero)
	s.set_meta("fox_spirit", true)
	s.position = Vector3(at.x, 0.2, at.z)
	s.walk_to = mob.global_position
	zone.add_child(s)
	s.hostile = true
	spirits.append(s)


## Spirits this node did not call (a hand-over): theirs is the same way.
func _gather_spirits() -> void:
	spirits.clear()
	for node in get_tree().get_nodes_in_group("mobs"):
		var m := node as Mob
		if m != null and m.monster_id == FoxShrineData.SPIRIT and not (m is MirrorMob and leads()) and not m.is_dead() and not m.is_queued_for_deletion():
			m.walk_to = mob.global_position if alive() else FoxShrineArt.BOSS_POS
			spirits.append(m)


## A spirit at the fox's feet gives itself back to it: SPIRIT_HEAL of its health.
func _run_spirits() -> void:
	for k in range(spirits.size() - 1, -1, -1):
		var s: Variant = spirits[k]
		if not is_instance_valid(s) or (s as Mob).is_dead():
			spirits.remove_at(k)
			continue
		var m := s as Mob
		if m._flat_distance(mob.global_position) > mob.body_radius() + 0.9:
			continue
		spirits.remove_at(k)
		var heal := mini(int(float(mob.max_hp) * FoxShrineData.SPIRIT_HEAL), mob.max_hp - mob.hp)
		mob.hp += heal
		VfxKit.flash(zone, m.global_position + Vector3(0, 1.0, 0), FoxShrineData.FIRE, 2.2)
		BattleVfx.floating_text(zone, mob.top_point() + Vector3(0, 1.0, 0), "ดูดวิญญาณ +%d%%" % int(FoxShrineData.SPIRIT_HEAL * 100.0), Color("6dff9a"), 1.1)
		m.remove_from_group("mobs")
		m.queue_free()


func living_spirits() -> Array[Mob]:
	var out: Array[Mob] = []
	if leads():
		for s in spirits:
			if is_instance_valid(s) and not s.is_dead():
				out.append(s)
		return out
	for node in get_tree().get_nodes_in_group("mobs"):
		var m := node as Mob
		if m != null and m.monster_id == FoxShrineData.SPIRIT and not m.is_dead():
			out.append(m)
	return out


func _drop_spirits() -> void:
	for node in get_tree().get_nodes_in_group("mobs"):
		var m := node as Mob
		if m != null and m.monster_id == FoxShrineData.SPIRIT and not (m is MirrorMob):
			VfxKit.flash(zone, m.global_position + Vector3(0, 1.0, 0), FoxShrineData.FIRE, 1.4)
			m.remove_from_group("mobs")
			m.queue_free()
	spirits.clear()


func _drop_casts() -> void:
	if casts.is_empty():
		return
	FoxFx.stop(zone)
	casts.clear()
	if alive():
		mob.face_dir = Vector3.INF
		mob._winding = false
		if body() != null:
			body().stop_move()


# --- Who dealt how much --------------------------------------------------------------------

## Mob._credit and MirrorMob.take_hit: `amount` off the fox by `attacker` (a summon's
## blow comes in its summoner's name; nobody's is the hero's).
static func count(m: Mob, attacker: Node, amount: int) -> void:
	var raid := active
	if raid == null or not is_instance_valid(raid) or amount <= 0 or m.get_parent() != raid.zone:
		return
	var sync := EntitySync.current
	if sync != null and is_instance_valid(sync) and sync._hitting != "":
		raid._row("o:" + sync._hitting, raid._online_name(sync._hitting), "online").dealt += amount
		return
	var who: Node = attacker if attacker != null and is_instance_valid(attacker) else null
	if who is Summon:
		who = (who as Summon).summoner
	if who != null and who.is_in_group("remote_players"):
		if EntitySync.hosting():
			var id := sync.id_of(who)
			raid._row("o:" + id, raid._online_name(id), "online").dealt += amount
		return
	if who is Companion:
		var name := String((who as Companion).member.get("name", ""))
		var world := who.is_in_group("world_players")
		raid._row(("w:" if world else "p:") + name, name, "world" if world else "party").dealt += amount
		return
	raid._row("me", "", "me").dealt += amount
	raid.fought = true


func _row(key: String, name: String, kind: String) -> Dictionary:
	if not board.has(key):
		board[key] = {"name": name, "dealt": 0, "kind": kind}
	return board[key]


func _online_name(id: String) -> String:
	var p: Variant = Online.players().get(id, {})
	var name := String((p as Dictionary).get("name", (p as Dictionary).get("user", ""))) if p is Dictionary else ""
	return name if name != "" else "ผู้เล่นออนไลน์"


func hero_name() -> String:
	return String(Game.profile.get("name", "")) if Game.has_profile else ""


func dealt_of(key: String) -> int:
	return int((board.get(key, {}) as Dictionary).get("dealt", 0))


## Everything taken off the fox so far, by everyone.
func total_dealt() -> int:
	var sum := 0
	for row in ranking():
		sum += int(row.dealt)
	return sum


## The fighters by damage, the most first: [{name, dealt, me, rank}] (rank 0: the rest in
## one row, last). On a mirror the host's word.
func ranking() -> Array:
	var rows: Array = []
	if _mirrored and not _told_board.is_empty():
		return _told_board
	else:
		for key in board:
			var r: Dictionary = board[key]
			if int(r.dealt) > 0:
				rows.append({"name": hero_name() if key == "me" else String(r.name), "dealt": int(r.dealt), "me": key == "me"})
	rows.sort_custom(func(a, b): return int(a.dealt) > int(b.dealt))
	for k in rows.size():
		rows[k]["rank"] = k + 1
	return rows


## The hero's place (1 = the most; 0: no damage yet).
func my_rank() -> int:
	for r in ranking():
		if bool(r.me):
			return int(r.rank)
	return 0


func my_share() -> float:
	var rows := ranking()
	var sum := 0
	var mine := 0
	for r in rows:
		sum += int(r.dealt)
		if bool(r.me):
			mine += int(r.dealt)
	return float(mine) / float(maxi(1, sum))


## How many stand against it now.
func fighters() -> int:
	if _mirrored and _told_fighters >= 0:
		return _told_fighters
	var n := 0
	if alive():
		for v in mob._targets():
			n += 0 if v.is_in_group("summons") else 1
	else:
		n = gang.people().size() + get_tree().get_nodes_in_group("companions").size() + 1
	return n


## A number as people say it: 1.2 ล้าน, 45.3K.
static func short(n: int) -> String:
	if n >= 1000000000:
		return "%.1f พันล้าน" % (float(n) / 1.0e9)
	if n >= 1000000:
		return "%.1f ล้าน" % (float(n) / 1.0e6)
	if n >= 10000:
		return "%.1fK" % (float(n) / 1000.0)
	return str(n)


# --- Its fall ---------------------------------------------------------------------------------

## The fox (or its mirror) fell: it stays down for this window here, and the hero is paid.
func died(m: Mob) -> void:
	window = int(m.get_meta(FoxShrineData.META, window))
	if m == mob:
		mob = null
	_drop_casts()
	_drop_spirits()
	_calm_in = FALL_SECS
	_awake = 1
	_fallen = window
	if Game.has_profile:
		Game.profile.flags[FoxShrineData.DOWN] = window
		Game.mark_dirty()
	FoxFx.fall(zone, m)
	zone.banner_requested.emit(FALL_TEXT)
	AudioManager.play_sfx(&"cry_roar", 2.0, 0.0, 0.5)
	gang.over(true)
	_pay(m)
	_down_told = -1
	_tell(true)


## The hero's prize, once a window: FoxLoot's for its place among the fighters.
func _pay(m: Mob) -> void:
	if not Game.has_profile:
		return
	var mine := dealt_of("me")
	var party := 0
	for key in board:
		if String(key).begins_with("p:"):
			party += int(board[key].dealt)
	if m is MirrorMob:
		mine = maxi(mine, 1 if (m as MirrorMob)._reward > 0.0 and (m as MirrorMob).dealt > 0 else 0)
	Game.say("%s ล้มแล้ว! %s" % [FoxShrineData.BOSS_NAME, _top_line()], &"info")
	if mine <= 0 and not (fought and party > 0):
		Game.say("คุณไม่ได้ร่วมสู้ จึงไม่ได้รางวัลรอบนี้", &"info")
		return
	if FoxShrineData.done(window):
		return
	Game.profile.flags[FoxShrineData.FLAG] = window
	var place := my_rank()
	var rank := place if place >= 1 and place <= 3 else 0
	var got := FoxLoot.rewards(Game.class_id(), int(Game.paragon().level), rank, _rng)
	var names: Array[String] = []
	for item in got.get("items", []):
		if not (item is Dictionary) or (item as Dictionary).is_empty():
			continue
		var n := int((item as Dictionary).get("count", 1))
		names.append(ItemData.name_of(item) + (" x%d" % n if n > 1 else ""))
		_hand_over(item, m.global_position)
	var gold := maxi(0, int(got.get("gold", 0)))
	var ep := maxi(0, int(got.get("ep", 0)))
	if gold > 0:
		Game.add_gold(gold)
		names.append("%d เหรียญ" % gold)
	if ep > 0:
		RewardShop.add_points(ep)
		names.append("%d %s" % [ep, RewardShop.POINT_NAME])
	paid = {"items": got.get("items", []), "gold": gold, "ep": ep, "rank": place, "share": my_share()}
	Game.mark_dirty()
	if not names.is_empty():
		var line := "รางวัลจิ้งจอกเก้าหาง%s: %s" % [" (อันดับ %d)" % rank if rank > 0 else "", ", ".join(names)]
		Game.say(line, &"quest")
		Game.world_chat.emit("ประกาศ", "%s ได้%s" % [hero_name(), line], FoxShrineData.COLOR)
	Game.world_boss_defeated.emit(FoxShrineData.ID)


## Into the bag; when it is full into the storage, and when that is full too on the ground.
func _hand_over(item: Dictionary, from: Vector3) -> void:
	if Game.add_item(item):
		return
	if SharedStorage.put(item):
		SharedStorage.store()
		Game.say("กระเป๋าเต็ม — %s ถูกส่งเข้าคลัง" % ItemData.name_of(item), &"warning")
		return
	var drop := LootDrop.new()
	drop.setup(item, 0, zone.hero, from)
	zone.add_child(drop)


func _top_line() -> String:
	var rows := ranking()
	var sum := 0
	for r in rows:
		sum += int(r.dealt)
	var out: Array[String] = []
	for k in rows.size():
		if int(rows[k].rank) < 1 or int(rows[k].rank) > 3:
			continue
		out.append("%d. %s %.0f%%" % [int(rows[k].rank), rows[k].name, 100.0 * float(rows[k].dealt) / float(maxi(1, sum))])
	return " · ".join(out)


# --- Online -------------------------------------------------------------------------------------

## Shapes as short rows for the wire, and back.
static func pack(shapes: Array) -> Array:
	var out: Array = []
	for s in shapes:
		var c: Vector3 = s.c
		var at := snappedf(float(s.at), 0.01)
		match String(s.type):
			"circle":
				out.append(["c", at, snappedf(c.x, 0.1), snappedf(c.z, 0.1), float(s.r)])
			"fan":
				out.append(["f", at, snappedf(c.x, 0.1), snappedf(c.z, 0.1), float(s.r), float(s.half), snappedf(s.dir.x, 0.001), snappedf(s.dir.z, 0.001)])
			"line":
				out.append(["l", at, snappedf(c.x, 0.1), snappedf(c.z, 0.1), float(s.len), float(s.w), snappedf(s.dir.x, 0.001), snappedf(s.dir.z, 0.001)])
			"outside":
				var safe: Array = []
				for a in s.safe:
					safe.append([snappedf((a[0] as Vector3).x, 0.1), snappedf((a[0] as Vector3).z, 0.1), float(a[1])])
				out.append(["o", at, snappedf(c.x, 0.1), snappedf(c.z, 0.1), float(s.r), safe])
	return out


static func unpack(rows: Variant) -> Array:
	var out: Array = []
	if not (rows is Array):
		return out
	for r in (rows as Array).slice(0, 24):
		if not (r is Array) or (r as Array).size() < 5:
			continue
		var c := Vector3(Online.num_f(r[2]), 0, Online.num_f(r[3]))
		var at := clampf(Online.num_f(r[1]), 0.0, 6.0)
		match String(r[0]):
			"c":
				out.append({"type": "circle", "c": c, "r": Online.num_f(r[4]), "at": at})
			"f" when (r as Array).size() >= 8:
				out.append({"type": "fan", "c": c, "r": Online.num_f(r[4]), "half": Online.num_f(r[5]), "dir": Vector3(Online.num_f(r[6]), 0, Online.num_f(r[7])).normalized(), "at": at})
			"l" when (r as Array).size() >= 8:
				out.append({"type": "line", "c": c, "len": Online.num_f(r[4]), "w": Online.num_f(r[5]), "dir": Vector3(Online.num_f(r[6]), 0, Online.num_f(r[7])).normalized(), "at": at})
			"o" when (r as Array).size() >= 6 and r[5] is Array:
				var safe: Array = []
				for a in r[5]:
					if a is Array and (a as Array).size() >= 3:
						safe.append([Vector3(Online.num_f(a[0]), 0, Online.num_f(a[1])), Online.num_f(a[2])])
				out.append({"type": "outside", "c": c, "r": Online.num_f(r[4]), "safe": safe, "at": at})
	return out


func _send(d: Dictionary) -> void:
	if EntitySync.hosting():
		var sync := EntitySync.current
		sync._event(int(mob.get_meta("eid", 0)) if alive() else 0, "fox", d)


## The host's word on the fight, every TELL_EVERY seconds: the board (the first rows and
## every real player's), how many fight, and whether the fox already fell.
func _tell(now: bool) -> void:
	_tell_in = TELL_EVERY
	if not EntitySync.hosting() or EntitySync.current._members.is_empty():
		return
	if not leads():
		if is_down(window) and (now or _down_told != window):
			_down_told = window
			_send({"down": window})
		return
	var rows: Array = []
	for key in board:
		if int(board[key].dealt) > 0:
			rows.append(["o:" + Online.my_id() if key == "me" else key, hero_name() if key == "me" else String(board[key].name), int(board[key].dealt)])
	rows.sort_custom(func(a, b): return int(a[2]) > int(b[2]))
	var out: Array = []
	for k in rows.size():
		rows[k].append(k + 1)
		if k < TELL_ROWS or String(rows[k][0]).begins_with("o:"):
			out.append(rows[k])
	var rest := 0
	for r in rows:
		rest += int(r[2]) if not out.has(r) else 0
	_send({"b": out, "r": rest, "n": fighters(), "win": window})


## A word of the host's (EntitySync event "fox").
func from_host(d: Dictionary) -> void:
	if d.has("down"):
		var w := int(d.down)
		if not alive() and w >= 0:
			window = w
			_fallen = w
		return
	if d.has("b"):
		_told_board.clear()
		if d.b is Array:
			for r in d.b:
				if r is Array and (r as Array).size() >= 4:
					_told_board.append({"key": String(r[0]), "name": String(r[1]).left(24), "dealt": maxi(0, int(Online.num(r[2]))), "rank": maxi(1, int(Online.num(r[3]))), "me": String(r[0]) == "o:" + Online.my_id()})
		if int(Online.num(d.get("r", 0))) > 0:
			_told_board.append({"key": "rest", "name": "คนอื่น ๆ", "dealt": int(Online.num(d.r)), "rank": 0, "me": false})
		_told_fighters = int(Online.num(d.get("n", -1)))
		return
	var kind := String(d.get("k", ""))
	if not FoxMoves.MOVES.has(kind):
		return
	var shapes := unpack(d.get("s"))
	if shapes.is_empty():
		return
	begin(kind, shapes, clampf(Online.num_f(d.get("l", 1.5)), 0.3, 8.0), Vector3(Online.num_f(d.get("x", 0.0)), 0, Online.num_f(d.get("z", 1.0))))


## The old host's board goes on here: its rows, the hero's own side as "me".
func _keep_told_board() -> void:
	if _told_board.is_empty():
		return
	var mine := dealt_of("me")
	board.clear()
	for r in _told_board:
		if bool(r.me):
			_row("me", "", "me").dealt = maxi(mine, int(r.dealt))
		else:
			_row(String(r.key), String(r.name), "world" if String(r.key).begins_with("w:") else "online").dealt = int(r.dealt)
	if mine > 0 and dealt_of("me") <= 0:
		_row("me", "", "me").dealt = mine
	_told_board.clear()
	_told_fighters = -1
