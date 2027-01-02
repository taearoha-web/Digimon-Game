class_name Rival
extends Mob
## An AI "player" for the ranked duel arena. It is a [Mob] (so the hero's
## targeting, skills, summons and the boss bar all work on it) with a hero
## model, a class, gear and real class skills. How sharp it is depends on the
## rank: higher ranks react quicker, cast more, telegraph less, kite, drink
## potions and dodge.

const WarGod := preload("res://combat/chatur_ult/_war_god.gd")

var member: Dictionary = {}


## Rivals and guild fighters pick their own targets, not by threat (Mob._pick_victim).
func _pick_victim() -> Node3D:
	return _nearest_victim()
var difficulty := 0.0
var class_data: Dictionary = {}
var rstats: Dictionary = {}
var mp := 0.0
var cooldowns: Dictionary = {}
var rival_name := ""
var duel_over := false

var _profile: Dictionary = {}
## The three buff skills this player brings (ClassData.ai_buff_kit).
var _buff_kit: Array = []
var _equip: Dictionary = {}
var _look: Dictionary = {}
var _frozen := true
var _cast_until := 0
## Until then (GameClock ms) no attack hurts it: it is petals (combat/chatur_ult/
## chatur_shadow_reaper.gd).
var untouchable_until := 0
var _combo := 0
var _think := 0.2
var _atk_boost := 1.0
var _def_boost := 1.0
var _buff_until := 0.0
## HP a running max-HP buff (เบ่งเลือด) adds on top of the normal max_hp.
var _hp_bonus := 0
var _buff_art := BuffBook.new()
var _base_def := 1.0
var _dodge := 0.0
var _potions := 0
var _potion_cd := 0.0
var _strafe := 1.0
var _strafe_timer := 0.0
var _rv: RivalVisual
## Everything this fighter deals and takes is multiplied (see GuildWarData.damage_scale): set
## by the guild war and by ranked duels, where 200-star defence would otherwise make a fall take minutes.
var war_scale := 1.0
## Floating skill names over a cast (off in the guild war: ten fighters would bury the screen).
var announce_skills := true
## Creatures this fighter has called (SummonMob on the enemy side, Summon beside the hero).
var _summons: Array = []
## At most this many summons alive per AI fighter.
const SUMMON_LIMIT := 3
## The skills this fighter may use at all (its AI kit, level, tier and stars: none of it
## changes in a fight), worked out on its first think and again if one of those changes.
var _usable: Array = []
var _usable_built := false
var _usable_key: Array = []
## The aura's height for the buff art (one Callable, not a new one every frame).
var _top_fn: Callable
## The party roles' regen and cooldown speed (ClassRoles), looked up every ROLE_STEP s.
const ROLE_STEP := 0.2
var _role_wait := 0.0
var _role_time := 0.0
var _cd_rate := 1.0
## Cooldown time not yet taken off (the skills' cooldowns run down every CD_STEP s, and
## always before they are read for a cast: _flush_cooldowns).
const CD_STEP := 0.1
var _cd_owed := 0.0
## Marks on this fighter (a player: half strength, 40% of the time; Mob.PLAYER_MARK).
## Kept apart from Mob's monster marks so the buff and respawn code that rebuilds
## stats.def never loses or keeps one by mistake: [fraction, until (s)].
var _rshred := 0.0
var _rshred_until := 0.0
var _rweaken := 0.0
var _rweaken_until := 0.0
## Played as its save really plays (the player's own other character in a guild war,
## Game.alt_war_fighter "faithful"): its skills at their star ranks (SkillRank: damage,
## area, cooldown, MP, buff strength), DEX haste on its swings, cooldowns and wind-ups,
## its crit damage, lifesteal and cooldown cut (sets, ★ pool), every buff skill it knows (star buffs too) at
## full length, its buffs stacking and its crit and guard buffs counting like the hero's
## (Hero.refresh_stats / BuffBook.stack, BuffBook.absorb). Off for every other AI (their
## sheets and the war's balance stay as they were).
var faithful := false
## Off: every fighter plays as an ordinary AI (the measurement's baseline).
static var faithful_on := true
## Faithful: crit chance its running buffs add (BuffBook.stack of their "crit").
var _buff_crit := 0.0
## Faithful: dodge its running buffs add (BuffBook.stack of their "dodge"), on top of its
## sheet's dodge and under the hero's cap (HeroStats.MAX_DODGE).
var _buff_dodge := 0.0
## Faithful: the classes whose full ★ armour set it wears (StarProgression.has_full_set),
## so its set bonuses work as the hero's do (Hero._deal / _heal / take_damage / mp_cost).
var _star_sets := {}
## Faithful: seconds since it was last hurt (an attack or cast keeps it at most 1 s, as
## the hero's _since_hurt): its regen reads it.
var _since_hurt := 0.0
var _regen_hp := 0.0
## Faithful archer's full set: every sixth blow on the same target hits harder (Hero._deal).
var _combo_target := 0
var _combo_count := 0
## What this fighter has dealt to players (HP taken off fighters and the hero) and cast, by skill id: the
## results and the measurements (tests/tools/alt_war_probe.gd).
var dealt := 0
var casts := {}


func setup_rival(info: Dictionary, p_home: Vector3, p_hero: Node3D, title: String) -> void:
	member = info.member
	_profile = info.profile
	_equip = _profile.equip
	_look = info.look
	difficulty = float(info.difficulty)
	faithful = faithful_on and bool(info.get("faithful", false))
	if faithful:
		# The player's own character: none of the AI's slips (missed casts, slack swings).
		difficulty = 1.0
	class_data = JobData.resolve(StringName(member["class"]), int(_profile.adv))
	var base := HeroStats.compute(_profile)
	_buff_kit = ClassData.ai_buff_kit(StringName(member["class"]), int(_profile.get("level", member.get("level", 1))), String(member.get("name", "")))
	if not _own_bar().is_empty():
		_buff_kit = _own_buff_kit()
	var mults: Dictionary = info.mults
	rstats = base
	rstats["max_hp"] = int(float(base.max_hp) * float(mults.hp))
	rstats["atk"] = float(base.atk) * float(mults.atk)
	rstats["def"] = float(base.def) * float(mults.def)
	rival_name = "%s %s" % [title, member.name]
	monster_id = &"rival"
	level = int(member.level)
	home = p_home
	hero = p_hero
	hp = int(rstats.max_hp)
	max_hp = hp
	_base_def = float(rstats.def)
	stats = {"hp": hp, "atk": float(rstats.atk), "def": _base_def, "exp": 0, "gold": 0}
	var attack: Dictionary = class_data.attack
	template = {
		"name": rival_name, "model": "", "height": 1.9, "speed": float(rstats.speed), "aggro": true,
		"attack": "ranged" if float(attack.range) > 5.0 else "melee", "boss": false,
		"color": class_data.get("color", Color.WHITE),
	}
	is_boss = true
	hostile = true
	_speed = float(rstats.speed) * 0.6
	_base_speed = _speed
	mp = float(rstats.max_mp)
	# A faithful fighter dodges by its own sheet (DEX, passives), under the hero's cap, as
	# the player does (Hero.take_damage reads stats.dodge). An ordinary duel rival's dodge
	# is its rank's difficulty knob (none at the bottom ranks, 18% at the top), not a sheet:
	# its generated profile was never balanced around DEX dodge.
	if faithful:
		_dodge = clampf(float(rstats.get("dodge", 0.0)), 0.0, HeroStats.MAX_DODGE)
		_star_sets = {}
		for cls in ["warrior", "archer", "assassin", "mage", "priest", "bard", "gunslinger", "lunar", "mechanic", "parasol"]:
			if StarProgression.has_full_set(_profile, cls):
				_star_sets[cls] = true
	else:
		_dodge = lerpf(0.0, 0.18, difficulty)
	_potions = int(round(lerpf(0.0, 3.0, difficulty)))
	_strafe = 1.0 if randf() < 0.5 else -1.0
	_usable_built = false


