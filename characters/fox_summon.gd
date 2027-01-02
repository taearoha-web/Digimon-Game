class_name FoxSummon
extends RefCounted
## The mind of the summoned nine-tailed fox (อัญเชิญจิ้งจอกเก้าหาง, the Summoner's skill of the full
## Chatur set), one for both bodies a summon can have: Summon (the hero's, a companion's, our
## guild's) and SummonMob (an enemy summoner's). It is a summon like the others: it follows its
## summoner, takes its foes, wears health and leaves when its time is up. What is its own:
##   its coming   it leaps out of the gate beside its summoner and lands among the foes (the blow
##                of the landing is the cast's, combat/chatur_ult/chatur_naga_king.gd)
##   its moves    the world boss's six (FoxMoves), small and quick; five in turn, bites between
##   its moon     จันทร์สีเลือดล้างภพ, once, as its time ends
## It is no world boss to any system of the game: a summon without a monster's id.
##
## Strength: every blow is a share of the skill's whole multiplier (SHARE), on each foe once a
## move, twelve foes at most. Another player takes the skill's PvP share, and in a war or a duel
## BurstGuard stands over it as over every summon.

signal struck(kind: String, foe: Node3D, share: float)
signal began(kind: String)

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const KIND := "nine_tail"
## Seconds it stays.
const SECS := 60.0
const MAX_FOES := 12
## What each move does to one foe, of the skill's whole multiplier (the landing's is
## ChaturSkillData.BEATS; a bite's KINDS "hit_share"). A foe that stays for the whole minute
## takes about 1.6 of the whole with the class's star set (x1.15 on every summon) and its
## landing: a creature's strength, spread over its stay (tests/tools/skill_power_probe, "stay").
const SHARE := {"claw": 0.038, "rain": 0.036, "tails": 0.044, "spirits": 0.040, "beam": 0.062, "moon": 0.35}
## The monster it has its eyes on takes its bites and moves this many times over, never another
## player: over its stay the full set's beast then beats every other beast of its class on one
## foe too (on a pack it does without).
const FOCUS := 4.0
## Seconds from the first sign of a move to its blow.
const LEAD := {"claw": 0.55, "rain": 0.75, "tails": 0.80, "spirits": 0.55, "beam": 1.0, "moon": 1.6}
## Its moves in turn, and the rest between two (it bites meanwhile).
const ORDER: Array[String] = ["claw", "rain", "tails", "spirits", "beam"]
const REST := 2.7
const CRY := {"claw": &"blade_swish", "rain": &"fire", "tails": &"drum_boom", "spirits": &"fire", "beam": &"thunder", "moon": &"cry_roar"}
## How long it stands after a blow.
const AFTER := {"claw": 0.5, "rain": 0.25, "tails": 0.35, "spirits": 0.4, "beam": 1.3, "moon": 1.25}
## Metres at the first rank and at the fifth: reach, and the width or radius.
const CLAW := [5.5, 7.0]
const TAILS := [6.4, 8.0]
const TAIL_WIDE := [1.5, 1.8]
const RAIN_R := [1.7, 2.0]
const RAIN_N := [7, 10]
const RAIN_OUT := 7.5
const BEAM := 12.0
const BEAM_WIDE := [2.4, 3.0]
const MOON := [10.0, 12.0]
const SPIRIT_REACH := 11.0
## Seconds between two drops of the rain, and a little spirit's run to its foe.
const RAIN_STEP := 0.1
const RUN := 0.55
## The leap: seconds in the air, how high (metres at the first rank), and the show of its nine
## tails before it fights.
const LEAP := 0.55
const LEAP_HIGH := 1.9
const SHOW := 1.25
## Seconds from a bite's start to its teeth.
const BITE_AT := 0.4
## How many AI foxes are drawn with more than the least.
const MAX_SHOWN := 2
const SHOWN := &"fox_summon_shown"

var body: Node3D
var visual: FoxSummonVisual
## Its summoner is on the enemy's side (SummonMob).
var hostile := false
var own := false
## How often it did each move, and what it dealt each foe of the whole (instance id -> share).
var done := {}
var dealt := {}

