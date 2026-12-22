extends Node3D
## Exercise rendered weapon geometry against posed hand bones, across all
## equipment tiers, every hero body (ChibiBodies) and the KayKit rig. Uses an isolated
## test data directory.
var checks := 0
var failures: Array[String] = []
## The strumming hand's palm from the lute's strumming line, in metres.
const STRUM_TOLERANCE := 0.03
## The bow's string behind its grip, in bow model units (WeaponPoses draws from it).
const BOW_STRING_BACK := 0.095
## A bow drawn in code (Arsenal) keeps its string where its own file says.
const BowArms := preload("res://characters/regalia/arms/bow_arms.gd")
## Worst main-hand grip / spear support / bow string / lute strum per body, and the
## furthest the drawing hand gets behind the bow's resting string, in metres.
const BODY_LIMITS := {
	"chibi_boy": {"grip": 0.0021, "shaft": 0.0021, "string": 0.0023, "strum": 0.0007, "draw": 0.1077},
	"chibi_girl": {"grip": 0.0021, "shaft": 0.0013, "string": 0.0023, "strum": 0.0004, "draw": 0.0915},
	"kaykit": {"grip": 0.0021, "shaft": 0.0064, "string": 0.0033, "strum": 0.0091, "draw": 0.0916},
	"other": {"grip": 0.0021, "shaft": 0.010, "string": 0.005, "strum": 0.005, "draw": 0.112},
}
var max_grip_error := 0.0
var max_support_error := 0.0
var min_torso_clearance := 9.0
var min_pole_up := 1.0
var _source_grips: Dictionary = {}
## Worst errors per body (every chibi body of both genders, and the KayKit rig):
## main-hand grip, support hand (spear shaft, bow string, lute strings), spear clearance.
var per_body: Dictionary = {}


func note(body: String, key: String, value: float, worse_is_lower := false) -> void:
	if not per_body.has(body):
		per_body[body] = {"grip": 0.0, "shaft": 0.0, "string": 0.0, "strum": 0.0, "clear": 9.0, "draw": -9.0, "draw_front": 9.0}
	var stats: Dictionary = per_body[body]
	stats[key] = minf(stats[key], value) if worse_is_lower else maxf(stats[key], value)


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures.append(message)
		if failures.size() <= 30:
			printerr("FAIL: ", message)


func pose(hero: HeroVisual, clip: String, fraction: float) -> void:
	hero.release()
	hero.play(clip, 0.0)
	hero.anim.seek(hero.anim.get_animation(hero.current).length * fraction, true)
	hero.anim.pause()
	hero._skeleton.force_update_all_bone_transforms()


## Smallest distance from the spear's shaft line (butt to tip) to the hips-neck
## axis, in units of a conservative torso radius (0.3 x shoulder span). Below 1
## means the shaft passes through the body.
func torso_clearance(hero: HeroVisual, asset: Node3D) -> float:
	var s := hero._skeleton
	var chibi := s.find_bone("RightHand") >= 0
	var bone := func(n: String) -> Vector3:
		return s.global_transform * s.get_bone_global_pose(s.find_bone(n)).origin
	var low: Vector3 = bone.call("Hips" if chibi else "hips")
	var high: Vector3 = bone.call("Neck" if chibi else "head")
	var radius := 0.3 * (bone.call("LeftUpperArm" if chibi else "upperarm.l") as Vector3).distance_to(bone.call("RightUpperArm" if chibi else "upperarm.r"))
	var span := Vector2(INF, -INF)
	# A spear drawn in code is one mesh: the asset itself, with no children to look through.
	var meshes: Array = asset.find_children("*", "MeshInstance3D", true, false)
	if asset is MeshInstance3D:
		meshes.append(asset)
	for mi in meshes:
		var m := mi as MeshInstance3D
		var t := asset.global_transform.affine_inverse() * m.global_transform
		var b := t * m.get_aabb()
		span = Vector2(minf(span.x, b.position.y), maxf(span.y, b.end.y))
	var transform := posed_transform(asset)
	var best := INF
	for k in 41:
		var p := transform * Vector3(0, lerpf(span.x, span.y, float(k) / 40.0), 0)
		var on_axis := Geometry3D.get_closest_point_to_segment(p, low, high)
		best = minf(best, p.distance_to(on_axis) / radius)
	return best


