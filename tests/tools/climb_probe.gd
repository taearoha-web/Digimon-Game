extends Node
## A brand-new hero played by a script the way a careful newcomer plays: takes the elder's
## quests, hunts the quest's map on auto, wears what it finds when it is better, spends its
## stat points, buys potions with its own gold, learns the books it can pay for, takes the
## advancements and turns the quests in. Nothing is given to it. Prints a line per level
## and every death; ends at a level or after a stretch of game time.
## What monsters drop is used as it comes: candies eaten, gift boxes opened, a Santa box
## exchanged from the weekly pieces and opened, the worn gear enhanced to +5 with the jewels.
##   godot --headless --path . res://tests/tools/climb_probe.tscn -- CLASS MINUTES SPEED [TO_LEVEL] [START_LEVEL]
## With a fresh XDG_DATA_HOME. MINUTES are game minutes; SPEED is Engine.time_scale: only 1
## is true for the fights (casts are timed in real milliseconds, a faster clock makes the
## hero cast that much slower), more is good enough to see the way from quest to quest.
## (libfaketime with "x3" makes every clock of the process run faster alike.)
## START_LEVEL -1 goes on from the hero and the minute the last run in the same
## XDG_DATA_HOME ended with. The minutes count the walks to the camps (which are not
## played), WALK_HOME a trip through the village and LOAD a change of map.

var main: Node
var sim := 0.0
var _deaths := 0
var _level := 1
var _level_at := 0.0
var _fell := {}
## The boss that beat the hero -> its level then: it comes back two levels later.
var _beaten := {}
var _spent := 0
var _bag_full := 0
var _calm_at := 0.0
var _told_at := -1
var _marks := 0
var _late := 0
var _mark := {"kills": 0, "exp": 0.0, "sim": 0.0, "quest": 0.0, "deaths": 0, "walk": 0.0, "ms": 0}
var _quest_exp := 0.0
var _walked := 0.0
const STATE := "user://climb.json"
## Seconds a player needs in the village: to the elder, the shop and the crystal (about
## 110 m at the hero's pace) and the taps there; and for a map to open on a phone.
const WALK_HOME := 35.0
const LOAD := 4.0
const MARK := 300.0


func _physics_process(delta: float) -> void:
	sim += delta


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var cls := StringName(args[0]) if args.size() > 0 else &"warrior"
	var minutes := float(args[1]) if args.size() > 1 else 30.0
	var speed := float(args[2]) if args.size() > 2 else 1.0
	var to_level := int(args[3]) if args.size() > 3 else 100
	main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	add_child(main)
	await get_tree().create_timer(0.5).timeout
	# The reopened world from its first minute on.
	var before: Dictionary = {}
	if args.size() > 4 and int(args[4]) == -1:
		before = JSON.parse_string(FileAccess.get_file_as_string(STATE))
		sim = float(before.sim)
		_quest_exp = float(before.quest)
		_walked = float(before.walk)
		_deaths = int(before.deaths)
		minutes += sim / 60.0
	WorldPresence.clock_offset = float(WorldPlayers.START_UNIX) + 60.0 + sim - WorldPlayers.now()
	_marks = int(sim / MARK)
	Engine.time_scale = speed
	Engine.max_physics_steps_per_frame = 16
	Engine.max_fps = 30
	if before.is_empty():
		Game.new_profile(cls, "มือใหม่", FaceKit.default_look())
	else:
		print("loaded ", Game.load_game())
	if args.size() > 4 and int(args[4]) > 1:
		_grown(int(args[4]))
	_level = int(Game.profile.level)
	Game.toast.connect(_heard)
	main.title_screen.queue_free()
	main.title_screen = null
	main._enter_loaded()
	await _arrive()
	_note()
	# A machine too slow for the clock ends the run in time too.
	_late = Time.get_ticks_msec() + int((minutes * 60.0 - sim) * 1100.0)
	while not _over(minutes) and int(Game.profile.level) < to_level:
		await _round(minutes)
	_row("END")
	_marked()
	Game.save()
	var f := FileAccess.open(STATE, FileAccess.WRITE)
	f.store_string(JSON.stringify({"sim": sim, "quest": _quest_exp, "walk": _walked, "deaths": _deaths}))
	f.close()
	print("climb_probe %s: Lv.%d in %.0f game min, %d deaths, %d kills, gold %d (spent on potions %d), quests done %d, loot lost to a full bag %d" % [cls, Game.profile.level, sim / 60.0,
		_deaths, Game.profile.kills, Game.profile.gold, _spent, Game.profile.quests.values().filter(func(q): return q.status == "done").size(), _bag_full])
	get_tree().quit()


