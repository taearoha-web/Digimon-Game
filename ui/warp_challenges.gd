class_name WarpChallenges
extends RefCounted
## "ท้าทายพิเศษ" on the world map's page (WarpScreen): the places outside the travel order.
## The shrine and the maze are warped to; the rest are entered from their keeper in the town.
## Every word is read off the place's own data, so the card never tells another story than
## the keeper does.

## The tiles' pictures in one sheet, ORDER's places row by row (tests/tools/world_map_tiles.py).
const SHEET := "res://assets/ui/world_map/challenges.webp"
const TILE := Vector2(384, 216)
const ACROSS := 3
const ORDER: Array[StringName] = [&"fox_shrine", &"maze_war", &"raid", &"dragon_tomb", &"tower", &"celestial_trial", &"pvp"]


## The card of every place for the hero now: {id, name, place (TownGuide's, "" warps there),
## need, problem ("" when it opens to the hero), runs, state, gives [lines]}.
static func all(t: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for id in ORDER:
		out.append(one(id, t))
	return out


static func one(id: StringName, t: float) -> Dictionary:
	var level := int(Game.profile.get("level", 1))
	var stars := int(Game.paragon().level)
	match id:
		&"fox_shrine":
			return {"id": id, "name": FoxShrineData.TITLE, "place": "", "need": "ต้อง Lv.100 ★%d" % FoxShrineData.ENTRY_STAR, "problem": ZoneData.access_reason(id, level, stars),
				"runs": "ตื่นทุก %d ชั่วโมง ครั้งละ %d นาที" % [FoxShrineData.PERIOD / 3600, FoxShrineData.LENGTH / 60], "state": FoxShrineData.state_text(t),
				"gives": ["บอสโลกที่ทุกคนรุมปราบด้วยกัน", FoxLoot.drop_text()]}
		&"maze_war":
			return {"id": id, "name": MazeWar.TITLE, "place": "", "need": "ต้อง Lv.%d" % MazeWar.MIN_LEVEL, "problem": ZoneData.access_reason(id, level, stars),
				"runs": "เปิดตลอดเวลา", "state": "นับคิลตัดรอบทุกวันจันทร์",
				"gives": ["ทุกคนข้างในเป็นศัตรู มีที่หลบภัย %d แห่ง" % MazeLayout.safe_count(), "ที่ 1 ของสัปดาห์ได้ยศ %s กับชุดเทพราชันหนึ่งในใต้หล้าหนึ่งสัปดาห์" % MazeCrown.TITLE_NAME]}
		&"raid":
			var goods := _goods("res://data/raid_data.gd", [level, stars, RaidData.first_chest_ready()], level, stars)
			return {"id": id, "name": RaidData.TITLE.get_slice(" · ", 1), "place": "raid", "need": "ต้อง Lv.%d · ปาร์ตี้ %d คนขึ้นไป" % [RaidData.MIN_LEVEL, RaidData.MIN_PARTY],
				"problem": "" if level >= RaidData.MIN_LEVEL else "ต้องเลเวล %d" % RaidData.MIN_LEVEL, "runs": RaidData.runs_text(), "state": "รอบแรกของวันได้มากที่สุด" if RaidData.first_chest_ready() else "",
				"gives": ["ดันเจี้ยนปาร์ตี้ %d ชั้น บอส%s" % [RaidData.FLOORS, RaidData.BOSS_NAME], "เหรียญ EXP และ " + (goods if goods != "" else "เพชรสำหรับตีบวก")]}
		&"dragon_tomb":
			var goods := _goods("res://data/dungeon_data.gd", [level, stars], level, stars)
			return {"id": id, "name": DungeonData.SHORT, "place": "dungeon", "need": "ต้อง Lv.%d ★%d · ปาร์ตี้ %d คนพอดี" % [DungeonData.MIN_LEVEL, DungeonData.MIN_STARS, DungeonData.PARTY_SIZE],
				"problem": "" if level >= DungeonData.MIN_LEVEL and stars >= DungeonData.MIN_STARS else "ต้อง Lv.%d ★%d" % [DungeonData.MIN_LEVEL, DungeonData.MIN_STARS], "runs": DungeonData.runs_text(),
				"state": "ครั้งแรกของสัปดาห์ได้เกล็ด %d ชิ้น" % DungeonData.FIRST_WEEK_SCALES if DungeonData.first_of_week_ready() else "",
				"gives": ["%s %d-%d ชิ้น แลกแหวนและสร้อยมังกรกับผู้เฝ้า" % [ItemData.JEWELS[DungeonData.SCALE].name, DungeonData.SCALE_MIN, DungeonData.SCALE_MAX], "เหรียญ EXP และ " + (goods if goods != "" else "เพชรสำหรับตีบวก")]}
		&"tower":
			var best := int(Game.tower().best)
			return {"id": id, "name": "หอคอยห้วงวิบัติ", "place": "tower", "need": "ต้อง Lv.%d" % TowerData.MIN_LEVEL, "problem": "" if level >= TowerData.MIN_LEVEL else "ต้องเลเวล %d" % TowerData.MIN_LEVEL,
				"runs": "ไม่จำกัดรอบ", "state": "ชั้นสูงสุดของคุณ %d" % best if best > 0 else "",
				"gives": ["ไต่ไม่รู้จบ ทุก %d ชั้นเจอบอส" % TowerData.CHECKPOINT_EVERY, "เหรียญ EXP ผลึกห้วงวิบัติ อุปกรณ์ Lv.100 และปีก"]}
		&"celestial_trial":
			var step := AscensionData.step()
			return {"id": id, "name": AscensionData.TITLE, "place": "sage", "need": "ต้องขั้นเทพเจ้า ★%d" % JobData.ASCEND_STARS, "problem": "" if step == AscensionData.DONE else AscensionData.start_problem(),
				"runs": "ผ่านแล้ว" if step == AscensionData.DONE else "แพ้แล้วลองใหม่ได้เสมอ", "state": AscensionData.objective_text() if step > 0 and step < AscensionData.DONE else "",
				"gives": ["เปลี่ยนอาชีพขั้นที่ 6 พร้อมสกิลใหม่ 2 ท่า", "แต้มสกิล %d แต้ม และเหรียญ %s" % [JobData.ASCEND_SKILL_POINTS, PlayerStall.thousands(AscensionData.REWARD_GOLD)]]}
		_:
			return {"id": &"pvp", "name": "โคลีเซียม", "place": "pvp", "need": "ต้อง Lv.%d" % PvpData.MIN_LEVEL, "problem": "" if level >= PvpData.MIN_LEVEL else "ต้องเลเวล %d" % PvpData.MIN_LEVEL,
				"runs": "ไม่จำกัดรอบ", "state": "แรงก์ของคุณ %s" % PvpData.rank_name(int(Game.pvp().rp)) if level >= PvpData.MIN_LEVEL else "",
				"gives": ["ดวลตัวต่อตัวไต่แรงก์ คู่ต่อสู้ Lv.100 ★200", "เหรียญ EXP และแต้มแรงก์ ขึ้นลีกใหม่ได้เหรียญก้อนใหญ่กับอุปกรณ์"]}


## The run's goods in the dungeons' own words (DungeonPay), "" in a build without them.
static func _goods(path: String, args: Array, level: int, stars: int) -> String:
	const PAY := "res://data/dungeon_pay.gd"
	if not ResourceLoader.exists(PAY):
		return ""
	var of := load(path) as Script
	if not of.get_script_method_list().any(func(m: Dictionary) -> bool: return m.name == "goods_for"):
		return ""
	return String((load(PAY) as Script).call("goods_text", of.callv("goods_for", args), level, stars))


static func picture(sheet: Texture2D, id: StringName) -> AtlasTexture:
	var k := ORDER.find(id)
	var out := AtlasTexture.new()
	out.atlas = sheet
	out.region = Rect2(Vector2(k % ACROSS, k / ACROSS) * TILE, TILE)
	return out
