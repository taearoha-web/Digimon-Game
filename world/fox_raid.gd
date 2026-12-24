class_name FoxRaid
extends Node
## Runs the nine-tailed fox in its map (FoxShrineData): its hours, the fight, the prizes.

var zone: Zone
var mob: Mob
var window := -1


## The node of a zone flagged "fox_raid" (made when missing), null elsewhere.
static func attach(p_zone: Zone) -> FoxRaid:
	if p_zone == null or not bool(p_zone.data.get("fox_raid", false)):
		return null
	var old := of(p_zone)
	if old != null:
		return old
	var node := FoxRaid.new()
	node.name = "FoxRaid"
	node.zone = p_zone
	p_zone.add_child(node)
	return node


static func of(p_zone: Node) -> FoxRaid:
	if p_zone == null or not is_instance_valid(p_zone):
		return null
	return p_zone.get_node_or_null("FoxRaid") as FoxRaid


## EntitySync: this game took the zone over with the fox alive.
func adopt(p_mob: Mob) -> void:
	mob = p_mob


## The fox (or its mirror) fell.
func died(_mob: Mob) -> void:
	mob = null
