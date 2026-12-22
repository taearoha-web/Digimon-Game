class_name LegendMoves
extends RefCounted
## The two skills of each legend summon (the summoner's Wind Monkey King and
## Poseidon), shared by the hero's summons (Summon) and the AI's (SummonMob).
## A move is an area around the caster ("self", the staff) or around its target
## ("target", the trident): everyone inside takes a multiple of the summon's
## basic hit and may be stunned or frozen. The clip (Skill1 / Skill2 of the glb)
## plays first; the hit lands at [member impact] seconds, when the body comes down.

## kind -> its moves. power = multiples of the summon's basic hit.
const MOVES := {
	"wind_king": [
		{"id": "gale_storm", "name": "พายุวานร", "clip": "skill1", "cd": 9.0, "radius": 5.0, "power": 2.4, "shape": "self", "style": "storm", "impact": 0.55, "lock": 1.1},
		{"id": "staff_quake", "name": "กระบองฟาดพื้น", "clip": "skill2", "cd": 14.0, "radius": 4.6, "power": 3.0, "shape": "self", "style": "quake", "impact": 0.6, "lock": 1.2, "stun": 5.0},
	],
	"poseidon": [
		{"id": "maelstrom", "name": "คลื่นน้ำวน", "clip": "skill1", "cd": 10.0, "radius": 5.0, "power": 2.4, "shape": "target", "style": "whirl", "impact": 0.65, "lock": 1.2, "stun": 5.0},
		{"id": "glacial_bloom", "name": "ผลึกน้ำแข็ง", "clip": "skill2", "cd": 15.0, "radius": 5.0, "power": 3.0, "shape": "target", "style": "ice", "impact": 0.6, "lock": 1.3, "freeze": 5.0},
	],
	"mech_golem": [
		{"id": "piston_punch", "name": "หมัดลูกสูบ", "clip": "punch", "cd": 7.0, "radius": 2.2, "power": 2.6, "shape": "target", "style": "piston", "impact": 0.35, "lock": 0.8, "stun": 1.5},
		{"id": "shock_pulse", "name": "คลื่นช็อตไฟฟ้า", "clip": "stomp", "cd": 10.0, "radius": 4.5, "power": 1.8, "shape": "self", "style": "shock", "impact": 0.55, "lock": 1.0, "taunt": 3.0},
		{"id": "shoulder_rockets", "name": "จรวดไหล่", "clip": "rockets", "cd": 13.0, "radius": 3.2, "power": 2.4, "shape": "target", "style": "rocket", "impact": 0.75, "lock": 1.1},
	],
}
const STYLE_COLORS := {"storm": Color("9affc8"), "quake": Color("e8c08a"), "whirl": Color("5cc8ff"), "ice": Color("bff4ff"),
	"piston": Color("ffc46a"), "shock": Color("7fd4ff"), "rocket": Color("ff9a3c")}

const OWN_WINDUP := ["piston", "shock", "rocket"]
const STEAM := Color("eef3f6")
const SMOKE := Color("5e5650")
const SPARK := Color("ffe2a0")
const ARC := Color("e8f8ff")

const BOLT := Color("2f9bff")
## The star skill whose signature art (StarSignature, combat/star_art) draws a style's
## wind-up and landing (legend_windup / legend_move there, when it has them).
const STYLE_SKILL := {"storm": "moonwolf_pact", "quake": "moonwolf_pact", "whirl": "eclipse_sovereign", "ice": "eclipse_sovereign"}


static func has(kind: String) -> bool:
	return MOVES.has(kind)


static func moves(kind: String) -> Array:
	return MOVES.get(kind, [])


