extends "res://combat/chatur_ult/_chatur_ult.gd"
## มังกรขดพิทักษ์ (the Defender's Chatur skill): a jade and gold dragon breaks out of the
## planted shield and lies in two coils round the team (CoilWard has the protection's rules).
##
##   0 .. WALL       the wall: scales up, a dome of jade plates; blows spark off it
##   .. SECS         the guard: it goes with the caster, slim, low and half seen through; a
##                   small shield circles everyone it guards; it bites whoever strikes them
##   then            it rears, uncoils in one sweep round the field (blow 0), climbs and comes
##                   down on its forehead where most foes stand (blow 1), and turns to light
##
## The spine is bent here every frame (_coil_path.gd), the dragon drawn by _coil_dragon.gd.
## Beyond MAX_AI_SHOWN AI casts at once only the small shields are drawn; the rules hold.

const Dragon := preload("res://combat/chatur_ult/_coil_dragon.gd")
const Path := preload("res://combat/chatur_ult/_coil_path.gd")
const DOME := preload("res://shaders/chatur_coil_dome.gdshader")

## A bite: its share of the whole, how long between two, and how far from the coil's middle.
const BITE := 0.012
const BITE_EVERY := 1.8
const BITE_REACH := 11.0
const BITE_SNAP := 0.34
const BITE_TIME := 0.68
const BITES_FROM := 2.0
## The body in the guard: how thick, how solid, and how solid towards the camera.
const SLIM := 0.6
const SOLID := 0.66
const SOLID_NEAR := 0.34
const DOME_R := 7.6
const DOME_H := 6.0
const FADE := 0.6
const MAX_ORBIT := 24

var ward: CoilWard
var bites := 0
## Instance id -> the share its bites took (the end's blows are in `dealt`).
var bitten := {}
var center := Vector3.ZERO

var _dragon: Node3D
var _dome: MeshInstance3D
var _dome_mat: ShaderMaterial
var _orbit: MultiMeshInstance3D
var _path := Path.new()
var _slow_center := Vector3.ZERO
var _head := 0.0
var _home := 0.0
var _look := 0.0
var _jaw := 0.0
var _lift := 0.0
var _wave_from := 0.0
var _hits: Array[Vector4] = []
var _hit_next := 0
var _attackers := {}
var _bite := {}
var _bite_at := BITES_FROM
var _released := false
var _reared := false
var _left := false
var _dying := -1.0
var _goal := Vector3.ZERO
var _rear_from := Vector3.ZERO
var _guarded: Array[Node3D] = []
var _count_in := 0.0
var _blow_in := 0.0


static func warm(slicer: SceneTree = null) -> void:
	await Dragon.warm(slicer)


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	ward = CoilWard.picture(self, who) if cosmetic else CoilWard.raise(self, who, hero_side, String(data.get("name", "")))
	ward.on_blow = _on_blow
	center = Kit.flat(who.global_position)
	_slow_center = center
	super(who, data, aim, target, hero_side, mult)
	_guarded = ward.guarded()
	if own or cosmetic or VfxBudget.quality() > 0:
		Kit.with_room(own, _open_orbit)


## Once the last blow has fallen the dragon still turns to light.
func linger() -> float:
	return Path.GONE - Path.STRIKE + 0.05


# ---------------------------------------------------------------------------
# The clock
# ---------------------------------------------------------------------------

func _process(delta: float) -> void:
	if _dying >= 0.0:
		_die_away(delta)
		return
	if not gone and not _released and clock + delta >= CoilWard.SECS:
		_release()
	super(delta)
	if gone or not is_inside_tree():
		return
	ward.tick(delta)
	_follow(delta)
	if cosmetic:
		_guess_blows(delta)
	_think_bite(delta)
	if is_instance_valid(_dragon):
		_bend(delta)
	_draw_dome(delta)
	_draw_orbit(delta)


## The guard is over: whom the end strikes is settled now, round where the caster stands.
func _release() -> void:
	_released = true
	_bite = {}
	mid = Kit.flat(caster.global_position) if is_instance_valid(caster) else center
	_foes.clear()
	if is_instance_valid(caster) and caster.is_inside_tree():
		_foes = pick_foes(caster, by_hero, null, mid)
	_goal = _thickest()
	if shown:
		_voice(&"cry_roar", -3.0, 0.72)


