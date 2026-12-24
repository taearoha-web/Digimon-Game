extends Node3D
## Who draws a skill, and the casters' shared art.
## - Every active skill of all 15 classes is drawn by somebody: its own signature
##   (SkillSignature, StarSignature, GodSkillArt), its class's own art file, or the shared
##   layers; its release really leaves something to see on the field (_everybody_shows).
## - The shared class layers (CasterArt for the Mage, Priest and Summoner, BardSkillArt for
##   the Bard, both on NaturalArt) stay out of a skill that has its own art. Today every
##   skill of these four has one, so the layers themselves are measured on stand-ins: the
##   same skills under an id without a signature. They build at high quality, fewer under
##   memory pressure and on low quality, the art never touches the skill's combat data, and
##   150 casts leave no nodes or reservations behind.

const FAMILIES := [&"mage", &"priest", &"summoner", &"bard"]
## These run their own sequences (and dedicated tests); SkillShow skips them.
const SEQUENCES := ["armageddon", "thunder_storm", "judgment_ray"]
var failures := 0
var checks := 0


func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", why)


func _ready() -> void:
	Game.set_process(false)
	GameSettings.load_settings()
	BardSkillArt.warm_geometry()
	check(CasterArt._meshes.size() == CasterArt.KINDS.split(" ").size(), "the shared caster geometry is finite and warm")
	var skills: Array[Dictionary] = []
	for family in FAMILIES:
		var before := skills.size()
		for skill in ClassData.pool(family):
			if not String(skill.id) in SEQUENCES:
				skills.append(skill)
		# Every class: 8 skill lines (1..3 stages each) and 5 star skills.
		check(skills.size() - before >= 8 + 5 - SEQUENCES.size(), "%s's skills selected (%d)" % [family, skills.size() - before])
	check(skills.size() >= FAMILIES.size() * 20, "all four classes' skills selected (%d)" % skills.size())
	await _everybody_shows()
	# --- the shared layers: out of a skill with its own art, measured on its stand-in --
	var stand_ins: Array[Dictionary] = []
	for skill in skills:
		if GodSkillArt.owns(skill):
			check(await _cast(skill) == 0, "%s: the class layers stay out of its own art" % skill.id)
		if not skill.has("star"):
			var other: Dictionary = skill.duplicate(true)
			other["id"] = String(skill.id) + "_qa"
			SkillShow._families[other.id] = SkillShow.family_of(skill)
			stand_ins.append(other)
	skills = stand_ins
	check(skills.size() >= 60 and not skills.any(func(s: Dictionary) -> bool: return GodSkillArt.owns(s)), "stand-ins nobody else draws (%d)" % skills.size())
	# --- tiers -------------------------------------------------------------------
	GameSettings.quality = 2
	MemoryGuard.pressure = 0
	check(NaturalArt.depth() == NaturalArt.TIER_DEBRIS and NaturalArt.count(8) == 8, "high quality draws every tier")
	MemoryGuard.pressure = 1
	check(NaturalArt.depth() == NaturalArt.TIER_MID and NaturalArt.count(8) == 4, "pressure 1 drops debris and halves the counts")
	MemoryGuard.pressure = 2
	check(NaturalArt.depth() == NaturalArt.TIER_CORE and NaturalArt.count(8) == 1, "pressure 2 keeps the core only")
	MemoryGuard.pressure = 0
	GameSettings.quality = 0
	check(NaturalArt.depth() == NaturalArt.TIER_CORE, "low quality keeps the core only")
	# --- every skill builds its layers; fewer under pressure / low quality ----------
	var totals := {}
	for mode in [["high", 2, 0], ["pressure1", 2, 1], ["pressure2", 2, 2], ["low", 0, 0]]:
		GameSettings.quality = int(mode[1])
		MemoryGuard.pressure = int(mode[2])
		var total := 0
		for skill in skills:
			var snapshot: Dictionary = skill.duplicate(true)
			var layers := await _cast(skill)
			total += layers
			if mode[0] == "high":
				check(layers >= 3, "%s builds its class layers at high quality (%d)" % [skill.id, layers])
				totals[String(skill.id)] = layers
			else:
				check(layers >= 1, "%s keeps a core under %s" % [skill.id, mode[0]])
				check(layers <= int(totals[String(skill.id)]), "%s draws no more under %s (%d > %d)" % [skill.id, mode[0], layers, int(totals[String(skill.id)])])
			check(skill == snapshot, "the art leaves %s's combat data untouched" % skill.id)
		totals[mode[0]] = total
		print("CASTER ART %s: %d layers over %d skills" % [mode[0], total, skills.size()])
	check(int(totals.pressure1) < int(totals.high), "pressure 1 draws fewer layers in all")
	check(int(totals.pressure2) < int(totals.pressure1), "pressure 2 draws fewer still")
	check(int(totals.low) < int(totals.pressure1), "low quality draws the core only")
	MemoryGuard.pressure = 0
	GameSettings.quality = 2
	# --- 150 casts: no node growth, every reservation released ------------------------
	var baseline := -1
	for i in 150:
		var skill: Dictionary = skills[(i * 7) % skills.size()]
		await _cast(skill, true)
		if i == 29:
			await get_tree().process_frame
			baseline = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	await get_tree().process_frame
	var final_count := int(Performance.get_monitor(Performance.OBJECT_COUNT))
	print("CASTER ART objects %d -> %d" % [baseline, final_count])
	check(final_count <= baseline + 12, "no node growth over 150 casts: %d -> %d" % [baseline, final_count])
	check(VfxBudget.counters() == {"particles": 0, "decorations": 0, "lights": 0}, "all visual reservations released: %s" % VfxBudget.counters())
	check(CasterArt._meshes.size() == CasterArt.KINDS.split(" ").size(), "no geometry growth")
	# --- expiry: the roots free themselves --------------------------------------------
	var field := Node3D.new()
	add_child(field)
	CasterArt.play(field, skills.filter(func(s: Dictionary) -> bool: return s.id == "fire_ball_qa")[0], Vector3(0, 0, 4), Vector3.ZERO)
	var art := field.get_child(0) as CasterArt
	check(art != null, "a release builds one root")
	if art:
		art.set_process(false)
		art._process(6.0)
		check(art.is_queued_for_deletion(), "the root expires on its own clock")
	field.queue_free()
	await field.tree_exited
	print("CASTER ART TEST: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


## Whose art draws [param skill], by the order SkillShow and StarSkillArt ask.
func _painter(skill: Dictionary) -> String:
	# (The Muay Thai ★300 turns the fighter himself into the giant: ThotsakanForm.)
	if skill.has("ascend") or skill.has("chatur") or ParasolBeam.is_beam(skill) or String(skill.id) in SEQUENCES + [ThotsakanForm.ID]:
		return "own sequence"
	if SkillSignature.owns(skill): return "SkillSignature"
	if StarSignature.owns(skill): return "StarSignature"
	if StarSkillData.is_god(skill) and GodSkillArt.owns(skill): return "GodSkillArt"
	for own in [MuayThaiArt, GunslingerSkillArt, LunarSkillArt, MechanicSkillArt, ParasolSkillArt]:
		if own.owns(skill): return String((own as Script).get_global_name())
	return "shared"


## The release of every skill (two beats of a star skill), through the paths the game takes:
## something to see stands on the field.
func _everybody_shows() -> void:
	var by := {}
	var seen := 0
	for cls in ClassData.IDS:
		for skill in ClassData.pool(cls):
			var painter := _painter(skill)
			by[painter] = int(by.get(painter, 0)) + 1
			if painter == "own sequence":
				continue
			var field := Node3D.new()
			add_child(field)
			SkillShow._recent_shows.clear()
			if skill.has("star"):
				for index in 2:
					StarSkillArt.strike(field, skill, Vector3(0, 0, 4), index, Vector3.ZERO)
			else:
				SkillShow.play(field, skill, Vector3(0, 0, 4), Vector3.ZERO)
			await get_tree().process_frame
			var drawn := field.find_children("*", "VisualInstance3D", true, false).size()
			# Thrown and leaping skills carry their picture on the way and at the hit.
			if drawn == 0 and not skill.has("star") and String(skill.shape) in ["single", "fan", "chain"]:
				SkillTableau.flight(field, skill, Vector3.UP, Vector3(0, 1, 4), 0.3)
				SkillTableau.link(field, skill, Vector3.UP, Vector3(0, 1, 4))
				var way := field.find_children("*", "VisualInstance3D", true, false).size()
				SkillTableau.contact(field, skill, Vector3(0, 0, 4))
				await get_tree().process_frame
				var hit := field.find_children("*", "VisualInstance3D", true, false).size()
				check(way > 0 and hit > way, "%s %s is seen on its way (%d) and at the hit (%d)" % [cls, skill.id, way, hit])
				drawn = hit
			check(drawn > 0, "%s %s is drawn by somebody (%s)" % [cls, skill.id, painter])
			seen += 1
			field.queue_free()
			await field.tree_exited
	print("SKILLS SHOWN: %d released, painted by %s" % [seen, by])
	for skill in ClassData.IDS.map(func(cls): return ClassData.pool(cls)).reduce(func(a, b): return a + b, []):
		if String(skill.get("class", "")) in ["mage", "priest", "summoner", "bard"]:
			check(_painter(skill) != "shared", "%s has art of its own" % skill.id)


## Casts the skill's art on a fresh field (wind-up, release, one contact; star skills:
## their wind-up and two beats) and returns the caster layers it built. With
## [param run] the art plays to its end before the field is freed.
func _cast(skill: Dictionary, run := false) -> int:
	var field := Node3D.new()
	add_child(field)
	SkillShow._recent_shows.clear()
	var visual: HeroVisual = null
	var target := Vector3(0, 0, 4)
	if skill.has("star"):
		CasterArt.star_telegraph(field, skill, Vector3.ZERO, target, 0.6)
		BardSkillArt.anticipate(field, skill, Vector3.ZERO, target, 0.6)
		for index in 2:
			CasterArt.star(field, skill, target, index, Vector3.ZERO)
			BardSkillArt.star(field, skill, target, index, Vector3.ZERO)
	else:
		BardSkillArt.anticipate(field, skill, Vector3.ZERO, target, 0.5, visual)
		BardSkillArt.play(field, skill, target, Vector3.ZERO, 0.0)
		BardSkillArt._last_contact.clear()
		CasterArt._last_contact.clear()
		BardSkillArt.contact(field, skill, target + Vector3.UP)
		if String(skill.get("shape", "")) == "summon":
			CasterArt.summon_arrival(field, skill, Vector3(1, 0, 1), 1.0)
	var layers := 0
	for node in field.get_children():
		if node is NaturalArt:
			layers += (node as NaturalArt).layers.size()
	if run:
		for node in field.get_children():
			if node is SculptureArt:
				(node as SculptureArt)._process(0.5)
	field.queue_free()
	await field.tree_exited
	return layers
