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
	remove_from_group("chrono_ai_shown")
	gone = true
	queue_free()


# ---------------------------------------------------------------------------
# Light (GodRangedKit roots on the field: they outlive this node by their own clocks)
# ---------------------------------------------------------------------------

## Bullet time: a violet clock face over every mark and a time ripple from the shooter.
func _draw_marks() -> void:
	if not is_instance_valid(_field):
		return
	var parent := _field as Node3D
	var me := K.open(parent, Kit.flat(caster.global_position), FINALE_AT + 0.6, "ChronoShooter", caster.global_position)
	if me:
		me.add(K.mesh("quad"), K.GLOW, TIME.merged({"mode": 1, "p1": 1.0, "p2": 0.7, "gain": 0.8}), Vector3.UP * 0.08, Vector3.ONE * REACH, K.FLAT, 0.0, 0.9, {"fin": 0.01})
		me.add(K.mesh("quad"), K.GLOW, RUNE.merged({"mode": 17, "p1": 6.0, "p2": 3.0, "gain": 0.9}), Vector3.UP * 0.06, Vector3.ONE * 2.0, K.FLAT, 0.0, FINALE_AT + 0.5, {"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.3, "spin": Vector3(0, 2.0, 0)})
	for foe in _marks:
		var c := K.open(parent, Kit.flat(foe.global_position), FINALE_AT + 0.4, "ChronoMark", caster.global_position)
		if not c:
			continue
		c.rotation = Vector3.ZERO
		c.add(K.mesh("quad"), K.GLOW, TIME.merged({"mode": 17, "p1": 12.0, "p2": 3.0, "gain": 1.0}), Vector3.UP * 1.4, Vector3.ONE * 1.2, Vector3.ZERO, 0.0, FINALE_AT + 0.3, {"grow": 0.15, "from": 0.3, "fin": 0.04, "fout": 0.2, "yaw_cam": true})
		c.add(K.mesh("reticle"), K.SOLID, {"glow": Color("d8c8ff"), "rim": 0.8, "shadow": Color("2a1a5a"), "tint": Color("efe8ff"), "ember": Color("a88bff")}, Vector3.UP * 1.4, Vector3.ONE * 0.7, Vector3.ZERO, 0.0, FINALE_AT + 0.3,
			{"grow": 0.12, "from": 0.5, "fin": 0.04, "fout": 0.2, "spin": Vector3(0, 0, -1.0), "yaw_cam": true})
		c.add(K.mesh("quad"), K.GLOW, TIME.merged({"mode": 17, "p1": 6.0, "p2": 2.0, "gain": 0.7}), Vector3.UP * 0.06, Vector3.ONE * 1.5, K.FLAT, 0.0, FINALE_AT + 0.3, {"grow": 0.2, "from": 0.3, "fin": 0.05, "fout": 0.3})


## One round: a muzzle glyph, the tracer to its mark, the ricochets on to the others.
func _draw_shot(from: Vector3, at: Vector3, live: Array[Node3D], foe: Node3D, index: int) -> void:
	if not is_instance_valid(_field):
		return
	var root := K.open(_field as Node3D, from, 0.6, "ChronoShot", from)
	if not root:
		return
	root.rotation = Vector3.ZERO
	var pal := GOLD if index % 2 == 0 else RUNE
	GunslingerSkillArt._air_glyph(root, Vector3.ZERO, at - from, 0.55, pal, 0.0, 0.25, 6)
	GunslingerSkillArt._tracer(root, Vector3.ZERO, at - from, 0.3, RAIL, 0.0, 0.03, 0.18)
	GunslingerSkillArt._flash(root, at - from, 1.6, pal, 0.03, 0.22)
	for other in live:
		if other != foe and is_instance_valid(other):
			GunslingerSkillArt._tracer(root, at - from, Kit.hit_point(other) - from, 0.12, pal, 0.04, 0.05, 0.12)


## Time shatters: every mark bursts in a ring of violet shards and a rail star.
func _draw_finale(live: Array[Node3D]) -> void:
	if not is_instance_valid(_field):
		return
	for foe in live:
		var root := K.open(_field as Node3D, Kit.flat(foe.global_position), 1.0, "ChronoShatter", caster.global_position)
		if not root:
			continue
		root.rotation = Vector3.ZERO
		GunslingerSkillArt._flash(root, Vector3.UP * 1.2, 3.0, RAIL, 0.0, 0.4)
		GunslingerSkillArt._shock(root, Vector3.ZERO, 3.5, TIME, 0.0, 0.6)
		root.add(K.mesh("column"), K.GLOW, TIME.merged({"mode": 3, "p1": 5.0, "p2": 0.4, "gain": 0.4}), Vector3.ZERO, Vector3(0.8, 4.0, 0.8), Vector3.ZERO, 0.0, 0.6, {"to": Vector3(0.3, 1.0, 0.3), "fin": 0.02, "fout": 0.3})
