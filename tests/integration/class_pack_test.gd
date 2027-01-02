extends Node
## A damage class keeps its place beside the others on one foe AND on a pack (the owner's
## call, 2 Jan 2027: the Archer fell to half of them on a pack from Lv.100 on).
## tests/tools/class_dps_probe.tscn measures the real fights and sets the numbers; this
## reckons the same fight from the skills themselves, in a moment: the probe's hero and bar
## of each stage, its skills cast as auto casts them (Hero._auto_cast: the first ready slot,
## one that waited AUTO_TURN first), each with its real cast lock and cooldown, on one foe
## and on eight standing round the hero. Left out are
## a class's own extras (combos, runes, forms), so the others are only a yardstick: their
## median. Also: whom the Archer's moon arrow strikes. (Its sun lens: ascend_ult_archer_mage_test.)
##   godot --headless --path . res://tests/integration/class_pack_test.tscn
const Probe := preload("res://tests/tools/class_dps_probe.gd")
## The classes whose work is damage (ClassData.TUNE's role bands).
const DAMAGE: Array[StringName] = [&"warrior", &"archer", &"mage", &"summoner", &"lancer", &"assassin", &"darklord", &"muaythai", &"gunslinger", &"lunar", &"mechanic", &"parasol"]
## [level, stars, the whole Chatur set].
const STAGES := [[60, 0, false], [100, 0, false], [100, 100, false], [100, 300, false], [100, 500, false], [100, 500, true]]
## The band kept on one foe and on a pack, in this reckoning's own numbers (the real fights:
## data/skill_lines/archer.gd). Before the change the archer had 0.38-0.69 on a pack.
const ONE := [0.95, 1.3]
const PACK := [0.75, 1.35]
const FOES := 8
const RING := 3.5
const SECS := 60.0

var checks := 0
var failures := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("  FAIL: ", what)