func _make_visual() -> MonsterVisual:
	_rv = RivalVisual.new()
	add_child(_rv)
	_rv.setup_rival(StringName(member["class"]), _equip, _look)
	if _rv.hero_visual:
		_rv.hero_visual.set_mantra_level(level)
	return _rv


func _ready() -> void:
	super._ready()
	# An AI Dark Lord keeps its raven on the arm (dressed for its scepter, DarkRaven);
	# in a duel or a guild war it does not fly at anyone.
	if StringName(member.get("class", "")) == &"darklord":
		DarkRaven.ensure(self)


## The countdown is over: the rival starts fighting.
func start_fight() -> void:
	_frozen = false
	_attack_timer = 0.6


func stop_fight() -> void:
	_buff_art.clear(self)
	_clear_marks()
	duel_over = true
	_frozen = true
	hostile = false
	_dismiss_summons()


func _dismiss_summons() -> void:
	for s in _summons:
		if is_instance_valid(s):
			s.queue_free()
	_summons.clear()


## Stars of this fighter (star skills need them, like for the hero).
func _stars() -> int:
	return int(_profile.get("paragon", {}).get("level", 0))


## Faithful: the buff skills on its own bar (its save's loadout, star buffs too), as the
## player brings them; an ordinary AI brings ClassData.ai_buff_kit's three.
func _own_buff_kit() -> Array:
	var out: Array = []
	var bar := _own_bar()
	for skill in class_data.get("skills", []):
		if (ClassData.is_buff_skill(skill) or ClassData.in_buff_slot(skill)) and bar.has(ClassData.rank_id(skill)) and ClassData.knows(skill, int(member.get("level", 1)), 1 + int(_profile.get("adv", 0)), _stars()):
			out.append(ClassData.rank_id(skill))
	return out


## A faithful fighter's own bar: the ids its save holds (Game.loadout), [] when it has none
## (it then brings an ordinary AI's).
func _own_bar() -> Array:
	var bar: Variant = _profile.get("loadout") if faithful else null
	return bar if bar is Array else []


## The star rank of `skill` in its save (1 for an ordinary AI: its skills as authored).
func skill_rank(skill: Dictionary) -> int:
	if not faithful:
		return 1
	return clampi(int((_profile.get("skills", {}) as Dictionary).get(ClassData.rank_id(skill), 1)), 1, SkillRank.MAX)


## Share of time DEX (and its haste stars) cut from swings, cooldowns and wind-ups
## (Hero._haste); 0 for an ordinary AI.
func haste() -> float:
	return float(rstats.get("haste", 0.0)) if faithful else 0.0


## The skill as it casts: grown by its star rank (area, targets, buffs, control).
func _ranked(skill: Dictionary) -> Dictionary:
	return SkillRank.scaled(skill, skill_rank(skill)) if faithful else skill


## A skill's MP cost and cooldown: by its star rank, haste and cooldown cut for a
## faithful fighter (Hero.mp_cost / cooldown_of), else as authored with the AI's slack.
func skill_mp(skill: Dictionary) -> float:
	if not faithful:
		return float(skill.mp)
	if _full_set("mage"):
		# The Mage's full star set: 12% off every cost (Hero.mp_cost).
		return ceilf(float(skill.get("mp", 0)) * SkillRank.mp_scale(skill_rank(skill)) * 0.88)
	return float(SkillRank.mp(skill, skill_rank(skill)))


## Faithful: whether it wears the full ★ armour set of `cls` (its bonus works as the hero's).
func _full_set(cls: String) -> bool:
	return faithful and _star_sets.has(cls)


## The dodge chance now: a faithful fighter's sheet plus its dodge buffs (hero's cap);
## an ordinary AI's fixed value.
func dodge_now() -> float:
	var shade := ClassRoles.dodge_bonus(self)
	return minf(_dodge + _buff_dodge + shade, HeroStats.MAX_DODGE) if faithful else _dodge + shade


## A heal skill's strength: a faithful fighter heals in full, as the player's heals do;
## an ordinary AI Priest at ClassData.ai_heal_mult (half, so a guild with healers stays beatable).
func _heal_power() -> float:
	return 1.0 if faithful else ClassData.ai_heal_mult(StringName(member["class"]))


## The wind-up of an area skill (burst, blast): a faithful fighter's is its own (hit
## delay less haste, as the hero's); an ordinary AI warns for longer the lower its rank.
func area_wait(skill: Dictionary) -> float:
	var delay := float(skill.hit_delay) * (1.0 - haste())
	return delay if faithful else maxf(delay, lerpf(1.25, 0.65, difficulty))


func skill_cd(skill: Dictionary) -> float:
	if SkillRank.cd_fixed(skill):
		return float(skill.cd)
	if faithful:
		return SkillRank.cooldown(skill, skill_rank(skill)) * (1.0 - haste()) * (1.0 - float(rstats.get("cdr", 0.0))) * SkillPath.cd(_profile, skill)
	return float(skill.cd) * lerpf(1.7, 1.05, difficulty)


## Wings or a cape on (a skill marked requires_wings needs them, as for the hero).
func has_wings() -> bool:
	return _equip.get("wings") is Dictionary and not (_equip.wings as Dictionary).is_empty()


## Faithful: its running buffs counted like the hero's (BuffBook.stack per stat: the
## strongest whole and a quarter of the rest), not only the strongest one.
func _restack_buffs() -> void:
	var now := Time.get_ticks_msec()
	var vals := {"atk": [], "def": [], "crit": [], "dodge": []}
	for entry in _buff_art.buffs:
		if int(entry.get("until", 0)) > now:
			for key in vals:
				(vals[key] as Array).append(float(entry.get(key, 0.0)))
	_atk_boost = 1.0 + BuffBook.stack(vals.atk)
	_def_boost = 1.0 + BuffBook.stack(vals.def)
	_buff_crit = BuffBook.stack(vals.crit)
	_buff_dodge = BuffBook.stack(vals.dodge)
	_sync_def()


## Enemy fighters' creatures are monsters (SummonMob); a GuildFighter of our guild calls allies.
func _summons_are_enemies() -> bool:
	return true


func _summons_alive(skill_id: String) -> int:
	_summons = _summons.filter(func(s): return is_instance_valid(s) and not s.is_dead())
	var n := 0
	for s in _summons:
		if s.skill_id == skill_id:
			n += 1
	return n