## Where most of the foes stand (a boss counts for more), in the world.
func _thickest() -> Vector3:
	var best := mid - cam_dir * 3.0
	var most := 0.0
	for foe in _foes:
		var here := foot(foe)
		var n := 0.0
		for other in _foes:
			if foot(other).distance_to(here) < 3.5:
				n += 3.0 if other is Mob and (other as Mob).is_boss else 1.0
		if n > most:
			most = n
			best = here
	return best


func _end() -> void:
	if ward:
		ward.end()
	# Cut short (its caster fell): it lets go and turns to light, unless the field is gone too.
	if not gone and _dying < 0.0 and is_inside_tree() and is_instance_valid(_dragon) and Game.current_zone == _zone and clock < ChaturSkillData.ends_at(cls) + linger() - 0.1:
		_dying = 0.0
		finished = true
		remove_from_group(GROUP)
		return
	super()


func _exit_tree() -> void:
	if ward:
		ward.end()
	super()


func _die_away(delta: float) -> void:
	_dying += delta
	var k := _dying / FADE
	if k >= 1.0 or not is_instance_valid(_dragon):
		gone = true
		queue_free()
		return
	if is_instance_valid(_orbit):
		_orbit.visible = false
	_draw_dome(delta)
	if is_instance_valid(_dome_mat):
		_dome_mat.set_shader_parameter("gone", maxf(k, _dome_gone()))
	clock += delta
	_paint(_thick(), k)


# ---------------------------------------------------------------------------
# Drawn
# ---------------------------------------------------------------------------

func stage_open() -> void:
	var angle := atan2(cam_dir.x, cam_dir.z)
	_home = angle - 2.0
	_head = _home
	_dragon = Dragon.call_up(self, own and not K.lean())
	_dragon.global_position = center
	var from := Kit.facing(caster) * 1.1 + Vector3.UP * 1.2
	_path.plan_arrival(from, _head)
	_dome = MeshInstance3D.new()
	_dome.name = "CoilDome"
	_dome.mesh = Dragon.dome_mesh()
	_dome_mat = ShaderMaterial.new()
	_dome_mat.shader = DOME
	_dome_mat.set_shader_parameter("rise", 0.0)
	_dome.material_override = _dome_mat
	_dome.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_dome.scale = Vector3(DOME_R, DOME_H, DOME_R)
	_dome.visible = false
	add_child(_dome)
	VfxBudget.track_decoration(_dome)
	for i in 6:
		_hits.append(Vector4(0, 1, 0, 9.0))
	# The shield breaks: scales fly, two rings run out.
	var g := root(center, 1.3, "Break")
	if g:
		var xforms := []
		var customs := []
		var n := 10 if K.lean() else 20
		for i in n:
			var out := Vector3(cos(TAU * i / n), 0.35 + 0.9 * K.rand(float(i)), sin(TAU * i / n)).normalized()
			xforms.append(K.falling(from + out * 0.4, out, 0.42 + 0.3 * K.rand(float(i) + 0.4)))
			customs.append(Color(0.0, K.rand(float(i) + 2.0), 0.0))
		g.swarm(Dragon.shield_mesh(), Dragon.SHIELD, {"burst": 13.0, "gravity": 7.0, "life": 1.1}, xforms, customs, 0.0, 1.1, {"fin": 0.01, "fout": 0.1})
		g.add(K.mesh("quad"), K.VEIL, MAIN.merged({"mode": 1, "p1": 1.0, "gain": 0.8}), Vector3.UP * 0.2, Vector3.ONE * 9.0, K.FLAT, 0.0, 0.8, {"fin": 0.01, "fout": 0.3})
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "billboard": true, "p1": 1.6, "gain": 0.7}), from, Vector3.ONE * 2.6, Vector3.ZERO, 0.0, 0.35, {"fin": 0.01, "fout": 0.3})
	_voice(&"cry_roar", -4.0, 0.8)
	_voice(&"shield_holy", -5.0, 0.9)
	_shake(0.09, 0.4)