var _prey: Node3D
var _leap := {}
var _move := {}
var _snap := {}
var _rest := 0.0
var _next := 0
var _moon_done := false
var _art: Array = []
var _rng := RandomNumberGenerator.new()


static func is_fox(node: Variant) -> bool:
	return node != null and is_instance_valid(node) and ((node is Summon and (node as Summon).fox != null) or (node is SummonMob and (node as SummonMob).fox != null))


## How many of [param list] count towards the most a summoner keeps: the fox comes on top.
static func others(list: Array) -> int:
	return list.filter(func(s): return not is_fox(s)).size()


## Calls the fox of [param caster] out of its gate at [param from]; it lands at [param to]. An
## earlier one leaves. [param whole]: the skill's whole multiplier on one foe, all told.
static func call_fox(caster: Node3D, field: Node, skill: Dictionary, whole: float, from: Vector3, to: Vector3) -> Node3D:
	if caster is RemotePlayer:
		# Another real player's: seen here only. (The state frames carry no rank: a middling size.)
		return GhostFox.call_fox(caster as RemotePlayer, field, Summon.size_for_rank(3), from, to)
	var id := String(skill.get("id", ""))
	var list: Array = caster.get("_summons")
	for old in list.duplicate():
		if is_instance_valid(old) and is_fox(old):
			old.call("dismiss")
			list.erase(old)
	var spec := {"kind": KIND, "count": 1, "secs": SECS, "interval": 1.3}
	var node: Node3D
	if caster is Rival and (caster as Rival)._summons_are_enemies():
		var m := SummonMob.new()
		m.setup_summon(caster as Rival, id, spec, whole, 0, 1, (caster as Rival).skill_rank(skill))
		m.position = from
		node = m
	else:
		var rank := 1
		if caster is Hero:
			rank = maxi(1, Game.effective_rank(skill))
		elif caster is Companion:
			rank = (caster as Companion).skill_rank(skill)
		elif caster is Rival:
			rank = (caster as Rival).skill_rank(skill)
		var s := Summon.new()
		s.setup(caster, id, spec, whole, 0, 1, rank)
		node = s
	node.name = "SummonedNineTail"
	field.add_child(node, true)
	var mind: FoxSummon = node.get("fox")
	mind.arrive(from, to)
	list.append(node)
	return node


func _init(p_body: Node3D, p_visual: FoxSummonVisual) -> void:
	body = p_body
	visual = p_visual
	hostile = body is SummonMob
	own = body is Summon and (body as Summon).hero != null
	_rng.randomize()


# ---------------------------------------------------------------------------
# Its size
# ---------------------------------------------------------------------------

func size() -> float:
	return float(body.get("size_mult"))


## A measure given for the first rank and the fifth, at its own.
func _m(two: Array) -> float:
	return lerpf(float(two[0]), float(two[1]), clampf((size() - 1.0) / 0.5, 0.0, 1.0))


# ---------------------------------------------------------------------------
# Its coming and going
# ---------------------------------------------------------------------------

func arrive(from: Vector3, to: Vector3) -> void:
	_leap = {"from": from, "to": to, "age": 0.0, "landed": false}
	body.global_position = from
	_face_now(to - from)
	visual.leap(LEAP)
	_bar(false)
	if _tier() > 0:
		body.add_to_group(SHOWN)
	_draw(func(): FoxSummonFx.trail(_field(), visual, _tier()))


func arriving() -> bool:
	return not _leap.is_empty()


func busy() -> bool:
	return arriving() or not _move.is_empty()


## The move it is doing ("" none).
func move() -> String:
	return String(_move.get("kind", ""))


## The body leaves the field, or its time or its health ran out: nothing of it stays behind.
func stop() -> void:
	_cut()
	_leap = {}
	visual.position.y = 0.0


## It takes its leave ([param fell]: it was beaten). Returns the seconds this takes.
func leave(fell: bool) -> float:
	stop()
	_bar(false)
	var secs := visual.depart(fell)
	_draw(func(): FoxSummonFx.leave(_field(), visual, secs - FoxSummonVisual.BURN_SECS, _tier()))
	return secs


