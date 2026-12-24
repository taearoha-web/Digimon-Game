extends Node
## Every skill of every class at several stages of a hero's life, cast by hand in the real game
## scene at six training dummies, and what each cast did: refused or not, the lock it left on the
## hero, how long until everything it made was gone again, the strength that landed on each dummy
## against the number the skill shows, heals and buffs, and whether the hero, the clock and the
## map are as before. Then the same bar on auto, and each skill cut short (death, the target gone,
## the mount, a trip). Prints one line a cast; lines starting BAD are what looks wrong.
##   godot --headless --path . res://tests/tools/skill_matrix.tscn -- [class,class] [lv:stars,...] [cast,auto,cut] [plain] [stars] [half]
## plain: the stats as the build spends them; stars: the star skills only, once a hero has any;
## half: two of the four ways to cut a skill short, turn about.
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const POOL := 1000000000000000
const STAGES := "1:0,50:0,100:0,100:150,100:500"

var main: Node
var zone: Zone
var hero: Hero
var dummies: Array[Mob] = []
var hold := true
var bad := 0
var plain := false
var lost := {}
var _turn := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var classes: Array = Array(args[0].split(",")) if args.size() > 0 and args[0] != "" else ClassData.IDS.map(func(c): return String(c))
	var stages: Array = Array((args[1] if args.size() > 1 and args[1] != "" else STAGES).split(","))
	var parts: Array = Array((args[2] if args.size() > 2 and args[2] != "" else "cast,auto,cut").split(","))
	plain = args.has("plain")
	process_physics_priority = 1000
	InputSetup.ensure_defaults()
	GameSettings.load_settings()
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.3).timeout
	if main.title_screen:
		main.title_screen.queue_free()
		main.title_screen = null
	main.hud.visible = true
	for cls in classes:
		for stage in stages:
			var lv := int(String(stage).get_slice(":", 0))
			var stars := int(String(stage).get_slice(":", 1))
			await _stage(StringName(cls), lv, stars, parts)
	print("MATRIX done, BAD %d" % bad)
	get_tree().quit()


func _dress(cls: StringName, lv: int, stars: int) -> void:
	if lv >= 100 and stars < 200:
		Probe.build(cls, 100, 200)
		var p := Game.profile
		p.paragon.level = stars
		p.paragon.tree = StarTree.auto(stars, "บุก")
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for slot in p.equip.keys():
			p.equip.erase(slot)
		for slot in ItemData.SLOTS:
			var item := ItemData.generate(100, cls, rng, 2, slot)
			item.plus = 5
			p.equip[slot] = item
	else:
		Probe.build(cls, lv, stars)
	if stars >= 500:
		for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
			Game.profile.equip[slot] = ChaturGear.item(String(cls), slot)
	for s in SkillBook.stages(String(cls)):
		Game.books()[String(s.id)] = 1
	# Books ask for stats; the build may put them elsewhere: met by hand ("plain": left alone).
	for key in ([] if plain else ["str", "int", "dex", "vit"]):
		Game.profile.attrs[key] = maxi(int(Game.profile.attrs.get(key, 0)), 600 if lv >= 100 else 0)
	Game.profile.loadout = []
	Game.profile.bar_off = []


func _enter() -> void:
	await main.go(&"meadow", true)
	await get_tree().create_timer(0.5).timeout
	zone = main.zone
	hero = zone.hero
	# The Dark Lord's own raven pecks on by itself: it would never be over.
	if hero.raven != null:
		hero.set_raven_attack(false)
	for camp in zone._camps:
		camp.count = 0
		for mob in camp.mobs:
			if is_instance_valid(mob):
				mob.queue_free()
		camp.mobs = []
	zone._boss_timer = 1.0e9
	dummies.clear()
	hold = true
	_fill()


func _fill() -> void:
	for node in get_tree().get_nodes_in_group("mobs"):
		if not dummies.has(node) and not node.is_queued_for_deletion():
			node.remove_from_group("mobs")
			node.queue_free()
	dummies = dummies.filter(func(m): return is_instance_valid(m) and not m.is_dead() and not m.is_queued_for_deletion())
	while dummies.size() < 6:
		var a := TAU * dummies.size() / 6.0
		var spot := Vector3(0, 0, -4) + Vector3(cos(a), 0, sin(a)) * 1.8
		var mob := Mob.new()
		mob.setup(&"pink_slime", 100, spot, hero)
		mob.position = spot + Vector3(0, 0.3, 0)
		zone.add_child(mob)
		mob.max_hp = POOL
		mob.hp = POOL
		mob.set_meta("post", mob.position)
		dummies.append(mob)


