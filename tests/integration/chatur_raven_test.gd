extends Node
## ขี่อีกาจักรพรรดิถล่มฟ้า, the Dark Lord's Chatur skill (chatur_lord_yama, RavenForm):
##   the shares of the ride, the shadows and the crossing add up to 1, on one foe and on every
##     foe of a pack, whether he strikes all the time or never; 12 of 20 foes are struck
##   a foe that dies, a caster that falls or changes map stops it cleanly, in the ride and in
##     the form; body, raven, wings, plate, camera and mount are always given back
##   the form: +30% on all he deals (never twice), +20% speed, 15% less taken, 20 s; a place of
##     its own beside the class's three own buffs, for the hero and the AIs, and on the bars
##   its text agrees with its numbers; companions, rivals and guild fighters do the same
##   one whole cast never fells a fighter of equal gear from full HP
##   godot --headless --path . res://tests/integration/chatur_raven_test.tscn
const Probe := preload("res://tests/tools/class_dps_probe.gd")
const Kit := preload("res://combat/ascend_ult/_ult_kit.gd")
const DL := &"darklord"
const ID := "chatur_lord_yama"
const THREE := ["emperors_command", "lords_dominion", "crown_of_dual_realms"]
const STEP := 0.05
const EPS := 0.001


## A monster that keeps what each hit took off it.
class Dummy:
	extends Mob
	var taken := 0
	var hits := 0
	func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
		var before := hp
		var killed := super.take_hit(amount, crit, color, attacker)
		taken += before - hp
		hits += 1
		return killed


## A fighter of equal gear: what it would have lost.
class Foe:
	extends Rival
	var taken := 0
	func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
		var before := hp
		var killed := super.take_hit(amount, crit, color, attacker)
		taken += before - hp
		return killed


var checks := 0
var failures := 0


func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", message)