## One step of its life; true while it does something that holds the body (the leap, a move).
func tick(delta: float) -> bool:
	if arriving():
		_fly(delta)
		return true
	if not _move.is_empty():
		_act(delta)
		return true
	_rest -= delta
	if not _snap.is_empty():
		_close_jaws(delta)
	return false


func _fly(delta: float) -> void:
	_leap.age += delta
	var age := float(_leap.age)
	var k := clampf(age / LEAP, 0.0, 1.0)
	var from: Vector3 = _leap.from
	var to: Vector3 = _leap.to
	body.global_position = from.lerp(to, k)
	# Up out of the gate, over its summoner, and down with all its weight.
	visual.position.y = LEAP_HIGH * lerpf(1.0, size(), 0.3) * 4.0 * k * (1.0 - k) * (1.0 + 0.35 * (1.0 - k))
	if k >= 1.0 and not bool(_leap.landed):
		_leap.landed = true
		visual.position.y = 0.0
		visual.land(SHOW)
		_draw(func(): FoxSummonFx.landing(_field(), to, 7.0 * lerpf(1.0, size(), 0.5), _tier(), own))
		_sound(&"cry_roar", -5.0, 1.45)
	if age >= LEAP + SHOW:
		_leap = {}
		_rest = 0.35
		_bar(true)


# ---------------------------------------------------------------------------
# Its moves
# ---------------------------------------------------------------------------

## Starts the next move when it may and [param target] ([param dist] metres off, its body's edge)
## is near enough for it.
func try_move(target: Node3D, dist: float) -> bool:
	if busy() or _rest > 0.0 or not _may_fight() or not is_instance_valid(target):
		return false
	var left := float(body.get("life"))
	if _moon_done or left < 6.0:
		# Its last seconds are the moon's.
		return false
	var kind: String = ORDER[_next % ORDER.size()]
	if dist > _near(kind):
		return false
	_next += 1
	_begin(kind, target)
	return true


## The moon, once its time is nearly over and someone is left to strike.
func try_farewell() -> bool:
	if _moon_done or busy() or not _may_fight():
		return false
	if float(body.get("life")) > float(LEAD.moon) + float(AFTER.moon) + 0.1:
		return false
	_moon_done = true
	var foes := _foes_near(_m(MOON) * 0.92)
	if foes.is_empty():
		return false
	_begin("moon", foes[0])
	return true


## How near a foe must be for a move.
func _near(kind: String) -> float:
	match kind:
		"claw": return _m(CLAW) * 0.72
		"tails": return _m(TAILS) * 0.8
		"rain": return RAIN_OUT
		"beam": return BEAM * 0.8
	return SPIRIT_REACH * 0.9


func _begin(kind: String, target: Node3D) -> void:
	_prey = target
	var dir := _flat(target.global_position - body.global_position)
	dir = dir.normalized() if dir.length() > 0.05 else visual.global_basis.z.normalized()
	if kind == "moon" and own:
		# All round it: its own summoner sees its face under the moon, not its back.
		var eye := body.get_viewport().get_camera_3d()
		if eye != null and _flat(eye.global_position - body.global_position).length() > 0.5:
			dir = _flat(eye.global_position - body.global_position).normalized()
	var shapes := plan(kind, _foot(), dir, target)
	var lead := float(LEAD[kind])
	_snap = {}
	_move = {"kind": kind, "dir": dir, "lead": lead, "age": 0.0, "shapes": shapes, "next": 0, "hit": {}, "out": false,
		"ends": lead + FoxMoves.span(shapes) + float(AFTER[kind])}
	if kind == "spirits":
		_send(target)
	_face_now(dir)
	visual.move_windup(kind, lead)
	_draw(func(): _art.append_array(FoxSummonFx.windup(_field(), visual, kind, shapes, lead, _tier(), hostile)))
	if own:
		BattleVfx.floating_text(_field(), _foot() + Vector3.UP * (visual.height + 0.7) * size(), FoxMoves.title(kind), Color("ffb08a"), 0.9)
	_sound(&"star_charge", -9.0, 1.2)
	began.emit(kind)


