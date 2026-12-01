extends Node3D
## หกนัดหยุดกาล (the gunslinger's ★500 Ascension ultimate, AscendSkillData "chrono_six_judgment",
## played by AscendUlt from its release). Bullet time: the gunslinger stops time round it
## and marks up to MARKS foes within REACH m (its target first, then the nearest), each
## frozen under a violet clock face (the first round carries the stun, STUN s). Then it
## quick-draws SHOTS rune rounds, SHOT_GAP s apart, one mark after another in turn: each
## round strikes its mark for SHOT of the whole multiplier and ricochets to every other
## living mark for RICOCHET of it. When the last round has landed time shatters: every
## mark still standing takes FINALE of it (and its armour cracks, SHRED). A lone mark takes
## exactly the whole multiplier (SHOTS x SHOT + FINALE = 1); in a pack of six each takes
## SHOT + 5 x RICOCHET + FINALE = 0.70 of it, so it is a single-target ultimate first.
##
## The hero's blows go through Hero._deal (kill credit, PvpProxy), an AI player's (Rival,
## begin_rival) through Rival._hit on its own targets; both through the ult kit
## (_ult_kit.gd). It stops at once when its caster falls, leaves the field or the zone,
## enters a safe zone or ends its duel. Its light (GodRangedKit roots, one draw per piece):
## the hero's always, an AI's at medium quality and up while fewer than MAX_AI_SHOWN show.
## Its wind-up is combat/god_art/chrono_six_judgment.gd.
##
## The light, layer by layer (cosmetic only; the blows above never wait on it):
##  - Time stops: the hero's screen pulses and turns a cold blue (a multiply tint under the
##    HUD, its own only), a frost dome of glass light swells to the reach, a time ripple
##    runs out along the ground, and rune rounds hang frozen in the air between the
##    shooter and its marks, each with the streak of its flight behind it.
##  - A giant clock face writes itself in the sky behind the shooter (twelve gold hours,
##    sixty ticks, a gold inner star, a dark glass back so it reads on any ground): its
##    hands slow to a stop, then tick once for every round.
##  - Every mark is locked: a crimson ring under it, a crosshair zooming in over it and
##    a countdown of the rounds left in the chamber (6 .. 1).
##  - Each round: a muzzle glyph, a rail tracer, the struck mark flaring gold, and a
##    ricochet chain zig-zagging from mark to mark, lighting each one.
##  - The finale: a giant revolver cylinder spins up over the clock and locks with a
##    click, then a white flash (the screen too, for the hero), the clock shatters into
##    glass shards, shock rings roll out over the field and the camera shakes.

const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const K := preload("res://combat/god_art/_kit_ranged.gd")
const ID := "chrono_six_judgment"
const MARKS := 6
const REACH := 13.0
const SHOTS := 6
const FIRST_SHOT := 0.35
const SHOT_GAP := 0.16
const SHOT := 0.12
const RICOCHET := 0.06
const FINALE := 0.28
const FINALE_AT := FIRST_SHOT + SHOT_GAP * float(SHOTS) + 0.3
const STUN := 2.0
const SHRED := [0.25, 8.0]
const MAX_AI_SHOWN := 2
const TIME := {"c_core": Color("fbf6ff"), "c_mid": Color("a88bff"), "c_edge": Color("3a1a8a")}
const RUNE := {"c_core": Color("f2ffff"), "c_mid": Color("5ae8f0"), "c_edge": Color("1a5aa8")}
const GOLD := {"c_core": Color("fffbe6"), "c_mid": Color("ffd25a"), "c_edge": Color("c0601a")}
const RAIL := {"c_core": Color("ffffff"), "c_mid": Color("b8f4ff"), "c_edge": Color("2a7aff")}

var caster: Node3D
var skill: Dictionary = {}
var by_hero := false
var shown := true
var total_mult := 0.0
var clock := 0.0
var shots := 0
var finished := false
var gone := false
## Tests: the marks (instance ids) and what each took, in shares of total_mult.
var marked: Array[int] = []
var dealt := {}

var _field: Node
var _zone: StringName
var _marks: Array[Node3D] = []
## The light's handles: the hero's screen tint and every mark's countdown (weak refs).
var _tint: WeakRef
var _labels: Array = []
var _clock_at := Vector3.ZERO
var _clock_basis := Basis.IDENTITY
var _clock_r := 2.6


## The hero's cast stays locked while the six rounds fly.
static func lead(_skill: Dictionary) -> float:
	return FINALE_AT + 0.2


func begin_hero(hero: Hero, data: Dictionary, aim: Vector3, target: Mob) -> void:
	_begin(hero, data, aim, target, true, Kit.hero_total(hero, data))


func begin_rival(rival: Rival, data: Dictionary, aim: Vector3, target: Node3D) -> void:
	_begin(rival, data, aim, target, false, Kit.rival_total(rival, data))


