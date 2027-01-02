extends "res://combat/chatur_ult/_chatur_ult.gd"
## ฝูงนกล่าเหยื่อ (the Archer's จตุรเทพ skill): one arrow is shot straight up and opens into a
## flock of forty birds of light (_spirit_flock.gd). They wheel once as one body, then hunt by
## themselves for six seconds while the archer walks and fights on (lead: the cast lets go of
## it as the arrow leaves the string). Each foe is struck PECKS times, a second apart, every
## foe at its own moment (_at), so there is always a bird on somebody and the numbers never
## fall in one heap; then the flock gathers into one great hawk that stoops on the pack: the
## last and biggest blow.
##
## At most ChaturSkillData.MAX_FOES foes in one cast, each in a place of its own (_foes): those
## chosen at the release, and into a place left empty (nobody there, or fallen before a bird
## touched it) whoever comes within the archer's reach. A newcomer takes what is left of the
## six and the hawk, so nobody ever takes more than the whole.

const Bird := preload("res://combat/chatur_ult/_spirit_bird.gd")
const Flock := preload("res://combat/chatur_ult/_spirit_flock.gd")

const PECKS := 6
## The strikes of one round fall one foe after another within this many seconds.
const SPREAD := 0.86
const OPENS := 0.46
## The flock leaves the hunt, is the hawk, and strikes (its last beat).
const GATHER := 1.4
const WHOLE := 0.86
## A foe that got this far from the archer is let go.
const LEASH := 26.0

var _flock: Node3D
var _called := PackedInt32Array()
var _pecked := PackedInt32Array()
var _last_cry := 0.0
var _gathered := false
var _cries := 0


## The archer is free as soon as the arrow has left the string.
static func lead(_skill: Dictionary) -> float:
	return 0.15


static func warm(slicer: SceneTree = null) -> void:
	await Flock.warm(slicer)
	for side: float in [-1.0, 1.0]:
		Bird.limb(side)
		await FrameSlicer.pace(slicer)


func _process(delta: float) -> void:
	if not gone:
		_hunt(clock + delta)
	super(delta)
	if not gone and is_instance_valid(_flock):
		_flock.home = _flock.home.lerp(_ground(), 1.0 - exp(-1.6 * delta))
		if _gathered:
			_flock.aim(_heart())
		_flock.advance(clock, delta)


func _end() -> void:
	var early := not finished
	super()
	if is_instance_valid(_flock):
		if clock < ChaturSkillData.ends_at(cls) + linger():
			_flock.leave()
		else:
			_flock.queue_free()
	if early and own and is_instance_valid(caster):
		SkillFeel.held_over(caster)


## The places, and their pecks: made at the first look.
func _ready_places() -> void:
	_foes.resize(ChaturSkillData.MAX_FOES)
	_called.resize(_foes.size())
	_pecked.resize(_foes.size())


## When the bird(s) of round [param round_] strike the foe in place [param slot].
static func _at(slot: int, round_: int) -> float:
	return float(ChaturSkillData.BEATS[&"archer"][round_][0]) + SPREAD * fposmod(float(slot) * 0.6180340, 1.0)


func _hunt(now: float) -> void:
	if finished or not Kit.caster_ok(caster, _field, _zone):
		return
	if _pecked.is_empty():
		_ready_places()
	for slot in _foes.size():
		while _called[slot] < PECKS and now >= _at(slot, _called[slot]) - Flock.STOOP:
			_call(slot, _at(slot, _called[slot]))
			_called[slot] += 1
		while _pecked[slot] < PECKS and now >= _at(slot, _pecked[slot]):
			var foe := _in_place(slot)
			if foe:
				_peck(foe, _pecked[slot])
			_pecked[slot] += 1
	var last := float(_beats.back()[0])
	if not _gathered and now >= last - GATHER:
		_gathered = true
		if is_instance_valid(_flock):
			_flock.gather(last - WHOLE, last, _heart())
	if _cries == 0 and now >= OPENS:
		_cries = 1
		if shown:
			Kit.sound(own, mid, &"wing_flock", -4.0)
	if _cries == 1 and now >= last - WHOLE:
		_cries = 2
		if shown:
			Kit.sound(own, _heart(), &"hawk_cry", -1.0)


## The foe in this place; a fallen one's place goes to a newcomer, while fewer than MAX_FOES
## have been struck.
func _in_place(slot: int) -> Node3D:
	var here := _flat_at(caster)
	var foe: Variant = _foes[slot]
	if Kit.valid(caster, by_hero, foe) and _flat_at(foe).distance_to(here) <= LEASH:
		return foe
	_foes[slot] = null
	var taken := dealt.size()
	for other: Variant in _foes:
		if Kit.valid(caster, by_hero, other) and not dealt.has((other as Node3D).get_instance_id()):
			taken += 1
	if taken >= ChaturSkillData.MAX_FOES:
		return null
	var best: Node3D = null
	var near := INF
	for node: Node3D in Kit.foes(caster, by_hero):
		var d := Kit.flat(node.global_position - here).length() - Kit.body(node)
		if d <= ChaturSkillData.REACH and d < near and not node in _foes and not dealt.has(node.get_instance_id()):
			best = node
			near = d
	if best:
		_foes[slot] = best
		marked.append(best.get_instance_id())
	return best


static func _flat_at(node: Node3D) -> Vector3:
	return Kit.flat(node.global_position)