## A later start: the level's gear is bought at the shop's worth only (common, unenhanced).
func _grown(level: int) -> void:
	var p := Game.profile
	var rng := RandomNumberGenerator.new()
	rng.seed = level
	p.level = level
	p.adv = JobData.adv_for_level(level)
	p.points = Game.STAT_POINTS_PER_LEVEL * (level - 1)
	p.gold = level * 60
	for slot in ItemData.EQUIP_SLOTS:
		if slot != "wings":
			p.equip[slot] = ItemData.generate(maxi(1, level - 3), Game.class_id(), rng, 1, slot)
	for id in QuestData.ORDER:
		if int(QuestData.get_quest(id).level) < level - 1:
			p.quests[id] = {"status": "done", "progress": 0}
	preload("res://tests/integration/test_hero.gd").read_books()
	_spend_points()
	Game.fill_loadout()
	p.hp = Game.stats_now().max_hp


func _heard(text: String, _kind: StringName) -> void:
	if text.contains("กระเป๋าเต็ม"):
		_bag_full += 1


func _over(minutes: float) -> bool:
	return sim >= minutes * 60.0 or Time.get_ticks_msec() > _late


## Time the script does not play (a walk, a map opening): counted on every clock.
func _pass(seconds: float) -> void:
	sim += seconds
	_walked += seconds
	WorldPresence.clock_offset += seconds


## EXP earned since Lv.1, stars too.
static func lifetime(p: Dictionary) -> float:
	var total := float(p.exp)
	for lv in range(1, int(p.level)):
		total += HeroStats.exp_to_next(lv)
	var para: Dictionary = p.get("paragon", {})
	for star in int(para.get("level", 0)):
		total += float(HeroStats.star_need(star))
	return total + float(para.get("exp", 0))


func _note() -> void:
	_mark = {"kills": int(Game.profile.kills), "exp": lifetime(Game.profile), "sim": sim, "quest": _quest_exp, "deaths": _deaths, "walk": _walked, "ms": Time.get_ticks_msec()}


## Every MARK seconds: the level and what the last stretch brought.
func _marked() -> void:
	var span := maxf(1.0, sim - float(_mark.sim))
	var got := lifetime(Game.profile) - float(_mark.exp)
	var played := span - (_walked - float(_mark.walk))
	print("MARK %.1f min Lv.%d *%d | last %.1f min: %.1f kills/min, exp %.0f/min (quests %.0f%%), walks %.0f%%, deaths %d | candy x%.0f santa x%d event x%.2f gold %d weapon %s +%d clock %.2f" % [sim / 60.0, Game.profile.level, int(Game.paragon().level),
		span / 60.0, (int(Game.profile.kills) - int(_mark.kills)) * 60.0 / span, got * 60.0 / span, 100.0 * (_quest_exp - float(_mark.quest)) / maxf(1.0, got), 100.0 * (_walked - float(_mark.walk)) / span, _deaths - int(_mark.deaths),
		Candy.exp_mult(), SantaBox.mult(), WorldEvents.exp_multiplier(WorldPresence.clock()), Game.profile.gold, Game.profile.equip.get("weapon", {}).get("name", "-"), int(Game.profile.equip.get("weapon", {}).get("plus", 0)),
		played * 1000.0 / maxf(1.0, Time.get_ticks_msec() - int(_mark.ms))])
	_note()


