extends Node
## The strength of the skills rises with their level and their cooldown (the owner's rule,
## 25 Dec 2026; SkillLadder), for every class:
##   * every stage of a skill line is stronger than the one before it;
##   * the lines < ★50 / ★100 / ★150 of their own shape < ★200 < ★300 < the ★500 ultimate
##     < the skill of the full Chatur set, the strongest of the class, on one foe and a pack;
##   * the numbers on the skill page rise in the same order;
##   * so do the blows on another player, at SkillLadder.PVP of them (the hero's on a Rival,
##     an AI fighter's in a war), and a monster takes the whole.
## (tests/tools/skill_power_probe.tscn measures the real damage of each cast.)

## Foes an area skill counts for against a single-target one, and a chain or a fan.
const AREA := 3.0
const SPREAD := 2.6

var checks := 0
var failures := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("  FAIL: ", what)


func _ready() -> void:
	for cls in ClassData.IDS:
		_lines(cls)
		_stars(cls)
		_page(cls)
	_players()
	print("SKILL LADDER: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(failures)


func _strikes(cls: StringName) -> Array:
	return ClassData.pool(cls).filter(func(s): return float(s.get("mult", 0.0)) > 0.0)


static func area(skill: Dictionary) -> bool:
	return String(skill.shape) in ClassData.AREA_SHAPES


static func worth(skill: Dictionary) -> float:
	return float(skill.mult) * (SPREAD if String(skill.shape) in ["chain", "fan"] else AREA if area(skill) else 1.0)


func _lines(cls: StringName) -> void:
	var lines := {}
	for s in _strikes(cls):
		if s.has("skill_line"):
			lines.get_or_add(s.skill_line, []).append(s)
	check(lines.size() >= 5, "%s has its striking lines (%d)" % [cls, lines.size()])
	for id in lines:
		var stages: Array = lines[id]
		stages.sort_custom(func(a, b): return int(a.level) < int(b.level))
		for i in range(1, stages.size()):
			var was: Dictionary = stages[i - 1]
			var now: Dictionary = stages[i]
			if String(now.shape) == "summon":
				continue # one big creature after a pack of small ones: the stage's own trade.
			check(worth(now) > worth(was), "%s: %s Lv.%d (%.1f) is stronger than %s Lv.%d (%.1f)" % [cls, now.id, now.level, worth(now), was.id, was.level, worth(was)])
			if String(now.shape) == String(was.shape):
				check(float(now.mult) > float(was.mult), "%s: %s x%.1f over %s x%.1f" % [cls, now.id, float(now.mult), was.id, float(was.mult)])


func _stars(cls: StringName) -> void:
	var low: Array = []
	var great := {}
	var normal: Array = []
	for s in _strikes(cls):
		if not s.has("star"):
			normal.append(s)
		elif int(s.star) < 200:
			low.append(s)
		else:
			great[SkillLadder.CHATUR if ChaturSkillData.is_chatur(s) else SkillLadder.ULT if AscendSkillData.is_ascend(s) else SkillLadder.GOD if int(s.star) == 300 else SkillLadder.SKY] = s
	check(great.size() == 4, "%s has its ★200, ★300, ★500 and Chatur strikes" % cls)
	if great.size() != 4:
		return
	for s in low:
		if String(s.shape) == "summon":
			continue
		for n in normal:
			if area(n) == area(s) and not ["summon", "beam"].has(String(n.shape)) and String(n.shape) != "single" or (String(n.shape) == "single" and String(s.shape) == "single" and int(s.star) >= 100):
				check(float(s.mult) > float(n.mult), "%s: ★%d %s x%.1f over %s x%.1f" % [cls, s.star, s.id, float(s.mult), n.id, float(n.mult)])
	var last := 0.0
	for s in normal + low:
		if String(s.shape) != "summon":
			last = maxf(last, float(s.mult))
	for step in [SkillLadder.SKY, SkillLadder.GOD, SkillLadder.ULT, SkillLadder.CHATUR]:
		var s: Dictionary = great[step]
		check(is_equal_approx(float(s.mult), SkillLadder.great(cls, step)), "%s: %s stands at its step of the ladder (x%.1f)" % [cls, s.id, float(s.mult)])
		if String(s.shape) != "summon":
			check(area(s), "%s: %s strikes a pack" % [cls, s.id])
			check(float(s.mult) > last * 1.03, "%s: %s x%.1f over every skill before it (x%.1f)" % [cls, s.id, float(s.mult), last])
			last = float(s.mult)
	for i in range(1, 4):
		var was: Dictionary = great[i - 1]
		var now: Dictionary = great[i]
		check(float(now.cd) > float(was.cd), "%s: the stronger %s waits longer (%.0f s after %.0f)" % [cls, now.id, float(now.cd), float(was.cd)])
		var a := float(was.mult) * float(was.get(SkillLadder.PVP_KEY, 1.0))
		var b := float(now.mult) * float(now.get(SkillLadder.PVP_KEY, 1.0))
		check(String(was.shape) == "summon" or b > a, "%s: on a player too %s x%.1f over %s x%.1f" % [cls, now.id, b, was.id, a])
		check(is_equal_approx(float(now.get(SkillLadder.PVP_KEY, 1.0)), SkillLadder.pvp(cls, i)), "%s: %s carries its share on players" % [cls, now.id])


## The damage row of the skill page, ★500 and Chatur last and highest.
func _page(cls: StringName) -> void:
	var best := 0.0
	var top := {}
	for s in _strikes(cls):
		if String(s.shape) == "summon":
			continue
		var shown := float(String(SkillRank.table(s)[0][1][0]).trim_suffix("%"))
		check(shown > 0.0, "%s: %s shows its damage (%s)" % [cls, s.id, str(SkillRank.table(s)[0])])
		if shown > best:
			best = shown
			top = s
	check(ChaturSkillData.is_chatur(top), "%s: the highest number on the page is the Chatur skill's (%s)" % [cls, top.get("id", "")])


## Who takes how much: a Rival the skill's share, a monster the whole.
func _players() -> void:
	var skill := ClassData.find_skill(&"warrior", String(ChaturSkillData.IDS[&"warrior"]))
	var rival := Rival.new()
	var mob := Mob.new()
	var share := float(SkillLadder.PVP[SkillLadder.CHATUR])
	check(is_equal_approx(SkillLadder.share_on(skill, rival), share) and is_equal_approx(SkillLadder.share_on(skill, mob), 1.0), "a player takes %.2f of it, a monster all" % share)
	check(is_equal_approx(SkillLadder.share_of(rival, skill), 1.0), "an AI hunter's cast on monsters is whole")
	rival.war_scale = 6.0
	check(is_equal_approx(SkillLadder.share_of(rival, skill), share), "an AI fighter's in a war is not")
	check(is_equal_approx(SkillLadder.share_on({}, rival), 1.0) and is_equal_approx(SkillLadder.share_on(ClassData.pool(&"warrior")[0], rival), 1.0), "ordinary skills and blows are whole on anyone")
	rival.free()
	mob.free()