func _begin(who: Node3D, data: Dictionary, aim: Vector3, target: Node3D, hero_side: bool, mult: float) -> void:
	caster = who
	skill = data
	by_hero = hero_side
	total_mult = mult
	_field = get_parent()
	_zone = Game.current_zone
	shown = by_hero or (VfxBudget.quality() > 0 and get_tree().get_nodes_in_group("chrono_ai_shown").size() < MAX_AI_SHOWN)
	if shown and not by_hero:
		add_to_group("chrono_ai_shown")
	_marks = pick_marks(who, hero_side, target, aim)
	for foe in _marks:
		marked.append(foe.get_instance_id())
	if by_hero and not _marks.is_empty():
		(who as Hero)._face(Kit.flat(_marks[0].global_position - who.global_position), 1.0, 60.0)
	if shown:
		Kit.with_room(by_hero, _draw_marks)
	# Time stops: the clock ticks (the bullet-time sound's first beats).
	Kit.sound(by_hero, who.global_position, &"gun_reload", -6.0)
	if by_hero:
		BattleVfx.floating_text(_field, who.global_position + Vector3.UP * 3.2, String(data.get("name", "")), TIME.c_mid, 1.0)


## The foes this cast marks: [param target] first when it is in reach, then the nearest
## others within REACH of the caster, MARKS at most.
static func pick_marks(who: Node3D, hero_side: bool, target: Node3D, aim: Vector3) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var from := Kit.flat(who.global_position)
	if Kit.valid(who, hero_side, target) and Kit.flat(target.global_position - from).length() <= REACH + Kit.body(target):
		out.append(target)
	var rest: Array = []
	for foe: Node3D in Kit.foes(who, hero_side):
		if foe in out:
			continue
		var d := Kit.flat(foe.global_position - from).length()
		if d <= REACH + Kit.body(foe):
			rest.append([d + 0.001 * Kit.flat(foe.global_position - aim).length(), foe])
	rest.sort_custom(func(a, b): return float(a[0]) < float(b[0]))
	for pair in rest:
		if out.size() >= MARKS:
			break
		out.append(pair[1])
	return out


func _process(delta: float) -> void:
	if gone:
		return
	clock += delta
	if not Kit.caster_ok(caster, _field, _zone):
		_end()
		return
	while shots < SHOTS and clock >= FIRST_SHOT + SHOT_GAP * float(shots):
		_shot(shots)
		shots += 1
	if not finished and clock >= FINALE_AT:
		finished = true
		_finale()
		_end()


func _exit_tree() -> void:
	gone = true


## The living marks now.
func live_marks() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for foe in _marks:
		if Kit.valid(caster, by_hero, foe):
			out.append(foe)
	return out


func _blow(foe: Node3D, share: float, fx: Dictionary) -> void:
	var key := foe.get_instance_id()
	dealt[key] = float(dealt.get(key, 0.0)) + share
	Kit.deal(caster, by_hero, foe, total_mult * share, TIME.c_mid, Kit.strike(skill, fx))


## Round [param index]: its mark (the marks in turn) and the ricochet to the others.
func _shot(index: int) -> void:
	var live := live_marks()
	if live.is_empty():
		return
	var foe: Node3D = live[index % live.size()]
	var from := caster.global_position + Vector3.UP * GunslingerSkillArt.MUZZLE_Y
	var at := Kit.hit_point(foe)
	if shown:
		Kit.with_room(by_hero, func(): _draw_shot(from, at, live, foe, index))
		_count_down(foe, index)
		if index == SHOTS - 1:
			Kit.with_room(by_hero, _draw_cylinder)
	# The first round carries bullet time's freeze to every mark.
	# Every round its own crack, the pistols alternating (SkillSound.gun_shot).
	SkillSound.gun_shot(caster, 1.0 if index % 2 == 0 else -1.0, by_hero)
	_blow(foe, SHOT, {"stun": STUN} if index == 0 else {})
	for other in live:
		if other != foe and Kit.valid(caster, by_hero, other):
			_blow(other, RICOCHET, {"stun": STUN} if index == 0 else {})
	Kit.sound(by_hero, foe.global_position, &"gun_ricochet" if live.size() > 1 else &"", -10.0)


func _finale() -> void:
	var live := live_marks()
	if shown:
		Kit.with_room(by_hero, func(): _draw_finale(live))
	for foe in live:
		if Kit.valid(caster, by_hero, foe):
			_blow(foe, FINALE, {"shred": SHRED})
	Kit.sound(by_hero, caster.global_position, &"gun_execute", -3.0)


func _end() -> void:
	# A cast cut short lets time run again at once.
	if not finished and _tint and is_instance_valid(_tint.get_ref()):
		(_tint.get_ref() as Node).queue_free()
	remove_from_group("chrono_ai_shown")
	gone = true
	queue_free()