func _ready() -> void:
	InputSetup.ensure_defaults()
	WorldEvents.festival_enabled = false
	GameSettings.load_settings()
	GameSettings.combat_hitstop = false
	GameSettings.ult_cutin = false
	Game.set_process(false)
	_data()
	await _whole(1, true)
	await _whole(6, true)
	await _whole(3, false)
	await _twenty()
	await _foe_dies()
	await _ride_breaks()
	await _form_ends()
	await _four_buffs()
	await _worth()
	await _allies()
	await _rivals()
	await _players()
	Game.has_profile = false
	print("chatur_raven_test: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


# --- helpers ----------------------------------------------------------------------

func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


## The Dark Lord in the whole Chatur set, ★500.
func _profile() -> void:
	Probe.build(DL, 100, 500)
	for slot in ChaturGear.SLOTS:
		var piece: Dictionary = ChaturGear.item(String(DL), slot)
		piece.plus = ItemData.MAX_PLUS
		Game.profile.equip[slot] = piece
	Game.profile.mp = 100000
	Game.current_zone = &"meadow"


func _skill() -> Dictionary:
	return ClassData.find_skill(DL, ID)


func _field(spots: Array) -> Array:
	var field := Node3D.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = Vector3.ZERO
	var mobs: Array = []
	for spot: Vector3 in spots:
		var mob := Dummy.new()
		mob.setup(&"dawn_stag", 100, spot, hero)
		mob.position = spot
		field.add_child(mob)
		mob.set_physics_process(false)
		mob.hp = 1000000000000
		mob.max_hp = mob.hp
		mobs.append(mob)
	await _frames()
	_plain(hero)
	hero.set_raven_attack(false)
	return [field, hero, mobs]


## Sure to hit, never a crit, no defence: a blow is its raw power.
func _plain(hero: Hero) -> void:
	hero.refresh_stats()
	hero.stats.crit = -10.0
	hero.stats["lifesteal"] = 0.0
	hero.stats.dodge = 0.0
	hero.stats["cdr"] = 0.0
	Game.profile.hp = int(hero.stats.max_hp)
	for mob: Mob in get_tree().get_nodes_in_group("mobs"):
		mob.stats.def = 0.0


func _ring(n: int, out := 3.0) -> Array:
	return range(n).map(func(i): return Vector3(cos(TAU * i / n), 0, sin(TAU * i / n)) * (out + 0.3 * float(i % 3)))


func _cast(hero: Hero, target: Mob) -> Node:
	var ult := AscendUlt.hero_cast(hero, _skill(), Vector3.ZERO, target)
	if ult:
		ult.set_process(false)
	return ult


func _step(node: Node, seconds: float) -> void:
	var t := 0.0
	while t < seconds and is_instance_valid(node) and not (bool(node.get("gone")) if "gone" in node else bool(node.get("ended"))):
		node._process(STEP)
		t += STEP


## The ride to its end; the form it turns into, stopped in its first moment.
func _ride(ult: Node, who: Node3D) -> RavenForm:
	_step(ult, 9.0)
	var form := RavenForm.of(who)
	if form:
		form.set_process(false)
	return form


## The form to its end; [param strike] is called at the caster's own rate (null: never).
func _live(form: RavenForm, strike: Variant, until := 99.0) -> int:
	var next := 0.2
	var thrown := 0
	while is_instance_valid(form) and not form.ended and form.clock < until:
		if strike != null and form.clock >= next:
			(strike as Callable).call()
			next += form._interval()
			thrown += 1
		form._process(STEP)
	return thrown


## Everything given back: on the ground, seen, free, the raven on the arm.
func _back(hero: Hero, what: String) -> void:
	var raven := DarkRaven.of(hero)
	check(RavenForm.of(hero) == null and not hero.has_meta("star_airborne"), "%s: no form, not in the air" % what)
	check(not hero._buffs.any(func(b): return BuffBook.is_form(b)), "%s: no buff of it left" % what)
	check(hero.visual.visible and not hero.visual.aloft and not hero.visual.seated, "%s: the body is his own again" % what)
	check(Vector2(hero.visual.position.x, hero.visual.position.z).length() < 0.01 and hero.visual.position.y < 0.7 and hero.visual.scale.is_equal_approx(Vector3.ONE), "%s: it stands where he stands (%s)" % [what, hero.visual.position])
	check(raven != null and raven.away == DarkRaven.Away.HERE and raven.visible, "%s: the raven is on the arm" % what)
	check(hero._cast_until <= Time.get_ticks_msec() + 60, "%s: he may move and cast (%d ms)" % [what, hero._cast_until - Time.get_ticks_msec()])
	for node in hero.visual.find_children("Wings_*", "", true, false):
		check((node as Node3D).visible, "%s: his own wings are back" % what)


## The decorations still taken, but the raven's own stardust (it comes with its plumage
## whenever there is room, and is not the skill's).
func _left() -> int:
	return VfxBudget.counters().decorations - VfxBudget._held.values().filter(func(h: Array) -> bool:
		var node := instance_from_id(int(h[0])) as Node
		return node != null and node.get_parent() is DarkRaven).size()


func _free_field(field: Node, what := "") -> void:
	# What the art left burns out by itself.
	Engine.time_scale = 10.0
	for i in 600:
		if _left() == 0:
			break
		await get_tree().process_frame
	Engine.time_scale = 1.0
	if what != "":
		check(_left() == 0 and VfxBudget.counters().particles == 0 and VfxBudget.counters().lights == 0, "%s leaves nothing on the field (%s)" % [what, VfxBudget.counters()])
	field.queue_free()
	await field.tree_exited
	await _frames(3)


# --- the numbers and the words ---------------------------------------------------------

func _data() -> void:
	_profile()
	var skill := _skill()
	check(String(skill.name) == "ขี่อีกาจักรพรรดิถล่มฟ้า" and is_equal_approx(float(skill.mult), 94.0), "its name and its step of the ladder (%s x%.0f)" % [skill.name, float(skill.mult)])
	var ride := 0.0
	for beat in ChaturSkillData.beats(DL):
		ride += float(beat[1])
	check(absf(ride + RavenForm.SHADOWS + RavenForm.CROSSING - 1.0) < EPS, "the shares add up to 1 (%.2f + %.2f + %.2f)" % [ride, RavenForm.SHADOWS, RavenForm.CROSSING])
	var text := String(skill.desc)
	var beats: Array = ChaturSkillData.beats(DL)
	var pct := func(v: float) -> String: return "%d%%" % int(round(v * 100.0))
	for words in [
			"รัศมี %d เมตร (สูงสุด %d ตัว) %d รอบ" % [int(ChaturSkillData.REACH), ChaturSkillData.MAX_FOES, beats.size() - 1],
			"รอบละ %s ของพลังสกิล" % pct.call(beats[0][1]), "ดิ่งลงมาคู่กัน %s" % pct.call(beats[2][1]),
			ChaturSkillData.fx_text(ChaturSkillData.FX[DL][0]), ChaturSkillData.fx_text(ChaturSkillData.FX[DL][1]),
			"%d วิ: ดาเมจ +%s เดินเร็ว +%s รับดาเมจน้อยลง %s" % [int(RavenForm.SECS), pct.call(RavenForm.DEALT), pct.call(RavenForm.SPEED), pct.call(RavenForm.GUARD)],
			"รัศมี %d เมตร (รวม %s)" % [int(RavenForm.REACH), pct.call(RavenForm.SHADOWS)], "ผ่าศัตรู %s" % pct.call(RavenForm.CROSSING)]:
		check(text.contains(words), "its text says '%s'" % words)
	check(not text.contains("พญายม"), "nothing of the old skill in its text")
	var buff := RavenForm.buff()
	check(is_equal_approx(float(buff.dealt), 0.3) and is_equal_approx(float(buff.speed), 0.2) and is_equal_approx(float(buff.guard), 0.15) and is_equal_approx(float(buff.secs), 20.0), "the buff's numbers (%s)" % str(buff))


# --- one foe, a pack, twenty ------------------------------------------------------------

func _whole(count: int, striking: bool) -> void:
	_profile()
	var built := await _field(_ring(count) + [Vector3(20, 0, 0)])
	var field: Node3D = built[0]
	var hero: Hero = built[1]
	var mobs: Array = built[2]
	var far: Dummy = mobs.pop_back()
	var ult := _cast(hero, mobs[0])
	check(ult != null and DarkRaven.of(hero).away == DarkRaven.Away.FLOWN, "the release: the raven leaves the arm")
	if ult == null:
		return
	var total: float = ult.total_mult
	_step(ult, 1.0)
	check(hero.has_meta("star_airborne") or ult.clock < 1.3, "he is taken up")
	_step(ult, 0.6)
	check(hero.has_meta("star_airborne") and hero.visual.global_position.y > 1.0 and hero.global_position.length() < 0.01, "he rides: the body in the air (%.1f m), the fighter where he cast" % hero.visual.global_position.y)
	check(hero._cast_until > Time.get_ticks_msec(), "and is held")
	var hp := int(Game.profile.hp)
	hero.take_damage(1000, null)
	check(int(Game.profile.hp) < hp, "in the air he can still be hit")
	var form := _ride(ult, hero)
	check(form != null, "out of the crater comes the form")
	if form == null:
		return
	var ride: Dictionary = ult.dealt.duplicate() if is_instance_valid(ult) else {}
	check(form.planned >= 12, "his own speed plans %d strikes" % form.planned)
	check(DarkRaven.of(hero).away == DarkRaven.Away.MERGED and not DarkRaven.of(hero).visible, "the raven is in him")
	form._process(0.7)
	check(RavenForm.hover(hero) > 0.4 and hero.visual.aloft and hero._cast_until <= Time.get_ticks_msec() + 60, "he hovers and is free to move (%.2f m)" % RavenForm.hover(hero))
	_plain(hero)
	for mob in mobs:
		mob.taken = 0
	var own := [0]
	var strike := func() -> void:
		var was: int = mobs[0].taken
		RavenForm.quiet = true
		hero._deal(mobs[0], 0.5, Color.WHITE, &"slash", true)
		RavenForm.quiet = false
		own[0] += int(mobs[0].taken) - was
		RavenForm.struck(hero)
	_live(form, strike if striking else null)
	check(form.ended and String(RavenForm.last.ended) == "done", "it runs to its end (%s)" % str(RavenForm.last))
	if striking:
		check(form.strikes >= form.planned - 2 and form.strikes <= form.planned, "every strike was answered (%d of %d)" % [form.strikes, form.planned])
	else:
		check(form.strikes == 0 and absf(float(RavenForm.last.crossing) - RavenForm.SHADOWS - RavenForm.CROSSING) < EPS, "no strike: the shadows' share goes to the crossing")
	for i in mobs.size():
		var id: int = mobs[i].get_instance_id()
		var rode := float(ride.get(id, 0.0))
		var after := float(form.dealt_to.get(id, 0.0))
		check(absf(rode + after - 1.0) < EPS, "%d foes, foe %d takes the whole (%.3f + %.3f)" % [count, i, rode, after])
	check(far.taken == 0, "the foe 20 m off is left alone")
	# The +30% is on the form's blows once (a blow varies by 8%).
	var expect := float(hero.stats.atk) * HeroStats.SKILL_POWER * total * 0.45 * (1.0 + RavenForm.DEALT)
	var got := 0.0
	for mob in mobs:
		got += float(mob.taken)
	got = (got - float(own[0])) / float(mobs.size())
	print("form on %d foes, %s: %.0f a foe, %.3f of what it should be" % [count, "striking" if striking else "still", got, got / expect])
	check(absf(got / expect - 1.0) < 0.09, "its blows carry the +30%% once (%.3f)" % (got / expect))
	_back(hero, "the end")
	await _free_field(field, "a whole cast on %d" % count)


func _twenty() -> void:
	_profile()
	var built := await _field(_ring(8, 3.0) + _ring(12, 6.5))
	var hero: Hero = built[1]
	var mobs: Array = built[2]
	var ult := _cast(hero, mobs[0])
	var form := _ride(ult, hero)
	var struck := mobs.filter(func(m): return m.hits > 0).size()
	check(struck == ChaturSkillData.MAX_FOES, "of 20 foes the ride strikes %d" % struck)
	_live(form, func(): RavenForm.struck(hero))
	print("20 foes: the ride strikes %d, the form %d" % [struck, form.dealt_to.size()])
	check(form.dealt_to.size() == ChaturSkillData.MAX_FOES, "and the form %d" % form.dealt_to.size())
	await _free_field(built[0], "a crowd")


# --- breaking off -----------------------------------------------------------------------

func _foe_dies() -> void:
	_profile()
	var built := await _field([Vector3(3, 0, 0), Vector3(-3, 0, 1)])
	var hero: Hero = built[1]
	var mobs: Array = built[2]
	mobs[0].hp = 1
	var ult := _cast(hero, mobs[0])
	_step(ult, 3.0)
	check(mobs[0].is_dead(), "a foe falls to the first pass")
	mobs[0].queue_free()
	await _frames()
	var form := _ride(ult, hero)
	check(form != null, "the ride goes on without it")
	mobs[1].queue_free()
	await _frames()
	_live(form, func(): RavenForm.struck(hero))
	check(String(RavenForm.last.ended) == "done", "and the form too, with no foe left")
	_back(hero, "no foe left")
	await _free_field(built[0], "a cast that kills")


func _ride_breaks() -> void:
	for how in ["fall", "map", "freed", "cast freed"]:
		_profile()
		var built := await _field([Vector3(3, 0, 0)])
		var hero: Hero = built[1]
		var mob: Dummy = built[2][0]
		var ult := _cast(hero, mob)
		_step(ult, 2.5)
		var hits := mob.hits
		check(hero.has_meta("star_airborne") and hits == 1, "%s: he is in the air after one pass" % how)
		match how:
			"fall":
				hero._dead = true
				ult._process(STEP)
				hero._dead = false
			"map":
				Game.current_zone = &"forest"
				ult._process(STEP)
				Game.current_zone = &"meadow"
			"cast freed":
				ult.free()
			"freed":
				hero.free()
				ult._process(STEP)
				check(ult.gone, "freed: the cast is over")
		await _frames()
		check(not is_instance_valid(ult) or ult.gone, "%s: the cast is over" % how)
		check(mob.hits == hits, "%s: no further blow" % how)
		if is_instance_valid(hero):
			_back(hero, "the ride broken off by '%s'" % how)
		await _free_field(built[0], "a ride broken off (%s)" % how)


func _form_ends() -> void:
	for how in ["fall", "map", "recast", "dispelled", "relog", "fall in the crossing"]:
		_profile()
		var built := await _field([Vector3(3, 0, 0)])
		var hero: Hero = built[1]
		var mob: Dummy = built[2][0]
		var form := RavenForm.begin(hero, _skill(), 94.0)
		form.set_process(false)
		_live(form, null, 19.3 if how == "fall in the crossing" else 4.0)
		check(not form.ended and hero._buffs.any(func(b): return BuffBook.is_form(b)), "%s: the form runs" % how)
		var hits := mob.hits
		match how:
			"fall", "fall in the crossing":
				hero._dead = true
				form._process(STEP)
				hero._dead = false
			"map":
				Game.current_zone = &"forest"
				form._process(STEP)
				Game.current_zone = &"meadow"
			"dispelled":
				hero._buffs.clear()
				form._process(STEP)
			"recast":
				var ult := _cast(hero, mob)
				check(form.ended and RavenForm.of(hero) == null, "a new cast ends the old form")
				check(DarkRaven.of(hero).away == DarkRaven.Away.FLOWN, "and takes its raven")
				var next := _ride(ult, hero)
				check(next != null and next != form and hero._buffs.filter(func(b): return BuffBook.is_form(b)).size() == 1, "one new form, one buff")
				hits = mob.hits
				_live(next, null, 1.0)
				next.stop()
			"relog":
				# The whole field goes, a new hero of the same character comes.
				(built[0] as Node).queue_free()
				await _frames(3)
				check(not is_instance_valid(form), "relog: gone with its hero")
				built = await _field([Vector3(3, 0, 0)])
				hero = built[1]
				mob = built[2][0]
				hits = 0
		await _frames()
		check(not is_instance_valid(form) or form.ended, "%s: the form is over" % how)
		check(mob.hits == hits, "%s: without its crossing" % how)
		_back(hero, "the form ended by '%s'" % how)
		await _free_field(built[0], "a form ended (%s)" % how)


# --- beside the class's own buffs --------------------------------------------------------

func _active(entries: Array) -> Array:
	var now := Time.get_ticks_msec()
	return entries.filter(func(b): return int(b.until) > now).map(func(b): return String(b.get("skill_id", "")))


func _buff_skill(id: String) -> Dictionary:
	return ClassData.find_skill(DL, id)


func _four_buffs() -> void:
	_profile()
	var built := await _field([Vector3(3, 0, 0)])
	var hero: Hero = built[1]
	for id in THREE:
		var skill := _buff_skill(id)
		check(not skill.is_empty(), "%s exists" % id)
		hero._apply_self_fx(skill)
	check(BuffBook.group_count(hero._buffs, false) == BuffBook.own_limit(DL) and THREE.all(func(id): return id in _active(hero._buffs)), "his three own buffs fill the three slots (%s)" % str(_active(hero._buffs)))
	var before := {"atk": float(hero.stats.atk), "speed": float(hero.stats.speed)}
	var form := RavenForm.begin(hero, _skill(), 94.0)
	form.set_process(false)
	var all := THREE + [RavenForm.ID]
	check(all.all(func(id): return id in _active(hero._buffs)), "the form comes: all four run (%s)" % str(_active(hero._buffs)))
	check(is_equal_approx(float(hero.stats.atk), float(before.atk)), "ATK is the other buffs' alone: the +30%% is a factor of its own")
	check(is_equal_approx(ClassRoles.outgoing(hero, built[2][0]), ClassRoles._outgoing(hero, built[2][0]) * 1.3), "x1.3 on every blow, over whatever the others give")
	check(float(hero.stats.speed) > float(before.speed), "he runs faster (%.2f after %.2f)" % [float(hero.stats.speed), float(before.speed)])
	for id in THREE:
		hero._apply_self_fx(_buff_skill(id))
		check(all.all(func(want): return want in _active(hero._buffs)) and hero._buffs.size() == 4, "%s cast again: still all four (%s)" % [id, str(_active(hero._buffs))])
	# A fourth own buff takes one of the three, never the form.
	hero._buffs = BuffBook.insert(hero._buffs, {"def": 0.1, "secs": 20.0}, Color.WHITE, "QA", false, "qa_other", -1, BuffBook.own_limit(DL))
	check(RavenForm.ID in _active(hero._buffs) and BuffBook.group_count(hero._buffs, false) == 3, "another own buff evicts one of the three, not the form (%s)" % str(_active(hero._buffs)))
	hero._buffs = hero._buffs.filter(func(b): return String(b.get("skill_id", "")) != "qa_other")
	for id in THREE:
		hero._apply_self_fx(_buff_skill(id))
	# On the bars: a lane of its own, nothing on top of anything.
	var entries := hero.timer_status().filter(func(e): return String(e.kind) == "buff")
	check(entries.size() == 4 and entries.filter(func(e): return TimerBars.lane(e) == "self").size() == 3 and entries.filter(func(e): return TimerBars.lane(e) == "form").size() == 1, "the bar lists the four: three own, one form")
	var layer := CanvasLayer.new()
	add_child(layer)
	for bars: TimerBars in [TimerBars.new(), load("res://ui/hud/hud.gd").CompactTimers.new()]:
		layer.add_child(bars)
		bars.size = Vector2(420, 200)
		await _frames(2)
		bars.update_entries(entries, 0.1)
		await _frames(4)
		var rects: Array[Rect2] = []
		for id in bars._chips:
			rects.append((bars._chips[id] as Control).get_global_rect())
		check(rects.size() == 4 and rects.all(func(r): return r.size.x > 4.0), "%d chips on the bar" % rects.size())
		for i in rects.size():
			for j in i:
				check(not rects[i].grow(-0.5).intersects(rects[j].grow(-0.5)), "chips %d and %d do not overlap (%s, %s)" % [j, i, rects[j], rects[i]])
		var chip: Dictionary = entries.filter(func(e): return TimerBars.lane(e) == "form")[0]
		check(absf(float(chip.total) - 20.0) < 0.2 and float(chip.left) > 15.0 and String(chip.name) == RavenForm.TITLE, "with its time (%s)" % str(chip))
	layer.queue_free()
	# The end takes the form alone.
	form.stop()
	check(THREE.all(func(id): return id in _active(hero._buffs)) and hero._buffs.size() == 3, "its end leaves the three (%s)" % str(_active(hero._buffs)))
	# Other classes' limits are as they were.
	check(BuffBook.own_limit(&"defender") == 4 and BuffBook.own_limit(&"warrior") == 3 and BuffBook.own_limit(DL) == 3, "no class's limit changed")
	await _free_field(built[0])


## What the form is worth in 20 s of plain attacks, on one foe and on six.
func _worth() -> void:
	for count in [1, 6]:
		var got := []
		for with in [false, true]:
			_profile()
			var built := await _field(_ring(count, 2.2))
			var hero: Hero = built[1]
			var mobs: Array = built[2]
			for id in THREE:
				hero._apply_self_fx(_buff_skill(id))
			var form: RavenForm = null
			if with:
				form = RavenForm.begin(hero, _skill(), Kit.hero_total(hero, _skill()))
				form.set_process(false)
			_plain(hero)
			var attack: Dictionary = Game.class_attack()
			var every: float = float(attack.interval) * (1.0 - hero._haste()) / AscendBuffsB.attack_rate(hero._buffs)
			var t := 0.0
			var next := 0.1
			while t < 20.0:
				if t >= next:
					hero._deal(mobs[0], float(attack.get("mult", 1.0)), Color.WHITE, &"slash", false)
					next += every
				if form and not form.ended:
					form._process(STEP)
				t += STEP
			if form and not form.ended:
				_live(form, null)
			var sum := 0.0
			for mob in mobs:
				sum += float(mob.taken)
			got.append(sum / float(hero.stats.atk))
			await _free_field(built[0])
		print("20 s of plain attacks on %d: %.0f x ATK without the form, %.0f with (x%.1f)" % [count, got[0], got[1], got[1] / got[0]])
		check(got[1] > got[0] * 1.3, "the form is worth more than its +30%% (%d foes)" % count)


# --- the AIs -----------------------------------------------------------------------------

func _allies() -> void:
	_profile()
	var built := await _field([Vector3(6, 0, 0), Vector3(6, 0, 2)])
	var hero: Hero = built[1]
	var mobs: Array = built[2]
	var ally := Companion.new()
	ally.setup({"name": "QA", "class": DL, "level": 100, "stars": 500, "stance": "follow"}, 0, hero, built[0])
	built[0].add_child(ally)
	ally.set_physics_process(false)
	ally.set_process(false)
	ally.global_position = Vector3(4, 0, 0)
	ally.stats["crit"] = -10.0
	await _frames()
	check(AscendUlt.ally_cast(ally, _skill(), mobs[0].global_position, mobs[0]), "a companion casts it")
	var ult: Node = built[0].get_node_or_null("AscendUlt_" + ID)
	ult.set_process(false)
	_step(ult, 2.5)
	check(ally.has_meta("star_airborne") and DarkRaven.of(ally).away == DarkRaven.Away.FLOWN, "a companion rides its own raven")
	var form := _ride(ult, ally)
	check(form != null and ally._book.buffs.any(func(b): return BuffBook.is_form(b)), "and turns into the form, with its buff")
	if form:
		for id in THREE:
			var skill := _buff_skill(id)
			ally._book.add(skill.fx.buff, skill.color, skill.name, false, id, BuffBook.own_limit(DL))
		check((THREE + [RavenForm.ID]).all(func(id): return id in _active(ally._book.buffs)), "a companion's four run together (%s)" % str(_active(ally._book.buffs)))
		check(is_equal_approx(RavenForm.pace(ally), 1.2) and is_equal_approx(AscendBuffs.run_mult(ally), 1.2) and is_equal_approx(RavenForm.dealt(ally), 1.3), "+20% speed, +30% damage")
		var ride: Dictionary = ult.dealt.duplicate() if is_instance_valid(ult) else {}
		_live(form, func(): ally._deal(mobs[0], 0.01, Color.WHITE, &"slash", true, {}))
		check(int(RavenForm.last.strikes) > 5 and absf(float(ride.get(mobs[0].get_instance_id(), 0.55)) + float(form.dealt_to.get(mobs[0].get_instance_id(), 0.0)) - 1.0) < EPS, "its strikes are answered, the shares whole (%s)" % str(RavenForm.last))
		check(not ally._book.buffs.any(func(b): return BuffBook.is_form(b)) and DarkRaven.of(ally).visible and not ally.has_meta("star_airborne"), "and it is itself again")
	# (The three buffs' own auras are not this skill's.)
	ally._book.clear(ally)
	await _free_field(built[0], "a companion's cast")


func _info() -> Dictionary:
	var p: Dictionary = Game.profile.duplicate(true)
	return {"member": {"class": String(DL), "name": "QA", "level": 100}, "profile": p, "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}, "faithful": true}


func _rivals() -> void:
	for guild in [false, true]:
		var kind := "a guild fighter" if guild else "a rival"
		_profile()
		var info := _info()
		if guild:
			info.faithful = false
		var built := await _field([])
		var hero: Hero = built[1]
		hero.global_position = Vector3(3, 0, 0)
		var foe: Rival = GuildFighter.new() if guild else Rival.new()
		if guild:
			(foe as GuildFighter).setup_fighter(info, GuildFighter.TEAM_ENEMY, hero, Vector3.ZERO, "[QA]")
		else:
			foe.setup_rival(info, Vector3.ZERO, hero, "QA")
		built[0].add_child(foe)
		foe.global_position = Vector3.ZERO
		foe.set_physics_process(false)
		await _frames()
		foe.start_fight()
		hero.stats.dodge = 0.0
		Game.profile.hp = int(hero.stats.max_hp)
		check(AscendUlt.rival_cast(foe, _skill(), hero.global_position, hero), "%s casts it" % kind)
		var ult: Node = built[0].get_node_or_null("AscendUlt_" + ID)
		ult.set_process(false)
		_step(ult, 1.8)
		check(foe.has_meta("star_airborne") and DarkRaven.of(foe).away == DarkRaven.Away.FLOWN, "%s rides its raven" % kind)
		var hp := int(Game.profile.hp)
		var form := _ride(ult, foe)
		check(int(Game.profile.hp) < hp, "%s: it strikes the hero" % kind)
		check(form != null and foe._buff_art.buffs.any(func(b): return BuffBook.is_form(b)), "%s turns into the form" % kind)
		if form == null:
			continue
		for id in THREE:
			var skill := _buff_skill(id)
			foe._buff_art.add(skill.fx.buff, skill.color, skill.name, false, id, BuffBook.own_limit(DL))
		check((THREE + [RavenForm.ID]).all(func(id): return id in _active(foe._buff_art.buffs)), "%s: its four run together (%s)" % [kind, str(_active(foe._buff_art.buffs))])
		check(is_equal_approx(AscendBuffs.run_mult(foe), 1.2) and is_equal_approx(ClassRoles.outgoing(foe, hero), ClassRoles._outgoing(foe, hero) * 1.3), "%s: +20%% speed, +30%% damage" % kind)
		check(RavenForm.entries(foe).size() == 1 and is_equal_approx(float(RavenForm.entries(foe)[0].guard), 0.15), "%s: 15%% less taken" % kind)
		Game.profile.hp = int(hero.stats.max_hp)
		_live(form, func():
			Game.profile.hp = int(hero.stats.max_hp)
			foe._hit(hero, 0.01, Color.WHITE), 6.0)
		check(int(RavenForm.last.strikes) >= 3 and int(RavenForm.last.struck) == 1, "%s: its strikes are answered (%s)" % [kind, str(RavenForm.last)])
		# It falls in the form.
		if guild:
			foe._die()
			form._process(STEP)
		else:
			foe.duel_over = true
			form._process(STEP)
		await _frames()
		check(RavenForm.of(foe) == null and not foe.has_meta("star_airborne") and DarkRaven.of(foe).away == DarkRaven.Away.HERE, "%s: its end ends the form" % kind)
		check(foe._rv.hero_visual.position.length() < 0.05 and not foe._rv.hero_visual.aloft, "%s: its body on the ground (%s)" % [kind, foe._rv.hero_visual.position])
		foe._buff_art.clear(foe)
		await _free_field(built[0], "%s's cast" % kind)


## One whole cast against a fighter of the same gear and level, buffs and all: the ride, every
## shadow and the crossing, the +30% on; and the same from an AI on the hero.
func _players() -> void:
	_profile()
	var info := _info()
	var built := await _field([])
	var hero: Hero = built[1]
	var foe := Foe.new()
	foe.setup_rival(info, Vector3(3, 0, 0), hero, "QA")
	built[0].add_child(foe)
	foe.global_position = Vector3(3, 0, 0)
	foe.set_physics_process(false)
	await _frames()
	foe.start_fight()
	foe._dodge = 0.0
	var life := foe.max_hp
	foe.hp = 1000000000000
	hero.refresh_stats()
	var crit := clampf(float(hero.stats.crit), 0.0, 1.0)
	var crits := 1.0 + crit * (hero.crit_mult() - 1.0)
	hero.stats.crit = -10.0
	var ult := _cast(hero, foe)
	var form := _ride(ult, hero)
	hero.stats.crit = -10.0
	var ridden := foe.taken
	_live(form, func(): RavenForm.struck(hero))
	var share := float(foe.taken) / float(life)
	print("  (ATK %d, crit x%.2f; its HP %d, DEF %d; it lost %d in all)" % [hero.stats.atk, hero.crit_mult(), life, foe.stats.def, foe.taken])
	print("PvP, equal gear, no other buff: ride %.0f%% + form %.0f%% = %.0f%% of its HP (%.0f%% with average crits, %.0f%% chance x%.2f)" % [100.0 * ridden / life, 100.0 * (foe.taken - ridden) / life, 100.0 * share, 100.0 * share * crits, crit * 100.0, hero.crit_mult()])
	check(share * crits < 1.0, "one cast never fells a fighter of equal gear from full HP (%.0f%%)" % (100.0 * share * crits))
	await _free_field(built[0], "a duel")