## Calls the skill's creatures beside this fighter (the same skill's earlier ones are replaced).
func _summon(skill: Dictionary) -> void:
	var spec: Dictionary = skill.summon
	_summons = _summons.filter(func(s): return is_instance_valid(s) and not s.is_dead())
	for old in _summons.duplicate():
		if old.skill_id == skill.id:
			old.queue_free()
			_summons.erase(old)
	var count := int(spec.get("count", 1))
	var p_rank := maxi(1, int(_profile.get("skills", {}).get(ClassData.rank_id(skill), 1)))
	var mult := float(skill.get("mult", 1.0)) * HeroStats.SKILL_POWER * MechanicSet.golem_mult(self, skill)
	for i in count:
		if FoxSummon.others(_summons) >= SUMMON_LIMIT:
			break
		var node: Node3D
		if _summons_are_enemies():
			var m := SummonMob.new()
			m.setup_summon(self, String(skill.id), spec, mult, i, count, p_rank)
			m.position = global_position + m._formation()
			node = m
		else:
			var s := Summon.new()
			s.setup(self, String(skill.id), spec, mult, i, count, p_rank)
			node = s
		get_parent().add_child(node)
		_summons.append(node)


func _check_phase() -> void:
	pass


func apply_slow(seconds: float) -> void:
	super.apply_slow(seconds * 0.5)


## A Bard's armour crack on a player: half the fraction (at most 17.5%) for 40% of the time.
func apply_shred(fraction: float, seconds: float) -> void:
	if not _markable() or fraction <= 0.0 or seconds <= 0.0:
		return
	var now := GameClock.msec() * 0.001
	var current := _rshred if now < _rshred_until else 0.0
	var f := clampf(fraction, 0.0, SHRED_CAP) * PLAYER_MARK
	if f + 0.0001 < current:
		return
	_rshred = f
	_rshred_until = maxf(_rshred_until, now + seconds * PLAYER_MARK_TIME)
	_sync_def()
	_mark_feedback("shred", f > current + 0.0001)


## A Bard's lament on a player: half the fraction (at most 15%) for 40% of the time;
## every hit this fighter lands is that much weaker (Rival._hit).
func apply_weaken(fraction: float, seconds: float) -> void:
	if not _markable() or fraction <= 0.0 or seconds <= 0.0:
		return
	var now := GameClock.msec() * 0.001
	var current := _weaken_now()
	var f := clampf(fraction, 0.0, WEAKEN_CAP) * PLAYER_MARK
	if f + 0.0001 < current:
		return
	_rweaken = f
	_rweaken_until = maxf(_rweaken_until, now + seconds * PLAYER_MARK_TIME)
	_mark_feedback("weaken", f > current + 0.0001)


## Marks only land on a player who can be hurt: not before the start, nor after the end.
func _markable() -> bool:
	return not (_dead or _frozen or duel_over)


## The marks run out on time even while this player is stunned (Mob skips _chase then).
func _tick_status(delta: float) -> void:
	super._tick_status(delta)
	_expire_marks()
	## ★500 buffs: halo_of_eternity's regen + cleanse, aegis_of_eternity's regen (AscendBuffsB).
	if not _frozen and not duel_over:
		AscendBuffsB.tick(self, delta)
	elif _frozen and not duel_over:
		_tick_waiting(delta)


func debuff_left(key: String) -> float:
	var now := GameClock.msec() * 0.001
	var until := _rshred_until if key == "shred" else (_rweaken_until if key == "weaken" else 0.0)
	return maxf(0.0, until - now)


func _weaken_now() -> float:
	return _rweaken if GameClock.msec() * 0.001 < _rweaken_until else 0.0


## The only place stats.def is written: base x its own buff x an armour crack.
func _sync_def() -> void:
	var cracked := _rshred if GameClock.msec() * 0.001 < _rshred_until else 0.0
	stats["def"] = _base_def * _def_boost * (1.0 - cracked)


## Ends the marks once their time is up (and gives the DEF and the tag colour back).
func _expire_marks() -> void:
	var now := GameClock.msec() * 0.001
	var changed := false
	if _rshred_until > 0.0 and now >= _rshred_until:
		_rshred = 0.0
		_rshred_until = 0.0
		_sync_def()
		changed = true
	if _rweaken_until > 0.0 and now >= _rweaken_until:
		_rweaken = 0.0
		_rweaken_until = 0.0
		changed = true
	if changed:
		_tint_marks()


func _clear_marks() -> void:
	_rshred = 0.0
	_rshred_until = 0.0
	_rweaken = 0.0
	_rweaken_until = 0.0
	_sync_def()
	_tint_marks()


## Higher-ranked fighters dodge some hits; nothing hurts during the countdown.
func take_hit(amount: int, crit: bool, color := Color.WHITE, attacker: Node = null) -> bool:
	if _dead or _frozen or GameClock.msec() < untouchable_until or CoilWard.blocks(self, attacker):
		return false
	if randf() < dodge_now():
		BattleVfx.floating_text(get_parent(), top_point(), "หลบ!", Color("9fe8ff"), 0.9)
		return false
	_since_hurt = 0.0
	var amount_in := ClassRoles.guard(self, int(ceil(float(amount) * war_scale)))
	# Its own ★301+ guard (rstats "guard", BuffBook.absorb's cap); a faithful fighter's
	# shield and guard buffs too, as the hero's (Hero.take_damage: BuffBook.absorb of its
	# buffs), and the Warrior's full star set's tenth off.
	var own_guard := float(rstats.get("guard", 0.0))
	amount_in = CoilWard.soften(self, amount_in, attacker, _buff_art.buffs if faithful else [], own_guard, 0.9 if faithful and _full_set("warrior") else 1.0)
	if faithful:
		amount_in = maxi(1, BuffBook.absorb(_buff_art.buffs, amount_in, own_guard))
		if _full_set("warrior"):
			amount_in = int(ceil(float(amount_in) * 0.9))
	elif own_guard > 0.0 or RavenForm.of(self) != null:
		amount_in = maxi(1, BuffBook.absorb(RavenForm.entries(self), amount_in, own_guard))
	return super.take_hit(amount_in, crit, color, attacker)


## HP a victim has now (the hero's lives in the profile): what a hit took off it.
static func _hp_of(victim: Node) -> int:
	if victim == null or not is_instance_valid(victim):
		return 0
	if victim is Hero:
		return int(Game.profile.hp)
	return int(victim.hp) if "hp" in victim else 0


## The party's roles give HP or MP back (ClassRoles: พรแห่งแสง, พันธะวิญญาณ, เงามืด).
func role_restore(kind: String, amount: int) -> void:
	if _dead or amount <= 0:
		return
	if kind == "hp":
		if hp < max_hp:
			hp = mini(max_hp, hp + amount)
			if _bar:
				_bar.set_ratio(float(hp) / float(max_hp))
	else:
		mp = minf(float(rstats.max_mp), mp + float(amount))


func _die() -> void:
	if not _dead and (AscendBuffsB.hold_on(self) or EternalDawnJudgment.spare(self)):
		return
	_buff_art.clear(self)
	_dismiss_summons()
	super._die()
	duel_over = true


## The fallen rival lies on the sand until the zone is left.
func _vanish() -> void:
	pass


# ---------------------------------------------------------------------------
# AI
# ---------------------------------------------------------------------------