func palm(hero: HeroVisual, side: String) -> Vector3:
	return hero._skeleton.global_transform * hero._skeleton.get_bone_global_pose(hero._skeleton.find_bone("handslot." + side)).origin


func held(hero: HeroVisual, kind: String) -> Node3D:
	return hero._skeleton.find_child("Held_" + kind + "_*", true, false) as Node3D


## BoneAttachment updates at the render boundary. Use the bone's current pose
## here so hundreds of deterministic samples need not wait hundreds of frames.
## Actual attachment updates are also checked in the rendered review fixture.
func posed_transform(node: Node3D) -> Transform3D:
	var attachment: Node = node
	while not attachment is BoneAttachment3D:
		attachment = attachment.get_parent()
	var skeleton := attachment.get_parent() as Skeleton3D
	var relative := (attachment as Node3D).global_transform.affine_inverse() * node.global_transform
	return skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(attachment.bone_name)) * relative


## Which way the lamp hangs from the pole, measured on the shapes themselves: the imported
## lantern has its bulb on its own +X, the drawn ones on -X.
func lamp_side(asset: Node3D) -> Vector3:
	var box := AABB()
	var first := true
	var meshes: Array = asset.find_children("*", "MeshInstance3D", true, false)
	if asset is MeshInstance3D:
		meshes.append(asset)
	for mi: MeshInstance3D in meshes:
		var one := asset.global_transform.affine_inverse() * mi.global_transform * mi.get_aabb()
		box = one if first else box.merge(one)
		first = false
	var centre := box.get_center()
	return (posed_transform(asset).basis * Vector3(centre.x, 0, centre.z)).normalized()


func grip(item: Node3D, kind: String) -> Vector3:
	# Merging removes individual handle nodes. Read the reference grip from the
	# unchanged source GLB, then use the actual held model's current bone pose.
	# field_efficiency_test separately checks every triangle/material survives merging.
	var look := String(item.name).trim_prefix("Held_")
	if kind == TwinPistols.KIND:
		# The gunslinger's pistols (TwinPistols) are built in code with their grip at the
		# model's origin: no source model.
		return posed_transform(item.get_child(0).get_child(0) as Node3D).origin
	if kind == "wraps":
		# The Muay Thai fighter's knuckle dusters (HandWraps) are mounted at the grip (the
		# Grip pivot's origin) and fitted from there onto the hand (knuckles_off_hand): no
		# source model.
		return posed_transform(item.get_child(0) as Node3D).origin
	if kind == "shield" or not ResourceLoader.exists(WeaponKit.MODEL_DIR + look + ".glb"):
		# Built in code (TwinCrescents, GearedHammer, GearedUmbrella, the shields of shield_arms.gd): the grip is the origin.
		return posed_transform(item.get_child(0).get_child(0) as Node3D).origin
	if not _source_grips.has(look):
		var source := (load(WeaponKit.MODEL_DIR + look + ".glb") as PackedScene).instantiate() as Node3D
		_source_grips[look] = _source_grip(source, kind)
		source.free()
	var model := item.get_child(0).get_child(0).get_child(0) as Node3D
	return posed_transform(model) * (_source_grips[look] as Vector3)


