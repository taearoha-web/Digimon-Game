extends Node
## Prints what a run of the raid and of the dragon tomb pays against hunting the map that suits
## the hero for the same minutes (HuntWorth), stage by stage.
##   godot --headless --path . res://tests/tools/dungeon_worth.tscn

const STAGES := [[30, 0], [60, 0], [95, 0], [100, 20], [100, 100], [100, 180], [100, 199], [100, 200], [100, 220], [100, 249], [100, 250], [100, 270], [100, 299], [100, 300], [100, 320], [100, 380], [100, 450], [100, 499], [100, 500]]
const MINUTES := 6.0


func _ready() -> void:
	Game.set_process(false)
	WorldEvents.festival_enabled = false
	Game.new_profile(&"warrior", "Worth", {"gender": 0})
	for s in STAGES:
		Game.profile.level = s[0]
		Game.paragon()["level"] = s[1]
		var h := HuntWorth.hunt(s[0], s[1], MINUTES)
		var line := "Lv.%d ★%d %s hunt %.0f kills gold %.0f exp %.0f | " % [s[0], s[1], h.zone, h.kills, h.gold, h.exp]
		for what in ["raid", "tomb"]:
			for first in [true, false]:
				if what == "tomb" and s[1] < DungeonData.MIN_STARS:
					continue
				var g := 0.0
				var e := 0.0
				for k in 60:
					var rng := RandomNumberGenerator.new()
					rng.seed = k
					var paid: Dictionary = RaidData.rewards(s[0], s[1], first, rng) if what == "raid" else DungeonData.rewards(s[0], s[1], first, rng)
					g += HuntWorth.pay(paid) / 60.0
					e += float(paid.exp) / 60.0
				line += "%s%d x%.2f exp x%.2f  " % [what, 1 if first else 2, g / h.gold, e / h.exp]
		print(line)
		print("      ", h.count)
	get_tree().quit()
