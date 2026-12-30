extends "res://combat/chatur_ult/_chatur_ult.gd"
## The Mechanic: ป้อมปราการเดินได้. Out of the plan of light a four-legged brass citadel builds
## itself round him (its steam bursts over everyone near), he walks it about from its top for
## ten seconds while its guns pick their own marks, then it rears up, stamps and fires every
## gun at once, and falls apart into gears. WalkingFort is the fortress and what it guards;
## this node is its blows (ChaturSkillData.BEATS) and the smoke and shot round them.
## Unlike the others' its foes are whoever is in reach at each blow, those struck before first.

const Sculpt := preload("res://combat/chatur_ult/_fort_sculpt.gd")
const Fx := preload("res://combat/chatur_ult/_fort_fx.gd")
const BRASS := {"c_core": Color("fff6d8"), "c_mid": Color("ffbe45"), "c_edge": Color("b0601a")}
const FLAME := {"c_core": Color("fff0a8"), "c_mid": Color("ff8a1e"), "c_edge": Color("b83208")}
const STEAMY := {"c_core": Color("ffffff"), "c_mid": Color("e8f1f6"), "c_edge": Color("8fa3b4")}
## A broadside's first shell leaves so long before its beat.
const LEAD_IN := 0.62
const BLAST := 0
const STAMP := 6
const SALVO := 7
## Rearing up, and the stamp's fall, before the stamp's beat.
const REAR := 0.75
const DROP := 0.14
## It falls apart so long after the salvo.
const APART := 0.45

## Another player's, seen here only: it strikes nobody (their own game does).
var cosmetic := false
var form: WalkingFort
var _laid := 0
var _marks: Array[Node3D] = [null, null, null, null]
var _stage := 0


static func warm() -> void:
	Sculpt.body()
	Sculpt.blueprint()
	Fx.warm()


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	super._begin(who, data, aim, target, hero_side, mult)
	form = WalkingFort.begin(who, shown)
	form.tree_exiting.connect(func(): form = null)
	if shown:
		_drums(-0.4)


func begin_ghost(body: RemotePlayer, data: Dictionary) -> void:
	cosmetic = true
	_begin(body, data, body.global_position, null, true, 0.0)


func _blow(foe: Node3D, share: float, fx: Dictionary) -> void:
	if not cosmetic:
		super._blow(foe, share, fx)


## Whoever is in reach now: the ones it has struck before first, then the nearest.
func live_foes() -> Array[Node3D]:
	var out: Array[Node3D] = []
	if not is_instance_valid(caster) or not caster.is_inside_tree():
		return out
	var from := Kit.flat(caster.global_position)
	var near: Array = []
	for foe: Node3D in (WalkingFort.ghost_foes(caster) if cosmetic else Kit.foes(caster, by_hero)):
		var d := Kit.flat(foe.global_position - from).length()
		if d <= ChaturSkillData.REACH + Kit.body(foe):
			near.append([d - (100.0 if dealt.has(foe.get_instance_id()) else 0.0), foe])
	near.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for pair in near.slice(0, ChaturSkillData.MAX_FOES):
		out.append(pair[1])
	return out


func linger() -> float:
	return APART + 1.3


func _process(delta: float) -> void:
	super._process(delta)
	if gone:
		return
	mid = Kit.flat(caster.global_position)
	if form == null:
		return
	if clock >= float(_beats[SALVO][0]) + APART and form.folding < 0.0:
		form.finish()
		if shown:
			_drums(1.0)
			Kit.with_room(own, _draw_apart)
	if not shown or form == null or form.rig == null:
		return
	# The side guns keep their marks laid between the broadsides.
	if _laid + 1 < STAMP and clock >= float(_beats[_laid + 1][0]) - LEAD_IN:
		_laid += 1
		_broadside(_laid)
	if clock > WalkingFort.BUILT and clock < WalkingFort.HALT + 0.3:
		for i in 4:
			var foe: Variant = _marks[i]
			if foe != null and is_instance_valid(foe) and Kit.valid(caster, by_hero, foe):
				form.rig.lay(i, Kit.hit_point(foe as Node3D))
			else:
				form.rig.level(i)
	_rear_up()