## The end's two blows.
func stage_beat(index: int, live: Array[Node3D]) -> void:
	if index == 0:
		_voice(&"blade_throw", -5.0, 0.7)
		var most := 6 if K.lean() else 12
		for foe in live.slice(0, most):
			var g := root(foot(foe), 0.6, "Grind")
			if g:
				g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.1}), Vector3.UP * height(foe), Vector3.ONE * (1.6 + Kit.body(foe)), Vector3.ZERO, 0.0, 0.4, {"fin": 0.01, "fout": 0.25})
		return
	_voice(&"shield_quake", -1.0, 0.85)
	_voice(&"thunder", -9.0, 0.8)
	_shake(0.13, 0.6)
	var at := _goal
	var lean := K.lean()
	var g := root(at, 2.6, "Forehead")
	if g == null:
		return
	g.add(K.mesh("quad"), K.VEIL, MAIN.merged({"mode": 7, "gain": 0.9}), Vector3.UP * 0.16, Vector3.ONE * 6.5, K.FLAT, 0.0, 2.4, {"fin": 0.02, "fout": 0.8, "priority": -1})
	g.add(K.mesh("quad"), K.VEIL, GOLD.merged({"mode": 1, "p1": 1.3, "p2": 0.5, "gain": 0.75}), Vector3.UP * 0.2, Vector3.ONE * 10.5, K.FLAT, 0.0, 0.95, {"fin": 0.01, "fout": 0.3})
	g.add(K.mesh("quad"), K.VEIL, MAIN.merged({"mode": 1, "p1": 1.6, "gain": 0.75}), Vector3.UP * 0.22, Vector3.ONE * 13.0, K.FLAT, 0.08, 1.05, {"fin": 0.01, "fout": 0.3})
	g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "billboard": true, "p1": 1.5, "gain": 0.55}), Vector3.UP * 1.0, Vector3.ONE * 4.5, Vector3.ZERO, 0.0, 0.3, {"fin": 0.01, "fout": 0.26})
	# Its scales stick in the ground like shields, leaning away from the blow.
	var xforms := []
	var customs := []
	var n := 9 if lean else 22
	for i in n:
		var ring := 0 if i % 5 < 2 else 1
		var a := TAU * (float(i) + 0.4 * K.rand(float(i))) / float(n)
		var d: float = [3.2, 6.2][ring] + 1.4 * K.rand(float(i) + 0.7)
		var out := Vector3(sin(a), 0, cos(a))
		var size := 1.6 + 1.0 * K.rand(float(i) + 3.0)
		var y := (Vector3.UP - cam_dir * 0.5 + out * (0.15 + 0.3 * K.rand(float(i) + 5.0))).normalized()
		# (Their faces to the camera, more or less: a back is dark, an edge is nothing.)
		var x := y.cross(cam_dir + out * 0.45 * (K.rand(float(i) + 6.0) - 0.2)).normalized()
		xforms.append(Transform3D(Basis(x, y, x.cross(y)).scaled(Vector3.ONE * size), out * d + y * size * 0.32))
		customs.append(Color(0.02 * d, K.rand(float(i) + 9.0), 0.0))
	g.swarm(Dragon.shield_mesh(), Dragon.SHIELD, {"springs": 1.0, "life": 2.0, "beat": 0.35}, xforms, customs, 0.0, 2.2, {"fin": 0.01, "fout": 0.1})


func _voice(id: StringName, db: float, pitch: float) -> void:
	if not AudioManager.has_sound(id):
		return
	if own:
		AudioManager.play_sfx(id, db, 0.04, pitch)
	else:
		AudioManager.play_sfx_at(center, id, db - 5.0, pitch)


func _shake(amount: float, seconds: float) -> void:
	var cam := SkillFeel._camera(caster) if own else null
	if cam:
		cam.feel_shake(Vector3(0.1, 0, 1), minf(amount, ThirdPersonCamera.FEEL_MAX_OFFSET), seconds, 0.12)


# ---------------------------------------------------------------------------
# The dragon's body
# ---------------------------------------------------------------------------

## It goes with its caster, and trails a little.
func _follow(delta: float) -> void:
	var to := Kit.flat(caster.global_position) if is_instance_valid(caster) else center
	if clock >= Path.REAR + CoilWard.SECS:
		return
	center = center.lerp(to, 1.0 - exp(-7.0 * delta))
	_slow_center = _slow_center.lerp(to, 1.0 - exp(-3.5 * delta))


## How thick: whole while it walls and at the end, slim while it goes along.
func _thick() -> float:
	var guard := smoothstep(CoilWard.WALL, CoilWard.WALL + 0.9, clock) * (1.0 - smoothstep(CoilWard.SECS - 0.1, CoilWard.SECS + Path.REAR, clock))
	return lerpf(1.0, SLIM, guard)