## What a player does with its finds at once: a candy, a gift box, a Santa box.
func _finds() -> void:
	for i in Game.profile.inv.size():
		var it: Dictionary = Game.profile.inv[i]
		if it.get("kind", "") == "potion" and (ItemData.POTIONS[it.id] as Dictionary).has("candy") and Candy.left() <= 0.0:
			Game.use_potion_at(i)
			print("  candy at %.1f min" % (sim / 60.0))
			break
	if Game.jewel_count(Christmas.GIFT) > 0:
		var got := Christmas.open_gifts(Game.jewel_count(Christmas.GIFT))
		print("  %d gift boxes at %.1f min: gold %d, %s" % [got.opened, sim / 60.0, got.gold, ", ".join((got.items as Array).map(func(x): return "%s x%d" % [ItemData.name_of(x), int(x.get("count", 1))]))])
	if WeeklyCollect.problem(WeeklyCollect.SANTA, WorldPresence.clock()) == "":
		WeeklyCollect.exchange(WeeklyCollect.SANTA)
	if SantaBox.left() <= 0.0 and Game.jewel_count(SantaBox.ID) > 0:
		print("  %.1f min: %s" % [sim / 60.0, SantaBox.open().text])


## What the shop has for the level (ShopScreen._stock), when it is clearly better than the
## worn piece and costs no more than half the gold.
func _shop_gear() -> void:
	var level := int(Game.profile.level)
	var stock := RandomNumberGenerator.new()
	stock.seed = hash("%d|%s" % [ItemData.tier_for(level), Game.profile.class])
	for slot in ItemData.SLOTS:
		var item := ItemData.generate(maxi(1, level), Game.class_id(), stock, 0 if stock.randf() < 0.65 else 1, slot)
		if ItemData.buy_price(item) * 2 > int(Game.profile.gold) or Game.equip_problem(item) != "":
			continue
		var with: Dictionary = Game.profile.equip.duplicate()
		with[item.slot] = item
		if _worth(with) > _worth(Game.profile.equip) * 1.04 and Game.buy_item(item):
			print("  bought %s for %d at Lv.%d" % [ItemData.name_of(item), ItemData.buy_price(item), level])
			_wear()


## The worn gear, the weapon first, to +5 while the purple jewels last.
func _forge() -> void:
	for slot in ["weapon", "armor", "helm", "boots"]:
		var item: Dictionary = Game.profile.equip.get(slot, {})
		while not item.is_empty() and int(item.get("plus", 0)) < 5 and int(item.level) >= int(Game.profile.level) - 12:
			if not Game.enhance_item(item) in ["ok", "fail"]:
				break


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _arrive() -> void:
	while main._traveling or main.zone == null or not main.zone.is_built or main.zone.hero == null:
		await get_tree().process_frame


func _go(id: StringName) -> void:
	await _arrive()
	if Game.current_zone != id:
		var why := ZoneData.access_reason(id, int(Game.profile.level), int(Game.paragon().level))
		if why != "":
			print("  LOCKED %s: %s (Lv.%d)" % [id, why, Game.profile.level])
			return
		main.go(id, false, true)
		_pass(LOAD)
		await _wait(0.5)
		await _arrive()


func _row(tag: String) -> void:
	var s := Game.stats_now()
	print("%s %6.1f min Lv.%d (+%.1f min) hp %d atk %d def %d gold %d potions %d/%d bag %d/%d deaths %d kills %d quest %s zone %s" % [tag, sim / 60.0, Game.profile.level, (sim - _level_at) / 60.0,
		s.max_hp, s.atk, s.def, Game.profile.gold, Game.total_potions("hp"), Game.total_potions("mp"), Game.profile.inv.size(), Game.bag_size(), _deaths, Game.profile.kills, QuestData.current_quest(), Game.current_zone])


## One stay in the village (turn in, take, sell, buy, learn, advance) and one hunt.
func _round(minutes: float) -> void:
	await _go(&"town")
	_pass(WALK_HOME)
	_village()
	var id := QuestData.current_quest()
	var quest := QuestData.get_quest(id)
	var to := &"meadow"
	if Game.quest_status(id) == "active" and ZoneData.access_reason(StringName(quest.zone), int(Game.profile.level), 0) == "":
		to = StringName(quest.zone)
	else:
		# Nothing to hunt for the elder yet: the best map the level opens.
		for z in ZoneData.ZONES:
			var row: Dictionary = ZoneData.ZONES[z]
			if row.has("boss") and int(row.level[0]) <= int(Game.profile.level) and int(row.level[0]) >= int(ZoneData.ZONES[to].level[0]) and int(row.level[1]) < 100:
				to = z
	await _go(to)
	await _hunt(minutes, id, quest)