## Up on the hind legs, down with all the weight; then every gun levels out.
func _rear_up() -> void:
	var at := float(_beats[STAMP][0])
	var rig := form.rig
	if clock < at - REAR:
		return
	if _stage == 0:
		_stage = 1
		_act("2H_Melee_Attack_Chop", REAR)
		Kit.sound(own, mid, SkillSound._or(&"mech_engine", &"skill_start"), -5.0)
		for side in [-1.0, 1.0]:
			form.fx.puff(Fx.STEAM, rig.stack(side), 1.1, 0.9)
	rig.rear = smoothstep(at - REAR, at - REAR + 0.45, clock) if clock < at - DROP else 1.0 - pow(clampf((clock - at + DROP) / DROP, 0.0, 1.0), 2.0)
	if clock >= at and _stage == 1:
		_stage = 2
		for i in 5:
			rig.level(i)
	if clock >= float(_beats[SALVO][0]) - 0.16 and _stage == 2:
		_stage = 3
		_salvo_shells()


## The commander's own gesture, fitted to `seconds`.
func _act(clip: String, seconds: float) -> void:
	var v := form.visual()
	if v != null and v.has_clip(clip):
		v.action(clip, clampf(v.anim.get_animation(clip).length / maxf(seconds, 0.1), 0.6, 2.0))


# ---------------------------------------------------------------------------
# The blows, drawn
# ---------------------------------------------------------------------------

func stage_beat(index: int, live: Array[Node3D]) -> void:
	if form == null or form.rig == null:
		return
	match index:
		BLAST:
			_draw_built(live)
		STAMP:
			_draw_stamp(live)
		SALVO:
			_draw_salvo(live)
		_:
			pass


## Whom the guns shoot at now: every foe the coming blow will strike, dealt out to the four
## side guns by the side they stand on.
func _broadside(index: int) -> void:
	var live := live_foes()
	if live.is_empty():
		_marks = [null, null, null, null]
		return
	var rig := form.rig
	var most := 4 if K.lean() or not own else ChaturSkillData.MAX_FOES
	var beat := float(_beats[index][0]) - clock
	var load := [0, 0, 0, 0]
	_marks = [null, null, null, null]
	for k in mini(live.size(), most):
		var foe := live[k]
		var best := 0
		var score := -1.0e9
		for i in 4:
			var out := Kit.flat(rig.pivot(i) - caster.global_position).normalized()
			var way := Kit.flat(foe.global_position - caster.global_position).normalized()
			var s := out.dot(way) - 0.8 * float(load[i])
			if s > score:
				score = s
				best = i
		if _marks[best] == null:
			_marks[best] = foe
		_shot(best, foe, 0.14 + 0.13 * float(load[best]) + 0.045 * float(best), beat, 0.15, 1.0)
		load[best] += 1
	# A gun with nothing of its own joins the nearest mark's.
	for i in 4:
		if _marks[i] == null:
			_marks[i] = live[i % live.size()]
			if live.size() < 4 and not K.lean():
				_shot(i, _marks[i], 0.16 + 0.06 * float(i), beat, 0.15, 0.8)
	Kit.sound(own, mid, SkillSound._or(&"mech_cannon", &"hit_special"), -5.0)


## One shell: gun `i` kicks after `delay`, the shell falls on `foe` when the blow lands.
func _shot(i: int, foe: Node3D, delay: float, beat: float, size: float, burst: float) -> void:
	var fx := form.fx
	var me: WeakRef = weakref(self)
	var mark: WeakRef = weakref(foe)
	var to := Kit.hit_point(foe)
	get_tree().create_timer(delay).timeout.connect(func():
		var ult: Variant = me.get_ref()
		if ult == null or ult.gone or ult.form == null or ult.form.rig == null:
			return
		var rig: Node3D = ult.form.rig
		rig.shoot(i)
		fx.puff(Fx.FLASH, rig.muzzle(i), 0.85, 0.12)
		fx.puff(Fx.STEAM, rig.muzzle(i), 0.42, 0.5, 0.04)
		var at: Variant = mark.get_ref()
		var spot := Kit.hit_point(at as Node3D) if at != null and is_instance_valid(at) else to
		fx.shell(rig.muzzle.bind(i), spot, maxf(beat - delay, 0.1), 0.0, size, func():
			if is_instance_valid(fx):
				fx.puff(Fx.FIRE, spot, 1.15 * burst, 0.5)
				fx.puff(Fx.DUST, Vector3(spot.x, 0.25 + to.y * 0.1, spot.z), 0.8 * burst, 0.6, 0.05))
	, CONNECT_ONE_SHOT)


