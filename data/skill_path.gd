class_name SkillPath
extends RefCounted
## The skill path of the star tree (เส้นทางสกิล, the owner's MU-style Strengthener and
## Mastery): every damage line of the hero's class (ClassData lines whose first stage
## deals damage) has two nodes, paid from the same star points as the tree (StarTree):
## - เสริมพลัง (strength, up to STRENGTH_MAX): that skill's damage +STRENGTH_PER a point;
## - ชำนาญ (mastery, opens at OPEN_AT strength, up to MASTERY_MAX): that skill's
##   cooldown -MASTERY_CD_PER a point. Full mastery (MASTERY_MAX) is the skill's
##   awakening: the same move, recoloured (AWAKEN_COLOR on every effect that reads the
##   skill's colour) and MASTER_BONUS more damage.
## Only that one skill gains: what a point does is never shared with another skill.
## Kept in the profile's paragon "skills" ({line id: [strength, mastery]}); the tree's
## gold reset gives these points back too.

const STRENGTH_MAX := 20
const MASTERY_MAX := 20
const OPEN_AT := 10
const STRENGTH_PER := 0.025
const MASTERY_CD_PER := 0.015
const MASTER_BONUS := 0.2
## The awakened colour: a skill's own hue pushed toward gold and brightened.
const AWAKEN_COLOR := Color("ffd84a")
const AWAKEN_BLEND := 0.55
const PATH_NAME := "เส้นทางสกิล"


## The class's damage lines: their ids, bar order.
static func lines(cls: Variant) -> Array:
	var out: Array = []
	var c := StringName(String(cls))
	if not ClassData.has_lines(c):
		return out
	for id in ClassData.line_ids(c):
		var first := ClassData.find_skill(c, String(id))
		if float(first.get("mult", 0.0)) > 0.0:
			out.append(String(id))
	return out


## The profile's points ({line id: [strength, mastery]}, only its class's damage lines,
## each within its max, mastery 0 while strength is under OPEN_AT).
static func clean(raw: Variant, cls: Variant) -> Dictionary:
	var out := {}
	for id in lines(cls):
		var v: Variant = (raw as Dictionary).get(id) if raw is Dictionary else null
		var s := 0
		var m := 0
		if v is Array and (v as Array).size() == 2:
			s = clampi(int(v[0]) if (v[0] is int or v[0] is float) else 0, 0, STRENGTH_MAX)
			m = clampi(int(v[1]) if (v[1] is int or v[1] is float) else 0, 0, MASTERY_MAX)
		if s < OPEN_AT:
			m = 0
		if s > 0 or m > 0:
			out[id] = [s, m]
	return out


static func of(profile: Dictionary) -> Dictionary:
	var para: Variant = profile.get("paragon")
	return clean((para as Dictionary).get("skills") if para is Dictionary else null, profile.get("class", ""))


static func spent_of(points: Dictionary) -> int:
	var n := 0
	for id in points:
		var v: Variant = points[id]
		if v is Array and (v as Array).size() == 2:
			n += maxi(0, int(v[0])) + maxi(0, int(v[1]))
	return n


## Spends up to `count` on `line`'s strength (`mastery` false) or mastery within `free`;
## returns how many went in.
static func spend(points: Dictionary, cls: Variant, line: String, mastery: bool, count: int, free: int) -> int:
	if count <= 0 or not lines(cls).has(line):
		return 0
	var v: Array = points.get(line, [0, 0])
	var at := 1 if mastery else 0
	if mastery and int(v[0]) < OPEN_AT:
		return 0
	var put := mini(count, mini(free, (MASTERY_MAX if mastery else STRENGTH_MAX) - int(v[at])))
	if put <= 0:
		return 0
	v = [int(v[0]), int(v[1])]
	v[at] = int(v[at]) + put
	points[line] = v
	return put


## The line a cast skill belongs to.
static func line_of(skill: Dictionary) -> String:
	return ClassData.rank_id(skill)


## [strength, mastery] of a skill in `profile` ([0, 0] for none).
static func points_for(profile: Dictionary, skill: Dictionary) -> Array:
	var para: Variant = profile.get("paragon")
	var raw: Variant = (para as Dictionary).get("skills") if para is Dictionary else null
	if not raw is Dictionary:
		return [0, 0]
	var v: Variant = (raw as Dictionary).get(line_of(skill))
	if not v is Array or (v as Array).size() != 2:
		return [0, 0]
	var s := clampi(int(v[0]), 0, STRENGTH_MAX)
	return [s, clampi(int(v[1]), 0, MASTERY_MAX) if s >= OPEN_AT else 0]


## The damage factor of `skill` for `profile`.
static func mult(profile: Dictionary, skill: Dictionary) -> float:
	var v := points_for(profile, skill)
	return 1.0 + STRENGTH_PER * float(v[0]) + (MASTER_BONUS if int(v[1]) >= MASTERY_MAX else 0.0)


## The cooldown factor of `skill` for `profile`.
static func cd(profile: Dictionary, skill: Dictionary) -> float:
	return 1.0 - MASTERY_CD_PER * float(points_for(profile, skill)[1])


static func awakened(profile: Dictionary, skill: Dictionary) -> bool:
	return int(points_for(profile, skill)[1]) >= MASTERY_MAX


## `skill` as `profile` casts it: itself, or a copy in its awakened colour.
static func apply(profile: Dictionary, skill: Dictionary) -> Dictionary:
	if not awakened(profile, skill):
		return skill
	var out := skill.duplicate()
	var base: Color = skill.get("color", Color.WHITE)
	out["color"] = base.lerp(AWAKEN_COLOR, AWAKEN_BLEND).lightened(0.15)
	out["awakened"] = true
	return out


## The line's name as the hero casts it now (its current stage).
static func line_name(cls: Variant, line: String, level: int, tier: int) -> String:
	return String(ClassData.current_stage(StringName(String(cls)), line, level, tier).get("name", line))


## The lines a player of `cls` grows first: its strongest by authored damage (first
## stage's mult, more targets counted up), `count` of them.
static func favourite_lines(cls: Variant, count: int) -> Array:
	var scored: Array = []
	for id in lines(cls):
		var first := ClassData.find_skill(StringName(String(cls)), String(id))
		scored.append([float(first.get("mult", 0.0)) / maxf(float(first.get("cd", 1.0)), 0.5), String(id)])
	scored.sort_custom(func(a, b): return float(a[0]) > float(b[0]))
	var out: Array = []
	for i in mini(count, scored.size()):
		out.append(scored[i][1])
	return out
