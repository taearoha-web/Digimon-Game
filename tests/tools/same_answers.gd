extends Node
## Prints what the look-ups the frames ask for answer (a hash a line): the same text from
## two trees means the same answers. `luck`: the isle's jackpots of six days instead, worked
## out slot by slot at once and (where there is one) by the once-a-second look.
func _ready() -> void:
	Game.set_process(false)
	WorldPlayers.persist = false
	if "luck" in OS.get_cmdline_user_args():
		_luck()
		get_tree().quit()
		return
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 20.7 * 86400.0 - WorldPlayers.now()
	var out := []
	var sheets := {}
	for cls in ClassData.IDS:
		for step in [[1, 0, 0], [35, 1, 0], [75, 3, 0], [100, 4, 120], [100, 5, 350], [100, 6, 500]]:
			Game.new_profile(cls, "Same")
			var p := Game.profile
			p.level = step[0]
			p.adv = step[1]
			Game.paragon().level = step[2]
			p.attrs = {"str": 30, "int": 60, "dex": 10, "vit": 5}
			for s in ClassData.pool(cls):
				if hash(s.id) % 3 != 0:
					Game.books()[String(s.id)] = 1
			for round in 2:
				Game.fill_loadout()
				var line := []
				for s in Game.loadout_skills():
					line.append([s.get("id", ""), s.hash(), Game.skill_unlocked(s) if not s.is_empty() else false, Game.effective_rank(s) if not s.is_empty() else 0])
				for s in ClassData.pool(cls):
					line.append([SkillBook.lacks(p, s), Game.skill_unlocked(s), ClassData.find_skill(cls, s.id).hash()])
				line.append(Game.class_data().attack.hash())
				line.append(Game.class_data().hash())
				out.append("%s %s %d %d" % [cls, step, round, var_to_str(line).hash()])
				p.attrs = {"str": 200, "int": 200, "dex": 200, "vit": 200}
	var t := float(WorldPlayers.START_UNIX) + 20.7 * 86400.0
	for at in [t - 86400.0 * 9, t - 86400.0 * 2, t, t + 7200.0]:
		for g in GuildLeague.ids():
			out.append("rivals %d %d %s" % [int(at - t), g, GuildLeague.rivals_of(g, int(at))])
	out.append("roster %d" % WorldPlayers.size())
	for i in range(0, WorldPlayers.size(), 5):
		for back in [0.0, 3600.0, 86400.0 * 3]:
			var m := WorldPlayers.state(i, t - back)
			out.append("sheet %d %d %d %d %d" % [i, int(back), _bare(WorldPlayers.profile(m)) if not m.is_empty() else 0, WorldPlayers.gear_signature(m).hash() if not m.is_empty() else 0, var_to_str(WorldPlayers.progress_at(i, t - back)).hash()])
	if "dump" in OS.get_cmdline_user_args():
		var m := WorldPlayers.state(0, t)
		print("DUMP ", var_to_str(WorldPlayers.progress_at(0, t)).replace("\n", " "))
		print("DUMP ", var_to_str(WorldPlayers.profile(m)).replace("\n", " "))
		get_tree().quit()
		return
	for g in GuildLeague.ids():
		out.append("leader %d %s %s" % [g, WorldPlayers.guild_leader(g, t), WorldPlayers.members_at(g, t - 86400.0 * 4)])
	var luck := IsleLuck.due(t - 7200.0, t)
	out.append("luck %d %d" % [luck.size(), var_to_str(luck).hash()])
	for l in luck:
		out.append("  " + str(l))
	print("\n".join(out.map(func(x): return "SAME " + x)))
	get_tree().quit()


## A hash of `v` without the items' own ids (drawn afresh in every run).
static func _bare(v: Variant) -> int:
	var re := RegEx.create_from_string("\"uid\": \"[^\"]*\"")
	return re.sub(var_to_str(v), "", true).hash()


func _luck() -> void:
	var b := float(WorldPlayers.START_UNIX) + 26.0 * 86400.0
	var a := b - 6.0 * 86400.0
	WorldPlayers.ensure_until(b + 3600.0)
	IsleLuck.cold = true
	var at_once := IsleLuck.due(a, b)
	print("SAME luck %d %d" % [at_once.size(), _bare(at_once)])
	for e in at_once:
		print("SAME   %d %s %s %s real %s" % [int(e.at), e.name, e.what, e.cls, e.get("real", false)])
	IsleLuck.cold = false
	if not (load("res://data/isle_luck.gd") as Script).has_method("look"):
		return
	# The look as the game makes it, once a second, two days of it.
	b = a + 2.0 * 86400.0
	at_once = at_once.filter(func(e): return float(e.at) <= b)
	IsleLuck.clear()
	var script: Script = load("res://data/isle_luck.gd")
	var looked: Array = []
	var late := 0.0
	var took: PackedInt32Array = []
	var t := a
	while t < b:
		var t0 := Time.get_ticks_usec()
		var got: Array = script.call("look", t, t + 1.0)
		var us := Time.get_ticks_usec() - t0
		if us > 300:
			took.append(us)
		for e in got:
			late = maxf(late, t + 1.0 - float(e.at))
		looked.append_array(got)
		t += 1.0
	took.sort()
	print("LOOK luck %d of %d, same %s, the latest told %.0f s after its second" % [looked.size(), at_once.size(), _bare(looked) == _bare(at_once), late])
	for e in at_once:
		if not looked.any(func(x): return float(x.at) == float(e.at)):
			print("LOOK missing %d (%d s in)" % [int(e.at), int(float(e.at) - a)])
	if not took.is_empty():
		print("LOOK %d looks with work: med %d p95 %d p99 %d max %d usec" % [took.size(), took[took.size() / 2], took[int(took.size() * 0.95)], took[int(took.size() * 0.99)], took[-1]])
