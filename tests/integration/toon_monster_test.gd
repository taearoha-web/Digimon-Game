extends Node3D
## Every cartoon monster (tools/monster_sculpt -> assets/models/monsters/toon): the baked
## body loads, fits its budget and its template's height, stands on the ground, looks out
## with its own face, and survives every move the game asks of it.
var checks := 0
var failures := 0

func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ", note)

func _ready() -> void:
	Game.set_process(false)
	var seen := {}
	var files := 0
	for f in DirAccess.get_files_at(ToonMonsterVisual.LOOK_DIR):
		if f.ends_with(".res"): files += 1
	var ids := {}
	for zid in ZoneData.ZONES:
		var z: Dictionary = ZoneData.get_zone(zid)
		for camp in z.get("camps", []):
			for id in camp.monsters: ids[StringName(id)] = true
		if z.has("boss"): ids[StringName(z.boss.monster)] = true
	for id in MonsterData.MONSTERS: ids[id] = true
	ids[UnderworldMonsters.HELPER] = true  # called up by the judge, in no camp
	var bare := []
	for id: StringName in ids:
		var t: Dictionary = MonsterData.get_monster(id)
		var look := ToonMonsterVisual.look_of(t)
		if look == "":
			bare.append(String(id))
			continue
		if seen.has(look): continue
		seen[look] = true
		try_one(String(id), t, look)
	var guests := {"raid boss": RaidData.boss_template(MonsterData.get_monster(RaidData.BOSS_MODEL)), "dungeon boss": DungeonData.boss_template(MonsterData.get_monster(DungeonData.BOSS_MODEL))}
	for id: StringName in StoryChapter2.MONSTERS: guests[String(id)] = StoryChapter2.MONSTERS[id]
	for id: StringName in AscensionData.MONSTERS: guests[String(id)] = AscensionData.monster(id)
	for id: String in guests:
		var look := ToonMonsterVisual.look_of(guests[id])
		check(look != "" and not seen.has(look), id + " has a look of its own")
		seen[look] = true
		try_one(id, guests[id], look)
	print("own body elsewhere (no toon look): ", ", ".join(bare))
	check(seen.size() == files, "every baked look is worn by a monster (%d worn, %d baked)" % [seen.size(), files])
	ToonMonsterVisual.release_cache()
	print("TOON MONSTERS: %d looks, %d checks, %d failures" % [seen.size(), checks, failures])
	get_tree().quit(failures)

func try_one(id: String, t: Dictionary, look: String) -> void:
	var v := CelestialDragonVisual.make(self, t) as ToonMonsterVisual
	check(v != null, id + " is drawn by its own sculpt")
	if v == null: return
	var boss := bool(t.get("boss", false))
	var a := v.body.mesh.surface_get_arrays(0)
	var tris: int = a[Mesh.ARRAY_INDEX].size() / 3
	check(v.body.mesh.get_surface_count() == 1, id + ": one draw")
	check(tris <= (12000 if boss else 10000 if bool(t.get("elite", false)) else 8500), "%s: %d triangles" % [id, tris])
	check(v.skeleton.get_bone_count() <= 32, "%s: %d bones" % [id, v.skeleton.get_bone_count()])
	check(is_equal_approx(v.height, float(t.height) + float(t.get("hover", 0.0))), id + ": as tall as its template")
	var box := v.body.mesh.get_aabb()
	check(absf(box.size.y * v.fit - float(t.height)) < 0.02, id + ": fills its height")
	check(maxf(box.size.x, box.size.z) < box.size.y * 3.2, "%s: not wider than 3.2 times its height (%.1f)" % [id, maxf(box.size.x, box.size.z) / box.size.y])
	check(v._bone.has("eyes") or v._bone.has("head") or v.rig == "hop", id + " has a face to turn or eyes to blink")
	for n: Vector3 in a[Mesh.ARRAY_VERTEX]:
		if not n.is_finite(): check(false, id + ": broken vertex"); break
	for k: Vector3 in a[Mesh.ARRAY_NORMAL]:
		if not k.is_finite() or k.length_squared() < 0.5: check(false, id + ": broken normal"); break
	for key in ["idle", "walk", "run"]:
		v.play(key)
		for i in 12: v._process(0.05)
		check(v.current == key and v.model.position.is_finite() and v.model.scale.is_finite(), id + " can " + key)
	for ms in [450, 1100]:
		v.busy_until = 0
		v.action("attack", ms)
		var far := 0.0
		for i in 40:
			v._process(0.04)
			far = maxf(far, v.model.position.length())
		check(far < v.height * 1.2 + 0.5, "%s stays in reach through a blow (%.2f)" % [id, far])
		check(v._act == 0, id + " comes back from a blow")
	v.busy_until = 0
	v.action("hurt", 200)
	v._process(0.05)
	v.flash()
	v.cast_windup(0.4, 0.3, "attack", "rear")
	for i in 10: v._process(0.05)
	v.cast_release(0.2)
	v.cast_cancel()
	check(v.cast_point("mouth").y > 0.1, id + " casts from its mouth")
	v.busy_until = 0
	v.hold("die")
	check(v._dying or v.act_key == "die", id + " can fall")
	v.queue_free()