## Built: the boiler lights, steam bursts out all round and rolls over the field.
func _draw_built(live: Array[Node3D]) -> void:
	var fx := form.fx
	var at := caster.global_position
	form.rig.shove(1.6)
	var g := root(at, 1.2, "FortBuilt")
	if g:
		g.add(K.mesh("quad"), K.VEIL, STEAMY.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * 0.14, Vector3.ONE * ChaturSkillData.REACH * 0.8, K.FLAT, 0.0, 0.6, {"fin": 0.01, "fout": 0.25})
	var n := 6 if K.lean() or not own else 12
	for i in n:
		var a := TAU * (float(i) + 0.3) / float(n)
		fx.puff(Fx.STEAM, at + Vector3(sin(a) * 2.7, 0.9, cos(a) * 2.7), 1.25, 0.75 + 0.2 * K.rand(float(i)), 0.02 * float(i % 4))
	for side in [-1.0, 1.0]:
		fx.puff(Fx.STEAM, form.rig.stack(side), 1.2, 1.0)
	for foe in live:
		fx.puff(Fx.STEAM, Kit.hit_point(foe), 0.8, 0.45, 0.12)
	Kit.sound(own, at, SkillSound._or(&"mech_steam", &"skill_start"), -3.0)


func _draw_stamp(live: Array[Node3D]) -> void:
	var fx := form.fx
	var at := caster.global_position
	form.rig.shove(4.2, 0.6)
	var reach := ChaturSkillData.REACH
	var g := root(at, 2.4, "FortStamp")
	if g:
		g.add(K.mesh("quad"), K.VEIL, BRASS.merged({"mode": 1, "p1": 0.8, "p2": 0.4, "gain": 0.8}), Vector3.UP * 0.16, Vector3.ONE * reach, K.FLAT, 0.0, 0.55, {"fin": 0.01, "fout": 0.2})
	fx.crater(at)
	var n := 8 if K.lean() or not own else 16
	for i in n:
		var a := TAU * float(i) / float(n)
		var r := 3.3 if i % 2 == 0 else 5.4
		fx.puff(Fx.DUST, at + Vector3(sin(a) * r, 0.35, cos(a) * r), 1.25 if i % 2 == 0 else 1.0, 0.8, 0.0 if i % 2 == 0 else 0.07)
	for foe in live:
		fx.puff(Fx.DUST, foe.global_position + Vector3.UP * 0.2, 0.8, 0.5, 0.05)
		# Common monsters are thrown up; what holds its ground (SkillFeel.resists) does.
		if by_hero and not cosmetic and foe is Mob and not SkillFeel.resists(foe as Mob):
			SkillFeel.launch(caster, foe as Mob, Kit.flat(foe.global_position - at).normalized(), 0.85, false)
	Kit.sound(own, at, SkillSound._or(&"mech_bomb", &"hit_physical"), -1.0)
	_shake(0.7, 0.35)


## The broadside leaves just before its beat, so that it lands on it.
func _salvo_shells() -> void:
	var live := live_foes()
	var rig := form.rig
	var fx := form.fx
	for i in 5:
		rig.shoot(i)
		fx.puff(Fx.FLASH, rig.muzzle(i), 1.9 if i == 4 else 1.35, 0.17)
		fx.puff(Fx.STEAM, rig.muzzle(i), 0.9, 0.7, 0.06)
	for k in mini(live.size(), 6 if K.lean() or not own else ChaturSkillData.MAX_FOES):
		fx.shell(rig.muzzle.bind(4 if k == 0 else k % 4), Kit.hit_point(live[k]), 0.15, 0.0, 0.26 if k == 0 else 0.19)
	_act("1H_Melee_Attack_Chop", 0.5)
	Kit.sound(own, mid, SkillSound._or(&"mech_cannon", &"hit_special"), 0.0)