# ---------------------------------------------------------------------------
# Light (GodRangedKit roots on the field: they outlive this node by their own clocks)
# ---------------------------------------------------------------------------

const FROST := {"c_core": Color("f4fbff"), "c_mid": Color("9cc8ff"), "c_edge": Color("2a4aa0")}
const CRIMSON := {"c_core": Color("ffe8ea"), "c_mid": Color("ff3a5a"), "c_edge": Color("5a0010")}
const GLASS := {"c_core": Color("0a1430"), "c_mid": Color("0a1430"), "c_edge": Color("0a1430")}
const RETICLE_LOOK := {"glow": Color("ffd0d8"), "rim": 0.8, "shadow": Color("3a0010"), "tint": Color("fff0f2"), "ember": Color("ff3a5a")}
const BULLET_LOOK := {"glow": Color("fff2b0"), "rim": 0.8, "shadow": Color("5a3a10"), "tint": Color("ffe9a8"), "ember": Color("8ff4ff")}
const SHARD_LOOK := {"glow": Color("e8f6ff"), "rim": 1.0, "shadow": Color("3a5a9a"), "tint": Color("d8ecff"), "ember": Color("f4fbff"), "motion": 3, "drift": Vector3(0, -2.6, 0), "sway": 0.6, "tumble": 7.0}
## The clock's radius and height over an AI caster; the hero's hangs this far beyond it.
const CLOCK_SIZE := 2.2
const CLOCK_UP := 4.0
const CLOCK_BACK := 4.0
## The multiply tint of stopped time on the hero's screen (white: none).
const TINT := Color(0.6, 0.74, 1.0)
const TINT_PULSE := Color(0.42, 0.58, 1.0)

static var _bullet_mesh: Mesh
static var _shard_mesh: Mesh


## A frozen rune round: a gold casing, a self-lit cyan rune tip along +Y. Built once.
static func bullet_mesh() -> Mesh:
	if _bullet_mesh != null:
		return _bullet_mesh
	var b := K.Build.new()
	b.emit = 0.35
	b.tube([Vector3(0, -0.12, 0), Vector3(0, 0.06, 0)], [0.05, 0.05], 8, Color("c08a2a"), Color("ffd25a"))
	b.emit = 1.0
	b.cone(Vector3(0, 0.06, 0), Vector3(0, 0.2, 0), 0.05, 8, Color("8ff4ff"), Color("f2ffff"))
	b.tube([Vector3(0, 0.0, 0), Vector3(0, 0.025, 0)], [0.056, 0.056], 8, Color("5ae8f0"), Color("5ae8f0"))
	_bullet_mesh = b.commit()
	return _bullet_mesh


## A shard of the clock's glass: a thin sliver, self-lit at its edge. Built once.
static func shard_mesh() -> Mesh:
	if _shard_mesh != null:
		return _shard_mesh
	var b := K.Build.new()
	b.emit = 0.7
	b.tri(Vector3(-0.12, -0.05, 0), Vector3(0.14, -0.08, 0), Vector3(0.02, 0.3, 0), Color("f4fbff"), Color("9cc8ff"), Color("ffffff"))
	b.tri(Vector3(0.14, -0.08, 0), Vector3(0.02, 0.3, 0), Vector3(0.06, -0.02, 0.04), Color("9cc8ff"), Color("ffffff"), Color("5a7ad8"))
	_shard_mesh = b.commit()
	return _shard_mesh


## Where the clock hangs (world), its radius, and a basis whose -Z looks at the camera:
## [at, basis, radius]. The hero's ([param hero_view]) hangs in its own view: beyond the
## shooter, in the upper part of the screen, so the field camera (close behind the hero)
## always shows it whole over the marks. An AI's hangs over the AI. The wind-up
## (combat/god_art/chrono_six_judgment.gd) builds the same clock in the same place.
static func clock_frame(who: Node3D, hero_view: bool) -> Array:
	var at := Kit.flat(who.global_position) + Vector3.UP * CLOCK_UP
	var r := CLOCK_SIZE
	var camera := who.get_viewport().get_camera_3d() if who.is_inside_tree() else null
	if camera and hero_view:
		var cb := camera.global_basis
		var depth := camera.global_position.distance_to(who.global_position + Vector3.UP) + CLOCK_BACK
		var half := deg_to_rad(camera.fov * 0.5)
		r = clampf(depth * tan(half * 0.38), 1.4, 4.0)
		at = camera.global_position - cb.z * depth + cb.y * depth * tan(half * 0.55)
	var target := camera.global_position if camera else at + Vector3(0, 6, 10)
	var z := (at - target).normalized()
	var x := Vector3.UP.cross(z).normalized() if absf(z.dot(Vector3.UP)) < 0.98 else Vector3.RIGHT
	return [at, Basis(x, z.cross(x).normalized(), z), r]


func _clock_frame() -> void:
	var frame := clock_frame(caster, by_hero)
	_clock_at = frame[0]
	_clock_basis = frame[1]
	_clock_r = frame[2]


