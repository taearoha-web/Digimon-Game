extends RefCounted
## Shared setup for integration tests that put a hero at Lv.N directly (no levelling):
## the skill books its level and job step reach are read (SkillBook: a line stage past
## SkillBook.FREE_LEVEL is cast only once its book is read and its stat need is met), and
## the stat points its skills and worn gear ask for are spent (StatBuild / SkillBook.need),
## the way a player would before casting.
##
##   const TestHero := preload("res://tests/integration/test_hero.gd")
##   TestHero.ready_skills()          # Game.profile
##   TestHero.ready_skills(profile)   # any profile dict


## Reads every book stage `profile`'s level and job step reach (star skills need none).
## Returns how many were added.
static func read_books(profile: Dictionary = {}) -> int:
	var p: Dictionary = profile if not profile.is_empty() else Game.profile
	var cls := StringName(String(p.get("class", "")))
	var tier := ClassData.tier_of(cls, int(p.get("adv", 0)))
	var level := int(p.get("level", 1))
	if not p.get("books") is Dictionary:
		p["books"] = {}
	var books: Dictionary = p["books"]
	var added := 0
	for s in SkillBook.stages(cls):
		if int(s.level) <= level and ClassData.skill_tier(s) <= tier and not books.has(String(s.id)):
			books[String(s.id)] = 1
			added += 1
	return added


## Spends the fewest stat points for every read book's need and every worn piece's need
## (as Game.attr_fill_for_gear does for gear), out of the free points first; a hero set to
## its level directly has none free, so the rest goes on top. Returns the points put in.
static func meet_needs(profile: Dictionary = {}) -> int:
	var p: Dictionary = profile if not profile.is_empty() else Game.profile
	var cls := String(p.get("class", ""))
	var adv := int(p.get("adv", 0))
	var want := {}
	var books: Dictionary = p.get("books", {}) if p.get("books") is Dictionary else {}
	for s in SkillBook.stages(cls):
		if books.has(String(s.id)):
			var n := SkillBook.need(s, cls, adv)
			if not n.is_empty():
				want[n.stat] = maxi(int(want.get(n.stat, 0)), int(n.points))
	var gear := StatBuild.missing_for(p)
	var spent := StatBuild.spent(p)
	for key in gear:
		want[key] = maxi(int(want.get(key, 0)), int(spent[key]) + int(gear[key]))
	if not p.get("attrs") is Dictionary:
		p["attrs"] = {"str": 0, "int": 0, "dex": 0, "vit": 0}
	var put := 0
	for key in want:
		var lack := int(want[key]) - int(spent.get(key, 0))
		if lack <= 0:
			continue
		p["attrs"][key] = int((p["attrs"] as Dictionary).get(key, 0)) + lack
		p["points"] = maxi(0, int(p.get("points", 0)) - lack)
		put += lack
	return put


## Both: the books read, their (and the gear's) stat needs met.
static func ready_skills(profile: Dictionary = {}) -> void:
	read_books(profile)
	meet_needs(profile)