func _bend(delta: float) -> void:
	_dragon.global_position = center
	var turn := wrapf(_head_goal() - _head, -PI, PI)
	var swift := 13.0 if not _bite.is_empty() else 2.0
	_head += clampf(turn * (1.0 - exp(-swift * delta)), -9.0 * delta, 9.0 * delta)
	var thick := _thick()
	var after := clock - CoilWard.SECS
	var rest := _rest(thick)
	var gaze := _gaze(delta)
	if after >= Path.REAR:
		if not _left:
			_left = true
			_path.plan_leaving(_head, _goal - center, cam_dir)
			_voice(&"blade_swish", -3.0, 0.6)
		_path.leave(after)
	elif clock < Path.LAID:
		_path.arrive(clock, _head, rest, gaze)
	else:
		var rear := smoothstep(0.0, Path.REAR, after)
		_path.coil(_head, thick, 1.0 - 0.2 * rear, 0.35 * rear)
		if rear > 0.0:
			# It draws itself in and lifts its head high over the team.
			rest = rest.lerp(Path.round_at(_head + 0.4, 3.6, 8.2), rear)
		elif not _bite.is_empty():
			var w := _reach_out()
			var to := _bite_point(rest)
			gaze = gaze.slerp((to - rest).normalized(), clampf(w * 1.6 + 0.35, 0.0, 1.0)).normalized()
			rest = rest.lerp(to - gaze * Path.SKULL * 0.9, w)
		_path.neck(_head, rest, gaze)
		if after < 0.0:
			_trail()
	_dragon.pose(_path.spine, _path.ups)
	_paint(thick, smoothstep(Path.STRIKE + 0.12, Path.GONE, after))


## The coil lags behind a caster on the move, the tail the most.
func _trail() -> void:
	var lag := _slow_center - center
	if lag.length() < 0.02:
		return
	lag = lag.limit_length(3.0)
	for i in range(3, Path.N):
		_path.spine[i] += lag * (float(i) / float(Path.N))


func _paint(thick: float, gone_by: float) -> void:
	var after := clock - CoilWard.SECS
	var guard := (1.0 - thick) / (1.0 - SLIM)
	# The scales go up in a wave from the head, lie down for the guard, bristle at a bite.
	var up := 0.55 * smoothstep(1.0, 1.2, clock) * (1.0 - smoothstep(CoilWard.WALL, CoilWard.WALL + 0.8, clock))
	var reached := (clock - 1.1) * 42.0
	if clock > CoilWard.WALL + 0.8:
		up = _lift
		reached = (clock - _wave_from) * 60.0
	if after > 0.0:
		up = 0.5
		reached = after * 170.0
	var shine := smoothstep(1.0, 1.8, clock) * (1.0 - smoothstep(CoilWard.WALL - 0.3, CoilWard.WALL + 0.6, clock)) + 0.7 * smoothstep(0.1, 0.5, after)
	_dragon.look(thick, clock, _jaw, gone_by, Vector4(0.16, reached, up, shine), lerpf(1.0, SOLID, guard), lerpf(0.86, SOLID_NEAR, guard))


## Where its head lies when it is at rest: raised over the coil, looking outwards.
func _rest(thick: float) -> Vector3:
	var guard := (1.0 - thick) / (1.0 - SLIM)
	return Path.round_at(_head + 0.62, 5.7, lerpf(4.3, 3.2, guard) + 0.16 * sin(clock * 1.7))


func _head_goal() -> float:
	if not _bite.is_empty():
		var foe := (_bite.foe as WeakRef).get_ref() as Node3D
		if is_instance_valid(foe):
			var to := foe.global_position - center
			return atan2(to.x, to.z) - 0.7
	return _home + 0.22 * sin(clock * 0.45)


## Its eyes go to the nearest foe within what the neck allows, else they wander.
func _gaze(delta: float) -> Vector3:
	var ahead := _head + 1.25
	var want := 0.3 * sin(clock * 0.7)
	var near := INF
	for id in _attackers:
		var foe := ((_attackers[id] as Array)[0] as WeakRef).get_ref() as Node3D
		if is_instance_valid(foe):
			var to := foe.global_position - center - Path.round_at(_head + 0.62, 5.7, 0.0)
			if to.length() < near:
				near = to.length()
				want = clampf(wrapf(atan2(to.x, to.z) - ahead, -PI, PI), -0.8, 0.8)
	_look = lerpf(_look, want, 1.0 - exp(-4.0 * delta))
	var jaw := 0.04 + 0.04 * sin(clock * 1.7)
	var after := clock - CoilWard.SECS
	if clock < 1.2:
		jaw = 0.6
	elif after > 0.0:
		jaw = 1.0 - smoothstep(Path.REAR, Path.REAR + 0.4, after) * 0.7
	elif not _bite.is_empty():
		jaw = 1.0 - smoothstep(BITE_SNAP - 0.05, BITE_SNAP + 0.03, float(_bite.t))
	_jaw = lerpf(_jaw, jaw, 1.0 - exp(-22.0 * delta))
	return Path.round_at(ahead + _look, 1.0, -0.12 + 0.05 * sin(clock * 1.1)).normalized()