## A root at the clock, facing the camera; pieces live in its XY plane.
func _clock_root(seconds: float, label: String) -> K:
	var root := K.open(_field as Node3D, _clock_at, seconds, label, _clock_at)
	if root:
		root.global_basis = _clock_basis
	return root


## A hand of the clock: a child root turning on the clock's centre, ticking at [param ticks]
## (seconds, the angle it ticks to).
func _hand(clock: K, length: float, width: float, pal: Dictionary, seconds: float, ticks: Array) -> void:
	var hand := K.open(clock, clock.global_position, seconds, "ChronoHand", clock.global_position)
	if not hand:
		return
	hand.basis = Basis.IDENTITY
	hand.position = Vector3(0, 0, -0.06)
	hand.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 0, "p1": 0.7, "gain": 1.0}), Vector3(0, length * 0.5, 0), Vector3(width, length * 0.55, 1.0), Vector3.ZERO, 0.0, seconds, {"fin": 0.03, "fout": 0.15})
	hand.add(K.mesh("quad"), K.GLOW, pal.merged({"mode": 10, "gain": 1.0, "life": seconds}), Vector3(0, length, 0), Vector3.ONE * width * 2.2, Vector3.ZERO, 0.1, seconds - 0.1, {"fin": 0.05, "fout": 0.15})
	var tw := hand.create_tween()
	var at := 0.0
	for tick in ticks:
		var when := float(tick[0])
		if when > at:
			tw.tween_interval(when - at)
		tw.tween_property(hand, "rotation:z", float(tick[1]), 0.07).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		at = when + 0.07


## Time stops on the hero's own screen: a cold multiply tint under the HUD with a pulse as
## it falls, held until the shattering (_draw_finale lifts it with a white flash).
func _time_tint() -> void:
	if not by_hero or not is_instance_valid(_field):
		return
	var layer := CanvasLayer.new()
	layer.name = "ChronoTint"
	layer.layer = 5
	var tint := ColorRect.new()
	tint.name = "Tint"
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint.set_anchors_preset(Control.PRESET_FULL_RECT)
	var mul := CanvasItemMaterial.new()
	mul.blend_mode = CanvasItemMaterial.BLEND_MODE_MUL
	tint.material = mul
	tint.color = Color.WHITE
	layer.add_child(tint)
	var flash := ColorRect.new()
	flash.name = "Flash"
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	flash.material = add
	flash.color = Color(0.22, 0.32, 0.5)
	layer.add_child(flash)
	_field.add_child(layer)
	_tint = weakref(layer)
	var tw := layer.create_tween()
	tw.tween_property(flash, "color", Color.BLACK, 0.25)
	tw.parallel().tween_property(tint, "color", TINT_PULSE, 0.08)
	tw.tween_property(tint, "color", TINT, 0.3)
	# A safety net: the layer never outlives the cast by much, even if no finale comes.
	tw.tween_interval(FINALE_AT + 0.6)
	tw.tween_callback(layer.queue_free)


## Bullet time: the frost dome and the ripple, the clock, the frozen rounds, every mark locked.
func _draw_marks() -> void:
	if not is_instance_valid(_field):
		return
	_time_tint()
	var parent := _field as Node3D
	var q := K.quality()
	var life := FINALE_AT + 0.15
	var me := K.open(parent, Kit.flat(caster.global_position), FINALE_AT + 0.6, "ChronoShooter", caster.global_position)
	if me:
		me.rotation = Vector3.ZERO
		me.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 1, "p1": 0.7, "p2": 0.7, "gain": 0.45}), Vector3.UP * 0.08, Vector3.ONE * REACH, K.FLAT, 0.0, 0.9, {"fin": 0.01})
		me.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 3.0, "gain": 0.9}), Vector3.UP * 0.06, Vector3.ONE * 2.0, K.FLAT, 0.0, FINALE_AT + 0.5, {"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, 2.0, 0)})
		# The frost dome of stopped time, swelling to the reach.
		me.add(K.mesh("sphere"), K.GLOW, FROST.merged({"mode": 15, "p1": 2.2, "gain": 0.14}), Vector3.ZERO, Vector3(REACH, REACH * 0.55, REACH), Vector3.ZERO, 0.0, life,
			{"grow": 0.35, "from": 0.05, "fin": 0.05, "fout": 0.12, "priority": -2})
		# The ground frozen inside it: a slow ring of time glyphs at the rim.
		me.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 5, "p1": 48.0, "gain": 0.7}), Vector3.UP * 0.07, Vector3.ONE * REACH * 0.98, K.FLAT, 0.15, life - 0.15, {"grow": 0.3, "from": 0.2, "fin": 0.1, "fout": 0.12, "spin": Vector3(0, -0.15, 0)})
	_draw_clock(life)
	_draw_frozen(q, life)
	_labels.clear()
	for i in _marks.size():
		_draw_mark(parent, _marks[i], i, life)