## Every gun at once: a ring of fire and brass rolls out, each foe under its own burst.
func _draw_salvo(live: Array[Node3D]) -> void:
	var fx := form.fx
	var at := caster.global_position
	var reach := ChaturSkillData.REACH
	form.rig.shove(2.2)
	var g := root(at, 1.8, "FortSalvo")
	if g:
		# A wall of flame runs out over the ground, brass gears rolling with it.
		g.add(K.mesh("column"), K.VEIL, FLAME.merged({"mode": 14, "p1": 3.4, "p2": 5.0, "gain": 1.0}), Vector3.UP * 0.1, Vector3(reach * 0.96, 1.9, reach * 0.96), Vector3.ZERO, 0.0, 0.7,
			{"grow": 0.5, "from": 0.24, "fin": 0.01, "fout": 0.25})
		g.add(K.mesh("quad"), K.VEIL, FLAME.merged({"mode": 1, "p1": 1.2, "p2": 0.5, "gain": 0.8}), Vector3.UP * 0.16, Vector3.ONE * reach * 1.05, K.FLAT, 0.0, 0.7, {"fin": 0.01, "fout": 0.3})
	var n := 7 if K.lean() or not own else 14
	for i in n:
		var a := TAU * (float(i) + 0.3 * K.rand(float(i))) / float(n)
		var way := Vector3(sin(a), 0, cos(a))
		fx.cog(at + way * 2.4, way * (11.0 + 3.0 * K.rand(float(i) + 4.0)) + Vector3.UP * (3.0 + 2.0 * K.rand(float(i) + 8.0)), 0.75 + 0.45 * K.rand(float(i) + 2.0), 0.95)
	for foe in live:
		fx.puff(Fx.FIRE, Kit.hit_point(foe), 1.7, 0.65)
		fx.puff(Fx.GLINT, Kit.hit_point(foe) + Vector3.UP * 0.5, 1.6, 0.4, 0.06)
	Kit.sound(own, at, SkillSound._or(&"mech_bomb", &"hit_special"), 0.0)
	_shake(1.0, 0.5)


## Falling apart: a last breath of steam where the hull stood.
func _draw_apart() -> void:
	var at := caster.global_position
	var n := 5 if K.lean() or not own else 9
	for i in n:
		var a := TAU * float(i) / float(n)
		form.fx.puff(Fx.STEAM, at + Vector3(sin(a) * 1.2, 1.2 + 1.8 * K.rand(float(i) + 2.0), cos(a) * 1.2), 1.0, 0.7, 0.03 * float(i % 3))
		form.fx.puff(Fx.GLINT, at + Vector3(sin(a + 0.4) * 2.4, 1.4 + 2.6 * K.rand(float(i) + 6.0), cos(a + 0.4) * 2.4), 0.8, 0.45, 0.05 * float(i))
		var way := Vector3(sin(a + 0.8), 0, cos(a + 0.8))
		form.fx.cog(at + way + Vector3.UP * 0.05, way * (3.0 + 2.5 * K.rand(float(i))) + Vector3.UP * (6.0 + 3.0 * K.rand(float(i) + 1.0)), 0.5 + 0.35 * K.rand(float(i) + 3.0), 1.15)
	form.fx.puff(Fx.DUST, at + Vector3.UP * 0.2, 1.3, 0.6, 0.45)


func _shake(amount: float, seconds: float) -> void:
	if not own:
		return
	var cam := SkillFeel._camera(caster)
	if cam:
		cam.feel_shake(Vector3(0.15, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET * amount, seconds, 0.12 * amount)


## The knocks of the parts locking on (or coming off): a few, each a little lower.
func _drums(way: float) -> void:
	if way > 0.0:
		Kit.sound(own, mid, SkillSound._or(&"mech_clank", &"hit_physical"), -4.0)
		return
	for at: float in [0.14, 0.32, 0.5, 0.66, 0.82, 0.98, 1.1]:
		get_tree().create_timer(at).timeout.connect(_clank.bind(1.25 - at * 0.45), CONNECT_ONE_SHOT)


func _clank(pitch: float) -> void:
	if gone or not is_instance_valid(caster):
		return
	var id := SkillSound._or(&"mech_clank", &"hit_physical")
	if own:
		AudioManager.play_sfx(id, -8.0, 0.05, pitch)
	else:
		AudioManager.play_sfx_at(caster.global_position, id, -12.0, pitch)


func _end() -> void:
	if form != null and is_instance_valid(form):
		form.stop()
	form = null
	super._end()