func _act(delta: float) -> void:
	_move.age += delta
	var age := float(_move.age)
	var kind := String(_move.kind)
	if not _may_fight():
		_cut()
		visual.stop_move()
		return
	var lead := float(_move.lead)
	if age >= lead and not bool(_move.out):
		_move.out = true
		done[kind] = int(done.get(kind, 0)) + 1
		visual.move_release(kind, float(_move.ends) - lead - 0.2)
		_sound(CRY[kind], -4.0, 1.25)
	if kind == "spirits":
		_run(age)
	else:
		var shapes: Array = _move.shapes
		while int(_move.next) < shapes.size() and age >= lead + float(shapes[_move.next].at):
			var i := int(_move.next)
			_move.next = i + 1
			var shape: Dictionary = shapes[i]
			_draw(func():
				var node := FoxSummonFx.strike(_field(), visual, kind, shape, i, _tier(), own)
				if node != null:
					_art.append(node))
			_land(kind, shape)
			if _move.is_empty():
				return
	if age >= float(_move.ends):
		_move = {}
		_art.clear()
		_rest = REST


## The shapes of `kind` on the ground, in the fox's own metres (FoxMoves' at its size).
func plan(kind: String, at: Vector3, dir: Vector3, target: Node3D) -> Array:
	var out: Array = []
	match kind:
		"claw":
			out.append({"type": "fan", "c": at, "dir": dir, "r": _m(CLAW), "half": FoxMoves.CLAW_HALF + 0.12, "at": 0.0})
		"tails":
			for i in 9:
				out.append({"type": "line", "c": at, "dir": dir.rotated(Vector3.UP, (float(i) - 4.0) * TAU / 13.0), "len": _m(TAILS), "w": _m(TAIL_WIDE), "at": float(i) * FoxMoves.TAIL_STEP})
		"rain":
			var n := int(round(_m(RAIN_N)))
			var foes := _foes_near(RAIN_OUT + 2.0, target)
			for i in n:
				var spot := at + Vector3.BACK.rotated(Vector3.UP, _rng.randf() * TAU) * _rng.randf_range(2.5, RAIN_OUT)
				if i < foes.size():
					spot = foes[i].global_position
				out.append({"type": "circle", "c": Vector3(spot.x, at.y, spot.z), "r": _m(RAIN_R), "at": float(i) * RAIN_STEP})
		"beam":
			out.append({"type": "line", "c": at, "dir": dir, "len": BEAM, "w": _m(BEAM_WIDE), "at": 0.0})
		"moon":
			out.append({"type": "circle", "c": at, "r": _m(MOON), "at": 0.0})
		"spirits":
			out.append({"type": "circle", "c": at, "r": SPIRIT_REACH, "at": 0.0})
	return out


## A shape lands: everyone in it is struck, each foe once a move, twelve at most.
func _land(kind: String, shape: Dictionary) -> void:
	for foe in _foes_near(_reach_of(shape)):
		if FoxMoves.near(shape, foe.global_position, _girth(foe)):
			_strike(kind, foe)
		if _move.is_empty():
			return


func _strike(kind: String, foe: Node3D) -> void:
	var hit: Dictionary = _move.hit
	var id := foe.get_instance_id()
	if hit.has(id) or hit.size() >= MAX_FOES:
		return
	hit[id] = true
	hurt(foe, float(SHARE[kind]), kind)
	if kind == "tails" and not body is GhostFox and _valid(foe) and foe.has_method("apply_slow"):
		foe.call("apply_slow", float(ChaturSkillData.FX[&"summoner"][0].slow))


