extends Node
## The class sets' bonus measured on the hero sheet (HeroStats.compute): for each tier
## (★50 / ★100 / ★150 / ★200 star sets, the ★200 ชุดประจำอาชีพ, the ★250 ชุดเซต, the
## ★350 ชุดมังกรฟ้า, the ★500 ชุดเทวาลัย with and without its wings) a Lv.100 hero at that star count wears the
## whole set (+10 where the forge raises it), its points spent as a player would
## (StatBuild.ai_attrs). Prints per class and tier the guild-war power
## (GuildWarData.power_of), the same times the crit average (1 + crit x (crit mult - 1)),
## and, when the set bonus can be switched off (SetBonus.enabled), how much of it the set
## bonus gives.
##   godot --headless --path . res://tests/tools/set_bonus_probe.tscn
const CLASSES := [&"warrior", &"mage", &"assassin", &"priest"]
const TIERS := ["s50", "s100", "s150", "s200", "divine", "s250", "s350", "s500", "s500w"]


func _ready() -> void:
	await get_tree().process_frame
	Game.set_process(false)
	var toggle: Variant = null
	for c in ProjectSettings.get_global_class_list():
		if String(c["class"]) == "SetBonus":
			toggle = load(String(c.path))
	for cls in CLASSES:
		for tier in TIERS:
			var profile := _profile(cls, tier)
			var st := HeroStats.compute(profile)
			var line := "%-9s %-6s power %8.0f  crit-power %8.0f  atk %6.0f def %5.0f hp %7d crit %.3f cdmg %.2f" % [cls, tier, GuildWarData.power_of(st), _cpower(st), float(st.atk), float(st.def), int(st.max_hp), float(st.crit), float(st.get("crit_dmg", 0.0))]
			if toggle != null:
				toggle.enabled = false
				var bare := HeroStats.compute(profile)
				toggle.enabled = true
				line += "  set bonus: power x%.3f crit-power x%.3f" % [GuildWarData.power_of(st) / GuildWarData.power_of(bare), _cpower(st) / _cpower(bare)]
			print("PROBE ", line)
	_world(toggle)
	get_tree().quit(0)


## The world players (every 4th) 3, 10, 25 and 60 days after the world's start: their
## guild-war power by star band, averaged, and with the set bonus switched off when it can be.
func _world(toggle: Variant) -> void:
	for days in [3.0, 10.0, 25.0, 60.0]:
		print("WORLD day %d" % int(days))
		_world_at(toggle, float(WorldPlayers.START_UNIX) + days * 86400.0)


func _world_at(toggle: Variant, t: float) -> void:
	var bands := {}
	for i in range(0, WorldPlayers.size(), 4):
		var m := WorldPlayers.member(i, t)
		var sheet := WorldPlayers.profile(m)
		var stars := int(sheet.paragon.level) if int(sheet.level) >= Game.MAX_LEVEL else -1
		var band := "Lv<100" if stars < 0 else ("★0-49" if stars < 50 else ("★50-199" if stars < 200 else ("★200-249" if stars < 250 else ("★250-349" if stars < 350 else ("★350-499" if stars < 500 else "★500")))))
		var p := GuildWarData.power_of(HeroStats.compute(sheet))
		var bare := p
		if toggle != null:
			toggle.enabled = false
			bare = GuildWarData.power_of(HeroStats.compute(sheet))
			toggle.enabled = true
		var b: Array = bands.get(band, [0, 0.0, 0.0])
		bands[band] = [int(b[0]) + 1, float(b[1]) + p, float(b[2]) + bare]
	for band in ["Lv<100", "★0-49", "★50-199", "★200-249", "★250-349", "★350-499", "★500"]:
		if bands.has(band):
			var b: Array = bands[band]
			print("WORLD %-9s n=%3d mean power %9.0f  (set bonus x%.3f)" % [band, int(b[0]), float(b[1]) / float(b[0]), float(b[1]) / float(b[2])])


static func _cpower(st: Dictionary) -> float:
	return GuildWarData.power_of(st) * (1.0 + float(st.crit) * (HeroStats.CRIT_DAMAGE - 1.0 + float(st.get("crit_dmg", 0.0))))


func _profile(cls: StringName, tier: String) -> Dictionary:
	Game.new_profile(cls, "Probe", FaceKit.default_look())
	var p: Dictionary = Game.profile.duplicate(true)
	p.level = Game.MAX_LEVEL
	var stars := {"s50": 50, "s100": 100, "s150": 150, "s200": 200, "divine": 200, "s250": 250, "s350": 350, "s500": 500, "s500w": 500}[tier] as int
	p.paragon = {"level": stars, "exp": 0}
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var equip := {}
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet"]:
		var item := {}
		match tier:
			"divine":
				item = DivineGearData.item(cls, slot, rng)
			"s250":
				item = SetGearData.item(String(cls), slot)
			"s350":
				item = Star350Gear.item(String(cls), slot)
			"s500", "s500w":
				item = Star500Gear.item(String(cls), slot)
			_:
				item = StarProgression.item(cls, stars, slot, rng, StarProgression.GEAR_RARITY)
		if EnhanceFx.can_enhance(item):
			item["plus"] = 10
		equip[slot] = item
	if tier == "s500w":
		equip["wings"] = Star500Gear.item(String(cls), "wings")
	p.equip = equip
	p.attrs = StatBuild.ai_attrs(StatBuild.points_for(Game.MAX_LEVEL, stars), cls, 0, equip, "บุก")
	return p