func _physics_process(_delta: float) -> void:
	if not is_instance_valid(hero) or not hold:
		return
	for mob in dummies:
		if is_instance_valid(mob) and not mob.is_dead():
			lost[mob.get_instance_id()] = float(lost.get(mob.get_instance_id(), 0.0)) + float(POOL - mob.hp)
			mob.hp = POOL
			mob.stats.def = 0.0
			mob.stats.atk = 0.0
			mob._attack_timer = 9.0
			mob._slam_timer = 9.0
			mob.global_position = mob.get_meta("post")
			mob.home = mob.get_meta("post")
	hero.stats["crit"] = 0.0
	hero.stats["lifesteal"] = 0.0
	Game.profile.mp = hero.stats.max_mp


func _count(node: Node) -> int:
	return node.get_child_count(true)


## What is alive under the map and on the hero, by name of its script / class.
func _alive() -> Dictionary:
	var out := {}
	for root in [zone, hero, hero.visual]:
		for c in root.get_children(true):
			if c is Mob or c is Pet or c.is_queued_for_deletion() or c is AudioStreamPlayer3D or c is SkillFeel:
				continue
			var key := "%s>%s" % [root.name if root != hero.visual else "visual", String(c.name).rstrip("0123456789").trim_prefix("@")]
			if c.get_script() != null:
				key += "(%s)" % String((c.get_script() as Script).resource_path).get_file()
			out[key] = int(out.get(key, 0)) + 1
	return out


func _more(now: Dictionary, before: Dictionary) -> Dictionary:
	var out := {}
	for k in now:
		if int(now[k]) > int(before.get(k, 0)):
			out[k] = int(now[k]) - int(before.get(k, 0))
	return out


func _reset_hero() -> void:
	hero.global_position = Vector3(0, 0.1, 0)
	hero.velocity = Vector3.ZERO
	hero.set_facing(PI)
	hero.engaged = false
	hero._pending = {}
	hero.cooldowns.clear()
	hero._buffs.clear()
	hero.refresh_stats()
	hero._cast_until = 0
	Game.profile.hp = int(float(hero.stats.max_hp) * 0.5)
	hero._invulnerable_until = Time.get_ticks_msec() + 3600000
	for s in hero._summons:
		if is_instance_valid(s):
			s.queue_free()
	hero._summons.clear()


func _wrong(what: String) -> void:
	bad += 1
	print("BAD ", what)


## The hero and the clock as they should be with nothing going on.
func _state(tag: String) -> void:
	if not is_equal_approx(Engine.time_scale, 1.0):
		_wrong("%s: time scale %.3f" % [tag, Engine.time_scale])
	if hero.has_meta("star_airborne"):
		_wrong("%s: still airborne" % tag)
	if not hero.visual.visible or not hero.visible:
		_wrong("%s: hero hidden" % tag)
	var y := hero.visual.position.y
	var flying := hero.visual.has_wings() and hero.visual.wing_mode == HeroVisual.WING_FLY
	if hero.mount == null and absf(y - (Hero.FLY_HEIGHT if flying else 0.0)) > 0.3:
		_wrong("%s: body at height %.2f" % [tag, y])
	if not hero.visual.scale.is_equal_approx(Vector3.ONE):
		_wrong("%s: body scale %s" % [tag, hero.visual.scale])
	var lock := hero._cast_until - Time.get_ticks_msec()
	if lock > 0:
		_wrong("%s: cast lock left %d ms" % [tag, lock])


func _stage(cls: StringName, lv: int, stars: int, parts: Array) -> void:
	_dress(cls, lv, stars)
	await _enter()
	Game.fill_loadout()
	var tag := "%s Lv.%d★%d" % [cls, lv, stars]
	var skills: Array = Game.skill_pool().filter(func(s): return Game.skill_unlocked(s))
	var locked: Array = Game.skill_pool().filter(func(s): return not Game.skill_unlocked(s) and int(s.level) <= lv and int(s.get("star", 0)) <= stars)
	print("STAGE %s: %d skills, atk %.0f, bar %s%s" % [tag, skills.size(), hero.stats.atk, Game.loadout(), "" if locked.is_empty() else " LOCKED " + str(locked.map(func(s): return "%s (%s)" % [s.id, Game.skill_lock_reason(s)]))])
	if OS.get_cmdline_user_args().has("stars") and stars > 0:
		skills = skills.filter(func(s): return s.has("star"))
	if parts.has("cast"):
		for skill in skills:
			await _cast_one(tag, skill)
	if parts.has("auto"):
		await _auto(tag)
	if parts.has("cut"):
		for skill in skills:
			await _cut(tag, skill)