## Where a held pair of knuckle dusters sits, posed, against the hand's own size (the
## hand bone root's distance from the grip): [fist, knuckles]. fist: the fitted fist's
## centre (HandWraps.HAND_CENTRE through the fitted root) from the hand bone's root.
## knuckles: the knuckle bar's middle (HandWraps.KNUCKLES) from the middle finger's
## first bone (its middle, where the ring goes) on the chibi rigs; KayKit's mitt has no
## finger bones, so there it is the bar from the hand's root (-1 when neither).
func knuckles_off_hand(hero: HeroVisual, item: Node3D, side: String) -> Array:
	var s := hero._skeleton
	var chibi := s.find_bone("RightHand" if side == "r" else "LeftHand") >= 0
	var hand := s.find_bone("RightHand" if side == "r" else "LeftHand")
	if hand < 0:
		hand = s.find_bone("hand." + side)
	var root := item.get_child(0).get_child(0) as Node3D
	var fitted := posed_transform(root)
	var hand_at := s.global_transform * s.get_bone_global_pose(hand).origin
	var size := maxf(posed_transform(item.get_child(0) as Node3D).origin.distance_to(hand_at), 0.001)
	var bar := fitted * HandWraps.KNUCKLES
	var finger := hand_at
	if chibi:
		var prefix := "Right" if side == "r" else "Left"
		var a := s.find_bone(prefix + "Middle1")
		var b := s.find_bone(prefix + "Middle2")
		if a < 0 or b < 0:
			return [(fitted * HandWraps.HAND_CENTRE).distance_to(hand_at) / size, -1.0]
		finger = s.global_transform * ((s.get_bone_global_pose(a).origin + s.get_bone_global_pose(b).origin) * 0.5)
	return [(fitted * HandWraps.HAND_CENTRE).distance_to(hand_at) / size, bar.distance_to(finger) / size]


func _source_grip(item: Node3D, kind: String) -> Vector3:
	match kind:
		"dagger", "greatshield", "scepter", "lute":
			# Authored / imported with the grip at the origin.
			return Vector3.ZERO
		"sword":
			for node in item.find_children("*", "MeshInstance3D", true, false):
				var mesh := node as MeshInstance3D
				var box := mesh.get_aabb()
				if box.size.y > 0.16 and box.size.y < 0.19 and box.size.x < 0.05 and box.get_center().length() < 0.01:
					return MeshMerge._relative(mesh, item) * box.get_center()
			assert(false, "sword grip missing")
		"bow":
			for node in item.find_children("*", "MeshInstance3D", true, false):
				var mesh := node as MeshInstance3D
				var box := mesh.get_aabb()
				if box.size.y > 0.10 and box.size.y < 0.14 and box.size.x < 0.055 and box.size.x > 0.03 and box.get_center().length() < 0.005:
					return MeshMerge._relative(mesh, item) * box.get_center()
			assert(false, "bow grip missing")
		"shield":
			for node in item.find_children("*", "MeshInstance3D", true, false):
				var mesh := node as MeshInstance3D
				var box := mesh.get_aabb()
				if box.size.x > 0.18 and box.size.x < 0.23 and box.size.y < 0.05 and box.get_center().z < -0.055:
					return MeshMerge._relative(mesh, item) * box.get_center()
			assert(false, "shield handle missing")
	var bottom: MeshInstance3D
	var top: MeshInstance3D
	for node in item.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		var box := mesh.get_aabb()
		var centre := box.get_center()
		if box.size.y < 0.013 and box.size.x > 0.035 and box.size.x < 0.07 and absf(centre.y) < 0.096 and absf(centre.x) < 0.005 and absf(centre.z) < 0.005:
			if bottom == null or centre.y < bottom.get_aabb().get_center().y:
				bottom = mesh
			if top == null or centre.y > top.get_aabb().get_center().y:
				top = mesh
	assert(bottom != null and top != null, "grip wraps missing: " + kind)
	return (MeshMerge._relative(bottom, item) * bottom.get_aabb().get_center() + MeshMerge._relative(top, item) * top.get_aabb().get_center()) * 0.5