## The giant clock face in the sky behind the shooter.
func _draw_clock(life: float) -> void:
	_clock_frame()
	var c := _clock_root(life + 0.05, "ChronoClock")
	if not c:
		return
	var s := _clock_r
	# The wind-up's clock is already there: this one takes over at its full size.
	var grow := {"grow": 0.15, "from": 0.9, "fin": 0.03, "fout": 0.06}
	# Dark glass behind it so it reads on any ground, then the face and its rings.
	c.add(K.mesh("quad"), K.VEIL, GLASS.merged({"mode": 0, "p1": 0.35, "gain": 0.55}), Vector3(0, 0, 0.05), Vector3.ONE * s * 1.08, Vector3.ZERO, 0.0, life, grow.merged({"priority": -1}))
	c.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 17, "p1": 12.0, "p2": 0.0, "gain": 1.0}), Vector3.ZERO, Vector3.ONE * s, Vector3.ZERO, 0.0, life, grow)
	c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 5, "p1": 60.0, "gain": 0.9}), Vector3(0, 0, -0.01), Vector3.ONE * s * 1.07, Vector3.ZERO, 0.05, life - 0.05, grow)
	c.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 4.0, "p2": 0.0, "gain": 0.75}), Vector3(0, 0, -0.02), Vector3.ONE * s * 0.42, Vector3.ZERO, 0.1, life - 0.1, grow.merged({"spin": Vector3(0, 0, 0.6)}))
	# Twelve gold hours round the rim.
	var hours := []
	var hour_data := []
	for k in 12:
		var a := TAU * float(k) / 12.0
		hours.append(Transform3D(Basis.from_scale(Vector3.ONE * s * (0.11 if k % 3 == 0 else 0.065)), Vector3(sin(a), cos(a), 0) * s * 0.86 + Vector3(0, 0, -0.03)))
		hour_data.append(Color(0.03 * float(k), K.rand(float(k)), 0, 0))
	c.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "p1": 1.3, "gain": 1.0}), hours, hour_data, 0.1, life - 0.1, {"fin": 0.05, "fout": 0.06})
	c.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "p1": 1.5, "gain": 1.0}), Vector3(0, 0, -0.08), Vector3.ONE * 0.28, Vector3.ZERO, 0.1, life - 0.1, {"fin": 0.05, "fout": 0.06})
	# The hands: they slow to a stop as time stops, then tick once for every round.
	var second := []
	for i in SHOTS:
		second.append([FIRST_SHOT + SHOT_GAP * float(i), -TAU / 12.0 * float(i + 1)])
	_hand(c, s * 0.82, 0.09, GOLD, life, second)
	_hand(c, s * 0.55, 0.16, RAIL, life, [[FIRST_SHOT + SHOT_GAP * float(SHOTS - 1), -TAU / 60.0]])


## Rune rounds hanging frozen in the air between the shooter and its marks, each with the
## streak of its flight behind it (two swarms).
func _draw_frozen(q: int, life: float) -> void:
	if K.lean():
		return
	var n: int = [6, 12, 20][q]
	var root := K.open(_field as Node3D, Vector3.ZERO, life + 0.05, "ChronoFrozen", Vector3.ZERO)
	if not root:
		return
	root.global_position = Vector3.ZERO
	root.rotation = Vector3.ZERO
	var from := caster.global_position + Vector3.UP * GunslingerSkillArt.MUZZLE_Y
	var bullets := []
	var data := []
	var streaks := []
	var streak_data := []
	for k in n:
		var seed := K.rand(float(k) * 3.3 + 0.7)
		var to: Vector3
		if _marks.is_empty():
			to = from + Vector3(sin(float(k) * 2.4), 0, cos(float(k) * 2.4)) * REACH * 0.6
		else:
			to = Kit.hit_point(_marks[k % _marks.size()])
		var along := lerpf(0.22, 0.85, K.rand(float(k) * 1.9))
		var side := (to - from).cross(Vector3.UP).normalized() * (seed - 0.5) * 1.6
		var at := from.lerp(to, along) + side + Vector3.UP * (K.rand(float(k) * 7.1) - 0.3) * 0.9
		var dir := (to - from).normalized()
		bullets.append(K.falling(at, -dir, 2.6, seed * TAU))
		data.append(Color(0.04 * float(k), seed, 0, 0))
		streaks.append(Transform3D(Basis.from_euler(GunslingerSkillArt._along(dir)) * Basis.from_scale(Vector3(0.12, 1.4 + seed, 0.12)), at - dir * (1.4 + seed)))
		streak_data.append(Color(0.0, seed, 0, 0))
	root.swarm(bullet_mesh(), K.SOLID, BULLET_LOOK.merged({"motion": 2, "hold": life}), bullets, data, 0.15, life - 0.15, {"fin": 0.01, "fout": 0.1})
	root.swarm(K.mesh("beam"), K.GLOW, FROST.merged({"mode": 16, "p1": 0.6, "p2": 1.0, "gain": 0.6, "life": life * 1.6}), streaks, streak_data, 0.15, life - 0.15, {"fin": 0.05, "fout": 0.1})


