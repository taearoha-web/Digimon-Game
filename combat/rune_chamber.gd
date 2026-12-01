class_name RuneChamber
extends RefCounted
## The gunslinger's (นักแม่นปืน) class mechanic, the Rune Chamber (ลูกโม่มนตรา), shared by
## the hero, its companions and world players (Companion), rivals and guild war fighters
## (Rival), so the AI plays by the same rules as the player:
##
##   load     every basic shot the gunslinger fires loads one rune round into its chamber,
##            up to MAX rounds; HOLD seconds without loading and the chamber empties. A
##            skill's fx "load" loads that many at once (the draw buffs).
##   spend    a skill whose fx carries "rune" spends EVERY loaded round when it is cast
##            (prime, at the cast): each round adds "rune" to its multiplier, and on a
##            chain or fan skill whose fx has "rune_bounce" each round adds that many more
##            ricochets (chain hits) / shots (fan hits). The skill keeps how many it spent
##            as "rune_spent" (its art draws that many rune rounds).
##   execute  fx "execute": [below, bonus]: the hit deals +bonus to a target under
##            [below] of its HP (the bullet-time execution, hit_mult).
##   eternal  the ★500 buff ลูกโม่นิรันดร์ (buff key "rune_eternal"): the chamber counts as full
##            and is never spent while it runs, and every basic shot fires a twin round
##            (buff key "twin_shot": that share again, basic_mult).
##
## State is kept as metadata on the shooter (META), like MuayThai's combo, so every kind of
## body works without new fields. The hero and companions read the wall clock, the rivals
## GameClock (their combat runs on it). The overhead pip indicator (RuneChamberPips) is the
## shooter's HeroVisual's and follows the count (sync).

const CLASS := &"gunslinger"
const MAX := 6
## Seconds a loaded chamber holds without another basic shot.
const HOLD := 12.0
const META := &"rune_chamber"
## Every target of one cast gets the same spend (a cast's hits land within SPENT_MS).
const SPENT_MS := 400


static func is_gunslinger(unit: Variant) -> bool:
	return ClassRoles.class_of(unit) == CLASS


static func _now(unit: Variant) -> int:
	return GameClock.msec() if unit is Mob else Time.get_ticks_msec()


## The ★500 buff's keys summed over the shooter's running buffs (MuayThai.buff_total).
static func eternal(unit: Variant) -> bool:
	return MuayThai.buff_total(unit, "rune_eternal") > 0.0


## Rounds loaded now (MAX under the eternal chamber, 0 once HOLD ran out).
static func count(unit: Variant) -> int:
	if unit == null or not is_instance_valid(unit):
		return 0
	if is_gunslinger(unit) and eternal(unit):
		return MAX
	if not (unit as Object).has_meta(META):
		return 0
	var state: Array = (unit as Object).get_meta(META)
	if _now(unit) - int(state[1]) > int(HOLD * 1000.0):
		return 0
	return int(state[0])


## Loads [param rounds] (a basic shot: 1). Returns the count after.
static func load_rounds(unit: Variant, rounds := 1) -> int:
	if unit == null or not is_instance_valid(unit) or not is_gunslinger(unit):
		return 0
	var before := count(unit)
	var now := mini(MAX, before + rounds)
	(unit as Object).set_meta(META, [now, _now(unit)])
	sync(unit, now)
	if unit is Hero and now == MAX and before < MAX and is_instance_valid((unit as Hero).field):
		BattleVfx.floating_text((unit as Hero).field, (unit as Hero).global_position + Vector3(0, 2.9, 0), "ลูกโม่เต็ม!", Color("8ff4ff"), 0.8)
	return now


## A basic shot was fired: one round in (two with the class's full ★ armour set,
## StarProgression.set_bonus_text: the hero's own and a faithful AI's, Rival._full_set).
static func on_basic(unit: Variant) -> void:
	load_rounds(unit, 2 if star_set(unit) else 1)


static func star_set(unit: Variant) -> bool:
	if unit is Hero:
		return StarProgression.has_full_set(Game.profile, String(CLASS))
	if unit is Rival:
		return (unit as Rival)._full_set(String(CLASS))
	return false


## Empties the chamber (not under the eternal chamber); returns how many were loaded.
static func spend(unit: Variant) -> int:
	var had := count(unit)
	if unit != null and is_instance_valid(unit) and not eternal(unit):
		(unit as Object).set_meta(META, [0, _now(unit)])
		sync(unit, 0)
	return had


## The skill as the gunslinger casts it now: a "rune" skill spends the chamber and grows
## by it (multiplier, ricochets / shots), a "load" skill fills it. Any other caster or
## skill comes back unchanged (the same dict).
static func prime(unit: Variant, skill: Dictionary) -> Dictionary:
	var fx: Variant = skill.get("fx")
	if not (fx is Dictionary) or not is_gunslinger(unit):
		return skill
	var out := skill
	if (fx as Dictionary).has("rune"):
		var rounds := spend(unit)
		out = skill.duplicate()
		out["rune_spent"] = rounds
		out["mult"] = float(skill.get("mult", 0.0)) * (1.0 + float(fx.rune) * float(rounds))
		var bounce := int((fx as Dictionary).get("rune_bounce", 0)) * rounds
		if bounce > 0 and String(skill.get("shape", "")) == "chain":
			out["hits"] = int(skill.get("hits", 3)) + bounce
		elif bounce > 0 and String(skill.get("shape", "")) == "fan":
			out["hits"] = int(skill.get("hits", 3)) + int(ceil(float(bounce) * 0.5))
	if (fx as Dictionary).has("load"):
		load_rounds(unit, int(fx.load))
	return out


## A hit's own multiplier from the skill's fx: the execute on a weakened target.
static func hit_mult(unit: Variant, target: Variant, fx: Variant) -> float:
	if not (fx is Dictionary) or not (fx as Dictionary).has("execute") or not is_gunslinger(unit):
		return 1.0
	var spec: Array = fx.execute
	return 1.0 + float(spec[1]) if ClassRoles.hp_ratio(target) < float(spec[0]) else 1.0


## A basic shot's multiplier: the ★500 buff's twin round on top (1 otherwise).
static func basic_mult(unit: Variant) -> float:
	if not is_gunslinger(unit):
		return 1.0
	return 1.0 + MuayThai.buff_total(unit, "twin_shot")


## The pip indicator over the shooter's head shows [param rounds].
static func sync(unit: Variant, rounds: int) -> void:
	var visual := MuayThai.visual_of(unit)
	if visual != null and is_instance_valid(visual.rune_pips):
		visual.rune_pips.set_rounds(rounds)


## Which pistol fires a basic shot: alternates left / right per shooter (1 right, -1 left).
static func next_side(unit: Variant) -> float:
	var obj := unit as Object
	var side := -float(obj.get_meta(&"rune_side", -1.0))
	obj.set_meta(&"rune_side", side)
	return side