## Strike effects of a move at [param pos]; budget-gated VfxKit helpers only.
static func impact_vfx(parent: Node3D, style: String, pos: Vector3, radius: float) -> void:
	if not is_instance_valid(parent):
		return
	var own := StarSignature.script_for(STYLE_SKILL.get(style, ""))
	if own != null and own.has_method("legend_move") and own.legend_move(parent, style, pos, radius):
		return
	var color: Color = STYLE_COLORS.get(style, Color.WHITE)
	match style:
		"storm":
			VfxKit.vortex(parent, pos, color, 4.0, 0.9)
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), color, radius)
			VfxArt.motes(parent, pos + Vector3(0, 1.0, 0), Color("d8ffe6"), "leaf", 12, 0.5, 2.0, 1.0)
		"quake":
			VfxKit.slam(parent, pos, color, radius)
			VfxKit.spikes(parent, pos, radius * 0.8, color, 8, 1.6)
		"whirl":
			VfxKit.vortex(parent, pos, color, 3.0, 1.0)
			VfxKit.ground_circle(parent, pos, color, radius, 1.2)
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), color, radius)
		"ice":
			ElementFx.ice_field(parent, pos, radius, 2, true)
			VfxKit.spikes(parent, pos, radius * 0.75, color, 9, 2.4)
			ElementFx.shatter(parent, pos + Vector3(0, 1.0, 0), 1.2, 6)
		"piston":
			var hit := pos + Vector3(0, 1.0, 0)
			VfxKit.impact(parent, hit, color, 1.3)
			_smoke(parent, hit, STEAM, 1.6, 0.8, 9)
			VfxKit.impact_ring(parent, pos + Vector3(0, 0.15, 0), color, radius * 0.7, 0.35)
			_cracks(parent, pos, radius * 0.6, 5)
		"shock":
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), color, radius)
			VfxKit.flash(parent, pos + Vector3(0, 1.2, 0), ARC, 1.7, 0.25)
			_arc_ring(parent, pos, radius * 0.9, BOLT, 0.12)
		"rocket":
			VfxKit.impact_ring(parent, pos + Vector3(0, 0.15, 0), color, radius * 0.75, 0.4)
			VfxKit.sparks(parent, pos + Vector3(0, 0.5, 0), SPARK, 14, 5.0, 0.5)
		_:
			VfxKit.shockwave(parent, pos + Vector3(0, 0.1, 0), color, radius)


## The wind-up of a move (cosmetic), [param seconds] before it lands at [param pos].
static func windup_vfx(parent: Node3D, style: String, pos: Vector3, radius: float, seconds: float, caster: Node3D = null) -> void:
	if not is_instance_valid(parent):
		return
	if style in OWN_WINDUP:
		_robot_windup(parent, style, pos, seconds, caster)
		return
	var own := StarSignature.script_for(STYLE_SKILL.get(style, ""))
	if own != null and own.has_method("legend_windup"):
		own.legend_windup(parent, style, pos, radius, seconds, caster)


static func afflict(move: Dictionary, victim: Node, caster: Node3D = null) -> void:
	if victim == null or not is_instance_valid(victim):
		return
	var taunt := float(move.get("taunt", 0.0))
	if taunt > 0.0 and caster != null and is_instance_valid(caster) and victim.has_method("taunt"):
		var chained: bool = victim is Mob and is_instance_valid((victim as Mob)._taunt_chain)
		victim.taunt(caster, taunt)
		if victim is Mob and not chained and is_instance_valid((victim as Mob)._taunt_chain):
			(victim as Mob)._taunt_chain.queue_free()
			(victim as Mob)._taunt_chain = null
	var frozen := float(move.get("freeze", 0.0))
	var stunned := float(move.get("stun", 0.0))
	if frozen > 0.0:
		if victim.has_method("apply_freeze"):
			victim.apply_freeze(frozen)
		elif victim.has_method("apply_slow"):
			victim.apply_slow(frozen)
	elif stunned > 0.0:
		if victim.has_method("apply_stun"):
			victim.apply_stun(stunned)
		elif victim.has_method("apply_slow"):
			victim.apply_slow(stunned * 0.6)