func _village() -> void:
	var id := QuestData.current_quest()
	if Game.quest_status(id) == "ready":
		print("  turned in %s at %.1f min Lv.%d" % [id, sim / 60.0, Game.profile.level])
		var had := lifetime(Game.profile)
		main._reward_quest(id)
		_quest_exp += lifetime(Game.profile) - had
		id = QuestData.current_quest()
	if id != "" and Game.quest_status(id) == "new" and QuestData.unlock_problem(QuestData.get_quest(id)) == "":
		Game.set_quest(id, "active", 0)
	main.dialog.close()
	if Game.advance_problem() == "" and Game.next_step_stars() == 0 and Game.advance():
		print("  advanced to %s at Lv.%d, gold left %d" % [Game.class_data().name, Game.profile.level, Game.profile.gold])
	_finds()
	_spend_points()
	_wear()
	_shop_gear()
	_forge()
	for i in range(Game.profile.inv.size() - 1, -1, -1):
		if Game.profile.inv[i].get("kind", "") == "equip":
			Game.sell_item(i)
	for stage in SkillBook.stages(Game.class_id()):
		if int(stage.level) <= int(Game.profile.level) and not SkillBook.learned(Game.profile, stage) and Game.book_problem(stage) == "" and int(Game.profile.gold) > SkillBook.price(stage) * 2:
			var said := Game.buy_book(String(stage.id))
			print("  book %s: %s (gold %d)" % [stage.id, said if said != "" else "ok", Game.profile.gold])
	Game.fill_loadout()
	var level := int(Game.profile.level)
	for kind in ["hp", "mp"]:
		var potion := ItemData.potion(DailyPass.potion_id(level).replace("hp", kind), 1)
		var price := ItemData.buy_price(potion)
		var want := (25 if kind == "hp" else 10) - Game.total_potions(kind)
		var n := clampi(int(Game.profile.gold * (0.6 if kind == "hp" else 0.3)) / maxi(1, price), 0, maxi(0, want))
		if n > 0:
			_spent += price * n
			Game.buy_item(ItemData.potion(String(potion.id), n))


func _spend_points() -> void:
	Game.attr_fill_for_gear()
	var key := String(Game.class_data().main)
	while int(Game.profile.points) > 0:
		if not Game.spend_point(key if int(Game.profile.points) % 3 != 0 else "vit"):
			break


func _worth(equip: Dictionary) -> float:
	var p := Game.profile.duplicate(false)
	p["equip"] = equip
	var s := HeroStats.compute(p)
	return float(s.atk) * 4.0 + float(s.def) * 3.0 + float(s.max_hp) * 0.35


func _wear() -> void:
	for i in range(Game.profile.inv.size() - 1, -1, -1):
		if i >= Game.profile.inv.size():
			continue
		var item: Dictionary = Game.profile.inv[i]
		if item.get("kind", "") != "equip" or Game.equip_problem(item) != "":
			continue
		var with: Dictionary = Game.profile.equip.duplicate()
		with[item.slot] = item
		if _worth(with) > _worth(Game.profile.equip):
			Game.equip_from_bag(i)


