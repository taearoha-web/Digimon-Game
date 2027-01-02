class_name SkillLadder
extends RefCounted
## The strength of every star skill that strikes, class by class, in one place (the owner's
## rule, 25 Dec 2026): the later a skill comes and the longer its cooldown, the harder it hits.
##   strongest skill of the lines < ★50 < ★100 < ★150 (5 s) < ★200 (48 s) < ★300 (60 s)
##   < the ★500 ultimate (90 s) < the skill of the full Chatur set (120 s, the strongest)
## ★50-★150 are measured against the skills of their own shape (a single-target one against
## single-target ones, an area one against area ones); from ★200 on each beats every skill
## before it on one foe and on a pack alike. The numbers are the TOTAL multiplier of a cast,
## as the skill page shows them (x SkillRank.SKILL_POWER), set by the real damage of a cast
## (tests/tools/skill_power_probe.tscn), since skills of one multiplier do not all land the
## same: the Defender's ult adds its DEF, the Assassin's pierces armour, the Muay Thai's
## spends its combo. tests/integration/skill_ladder_test checks the order.

## ★50 / ★100 / ★150, the ones that strike (0 = a buff there).
const LOW := {
	&"warrior": [15.2, 35.7, 0.0], &"archer": [25.0, 38.0, 0.0], &"mage": [34.0, 23.5, 27.0],
	&"priest": [48.0, 0.0, 0.0], &"summoner": [15.6, 25.5, 0.0], &"lancer": [20.0, 34.0, 0.0],
	&"defender": [16.0, 19.0, 0.0], &"assassin": [15.0, 28.0, 0.0], &"darklord": [8.0, 35.7, 0.0],
	&"bard": [11.0, 27.9, 0.0], &"muaythai": [12.0, 20.2, 0.0], &"gunslinger": [16.0, 26.0, 0.0],
	&"lunar": [22.0, 30.0, 0.0], &"mechanic": [11.5, 32.0, 0.0], &"parasol": [16.0, 30.0, 0.0],
}
## ★200, ★300, the ★500 ultimate, the Chatur skill. The Summoner's ★200 is a summon (blow by
## blow for its two minutes); the Muay Thai's ★300 is a form of 20 s that also triples its
## normal attacks (ThotsakanForm), which this number leaves out: its ★500 and Chatur steps
## are set over the two together.
const GREAT := {
	&"warrior": [44.0, 54.0, 80.0, 102.0], &"archer": [62.0, 79.0, 90.0, 110.0], &"mage": [40.0, 52.0, 68.0, 88.0],
	&"priest": [56.0, 70.0, 92.0, 118.0], &"summoner": [20.0, 67.0, 104.0, 124.0], &"lancer": [44.0, 56.0, 80.0, 104.0],
	&"defender": [42.0, 66.0, 76.0, 120.0], &"assassin": [40.0, 48.0, 62.0, 134.0], &"darklord": [44.0, 54.0, 72.0, 94.0],
	&"bard": [40.0, 50.0, 68.0, 90.0], &"muaythai": [32.0, 38.0, 100.0, 156.0], &"gunslinger": [38.0, 46.0, 104.0, 122.0],
	&"lunar": [42.0, 52.0, 84.0, 110.0], &"mechanic": [44.0, 64.0, 96.0, 126.0], &"parasol": [50.0, 57.0, 90.0, 116.0],
}
## What of it lands on another player (★200, ★300, ★500, Chatur): the ladder rises there
## too, but one cast never fells a fighter of equal gear from full HP.
const PVP := [1.0, 0.9, 0.8, 0.75]
## The Muay Thai's own: its combo comes on top (MuayThai.finisher).
const PVP_OWN := {&"muaythai": [1.0, 0.9, 0.5, 0.5]}
## The skill's own key for that share, when below 1.
const PVP_KEY := "pvp"

enum { SKY, GOD, ULT, CHATUR }


## The multiplier of the class's star skill unlocked at [param star] (★50-★300).
static func star(cls: StringName, star: int) -> float:
	return float(LOW[cls][star / 50 - 1]) if star < 200 else great(cls, SKY if star < 300 else GOD)


static func great(cls: StringName, step: int) -> float:
	return float(GREAT[cls][step])


static func pvp(cls: StringName, step: int) -> float:
	return float(PVP_OWN.get(cls, PVP)[step])


## The share of [param skill]'s blows that lands on [param foe]: PVP_KEY on another player.
static func share_on(skill: Dictionary, foe: Node) -> float:
	return float(skill[PVP_KEY]) if skill.has(PVP_KEY) and (foe is Rival or foe is PvpProxy) else 1.0


## The same for an AI fighter's cast: whoever it strikes in a war or a duel is a player.
static func share_of(rival: Rival, skill: Dictionary) -> float:
	return float(skill.get(PVP_KEY, 1.0)) if rival.war_scale > 1.0 else 1.0