func _chase(target: Node3D, delta: float, _speed_factor: float) -> Vector3:
	var to := target.global_position - global_position
	to.y = 0.0
	var distance := to.length()
	var now := GameClock.msec()
	if to.length_squared() > 0.01:
		_yaw = lerp_angle(_yaw, atan2(to.x, to.z), 1.0 - exp(-12.0 * delta))
		visual.rotation.y = _yaw
	if _frozen or duel_over:
		return Vector3.ZERO
	_tick(delta)
	if now < _cast_until:
		return Vector3.ZERO
	var attack: Dictionary = class_data.attack
	var ranged := float(attack.range) > 5.0
	var reach := WalkingFort.reach(self, float(attack.range)) * 0.85
	if has_meta(ChaturSkillData.CLOSE_IN):
		# Its blades turn round it: it goes up to its foe instead of keeping away.
		reach = ChaturSkillData.closing_in(self, reach)
		ranged = false
	reach = WarGod.reach(self, reach)
	var pace := lerpf(0.85, 1.05, difficulty)
	var speed := float(rstats.speed) * pace * (0.5 if _slow > 0.0 else 1.0)
	var dir := to.normalized() if distance > 0.01 else Vector3.ZERO
	_think -= delta
	if _think <= 0.0 and _may_think():
		_think = lerpf(0.55, 0.18, difficulty)
		if _try_potion():
			return Vector3.ZERO
		if _try_skill(target, distance):
			return Vector3.ZERO
	# Ranged fighters keep their distance (and slide round the hero when cornered).
	if ranged:
		var keep := lerpf(4.5, 7.5, difficulty)
		if distance < keep:
			var away := -dir
			if global_position.length() > 27.0:
				away = Vector3(-dir.z, 0, dir.x) * _strafe
			return away * speed * 0.95
		if distance > reach:
			return dir * speed
	elif distance - 0.4 > reach:
		return dir * speed
	if _attack_timer <= 0.0:
		_basic_attack(target)
		return Vector3.ZERO
	# Melee fighters circle a little between swings (more at high rank).
	if not ranged and difficulty > 0.35:
		_strafe_timer -= delta
		if _strafe_timer <= 0.0:
			_strafe_timer = randf_range(0.9, 2.2)
			_strafe = -_strafe
		return Vector3(-dir.z, 0, dir.x) * _strafe * speed * 0.5
	return Vector3.ZERO

var _channel_until := 0


func hold_channel(seconds: float) -> void:
	_channel_until = GameClock.msec() + int(seconds * 1000.0)
	_cast_until = maxi(_cast_until, _channel_until)
	_root_until = maxi(_root_until, _channel_until)
	_attack_timer = maxf(_attack_timer, seconds + 0.25)


func end_channel() -> void:
	if _channel_until == 0:
		return
	var now := GameClock.msec()
	if _cast_until <= _channel_until:
		_cast_until = mini(_cast_until, now)
	if _root_until <= _channel_until:
		_root_until = 0
	_attack_timer = minf(_attack_timer, 0.25)
	_channel_until = 0


func channeling() -> bool:
	return _channel_until != 0 and GameClock.msec() < _channel_until


## Whether it may score its skills now (a guild fighter waits for its slot of the
## frame's budget, GuildFighter._may_think; a duel rival always may).
func _may_think() -> bool:
	return true


func _tick_buffs() -> void:
	if not _top_fn.is_valid():
		_top_fn = func(): return BuffAura.measure_top(_rv, self)
	_buff_art.tick(self, not is_dead() and not duel_over, _top_fn)


func _expire_buff_boost() -> void:
	if _buff_until > 0.0 and GameClock.msec() * 0.001 > _buff_until:
		_buff_until = 0.0
		_atk_boost = 1.0
		_def_boost = 1.0
		_sync_def()
		_drop_hp_bonus()


func _tick_waiting(delta: float) -> void:
	_tick_buffs()
	_tick_timers(delta)


func _tick(delta: float) -> void:
	_tick_buffs()
	## ★500 buffs: sovereign_awakening's drain, zenith_hawkeye's stillness (AscendBuffs).
	AscendBuffs.tick(self, delta)
	_tick_timers(delta)


func _tick_timers(delta: float) -> void:
	_attack_timer = maxf(0.0, _attack_timer - delta)
	_potion_cd = maxf(0.0, _potion_cd - delta)
	if faithful:
		_own_regen(delta)
	else:
		mp = minf(float(rstats.max_mp), mp + float(rstats.max_mp) * 0.025 * delta)
	# The party roles' regen (it carries fractions, so a few steps a second give the same
	# HP and MP) and the Bard's cooldown speed are looked up a few times a second.
	_role_wait -= delta
	_role_time += delta
	if _role_wait <= 0.0:
		_role_wait = ROLE_STEP
		ClassRoles.regen(self, _role_time)
		_role_time = 0.0
		_cd_rate = ClassRoles.cd_rate(self)
		if faithful:
			_restack_buffs()
	_cd_owed += delta * _cd_rate
	if _cd_owed >= CD_STEP:
		_flush_cooldowns()
	_expire_buff_boost()
	_expire_marks()


## Takes the time owed off every cooldown (before any cast is chosen or made).
func _flush_cooldowns() -> void:
	var step := _cd_owed
	_cd_owed = 0.0
	if step <= 0.0 or cooldowns.is_empty():
		return
	for id in cooldowns:
		var left: float = cooldowns[id]
		if left > 0.0:
			cooldowns[id] = maxf(0.0, left - step)


## Faithful: MP and HP come back as the hero's do (Hero._tick_timers). In the ranked duel
## neither side may drink, so its regen is the hero's: MP 0.8%/s in a fight, 2%/s and HP
## 0.6%/s once 4 s pass with no blow taken or swung. Elsewhere (the guild war) the hero
## drinks MP potions from its bag and a fighter has none, so it keeps the AI's 2.5%/s.
func _own_regen(delta: float) -> void:
	_since_hurt += delta
	var max_mp := float(rstats.max_mp)
	var calm := _since_hurt > 4.0
	if Game.in_duel():
		mp = minf(max_mp, mp + max_mp * (0.02 if calm else 0.008) * delta)
		if calm and hp < max_hp and not _dead:
			_regen_hp += float(max_hp) * 0.006 * delta
			if _regen_hp >= 1.0:
				hp = mini(max_hp, hp + int(_regen_hp))
				_regen_hp -= float(int(_regen_hp))
				if _bar:
					_bar.set_ratio(float(hp) / float(max_hp))
	else:
		mp = minf(max_mp, mp + max_mp * 0.025 * delta)


## AI players drink a potion once HP falls under half.
const POTION_AT := 0.5


func _try_potion() -> bool:
	if _potions <= 0 or _potion_cd > 0.0 or float(hp) / float(max_hp) > POTION_AT:
		return false
	_potions -= 1
	_potion_cd = 5.0
	_heal(0.35)
	BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.5, 0), "ดื่มยา!", Color("ff8a9a"), 0.9)
	AudioManager.play_sfx_at(global_position, &"heal", -4.0)
	return false


func _heal(fraction: float) -> void:
	heal_self(fraction)


