extends Node
## MonsterData.GEM_SHARE probe: time to kill / hits to fall of the world players at each
## stage against the band they fight, next to the gem era's (OLD). TTK in "ATK-seconds":
## monster HP over one ATK x crit x mitigation per second (a fixed rotation, so only ratios
## between runs matter). "raw" is with GEM_SHARE divided out; "need" is the GEM_SHARE row
## that would land the band exactly on OLD (HP and attack scale linearly).
## Run: Godot --headless --path . res://tests/tools/gem_share_probe.tscn
const STAGES := [
	# tag, lv lo, lv hi, star lo, star hi, zone, monster level
	["Lv10", 8, 12, -1, -1, &"dark_forest", 10], ["Lv20", 18, 22, -1, -1, &"desert", 20],
	["Lv40", 37, 43, -1, -1, &"volcano", 40], ["Lv60", 57, 63, -1, -1, &"swamp", 60],
	["Lv80", 77, 83, -1, -1, &"sky", 80], ["Lv100*0", 100, 100, 0, 10, &"void", 100],
	["*50", 100, 100, 40, 60, &"crystal_valley", 116], ["*150", 100, 100, 140, 160, &"eclipse_realm", 140],
	["*250", 100, 100, 240, 260, &"lotus_sanctum", 195], ["*300", 100, 100, 295, 305, &"sky_dragon_isle", 220],
	["*400", 100, 100, 380, 420, &"heaven_realm", 255], ["*500", 100, 100, 470, 500, &"heaven_realm", 270],
]

## Gem era (commit 344e10c): mob TTK, hits-to-fall, boss TTK, boss hits-to-fall.
const OLD := {
	"Lv10": [6.13, 13.7, 49.1, 6.98], "Lv20": [6.18, 20.1, 42.4, 11.20], "Lv40": [7.12, 25.9, 52.0, 14.32],
	"Lv60": [7.36, 33.2, 93.0, 18.03], "Lv80": [8.53, 25.5, 166.6, 11.96], "Lv100*0": [16.52, 50.7, 601.5, 27.15],
	"*50": [62.45, 40.3, 1689.8, 24.73], "*150": [46.29, 116.1, 1399.9, 65.35], "*250": [32.57, 144.1, 1172.5, 98.17],
	"*300": [79.13, 47.0, 3800.6, 21.14], "*400": [65.33, 43.5, 3466.1, 19.10], "*500": [35.85, 112.3, 1657.8, 51.83],
}

func _t(day: float) -> float:
	return float(WorldPlayers.START_UNIX) + day * 86400.0

func _crit(s: Dictionary) -> float:
	return 1.0 + float(s.crit) * (HeroStats.CRIT_DAMAGE - 1.0 + float(s.get("crit_dmg", 0.0)))

func _share(level: int) -> Vector2:
	var map := (MonsterData as Script).get_script_constant_map()
	if not map.has("GEM_SHARE"):
		return Vector2.ONE
	var rows: Array = map.GEM_SHARE
	var last: Array = rows[rows.size() - 1]
	if level >= int(last[0]):
		return Vector2(float(last[1]), float(last[2]))
	for k in range(1, rows.size()):
		var hi: Array = rows[k]
		if level <= int(hi[0]):
			var lo: Array = rows[k - 1]
			var f := clampf(float(level - int(lo[0])) / float(int(hi[0]) - int(lo[0])), 0.0, 1.0)
			return Vector2(lerpf(float(lo[1]), float(hi[1]), f), lerpf(float(lo[2]), float(hi[2]), f))
	return Vector2.ONE