## Six little spirits, twelve foes at most: each spirit strikes one foe and bounds on to the next.
func _send(target: Node3D) -> void:
	var foes := _foes_near(SPIRIT_REACH, target)
	var runs: Array = []
	var lead := float(_move.lead)
	for i in maxi(FoxMoves.SPIRITS, foes.size()):
		if foes.is_empty() or i >= MAX_FOES:
			break
		var foe := foes[i % foes.size()]
		var second := i >= FoxMoves.SPIRITS
		var off := lead + 0.05 * float(i % FoxMoves.SPIRITS) + (RUN + 0.12 if second else 0.0)
		runs.append({"who": i % FoxMoves.SPIRITS, "at": off, "land": off + (RUN * 0.8 if second else RUN), "foe": foe, "to": foe.global_position, "hit": false})
	_move.runs = runs
	_move.ends = lead + RUN + 0.25 + (RUN + 0.12 if foes.size() > FoxMoves.SPIRITS else 0.0) + float(AFTER.spirits)


func _run(age: float) -> void:
	if bool(_move.out) and not _move.has("shown"):
		_move.shown = true
		var lead := float(_move.lead)
		# Their picture has its own clock: it starts now.
		var runs: Array = (_move.runs as Array).map(func(r: Dictionary): return {"who": r.who, "at": float(r.at) - lead, "land": float(r.land) - lead, "foe": r.foe, "to": r.to})
		_draw(func():
			var node := FoxSummonFx.spirits(_field(), visual, runs, _tier())
			if node != null:
				_art.append(node))
	for r: Dictionary in _move.runs:
		if bool(r.hit) or age < float(r.land):
			continue
		r.hit = true
		# (Untyped: a foe may be gone by now.)
		var foe: Variant = r.foe
		if not _valid(foe) or _flat((foe as Node3D).global_position - body.global_position).length() > SPIRIT_REACH + 8.0:
			continue
		var at: Vector3 = (foe as Node3D).global_position
		_draw(func(): FoxSummonFx.spirit_hit(_field(), at, _tier()))
		_strike("spirits", foe as Node3D)
		if _move.is_empty():
			return


## A move cut short: its wind-up's light goes with it.
func _cut() -> void:
	_move = {}
	_snap = {}
	_rest = maxf(_rest, 1.0)
	for node: Variant in _art:
		if node != null and is_instance_valid(node):
			(node as Node).queue_free()
	_art.clear()


## Stunned or thrown (an enemy's fox can be): what it was gathering is lost.
func interrupt() -> void:
	if _move.is_empty() or bool(_move.out):
		return
	_cut()
	visual.stop_move()


## A plain snap of the jaws between two moves.
func bite(foe: Node3D) -> void:
	visual.action("attack", 700)
	_snap = {"foe": foe, "left": BITE_AT}


func _close_jaws(delta: float) -> void:
	_snap.left -= delta
	if float(_snap.left) > 0.0:
		return
	# (Untyped: the foe may be gone by now.)
	var foe: Variant = _snap.foe
	_snap = {}
	if _may_fight() and _valid(foe) and _flat((foe as Node3D).global_position - body.global_position).length() <= 4.2 * size() + _girth(foe):
		_prey = foe
		hurt(foe, float(Summon.KINDS[KIND].hit_share), "bite")


# ---------------------------------------------------------------------------
# Whom it strikes, and how hard
# ---------------------------------------------------------------------------

## A blow of [param share] of the skill's whole multiplier on [param foe].
func hurt(foe: Node3D, share: float, kind: String) -> void:
	if not _valid(foe):
		return
	var id := foe.get_instance_id()
	dealt[id] = float(dealt.get(id, 0.0)) + share
	struck.emit(kind, foe, share)
	if body is GhostFox:
		return
	var of_bite := share / float(Summon.KINDS[KIND].hit_share)
	if hostile:
		var m := body as SummonMob
		m._deliver(foe, float(m.stats.atk) * m._atk_scale * of_bite * _rng.randf_range(0.92, 1.08))
	else:
		var s := body as Summon
		s._hit(foe as Mob, s._basic_raw() * of_bite * focus_on(foe))


## FOCUS for the monster it has its eyes on, 1 for the rest and for every player's body.
func focus_on(foe: Node) -> float:
	if not is_instance_valid(_prey) or foe != _prey or foe is Rival or foe is PvpProxy or foe is SummonMob:
		return 1.0
	return FOCUS


