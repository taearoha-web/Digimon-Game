extends Node3D
## Exercise normal expiry, interrupted scenes, pause, saturation and cache stability.
var failures := 0
var checks := 0
var casts := 0
func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ",why)
func _ready() -> void:
	Game.set_process(false)
	GameSettings.load_settings()
	EliteSkillArt.warm_geometry()
	var catalogue: Array[Dictionary] = []
	# The elite art covers the first ten classes; the later ones (Muay Thai, gunslinger, lunar,
	# mechanic, parasol) are drawn by their own art from their first skill on. Skill lines moved
	# stages around (some elite skills unlock at Lv.50-70, some Lv.80+ stages never had elite
	# art): nearly every Lv.80+ stage of a class it covers is one of them.
	var late := 0
	for family in ClassData.IDS:
		var own := ClassData.pool(family).filter(func(s: Dictionary) -> bool: return not s.has("star"))
		if not own.any(func(s: Dictionary) -> bool: return EliteSkillArt.handles(s)):
			continue
		for skill in own:
			if int(skill.level)>=80:
				late+=1
			if EliteSkillArt.handles(skill):
				catalogue.append(skill)
	check(catalogue.size()>=50 and catalogue.size()>=late-8,"the elite skills selected (%d of %d Lv.80+ skills)"%[catalogue.size(),late])
	var baseline := -1
	var final_count := -1
	for cycle in 10:
		GameSettings.quality = cycle%3
		for skill in catalogue:
			check(EliteSkillArt.handles(skill),"covered "+String(skill.id))
			var snapshot: Dictionary=skill.duplicate(true)
			var field := Node3D.new()
			add_child(field)
			if String(skill.id) in ["armageddon","judgment_ray"]:
				# These keep their own hit/visual clocks (dedicated tests cover damage).
				field.queue_free()
				await field.tree_exited
				continue
			if SkillSignature.owns(skill):
				# Drawn by its own signature art now (combat/skill_art, the skill_art_* tests): the
				# elite layer is played by itself.
				EliteSkillArt.play(field,skill,Vector3(0,0,4),Vector3.ZERO)
			else:
				SkillShow.play(field,skill,Vector3(0,0,4),Vector3.ZERO)
			casts+=1
			var art := field.get_node_or_null("EliteSkill_"+String(skill.id)) as EliteSkillArt
			check(art!=null,"runtime routes to new art")
			if art:
				art.set_process(false)
				if cycle%2==0:
					art._process(3.0)
					check(art.is_queued_for_deletion(),"normal expiry queues all layers")
					await art.tree_exited
					# ClassFlourish, the Assassin's ShadowSkillArt, the Dark Lord's LordSkillArt and the Bard's BardSkillArt keep their own short-lived, self-freeing roots.
					var left := field.get_children().filter(func(n: Node): return not String(n.name).begins_with("ClassFlourish_") and not String(n.name).begins_with("ShadowArt_") and not String(n.name).begins_with("LordArt_") and not String(n.name).begins_with("BardArt_") and not String(n.name).begins_with("CasterArt_") and not String(n.name).begins_with("Signature_"))
					check(left.is_empty(),"normal expiry leaves no nodes")
			check(skill==snapshot,"art preserves all combat parameters")
			field.queue_free()
			await field.tree_exited
			await get_tree().process_frame
			check(VfxBudget.counters()=={"particles":0,"decorations":0,"lights":0},"all visual reservations released")
		await get_tree().process_frame
		var objects := int(Performance.get_monitor(Performance.OBJECT_COUNT))
		if cycle==2: baseline=objects
		if cycle==9: final_count=objects
		print("ELITE CYCLE ",cycle," objects=",objects," geometry=",EliteSkillArt._meshes.size())
	check(final_count<=baseline+8,"stable objects after warm caches: %d -> %d"%[baseline,final_count])
	check(EliteSkillArt._meshes.size()==EliteSkillArt.GEOMETRY_KINDS.split(" ").size(),"finite shared geometry library")
	var field := Node3D.new()
	add_child(field)
	var skill := ClassData.find_skill(&"lancer","ragnarok_lance")
	# Ragnarok Lance now draws its own signature (combat/skill_art); the elite layer's clock is checked directly.
	EliteSkillArt.play(field,skill,Vector3(0,0,3),Vector3.ZERO)
	var art := field.get_node("EliteSkill_ragnarok_lance") as EliteSkillArt
	var age := art.age
	get_tree().paused=true
	await get_tree().create_timer(0.10,true).timeout
	check(art.age==age,"pause freezes art clock")
	get_tree().paused=false
	field.queue_free()
	await field.tree_exited
	# Hell Meteor's replacement art keeps the real callback and cancellation.
	for cancel in [false, true]:
		var meteor_field := Node3D.new()
		add_child(meteor_field)
		while VfxBudget.can_decorate():
			var slot := Node.new()
			meteor_field.add_child(slot)
			VfxBudget.track_decoration(slot)
		var hits := {"count":0}
		VfxKit.meteor(meteor_field,Vector3.ZERO,Color.ORANGE,0.15,9.0,func(): hits.count+=1,true)
		check(hits.count==0,"meteor does not hit at launch")
		check(meteor_field.find_child("EssentialMeteorBody",true,false)!=null,"meteor body survives saturation")
		if cancel:
			meteor_field.queue_free()
			await meteor_field.tree_exited
		await get_tree().create_timer(0.25).timeout
		check(hits.count==(0 if cancel else 1),"sculpted meteor exactly one callback or cancelled")
		if not cancel:
			meteor_field.queue_free()
			await meteor_field.tree_exited
		check(VfxBudget.counters()=={"particles":0,"decorations":0,"lights":0},"meteor cleanup under saturation")
	check(casts>=400,"the elite art was really played (%d casts)"%casts)
	print("ELITE LIFECYCLE: %s | %d casts, %d checks, %d failures, objects %d -> %d"%["PASS" if failures==0 else "FAIL",casts,checks,failures,baseline,final_count])
	get_tree().quit(failures)