## Average camp monster and the boss of `zone` at `level`: {hp, atk, def, bhp, batk, bdef}.
func _band(zone: StringName, level: int) -> Dictionary:
	ZoneData.ensure()
	var z: Dictionary = ZoneData.ZONES[zone]
	var hp := 0.0
	var atk := 0.0
	var df := 0.0
	var n := 0
	for camp in z.get("camps", []):
		for mid in camp.monsters:
			if bool(MonsterData.get_monster(mid).get("boss", false)):
				continue
			var s := MonsterData.stats_for(mid, level)
			hp += float(s.hp); atk += float(s.atk); df += float(s.def); n += 1
	var b := MonsterData.stats_for(z.boss.monster, int(z.boss.level))
	return {"hp": hp / n, "atk": atk / n, "def": df / n, "bhp": float(b.hp), "batk": float(b.atk), "bdef": float(b.def), "blv": int(z.boss.level)}

func _ready() -> void:
	WorldPlayers.persist = false
	WorldPlayers.clear_bonus()
	WorldGear.clear()
	Game.new_profile(&"warrior", "Probe")
	var acc := {}
	var days := [0.05, 0.1, 0.2, 0.35, 0.5, 0.75, 1.0, 1.5, 2.0, 3.0, 4.0, 5.0, 7.0, 10.0, 14.0, 20.0, 30.0, 45.0, 60.0]
	var bands := {}
	for s in STAGES:
		bands[s[0]] = _band(s[5], int(s[6]))
	for day in days:
		var t := _t(day)
		for i in WorldPlayers.size():
			if t < WorldPlayers.joined_at(i):
				continue
			var m := WorldPlayers.member(i, t)
			var lv := int(m.level)
			var st := int(m.stars)
			for s in STAGES:
				if not (lv >= int(s[1]) and lv <= int(s[2]) and (int(s[3]) < 0 and lv < 100 or int(s[3]) >= 0 and st >= int(s[3]) and st <= int(s[4]))):
					continue
				var w := HeroStats.compute(WorldPlayers.profile(m))
				var b: Dictionary = bands[s[0]]
				var dmg := float(w.atk) * _crit(w)
				var a: Dictionary = acc.get(s[0], {"n": 0, "ttk": 0.0, "fall": 0.0, "bttk": 0.0, "bfall": 0.0})
				a.n += 1
				a.ttk += b.hp / HeroStats.mitigate(dmg, b.def)
				a.fall += float(w.max_hp) / HeroStats.mitigate(b.atk, float(w.def))
				a.bttk += b.bhp / HeroStats.mitigate(dmg, b.bdef)
				a.bfall += float(w.max_hp) / HeroStats.mitigate(b.batk, float(w.def))
				acc[s[0]] = a
				break
	for s in STAGES:
		var tag := String(s[0])
		if not acc.has(tag):
			print("%-8s no players" % tag)
			continue
		var a: Dictionary = acc[tag]
		var n := float(a.n)
		var g := _share(int(s[6]))
		var gb := _share(int((bands[s[0]] as Dictionary).blv))
		print("%-8s n=%4d mobLv %d share x%.3f/x%.3f | mob TTK %.2f (raw %.2f) hits-to-fall %.1f (raw %.1f) | boss Lv%d TTK %.1f (raw %.1f) hits-to-fall %.2f (raw %.2f)" % [tag, a.n, int(s[6]), g.x, g.y, a.ttk / n, a.ttk / n * g.x, a.fall / n, a.fall / n / g.y, int(bands[s[0]].blv), a.bttk / n, a.bttk / n * gb.x, a.bfall / n, a.bfall / n / gb.y])
		var o: Array = OLD[tag]
		var r := [a.ttk / n / o[0], a.fall / n / o[1], a.bttk / n / o[2], a.bfall / n / o[3]]
		print("   vs old: mob TTK %+.1f%% fall %+.1f%% | boss TTK %+.1f%% fall %+.1f%% || need mobLv%d x%.3f/x%.3f bossLv%d x%.3f/x%.3f" % [
			(r[0] - 1) * 100, (r[1] - 1) * 100, (r[2] - 1) * 100, (r[3] - 1) * 100,
			int(s[6]), g.x * r[0], g.y / r[1], int(bands[s[0]].blv), gb.x * r[2], gb.y / r[3]])
	get_tree().quit(0)
