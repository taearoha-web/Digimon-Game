extends "res://tests/tools/mode_soak.gd"
## Hours of play in fast-forward, and what they leave behind: the modes of mode_soak plus
## every map, the nine-tailed fox's raid, the maze war, the guild hall, the raid and the
## tomb, every class's skills, party members joining and leaving, chat, pets and mounts.
## The world players' clock runs along with the fast-forward. After each round every
## container a script keeps is weighed (GrowthCensus) and what grew since the first
## counted round is listed, node kinds and signal connections with it.
##   godot --headless --path . res://tests/tools/steady_probe.tscn -- [class] [seconds per mode] [rounds] [time scale] [modes,comma,list] [deaths 0/1]
## TOON_WORLD_PLAYERS=1 for the crowds.
const EVERYTHING := ["town_ui", "chat", "skills", "party", "meadow", "maps", "fox", "fox_leave", "maze_war", "hall", "raid", "tomb", "tower", "pvp", "guildwar", "arena"]

const Census := preload("res://tests/tools/growth_census.gd")

var _base := {}
var _clock_runs := true


func _process(delta: float) -> void:
	if _clock_runs and Engine.time_scale > 1.0:
		WorldPresence.clock_offset += delta * (1.0 - 1.0 / Engine.time_scale)


func _ready() -> void:
	WorldPlayers.persist = false
	# TOON_NO_TIDY=1: the same session without the sweeps, to compare.
	Housekeeping.enabled = OS.get_environment("TOON_NO_TIDY") == ""
	modes = EVERYTHING.duplicate()
	super()


func _play(mode: String, round_no: int) -> void:
	match mode:
		"chat":
			_chat()
			await _wait(5.0)
		"skills":
			await _skills()
		"party":
			await _party()
		"maps":
			await _maps()
		"fox":
			await _fox(true)
		"fox_leave":
			await _fox(false)
		"maze_war":
			print("PHASE maze_war r%d" % round_no)
			await _enter(MazeWar.ID)
			await _fight(mode, true)
		"raid":
			print("PHASE raid r%d" % round_no)
			await _enter(RaidData.ID)
			await _fight(mode, true)
		"tomb":
			print("PHASE tomb r%d" % round_no)
			await _enter(DungeonData.ID)
			await _fight(mode, true)
		"hall":
			print("PHASE hall r%d" % round_no)
			if Game.guild() <= 0:
				Game.join_guild(1)
			await _enter(GuildHallData.id_of(Game.guild()))
			await _wait(minf(seconds, 20.0))
		_:
			await super(mode, round_no)
			return
	_close_screens()


func _chat() -> void:
	for k in 60:
		Game.world_chat.emit("ผู้เล่น%d" % (k % 17), "ข้อความที่ %d รอบ %d" % [k, _round], Color.WHITE)
		for channel in ["party", "guild"]:
			Game.channel_chat.emit(channel, "ผู้เล่น%d" % k, "ข้อความ %s %d" % [channel, randi()], Color.WHITE)
		Game.say("ข้อความ %d" % k, &"info")


## Every class's pool cast in the field the hero stands in.
func _skills() -> void:
	print("PHASE skills r%d" % _round)
	await _enter(&"meadow")
	var zone: Zone = main.zone
	for class_id in ClassData.CLASSES:
		for skill in ClassData.pool(StringName(class_id)):
			if main.zone != zone or not is_instance_valid(zone.hero):
				return
			var at := zone.hero.global_position
			var to := at + Vector3(4, 0, 0)
			SkillShow.anticipate(zone, skill, at, float(skill.hit_delay))
			SkillShow.play(zone, skill, to, at)
			BattleVfx.play_impact(zone, skill.vfx, to + Vector3.UP)
			SkillTableau.contact(zone, skill, to)
			await _wait(0.6)
	await _wait(12.0)
	_sample("skills end")


func _party() -> void:
	print("PHASE party r%d" % _round)
	await _enter(&"meadow")
	for turn in 3:
		var t := WorldPresence.clock()
		var asked := 0
		for i in WorldPlayers.size():
			if asked >= 4:
				break
			if not WorldPlayers.session_at(i, t).is_empty() and not Game.party_with_hero(i):
				Game.party_invite(i)
				asked += 1
		await _wait(8.0)
		main.zone.hero.set_auto(true)
		await _wait(8.0)
		Game.profile["party"] = []
		Game.party_changed.emit()
		await _wait(3.0)
	_sample("party end")