## One mark locked: a crimson ring under it, a crosshair zooming in over it, its countdown.
func _draw_mark(parent: Node3D, foe: Node3D, i: int, life: float) -> void:
	var c := K.open(parent, Kit.flat(foe.global_position), life + 0.3, "ChronoMark", caster.global_position)
	if not c:
		_labels.append(null)
		return
	c.rotation = Vector3.ZERO
	var up := Kit.hit_point(foe).y - foe.global_position.y + 1.1
	var delay := 0.05 * float(i)
	c.add(K.mesh("quad"), K.GLOW, CRIMSON.merged({"mode": 17, "p1": 6.0, "p2": 3.0, "gain": 0.9}), Vector3.UP * 0.06, Vector3.ONE * 1.4, K.FLAT, delay, life + 0.2 - delay, {"grow": 0.2, "from": 0.3, "fin": 0.04, "fout": 0.25, "spin": Vector3(0, 1.2, 0)})
	c.add(K.mesh("reticle"), K.SOLID, RETICLE_LOOK, Vector3.UP * up, Vector3.ONE * 0.85, Vector3.ZERO, delay, life + 0.2 - delay,
		{"grow": 0.2, "from": 2.6, "fin": 0.04, "fout": 0.2, "spin": Vector3(0, 0, -1.2), "yaw_cam": true})
	if not K.lean():
		c.add(K.mesh("quad"), K.GLOW, CRIMSON.merged({"mode": 1, "p1": 0.8, "gain": 0.8}), Vector3.UP * up, Vector3.ONE * 1.4, Vector3.ZERO, delay + 0.15, 0.35, {"fin": 0.01, "yaw_cam": true})
	var label := Label3D.new()
	label.name = "ChronoCount"
	label.text = str(SHOTS)
	label.font = load("res://ui/theme/fonts/heading_font.tres")
	label.font_size = 96
	label.outline_size = 16
	label.pixel_size = 0.012
	label.modulate = Color("ffe8ea")
	label.outline_modulate = Color("5a0010")
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.render_priority = 2
	label.outline_render_priority = 1
	label.position = Vector3.UP * (up + 1.25)
	label.scale = Vector3.ONE * 0.01
	c.add_child(label)
	VfxBudget.track_decoration(label)
	var tw := label.create_tween()
	tw.tween_interval(delay + 0.1)
	tw.tween_property(label, "scale", Vector3.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_labels.append(weakref(label))


## After round [param index]: every countdown ticks down; the struck mark's flares gold.
func _count_down(foe: Node3D, index: int) -> void:
	var left := SHOTS - index - 1
	for i in _labels.size():
		var ref: WeakRef = _labels[i]
		var label := ref.get_ref() as Label3D if ref else null
		if not is_instance_valid(label):
			continue
		label.text = str(left)
		var struck := i < _marks.size() and _marks[i] == foe
		label.modulate = Color("fff2b0") if struck else Color("ffe8ea")
		label.outline_modulate = Color("6a3a00") if struck else Color("5a0010")
		var tw := label.create_tween()
		label.scale = Vector3.ONE * (1.7 if struck else 1.25)
		tw.tween_property(label, "scale", Vector3.ONE, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if by_hero and index > 0:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(foe.global_position - caster.global_position, 0.035, 0.1)


## One round: a muzzle glyph, the rail tracer to its mark, the mark flaring gold, then a
## ricochet chain zig-zagging on through every other mark, lighting each.
func _draw_shot(from: Vector3, at: Vector3, live: Array[Node3D], foe: Node3D, index: int) -> void:
	if not is_instance_valid(_field):
		return
	var root := K.open(_field as Node3D, from, 0.55, "ChronoShot", from)
	if not root:
		return
	root.rotation = Vector3.ZERO
	var pal := GOLD if index % 2 == 0 else RUNE
	GunslingerSkillArt._air_glyph(root, Vector3.ZERO, at - from, 0.55, pal, 0.0, 0.25, 6)
	GunslingerSkillArt._tracer(root, Vector3.ZERO, at - from, 0.36, RAIL, 0.0, 0.03, 0.18)
	GunslingerSkillArt._flash(root, at - from, 2.0, pal, 0.03, 0.26)
	var lean := K.lean()
	if not lean:
		GunslingerSkillArt._tracer(root, Vector3.ZERO, at - from, 0.14, pal, 0.0, 0.03, 0.24)
	# The struck mark flares: a gold ring on the ground under it.
	root.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 1.1, "gain": 1.0}), Kit.flat(at) + Vector3.UP * (0.08 - from.y) - Kit.flat(from), Vector3.ONE * 2.2, K.FLAT, 0.03, 0.4, {"fin": 0.01})
	# The ricochet chain: from the struck mark on to each other mark in turn.
	var prev := at - from
	var start := 0.05
	var hops := 0
	var first := live.find(foe)
	for step in range(1, live.size()):
		var other: Node3D = live[(first + step) % live.size()]
		if other == foe or not is_instance_valid(other):
			continue
		var next := Kit.hit_point(other) - from
		GunslingerSkillArt._tracer(root, prev, next, 0.13, pal, start, 0.03, 0.14)
		if not lean:
			root.add(K.mesh("quad"), K.GLOW, CRIMSON.merged({"mode": 10, "billboard": true, "gain": 1.0, "life": 0.22}), next, Vector3.ONE * 1.1, Vector3.ZERO, start + 0.03, 0.24, {"fin": 0.01, "fout": 0.1})
		prev = next
		start += 0.035
		hops += 1
		if hops >= (2 if lean else 5):
			break