func heal_self(fraction: float) -> void:
	var before := hp
	var own := fraction * (1.2 if _full_set("priest") else 1.0) * AscendBuffsB.heal_mult(self)
	hp = mini(max_hp, hp + int(float(max_hp) * own))
	_bar.set_ratio(float(hp) / float(max_hp))
	if hp > before:
		VfxKit.heal(get_parent(), global_position)
		BattleVfx.floating_text(get_parent(), top_point(), "+%d" % (hp - before), Color("6dff9a"), 0.9)


func _tier() -> int:
	return 1 + int(_profile.adv)


func _try_skill(target: Node3D, distance: float) -> bool:
	# It never puts out its own beam (ParasolBeam): its plain attacks go on beside it.
	if ParasolBeam.running(self):
		return false
	var best: Dictionary = {}
	var best_score := 0.0
	var hp_ratio := float(hp) / float(max_hp)
	_flush_cooldowns()
	for skill in usable():
		var shape := String(skill.shape)
		if float(cooldowns.get(skill.id, 0.0)) > 0.0 or mp < skill_mp(skill):
			continue
		var score := _score(_ranked(skill), shape, distance, hp_ratio)
		# Lower ranks miss chances to cast.
		if score > 0.0 and randf() > lerpf(0.55, 1.0, difficulty):
			continue
		if score > best_score:
			best_score = score
			best = skill
	if best.is_empty():
		return false
	_cast(best, target)
	return true


## The skills on this player's bar, under the hero's limit (3 buffs and 8 others): a
## faithful fighter's own bar, else ClassData.ai_bar's pick. Kept until its level, stars
## or kit change.
func usable() -> Array:
	var key := [level, _tier(), _stars(), hash(_buff_kit), class_data.skills.size()]
	if not _usable_built or key != _usable_key:
		_usable_built = true
		_usable_key = key
		_usable = []
		var own := _own_bar()
		for skill in class_data.skills:
			if not own.is_empty() and not own.has(ClassData.rank_id(skill)):
				continue
			if ClassData.ai_allows(skill, _buff_kit) and ClassData.knows(skill, level, _tier(), _stars()) and (has_wings() or not bool(skill.get("requires_wings", false))) and (not ChaturSkillData.is_chatur(skill) or (faithful and ChaturSkillData.wears_full(_profile))):
				# A faithful player's fully mastered line in its awakened colour (SkillPath).
				_usable.append(SkillPath.apply(_profile, skill) if faithful else skill)
		if own.is_empty():
			_usable = ClassData.ai_bar(_usable)
	return _usable


func _score(skill: Dictionary, shape: String, distance: float, hp_ratio: float) -> float:
	var fx: Dictionary = skill.get("fx", {})
	var score := _shape_score(skill, shape, distance, hp_ratio)
	# A marking skill (shred / weaken) is worth more while the target is unmarked.
	if score > 0.0 and Mob.carries_mark(fx) and Mob.lacks_mark(_victim, fx, 1.0):
		score += 1.5
	return score


## A song (the Bard's): played when no buff runs, the strongest attack song first.
func _song_score(skill: Dictionary) -> float:
	var buff: Dictionary = skill.fx.buff
	return 6.0 + float(buff.get("atk", 0.0)) + 0.5 * float(buff.get("crit", 0.0)) + 0.001 * float(level)


func _shape_score(skill: Dictionary, shape: String, distance: float, hp_ratio: float) -> float:
	var fx: Dictionary = skill.get("fx", {})
	# Summon (recall) only gathers a party: a lone rival (the arena duel) never casts it;
	# a guild war fighter decides in GuildFighter._score (rally, pull in a fallen one).
	if fx.has("recall"):
		return 0.0
	match shape:
		"summon":
			# A summoner's strength: call its creatures early, the strongest first.
			if distance > 18.0 or _summons_alive(String(skill.id)) > 0 or FoxSummon.others(_summons) >= SUMMON_LIMIT:
				return 0.0
			return 9.0 + float(skill.get("mult", 1.0)) * 0.2
		"self":
			if SacredSanctuary.is_skill(skill):
				return 10.0 if SacredSanctuary.worth_casting(self, skill) else 0.0
			if LunarPhase.is_flip(skill):
				return LunarPhase.flip_score(self, LunarPhase.lowest_hp(self))
			if fx.has("heal"):
				# A faithful fighter heals where the hero's auto does (Hero._auto_cast: under
				# 55% HP, 75% for a heal that also buffs); an ordinary AI under half.
				var heal_at := (0.75 if fx.has("buff") and not BuffBook.is_own_heal(skill) else 0.55) if faithful else 0.5
				return 10.0 if hp_ratio < heal_at else 0.0
			if fx.has("buff"):
				if _buff_until > 0.0 or distance >= 16.0:
					return 0.0
				return _song_score(skill) if BuffBook.is_song_skill(skill) else 6.0
			return 0.0
		"burst":
			# The hero's rule (Hero._auto_cast): an area round itself goes out once its foe
			# stands inside the ring it strikes (radius + 0.6), never on empty air.
			return 5.0 + float(skill.mult) if distance < float(skill.get("near", skill.radius)) + 0.6 else 0.0
		"blast":
			return 4.5 + float(skill.mult) if distance <= float(skill.get("range", 11.0)) else 0.0
		"beam":
			return ParasolBeam.score(self, skill, _victim, distance, float(skill.mult) * 0.25)
		_:
			return 3.0 + float(skill.get("mult", 1.0)) if distance <= float(skill.get("range", 3.0)) else 0.0


func _cast(skill: Dictionary, target: Node3D) -> void:
	_flush_cooldowns()
	## ★500 buff: arcane_singularity — an echo (AscendBuffs) costs no MP or cooldown.
	if not AscendBuffs.echoing(self):
		mp -= skill_mp(skill)
		cooldowns[skill.id] = skill_cd(skill)
		casts[String(skill.id)] = int(casts.get(String(skill.id), 0)) + 1
		ParasolBeam.stop(self)
		AscendBuffs.roll_echo(self, skill, target)
	_since_hurt = minf(_since_hurt, 1.0)
	skill = _ranked(skill)
	# The gunslinger's Rune Chamber: a rune skill spends the loaded rounds (RuneChamber).
	skill = RuneChamber.prime(self, skill)
	skill = LunarPhase.prime(self, skill)
	if skill.has("moon_heal_now"):
		_heal(float(skill.moon_heal_now) * _heal_power())
	var shape := String(skill.shape)
	var color: Color = skill.color
	var delay := float(skill.hit_delay) * (1.0 - haste())
	# Area attacks warn the target first; sharper rivals warn for less time (a faithful
	# fighter's wind-up is its own, as the hero's: area_wait).
	if shape in ["burst", "blast"]:
		delay = area_wait(skill)
	var aim := target.global_position
	aim.y = 0.0
	if shape == "blast" and not skill.has("companion"):
		VfxKit.danger_circle(get_parent(), aim, float(skill.radius), delay)
	elif shape == "burst":
		VfxKit.danger_circle(get_parent(), Vector3(global_position.x, 0.0, global_position.z), float(skill.radius), delay)
	visual.flash(Color(1.0, 0.35, 0.25), minf(delay, 0.5))
	if _rv and _rv.hero_visual:
		_rv.hero_visual.skill_action(skill, delay)
		if not ParasolBeam.is_beam(skill):
			SkillShow.anticipate(get_parent(), skill, global_position, delay, aim, _rv.hero_visual)
	_cast_until = GameClock.msec() + int(delay * 1000.0) + 80
	_attack_timer = maxf(_attack_timer, delay + 0.25)
	var cast_sound := SkillSound.cast(skill)
	if cast_sound != &"skill_start":
		AudioManager.play_sfx_at(global_position, cast_sound, -8.0)
	if announce_skills:
		BattleVfx.floating_text(get_parent(), top_point() + Vector3(0, 0.5, 0), String(skill.name), color, 0.6)
	if String(skill.id) == "judgment_ray":
		JudgmentRaySequence.launch(get_parent(), self, target, delay, _storm_hit.bind(float(skill.mult) * HeroStats.SKILL_POWER, color), _rv.hero_visual if _rv else null)
		return
	if ParasolBeam.is_beam(skill):
		ParasolBeam.open(self, skill, target, delay)
		return
	if shape == "summon":
		get_tree().create_timer(minf(delay, 0.6)).timeout.connect(func():
			if is_instance_valid(self) and not _dead and not duel_over and not iced():
				_summon(skill)
		, CONNECT_ONE_SHOT)
		return
	# The target is held weakly: a summon it points at may be freed before the hit lands.
	var target_ref: WeakRef = weakref(target)
	get_tree().create_timer(delay).timeout.connect(func():
		if is_instance_valid(self) and not _dead and not duel_over and not iced():
			_resolve(skill, target_ref.get_ref() as Node3D, aim)
	, CONNECT_ONE_SHOT)