func _hunt(minutes: float, id: String, quest: Dictionary) -> void:
	var zone: Zone = main.zone
	var hero: Hero = zone.hero
	# A quest that is not open yet is not hunted for.
	var target := StringName(quest.get("target", "")) if Game.quest_status(id) == "active" else &""
	var start := sim
	var kills := int(Game.profile.kills)
	var kill_at := sim
	hero.set_auto(false)
	while not _over(minutes) and is_instance_valid(hero) and main.zone == zone:
		await _wait(0.5)
		if not is_instance_valid(hero) or main.zone != zone:
			break
		if hero.is_dead():
			_deaths += 1
			var by := "%s Lv.%d" % [zone.zone_id, Game.profile.level]
			_fell[by] = int(_fell.get(by, 0)) + 1
			_row("  DIED")
			if bool(MonsterData.get_monster(target).get("boss", false)):
				_beaten[target] = int(Game.profile.level)
			var last: Mob = hero.last_hit_by as Mob if is_instance_valid(hero.last_hit_by) else null
			var angry := 0
			for node in get_tree().get_nodes_in_group("mobs"):
				if node is Mob and (node as Mob).hostile and (node as Mob).global_position.distance_to(hero.global_position) < 12.0:
					angry += 1
			print("    by %s Lv.%d; %d hostile within 12 m; fight of %.1f s" % [last.template.get("name", "?") if last else "?", last.level if last else 0, angry, sim - _calm_at])
			while is_instance_valid(hero) and main.zone == zone:
				await get_tree().process_frame
			await _arrive()
			return
		_finds()
		if int(sim / MARK) != _marks:
			_marks = int(sim / MARK)
			_marked()
		if int(sim / 30.0) != _told_at:
			_told_at = int(sim / 30.0)
			for node in get_tree().get_nodes_in_group("mobs"):
				if node is Mob and (node as Mob).is_boss and (node as Mob).monster_id == target:
					print("    %.1f min: %s has %d of %d hp, %.0f m away, target %s" % [sim / 60.0, (node as Mob).template.name, (node as Mob).hp, (node as Mob).max_hp, (node as Mob).global_position.distance_to(hero.global_position),
						"it" if hero.target == node else str(hero.target)])
		if Game.profile.hp >= int(hero.stats.max_hp * 0.98):
			_calm_at = sim
		if int(Game.profile.level) > _level:
			_level = int(Game.profile.level)
			_row("LEVEL")
			_level_at = sim
			_spend_points()
			_wear()
		var wants_home := Game.quest_status(id) == "ready" or (Game.total_potions("hp") <= 1 and int(Game.profile.gold) > 150) or Game.inventory_free() <= 2
		if Game.quest_status(id) == "new" and QuestData.unlock_problem(quest) == "":
			wants_home = true
		if Game.quest_status(id) != "active" and sim - start > 240.0:
			wants_home = true
		if wants_home and get_tree().get_nodes_in_group("loot").is_empty():
			return
		if int(Game.profile.kills) != kills:
			kills = int(Game.profile.kills)
			kill_at = sim
		# Nothing near for a while: a player walks on (a boss is waited for).
		if not hero.auto or (sim - kill_at > 25.0 and (hero.target == null or not is_instance_valid(hero.target))):
			kill_at = sim
			_to_prey(zone, hero, &"" if int(_beaten.get(target, -9)) + 2 > int(Game.profile.level) else target)
			hero.set_auto(true)


## To the edge of the nearest camp where the quest's monster lives, on the hero's side, as
## one who walks there; a boss is met 8 m away. (The walk itself is not played.)
func _to_prey(zone: Zone, hero: Hero, target: StringName) -> void:
	var here := Vector2(hero.global_position.x, hero.global_position.z)
	var best := {}
	for camp in zone._camps:
		if target != &"" and not (camp.monsters as Array).has(target):
			continue
		if best.is_empty() or here.distance_to(camp.pos) < here.distance_to(best.pos):
			best = camp
	var to := Vector2.INF
	var reach := 8.0
	if not best.is_empty():
		to = best.pos
		reach = float(best.radius) + 2.0
	else:
		for node in get_tree().get_nodes_in_group("mobs"):
			if node is Mob and not (node as Mob).is_dead() and (node as Mob).monster_id == target:
				to = Vector2((node as Mob).global_position.x, (node as Mob).global_position.z)
	if to.is_finite():
		var side := (here - to).normalized() * reach
		_pass(maxf(0.0, here.distance_to(to) - reach) / maxf(1.0, float(hero.stats.speed)))
		hero.global_position = Vector3(to.x + side.x, 0.3, to.y + side.y)
