extends Node
## สายพิณตัดฟ้า, the Bard's จตุรเทพ skill (combat/chatur_ult/chatur_gandharva.gd, its art
## _sky_harp.gd): two swan harps, nine strings across the field, five plucks and a last chord.
##   * its blows: at most six, the shares add up to 1, the last chord the biggest; its Thai
##     text says the same numbers, reach, number of foes and effects, and that it is no song;
##   * the melody and the blows agree: a string that strikes is heard and flies on its blow;
##   * one foe and a pack each take the whole; of 20 foes 12 are struck, none beyond 12 m;
##   * the strings lie through the foes, and are pulled through one that moved;
##   * a real cast: the harps rise in the wind-up, the release takes the same ones over; a cast
##     broken off lets them go; the song that plays goes on;
##   * a foe dead, the caster fallen, freed or gone to another map: it stops, nothing stays;
##   * a companion and an AI player play it; of many AI harps two are drawn, lean.
##   godot --headless --path . res://tests/integration/chatur_harp_test.tscn

const CLS := &"bard"
const ID := "chatur_gandharva"
const NAME := "สายพิณตัดฟ้า"
const OLD_NAME := "คีตาคนธรรพ์"
const Ult := preload("res://combat/chatur_ult/chatur_gandharva.gd")
const SkyHarp := preload("res://combat/chatur_ult/_sky_harp.gd")
const STEP := 0.05

var checks := 0
var failures := 0


## A monster that keeps count of what struck it.
class Dummy:
	extends Mob
	var hits := 0
	var taken := 0
	func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
		var before := hp
		var killed := super.take_hit(amount, crit, color, attacker)
		hits += 1
		taken += before - hp
		return killed


class RecRival:
	extends Rival
	var log := {}
	func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
		(log.get_or_add(victim.get_instance_id(), []) as Array).append(mult)
		super._hit(victim, mult, color, fx)