func _resolve(skill: Dictionary, target: Node3D, aim: Vector3) -> void:
	if ParasolBeam.is_beam(skill):
		ParasolBeam.open(self, skill, target)
		return
	var color: Color = skill.color
	# Skills hit with the same SKILL_POWER as the hero's own (and its star rank's power).
	var mult := float(skill.get("mult", 0.0)) * HeroStats.SKILL_POWER * SkillRank.power(skill_rank(skill)) * (SkillPath.mult(_profile, skill) if faithful else 1.0) * SkillLadder.share_of(self, skill)
	var field := get_parent()
	var shape := String(skill.shape)
	var fx: Dictionary = skill.get("fx", {})
	var alive := target != null and is_instance_valid(target) and _alive(target)
	var center := global_position
	if alive and shape in ["single", "chain", "fan", "blast"]:
		center = Vector3(aim.x, 0.0, aim.z) if shape == "blast" else Vector3(target.global_position.x, 0.0, target.global_position.z)
	if String(skill.id) == "judgment_ray":
		JudgmentRaySequence.launch(field, self, target, 0.001, _storm_hit.bind(mult, color))
		return
	if String(skill.id) == "thunder_storm":
		ThunderStormSequence.launch(field, self, Vector3(aim.x, 0, aim.z), float(skill.radius), _victims, _storm_hit.bind(mult, color))
		return
	# ★200 หนุมานแผลงฤทธิ์: หนุมาน fights beside the fighter (HanumanAvatar) and deals its blows.
	if skill.has("companion"):
		HanumanAvatar.summon_for(self, skill)
		return
	# ★300 สิบเศียรสิบกรสะท้านสามภพ: the fighter turns into ทศกัณฐ์ (ThotsakanForm).
	if ThotsakanForm.handles(skill):
		ThotsakanForm.begin(self, skill)
		return
	# ★500 ultimates with mechanics of their own (AscendUlt), when their script plays an AI's.
	if AscendUlt.handles(skill) and AscendUlt.rival_cast(self, skill, aim, target if alive else null):
		return
	if SacredSanctuary.is_skill(skill):
		SacredSanctuary.open(self, skill)
	else:
		SkillShow.play(field, skill, center, global_position)
	MuayThai.ring_show(self, skill, center)
	var landing_sound := SkillSound.landing(skill)
	if landing_sound != &"":
		AudioManager.play_sfx_at(center, landing_sound, -8.0)
	# A Priest's star skills heal their caster as the hero's do (StarSkillSequence.CASTER_HEALS
	# on every beat; Sanctified Chain only when it strikes).
	if faithful and skill.has("star") and (alive or String(skill.id) != "sanctified_chain"):
		var star_heal := StarSkillSequence.caster_heal(skill)
		if star_heal > 0.0:
			_heal(star_heal)
	match shape:
		"self":
			if fx.has("heal"):
				# A heal kept to its caster (a stance, the Priest's Prayer) reaches no mate, as the hero's.
				if fx.get("buff") is Dictionary and BuffBook.is_self_only(fx.buff):
					heal_self(float(fx.heal) * _heal_power())
				else:
					_heal(float(fx.heal) * _heal_power())
			if fx.has("buff"):
				var buff: Dictionary = fx.buff
				if faithful:
					# As the hero's cast (Hero._apply_self_fx): เบ่งเลือด grows with the INT its
					# save spent, and the Bard's full star set rings its songs stronger.
					buff = SkillRank.with_int_hp(skill, buff, int((_profile.get("attrs", {}) as Dictionary).get("int", 0)))
					if BuffBook.is_song(buff) and _full_set("bard"):
						buff = BuffBook.boost_song(buff, Hero.SONG_SET_BOOST)
					buff = MechanicSet.plated(self, String(skill.id), buff)
				## ★500 buffs (AscendBuffsB): a song under aria_of_eternity, aegis_of_eternity's guardian.
				buff = AscendBuffsB.cast_buff(self, _buff_art.buffs, buff)
				# A second buff adds to the first (the strongest of each counts), it does not
				# wipe it or a party mate's (a lone duel rival only ever has one running).
				_atk_boost = maxf(_atk_boost, 1.0 + float(buff.get("atk", 0.0)))
				_def_boost = maxf(_def_boost, 1.0 + float(buff.get("def", 0.0)))
				_sync_def()
				_raise_hp(float(buff.get("hp", 0.0)))
				# An ordinary AI's buff lasts at most 30 s; a faithful fighter's its full time.
				var secs := float(buff.get("secs", 20.0)) if faithful else minf(float(buff.get("secs", 20.0)), 30.0)
				_buff_until = maxf(_buff_until, GameClock.msec() * 0.001 + secs)
				var display_buff := buff.duplicate()
				display_buff.secs = secs
				if faithful and display_buff.has("shield"):
					display_buff["shield_left"] = int(float(max_hp) * float(display_buff.shield))
				_buff_art.add(display_buff, color, String(skill.name), false, String(skill.id), BuffBook.own_limit(member.get("class", "")))
				## ★500 buff: covenant_of_beasts — the Titan, the summons out now last longer.
				AscendBuffsB.after_cast(self, display_buff)
		"burst":
			VfxKit.shockwave(field, global_position + Vector3(0, 0.15, 0), color, float(skill.radius) * 1.15)
			# A faithful fighter's burst heal is in full, as the hero's (Hero._resolve_now).
			if fx.has("heal"):
				_heal(float(fx.heal) * (1.0 if faithful else 0.6) * _heal_power())
			# Everyone within the ring, as the hero's burst (Hero: mobs_in_range(radius + 0.6)).
			for victim in _victims():
				if _flat_distance(victim.global_position) <= float(skill.radius) + 0.6:
					_hit(victim, mult, color, fx)
		"blast":
			var spot := Vector3(aim.x, 0.0, aim.z)
			VfxKit.shockwave(field, spot + Vector3(0, 0.1, 0), color, float(skill.radius))
			for victim in _victims():
				if _flat_distance_from(victim.global_position, spot) <= float(skill.radius) + 0.4:
					_hit(victim, mult, color, fx)
		# Fan, chain and single resolve as the hero's do (Hero._resolve_now): the same
		# victims, each hit at the hero's multiplier, so a lone target takes one fan shot or
		# one chain link (not the AI's old hits x 0.55 / x 0.8 piled on it), and a crowd in
		# reach is spread over like the hero spreads it.
		"fan":
			if alive:
				_fan(skill, target, mult, color, fx)
		"chain":
			if alive:
				_chain(skill, target, mult, color, fx)
		_:
			if not alive:
				return
			if bool(skill.get("projectile", false)):
				_shoot_at(target, mult, color, skill.vfx, fx)
			else:
				VfxKit.slash_arc(field, global_position + Vector3(sin(_yaw), 0, cos(_yaw)) * 1.2 + Vector3(0, 1.0, 0), _yaw, color, 3.0, -0.4)
				if _flat_distance(target.global_position) <= float(skill.get("range", 3.0)) + 1.4:
					_hit(target, mult, color, fx)
					# A thrust runs on through the foes lined up behind (Pierce, as the hero's).
					if skill.has("pierce"):
						var spec: Dictionary = skill.pierce
						for extra in Pierce.line_victims(_victims(), global_position, target.global_position, spec, target):
							_hit(extra, mult * float(spec.get("k", 0.7)), color, fx)
					elif skill.has("splash"):
						for other in _victims():
							var share := 0.0 if other == target or not _alive(other) else Pierce.splash_share(skill, global_position, target.global_position, other)
							if share > 0.0:
								_hit(other, mult * share, color, fx)