func _ready() -> void:
	Game.set_process(false)
	GameSettings.quality = 1
	var rng := RandomNumberGenerator.new()
	rng.seed = 710
	var families: Array[StringName] = [ClassData.LEGACY]
	families.append_array(ClassData.IDS)
	# Every body (ChibiBodies) of both genders: they share their original's skeleton
	# and clips but have their own bone lengths, so each holds its weapons with its
	# own baked poses. WEAPON_MOTION_ONLY="g:b" limits a run to one body (development).
	var bodies: Array = []
	for gender in 2:
		for body in ChibiBodies.count(gender):
			bodies.append([gender, body])
	bodies.append([2, 0])
	var only := OS.get_environment("WEAPON_MOTION_ONLY")
	if only != "":
		bodies = bodies.filter(func(b: Array) -> bool: return "%d:%d" % [b[0], b[1]] in only.split(","))
	for entry in bodies:
		var rig: int = entry[0]
		var look := {} if rig == 2 else {"gender": rig, "body": entry[1]}
		var body_tag := "kaykit" if rig == 2 else ChibiBodies.path(look).get_file().get_basename()
		for family in families:
			var hero := HeroVisual.new()
			add_child(hero)
			hero.setup(family, "", true, {}, look)
			hero.set_process(false)
			var kind := String(ClassData.get_class_data(family).weapon_kind)
			var tag := "%s %s" % [body_tag, family]
			var attack := String(ClassData.get_class_data(family).attack.anims[0])
			for tier in 10:
				hero.equip = {"weapon": ItemData.generate(tier * 10 + 5, family, rng, 0, "weapon")}
				hero.equip.weapon["plus"] = 0
				hero.refresh()
				for clip in ["Idle", "Running_A", attack]:
					pose(hero, clip, 0.35)
					var error := grip(held(hero, kind), kind).distance_to(palm(hero, WeaponGrip.hand_for(kind).trim_prefix("handslot.")))
					max_grip_error = maxf(max_grip_error, error)
					note(body_tag, "grip", error)
					check(error < 0.015, "%s tier%d %s actual grip %.4fm" % [tag, tier, clip, error])
					if family == &"muaythai":
						# The knuckle dusters on both fists: the fist centred on the hand and
						# the knuckle bar on the finger line. KayKit's mitt has no finger bones
						# and its hand bone's root sits deep in the wrist: the dusters ride on
						# the round mitt's face (KAYKIT_FIST, KAYKIT_SIZE), about 1.8 of its
						# short hand lengths out from that root.
						var fist_limit := 0.6 if rig != 2 else 1.0
						var bar_limit := 0.6 if rig != 2 else 2.2
						var off := knuckles_off_hand(hero, held(hero, kind), "r")
						check(float(off[0]) < fist_limit, "%s tier%d %s the right knuckle dusters sit on the fist (%.2f hand lengths off)" % [tag, tier, clip, off[0]])
						check(float(off[1]) < bar_limit, "%s tier%d %s the right knuckle bar sits on the knuckles (%.2f hand lengths off)" % [tag, tier, clip, off[1]])
						# The second pair, on the left fist.
						var left := hero._skeleton.find_children("Held_wraps_*", "BoneAttachment3D", false, false).filter(func(n): return (n as BoneAttachment3D).bone_name == "handslot.l")
						check(left.size() == 1, "%s tier%d knuckle dusters on the left fist" % [tag, tier])
						if left.size() == 1:
							error = grip(left[0], "wraps").distance_to(palm(hero, "l"))
							note(body_tag, "grip", error)
							check(error < 0.015, "%s tier%d %s left knuckle dusters grip %.4fm" % [tag, tier, clip, error])
							off = knuckles_off_hand(hero, left[0], "l")
							check(float(off[0]) < fist_limit, "%s tier%d %s the left knuckle dusters sit on the fist (%.2f hand lengths off)" % [tag, tier, clip, off[0]])
							check(float(off[1]) < bar_limit, "%s tier%d %s the left knuckle bar sits on the knuckles (%.2f hand lengths off)" % [tag, tier, clip, off[1]])
					if family == &"warrior":
						error = grip(held(hero, "shield"), "shield").distance_to(palm(hero, "l"))
						note(body_tag, "grip", error)
						check(error < 0.015, "%s tier%d shield back handle %.4fm" % [tag, tier, error])
			# Sample whole loops, not just a favourable screenshot phase.
			var clips := ["Idle", "Running_A", "Walking_A"]
			if rig != 2:
				clips.append_array(["Fly_Hover", "Fly_Forward"])
			if family in [&"archer", &"lancer"]:
				clips.append(attack)
			if family == &"lancer":
				for clip in hero.anim.get_animation_list():
					if (String(clip).begins_with("2H_Melee_") or String(clip).begins_with("Martial_") or clip in ["Blocking", "Block_Attack"]) and clip not in clips:
						clips.append(String(clip))
			if family == &"archer":
				clips.append("2H_Ranged_Shooting")
			if family == &"bard":
				# The lute stays on the neck through the stance and every clip it plays.
				for clip in ["Spellcasting"] + WeaponPoses.BARD_LEFT_CLIPS:
					if clip not in clips:
						clips.append(clip)
			for clip in clips:
				var last: Array[Quaternion] = []
				for frame in 61:
					pose(hero, clip, float(frame) / 60.0)
					var asset := held(hero, kind).get_child(0).get_child(0).get_child(0) as Node3D
					if family in [&"mage", &"summoner"]:
						var up := posed_transform(asset).basis.y.normalized().dot(Vector3.UP)
						min_pole_up = minf(min_pole_up, up)
						check(up > 0.94, "%s %s frame%d pole upright %.3f" % [tag, clip, frame, up])
						if family == &"summoner":
							check(lamp_side(asset).z > 0.9, "%s %s lantern hangs in front" % [tag, clip])
					if family == &"warrior":
						var shield := held(hero, "shield").get_child(0).get_child(0).get_child(0) as Node3D
						check(posed_transform(shield).basis.z.normalized().x > 0.65, "%s %s shield face outward" % [tag, clip])
						check(posed_transform(shield).basis.y.normalized().y > 0.65, "%s %s shield top upright" % [tag, clip])
					if family == &"lancer":
						var offset := palm(hero, "l") - palm(hero, "r")
						var axis := posed_transform(asset).basis.y.normalized()
						var error := (offset - axis * offset.dot(axis)).length()
						max_support_error = maxf(max_support_error, error)
						note(body_tag, "shaft", error)
						check(error < 0.035, "%s %s frame%d support hand %.4fm from shaft" % [tag, clip, frame, error])
						# The whole shaft, tail included, must pass outside the torso.
						var clearance := torso_clearance(hero, asset)
						min_torso_clearance = minf(min_torso_clearance, clearance)
						note(body_tag, "clear", clearance, true)
						# Walking, standing, thrusts and slashes must clear it fully; the
						# short guard/skill swings may graze the torso's edge.
						var needed := 0.55 if (String(clip).begins_with("Martial_") or String(clip).begins_with("Block")) else 1.0
						check(clearance > needed, "%s %s frame%d spear shaft clears the torso (%.2f)" % [tag, clip, frame, clearance])
					if family == &"archer" and String(clip).begins_with("2H_Ranged_"):
						var bow_basis := posed_transform(asset).basis.orthonormalized()
						check(bow_basis.y.dot(Vector3.UP) > 0.995 and bow_basis.z.dot(Vector3.BACK) > 0.995, tag + " bow stays upright and aims forward")
						var hands := palm(hero, "r") - palm(hero, "l")
						note(body_tag, "string", Vector2(hands.x, hands.y).length())
						# How far behind the bow's resting string the drawing hand is (the
						# string model does not bend with the draw): + behind, - in front.
						var gap := -hands.z - posed_transform(asset).basis.z.length() * (BowArms.STRING if asset.name == &"Art" else BOW_STRING_BACK)
						note(body_tag, "draw", gap)
						note(body_tag, "draw_front", gap, true)
						check(Vector2(hands.x, hands.y).length() < 0.035 and hands.z < -0.04, tag + " drawing hand aligned behind bow string")
					if family == &"bard" and (clip == "Spellcasting" or clip in ["Idle", "Running_A", "Walking_A", "Fly_Hover", "Fly_Forward"]):
						# The right hand strums over the strings: its distance from the
						# strumming line (across the strings, below the rosette).
						var lute := posed_transform(asset)
						var across := lute.basis.x.normalized()
						# (BARD_HOLD speaks in held units: each lute's own scale within its grip,
						# the .glb's or the Arsenal's, turns them into the mesh's.)
						var lute_grip := held(hero, kind).get_child(0) as Node3D
						var lute_scale := (lute_grip.global_transform.affine_inverse() * asset.global_transform).basis.x.length()
						var strum := lute * ((WeaponPoses.BARD_HOLD["chibi" if rig != 2 else "kaykit"].strum as Vector3) / lute_scale)
						var miss := palm(hero, "r") - strum
						var strum_error := (miss - across * miss.dot(across)).length()
						note(body_tag, "strum", strum_error)
						check(strum_error < STRUM_TOLERANCE, "%s %s frame%d strumming hand %.4fm off the strings" % [tag, clip, frame, strum_error])
					var rotations: Array[Quaternion] = []
					for bone in hero._skeleton.get_bone_count():
						var name := hero._skeleton.get_bone_name(bone)
						if name.contains("Arm") or name.contains("arm.") or name.contains("wrist.") or name in ["RightHand", "LeftHand", "hand.r", "hand.l"]:
							var rotation := hero._skeleton.get_bone_pose_rotation(bone)
							check(rotation.is_finite(), "%s %s finite arm pose" % [tag, clip])
							if not last.is_empty():
								check(absf(rotation.dot(last[rotations.size()])) > cos(0.65 / 2.0), "%s %s frame%d arm flip %s" % [tag, clip, frame, name])
							rotations.append(rotation)
					last = rotations
			pose(hero, "Running_A", 0.25)
			hero.play("Running_A", 0.0, 1.0)
			hero.play("Running_A", 0.0, 1.5)
			check(is_equal_approx(hero.anim.speed_scale, 1.5), tag + " running speed responds without restarting")
			var before: Array[Transform3D] = []
			for bone in hero._skeleton.get_bone_count():
				before.append(hero._skeleton.get_bone_pose(bone))
			var skill: Dictionary = ClassData.pool(family)[0]
			hero.skill_action(skill, 0.3)
			for bone in before.size():
				check(before[bone].is_equal_approx(hero._skeleton.get_bone_pose(bone)), tag + " no initial cast pop")
			hero._advance_skill_motion(0.3)
			var cast := hero.anim.get_animation(hero.current)
			var expected := WeaponPoses._frame(cast, hero._skeleton, WeaponPoses._track_map(cast, hero._skeleton), hero.anim.current_animation_position)
			for bone in before.size():
				var name := hero._skeleton.get_bone_name(bone)
				if name.contains("Leg") or name.contains("Foot") or name.contains("leg.") or name.contains("foot."):
					check(expected[bone].is_equal_approx(hero._skeleton.get_bone_pose(bone)), tag + " standing cast clears the running leg pose: " + name)
			hero.play("Running_A", 0.15, 1.2)
			hero._advance_skill_motion(float(SkillChoreography.cue_for(skill).recovery) + 0.01)
			check(hero.current == "Running_A" and is_equal_approx(hero.anim.speed_scale, 1.2), tag + " resumes latest movement after recovery")
			hero.free()
			print("CHECKED: ", tag)
	for body in per_body:
		var b: Dictionary = per_body[body]
		# The originals keep their measured worst (their baked poses are unchanged); the
		# other bodies grip as well and keep the support hand within 1 cm of the shaft,
		# 5 mm of the bow string and the lute's strings.
		var limit: Dictionary = BODY_LIMITS.get(body, BODY_LIMITS.other)
		for key in limit:
			check(float(b[key]) <= float(limit[key]), "%s worst %s %.4fm over %.4fm" % [body, key, b[key], limit[key]])
		check(float(b.draw_front) > -0.0065, "%s drawing hand %.4fm in front of the bow string" % [body, b.draw_front])
		print("BODY %-15s grip %.4f  spear-support %.4f  bow-string %.4f  lute-strum %.4f  spear-clearance %.2f  bow-draw %.4f..%.4f" % [body, b.grip, b.shaft, b.string, b.strum, b.clear, b.draw_front, b.draw])
	print("WEAPON MOTION: %s | %d checks, %d failures | max grip %.4fm, support %.4fm, min pole up %.4f, spear torso clearance %.2f" % ["PASS" if failures.is_empty() else "FAIL", checks, failures.size(), max_grip_error, max_support_error, min_pole_up, min_torso_clearance])
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		FileAccess.open(args[0], FileAccess.WRITE).store_string(JSON.stringify({"checks": checks, "failures": failures, "grip_error": max_grip_error, "support_error": max_support_error, "pole_up": min_pole_up}, "\t"))
	get_tree().quit(0 if failures.is_empty() else 1)
