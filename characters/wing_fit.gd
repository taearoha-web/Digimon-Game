class_name WingFit
extends RefCounted

const BODY := [[0.0, 0.0, 31.0, -10.0], [6.0, 7.0, 18.0, 18.0]]

const KIND := {
	"warrior": [0.0, 0.0, 3.0, 11.0], "archer": [0.0, 0.0, 1.0, 10.0], "mage": [5.0, 5.0, 3.0, 12.0],
	"priest": [0.0, 0.0, 3.0, 9.0], "summoner": [0.0, 0.0, 3.0, 12.0], "lancer": [0.0, 0.0, 0.0, 8.0],
	"defender": [0.0, 0.0, 2.0, 8.0], "assassin": [0.0, 0.0, 3.0, 11.0], "bard": [18.0, 18.0, 1.0, 10.0],
	"gunslinger": [0.0, 0.0, 0.0, 0.0], "lunar": [3.0, 3.0, 3.0, 2.0],
	"mechanic": [1.0, -1.0, 1.0, -3.0],
	"parasol": [2.0, 2.0, 2.0, 0.0],
}
const FAMILIES := ["lv100", "star", "dragon", "heaven"]

const CHATUR := {
	"warrior": 7.0, "archer": 9.0, "mage": 12.0, "priest": 5.0, "summoner": 9.0, "lancer": 8.0,
	"defender": 8.0, "assassin": 10.0, "bard": 4.0, "gunslinger": 3.0, "lunar": 14.0, "mechanic": 9.0, "parasol": 13.0,
}

# The capes (Dark Lord, Muay Thai) hang down the back of the skirts: so much further back on
# each body [boys, girls], for the cloth to fall behind the skirt and not through it.
const CAPE := {
	"darklord": [[-7.0, -7.0, -7.0, -7.0], [-10.0, -22.0, -10.0, -10.0]],
	"muaythai": [[-10.0, -13.0, -10.0, -11.0], [-15.0, -25.0, -13.0, -14.0]],
}


static func shift_cm(look: Dictionary, cls: String, family: String) -> float:
	var g := clampi(int(look.get("gender", 0)), 0, 1)
	var cm: float = (BODY[g] as Array)[ChibiBodies.index(look)] if ChibiBodies.index(look) < (BODY[g] as Array).size() else 0.0
	var row: Variant = KIND.get(cls)
	var i := FAMILIES.find(family)
	if row is Array and i >= 0:
		cm += float(row[i])
	if family == "chatur":
		cm += float(CHATUR.get(cls, 0.0))
	var cape: Variant = CAPE.get(cls)
	if cape is Array and family != "legend":
		cm += float((cape[g] as Array)[clampi(ChibiBodies.index(look), 0, 3)])
	return cm


static func family_of(item: Dictionary) -> String:
	if LegendWings.is_item(item):
		return "legend"
	if ChaturGear.is_wings(item):
		return "chatur"
	if DragonGearData.is_wings(item):
		return "dragon"
	if Star500Gear.is_wings(item):
		return "heaven"
	return "star" if StarGearData.is_star(item) else "lv100"