## A fan as the hero's (Hero._resolve_now "fan"): one shot at each foe within the skill's
## range, the target first, up to its hits; a converging fan (the Dark Lord's ravens) sends
## the shots left over to the target. Every shot at the full multiplier.
func _fan(skill: Dictionary, target: Node3D, mult: float, color: Color, fx: Dictionary) -> void:
	var reach := float(skill.get("range", 9.0))
	var list: Array[Node3D] = []
	for v in _victims():
		if v != target and _alive(v) and _flat_distance(v.global_position) <= reach:
			list.append(v)
	list.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _flat_distance(a.global_position) < _flat_distance(b.global_position))
	list.push_front(target)
	var count := int(skill.get("hits", 3))
	var shots := count if bool(skill.get("converge", false)) else mini(count, list.size())
	for i in shots:
		_shoot_at(list[i] if i < list.size() else target, mult, color, skill.vfx, fx)


## A chain as the hero's (Hero._resolve_now "chain"): the target, then the nearest foe not
## yet struck within 7 m of the last one, up to its hits, each link 15% weaker than the one before.
func _chain(skill: Dictionary, target: Node3D, mult: float, color: Color, fx: Dictionary) -> void:
	var field := get_parent()
	var from := global_position + Vector3(0, 1.3, 0)
	var foes := _victims()
	if skill.has("star"):
		# A star chain (Sanctified Chain) lands as the hero's star sequence does
		# (StarSkillSequence._hit): every foe within its radius of the target, nearest
		# first, five at most, each at the full multiplier.
		var spot := target.global_position
		var radius := float(skill.get("radius", 3.0))
		var near: Array[Node3D] = []
		for v in foes:
			if v != null and _alive(v) and _flat_distance_from(v.global_position, spot) <= radius + (float(v.body_radius()) if v.has_method("body_radius") else 0.5):
				near.append(v)
		near.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_squared_to(spot) < b.global_position.distance_squared_to(spot))
		for v in near.slice(0, 5):
			SkillTableau.link(field, skill, from, v.global_position + Vector3(0, 1.1, 0))
			_hit(v, mult, color, fx)
		return
	var struck: Array[Node3D] = []
	var current: Node3D = target
	for i in int(skill.get("hits", 3)):
		if current == null or not _alive(current):
			break
		var at := current.global_position + Vector3(0, 1.1, 0)
		SkillTableau.link(field, skill, from, at)
		_hit(current, mult * pow(0.85, i), color, fx)
		struck.append(current)
		from = at
		var next: Node3D = null
		var best := 7.0
		for other in foes:
			if other != null and _alive(other) and not struck.has(other):
				var d := (other.global_position - current.global_position).length()
				if d < best:
					best = d
					next = other
		current = next


## The hero, plus any of its summons.
func _victims() -> Array[Node3D]:
	return _targets()


## One strike; [param fx] (a skill's effects) leaves its marks on a fighter or on the
## hero (half strength for players), never on the hero's summons.
func _hit(victim: Node3D, mult: float, color: Color, fx := {}) -> void:
	if not _alive(victim):
		return
	var raw := float(rstats.atk) * _atk_boost * mult * randf_range(0.92, 1.08) * war_scale * (1.0 - _weaken_now())
	# The party's roles (ClassRoles); ทะลวงเกราะ is applied where the victim takes the blow.
	raw *= ClassRoles.outgoing(self, victim)
	raw *= MuayThai.finisher(self, fx)
	# The gunslinger's bullet-time execute on a weakened target (RuneChamber).
	raw *= RuneChamber.hit_mult(self, victim, fx)
	if faithful:
		# Its save's Archer star set, as the hero's (Hero._deal).
		if _full_set("archer"):
			if _combo_target != victim.get_instance_id():
				_combo_target = victim.get_instance_id()
				_combo_count = 0
			_combo_count += 1
			if _combo_count >= 6:
				raw *= 1.25
				_combo_count = 0
	## ★500 buffs: zenith_hawkeye's readied shot / veil_of_eternity's hunt — a sure crit (AscendBuffs).
	var sure := AscendBuffs.take_sure_crit(self, victim)
	if sure >= 0.0 or randf() < float(rstats.crit) + ClassRoles.crit_bonus(self) + _buff_crit:
		raw *= HeroStats.CRIT_DAMAGE + (float(rstats.get("crit_dmg", 0.0)) if faithful else 0.0) + maxf(sure, 0.0)
		if _full_set("assassin"):
			raw *= 1.1
	if not fx.has(ParasolBeam.TICK_KEY):
		VfxKit.impact(get_parent(), victim.global_position + Vector3(0, 1.1, 0), color if color != Color.WHITE else Color("fff0c0"), 0.9)
	# With the war scale on, the hero is protected like every fighter: no single hit or combo
	# takes more than BurstGuard allows, however many enemies strike at once.
	if war_scale > 1.0 and victim == hero and "stats" in hero:
		var armour := float(hero.effective_def()) if hero.has_method("effective_def") else float(hero.stats.def)
		var amount := maxi(1, int(round(HeroStats.mitigate(raw, armour))))
		var allowed := BurstGuard.take(hero.get_instance_id(), amount, int(hero.stats.max_hp))
		if allowed < amount:
			raw *= float(allowed) / float(amount)
	var hp_before := _hp_of(victim)
	Mob.strike(victim, raw, self)
	if victim is Rival or victim is Hero:
		dealt += maxi(0, hp_before - _hp_of(victim))
	if faithful:
		_leech(hp_before - _hp_of(victim))
	ClassRoles.after_hit(self, victim, hp_before - _hp_of(victim))
	RavenForm.struck(self)
	## ★500 buff: crown_of_dual_realms — the hit sets dark fire (AscendBuffsB).
	AscendBuffsB.after_hit(self, _buff_art.buffs, victim, float(rstats.atk) * _atk_boost * RavenForm.dealt(self))
	if not _alive(victim):
		AscendBuffs.on_kill(self, victim) ## ★500 buff: veil_of_eternity
	# The Muay Thai fighter: extra combo, and its kick throws a fighter (or the hero leading
	# a guild onto the altar) back (MuayThai.kick).
	if not fx.is_empty() and _alive(victim):
		MuayThai.skill_fx(self, victim, fx)
	# A pull or a repel moves another player too in a guild war or the maze war (WarPush).
	if (fx.has("pull") or fx.has("repel")) and _alive(victim):
		WarPush.skill_fx(self, victim, fx)
	if fx.get("raven_mark") is Array and _alive(victim):
		ClassRoles.raven_mark(self, victim, fx.raven_mark)
	if fx.is_empty() or not Mob.carries_mark(fx) or not _alive(victim):
		return
	for key in Mob.MARKS:
		if not (fx.get(key) is Array):
			continue
		if victim.has_method("apply_enemy_debuff"):
			victim.apply_enemy_debuff(key, float(fx[key][0]), float(fx[key][1]))
		elif victim.has_method("apply_" + key):
			victim.call("apply_" + key, float(fx[key][0]), float(fx[key][1]))


