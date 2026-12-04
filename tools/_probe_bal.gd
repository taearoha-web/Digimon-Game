extends SceneTree
func _init() -> void:
	await process_frame
	var t = load("res://tests/integration/stat_build_test.gd")
	var rng := RandomNumberGenerator.new()
	for tier in [[300, 200], [500, GuildWarData.DIVINE]]:
		for cls in ClassData.IDS:
			rng.seed = 11
			var base := GuildWarData.make_fighter(cls, int(tier[1]), "x", rng)
			var line := "%s ★%d" % [cls, tier[0]]
			var ps := []
			for style in StatBuild.STYLE_ORDER:
				var p: Dictionary = base.profile.duplicate(true)
				p["paragon"] = {"level": int(tier[0])}.merged(StarTree.auto_all(int(tier[0]), style, cls))
				p["attrs"] = StatBuild.ai_attrs(StatBuild.points_for(100, int(tier[0])), cls, int(p.adv), p.equip, style)
				var pw: float = t.power(HeroStats.compute(p), p)
				ps.append(pw)
				line += " %s %.0fk %s" % [style, pw / 1000.0, p.attrs]
			line += " ratio %.2f" % (ps.max() / ps.min())
			print("%s ★%d ratio %.2f %s" % [cls, tier[0], ps.max() / ps.min(), ps.map(func(x): return int(x/1000))])
	quit()