func _ready() -> void:
	for stage in STAGES:
		var one := {}
		var pack := {}
		for cls in DAMAGE:
			OS.set_environment("DPS_CHATUR", "1" if stage[2] else "")
			Probe.build(cls, stage[0], stage[1])
			one[cls] = _fight("single", 1)
			pack[cls] = _fight("pack", FOES)
		var line := "Lv.%d ★%d%s" % [stage[0], stage[1], " จตุรเทพ" if stage[2] else ""]
		var a: float = one[&"archer"] / _median(one.values())
		var b: float = pack[&"archer"] / _median(pack.values())
		print("%s: the archer on one foe %.2f, on a pack %.2f of the median" % [line, a, b])
		print("    one  ", _row(one), "\n    pack ", _row(pack))
		check(a >= ONE[0] and a <= ONE[1], "%s: the archer's fight with one foe (%.2f of the damage classes' median) stays in %.2f-%.2f" % [line, a, ONE[0], ONE[1]])
		check(b >= PACK[0] and b <= PACK[1], "%s: the archer's fight with a pack (%.2f of the median) stays in %.2f-%.2f" % [line, b, PACK[0], PACK[1]])
	OS.set_environment("DPS_CHATUR", "")
	await _moon_arrow()
	print("CLASS PACK: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


## A monster that stands still and keeps what it takes.
class Post:
	extends Mob
	var taken := 0
	func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
		taken += amount
		return super.take_hit(amount, crit, color, attacker)


func _post(field: Node3D, hero: Hero, at: Vector3) -> Post:
	var mob := Post.new()
	mob.setup(&"dawn_stag", 100, at, hero)
	mob.position = at
	field.add_child(mob)
	mob.set_physics_process(false)
	mob.set_process(false)
	mob.max_hp = 1000000000000
	mob.hp = mob.max_hp
	return mob


## ศรทะลวงจันทรา for real: the whole on its line, its share ("splash") round the mark, an
## AI's shares (Pierce.splash_share) the same.
func _moon_arrow() -> void:
	Game.set_process(false)
	Probe.build(&"archer", 100, 100)
	Game.current_zone = &"meadow"
	var field := Node3D.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	var skill := hero._ranked(ClassData.find_skill(&"archer", "moonpiercer"))
	var off := float(skill.radius) - 0.5
	var posts := [_post(field, hero, Vector3(8, 0, 0)), _post(field, hero, Vector3(4, 0, 0.5)), _post(field, hero, Vector3(8, 0, off)), _post(field, hero, Vector3(8, 0, -off - 4.0)), _post(field, hero, Vector3(-4, 0, 0))]
	await get_tree().process_frame
	hero.refresh_stats()
	hero.stats.crit = -10.0
	hero.set_target(posts[0])
	hero._cast(ClassData.find_skill(&"archer", "moonpiercer"))
	var seq := hero.get_node_or_null("StarCast_moonpiercer") as StarSkillSequence
	check(seq != null, "the moon arrow is cast")
	for i in 90:
		if is_instance_valid(seq) and not seq.is_queued_for_deletion():
			seq._process(1.0 / 30.0)
	var whole := maxf(float(posts[0].taken), 1.0)
	var want := [1.0, 1.0, float(skill.splash), 0.0, 0.0]
	for i in posts.size():
		check(absf(float(posts[i].taken) / whole - want[i]) < 0.17 * want[i] + 0.001, "foe %d takes %.2f of the arrow (%.2f)" % [i, want[i], float(posts[i].taken) / whole])
		check(is_equal_approx(Pierce.splash_share(skill, hero.global_position, posts[0].global_position, posts[i]), want[i]), "foe %d: an AI's arrow gives it the same share" % i)
	check(String(skill.desc).contains("%d%%" % int(round(float(skill.splash) * 100.0))), "its text says the share (%s)" % skill.desc)
	field.queue_free()
	await field.tree_exited
	Game.has_profile = false


func _row(d: Dictionary) -> String:
	var m := _median(d.values())
	return " ".join(d.keys().map(func(k): return "%s %.2f" % [k, d[k] / m]))


func _median(values: Array) -> float:
	values.sort()
	var half := values.size() / 2
	return float(values[half]) if values.size() % 2 == 1 else (float(values[half - 1]) + float(values[half])) * 0.5


## Damage a second over SECS of the hero in Game.profile.
func _fight(mode: String, count: int) -> float:
	var p := Game.profile
	var cls := Game.class_id()
	p.loadout = Probe.ascended_bar(cls, mode) if Game.is_ascended() else Probe.best_bar(cls, mode)
	var skills: Array = Game.class_data().skills.filter(func(s): return not s.is_empty() and Game.skill_unlocked(s))
	# Its attack buffs run all the time.
	var buffs := {"atk": 0.0, "crit": 0.0}
	for s in skills:
		var buff: Variant = (s.get("fx", {}) as Dictionary).get("buff")
		if String(s.shape) == "self" and buff is Dictionary:
			for key in buffs:
				buffs[key] += SkillRank.buff_value(buff, key, Game.effective_rank(s)) if buff.has(key) else 0.0
	var stats := HeroStats.compute(p, buffs)
	var haste := float(stats.get("haste", 0.0))
	var blow := float(stats.atk) * (1.0 + clampf(float(stats.crit), 0.0, 1.0) * (HeroStats.CRIT_DAMAGE + float(stats.get("crit_dmg", 0.0)) - 1.0))
	var strikes := skills.filter(func(s): return float(s.get("mult", 0.0)) > 0.0)
	var ready := {}
	var total := 0.0
	var t := 0.0
	var attack: Dictionary = Game.class_attack()
	while t < SECS:
		var pick := {}
		var waited := Hero.AUTO_TURN
		for s in strikes:
			if float(ready.get(s.id, 0.0)) > t:
				continue
			var since := t - float(ready.get(s.id, 0.0))
			if pick.is_empty() or since >= waited:
				if since >= waited:
					waited = since
				pick = s
		if pick.is_empty():
			var step := float(attack.interval) * (1.0 - haste)
			total += float(attack.mult)
			t += step
			continue
		var s := SkillRank.scaled(pick, Game.effective_rank(pick))
		ready[pick.id] = t + maxf(SkillRank.cooldown(pick, Game.effective_rank(pick)) * (1.0 - haste) * (1.0 - float(stats.get("cdr", 0.0))), 0.1)
		var worth := float(pick.mult) * SkillRank.power(Game.effective_rank(pick)) * HeroStats.SKILL_POWER
		if String(s.shape) == "summon":
			# Its creatures strike one foe each until the fight ends.
			ready[pick.id] = SECS
			var interval := float((s.summon as Dictionary).get("interval", 1.2))
			total += worth * SkillRank.summon_count(s, Game.effective_rank(pick)) * (SECS - t) / interval * SkillRank.SUMMON_HIT_SHARE
		else:
			total += worth * reach(s, count)
		t += maxf(_lock(s, haste), 0.3)
	return total * blow / SECS


## How long the cast holds its hero.
func _lock(s: Dictionary, haste: float) -> float:
	if ParasolBeam.is_beam(s):
		return float(s.beam.secs)
	if not s.has("star"):
		return float(s.hit_delay) * (1.0 - haste) + 0.09
	var seq := StarSkillSequence.new()
	seq.skill = s
	seq._plan()
	var end: float = seq.end
	seq.free()
	return end


## How many foes' worth of its whole multiplier a cast lands on [param count] foes: the
## mark alone, or FOES in a ring round the hero (the mark straight ahead).
static func reach(s: Dictionary, count: int) -> float:
	if count <= 1:
		return 1.0
	var mark := Vector3(0, 0, RING)
	var sum := 0.0
	for i in count:
		var at := mark.rotated(Vector3.UP, TAU * float(i) / float(count))
		var body := 0.5
		var on_line := at.z >= -body and absf(at.x) <= float(s.get("width", 1.3)) + body
		match String(s.shape):
			"burst":
				sum += 1.0 if RING <= float(s.radius) + 0.6 else 0.0
			"blast":
				sum += 1.0 if at.distance_to(mark) <= float(s.radius) + body else 0.0
			"fan":
				sum += 1.0 if i < int(s.hits) else 0.0
			"chain":
				sum += pow(0.85, i) if i < int(s.hits) and not s.has("star") else 1.0 if i < 5 and s.has("star") else 0.0
			"beam":
				sum += 1.0 if on_line else 0.0
			_:
				if i == 0 or (bool(s.get("line", false)) or s.has("pierce")) and on_line:
					sum += 1.0
				elif s.has("splash") and at.distance_to(mark) <= float(s.radius) + body:
					sum += float(s.splash)
	return sum