## Time shatters. The cylinder locks, a white flash, the clock bursts into glass and shock
## rings roll out; every mark bursts in a ring of shards and a rail star.
func _draw_finale(live: Array[Node3D]) -> void:
	if not is_instance_valid(_field):
		return
	var parent := _field as Node3D
	_lift_tint()
	if by_hero:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(1, 0, 0.4), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.45, 0.08)
	# The clock bursts: a white flash, a ring of light in its plane, glass shards and sparks.
	var c := _clock_root(1.2, "ChronoShatter")
	if c:
		var s := _clock_r
		c.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 0, "p1": 1.4, "gain": 0.9}), Vector3(0, 0, -0.1), Vector3.ONE * s * 1.6, Vector3.ZERO, 0.0, 0.3, {"grow": 0.1, "from": 0.6, "fin": 0.01, "fout": 0.22})
		c.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 1, "p1": 1.2, "p2": 0.8, "gain": 1.0}), Vector3(0, 0, -0.05), Vector3.ONE * s * 2.6, Vector3.ZERO, 0.0, 0.6, {"fin": 0.01})
		var q := K.quality()
		var n: int = [10, 20, 32][q]
		var shards := []
		var shard_data := []
		var sparks := []
		var spark_data := []
		for k in n:
			var seed := K.rand(float(k) * 2.7 + 5.0)
			var a := TAU * float(k) / float(n) + seed
			var out := Vector3(sin(a), cos(a), 0)
			var at := out * s * sqrt(K.rand(float(k) * 4.4)) * 0.95
			shards.append(Transform3D(Basis.from_euler(Vector3(seed * 3.0, seed * 5.0, a)).scaled(Vector3.ONE * (2.0 + 2.5 * seed)), at))
			shard_data.append(Color(0.0, seed, 0, 0))
			sparks.append(K.card(at, 0.25 + 0.2 * seed, out))
			spark_data.append(Color(0.0, seed, 0, 0))
		c.swarm(shard_mesh(), K.SOLID, SHARD_LOOK.merged({"hold": 1.0}), shards, shard_data, 0.02, 1.05, {"fin": 0.01, "fout": 0.3})
		c.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 10, "billboard": true, "life": 0.7, "burst": 9.0, "gravity": 4.0}), sparks, spark_data, 0.0, 0.8, {"fin": 0.01})
		# The cylinder's last flare as it vanishes with the clock.
		c.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 6.0, "p2": 0.0, "gain": 1.0}), Vector3(0, 0, -0.15), Vector3.ONE * s * 0.95, Vector3.ZERO, 0.0, 0.35, {"to": Vector3.ONE * 1.6, "fin": 0.01, "fout": 0.3})
	# Shock rings rolling out over the field from the shooter.
	var g := K.open(parent, Kit.flat(caster.global_position), 1.4, "ChronoShockwave", caster.global_position)
	if g:
		g.rotation = Vector3.ZERO
		g.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 1, "p1": 1.4, "p2": 1.0, "gain": 0.9}), Vector3.UP * 0.1, Vector3.ONE * REACH * 0.7, K.FLAT, 0.0, 0.7, {"fin": 0.01})
		g.add(K.mesh("quad"), K.GLOW, FROST.merged({"mode": 1, "p1": 1.0, "gain": 0.8, "prism": 0.6}), Vector3.UP * 0.11, Vector3.ONE * REACH * 1.15, K.FLAT, 0.1, 0.9, {"fin": 0.01})
		g.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.8, "gain": 0.7}), Vector3.UP * 0.12, Vector3.ONE * REACH * 1.5, K.FLAT, 0.22, 1.1, {"fin": 0.01})
	for foe in live:
		var root := K.open(parent, Kit.flat(foe.global_position), 1.0, "ChronoShatter", caster.global_position)
		if not root:
			continue
		root.rotation = Vector3.ZERO
		GunslingerSkillArt._flash(root, Vector3.UP * 1.2, 3.2, RAIL, 0.0, 0.4)
		GunslingerSkillArt._shock(root, Vector3.ZERO, 3.5, CRIMSON, 0.0, 0.6)
		root.add(K.mesh("column"), K.GLOW, FROST.merged({"mode": 3, "p1": 5.0, "p2": 0.4, "gain": 0.5}), Vector3.ZERO, Vector3(0.8, 4.5, 0.8), Vector3.ZERO, 0.0, 0.6, {"to": Vector3(0.3, 1.0, 0.3), "fin": 0.02, "fout": 0.3})