static func _robot_windup(parent: Node3D, style: String, pos: Vector3, seconds: float, caster: Node3D) -> void:
	var robot := MechGolemVisual.of(caster)
	match style:
		"piston":
			if caster != null and VfxBudget.can_decorate(1):
				var at := robot.fist_point() if robot else caster.global_position + Vector3(0, 1.2, 0)
				_smoke(parent, at, STEAM, 0.8, 0.45, 5)
		"shock":
			if caster != null:
				var core := caster.global_position + Vector3(0, 1.2 * caster.global_transform.basis.get_scale().y, 0)
				VfxKit.sparks(parent, core, STYLE_COLORS.shock, 10, 2.5, 0.4)
				_later(parent, seconds * 0.5, func():
					if _casting(caster):
						VfxKit.impact_ring(parent, caster.global_position + Vector3(0, 0.12, 0), ARC, 1.2, 0.3))
		"rocket":
			var flight := clampf(seconds * 0.55, 0.35, 0.7)
			_later(parent, maxf(seconds - flight, 0.0), func():
				if not _casting(caster):
					return
				var from: Array[Vector3] = []
				if robot:
					from = robot.rocket_points()
				if from.size() < 2:
					var top := caster.global_position + Vector3(0, 2.0 * caster.global_transform.basis.get_scale().y, 0)
					var shoulder := caster.global_transform.basis.x.normalized() * 0.4
					from = [top - shoulder, top + shoulder]
				var aim := pos - caster.global_position
				aim.y = 0.0
				var across := aim.cross(Vector3.UP).normalized() if aim.length_squared() > 0.01 else Vector3.RIGHT
				for k in 2:
					var side := -1.0 if k == 0 else 1.0
					_rocket(parent, from[k], pos + across * side * 0.65, flight + 0.04 * float(k), across * side, caster))


static func _casting(caster: Node3D) -> bool:
	if caster == null or not is_instance_valid(caster) or not caster.is_inside_tree():
		return false
	if caster.has_method("is_dead") and caster.is_dead():
		return false
	var robot := MechGolemVisual.of(caster)
	return robot == null or not robot.dying()


static func _later(parent: Node3D, seconds: float, fn: Callable) -> void:
	if seconds <= 0.0:
		fn.call()
		return
	parent.create_tween().tween_interval(seconds).finished.connect(VfxBudget.carry(func():
		if is_instance_valid(parent):
			fn.call()), CONNECT_ONE_SHOT)


static func _rocket(parent: Node3D, from: Vector3, to: Vector3, flight: float, lean: Vector3, caster: Node3D) -> void:
	var holder := Node3D.new()
	parent.add_child(holder)
	holder.global_position = from
	var body := VfxKit._instance(holder, MeshKit.sphere_low(), MeshKit.toon(Color("e4e8ee")), from)
	body.scale = Vector3(0.2, 0.2, 0.56)
	var nose := VfxKit._instance(holder, MeshKit.sphere_low(), MeshKit.toon(Color("e0483a")), from)
	nose.position = Vector3(0, 0, -0.27)
	nose.scale = Vector3(0.17, 0.17, 0.2)
	if VfxBudget.can_decorate(1):
		var glow_mat := VfxKit._glow(Color("ffa030"), 0.95)
		glow_mat.albedo_texture = VfxKit.soft_dot()
		glow_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		var glow := VfxKit._instance(holder, VfxKit.quad(Vector2.ONE * 1.1), glow_mat, from)
		glow.position = Vector3(0, 0, 0.4)
		VfxBudget.track_decoration(glow)
	var trail := VfxKit._particles(holder, from, Color("d9d3cc"), 14, 0.4, false)
	trail.material_override = _smoke_material(Color("d9d3cc"))
	trail.mesh = VfxKit.quad(Vector2.ONE * 0.55)
	trail.direction = Vector3.UP
	trail.spread = 40.0
	trail.initial_velocity_min = 0.1
	trail.initial_velocity_max = 0.5
	trail.gravity = Vector3(0, 0.4, 0)
	trail.scale_amount_min = 0.6
	trail.scale_amount_max = 1.1
	if trail.emitting:
		trail.restart()
	var mid := (from + to) * 0.5 + Vector3.UP * (1.6 + from.distance_to(to) * 0.3) + lean * 0.6
	var tween := holder.create_tween()
	tween.tween_method(func(t: float):
		var at := from.lerp(mid, t).lerp(mid.lerp(to, t), t)
		var ahead := (mid.lerp(to, t) - from.lerp(mid, t))
		holder.global_position = at
		if ahead.length_squared() > 0.0001:
			holder.look_at(at + ahead, Vector3.UP if absf(ahead.normalized().y) < 0.98 else Vector3.RIGHT), 0.0, 1.0, maxf(flight, 0.05))
	tween.tween_callback(VfxBudget.carry(func():
		if is_instance_valid(parent) and parent.is_inside_tree() and _casting(caster):
			VfxKit.impact(parent, to + Vector3(0, 0.45, 0), Color("ffa338"), 1.1)
			ElementFx.flame(parent, to, 0.8, 1.3, 0.45)
			_smoke(parent, to + Vector3(0, 0.6, 0), SMOKE, 1.1, 0.65, 6)
		holder.queue_free()))


