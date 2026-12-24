class_name FoxLoot
extends RefCounted
## The prizes of the nine-tailed fox (FoxShrineData, paid by FoxRaid once a window to every
## one who fought it).

## The fox mount's material (MountData "nine_tail_fox"), certain for everyone who helped.
const ORB := "fox_orb"


static func drop_text() -> String:
	return "ลูกแก้วจิ้งจอก · เพชรม่วง · เพชรชมพู · เพชรชาออส"


## What one fighter gets. `rank`: 1 = dealt the most, 0 = not in the first three; `stars`: its stars.
## {items: Array of items (ItemData), gold: int, ep: int}.
static func rewards(_cls: StringName, _stars: int, _rank: int, _roll: RandomNumberGenerator) -> Dictionary:
	return {"items": [], "gold": 0, "ep": 0}
