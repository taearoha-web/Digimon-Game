extends Node
func _ready() -> void:
	for slot in ["ring", "amulet", "weapon"]:
		print(slot, " top200 ", StarProgression.top_stats(slot))
		print(slot, " gen ", ItemData.tiered_stats(slot, ItemData.MAX_GEAR_LEVEL, 4, DivineGearData.MYTHIC_LINES, 1.0))
		print(slot, " set ", SetGearData.stats_for("warrior", slot))
		for t in StarProgression.TIERS:
			print("  ", t, " ", StarProgression.tier_stats(slot, t, 0.98), " m ", StarProgression.tier_stats(slot, t, 1.06))
	get_tree().quit()