func _put(skill: Dictionary) -> int:
	var id := ClassData.rank_id(skill)
	var at := Game.loadout().find(id)
	if at >= 0:
		return at
	var slot := ClassData.SLOTS if ClassData.in_buff_slot(skill) else 0
	if Game.is_signature_slot(slot):
		slot += 1
	if not Game.equip_skill(id, slot):
		return -1
	return slot


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


func _cast_one(tag: String, skill: Dictionary) -> void:
	_reset_hero()
	_fill()
	var id := String(skill.id)
	var slot := _put(skill)
	if slot < 0:
		_wrong("%s %s: cannot be put on the bar" % [tag, id])
		return
	await _wait(0.35)
	_reset_hero()
	if bool(skill.get("requires_wings", false)) and not hero.visual.has_wings():
		print("note %s %s needs wings" % [tag, id])
	hero.set_target(dummies[4])
	var before := _alive()
	lost.clear()
	var hp0 := int(Game.profile.hp)
	var atk := float(hero.stats.atk)
	var why := hero.use_skill(slot)
	if why != "":
		_wrong("%s %s: refused '%s'" % [tag, id, why])
		return
	var t0 := Time.get_ticks_msec()
	var cast_at := -1
	var lock_end := -1
	var gone := -1
	var buff := {}
	var summons := 0
	var heal := 0
	var last_hit := -1
	var seen_lost := 0.0
	# (Armageddon rains for 15 s; the Priest's ★150 holds the hero for 10.)
	var limit := 18000 if String(skill.shape) not in ["summon", "self"] else 6000
	while Time.get_ticks_msec() - t0 < limit or (Time.get_ticks_msec() < hero._cast_until and Time.get_ticks_msec() - t0 < 14000):
		await get_tree().process_frame
		var t := Time.get_ticks_msec() - t0
		if cast_at < 0 and float(hero.cooldowns.get(id, 0.0)) > 0.0:
			cast_at = t
		if cast_at >= 0 and lock_end < 0 and Time.get_ticks_msec() > hero._cast_until:
			lock_end = t
			hero.engaged = false
		heal = maxi(heal, int(Game.profile.hp) - hp0)
		for b in hero._buffs:
			if String(b.get("skill_id", b.get("id", ""))) == id or buff.is_empty():
				buff = b
		summons = maxi(summons, hero._summons.filter(func(s): return is_instance_valid(s)).size())
		var sum := 0.0
		for v in lost.values():
			sum += v
		if sum > seen_lost:
			seen_lost = sum
			last_hit = t
		if lock_end >= 0 and t > lock_end + 300 and (String(skill.shape) != "summon" or t > 2500):
			var extra := _more(_alive(), before)
			for k in extra.keys():
				if k.contains("summon") or k.contains("Aura") or k.contains("aura"):
					extra.erase(k)
			if extra.is_empty():
				gone = t
				break
	if cast_at < 0:
		_wrong("%s %s: never went out" % [tag, id])
		return
	var hits: Array = []
	for m in dummies:
		if is_instance_valid(m) and lost.has(m.get_instance_id()) and float(lost[m.get_instance_id()]) > 0.0:
			hits.append(snappedf(float(lost[m.get_instance_id()]) / atk / HeroStats.SKILL_POWER, 0.01))
	hits.sort()
	hits.reverse()
	var want := float(skill.get("mult", 0.0)) * hero.rank_mult(skill)
	print("CAST %s %s star %d %s cast %.2f lock %.2f lasthit %.2f gone %s want x%.2f got %s heal %.0f%% buffs %s summons %d" % [tag, id, int(skill.get("star", 0)), skill.shape,
		cast_at / 1000.0, (lock_end - cast_at) / 1000.0, (last_hit - cast_at) / 1000.0, "%.2f" % ((gone - cast_at) / 1000.0) if gone >= 0 else "NEVER", want, hits, 100.0 * heal / float(hero.stats.max_hp),
		hero._buffs.map(func(b): return "%s:%.0fs" % [b.get("skill_id", b.get("id", "?")), (float(b.until) - Time.get_ticks_msec()) / 1000.0]), summons])
	if gone < 0 and String(skill.shape) not in ["summon", "self"]:
		_wrong("%s %s: left behind %s" % [tag, id, _more(_alive(), before)])
	if want > 0.0 and hits.is_empty() and String(skill.shape) != "summon":
		_wrong("%s %s: hit nothing" % [tag, id])
	for h in hits:
		if not is_finite(h) or h < 0.0:
			_wrong("%s %s: strange number %s" % [tag, id, h])
	if (skill.get("fx", {}) as Dictionary).has("buff") and hero._buffs.is_empty():
		_wrong("%s %s: no buff" % [tag, id])
	if String(skill.shape) == "summon" and summons == 0 and not (skill.has("star")):
		_wrong("%s %s: nothing summoned" % [tag, id])
	_state("%s %s" % [tag, id])