## One bird's strike: light (no hit-stop, no throw, one total for all of them at the end).
func _peck(foe: Node3D, round_: int) -> void:
	var share := float(_beats[round_][1])
	var key := foe.get_instance_id()
	dealt[key] = float(dealt.get(key, 0.0)) + share
	var blow := Kit.strike(skill, _fx(int(_beats[round_][2])))
	blow[ParasolBeam.TICK_KEY] = true
	blow["number_size"] = 0.62
	Kit.deal(caster, by_hero, foe, total_mult * share, c_main, blow)
	if clock - _last_cry > 0.16:
		_last_cry = clock
		Kit.sound(own, foe.global_position, &"blade_swish", -15.0)


## Sends birds to a blow that lands [param at]: more of them to each foe, the fewer there are.
func _call(slot: int, at: float) -> void:
	var foe := _in_place(slot)
	if not is_instance_valid(_flock):
		return
	var live := maxi(live_foes().size(), 1)
	if foe:
		_flock.strike(foe, Vector3.ZERO, at, clampi(roundi(14.0 / live), 1, 6))
		# With few foes about, more birds pass between the blows.
		if live <= 3:
			_flock.strike(foe, Vector3.ZERO, at + 0.5, 6 - live)
	elif live_foes().is_empty() and slot < 3:
		# Nobody to hunt: they sweep the ground round the archer.
		var a := float(slot) * 2.1 + at
		_flock.strike(null, _ground() + Vector3(sin(a), 0, cos(a)) * 3.5 + Vector3.UP * 0.8, at, 4)


## The hawk strikes them all (the pecks have their own moments: _hunt).
func struck(_index: int, live: Array[Node3D]) -> Array[Node3D]:
	if own:
		SkillFeel.held_into(caster, String(skill.get("id", "")))
	return live


## Its foes still standing and still about.
func live_foes() -> Array[Node3D]:
	if not is_instance_valid(caster):
		return []
	var here := _flat_at(caster)
	return super().filter(func(foe: Node3D) -> bool: return _flat_at(foe).distance_to(here) <= LEASH)


## (The rounds have no blow, no picture and no boom of their own.)
func _wave(_index: int) -> void:
	pass


func linger() -> float:
	return 1.9


## The middle of the hunt: the flock wheels over it. With nobody about, over the archer.
func _ground() -> Vector3:
	var live := live_foes()
	if live.is_empty():
		return _flat_at(caster) if is_instance_valid(caster) else mid
	var sum := Vector3.ZERO
	for foe in live:
		sum += foot(foe)
	return sum / float(live.size())


## Where the hawk strikes: the foe nearest the middle of the pack.
func _heart() -> Vector3:
	var at := _ground()
	var best := at
	var near := INF
	for foe in live_foes():
		var d := foot(foe).distance_to(at)
		if d < near:
			near = d
			best = foot(foe)
	return best


# ---------------------------------------------------------------------------
# The picture
# ---------------------------------------------------------------------------

func stage_open() -> void:
	if not is_instance_valid(_field) or not _field is Node3D:
		return
	_flock = Flock.loose(_field as Node3D, mid.lerp(_ground(), 0.6), mid + Vector3.UP * (Flock.BOW + Flock.NOCKED), cam_dir, OPENS, own and not K.lean())
	_flock.next_prey = _another
	Kit.sound(own, _flock._from, &"hawk_cry", -4.0)
	var g := root(mid, 1.2, "FlockLoosed")
	if g:
		var up: Vector3 = _flock._apex - mid
		# The string's crack, the streak up, the point of light it leaves there.
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.7, "gain": 0.8}), Vector3.UP * 0.1, Vector3.ONE * 3.2, K.FLAT, 0.0, 0.5, {"fin": 0.01, "fout": 0.2})
		g.add(K.mesh("column"), K.VEIL, CORE.merged({"mode": 3, "p1": 5.0, "p2": 0.6, "gain": 0.7}), Vector3.UP * Flock.BOW, Vector3(0.16, up.y - Flock.BOW, 0.16), Vector3.ZERO, 0.0, 0.5, {"fin": 0.02, "fout": 0.35})
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.5}), up, Vector3.ONE * 3.4, Vector3.ZERO, OPENS - 0.24, 0.6, {"grow": 0.2, "from": 0.1, "fin": 0.02, "fout": 0.3})


## A new foe for a bird whose own has fallen.
func _another(near: Vector3) -> Node3D:
	var best: Node3D = null
	var least := INF
	for foe in live_foes():
		var d := foe.global_position.distance_to(near)
		if d < least:
			least = d
			best = foe
	return best


func stage_beat(_index: int, live: Array[Node3D]) -> void:
	if not is_instance_valid(_flock):
		return
	var at := _flock._hawk_to as Vector3
	var reach := ChaturSkillData.REACH
	# Its claws in every foe, a ring of feather ends running out over the ground.
	for foe in live:
		_flock.mark(Kit.hit_point(foe), 1.3, 0.5)
	var g := root(at, 1.1, "HawkLands")
	if g:
		g.add(Flock._quad(), Flock.FX, {"mode": 5}, Vector3.UP * 0.09, Vector3.ONE * reach, Vector3.ZERO, 0.0, 0.95, {"fin": 0.01, "fout": 0.1, "spin": Vector3(0, 0.35, 0)})
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.1, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.5, 0.1)