func _maps() -> void:
	ZoneData.ensure()
	for id in ZoneData.ZONES:
		var z := StringName(id)
		if String(z) in ["town", "tower", "pvp", "guildwar", "arena"] or Online.is_instanced(z) or String(z).begins_with("guild_hall"):
			continue
		if ZoneData.access_reason(z, 100, SkyIsleData.ENTRY_STAR) != "":
			continue
		var data := ZoneData.get_zone(z)
		if SelfRefresh.RUN_KEYS.any(func(k): return bool(data.get(k, false))):
			continue
		print("PHASE map %s r%d" % [z, _round])
		await _enter(z)
		await _fight("map %s" % z, true, 12.0)
	_sample("maps end")


func _fox(finish: bool) -> void:
	print("PHASE fox%s r%d" % ["" if finish else "_leave", _round])
	Game.profile.flags.erase(FoxShrineData.DOWN)
	Game.profile.flags.erase(FoxShrineData.FLAG)
	FoxRaid._fallen = -1
	FoxRaid._left = {}
	var t := WorldPresence.clock()
	WorldPresence.clock_offset += FoxShrineData.opens_in(t) - 20.0
	await _enter(FoxShrineData.ID)
	var zone: Zone = main.zone
	var raid := FoxRaid.of(zone)
	if raid == null:
		failures.append("no raid in the fox's map")
		return
	var hero := zone.hero
	hero.global_position = FoxShrineArt.BOSS_POS + Vector3(9.0, 0.2, 9.0)
	var waited := 0.0
	while not raid.alive() and waited < 60.0:
		await _wait(1.0)
		waited += 1.0
	hero.set_auto(true)
	for k in int(seconds):
		await _wait(1.0)
		if is_instance_valid(hero):
			Game.profile.hp = int(hero.stats.max_hp)
			Game.profile.mp = int(hero.stats.max_mp)
		if not is_instance_valid(raid) or not raid.alive():
			break
	_sample("fox mid")
	if finish and is_instance_valid(raid) and raid.alive():
		raid.mob.hp = 1000
		raid.mob.take_hit(100000, false, Color.WHITE, hero)
		await _wait(20.0)
		if raid.alive():
			failures.append("the fox did not fall")
		_sample("fox after the fall")


## mode_soak's, with a length of its own.
func _fight(label: String, keep_alive: bool, length := -1.0) -> void:
	var was := seconds
	if length > 0.0:
		seconds = length
	await super(label, keep_alive)
	seconds = was


func _census(round_no: int) -> void:
	var now := {"static": Census.statics(), "members": Census.members(get_tree().root), "kinds": Census.kinds(get_tree().root), "listeners": Census.listeners(get_tree()), "links": Census.connections(get_tree().root)}
	print("LINKS r%d %d" % [round_no, now.links])
	print("LOOKS r%d weapon colours %d, weapon glows %d, weapon arcs %d, gear glows %d, veins %d, star gear %d, costumes %d, merged %d, mesh copies %d (%.1f MB), reservations %d | %d sweeps, most %d us, longest step %s" % [round_no,
		EnhanceWeaponFx._color_cache.size(), EnhanceWeaponFx._glow_cache.size(), EnhanceWeaponFx._mesh_cache.size(), EnhanceFx._pool.size(), EnhanceFx._vein_meshes.size(),
		StarGearArt._cache.size(), CostumeArt._meshes.size(), MeshMerge._cache.size(), MeshArrays._cache.size(), MeshArrays._bytes / 1048576.0, VfxBudget.tickets().size(), Housekeeping.sweeps, Housekeeping.peak_usec, Housekeeping.longest])
	print("CLOCK r%d play %.0f s" % [round_no, GameClock.now()])
	if not _base.is_empty():
		for part in ["static", "members", "kinds", "listeners"]:
			for line in Census.grown(_base[part], now[part], {"static": 4, "members": 4, "kinds": 2, "listeners": 1}[part]):
				print("GREW %s: %s" % [part, line])
	_base = now