func _auto(tag: String) -> void:
	Game.profile.loadout = []
	Game.profile.bar_off = []
	Game.fill_loadout()
	_reset_hero()
	_fill()
	var cast := {}
	hero._invulnerable_until = Time.get_ticks_msec() + 3600000
	lost.clear()
	hero.set_auto(true)
	var t0 := Time.get_ticks_msec()
	var stuck := 0
	while Time.get_ticks_msec() - t0 < 24000:
		await get_tree().process_frame
		if hero.last_cast_id != "":
			cast[hero.last_cast_id] = int(cast.get(hero.last_cast_id, 0)) + 1
			hero.last_cast_id = ""
		Game.profile.hp = int(float(hero.stats.max_hp) * (0.4 if (Time.get_ticks_msec() - t0) % 8000 < 2000 else 0.95))
	hero.set_auto(false)
	var quiet: Array = []
	for skill in Game.loadout_skills():
		if not skill.is_empty() and not cast.has(String(skill.id)):
			quiet.append("%s(cd %.0f left %.0f)" % [skill.id, float(skill.cd), float(hero.cooldowns.get(skill.id, 0.0))])
	var sum := 0.0
	for v in lost.values():
		sum += v
	print("AUTO %s cast %s never %s dealt x%.1f a second, haste %.2f cdr %.2f" % [tag, cast, quiet, sum / float(hero.stats.atk) / 24.0, float(hero.stats.haste), float(hero.stats.cdr)])
	if sum <= 0.0:
		_wrong("%s auto dealt nothing" % tag)
	await _wait(1.0)


## Each skill cut short in a way of its own turn: the hero falls, the target goes, the hero gets
## on or off its mount, a second skill is pressed at once.
func _cut(tag: String, skill: Dictionary) -> void:
	var ways := ["die", "gone", "mount", "again"]
	if OS.get_cmdline_user_args().has("half"):
		_turn += 1
		ways = ways.slice(0, 2) if _turn % 2 == 0 else ways.slice(2)
	for how in ways:
		_reset_hero()
		_fill()
		var id := String(skill.id)
		var slot := _put(skill)
		if slot < 0:
			continue
		await _wait(0.1)
		_reset_hero()
		hero.set_target(dummies[4])
		var before := _alive()
		if hero.use_skill(slot) != "":
			continue
		var t0 := Time.get_ticks_msec()
		while float(hero.cooldowns.get(id, 0.0)) <= 0.0 and Time.get_ticks_msec() - t0 < 2500:
			await get_tree().process_frame
		await _wait(randf_range(0.05, 0.9))
		match how:
			"die":
				hero._invulnerable_until = 0
				Game.profile.hp = 1
				hero.stats["dodge"] = 0.0
				hero.take_damage(1.0e12, dummies[0])
				if not hero.is_dead():
					Game.profile.hp = 1
					hero.take_damage(1.0e12, dummies[0])
				await _wait(0.8)
				hero.revive()
				Game.profile.hp = hero.stats.max_hp
			"gone":
				for k in [4, 0, 1]:
					var m := dummies[k]
					if is_instance_valid(m):
						m.remove_from_group("mobs")
						m.queue_free()
			"mount":
				Game.profile["mounts"] = {"thunder_wolf": 1}
				Game.profile["mount"] = "thunder_wolf"
				hero.toggle_ride()
			"again":
				for k in Game.loadout().size():
					hero.use_skill(k)
				hero.tap_attack()
		var t1 := Time.get_ticks_msec()
		var extra := {}
		while Time.get_ticks_msec() - t1 < 15000:
			await get_tree().process_frame
			if Time.get_ticks_msec() - t1 < 600 or Time.get_ticks_msec() < hero._cast_until:
				continue
			hero.engaged = false
			hero._pending = {}
			extra = _more(_alive(), before)
			for k in extra.keys():
				if k.contains("summon") or k.contains("Aura") or k.contains("aura") or k.contains("mount_visual"):
					extra.erase(k)
			if extra.is_empty():
				break
		if hero.mount != null:
			hero.dismount()
		if not extra.is_empty() and String(skill.shape) not in ["summon", "self"]:
			_wrong("%s %s cut by %s: left %s" % [tag, id, how, extra])
		await _wait(0.4 if not hero.has_meta("star_airborne") else 3.0)
		_state("%s %s cut by %s" % [tag, id, how])
	print("CUT %s %s" % [tag, skill.id])
