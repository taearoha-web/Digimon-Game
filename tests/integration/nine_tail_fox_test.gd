extends Node3D
## จิ้งจอกเก้าหาง's body, sculpted and posed in code (NineTailFox, NineTailFoxVisual).
## - At every quality: one shared mesh of one surface (one draw), in the triangle budget,
##   about half of it at the lowest quality; it stands 15 m tall, the tips of its
##   ears a little over.
## - Every move winds up, strikes and comes back to rest with finite bones, inside the
##   box it is culled by, and never under the ground.
## - part_at follows the drawn body: the raised paw, the mouth, the nine tips (the beam's
##   ring, the crown, tail i on FoxMoves' strip i at its moment), and scales with the mob.
## - A flinch never breaks a move; emerge ends at full size; the fall burns away.
## - Two foxes share the mesh, never the material; nothing is left behind.
##   godot --headless --path . res://tests/integration/nine_tail_fox_test.tscn
var checks := 0
var failures := 0

const STEP := 1.0 / 30.0


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)


func _ready() -> void:
	Game.set_process(false)
	var tris: Array[int] = []
	for q in [0, 1, 2]:
		GameSettings.quality = q
		tris.append(_mesh(q))
	check(tris[0] < tris[1] * 0.55, "the lite fox is about half (%d of %d)" % [tris[0], tris[1]])
	for q in [0, 1]:
		GameSettings.quality = q
		_moves(q)
	GameSettings.quality = 1
	_parts()
	_life()
	_fall()
	await _emerge()
	_mirrors()
	await _mob()
	await _leaks()
	_cost()
	print("nine_tail_fox_test: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _fox() -> NineTailFoxVisual:
	var fox := NineTailFoxVisual.make(self, FoxShrineData.monster(FoxShrineData.BOSS))
	fox.set_process(false)
	return fox


func _run(fox: NineTailFoxVisual, secs: float) -> void:
	for i in int(ceil(secs / STEP)):
		fox._process(STEP)


func _mesh(q: int) -> int:
	var m := NineTailFox.mesh()
	check(m != null and m.get_surface_count() == 1, "q%d: one surface, one draw" % q)
	check(NineTailFox.mesh() == m, "q%d: one shared mesh" % q)
	var tris := MeshArrays.triangles(m)
	check(tris > 6000 and tris <= 45000, "q%d: %d triangles in budget" % [q, tris])
	var arrays := m.surface_get_arrays(0)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var on: PackedFloat32Array = arrays[Mesh.ARRAY_CUSTOM0]
	var fine := verts.size() < 65536 and on.size() == verts.size() * 4
	for i in verts.size():
		fine = fine and verts[i].is_finite() and norms[i].is_finite() and absf(norms[i].length() - 1.0) < 0.05
		fine = fine and on[i * 4] >= 0.0 and on[i * 4] < NineTailFox.BONES and on[i * 4 + 1] >= 0.0 and on[i * 4 + 1] < NineTailFox.BONES
		fine = fine and on[i * 4 + 3] >= 0.0 and on[i * 4 + 3] <= NineTailFox.TAILS
	check(fine, "q%d: every vertex finite, with a normal and a bone that exists" % q)
	# Every tail and the whole body are there, and it stands 15 m to its ears.
	var fox := _fox()
	var tails := {}
	var top := 0.0
	var low := 99.0
	for i in verts.size():
		var bone := Vector4(on[i * 4], on[i * 4 + 1], on[i * 4 + 2], on[i * 4 + 3])
		if bone.w > 0.5:
			tails[int(bone.w)] = true
		else:
			var y := fox._place(verts[i], bone).y * fox.fit
			top = maxf(top, y)
			low = minf(low, y)
	check(tails.size() == 9, "q%d: nine tails (%d)" % [q, tails.size()])
	check(top > 15.0 and top < 17.0, "q%d: 15 m tall, its ears a little over (%.1f)" % [q, top])
	check(low > -0.35 and low < 0.3, "q%d: its paws on the ground (%.2f)" % [q, low])
	check(fox.find_children("*", "Light3D", true, false).is_empty() and fox.find_children("*", "GPUParticles3D", true, false).is_empty(), "q%d: no lights, no particles" % q)
	check(fox.find_children("*", "GeometryInstance3D", true, false).size() == 1, "q%d: one thing to draw" % q)
	fox.free()
	return tris


## The pose is sound: finite bones and tails, the skin inside the culling box, not sunk.
func _sound(fox: NineTailFoxVisual) -> String:
	for t in fox._xf:
		if not t.is_finite():
			return "a bone is lost"
	for p in fox._pts:
		if not p.is_finite():
			return "a tail is lost"
	var into := fox.body_mesh.global_transform.affine_inverse()
	for p in fox.skin_points(160):
		if not p.is_finite():
			return "the skin is lost"
		if not NineTailFox.BOX.has_point(into * p):
			return "out of its box at %s" % (into * p)
		# (Lying down, the long fur of its breast is under it.)
		if p.y < -1.5:
			return "under the ground at %s" % p
	return ""


func _moves(q: int) -> void:
	var fox := _fox()
	for kind: String in FoxMoves.MOVES:
		fox.move_windup(kind, FoxMoves.lead(kind))
		check(fox.move == kind, "q%d %s: winds up" % [q, kind])
		var bad := ""
		for i in int(FoxMoves.lead(kind) / STEP) + 6:
			fox._process(STEP)
			bad = bad if bad != "" else _sound(fox)
		check(fox.move == kind, "q%d %s: held until it strikes" % [q, kind])
		fox.move_release(kind, 1.0)
		for i in int(5.0 / STEP):
			fox._process(STEP)
			bad = bad if bad != "" else _sound(fox)
		check(bad == "", "q%d %s: sound all the way (%s)" % [q, kind, bad])
		check(fox.move == "" and fox._at_rest(), "q%d %s: back at rest" % [q, kind])
	fox.roar()
	_run(fox, 0.6)
	check(_sound(fox) == "", "q%d: the roar is sound (%s)" % [q, _sound(fox)])
	# A move begun in the middle of another, and one let go.
	fox.move_windup("moon", 5.0)
	_run(fox, 1.0)
	fox.move_windup("claw", 1.6)
	_run(fox, 0.3)
	check(fox.move == "claw" and _sound(fox) == "", "q%d: one move takes over from another" % q)
	fox.stop_move()
	_run(fox, 0.6)
	check(fox.move == "" and fox._at_rest(), "q%d: a move let go" % q)
	fox.free()


func _parts() -> void:
	var fox := _fox()
	fox.position = Vector3(4, 0, -3)
	fox.rotation.y = 0.7
	_run(fox, 0.2)
	var at := func(part: String) -> Vector3: return fox.to_local(fox.part_at(part))
	var mouth: Vector3 = at.call("mouth")
	var head: Vector3 = at.call("head")
	check(mouth.z > head.z + 3.0 and absf(mouth.x) < 1.2 and mouth.y > 6.0 and mouth.y < head.y, "the mouth is before the head (%s, %s)" % [mouth, head])
	check((at.call("paw_l") as Vector3).x > 1.0 and (at.call("paw_r") as Vector3).x < -1.0, "a paw on each side")
	check((at.call("paw_r") as Vector3).y < 1.0, "the paw stands")
	# The crown: nine tips apart from each other, from one side over the top to the other.
	var apart := INF
	for i in 8:
		var a: Vector3 = at.call("tail%d" % i)
		var b: Vector3 = at.call("tail%d" % (i + 1))
		apart = minf(apart, a.distance_to(b))
		check(a.x < b.x, "tail %d stands left of tail %d as you face it" % [i, i + 1])
	check(apart > 2.5, "the tails stand clear of each other (%.1f m)" % apart)
	check((at.call("tail4") as Vector3).y > 14.0, "the middle tail rises over its head (%.1f)" % (at.call("tail4") as Vector3).y)
	# Constantly flowing.
	var was: Vector3 = at.call("tail2")
	_run(fox, 0.5)
	check(was.distance_to(at.call("tail2")) > 0.1, "the tails flow at rest")
	# The claw: up beside the head, then down in front.
	fox.move_windup("claw", FoxMoves.lead("claw"))
	_run(fox, FoxMoves.lead("claw"))
	check((at.call("paw_r") as Vector3).y > 8.0, "the claw is raised (%.1f)" % (at.call("paw_r") as Vector3).y)
	fox.move_release("claw", 0.6)
	_run(fox, 0.2)
	check((at.call("paw_r") as Vector3).y < 2.0 and (at.call("paw_r") as Vector3).z > 5.0, "the claw comes down in front (%s)" % at.call("paw_r"))
	_run(fox, 3.0)
	# The rain: the mouth to the sky.
	var level: Vector3 = at.call("mouth")
	fox.move_windup("rain", FoxMoves.lead("rain"))
	_run(fox, FoxMoves.lead("rain"))
	check((at.call("mouth") as Vector3).y > level.y + 3.0, "it howls at the sky")
	fox.move_release("rain")
	_run(fox, 3.0)
	# The beam: nine tips in a ring round the head, before the body.
	fox.move_windup("beam", FoxMoves.lead("beam"))
	_run(fox, FoxMoves.lead("beam"))
	var ahead := true
	for i in 9:
		ahead = ahead and (at.call("tail%d" % i) as Vector3).z > 0.0
	check(ahead, "all nine tips point forward")
	fox.move_release("beam")
	_run(fox, 3.5)
	# The tails: each lies on its own strip when that strip strikes, not before.
	fox.move_windup("tails", FoxMoves.lead("tails"))
	_run(fox, FoxMoves.lead("tails"))
	var lowest := INF
	for i in 9:
		lowest = minf(lowest, (at.call("tail%d" % i) as Vector3).y)
	check(lowest > 9.0, "all nine tails stand over it (%.1f)" % lowest)
	fox.move_release("tails", 1.5)
	var hits := FoxMoves.plan("tails", Vector3.ZERO, Vector3(0, 0, 1), [], RandomNumberGenerator.new())
	check(hits.size() == 9, "nine strips")
	var clock := 0.0
	var next := 0
	while next < 9 and clock < 3.0:
		if clock >= float(hits[next].at) + 0.1:
			var tip: Vector3 = at.call("tail%d" % next)
			var strip: Vector3 = hits[next].dir
			var off := absf(Vector2(tip.x, tip.z).cross(Vector2(strip.x, strip.z)))
			check(tip.y < 3.0 and off < 3.0 and Vector2(tip.x, tip.z).dot(Vector2(strip.x, strip.z)) > 8.0, "tail %d lies on strip %d (%.1f m off, %.1f up)" % [next, next, off, tip.y])
			if next < 7:
				check((at.call("tail%d" % (next + 2)) as Vector3).y > 4.0, "tail %d still waits its turn" % (next + 2))
			next += 1
		fox._process(1.0 / 60.0)
		clock += 1.0 / 60.0
	_run(fox, 3.5)
	# The moon: the biggest it gets.
	var tall: Vector3 = at.call("tail4")
	fox.move_windup("moon", FoxMoves.lead("moon"))
	_run(fox, FoxMoves.lead("moon"))
	check((at.call("tail4") as Vector3).y > tall.y + 3.0 and (at.call("head") as Vector3).y > head.y + 1.5, "the moon's pose is its tallest")
	fox.move_release("moon")
	_run(fox, 4.0)
	check(fox.skin_points(60).size() == 60, "places over the skin for the fire to rise from")
	# A smaller or larger mob: the parts go with it.
	fox.scale = Vector3.ONE * 0.5
	check(fox.part_at("head").y < 6.0, "the parts scale with the body")
	fox.free()


func _life() -> void:
	var fox := _fox()
	fox.move_windup("moon", 5.0)
	_run(fox, 2.0)
	var before := fox.part_at("tail4")
	for i in 20:
		fox.action("hurt", 200)
		fox.flash()
		_run(fox, 0.1)
	check(fox.move == "moon" and before.distance_to(fox.part_at("tail4")) < 5.0, "a crowd's blows do not break a move")
	fox.stop_move()
	_run(fox, 1.0)
	fox.action("attack", 700)
	_run(fox, 0.35)
	check(fox.move == "attack" and _sound(fox) == "", "the basic blow snaps")
	_run(fox, 1.5)
	check(fox.move == "", "and is over")
	# The casts of common bosses find a move of its own.
	fox.cast_windup(1.0, 0.3, "attack", "raise")
	_run(fox, 0.5)
	check(_sound(fox) == "" and fox.cast_point("mouth").is_finite(), "a common boss cast has a pose")
	fox.cast_release(0.4)
	_run(fox, 3.0)
	fox.set_enraged(true)
	check(fox.enraged, "the last rage")
	_run(fox, 0.2)
	check(float(fox.mat.get_shader_parameter("blaze")) > 0.7, "its eyes burn in rage")
	fox.set_enraged(false)
	# Turning on the spot.
	for i in 30:
		fox.rotation.y += 0.08
		fox._process(STEP)
	check(_sound(fox) == "", "it turns soundly")
	fox.free()


func _fall() -> void:
	var fox := _fox()
	fox.set_enraged(true)
	fox.move_windup("moon", 5.0)
	_run(fox, 2.0)
	fox.hold("die")
	check(not fox.enraged and fox.current == "die", "the rage dies with it")
	_run(fox, 1.1)
	check(fox.part_at("head").y < 7.5 and _sound(fox) == "", "it lies down (head at %.1f m) %s" % [fox.part_at("head").y, _sound(fox)])
	check(fox.mat.shader == NineTailFox.SHADER, "whole a moment")
	fox.move_windup("claw", 1.0)
	fox.action("attack", 500)
	fox.roar()
	_run(fox, 1.0)
	check(fox.move == "die" and fox.part_at("head").y < 7.5, "nothing wakes it")
	check(fox.mat.shader == NineTailFox.MELT and float(fox.mat.get_shader_parameter("melt")) > 0.2, "it burns away")
	_run(fox, NineTailFoxVisual.MELT_SECS)
	check(not fox.body_mesh.visible, "nothing is left of it")
	fox.free()


func _emerge() -> void:
	var fox := _fox()
	fox.set_process(true)
	fox.emerge(1.0)
	fox._process(0.0)
	check(fox.body_mesh.scale.x < 0.1 * fox.fit, "it comes from nothing")
	await get_tree().create_timer(2.2).timeout
	check(absf(fox.body_mesh.scale.x - fox.fit) < 0.05 and fox.move == "", "it stands at its full size")
	var open := true
	for k in fox._open:
		open = open and absf(k - 1.0) < 0.01
	check(open, "nine tails unfurled")
	fox.free()


func _mirrors() -> void:
	var a := _fox()
	var b := _fox()
	check(a.body_mesh.mesh == b.body_mesh.mesh and a.mat != b.mat, "two foxes: one mesh, a material each")
	b.move_windup("claw", 1.0)
	_run(b, 1.0)
	check(a.part_at("paw_r").y < 1.0 and b.part_at("paw_r").y > 8.0, "each has its own pose")
	a.free()
	b.free()


## The Mob makes this body for the boss.
func _mob() -> void:
	var mob := Mob.new()
	mob.setup(FoxShrineData.BOSS, FoxShrineData.BOSS_LEVEL, Vector3.ZERO, null)
	add_child(mob)
	mob.set_physics_process(false)
	await get_tree().create_timer(0.6).timeout
	check(mob.visual is NineTailFoxVisual, "the Mob wears it")
	if mob.visual is NineTailFoxVisual:
		var fox := mob.visual as NineTailFoxVisual
		check(absf(fox.height - 15.0) < 0.01, "15 m tall (%.1f)" % fox.height)
		check(fox.part_at("mouth").distance_to(mob.global_position) < 20.0 and fox.part_at("mouth").y > 5.0, "its mouth is where it should be (%s)" % fox.part_at("mouth"))
	mob.free()


func _leaks() -> void:
	await get_tree().process_frame
	var nodes := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	var orphans := Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)
	for i in 6:
		var fox := _fox()
		fox.emerge(0.5)
		fox.set_enraged(true)
		fox.flash()
		fox.move_windup("beam", 1.0)
		_run(fox, 0.3)
		fox.hold("die")
		_run(fox, 4.5)
		fox.free()
	await get_tree().process_frame
	await get_tree().process_frame
	check(Performance.get_monitor(Performance.OBJECT_NODE_COUNT) <= nodes, "no nodes left behind")
	check(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT) <= orphans, "no orphans left behind")


## What a frame's posing costs (told, not judged: machines differ).
func _cost() -> void:
	var fox := _fox()
	fox.move_windup("tails", 2.0)
	var t0 := Time.get_ticks_usec()
	for i in 300:
		fox._process(1.0 / 60.0)
	print("nine_tail_fox_test: %.0f us of posing a frame" % ((Time.get_ticks_usec() - t0) / 300.0))
	fox.free()