static func _arc_ring(parent: Node3D, center: Vector3, radius: float, color: Color, delay: float) -> void:
	_later(parent, delay, func():
		var n := VfxBudget.count(6, 4)
		var phase := randf() * TAU
		for i in n:
			if not VfxBudget.can_decorate(2):
				break
			var a0 := phase + TAU * float(i) / float(n)
			var a1 := phase + TAU * float(i + 1) / float(n)
			var p0 := center + Vector3(cos(a0), 0.0, sin(a0)) * radius + Vector3(0, 0.2, 0)
			var p1 := center + Vector3(cos(a1), 0.0, sin(a1)) * radius + Vector3(0, 0.2, 0)
			VfxArt.painted_lightning(parent, p0, p1, color))


static func _cracks(parent: Node3D, pos: Vector3, length: float, count: int) -> void:
	var phase := randf() * TAU
	for i in VfxBudget.count(count, 2):
		if not VfxBudget.can_decorate():
			break
		var angle := phase + float(i) * TAU / float(count) + randf_range(-0.25, 0.25)
		var mat := VfxKit._glow(Color(0.24, 0.17, 0.11), 0.75, false)
		var crack := VfxKit._instance(parent, MeshKit.box(), mat, pos + Vector3(0, 0.05, 0))
		VfxBudget.track_decoration(crack)
		crack.rotation.y = -angle
		crack.scale = Vector3(0.1, 0.02, 0.08)
		var reach := length * randf_range(0.6, 1.0)
		var tween := crack.create_tween().set_parallel(true)
		tween.tween_property(crack, "scale", Vector3(reach, 0.02, 0.13), 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(crack, "global_position", pos + Vector3(cos(angle), 0.0, sin(angle)) * reach * 0.5 + Vector3(0, 0.05, 0), 0.16)
		tween.chain().tween_property(mat, "albedo_color:a", 0.0, 0.5).set_delay(0.6)
		tween.chain().tween_callback(crack.queue_free)


static func _smoke(parent: Node3D, pos: Vector3, color: Color, size: float, lifetime: float, amount: int) -> void:
	var puff := VfxKit._particles(parent, pos, color, amount, lifetime)
	puff.material_override = _smoke_material(color)
	puff.mesh = VfxKit.quad(Vector2.ONE * 0.9 * size)
	puff.direction = Vector3.UP
	puff.spread = 110.0
	puff.initial_velocity_min = 0.8 * size
	puff.initial_velocity_max = 2.2 * size
	puff.gravity = Vector3(0, 0.6, 0)
	puff.damping_min = 1.5
	puff.damping_max = 2.5
	puff.scale_amount_min = 0.6
	puff.scale_amount_max = 1.1
	if puff.emitting:
		puff.restart()

static var _smoke_materials: Dictionary = {}


static func _smoke_material(color: Color) -> StandardMaterial3D:
	var key := color.to_html(false)
	if _smoke_materials.has(key):
		return _smoke_materials[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(color.r, color.g, color.b, 0.95)
	m.albedo_texture = VfxKit.soft_dot()
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.billboard_keep_scale = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.disable_fog = true
	_smoke_materials[key] = m
	return m