## What of its blows lands on [param foe]: another player takes the skill's PvP share (an AI
## summoner's is in its multiplier already: SkillLadder.share_of).
func share_on(foe: Node) -> float:
	var s := body as Summon
	if s == null or s.summoner is Rival:
		return 1.0
	return SkillLadder.share_on({SkillLadder.PVP_KEY: SkillLadder.pvp(&"summoner", SkillLadder.CHATUR)}, foe)


## Whom it may strike within [param reach] metres of it, [param first] first, then the nearest.
func _foes_near(reach: float, first: Node3D = null) -> Array[Node3D]:
	var rows: Array = []
	for foe: Node3D in _foes():
		var d := _flat(foe.global_position - body.global_position).length()
		if d <= reach + _girth(foe):
			rows.append([-1.0 if foe == first else d, foe])
	rows.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	var out: Array[Node3D] = []
	for row in rows:
		out.append(row[1])
	return out


## Its summoner's foes by its summoner's rules: the field's monsters and players on the other
## side, no gate that is not open to them yet, never the summoner's own people.
func _foes() -> Array:
	var who := summoner()
	return Kit.foes(who, not hostile) if who != null else []


func _valid(foe: Variant) -> bool:
	return foe != null and is_instance_valid(foe) and (foe as Node).is_inside_tree() and not (foe as Node).is_queued_for_deletion() and not foe.is_dead()


func summoner() -> Node3D:
	var who: Variant = body.get("caster" if hostile else "summoner")
	return who as Node3D if who != null and is_instance_valid(who) else null


## Its summoner still commands it here: not in a safe zone, no duel over.
func _may_fight() -> bool:
	var who := summoner()
	if who == null or not body.is_inside_tree() or body.is_dead():
		return false
	if who is Hero:
		return not (who as Hero).safe_zone
	return not (who is Companion and is_instance_valid((who as Companion).hero) and (who as Companion).hero.safe_zone)


static func _girth(foe: Node3D) -> float:
	return (foe as Mob).body_radius() if foe is Mob else 0.4


# ---------------------------------------------------------------------------
# Small things
# ---------------------------------------------------------------------------

func _field() -> Node3D:
	return body.get_parent() as Node3D


func _foot() -> Vector3:
	return body.global_position


static func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _reach_of(shape: Dictionary) -> float:
	var far := _flat((shape.c as Vector3) - body.global_position).length()
	return far + float(shape.get("r", shape.get("len", 0.0))) + 1.0


func _face_now(dir: Vector3) -> void:
	if _flat(dir).length() < 0.01:
		return
	var yaw := atan2(dir.x, dir.z)
	if hostile:
		var m := body as SummonMob
		m._yaw = yaw
		m.face_dir = _flat(dir).normalized()
		visual.rotation.y = yaw
	else:
		body.rotation.y = yaw


func _bar(on: bool) -> void:
	if body is Summon:
		(body as Summon)._bar.visible = on


func _tier() -> int:
	if own:
		return 2 if VfxBudget.quality() > 0 and MemoryGuard.pressure == 0 else 1
	if VfxBudget.quality() == 0:
		return 0 if body.is_inside_tree() and body.get_tree().get_nodes_in_group(SHOWN).size() >= MAX_SHOWN and not body.is_in_group(SHOWN) else 1
	return 1 if body.is_in_group(SHOWN) or (body.is_inside_tree() and body.get_tree().get_nodes_in_group(SHOWN).size() < MAX_SHOWN) else 0


## The hero's own fox draws in the hero's room of the budget.
func _draw(fn: Callable) -> void:
	if own:
		VfxBudget.hero_begin()
	fn.call()
	if own:
		VfxBudget.hero_end()


func _sound(id: StringName, db: float, pitch: float) -> void:
	if not AudioManager.has_sound(id):
		return
	if own:
		AudioManager.play_sfx(id, db, 0.05, pitch)
	else:
		AudioManager.play_sfx_at(body.global_position, id, db - 6.0)