## The giant revolver cylinder over the clock: it spins up after the last round and locks
## with a click just before the shattering (a child root the tween turns).
func _draw_cylinder() -> void:
	if not is_instance_valid(_field):
		return
	var wait := FINALE_AT - (FIRST_SHOT + SHOT_GAP * float(SHOTS - 1))
	var c := _clock_root(wait + 0.05, "ChronoCylinder")
	if not c:
		return
	var turn := K.open(c, c.global_position, wait + 0.05, "ChronoCylinderTurn", c.global_position)
	if not turn:
		return
	turn.basis = Basis.IDENTITY
	turn.position = Vector3(0, 0, -0.12)
	var s := _clock_r * 0.95
	turn.add(K.mesh("quad"), K.VEIL, GLASS.merged({"mode": 0, "p1": 0.3, "gain": 0.5}), Vector3(0, 0, 0.02), Vector3.ONE * s * 1.05, Vector3.ZERO, 0.0, wait + 0.05, {"grow": 0.12, "from": 0.3, "fin": 0.03, "fout": 0.02, "priority": -1})
	turn.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 17, "p1": 6.0, "p2": 0.0, "gain": 1.0}), Vector3.ZERO, Vector3.ONE * s, Vector3.ZERO, 0.0, wait + 0.05, {"grow": 0.12, "from": 0.3, "fin": 0.03, "fout": 0.02})
	var chambers := []
	var rounds := []
	var data := []
	for k in 6:
		var a := TAU * float(k) / 6.0
		var at := Vector3(sin(a), cos(a), 0) * s * 0.55
		chambers.append(Transform3D(Basis.from_scale(Vector3.ONE * s * 0.26), at))
		rounds.append(Transform3D(Basis.from_scale(Vector3.ONE * s * 0.14), at + Vector3(0, 0, -0.02)))
		data.append(Color(0.03 * float(k), K.rand(float(k)), 0, 0))
	turn.swarm(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 0.0, "gain": 1.0}), chambers, data, 0.0, wait + 0.05, {"fin": 0.03, "fout": 0.02})
	turn.swarm(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 0, "p1": 1.2, "gain": 1.0}), rounds, data, 0.0, wait + 0.05, {"fin": 0.03, "fout": 0.02})
	turn.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 0, "p1": 1.6, "gain": 1.0}), Vector3(0, 0, -0.03), Vector3.ONE * s * 0.16, Vector3.ZERO, 0.0, wait + 0.05, {"fin": 0.03, "fout": 0.02})
	# Spin up, then the lock: two and a sixth turns, settling with a snap on a chamber.
	var tw := turn.create_tween()
	var lock := maxf(0.1, wait - 0.1)
	tw.tween_property(turn, "rotation:z", -TAU * 2.0 - TAU / 6.0 - 0.12, lock).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(turn, "rotation:z", -TAU * 2.0 - TAU / 6.0, 0.06).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	# The click: a flash at the top chamber and a ring round the cylinder as it locks.
	c.add(K.mesh("quad"), K.GLOW, RAIL.merged({"mode": 10, "gain": 1.0, "life": 0.18}), Vector3(0, s * 0.55, -0.2), Vector3.ONE * 1.4, Vector3.ZERO, lock, 0.2, {"fin": 0.01, "fout": 0.1})
	c.add(K.mesh("quad"), K.GLOW, GOLD.merged({"mode": 1, "p1": 0.8, "gain": 0.9}), Vector3(0, 0, -0.2), Vector3.ONE * s * 1.5, Vector3.ZERO, lock, 0.3, {"fin": 0.01})


## Time runs again: the tint lifts behind a white flash (the hero's screen only).
func _lift_tint() -> void:
	var layer := _tint.get_ref() as CanvasLayer if _tint else null
	if not is_instance_valid(layer):
		return
	var tint := layer.get_node_or_null("Tint") as ColorRect
	var flash := layer.get_node_or_null("Flash") as ColorRect
	if tint == null or flash == null:
		return
	var tw := layer.create_tween()
	flash.color = Color(0.7, 0.76, 0.86)
	tw.tween_property(flash, "color", Color.BLACK, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(tint, "color", Color.WHITE, 0.35)
	tw.tween_callback(layer.queue_free)