# ---------------------------------------------------------------------------
# Whoever strikes the guarded
# ---------------------------------------------------------------------------

func _on_blow(_unit: Node, source: Node, _nothing: bool) -> void:
	if gone or _released or source == null or not is_instance_valid(source) or not (source is Node3D):
		return
	var foe := source as Node3D
	_attackers[foe.get_instance_id()] = [weakref(foe), clock]
	if ward.walled() and not _hits.is_empty():
		var to := foe.global_position + Vector3.UP * 1.2 - center
		to = Vector3(to.x / DOME_R, maxf(to.y / DOME_H, 0.1), to.z / DOME_R).normalized()
		# One plate at a time flares: a crowd does not make it a lamp.
		for hit in _hits:
			if hit.w < 0.16 and Vector3(hit.x, hit.y, hit.z).dot(to) > 0.9:
				return
		_hits[_hit_next] = Vector4(to.x, to.y, to.z, 0.0)
		_hit_next = (_hit_next + 1) % _hits.size()
		if own:
			_voice(&"defend", -13.0, 1.15)


## Another real player's: who strikes them is known to their game alone. Whoever is in a fight
## close to them seems to (this hero too, when it is their opponent).
func _guess_blows(delta: float) -> void:
	_blow_in -= delta
	if _blow_in > 0.0 or not is_instance_valid(caster):
		return
	_blow_in = 0.7
	for foe: Node3D in Kit.foes(caster, by_hero):
		if Kit.flat(foe.global_position - caster.global_position).length() <= 4.5 + Kit.body(foe) and ChaturGhost.in_fight(foe):
			_on_blow(caster, foe, false)


func _think_bite(delta: float) -> void:
	if _released:
		return
	if not _bite.is_empty():
		_bite.t = float(_bite.t) + delta
		if not bool(_bite.struck) and float(_bite.t) >= BITE_SNAP:
			_bite.struck = true
			_snap(_bite.foe as WeakRef)
		if float(_bite.t) >= BITE_TIME:
			_bite = {}
		return
	_lift = maxf(0.0, _lift - delta * 0.9)
	if clock < _bite_at or clock > CoilWard.SECS - BITE_TIME - 0.1:
		return
	var best: Node3D = null
	var least := INF
	for id: int in _attackers.keys():
		var entry: Array = _attackers[id]
		var foe := (entry[0] as WeakRef).get_ref() as Node3D
		if clock - float(entry[1]) > 1.6 or not is_instance_valid(foe):
			_attackers.erase(id)
			continue
		if not Kit.valid(caster, by_hero, foe):
			continue
		var to := Kit.flat(foe.global_position) - center
		if to.length() > BITE_REACH:
			continue
		var turn := absf(wrapf(atan2(to.x, to.z) - 0.7 - _head, -PI, PI))
		if turn < least:
			least = turn
			best = foe
	if best == null:
		return
	_bite_at = clock + BITE_EVERY
	_bite = {"foe": weakref(best), "t": 0.0, "struck": false}
	_lift = 0.4
	_wave_from = clock


func _snap(ref: WeakRef) -> void:
	var foe := ref.get_ref() as Node3D
	if not is_instance_valid(foe) or not Kit.valid(caster, by_hero, foe):
		return
	bites += 1
	var key := foe.get_instance_id()
	bitten[key] = float(bitten.get(key, 0.0)) + BITE
	var at := foot(foe)
	var tall := height(foe)
	Kit.deal(caster, by_hero, foe, total_mult * BITE, c_main, Kit.strike(skill, {}))
	if not shown:
		return
	_voice(&"shield_bash", -7.0, 0.85)
	Kit.with_room(own, func():
		var g := root(at, 0.5, "Bite")
		if g:
			g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "gain": 1.2}), Vector3.UP * tall, Vector3.ONE * 2.1, Vector3.ZERO, 0.0, 0.35, {"fin": 0.01, "fout": 0.2})
			g.add(K.mesh("quad"), K.VEIL, MAIN.merged({"mode": 1, "p1": 0.9, "gain": 0.8}), Vector3.UP * 0.2, Vector3.ONE * 2.4, K.FLAT, 0.0, 0.4, {"fin": 0.01, "fout": 0.2}))