## Faithful: its lifesteal heals it by its share of the HP its blows take (Hero._leech).
var _leech_left := 0.0


func _leech(taken: int) -> void:
	var share := float(rstats.get("lifesteal", 0.0))
	if share <= 0.0 or taken <= 0 or _dead:
		return
	_leech_left += float(taken) * share
	if _leech_left < 1.0:
		return
	var gain := int(_leech_left)
	_leech_left -= float(gain)
	hp = mini(max_hp, hp + gain)
	if _bar:
		_bar.set_ratio(float(hp) / float(max_hp))


func _shoot_at(victim: Node3D, mult: float, color: Color, vfx: StringName, fx := {}) -> void:
	var field := get_parent()
	var from := global_position + Vector3(0, 1.3, 0) + Vector3(sin(_yaw), 0, cos(_yaw)) * 0.6
	var to := victim.global_position + Vector3(0, 1.1, 0)
	var flight := clampf(from.distance_to(to) / 22.0, 0.1, 0.5)
	if String(member["class"]) == "archer":
		VfxKit.arrow(field, color, from, to, flight)
	elif StringName(member["class"]) == RuneChamber.CLASS:
		var side := RuneChamber.next_side(self)
		flight = GunslingerSkillArt.basic_shot(field, self, global_position, _yaw, to, side, RuneChamber.basic_mult(self) > 1.0)
		SkillSound.gun_shot(self, side, false)
	elif StringName(member["class"]) == LunarPhase.CLASS:
		flight = LunarSkillArt.basic_throw(field, self, global_position, _yaw, to, LunarPhase.shown(self))
		SkillSound.moon_throw(self, false)
	elif StringName(member["class"]) == &"parasol":
		flight = ParasolSkillArt.basic_bolt(field, self, global_position, _yaw, to)
		SkillSound.petal_flick(self, false)
	elif StringName(member["class"]) == &"bard" and BardSkillArt.basic_note(field, from, to, flight):
		pass # a plucked note flies in the plain bolt's place, on its clock
	else:
		VfxKit.projectile(field, color, from, to, flight, 0.35, VfxKit.variant_for(vfx))
	var victim_ref: WeakRef = weakref(victim)
	get_tree().create_timer(flight).timeout.connect(func():
		var hit_victim: Node3D = victim_ref.get_ref() as Node3D
		if is_instance_valid(self) and not _dead and not duel_over and hit_victim != null:
			_hit(hit_victim, mult, color, fx)
	, CONNECT_ONE_SHOT)


func _basic_attack(target: Node3D) -> void:
	# As the four-armed war god (the Lancer's Chatur skill) its spears strike by themselves.
	if WarGod.active(self):
		_attack_timer = 0.2
		_since_hurt = minf(_since_hurt, 1.0)
		return
	var attack: Dictionary = class_data.attack
	## ★500 buff: aria_of_eternity — attack speed (AscendBuffsB.attack_rate).
	_attack_timer = float(attack.interval) * ((1.0 - haste()) if faithful else lerpf(1.6, 1.0, difficulty)) / AscendBuffsB.attack_rate(_buff_art.buffs)
	_since_hurt = minf(_since_hurt, 1.0)
	var anims: Array = attack.anims
	var clip: String = WalkingFort.gesture(self, anims[_combo % anims.size()])
	_combo += 1
	# (Beside its own beam: no swing, no stop, as the hero's.)
	if not ParasolBeam.running(self):
		if _rv and _rv.hero_visual:
			_rv.hero_visual.action(clip, 1.0)
		_cast_until = GameClock.msec() + int(float(attack.hit_delay) * 1000.0) + 60
	var color: Color = attack.get("color", Color.WHITE)
	var mult := float(attack.mult)
	# From the top of its walking fortress the great gun fires the blow.
	if WalkingFort.great_gun(self, target, float(attack.hit_delay), func(victim: Node3D):
		if not duel_over and _alive(victim):
			_hit(victim, mult, color)):
		return
	var target_ref: WeakRef = weakref(target)
	get_tree().create_timer(float(attack.hit_delay)).timeout.connect(func():
		var victim: Node3D = target_ref.get_ref() as Node3D
		if not is_instance_valid(self) or _dead or duel_over or victim == null or iced():
			return
		if bool(attack.projectile):
			# The gunslinger loads a rune round with every shot (RuneChamber), as the hero does.
			var basic := mult * RuneChamber.basic_mult(self)
			RuneChamber.on_basic(self)
			_shoot_at(victim, basic, color, attack.vfx)
		elif _flat_distance(victim.global_position) <= float(attack.range) + 1.4:
			# ทศกัณฐ์'s form (★300 three_realms_fist): the blow hits x3 (ThotsakanForm.basic_mult)
			# and the punch strikes every foe round it too.
			_hit(victim, mult * ThotsakanForm.basic_mult(self), color)
			ThotsakanForm.punch_from(self)
	, CONNECT_ONE_SHOT)


func _storm_hit(victim: Node3D, mult: float, color: Color) -> void:
	_hit(victim, mult, color)


## เบ่งเลือด: the maximum rises by [param share] of the normal maximum (a ceiling: no HP
## is filled in; a stronger cast raises it more, a weaker one changes nothing).
func _raise_hp(share: float) -> void:
	var base := max_hp - _hp_bonus
	var bonus := int(float(base) * share)
	if bonus <= _hp_bonus or is_dead():
		return
	_hp_bonus = bonus
	max_hp = base + _hp_bonus
	hp = mini(hp, max_hp)


## The max-HP buff ended: back to the normal maximum.
func _drop_hp_bonus() -> void:
	if _hp_bonus <= 0:
		return
	max_hp -= _hp_bonus
	_hp_bonus = 0
	hp = mini(hp, max_hp)