func check(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("  FAIL: ", note)


func _ready() -> void:
	Game.set_process(false)
	InputSetup.ensure_defaults()
	WorldEvents.festival_enabled = false
	GameSettings.load_settings()
	GameSettings.quality = 2
	GameSettings.ult_cutin = false
	GameSettings.combat_hitstop = false
	Game.new_profile(CLS, "Harp QA", FaceKit.default_look())
	Game.profile.level = 100
	Game.profile.adv = JobData.ASCEND_ADV
	Game.profile["paragon"] = {"level": 500, "exp": 0, "points": 0, "spent": 0, "tree": StarTree.auto(300, "บุก")}
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet", "wings"]:
		Game.profile.equip[slot] = ChaturGear.item(String(CLS), slot)
	Game.profile.mp = 1000000
	Game.current_zone = &"meadow"
	_data()
	_melody()
	await _one_and_pack()
	await _twelve_of_twenty()
	await _strings()
	await _real_cast()
	await _stops()
	await _ai()
	await _lean()
	Game.has_profile = false
	print("chatur_harp_test: %d checks, %d failures" % [checks, failures])
	get_tree().quit(1 if failures > 0 else 0)


func _skill() -> Dictionary:
	return ClassData.find_skill(CLS, ID)


func _frames(n := 2) -> void:
	for i in n:
		await get_tree().process_frame


func _near(a: float, b: float) -> bool:
	return absf(a - b) < 0.002


func _field(spots: Array) -> Array:
	var field := Node3D.new()
	add_child(field)
	var hero := Hero.new()
	hero.field = field
	field.add_child(hero)
	hero.set_physics_process(false)
	hero.global_position = Vector3.ZERO
	hero.refresh_stats()
	hero.stats.crit = -10.0
	Game.profile.hp = int(hero.stats.max_hp)
	var mobs: Array = []
	for spot: Vector3 in spots:
		var mob := Dummy.new()
		mob.setup(&"dawn_stag", 100, spot, hero)
		mob.position = spot
		field.add_child(mob)
		mob.set_physics_process(false)
		mob.hp = 1000000000
		mob.max_hp = mob.hp
		mobs.append(mob)
	await _frames()
	for mob in mobs:
		mob.stats.def = 0.0
	return [field, hero, mobs]


func _open(field: Node3D, hero: Hero, target: Mob) -> Ult:
	var ult := AscendUlt.hero_cast(hero, _skill(), target.global_position if target else Vector3.ZERO, target) as Ult
	if ult:
		ult.set_process(false)
	return ult


func _run(ult: Node, until: float) -> void:
	while is_instance_valid(ult) and not bool(ult.gone) and float(ult.clock) < until - 0.0001:
		ult._process(STEP)


func _share(ult: Ult, mob: Node) -> float:
	return float(ult.dealt.get(mob.get_instance_id(), 0.0))


func _harps(root: Node) -> Array:
	return get_tree().get_nodes_in_group(SkyHarp.GROUP).filter(func(h): return root.is_ancestor_of(h) and not h.is_queued_for_deletion())


## Nothing of the skill is left on the field: it holds what it held before.
func _leftovers(field: Node3D, note: String) -> void:
	var left: Array = []
	for i in 120:
		await _frames(1)
		left = _own(field)
		if left.is_empty():
			break
	check(left.is_empty(), "%s: nothing of it stays on the field (%s)" % [note, str(left.map(func(n): return n.name))])


func _own(field: Node3D) -> Array:
	return field.get_children().filter(func(n): return n is Ult or n.get_script() == SkyHarp or n is StarSkillArt or n is GodRangedKit)


func _free(field: Node) -> void:
	field.queue_free()
	await field.tree_exited
	await _frames()


# --- The numbers and the words ---------------------------------------------------------------

func _data() -> void:
	var skill := _skill()
	check(String(skill.get("name", "")) == NAME, "its name is %s (%s)" % [NAME, skill.get("name", "")])
	check(AscendUlt.script_for(skill) == Ult, "it plays its own script")
	var beats := ChaturSkillData.beats(CLS)
	var sum := 0.0
	for b in beats:
		sum += float(b[1])
	check(beats.size() == 6 and _near(sum, 1.0), "six blows whose shares add up to 1 (%d, %.3f)" % [beats.size(), sum])
	var last: float = beats.back()[1]
	check(beats.slice(0, -1).all(func(b): return float(b[1]) < last) and int(beats.back()[2]) == 1, "the last chord is the biggest and carries the finale's effects")
	check(_near(float(skill.mult), SkillLadder.great(CLS, SkillLadder.CHATUR)), "the whole multiplier is the ladder's")
	var desc := String(skill.desc)
	var each := float(beats[0][1])
	var fx: Array = ChaturSkillData.FX[CLS]
	check(beats.slice(0, -1).all(func(b): return _near(float(b[1]), each) and int(b[2]) == 0), "five equal plucks")
	check(desc.contains("%d ครั้ง ครั้งละ %d%%" % [beats.size() - 1, roundi(each * 100.0)]), "its text tells the plucks and their share")
	check(desc.contains("%d%% (" % roundi(last * 100.0)), "and the last chord's")
	check(desc.contains("(%s)" % ChaturSkillData.fx_text(fx[0])) and desc.contains("(%s)" % ChaturSkillData.fx_text(fx[1])), "and what each carries: %s / %s" % [ChaturSkillData.fx_text(fx[0]), ChaturSkillData.fx_text(fx[1])])
	check(desc.contains("รัศมี %d เมตร" % int(ChaturSkillData.REACH)) and desc.contains("สูงสุด %d ตัว" % ChaturSkillData.MAX_FOES), "its reach and how many foes")
	check(desc.contains("เก้าสาย") and SkyHarp.COUNT == 9, "nine strings")
	check(desc.contains("ไม่ใช่เพลง") and not BuffBook.is_song_skill(skill) and not (skill.fx as Dictionary).has("buff"), "it is not a song and takes no song's slot")
	check(not desc.contains(OLD_NAME) and not desc.contains("ระลอก") and not desc.contains("เสาเทพ"), "nothing of the old skill in it")
	for path in ["frame", "strings", "blades"]:
		check(ShaderWarm.MESH_SHADERS.has("res://shaders/chatur_harp_%s.gdshader" % path), "the %s shader is warmed" % path)
	check(ShaderWarm.INSTANCED_SHADERS.has("res://shaders/chatur_harp_bits.gdshader"), "and the bits'")


## What is heard and seen is what strikes.
func _melody() -> void:
	var beats := ChaturSkillData.beats(CLS)
	var notes := {}
	var before := 0.0
	var gaps: Array = []
	for note: Array in SkyHarp.MELODY:
		notes[int(note[0])] = float(note[1])
		if before > 0.0:
			gaps.append(float(note[1]) - before)
		check(float(note[1]) > before, "the melody runs on (%.2f)" % float(note[1]))
		before = float(note[1])
	check(notes.size() == SkyHarp.COUNT, "each of the nine strings is plucked once")
	check(gaps.back() < gaps.front() * 0.5, "faster and faster (%.2f s, then %.2f s apart)" % [gaps.front(), gaps.back()])
	for i in beats.size() - 1:
		check(_near(float(notes[SkyHarp.LOW[i]]), float(beats[i][0])), "blow %d falls on its string's note" % (i + 1))
	var out: float = float(beats.back()[0]) - SkyHarp.LOOSE_AT
	check(out > 0.05 and out < 0.25, "the last chord strikes as its wall passes the foes (%.2f s after it is let go)" % out)
	check(SkyHarp.LOOSE_AT - before > 0.5, "after a breath of silence")
	check(Ult.TUNING.size() == SkyHarp.COUNT, "a pitch for each string")
	for i in Ult.TUNING.size() - 1:
		check(Ult.TUNING[i] < Ult.TUNING[i + 1], "higher and higher")
	for id in [Ult.STRING_SOUND, Ult.CHORD_SOUND]:
		check(AudioManager.has_sound(id), "the sound %s is there" % id)


# --- Who is struck ---------------------------------------------------------------------------

func _one_and_pack() -> void:
	var built: Array = await _field([Vector3(0, 0, -3)])
	var field: Node3D = built[0]
	var ult := _open(field, built[1], built[2][0])
	check(ult != null and ult.shaped(), "it has a shape of its own")
	if ult == null:
		await _free(field)
		return
	_run(ult, 0.75)
	check(ult.dealt.is_empty(), "nothing strikes while the strings are strung")
	_run(ult, 2.9)
	check(_near(_share(ult, built[2][0]), 0.55), "five plucks: 55%% (%.3f)" % _share(ult, built[2][0]))
	_run(ult, 3.2)
	var one: Dummy = built[2][0]
	check(_near(_share(ult, one), 1.0) and one.hits == 6, "one foe takes the whole in six blows (%.3f, %d)" % [_share(ult, one), one.hits])
	check(one._stun > 2.0, "the last chord stuns it (%.2f)" % one._stun)
	var whole := one.taken
	_run(ult, 99.0)
	await _leftovers(field, "played out")
	await _free(field)
	built = await _field([Vector3(0, 0, -3), Vector3(4, 0, 1), Vector3(-5, 0, 3), Vector3(7, 0, -6), Vector3(-9, 0, -2), Vector3(0, 0, 13.6), Vector3(15, 0, 0)])
	field = built[0]
	var mobs: Array = built[2]
	ult = _open(field, built[1], mobs[0])
	_run(ult, 3.2)
	var got: Array = mobs.map(func(m): return snappedf(_share(ult, m), 0.001))
	check(got.slice(0, 5).all(func(s): return _near(s, 1.0)), "each of a pack takes the whole (%s)" % str(got))
	check(mobs[5].hits == 0 and mobs[6].hits == 0, "a foe beyond %d m is left alone" % int(ChaturSkillData.REACH))
	check(absf(float(mobs[0].taken) / maxf(float(whole), 1.0) - 1.0) < 0.12, "as much as one alone would (%d, %d)" % [mobs[0].taken, whole])
	_run(ult, 99.0)
	await _leftovers(field, "a pack")
	await _free(field)


func _twelve_of_twenty() -> void:
	var spots: Array = []
	for i in 20:
		var a := TAU * float(i) / 20.0
		spots.append(Vector3(cos(a), 0, sin(a)) * (3.0 + 0.4 * float(i)))
	var built: Array = await _field(spots)
	var mobs: Array = built[2]
	# The aimed one is far: it is struck whatever stands nearer.
	var ult := _open(built[0], built[1], mobs[19])
	_run(ult, 3.2)
	var struck: Array = mobs.filter(func(m): return m.hits > 0)
	check(struck.size() == ChaturSkillData.MAX_FOES and struck.all(func(m): return _near(_share(ult, m), 1.0)), "of 20 foes 12 are struck, each by the whole (%d)" % struck.size())
	check(mobs[19].hits == 6, "the aimed one is among them")
	_run(ult, 99.0)
	await _leftovers(built[0], "a crowd")
	await _free(built[0])


# --- The strings -----------------------------------------------------------------------------

func _strings() -> void:
	var built: Array = await _field([Vector3(0, 0, -3), Vector3(3, 0, 1), Vector3(-4, 0, 3), Vector3(2, 0, -5), Vector3(-5, 0, -4)])
	var field: Node3D = built[0]
	var mobs: Array = built[2]
	var ult := _open(field, built[1], mobs[0])
	var harp: Node3D = ult.harp
	check(is_instance_valid(harp) and harp.get_parent() == field and harp.rich, "the hero's harp stands on the field")
	if not is_instance_valid(harp):
		await _free(field)
		return
	var drawn := harp.get_children().filter(func(n): return n is GeometryInstance3D)
	check(drawn.size() <= 5, "the whole instrument is five draws at most (%d)" % drawn.size())
	check(SkyHarp.frame_mesh() == SkyHarp.frame_mesh() and SkyHarp.frame_mesh().get_surface_count() == 1, "its frames are one mesh, built once")
	check(drawn.all(func(n): return n.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF), "without shadows")
	for i in SkyHarp.COUNT:
		var a: Vector3 = harp._a[i]
		var b: Vector3 = harp._b[i]
		check(a.x < -6.0 and b.x > 6.0, "string %d spans the field (%.1f to %.1f)" % [i, a.x, b.x])
	# The foe of the third pluck walks off before it.
	var walker := ult._laid[int(harp.aims[SkyHarp.LOW[2]])] as Mob
	walker.global_position += Vector3(1.2, 0, 1.6)
	var used := {}
	for blow in SkyHarp.LOW.size():
		var i: int = SkyHarp.LOW[blow]
		var mob := ult._laid[int(harp.aims[i])] as Mob
		used[mob] = true
		_run(ult, float(ChaturSkillData.beats(CLS)[blow][0]) - 0.05)
		var bent := Vector3(harp._pulls[i].x, harp._pulls[i].y, harp._pulls[i].z)
		var at: Vector3 = harp._a[i].lerp(harp._b[i], harp._beats[i].z) + bent
		var off := at.distance_to(harp.to_local(mob.hit_point()))
		check(off < 1.2 and bent.length() > 0.5, "string %d is drawn through its foe at %s before its blow (%.2f m off)" % [i, mob.global_position, off])
	check(used.size() == 5, "each through another of five foes")
	_run(ult, 99.0)
	await _leftovers(field, "the strings")
	await _free(field)


# --- A real cast -----------------------------------------------------------------------------

func _real_cast() -> void:
	var built: Array = await _field([Vector3(0, 0, -4), Vector3(3, 0, -2)])
	var field: Node3D = built[0]
	var hero: Hero = built[1]
	var mobs: Array = built[2]
	hero.target = mobs[0]
	var song: Dictionary = ClassData.find_skill(CLS, "valor_march").fx.buff
	hero._buffs = BuffBook.insert(hero._buffs, song, Color.WHITE, "valor_march", false, "valor_march", Time.get_ticks_msec())
	var skill := _skill()
	# Broken off in the wind-up: the harps go, nothing strikes.
	hero._cast(skill)
	var seq := hero.get_node_or_null("StarCast_" + ID)
	check(seq != null, "a real cast starts the star sequence")
	await _frames(12)
	check(_harps(field).size() == 1, "its wind-up raises the harps (%d)" % _harps(field).size())
	var first: Node3D = _harps(field)[0] if not _harps(field).is_empty() else null
	check(first != null and first.clock < 0.0 and not first.strung, "they wait for the release")
	if seq:
		seq.free()
	for i in 90:
		await _frames(1)
		if _harps(field).is_empty():
			break
	check(_harps(field).is_empty(), "a cast broken off lets them go")
	check(mobs.all(func(m): return m.hits == 0), "and strikes nobody")
	await _leftovers(field, "broken off")
	# Played whole.
	hero._cast_until = 0
	hero.cooldowns.clear()
	hero._cast(skill)
	await _frames(12)
	var raised: Node3D = _harps(field)[0] if not _harps(field).is_empty() else null
	var ult: Ult = null
	for i in 600:
		await _frames(1)
		ult = field.get_node_or_null("AscendUlt_" + ID) as Ult
		if ult:
			break
	check(ult != null, "the release hands the cast to its script")
	if ult == null:
		await _free(field)
		return
	check(raised != null and ult.harp == raised and _harps(field).size() == 1, "which plays the very harps that rose")
	for i in 900:
		await _frames(1)
		if not is_instance_valid(ult):
			break
	check(mobs.all(func(m): return m.hits == 6), "every foe takes its six blows (%s)" % str(mobs.map(func(m): return m.hits)))
	check(BuffBook.songs_of(hero._buffs).size() == 1 and BuffBook.contains(hero._buffs, "valor_march", false), "the song that plays goes on")
	check(int(Game.profile.mp) < 1000000, "it costs its MP")
	await _leftovers(field, "a real cast")
	await _free(field)


# --- Cut short -------------------------------------------------------------------------------

func _stops() -> void:
	# A foe that dies takes no more; the others take the whole.
	var built: Array = await _field([Vector3(0, 0, -3), Vector3(3, 0, 2), Vector3(-4, 0, 1)])
	var field: Node3D = built[0]
	var mobs: Array = built[2]
	var ult := _open(field, built[1], mobs[0])
	mobs[0].hp = 1
	_run(ult, 0.9)
	check(mobs[0].is_dead(), "the first pluck kills a dying foe")
	_run(ult, 1.2)
	mobs[1].free()
	_run(ult, 3.2)
	check(mobs[0].hits == 1 and mobs[2].hits == 6 and _near(_share(ult, mobs[2]), 1.0), "a foe dead or gone is passed by, the last one takes the whole")
	_run(ult, 99.0)
	await _leftovers(field, "a foe died")
	await _free(field)
	for how in ["falls", "is freed", "goes to another map"]:
		built = await _field([Vector3(0, 0, -3), Vector3(3, 0, 2)])
		field = built[0]
		mobs = built[2]
		var hero: Hero = built[1]
		ult = _open(field, hero, mobs[0])
		_run(ult, 1.2)
		check(mobs.all(func(m): return m.hits == 2), "two plucks before the caster %s" % how)
		match how:
			"falls":
				hero._dead = true
			"is freed":
				hero.free()
			"goes to another map":
				Game.current_zone = &"town"
		ult._process(STEP)
		check(ult.gone, "the caster %s: the cast ends" % how)
		await _leftovers(field, "the caster " + how)
		check(mobs.all(func(m): return m.hits == 2), "and strikes no more (%s)" % str(mobs.map(func(m): return m.hits)))
		Game.current_zone = &"meadow"
		await _free(field)
	# The field itself goes.
	built = await _field([Vector3(0, 0, -3)])
	ult = _open(built[0], built[1], built[2][0])
	_run(ult, 1.0)
	await _free(built[0])
	check(not is_instance_valid(ult), "it goes with its field")


# --- Companions and AI players ---------------------------------------------------------------

func _rival(field: Node3D, hero: Hero, at: Vector3) -> RecRival:
	var rival := RecRival.new()
	rival.setup_rival({"member": {"class": String(CLS), "name": "AI QA", "level": 100}, "profile": Game.profile.duplicate(true), "look": {"gender": 0},
		"difficulty": 1.0, "mults": {"hp": 1.0, "atk": 1.0, "def": 1.0}}, at, hero, "QA")
	field.add_child(rival)
	rival.set_physics_process(false)
	rival.global_position = at
	return rival


func _ai() -> void:
	var built: Array = await _field([Vector3(0, 0, 3)])
	var field: Node3D = built[0]
	var hero: Hero = built[1]
	var mob: Dummy = built[2][0]
	var skill := _skill()
	var ally := Companion.new()
	ally.setup({"name": "Aria", "class": CLS, "level": 100, "stars": 500, "stance": "follow"}, 0, hero, field)
	field.add_child(ally)
	ally.set_physics_process(false)
	ally.global_position = Vector3.ZERO
	await _frames()
	check(AscendUlt.ally_cast(ally, skill, mob.global_position, mob), "a companion's cast plays it")
	var ult := field.get_node_or_null("AscendUlt_" + ID) as Ult
	check(ult != null and is_instance_valid(ult.harp) and not ult.harp.rich, "with a lean harp of its own")
	if ult:
		ult.set_process(false)
		_run(ult, 3.2)
		check(_near(_share(ult, mob), 1.0) and mob.hits == 6, "and cuts the whole of it")
		_run(ult, 99.0)
	await _leftovers(field, "a companion's")
	mob.free()
	var rival := _rival(field, hero, Vector3(4, 0, 0))
	await _frames()
	rival.start_fight()
	rival.mp = 99999.0
	hero.stats["dodge"] = 0.0
	Game.profile.hp = 1000000000
	var ranked := rival._ranked(skill)
	check(AscendUlt.rival_cast(rival, ranked, hero.global_position, hero), "an AI player's cast plays it")
	ult = null
	for node in field.get_children():
		if node is Ult and not node.by_hero:
			ult = node
	check(ult != null, "on the field")
	if ult:
		ult.set_process(false)
		_run(ult, 3.2)
		var sum := 0.0
		for m in rival.log.get(hero.get_instance_id(), []):
			sum += float(m)
		check(_near(sum / ult.total_mult, 1.0), "the hero in reach takes the whole of it (%.3f)" % (sum / ult.total_mult))
		_run(ult, 99.0)
	await _leftovers(field, "an AI player's")
	# Its real cast, wind-up and all.
	rival.log.clear()
	rival._cast(ranked, hero)
	await get_tree().create_timer(0.4).timeout
	check(_harps(field).size() == 1, "its wind-up raises the harps")
	await get_tree().create_timer(float(ranked.hit_delay) + 1.2).timeout
	check(rival.log.has(hero.get_instance_id()), "its real cast cuts the hero")
	check(_harps(field).size() == 1, "with the harps that rose (%d)" % _harps(field).size())
	rival.free()
	await _leftovers(field, "an AI player gone")
	await _free(field)


## Many at once in a war, and the lowest quality.
func _lean() -> void:
	var built: Array = await _field([])
	var field: Node3D = built[0]
	var hero: Hero = built[1]
	Game.profile.hp = 1000000000
	var rivals: Array = []
	for i in 5:
		rivals.append(_rival(field, hero, Vector3(4.0 * i - 8.0, 0, 6)))
	await _frames()
	for rival in rivals:
		rival.start_fight()
		AscendUlt.rival_cast(rival, rival._ranked(_skill()), hero.global_position, hero)
	await _frames()
	check(_harps(field).size() == 2, "of five AI harps at once two are drawn (%d)" % _harps(field).size())
	check(_harps(field).all(func(h): return not h.rich), "in the lean version")
	for rival in rivals:
		rival.free()
	await _leftovers(field, "five AI players gone")
	await _free(field)
	GameSettings.quality = 0
	built = await _field([Vector3(0, 0, -3)])
	var ult := _open(built[0], built[1], built[2][0])
	check(is_instance_valid(ult.harp) and not ult.harp.rich, "at the lowest quality the hero's harp is the lean one")
	_run(ult, 3.2)
	check(_near(_share(ult, built[2][0]), 1.0), "and strikes the same")
	_run(ult, 99.0)
	await _leftovers(built[0], "lowest quality")
	GameSettings.quality = 2
	await _free(built[0])