## 0 at rest .. 1 its teeth in the foe: drawn back a little, out like a spring, and home.
func _reach_out() -> float:
	var t := float(_bite.t)
	if t < BITE_SNAP - 0.14:
		return -0.12 * sin(t / (BITE_SNAP - 0.14) * PI * 0.5)
	if t < BITE_SNAP:
		var k := (t - BITE_SNAP + 0.14) / 0.14
		return lerpf(-0.12, 1.0, k * k * (3.0 - 2.0 * k))
	return 1.0 - smoothstep(BITE_SNAP + 0.07, BITE_TIME, t)


## Where it bites, from the coil's middle; the last place when the foe is gone.
func _bite_point(rest: Vector3) -> Vector3:
	var foe := (_bite.foe as WeakRef).get_ref() as Node3D
	if is_instance_valid(foe) and foe.is_inside_tree():
		_bite["at"] = Kit.hit_point(foe) - center
	var at: Vector3 = _bite.get("at", rest)
	var reach := at - rest
	return rest + reach.limit_length(7.5)


# ---------------------------------------------------------------------------
# The dome and the small shields
# ---------------------------------------------------------------------------

func _dome_gone() -> float:
	return smoothstep(CoilWard.WALL - 0.15, CoilWard.WALL + 0.5, clock)


func _draw_dome(delta: float) -> void:
	if not is_instance_valid(_dome):
		return
	if clock > CoilWard.WALL + 0.55:
		_dome.queue_free()
		return
	_dome.visible = clock > 0.75
	_dome.global_position = center
	for i in _hits.size():
		_hits[i].w += delta
	_dome_mat.set_shader_parameter("clock", clock)
	_dome_mat.set_shader_parameter("rise", clampf((clock - 0.8) / 0.7, 0.0, 1.0))
	_dome_mat.set_shader_parameter("gone", _dome_gone())
	_dome_mat.set_shader_parameter("hits", _hits)


func _open_orbit() -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.use_custom_data = true
	multi.mesh = Dragon.shield_mesh()
	multi.instance_count = MAX_ORBIT
	multi.visible_instance_count = 0
	for i in MAX_ORBIT:
		multi.set_instance_color(i, Color.WHITE)
		multi.set_instance_custom_data(i, Color(0, 0, 0, 0))
	_orbit = MultiMeshInstance3D.new()
	_orbit.name = "CoilShields"
	_orbit.multimesh = multi
	_orbit.material_override = Dragon.shield_material({"fade": 0.0})
	_orbit.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_orbit.custom_aabb = AABB(Vector3(-60, -4, -60), Vector3(120, 20, 120))
	add_child(_orbit)
	_orbit.global_transform = Transform3D.IDENTITY
	VfxBudget.track_decoration(_orbit)


## Two small scales circle each guarded friend (one each for a large team).
func _draw_orbit(delta: float) -> void:
	if not is_instance_valid(_orbit):
		return
	_count_in -= delta
	if _count_in <= 0.0:
		_count_in = 0.3
		_guarded = ward.guarded()
	var fade := smoothstep(0.5, 1.2, clock) * (1.0 - smoothstep(CoilWard.SECS - 0.4, CoilWard.SECS, clock))
	_orbit.visible = fade > 0.0
	if fade <= 0.0:
		return
	var multi := _orbit.multimesh
	var each := 2 if _guarded.size() * 2 <= MAX_ORBIT and not K.lean() else 1
	var n := 0
	for unit in _guarded:
		if n + each > MAX_ORBIT:
			break
		if not is_instance_valid(unit) or not unit.is_inside_tree() or not unit.is_visible_in_tree():
			continue
		for j in each:
			var a := clock * 2.4 + float(n) * 1.7 + PI * float(j)
			var out := Vector3(sin(a), 0, cos(a))
			var at := unit.global_position + out * 0.95 + Vector3.UP * (1.15 + 0.1 * sin(clock * 3.0 + float(n)))
			multi.set_instance_transform(n, Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * 0.62), at))
			n += 1
	multi.visible_instance_count = n
	(_orbit.material_override as ShaderMaterial).set_shader_parameter("fade", fade * 0.92)
