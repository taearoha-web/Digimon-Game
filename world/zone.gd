class_name Zone
extends Node3D
## One playable area: the village or a hunting field. Builds the scenery,
## the hero and camera, portals, NPCs (village) or monster spawning and loot
## (fields). The persistent HUD (in Main) talks to it through signals.

signal travel_requested(zone_id: StringName)
signal interact_changed(label: String)
signal npc_interact(role: String)
signal hero_died()
signal banner_requested(text: String)
## While a staged zone builds behind the fade: how far along (0..1) and what it is doing
## (Main shows it on the loading screen instead of a plain black one).
signal load_progress(share: float, text: String)
## A ranked duel ended (result: see Game.pvp_finish).
signal pvp_finished(result: Dictionary)
signal guildwar_finished(result: Dictionary)
## A Void Tower climb ended.
signal tower_finished(result: Dictionary)
## A party raid entry ended (RaidRun result).
signal raid_finished(result: Dictionary)
## The chapter 2 throne stage (StoryStage) was won, and the queen's lines in it.
signal story_stage_finished(result: Dictionary)
signal story_speech(speaker: String, text: String)
## A mechanics dungeon entry ended (DragonRun result).
signal dungeon_finished(result: Dictionary)

const FIELD_RADIUS := 52.0
## The hunting fields (Lv.1 meadow to the Lv.100 void) are wider, with their outer camps
## (ZoneData.OUTER_CAMPS); the tower and the arena keep FIELD_RADIUS.
const HUNT_RADIUS := 74.0
const TOWN_RADIUS := JapanVillage.RADIUS
const SAFE_START_RADIUS := 14.0
const SPAWN_INTERVAL := 1.6
const DROP_RATE_GEAR := 0.14
const DROP_RATE_POTION := 0.3
## Chance that the Lv.100 boss drops a pair of wings (it respawns 1 minute after dying).
const WING_DROP_RATE := 0.35

var zone_id: StringName = &"meadow"
## The zone the online server hears (Online.current_zone, EntitySync), when it is not
## zone_id: a league round's war is fought in its round's room (GuildLeague.war_room).
var online_id: StringName = &""
var data: Dictionary = {}
var is_town := false
## A guild hall (GuildHallData): safe like the village, built by GuildHall, with the
## guild's mates, the steward and the training dummy (the only "monster", never a fight).
var is_hall := false
var is_pvp := false
var gw_match: GuildWarMatch
var is_tower := false
var tower_run: TowerRun
var tower_start_floor := 1
## The party raid (RaidData) running here; its zone is tower-like (no world players).
var raid_run: RaidRun
## The chapter 2 finale stage (StoryChapter2.STAGE_ID), null elsewhere.
var story_stage: StoryStage
## A fixed seed for the raid's rolls (tests); 0 picks a new one.
var raid_seed := 0
## The mechanics dungeon (DungeonData) running here; tower-like too (no world players).
var dungeon_run: DragonRun
var pvp_match: PvpMatch
## เขาวงกตหนึ่งในใต้หล้า (MazeWar): the live free-for-all, null elsewhere.
var maze_match: MazeMatch
var is_maze := false
var hero: Hero
## The hero's pet (PetData), when it has one and pets come along here (PetData.allowed_in).
var pet: Pet
## The village's pet pen (PetPen), null elsewhere.
var pet_pen: PetPen
## Everyone else's pets here (PetCrowd: AI players' and online players'), null where no
## pets come (PetData.allowed_in).
var pet_crowd: PetCrowd
var camera_rig: ThirdPersonCamera
var rng := RandomNumberGenerator.new()
var _event_rng := RandomNumberGenerator.new()
## The weekly rare collection's rolls (WeeklyCollect), apart from the zone's other dice.
var _weekly_rng := RandomNumberGenerator.new()
## The Loy Krathong festival's rolls (LoyKrathong: materials, the Naga's drops).
var _loyk_rng := RandomNumberGenerator.new()
## The skill books' rolls (SkillBook.drop_for), apart from the zone's other dice.
var _book_rng := RandomNumberGenerator.new()
## พญานาค of the Loy Krathong night (LoyKrathong.naga_now) while it lives here.
var _naga: Mob
var portals: Array[Dictionary] = []
var npcs: Array[Npc] = []
var companions: Array[Companion] = []
## Playable radius of this field (see HUNT_RADIUS).
var field_radius := FIELD_RADIUS
## The world players online here (see WorldPresence); none in duels, the tower or the arena.
var presence: WorldPresence
var current_interact: Dictionary = {}

## Ambient life per weather preset: layers of untracked CPUParticles3D that
## follow the hero and never draw from the combat VFX budget. Keys: amount (x
## particle_scale), life, size (float or Vector2), color, add (additive), dir,
## spread, speed [min, max], gravity, y (emitter height), box (half extents),
## scale [min, max], pulse (flicker over the lifetime), ring (ring texture),
## upright (streaks stay vertical).
const WEATHER := {
	&"snow": [{"amount": 110, "life": 7.0, "size": 0.16, "color": Color(1, 1, 1, 0.7), "dir": Vector3(0.15, -1, 0.05), "spread": 12.0, "speed": [1.6, 2.6], "y": 14.0}],
	&"fox_shrine": [{"amount": 40, "life": 7.0, "size": Vector2(0.17, 0.12), "color": Color("ff9a5a"), "dir": Vector3(0.5, -1, 0.2), "spread": 30.0, "speed": [0.6, 1.3], "gravity": Vector3(0.3, -0.2, 0.1), "y": 10.0, "scale": [0.6, 1.0]},
		{"amount": 30, "life": 7.0, "size": 0.16, "color": Color(0.5, 0.85, 1.0, 0.7), "add": true, "dir": Vector3(0, 0.6, 0), "spread": 60.0, "speed": [0.2, 0.7], "y": 1.0, "box": Vector3(26, 0.8, 26), "pulse": true}],
	&"underworld": [{"amount": 54, "life": 5.0, "size": 0.13, "color": Color(1.0, 0.55, 0.25, 0.8), "add": true, "dir": Vector3(0.1, 1, 0.05), "spread": 22.0, "speed": [0.8, 2.4], "y": 0.4},
		{"amount": 46, "life": 7.0, "size": 0.1, "color": Color(0.72, 0.66, 0.7, 0.55), "dir": Vector3(0.2, -1, 0.1), "spread": 14.0, "speed": [0.7, 1.4], "y": 12.0}],
	&"embers": [{"amount": 48, "life": 4.5, "size": 0.12, "color": Color(1.0, 0.72, 0.45, 0.7), "add": true, "dir": Vector3(0.1, 1, 0.1), "spread": 20.0, "speed": [0.8, 2.2], "y": 0.4}],
	&"petals": [
		{"amount": 42, "life": 6.5, "size": Vector2(0.16, 0.11), "color": Color("ffc8da"), "dir": Vector3(0.5, -1, 0.2), "spread": 30.0, "speed": [0.5, 1.1], "gravity": Vector3(0.3, -0.2, 0.1), "y": 9.0, "scale": [0.6, 1.0]},
		{"amount": 36, "life": 8.0, "size": 0.07, "color": Color(1.0, 0.95, 0.7, 0.6), "add": true, "dir": Vector3(0.3, 0.1, 0.1), "spread": 60.0, "speed": [0.2, 0.6], "y": 1.5, "box": Vector3(26, 1.2, 26), "pulse": true},
	],
	&"fireflies": [{"amount": 46, "life": 6.0, "size": 0.12, "color": Color(0.75, 1.0, 0.5, 0.9), "add": true, "dir": Vector3(0, 0.2, 0), "spread": 80.0, "speed": [0.2, 0.5], "y": 1.2, "box": Vector3(26, 1.0, 26), "pulse": true}],
	&"sand": [{"amount": 64, "life": 5.0, "size": Vector2(0.22, 0.08), "color": Color(0.9, 0.8, 0.6, 0.45), "dir": Vector3(1, 0.05, 0.2), "spread": 10.0, "speed": [3.0, 5.0], "y": 0.8, "box": Vector3(26, 1.0, 26), "scale": [0.6, 1.6]}],
	&"rain": [{"amount": 170, "life": 1.3, "size": Vector2(0.04, 0.55), "color": Color(0.8, 0.9, 1.0, 0.5), "dir": Vector3(0.25, -1, 0.05), "spread": 3.0, "speed": [16.0, 20.0], "y": 16.0, "upright": true}],
	&"wisps": [{"amount": 30, "life": 7.0, "size": 0.26, "color": Color(0.6, 0.8, 1.0, 0.5), "add": true, "dir": Vector3(0, 0.3, 0), "spread": 70.0, "speed": [0.2, 0.5], "y": 1.0, "box": Vector3(26, 0.8, 26), "pulse": true}],
	&"brimstone": [
		{"amount": 44, "life": 4.5, "size": 0.12, "color": Color(1.0, 0.5, 0.4, 0.7), "add": true, "dir": Vector3(0.1, 1, 0.1), "spread": 20.0, "speed": [0.8, 2.2], "y": 0.4},
		{"amount": 20, "life": 7.0, "size": 0.3, "color": Color(1.0, 0.35, 0.4, 0.45), "add": true, "dir": Vector3(0, 0.3, 0), "spread": 70.0, "speed": [0.2, 0.5], "y": 1.0, "box": Vector3(26, 0.8, 26), "pulse": true},
	],
	&"runes": [
		{"amount": 30, "life": 7.0, "size": 0.34, "color": Color(0.7, 0.55, 1.0, 0.7), "add": true, "dir": Vector3(0, 1, 0), "spread": 15.0, "speed": [0.3, 0.7], "y": 0.6, "box": Vector3(26, 0.5, 26), "ring": true, "pulse": true},
		{"amount": 36, "life": 4.5, "size": 0.1, "color": Color(0.77, 0.7, 1.0, 0.6), "add": true, "dir": Vector3(0.1, 1, 0.1), "spread": 20.0, "speed": [0.8, 2.2], "y": 0.4},
	],
	&"motes": [
		{"amount": 44, "life": 7.0, "size": 0.1, "color": Color(1.0, 0.9, 0.55, 0.8), "add": true, "dir": Vector3(0.2, 0.3, 0.1), "spread": 60.0, "speed": [0.2, 0.6], "y": 2.0, "box": Vector3(26, 1.5, 26), "pulse": true},
		{"amount": 18, "life": 9.0, "size": Vector2(0.12, 0.3), "color": Color(1.0, 1.0, 1.0, 0.9), "dir": Vector3(0.4, -1, 0.2), "spread": 35.0, "speed": [0.3, 0.7], "gravity": Vector3(0.4, -0.15, 0.2), "y": 10.0, "scale": [0.6, 1.0]},
	],
	# เกาะลอยฟ้าเทพมังกร: gold leaves on the high wind, streaks of wind, drifting light.
	&"windstream": [
		{"amount": 40, "life": 6.0, "size": Vector2(0.16, 0.11), "color": Color("ffd257"), "dir": Vector3(0.82, -0.35, 0.57), "spread": 26.0, "speed": [1.2, 2.4], "gravity": Vector3(0.5, -0.2, 0.35), "y": 7.0, "scale": [0.6, 1.1]},
		{"amount": 22, "life": 2.6, "size": Vector2(0.9, 0.035), "color": Color(1.0, 1.0, 1.0, 0.4), "dir": Vector3(0.82, 0.0, 0.57), "spread": 4.0, "speed": [7.0, 10.0], "y": 2.2, "box": Vector3(26, 2.0, 26), "scale": [0.6, 1.6]},
		{"amount": 30, "life": 8.0, "size": 0.08, "color": Color(1.0, 0.92, 0.6, 0.7), "add": true, "dir": Vector3(0.3, 0.2, 0.2), "spread": 60.0, "speed": [0.2, 0.6], "y": 1.6, "box": Vector3(26, 1.4, 26), "pulse": true},
	],
	# The drowned abyss: rising bubbles and drifting glow plankton.
	&"bubbles": [
		{"amount": 52, "life": 6.0, "size": 0.2, "color": Color(0.65, 0.95, 1.0, 0.6), "add": true, "dir": Vector3(0, 1, 0), "spread": 12.0, "speed": [0.7, 1.5], "y": 0.3, "box": Vector3(26, 0.5, 26), "ring": true, "scale": [0.5, 1.4]},
		{"amount": 34, "life": 8.0, "size": 0.09, "color": Color(0.4, 1.0, 0.85, 0.75), "add": true, "dir": Vector3(0.2, 0.2, 0.1), "spread": 70.0, "speed": [0.15, 0.45], "y": 2.0, "box": Vector3(26, 1.8, 26), "pulse": true},
	],
}

var _spawn_timer := 0.0
var _weather: Node3D
var _env: WorldEnvironment
var _ambient_base := 0.33
## Morning, day, evening and night on the world clock (DayNight), in the zones that follow it.
var day_night: DayNight
## Until when (engine msec) a storm flash owns the ambient light and fog (DayNight waits).
var _flash_until := 0
var _arena_wave := 0
var _arena_state := "wait"
var _arena_timer := 4.0
var _arena_mobs: Array[Mob] = []
var _camps: Array[Dictionary] = []
var _boss: Mob
## Seconds to the next look at the field boss's world state (BossWorld); 0 looks now.
var _boss_timer := 0.0
var _boss_spot := Vector3.ZERO
## When the field boss standing here came (world clock), and whether this zone has seen
## it down (its coming back is then told).
var _boss_since := 0.0
var _boss_seen_down := false
## The sign at the boss spot while the boss is down (who, when, when it is back).
var _boss_sign: Node3D
var _boss_sign_label: Label3D
var _boss_sign_in := 0.0
## The world boss of the day (WorldEvents), while its window is on in this field.
var _wboss: Mob
## The golden monster (WorldEvents.golden_now) of the running window, and that window.
var _golden: Mob
var _golden_window := -1
var _portal_hold := 0.0
## Seconds the portals still rest after the hero's arrival.
var _portal_rest := 0.0
var _interact_timer := 0.0
var _start := Vector3.ZERO
var _kills := 0
## Shared combat with the online party (EntitySync): idle offline and out of a party.
var sync: EntitySync


## Build-time phases of the last zone (label, milliseconds), filled only while
## `phase_log` is on: tests/tools/zone_switch_probe.gd turns it on to find what a zone change costs.
static var phase_log := false
static var phases: Array = []
var _phase_t := 0

## Main.go builds a zone in slices, one per frame, behind the black fade (a phone otherwise
## stalls for a second or more at every zone change). Left off, the zone is complete as
## soon as it enters the tree, which is what tests and tools rely on.
var staged := false
signal built
var is_built := false
## A fixed layout seed rebuilds the same random scenery (tests, bug reports); 0 picks a new one.
var layout_seed := 0


func _slice() -> void:
	if staged and is_inside_tree():
		await FrameSlicer.pace(get_tree())


## The loading screen (load_progress) for each build phase, reported as the phase ENDS:
## the share done so far and the line for the phase that runs NEXT (what is being done
## while the bar stands there). "" is the start; the field's own phases (env .. edges)
## move the bar through the world build, and warm_shaders, the longest on a first visit,
## moves it from inside (_load_between).
const LOAD_STEPS := {
	"": [0.0, "สร้างฉาก"], "env": [0.04, "ปูพื้นดิน"], "ground": [0.08, "ตกแต่งแผนที่"], "decor": [0.12, "ปลูกต้นไม้"], "populate": [0.17, "วาดภูมิประเทศ"],
	"landscape": [0.2, "แต่งขอบแผนที่"], "edges": [0.23, "สร้างฉาก"],
	"build_world": [0.25, "เตรียมเอฟเฟกต์"], "warm_art": [0.4, "เตรียมตัวละคร"], "spawn_hero": [0.45, "เตรียมแสงและสกิล"],
	"warm_shaders": [0.75, "เรียกเพื่อนร่วมทีม"], "spawn_party": [0.8, "เตรียมเสียง"], "spawn_fighters": [0.8, "เตรียมเสียง"],
	"audio": [0.85, "ปล่อยมอนสเตอร์"], "spawn_mobs": [0.9, "ผู้เล่นในโลก"], "world_players": [0.97, "เกือบเสร็จแล้ว"],
}


## Progress inside a long phase: [param fraction] of the way from the share where [param
## from] ended to where [param to] ends, under the line [param from] set.
func _load_between(from: String, to: String, fraction: float) -> void:
	var a := float(LOAD_STEPS[from][0])
	load_progress.emit(lerpf(a, float(LOAD_STEPS[to][0]), clampf(fraction, 0.0, 1.0)), String(LOAD_STEPS[from][1]))


func _phase(label: String) -> void:
	if LOAD_STEPS.has(label):
		load_progress.emit(float(LOAD_STEPS[label][0]), String(LOAD_STEPS[label][1]))
	if not phase_log and not BootTrace.zone_phases:
		return
	var now := Time.get_ticks_usec()
	if _phase_t > 0:
		var ms := snappedf(float(now - _phase_t) / 1000.0, 0.1)
		if phase_log:
			phases.append([label, ms])
		if BootTrace.zone_phases:
			print("[boot] zone %s %s: %.0f ms" % [zone_id, label, ms])
	_phase_t = now


func _ready() -> void:
	_phase("")
	FrameSlicer.begin()
	if layout_seed != 0:
		rng.seed = layout_seed
	else:
		rng.randomize()
	_weekly_rng.randomize()
	_loyk_rng.randomize()
	_book_rng.randomize()
	# Every monster that enters the zone (spawned or scripted) pays out when it dies.
	child_entered_tree.connect(func(node: Node):
		var mob := node as Mob
		if mob and not mob.died.is_connected(_on_mob_died):
			mob.died.connect(_on_mob_died)
			mob.phase_changed.connect(_on_boss_phase))
	data = ZoneData.get_zone(zone_id)
	is_hall = bool(data.get("hall", false))
	is_town = bool(data.get("safe", false)) and not is_hall
	is_pvp = bool(data.get("pvp", false))
	is_tower = bool(data.get("tower", false))
	is_maze = bool(data.get("maze", false))
	# The shared surface textures follow the quality chosen now (none on low quality).
	SurfaceKit.refresh()
	await _slice()
	if is_hall:
		await _build_hall()
	elif is_town:
		await _build_town()
	elif is_pvp and bool(data.get("guildwar", false)):
		await _build_siege()
	elif is_maze:
		await _build_maze()
	elif is_pvp:
		await _build_pvp()
	else:
		await _build_field()
	# The sky, light and air of the zone's mood (before DayNight captures the designed look).
	SkyArt.dress(self, zone_id, StringName(data.get("theme", &"")), TOWN_RADIUS if is_town else (GuildHall.RADIUS if is_hall else field_radius))
	if DayNight.follows(zone_id) and _env != null:
		day_night = DayNight.attach(self, _env, TOWN_RADIUS if is_town else field_radius, 1.0 if is_town else 0.0)
	_phase("build_world")
	await _slice()
	MemoryGuard.reset_scale_3d(get_tree())
	await VfxArt.warm_up(get_tree() if staged else null)
	if int(Game.paragon().level)>=50: StarGeometry.warm()
	_phase("warm_art")
	await _slice()
	_spawn_hero()
	_phase("spawn_hero")
	await _slice()
	# The village too: the players arriving there bring their wings, glow and level-up
	# flashes, and a shader compiled on first sight is a hitch on a phone.
	await VfxKit.warm_shaders(self, hero.global_position, get_tree() if staged else null,
		func(fraction: float): _load_between("spawn_hero", "warm_shaders", fraction))
	await _slice()
	ElementFx.warm(self, hero.global_position)
	await AscendUlt.warm_class(get_tree() if staged else null)
	await SkillSignature.warm_bar(self, hero.global_position, get_tree() if staged else null)
	_phase("warm_shaders")
	await _slice()
	if not is_pvp:
		_spawn_party()
		_phase("spawn_party")
	elif bool(data.get("guildwar", false)):
		gw_match = GuildWarMatch.new()
		# A war being watched (GuildWarSpectate.spectate): both guilds AI, the hero out of it.
		gw_match.spectate = GuildWarSpectate.take_pending()
		# A party member who said yes to its leader's invite fights in the leader's war.
		gw_match.mirror = false if gw_match.spectating() else OnlineGuildWar.take_joining()
		gw_match.setup(self, hero)
		gw_match.finished.connect(func(result: Dictionary): guildwar_finished.emit(result))
		add_child(gw_match)
		await gw_match.build(get_tree() if staged else null)
		if not gw_match.spectating():
			OnlineGuildWar.on_war_built(self)
		_phase("spawn_fighters")
	elif is_maze:
		maze_match = MazeMatch.new()
		maze_match.setup(self, hero)
		add_child(maze_match)
		await maze_match.build(get_tree() if staged else null)
		_phase("spawn_fighters")
	else:
		pvp_match = PvpMatch.new()
		pvp_match.setup(self, hero)
		pvp_match.finished.connect(func(result: Dictionary): pvp_finished.emit(result))
		add_child(pvp_match)
	if bool(data.get("raid", false)):
		raid_run = RaidRun.new()
		raid_run.setup(self, hero, raid_seed)
		raid_run.finished.connect(func(result: Dictionary): raid_finished.emit(result))
		add_child(raid_run)
	elif bool(data.get("dungeon", false)):
		dungeon_run = DragonRun.new()
		dungeon_run.setup(self, hero, raid_seed)
		dungeon_run.finished.connect(func(result: Dictionary): dungeon_finished.emit(result))
		add_child(dungeon_run)
	elif is_tower:
		Game.tower_begin_run()
		tower_run = TowerRun.new()
		tower_run.setup(self, hero, tower_start_floor)
		tower_run.finished.connect(func(result: Dictionary): tower_finished.emit(result))
		add_child(tower_run)
	elif bool(data.get("ascend_trial", false)):
		# บททดสอบเทวาลัย (AscensionData): the ★500 trial's guardian.
		var trial := AscendTrial.new()
		trial.setup(self, hero)
		add_child(trial)
	elif bool(data.get("story_stage", false)):
		story_stage = StoryStage.new()
		story_stage.setup(self, hero)
		story_stage.finished.connect(func(result: Dictionary): story_stage_finished.emit(result))
		story_stage.speech.connect(func(speaker: String, text: String): story_speech.emit(speaker, text))
		add_child(story_stage)
	await _slice()
	AudioManager.play_music(data.get("music", &"meadow"))
	AudioManager.play_ambient(data.get("ambience", &""), -14.0)
	_phase("audio")
	# A party member arriving where another one already hosts the monsters spawns none.
	if not is_town and not EntitySync.mirror_zone(zone_id):
		var spawned := 0
		for camp in _camps:
			for i in int(camp.count):
				_spawn_in_camp(camp, true)
				spawned += 1
				await _slice()
	_phase("spawn_mobs")
	# Before the world players: the fox's crowd takes its places round the stone from it.
	FoxRaid.attach(self)
	if WorldPresence.enabled and not is_pvp and not is_tower and not is_hall and not bool(data.get("arena", false)):
		presence = WorldPresence.new()
		presence.setup(self)
		add_child(presence)
		_phase("world_players")
	if is_hall:
		# The guild's mates idle and talk in the hall (a crowd of its own, not WorldPresence).
		await _spawn_hall_mates()
		_phase("hall_mates")
	if PetData.allowed_in(data) and not is_hall:
		pet_crowd = PetCrowd.new()
		pet_crowd.setup(self)
		add_child(pet_crowd)
	RareDragon.attach(self)
	OnlineGuildWar.ensure(get_tree())
	if EntitySync.supports(self) and not watching():
		sync = EntitySync.new()
		sync.setup(self)
		add_child(sync)
	is_built = true
	built.emit()
	# The real players in this zone come in (Online: RemotePlayers), and the server hears
	# where the hero is now.
	Online.zone_entered(self)


## True while this zone is a guild war being watched (GuildWarSpectate), not fought.
## The zone's id on the online server (online_id, else zone_id).
func net_id() -> StringName:
	return online_id if online_id != &"" else zone_id


func watching() -> bool:
	return gw_match != null and is_instance_valid(gw_match) and gw_match.spectating()


## Models farther than this from the camera stop animating (they are tiny and
## half-hidden by fog); a phone saves a skeleton update per model that way.
const ANIM_RADIUS := [24.0, 34.0, 48.0]
const AWAKE_RADIUS := [36.0, 44.0, 72.0]
var _lod_timer := 0.0


func _update_anim_lod() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var limit: float = ANIM_RADIUS[clampi(GameSettings.quality, 0, 2)]
	var from := camera.global_position
	for node in get_tree().get_nodes_in_group("anim_lod"):
		var model := node as Node3D
		var player: Variant = model.get("anim") if model else null
		if player is AnimationPlayer and is_instance_valid(player):
			(player as AnimationPlayer).active = model.global_position.distance_squared_to(from) < limit * limit
	if not is_instance_valid(hero):
		return
	var awake: float = AWAKE_RADIUS[clampi(GameSettings.quality, 0, 2)]
	for node in get_tree().get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob:
			var d := Vector2(mob.global_position.x - hero.global_position.x, mob.global_position.z - hero.global_position.z).length()
			if d > awake + 4.0:
				mob.set_dormant(true)
			elif d < awake:
				mob.set_dormant(false)


var _pumpkin_timer := 0.0


## The Halloween potion's floating pumpkin (PumpkinHead) over everyone under one: the
## hero (Game.exp_boost_left), party members and world players (WorldPlayers.halloween_mult).
func _update_pumpkins() -> void:
	if is_instance_valid(hero) and hero.visual:
		hero.visual.set_pumpkin(Game.exp_boost_left() > 0.0)
		BoostIcons.update_hero(hero)
	var t := WorldPresence.clock()
	var seen := {}
	for group in ["companions", "world_players"]:
		for node in get_tree().get_nodes_in_group(group):
			if seen.has(node) or not (node is Companion) or (node as Companion).visual == null:
				continue
			seen[node] = true
			var i := (node as FieldPlayer).world_index if node is FieldPlayer else int((node as Companion).member.get("index", -1))
			(node as Companion).visual.set_pumpkin(i >= 0 and i < WorldPlayers.size() and WorldPlayers.halloween_mult(i, t) > 1)
			BoostIcons.update_player(node as Companion, i, t)


func _process(delta: float) -> void:
	if hero == null or not is_built:
		return
	_lod_timer -= delta
	if _lod_timer <= 0.0:
		_lod_timer = 0.4
		_update_anim_lod()
	_interact_timer -= delta
	if _interact_timer <= 0.0:
		_interact_timer = 0.15
		_update_interact()
	_check_portals(delta)
	_pumpkin_timer -= delta
	if _pumpkin_timer <= 0.0:
		_pumpkin_timer = 1.0
		_update_pumpkins()
	if _weather and is_instance_valid(hero):
		_weather.global_position = Vector3(hero.global_position.x, _weather.position.y, hero.global_position.z)
	if is_town:
		_tick_pet_quest()
		return
	if is_hall:
		return
	_tick_boss_sign(delta)
	# Another member hosts the monsters (EntitySync mirror): none of our own.
	if sync != null and sync.is_mirror():
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = SPAWN_INTERVAL
		for camp in _camps:
			_refill_camp(camp)
		_tick_world_boss()
		_tick_naga()
		_tick_golden()
	_tick_boss(delta)
	if bool(data.get("arena", false)):
		_arena_tick(delta)


# ---------------------------------------------------------------------------
# Building
# ---------------------------------------------------------------------------

func _build_pvp() -> void:
	PvpArena.build(self, rng)
	SpecialStageArt.decorate_pvp(self)
	await MapDecor.build(self, zone_id, PvpArena.RADIUS, [] as Array[Vector3])
	_start = Vector3(-PvpArena.SPAWN_X, 0, 0)


## เขาวงกตหนึ่งในใต้หล้า (MazeArena, MazeLayout): the hero comes in at a random spot, a
## warp crystal stands in each quadrant's plaza (the way home).
func _build_maze() -> void:
	MazeArena.build(self)
	await MapDecor.build(self, zone_id, MazeLayout.HALF, [] as Array[Vector3])
	var spot_rng := RandomNumberGenerator.new()
	spot_rng.randomize()
	_start = MazeLayout.spawn_point(spot_rng, [])
	for k in range(1, MazeLayout.PLAZAS.size()):
		var at := MazeLayout.plaza_center(k)
		var corner := Vector3(-signf(at.x), 0, -signf(at.z)) * (float(MazeLayout.PLAZAS[k][2]) * MazeLayout.CELL * 0.5 - 3.5)
		_add_warp(at + corner, "วาร์ปกลับเมือง")


## The guild war's castle siege: a camp per guild of the war coming (GuildWarMatch.arena_colors:
## a league round's guilds, a watched war's, a practice war's two), ours the first.
func _build_siege() -> void:
	SiegeArena.build(self, rng, GuildWarMatch.arena_colors())
	await MapDecor.build(self, zone_id, SiegeArena.RADIUS, [] as Array[Vector3])
	var c := SiegeArena.camp(0)
	_start = Vector3(c.x, 0, c.z)


## The sky and air of this zone (Scenery.environment / sky_dressing "look").
func _sky_look() -> Dictionary:
	var look := {"theme": StringName(data.get("theme", &"meadow")), "sun_size": float(data.get("sun_size", 1.0)),
		"moon": bool(data.get("moon", false)), "sun_color": data.get("sun", Color(1.0, 0.96, 0.88))}
	if data.has("sky_palette"):
		look["palette"] = data.sky_palette
	return look


func _build_field() -> void:
	var theme: StringName = data.theme
	var sky: Color = data.sky
	var fog: Color = data.get("fog", sky.lerp(Color.WHITE, 0.35))
	_env = Scenery.environment(self, sky, fog, data.get("ambient", Color(0.9, 0.95, 1.0)), data.get("sun", Color(1.0, 0.96, 0.88)), _sky_look())
	_ambient_base = _env.environment.ambient_light_energy
	if StarProgression.is_region(zone_id) or zone_id == DivineRegionData.ID or zone_id == DrownedAbyssData.ID or zone_id == SkyIsleData.ID or zone_id == HeavenRealmData.ID or zone_id == UnderworldData.ID or zone_id == FoxShrineData.ID:
		await _build_star_field()
		return
	var story := bool(data.get("story_stage", false)) or bool(data.get("ascend_trial", false))
	if not is_tower and not bool(data.get("arena", false)) and not story:
		field_radius = HUNT_RADIUS
	_start = Vector3(-field_radius + 8.0, 0, 0)
	var ground_color: Color = data.ground
	var paths: Array[PackedVector2Array] = [PackedVector2Array([Vector2(-field_radius, 0), Vector2(-20, 4), Vector2(0, -2), Vector2(26, 6), Vector2(field_radius, 0)])]
	# Side trails from the main path out to the outer camps.
	for camp in data.camps:
		if camp.get("outer", false):
			var to := Vector2(camp.pos.x, camp.pos.y)
			var from: Vector2 = paths[0][0]
			for p in paths[0]:
				if p.distance_to(to) < from.distance_to(to):
					from = p
			paths.append(PackedVector2Array([from, from.lerp(to, 0.5) + Vector2(3, -3), to]))
	var clearings: Array[Vector3] = []
	for camp in data.camps:
		clearings.append(Vector3(camp.pos.x, camp.pos.y, float(camp.radius)))
	_phase("env")
	await _slice()
	Scenery.ground(self, 130.0, ground_color.darkened(0.16), ground_color.lightened(0.07), int(data.get("seed", 5)),
			data.get("path_color", Color("c5b394")), paths, 2.8, clearings, theme)
	_boss_spot = Vector3(30, 0, 26)
	var clear: Array[Vector3] = [
		Vector3(_start.x, _start.z, 6.0), Vector3(field_radius - 8.0, 0, 6.0), Vector3(_boss_spot.x, _boss_spot.z, 9.0),
	]
	for path in paths:
		for i in path.size() - 1:
			for t in 8:
				var p := path[i].lerp(path[i + 1], t / 8.0)
				clear.append(Vector3(p.x, p.y, 2.2))
	_camps.clear()
	for c in data.camps:
		var camp: Dictionary = c.duplicate()
		camp["mobs"] = []
		_camps.append(camp)
		clear.append(Vector3(c.pos.x, c.pos.y, float(c.radius) + 2.0))
	# Keep the paved/sand encounter courts open; foliage belongs at their edges.
	if is_tower or bool(data.get("arena", false)) or story:
		clear.append(Vector3(0, 0, 42.0))
	_phase("ground")
	await _slice()
	await MapDecor.build(self, zone_id, field_radius, clear)
	_phase("decor")
	await _slice()
	await Scenery.populate(self, theme, rng, field_radius, clear, float(data.get("tree_density", 1.0)), true, get_tree() if staged else null)
	_phase("populate")
	await _slice()
	WorldArt.landscape(self, theme, field_radius, int(data.get("seed", 5)))
	var special := is_tower or bool(data.get("arena", false)) or story
	if not special:
		WorldArt.silhouettes(self, theme, field_radius, int(data.get("seed", 5)))
	Scenery.sky_dressing(self, theme, _sky_look(), field_radius, int(data.get("seed", 5)))
	_phase("landscape")
	await _slice()
	WorldArt.region_edges(self, theme, field_radius, int(data.get("seed", 5)), clear, not special)
	_phase("edges")
	await _slice()
	if special:
		SpecialStageArt.build(self, zone_id)
	if bool(data.get("raid", false)):
		RaidArenaArt.build(self)
	if bool(data.get("dungeon", false)):
		DragonTombArt.build(self)
	if data.has("boss"):
		WorldArt.boss_landmark(self, theme, _boss_spot)
	for camp in _camps:
		_make_camp_marker(camp)
	var prev: StringName = data.get("prev", &"town")
	var next: StringName = data.get("next", &"")
	portals = [{"to": prev, "pos": _start + Vector3(-3.0, 0, 0), "label": String(ZoneData.get_zone(prev).name), "level": 1}]
	if next != &"":
		var next_data := ZoneData.get_zone(next)
		portals.append({"to": next, "pos": Vector3(field_radius - 6.0, 0, 0), "label": "%s (Lv.%d+)" % [next_data.name, int(next_data.level[0])], "level": int(next_data.level[0])})
	for portal in portals:
		_make_portal(portal)
	if is_tower:
		_start = Vector3(0, 0, 0)
	if not bool(data.get("arena", false)) and not is_tower and not story:
		_add_warp(_start + Vector3(3.5, 0, -5.0), "วาร์ปกลับเมือง / ข้ามแมพ")
		_add_warp(Vector3(field_radius - 10.0, 0, -6.0), "วาร์ปกลับเมือง / ข้ามแมพ")
	_make_weather(StringName(data.get("weather", &"")))


func _build_star_field() -> void:
	var divine := zone_id == DivineRegionData.ID
	var deep := zone_id == DrownedAbyssData.ID
	var isle := zone_id == SkyIsleData.ID
	var heaven := zone_id == HeavenRealmData.ID
	var layout := DrownedAbyssArt.layout() if deep else (DivineRegionArt.layout() if divine else StarRegionArt.layout(zone_id))
	if isle: layout = SkyIsleArt.layout()
	if heaven: layout = HeavenRealmArt.layout()
	var underworld := zone_id == UnderworldData.ID
	if underworld: layout = UnderworldArt.layout()
	var fox := zone_id == FoxShrineData.ID
	if fox: layout = FoxShrineArt.layout()
	_start = layout.spawn
	_boss_spot = layout.boss_pos
	# Built over a few frames behind the travel fade, like the other fields.
	var pace := get_tree() if staged and is_inside_tree() else null
	if isle: await SkyIsleArt.build(self, zone_id, pace)
	elif heaven: await HeavenRealmArt.build(self, zone_id, pace)
	elif underworld: await UnderworldArt.build(self, zone_id, pace)
	elif fox: await FoxShrineArt.build(self, zone_id, pace)
	elif deep: await DrownedAbyssArt.build(self, zone_id, pace)
	elif divine: await DivineRegionArt.build(self, zone_id, pace)
	else: await StarRegionArt.build(self, zone_id, pace)
	var clear: Array[Vector3] = [Vector3(_start.x, _start.z, 6.0), Vector3(_boss_spot.x, _boss_spot.z, 11.0), Vector3(layout.exit.x, layout.exit.z, 5.0)]
	for path in layout.paths:
		for i in path.size() - 1:
			for t in 8:
				var p: Vector2 = path[i].lerp(path[i + 1], t / 8.0)
				clear.append(Vector3(p.x, p.y, 2.6))
	for source in data.camps:
		clear.append(Vector3(source.pos.x, source.pos.y, float(source.radius) + 1.0))
	await MapDecor.build(self, zone_id, 54.0, clear)
	for source in data.camps:
		var camp: Dictionary = source.duplicate(true)
		camp["mobs"] = []
		_camps.append(camp)
	var prev: StringName = data.prev
	var back: Vector3 = layout.get("back", _start + _start.normalized() * 3.5)
	portals = [{"to":prev,"pos":back,"label":String(ZoneData.get_zone(prev).name),"level":100}]
	if String(data.next) != "":
		var next := ZoneData.get_zone(data.next)
		portals.append({"to":data.next,"pos":layout.exit,"label":"%s • ดาว %d" % [next.name,int(next.star)],"level":100})
	for portal in portals: _make_portal(portal)
	_add_warp(_start + Vector3(3.5,0,-3.5), "วาร์ปกลับเมือง / ข้ามแมพ")
	# บทที่ 2 (StoryChapter2): the sanctum's guardian and the abyss exile stand by the
	# entrance; the throne stage's portal opens in the abyss while the finale is active.
	if divine:
		_add_npc("sanctum_guardian", StoryChapter2.role_name("sanctum_guardian"), &"priest", String(StoryChapter2.ROLES.sanctum_guardian[1]), _start + Vector3(-6.0, 0, -5.0), "Mage")
	if deep:
		_add_npc("abyss_exile", StoryChapter2.role_name("abyss_exile"), &"archer", String(StoryChapter2.ROLES.abyss_exile[1]), _start + Vector3(6.0, 0, -6.0), "Rogue")
		_make_weather(StringName(data.get("weather", &"")))
		if StoryChapter2.portal_open():
			add_story_portal()
		_add_heaven_portal()
	if isle:
		# เกาะลอยฟ้าเทพมังกร: its wind and leaves, the stele at the entrance naming the
		# drops (SkyIsleData.drop_text) and the name of the Dragon God's court.
		_make_weather(StringName(data.get("weather", &"")))
		for sign in [[SkyIsleArt.sign_spot() + Vector3(0, 3.6, 0), "%s • ดาว %d ขึ้นไป\nดรอป: %s" % [SkyIsleData.TITLE, SkyIsleData.ENTRY_STAR, SkyIsleData.drop_text()], 40],
				[_boss_spot + Vector3(0, 4, 0), "ลานศาลเทพมังกร • ดาว %d" % SkyIsleData.ENTRY_STAR, 48]]:
			var plaque := Label3D.new()
			plaque.text = sign[1]
			plaque.position = sign[0]
			plaque.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			plaque.font_size = sign[2]
			plaque.outline_size = 10
			plaque.modulate = Color("fff0c2")
			plaque.pixel_size = 0.005
			plaque.visibility_range_end = 32
			add_child(plaque)
	if heaven:
		# ดินแดนเทวาลัย: its motes and feathers, the stele naming the realm and its drops,
		# and the name of the court before the Hall of the Gods.
		_make_weather(StringName(data.get("weather", &"")))
		for sign in [[HeavenRealmArt.sign_spot() + Vector3(0, 3.8, 0), "%s\nดรอป: %s" % [HeavenRealmData.sign_text(), HeavenRealmData.drop_text()], 40],
				[_boss_spot + Vector3(0, 4, 0), "ลานทวารเทวาลัย • ดาว %d ขึ้นไป" % HeavenRealmData.ENTRY_STAR, 48]]:
			var plaque := Label3D.new()
			plaque.name = "HeavenSign"
			plaque.text = sign[1]
			plaque.position = sign[0]
			plaque.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			plaque.font_size = sign[2]
			plaque.outline_size = 10
			plaque.modulate = Color("fff0c2")
			plaque.pixel_size = 0.005
			plaque.visibility_range_end = 32
			add_child(plaque)
	if underworld:
		_make_weather(StringName(data.get("weather", &"")))
		for sign in [[UnderworldArt.sign_spot() + Vector3(0, 4.6, 0), UnderworldData.sign_board(), 52],
				[_boss_spot + Vector3(0, 4, 0), "ลานพิพากษา • ดาว %d ขึ้นไป" % UnderworldData.ENTRY_STAR, 48]]:
			var plaque := Label3D.new()
			plaque.name = "UnderworldSign"
			plaque.text = sign[1]
			plaque.position = sign[0]
			plaque.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			plaque.font_size = sign[2]
			plaque.outline_size = 10
			plaque.modulate = Color("ffd2a8")
			plaque.pixel_size = 0.005
			plaque.visibility_range_end = 32
			add_child(plaque)
	if fox:
		_make_weather(StringName(data.get("weather", &"")))
		var board := Label3D.new()
		board.name = "FoxSign"
		board.text = FoxShrineData.sign_board()
		board.position = FoxShrineArt.sign_spot() + Vector3(0, 4.6, 0)
		board.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		board.font_size = 44
		board.outline_size = 10
		board.modulate = Color("ffd9b8")
		board.pixel_size = 0.005
		board.visibility_range_end = 32
		add_child(board)
		return
	if int(data.boss.get("star",0)) == 200 or zone_id == &"eclipse_realm":
		var label := Label3D.new()
		label.text = ("ลานบัลลังก์ราชันสมุทร • ดาว 200-300 • ดรอปชุดประจำอาชีพ แก่นเทพ เกล็ดบัว" if deep else "วิหารบัวดารา • ดาว 200-300 • ดรอปชุดประจำอาชีพ แก่นเทพ เกล็ดบัว") if deep or divine else "บัลลังก์สุริยคราส • ดาว %d" % int(data.boss.get("star", 0))
		label.position = _boss_spot + Vector3(0,4,0)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.font_size = 48
		label.pixel_size = 0.005
		label.visibility_range_end = 32
		add_child(label)


## The chapter 2 finale's portal beside the tyrant's court (DrownedAbyssArt.layout), only
## while its quest is active (StoryChapter2.portal_open); once per zone.
func add_story_portal() -> void:
	if story_portal_open() or zone_id != DrownedAbyssData.ID:
		return
	var portal := {"to": StoryChapter2.STAGE_ID, "pos": _boss_spot + Vector3(-16.0, 0, 8.0), "label": "%s • ดาว 300" % StoryChapter2.STAGE_TITLE, "level": 100}
	portals.append(portal)
	_make_portal(portal)
	var holder := get_node_or_null("Portal_" + String(StoryChapter2.STAGE_ID))
	if holder != null:
		VfxKit.shockwave(self, portal.pos + Vector3(0, 0.1, 0), StoryChapter2Art.VIOLET, 4.0)


## Where the ห้วงสมุทรอสูร's side portal to ดินแดนเทวาลัย stands (north-west of the
## entrance, off the ways and camps).
const HEAVEN_PORTAL_SPOT := Vector3(-47.0, 0, 12.0)


## The abyss's side portal to ดินแดนเทวาลัย (HeavenRealmData, outside the travel chain),
## gated at its ★ like every star field, with a plaque over it.
func _add_heaven_portal() -> void:
	if zone_id != DrownedAbyssData.ID or portals.any(func(p): return StringName(p.to) == HeavenRealmData.ID):
		return
	var portal := {"to": HeavenRealmData.ID, "pos": HEAVEN_PORTAL_SPOT, "label": HeavenRealmData.sign_text(), "level": 100}
	portals.append(portal)
	_make_portal(portal)
	var plaque := Label3D.new()
	plaque.name = "HeavenPortalSign"
	plaque.text = "%s\nดรอป: %s" % [HeavenRealmData.sign_text(), HeavenRealmData.drop_text()]
	plaque.position = HEAVEN_PORTAL_SPOT + Vector3(0, 4.6, 0)
	plaque.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plaque.font_size = 40
	plaque.outline_size = 10
	plaque.modulate = Color("fff0c2")
	plaque.pixel_size = 0.005
	plaque.visibility_range_end = 30
	add_child(plaque)


func story_portal_open() -> bool:
	return portals.any(func(p): return StringName(p.to) == StoryChapter2.STAGE_ID)


## Snow, embers, petals, fireflies, rain... that follow the hero (cheap CPU
## particles, see WEATHER). Storm rain also flashes the sky now and then.
func _make_weather(kind: StringName) -> void:
	var layers: Array = WEATHER.get(kind, [])
	if layers.is_empty():
		return
	_weather = Node3D.new()
	_weather.name = "Weather"
	add_child(_weather)
	for layer in layers:
		_weather.add_child(_weather_layer(layer))
	if kind == &"rain":
		_storm_flash()


static var _ring_texture: Texture2D


func _weather_layer(spec: Dictionary) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = maxi(1, int(float(spec.amount) * GameSettings.particle_scale()))
	p.lifetime = float(spec.life)
	p.lifetime_randomness = 0.35
	p.preprocess = p.lifetime
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = spec.get("box", Vector3(26, 0.5, 26))
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quad := QuadMesh.new()
	var size: Variant = spec.size
	quad.size = size if size is Vector2 else Vector2(size, size)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y if spec.get("upright", false) else BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color = spec.color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if spec.get("ring", false):
		if _ring_texture == null:
			var gradient := Gradient.new()
			gradient.offsets = PackedFloat32Array([0.0, 0.5, 0.66, 0.84, 1.0])
			gradient.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
			var tex := GradientTexture2D.new()
			tex.gradient = gradient
			tex.fill = GradientTexture2D.FILL_RADIAL
			tex.fill_from = Vector2(0.5, 0.5)
			tex.fill_to = Vector2(1.0, 0.5)
			tex.width = 64
			tex.height = 64
			_ring_texture = tex
		mat.albedo_texture = _ring_texture
	else:
		mat.albedo_texture = VfxKit.soft_dot()
	if spec.get("add", false):
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	quad.material = mat
	p.mesh = quad
	p.direction = spec.dir
	p.spread = float(spec.spread)
	p.initial_velocity_min = float(spec.speed[0])
	p.initial_velocity_max = float(spec.speed[1])
	p.gravity = spec.get("gravity", Vector3.ZERO)
	p.position.y = float(spec.y)
	if spec.has("scale"):
		p.scale_amount_min = float(spec.scale[0])
		p.scale_amount_max = float(spec.scale[1])
	if spec.get("pulse", false):
		# Each mote fades in, flickers twice and fades out; different ages
		# flicker at different moments, so the swarm never pulses in step.
		var ramp := Gradient.new()
		ramp.offsets = PackedFloat32Array([0.0, 0.15, 0.35, 0.5, 0.7, 0.85, 1.0])
		ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0.25), Color(1, 1, 1, 1), Color(1, 1, 1, 0.3), Color(1, 1, 1, 0.9), Color(1, 1, 1, 0)])
		p.color_ramp = ramp
	return p


## A sheet-lightning flash: the ambient light and fog brighten for a moment,
## then the next flash is scheduled 5-13 s later. No lights are involved.
func _storm_flash() -> void:
	if _env == null or not is_inside_tree():
		return
	var env := _env.environment
	var fog := env.fog_light_color
	_flash_until = Time.get_ticks_msec() + 650
	var tween := create_tween()
	tween.tween_property(env, "ambient_light_energy", _ambient_base * 3.4, 0.05)
	tween.parallel().tween_property(env, "fog_light_color", fog.lightened(0.5), 0.05)
	tween.tween_property(env, "ambient_light_energy", _ambient_base * 1.5, 0.08)
	tween.tween_property(env, "ambient_light_energy", _ambient_base * 3.0, 0.05)
	tween.tween_property(env, "ambient_light_energy", _ambient_base, 0.4)
	tween.parallel().tween_property(env, "fog_light_color", fog, 0.4)
	tween.tween_interval(rng.randf_range(5.0, 13.0))
	tween.tween_callback(_storm_flash)


func is_flashing() -> bool:
	return Time.get_ticks_msec() < _flash_until


func _build_town() -> void:
	var look := {"theme": &"village", "palette": [Color("6fa8dc"), Color("b6d4ea"), Color("f3e9dc")], "sun_size": 1.1,
		"sun_color": Color("fff0d5"), "cloud_range": Vector2(100.0, 150.0), "cloud_height": Vector2(12.0, 24.0)}
	_env = Scenery.environment(self, Color("a7cddd"), Color("e7e4d7"), Color("c2d2df"), Color("fff0d5"), look)
	_start = JapanVillage.START
	await _slice()
	# Dark-gray Japanese stone paving; gardens and the meadow beyond stay grass.
	var green := JapanVillage.green_areas()
	var streets := JapanVillage.paths()
	VillageGround.build(self, 140.0, TOWN_RADIUS, green, streets, Vector3(0, 0, JapanVillage.PLAZA_RADIUS))
	await _slice()
	var clear := JapanVillage.build(self, rng)
	# The pet pen with its wandering pets (the pet keeper stands at its gate).
	pet_pen = PetPen.build(self, rng, clear)
	var villagers := _villagers()
	for v in villagers:
		# Random rocks and trees keep off where a villager stands and the ground in front where
		# the hero walks up to talk (a big rock there walled the elder in on ~1 town in 150).
		var spot: Vector3 = v[4]
		var yard: Vector3 = spot + (v[6] - spot).normalized()
		clear.append(Vector3(yard.x, yard.z, 3.0))
	var yards: Array[Vector3] = []
	for stall in JapanVillage.STALLS:
		clear.append(Vector3(stall.x, stall.z, 1.6))
		yards.append(Vector3(stall.x, stall.z, 1.6))
	clear.append(Vector3(JapanVillage.HALL_DOOR.x, JapanVillage.HALL_DOOR.z, 3.0))
	yards.append(Vector3(JapanVillage.HALL_DOOR.x, JapanVillage.HALL_DOOR.z, 3.0))
	for v in villagers:
		var spot: Vector3 = v[4]
		yards.append(Vector3(spot.x, spot.z, 3.0))
		var yard: Vector3 = spot + (v[6] - spot).normalized()
		yards.append(Vector3(yard.x, yard.z, 3.0))
	await _slice()
	# The Loy Krathong festival's pond (LoyKrathongPier): its stage and pier kept clear.
	if LoyKrathong.decor_on():
		clear.append_array(LoyKrathongPier.clear_spots())
	# The Christmas festival's snowmen (ChristmasTown) kept clear too.
	if Christmas.decor_on():
		clear.append_array(ChristmasTown.clear_spots())
	await MapDecor.build(self, zone_id, TOWN_RADIUS, clear)
	await Scenery.populate(self, &"village", rng, TOWN_RADIUS, clear, 0.7, true, get_tree() if staged else null,
		VillageGround.grows.bind(TOWN_RADIUS, green, streets))
	# Potted plants, lantern posts, crates and signposts along the streets (visual only).
	PropDressing.village(self, yards)
	await _slice()
	if LoyKrathong.decor_on():
		LoyKrathongPier.build(self, npcs)
		await _slice()
	# The Christmas and New Year festival: snow, the tree, the lights, fireworks (ChristmasTown).
	if Christmas.decor_on():
		ChristmasTown.build(self)
		await _slice()
	WorldArt.landscape(self, &"meadow", TOWN_RADIUS, 2)
	Scenery.sky_dressing(self, &"village", look, TOWN_RADIUS, 2)
	await _slice()
	_petals()
	await JapanVillage.life(self, rng, get_tree() if staged and is_inside_tree() else null)
	await _slice()
	portals = [{"to": &"meadow", "pos": JapanVillage.GATE + Vector3(0, 0, 4), "label": "ทุ่งหญ้ามิสต์วูด", "level": 1}]
	_make_portal(portals[0])
	# Each villager is a dressed character (rig, head, outfit): paced like the rest of the
	# build, so the village's twelve no longer land in one long frame.
	for v in villagers:
		_add_npc(v[0], v[1], v[2], v[3], v[4], v[5], v[6])
		await _slice()
	var board := NoticeBoard.new()
	board.position = JapanVillage.NOTICE
	board.rotation.y = atan2(_start.x - JapanVillage.NOTICE.x, _start.z - JapanVillage.NOTICE.z)
	add_child(board)
	board.setup("daily", "กระดานเควสต์รายวัน", &"mage", "งานประจำวัน")
	npcs.append(board)
	_add_warp(JapanVillage.WARP, "จุดวาร์ปข้ามแมพ / กลับเมือง")
	# The door to the guild halls at the foot of the keep's steps (members only).
	var door := HallDoor.new()
	door.position = JapanVillage.HALL_DOOR
	add_child(door)
	door.setup("hall_door", "ประตูโถงกิลด์", &"warrior", "เฉพาะสมาชิกกิลด์")
	npcs.append(door)


## The guild hall (GuildHall): the room in the guild's colours, the steward, the notice
## board, the rest area, the training dummy, the warp stone and the way back to the village.
func _build_hall() -> void:
	var g := int(data.get("guild", 0))
	var look := {"theme": &"village", "palette": [Color("1e1a2c"), Color("4a3c4c"), Color("8a6c5c")], "sun_size": 0.5,
		"sun_color": Color("ffe2b0"), "cloud_range": Vector2(100.0, 150.0), "cloud_height": Vector2(12.0, 24.0)}
	_env = Scenery.environment(self, Color("2b2438"), Color("6a5658"), Color("e2cfb8"), Color("ffe2b0"), look)
	_start = GuildHall.START
	await _slice()
	await GuildHall.build(self, g, get_tree() if staged else null)
	await MapDecor.build(self, zone_id, GuildHall.RADIUS, [] as Array[Vector3])
	portals = [{"to": &"town", "pos": GuildHall.EXIT, "label": "กลับหมู่บ้าน", "level": 1}]
	_make_portal(portals[0])
	await _slice()
	_add_warp(GuildHall.WARP, "จุดวาร์ปข้ามแมพ / กลับเมือง")
	_add_npc("steward", GuildHallData.STEWARD, &"warrior", "พรแห่งโถง · ตารางสงคราม · สมัครรบ", GuildHall.STEWARD, "Knight", GuildHall.STEWARD + Vector3(1.0, 0, 20.0))
	await _slice()
	var board := NoticeBoard.new()
	board.position = GuildHall.NOTICE
	board.rotation.y = -PI * 0.5
	add_child(board)
	board.setup("hall_notice", "กระดานประกาศกิลด์", &"mage", "ข้อความจากหัวหน้ากิลด์ %s" % WorldPlayers.guild_name(g))
	npcs.append(board)
	var rest := HallRestSpot.new()
	rest.position = GuildHall.REST + Vector3(0, 0.12, -1.6)
	add_child(rest)
	rest.setup("hall_rest", "ลานพักกิลด์", &"priest", "นั่งพักรับ%s" % GuildHallData.BUFF_NAME)
	npcs.append(rest)
	await _slice()


## The guild mates of the hall (GuildHallData.mates): one body a frame, each on a spot of
## its own to start with.
func _spawn_hall_mates() -> void:
	var g := int(data.get("guild", 0))
	var t := WorldPresence.clock()
	# The training dummy stands in its ring (the hero is here now to be its "foe").
	var dummy := TrainingDummy.new()
	dummy.setup_dummy(GuildHall.DUMMY, hero)
	dummy.position = GuildHall.DUMMY
	add_child(dummy)
	dummy.rotation.y = PI
	await _slice()
	var ids := GuildHallData.mates(g, t)
	var spots := GuildHall.SPOTS.duplicate()
	for k in ids.size():
		var i: int = ids[k]
		if Game.in_party(i):
			continue
		var mate := HallMate.new()
		mate.setup_hall(i, WorldPlayers.member(i, t), hero, self, g, GuildHall.SPOTS, hash("hall|%d|%d" % [g, i]))
		add_child(mate)
		var spot: Vector3 = spots[(k * 5 + int(t / 3600.0)) % spots.size()]
		mate.global_position = spot + Vector3(0, 0.3, 0)
		await _slice()


## The guild mates standing in the hall now.
func hall_mates() -> Array[HallMate]:
	var out: Array[HallMate] = []
	for node in get_tree().get_nodes_in_group("world_players"):
		if node is HallMate and is_instance_valid(node):
			out.append(node)
	return out


## The villagers: role, name, class, title, where they stand, model, the point they face.
## Each stands at its own building in its district, facing the street.
func _villagers() -> Array:
	var V := JapanVillage
	return [
		["elder", "ผู้ใหญ่บ้านโชคดี", &"warrior", "ผู้ให้เควสต์", V.ELDER_HOUSE + Vector3(0, 0, -7.4), "Mage", V.ELDER_HOUSE + Vector3(0, 0, -20)],
		["job", "ปรมาจารย์ผู้เปลี่ยนชะตา", &"warrior", "เลื่อนขั้นอาชีพ (Lv.%d)" % JobData.TIER_LEVELS[0], V.DOJO + Vector3(-2.5, 0, 9.0), "Knight", V.DOJO + Vector3(-2.5, 0, 20)],
		["skill", "ปรมาจารย์สกิล", &"mage", "ฝึกและอัปสกิล", V.DOJO + Vector3(2.5, 0, 9.0), "Mage", V.DOJO + Vector3(2.5, 0, 20)],
		["shop", "พ่อค้าเก่งกาจ", &"archer", "ร้านค้า", V.SHOP + Vector3(1.0, 0, 5.8), "Rogue", V.SHOP + Vector3(1.0, 0, 20)],
		["forge", "ช่างตีเหล็กหนวดแดง", &"warrior", "ตีบวก / ผสมชุดเซต", V.FORGE + Vector3(0, 0, 5.8), "Barbarian", V.FORGE + Vector3(0, 0, 20)],
		["storage", "เจ้าของคลัง", &"warrior", "ฝากของ / ขยายกระเป๋า", V.KURA + Vector3(-3.0, 0, -5.2), "Rogue", V.KURA + Vector3(-3.0, 0, -20)],
		["registry", "นายทะเบียนเกม", &"archer", "ทะเบียนผู้เล่น · ใครอยู่ไหน", V.IZAKAYA + Vector3(-2.0, 0, -5.4), "Ranger", V.IZAKAYA + Vector3(-2.0, 0, -20)],
		["arena", "ผู้ดูแลสนามประลอง", &"warrior", "สนามประลอง 3 รอบ", V.RING + Vector3(-4.0, 0, -9.0), "Barbarian", V.RING + Vector3(-4.0, 0, -30)],
		["pvp", "ผู้จัดการลีกจัดอันดับ", &"warrior", "ดวลผู้เล่น AI · ไต่แรงก์", V.RING + Vector3(4.0, 0, -9.0), "Knight", V.RING + Vector3(4.0, 0, -30)],
		# บทที่ 2 (StoryChapter2): the star scholar reads the sky beside the pagoda.
		["scholar", StoryChapter2.role_name("scholar"), &"mage", String(StoryChapter2.ROLES.scholar[1]), V.PAGODA + Vector3(-7.0, 0, 9.0), "Mage", V.PAGODA + Vector3(-7.0, 0, 30)],
		# บททดสอบเทวาลัย (AscensionData): the celestial sage beside the Job Master, ★500.
		[AscensionData.ROLE, AscensionData.SAGE, &"priest", AscensionData.SAGE_TITLE, V.DOJO + Vector3(-7.5, 0, 9.0), "Mage", V.DOJO + Vector3(-7.5, 0, 20)],
		["guild", "นายทะเบียนกิลด์", &"warrior", "ดูรายชื่อ · สมัคร · ย้ายกิลด์", V.GUILD_HALL + Vector3(-3.0, 0, 8.0), "Knight", V.GUILD_HALL + Vector3(-3.0, 0, 30)],
		["guildwar", "ผู้บัญชาการสงครามกิลด์", &"warrior", "ชิงปราสาท ทุกคนในกิลด์ · %d นาที" % int(GuildWarData.DURATION / 60.0), V.GUILD_HALL + Vector3(3.0, 0, 8.0), "Knight", V.GUILD_HALL + Vector3(3.0, 0, 30)],
		["reward", RewardShop.KEEPER, &"mage", "%s · %s / %s" % [RewardShop.SHOP_NAME, RewardShop.COIN_NAME, RewardShop.POINT_NAME], V.GUILD_HALL + Vector3(9.5, 0, 8.0), "Mage", V.GUILD_HALL + Vector3(9.5, 0, 30)],
		["tower", "ผู้เฝ้าหอคอยห้วงวิบัติ", &"mage", "หอคอยไม่รู้จบ · ร้านผลึก", V.PAGODA + Vector3(-5.6, 0, 6.2), "Mage", V.PAGODA + Vector3(-17.0, 0, 6.2)],
		["raid", RaidData.KEEPER, &"warrior", "%s · วันละ %d รอบ" % [RaidData.SHORT, RaidData.RUNS_PER_DAY], V.PAGODA + Vector3(-5.6, 0, 10.4), "Knight", V.PAGODA + Vector3(-17.0, 0, 10.4)],
		["dungeon", DungeonData.KEEPER, &"mage", "%s · ปาร์ตี้ %d คน Lv.%d" % [DungeonData.SHORT, DungeonData.PARTY_SIZE, DungeonData.SHOWN_MIN_LEVEL], V.PAGODA + Vector3(-5.6, 0, 14.6), "Mage", V.PAGODA + Vector3(-17.0, 0, 14.6)],
		["pet", PetScreen.KEEPER, &"archer", "เลือกสัตว์เลี้ยงคู่ใจ", PetPen.KEEPER, "Ranger", PetPen.KEEPER_FACE],
		# เขาวงกตหนึ่งในใต้หล้า (MazeWar): its keeper by the sparring ring.
		["maze", "ผู้เฝ้าเขาวงกต", &"warrior", "%s · ฆ่าแข่งรายสัปดาห์" % MazeWar.TITLE, V.RING + Vector3(-12.0, 0, 7.0), "Knight", V.RING + Vector3(-12.0, 0, -12.0)],
		["healer", "ซิสเตอร์เมตตา", &"priest", "รักษาฟรี", Vector3(-5.2, 0, -18.4), "Mage", Vector3(0, 0, -18.4)],
		["guide", "ครูฝึกใจดี", &"mage", "แนะนำการเล่น", V.START + Vector3(4.0, 0, -2.0), "Ranger", V.START + Vector3(0, 0, 6)],
	]


## Sakura petals drifting over the village: an untracked weather layer (it
## follows the hero, and it never takes particles from the combat budget).
func _petals() -> void:
	_weather = Node3D.new()
	_weather.name = "Weather"
	add_child(_weather)
	var spec: Dictionary = WEATHER[&"petals"][0].duplicate()
	spec["amount"] = 250
	spec["life"] = 7.5
	spec["box"] = Vector3(30, 1.0, 30)
	_weather.add_child(_weather_layer(spec))


## The hero's party: the world players who joined (Game.party_invite) walk with the hero.
## One standing here joins where it stands; one let go while still online goes back to
## its own hunting (WorldPresence.release), one who logged off leaves. One away on its
## forge trip (Game.party_away) is not here: in the map it is in (the village) it walks
## to the blacksmith as everyone does, elsewhere its body waits hidden (_parked) and comes
## back as it was, no new body built (no stall when it rejoins).
var _parked := {}


func _spawn_party() -> void:
	var here := Game.party_here()
	var members := Game.party_here_members()
	var kept: Array[Companion] = []
	for k in members.size():
		var i: int = here[k]
		var buddy: FieldPlayer = null
		for old in companions:
			if is_instance_valid(old) and old is FieldPlayer and (old as FieldPlayer).world_index == i:
				buddy = old
		if buddy == null and _parked.has(i):
			buddy = _unpark(i)
		if buddy == null and presence != null:
			buddy = presence.adopt(i)
			if buddy != null:
				buddy.join_party(members[k], k)
		if buddy == null:
			buddy = FieldPlayer.new()
			buddy.party_mode = true
			buddy.setup_world(i, members[k], hero, self)
			add_child(buddy)
			buddy.global_position = hero.global_position + Vector3(3.0 - 6.0 * k, 0.3, -0.6)
		buddy.member = members[k]
		buddy.index = k
		kept.append(buddy)
	for old in companions:
		if not is_instance_valid(old) or kept.has(old):
			continue
		var gone := old as FieldPlayer
		if gone != null and Game.party_away(gone.world_index) and not _away_shown_here(gone.world_index):
			_park(gone)
		elif gone != null and presence != null and bool(WorldPlayers.state(gone.world_index, WorldPresence.clock()).online):
			presence.release(gone)
		elif gone != null:
			gone.leave()
		else:
			old.queue_free()
	for i in _parked.keys():
		if not Game.in_party(int(i)):
			var p: Variant = _parked[i]
			_parked.erase(i)
			if is_instance_valid(p):
				(p as Node).queue_free()
	companions = kept
	if presence != null:
		if _party_spawned:
			# A change of roster: the world players read again over the next frames (a
			# full read of them all in one frame stalled the game on a phone).
			presence.sweep_soon()
		else:
			presence.sync(false)
	_party_spawned = true
	if not Game.party_leveled.is_connected(_on_party_leveled):
		Game.party_leveled.connect(_on_party_leveled)
	if not Game.party_roster_changed.is_connected(_spawn_party):
		Game.party_roster_changed.connect(_spawn_party)


var _party_spawned := false


## Whether world players are shown in this map and an away member is in it (the village):
## it walks to the blacksmith there (WorldPresence) instead of hiding.
func _away_shown_here(i: int) -> bool:
	return presence != null and StringName(WorldPlayers.state(i, WorldPresence.clock()).get("place", "")) == zone_id


## An away member leaves the field in a flash; its body waits hidden for its return.
func _park(p: FieldPlayer) -> void:
	if p.visible:
		VfxKit.flash(self, p.global_position + Vector3(0, 1.0, 0), Color("bfe8ff"), 1.2)
	p.remove_from_group("companions")
	p.target = null
	p.visible = false
	p.process_mode = Node.PROCESS_MODE_DISABLED
	p.set_meta(&"parked_layer", p.collision_layer)
	p.collision_layer = 0
	_parked[p.world_index] = p


func _unpark(i: int) -> FieldPlayer:
	var p: Variant = _parked[i]
	_parked.erase(i)
	if not is_instance_valid(p) or (p as Node).is_queued_for_deletion():
		return null
	var buddy := p as FieldPlayer
	# Shown meanwhile as a world player of this map (back from the village on its own
	# schedule before the party took it back): that picture goes, the party body comes.
	if presence != null:
		var twin := presence.adopt(i)
		if twin != null:
			twin.queue_free()
	buddy.add_to_group("companions")
	buddy.collision_layer = int(buddy.get_meta(&"parked_layer", buddy.collision_layer))
	buddy.process_mode = Node.PROCESS_MODE_INHERIT
	buddy.visible = true
	buddy.global_position = hero.global_position + Vector3(2.0, 0.3, -1.0)
	buddy.refresh()
	VfxKit.flash(self, buddy.global_position + Vector3(0, 1.0, 0), Color("bfe8ff"), 1.4)
	return buddy


## Whether away member i's body waits hidden here (_park).
func party_parked(i: int) -> bool:
	return _parked.has(i)


## The body of party member (world player) i walking with the hero, or null.
func party_body(i: int) -> Companion:
	for c in companions:
		if is_instance_valid(c) and c is FieldPlayer and (c as FieldPlayer).world_index == i:
			return c
	return null


func _on_party_leveled(k: int, _level: int) -> void:
	if k < 0 or k >= Game.world_party.size():
		return
	var c := party_body(Game.world_party[k])
	if c != null:
		c.level_up_fx()


func _exit_tree() -> void:
	Online.zone_left(self)
	if Game.party_leveled.is_connected(_on_party_leveled):
		Game.party_leveled.disconnect(_on_party_leveled)
	if Game.party_roster_changed.is_connected(_spawn_party):
		Game.party_roster_changed.disconnect(_spawn_party)


func _spawn_hero() -> void:
	hero = Hero.new()
	hero.name = "Hero"
	hero.field = self
	hero.safe_zone = is_town
	hero.field_radius = TOWN_RADIUS if is_town else (GuildHall.RADIUS if is_hall else ((SiegeArena.RADIUS if bool(data.get("guildwar", false)) else (MazeLayout.HALF if is_maze else PvpArena.RADIUS)) if is_pvp else field_radius))
	hero.field_hall = SiegeArena.hall_rect() if bool(data.get("guildwar", false)) else (GuildHall.rect() if is_hall else (Rect2(-MazeLayout.HALF, -MazeLayout.HALF, MazeLayout.HALF * 2.0, MazeLayout.HALF * 2.0) if is_maze else Rect2()))
	add_child(hero)
	var spawn := _start
	if Game.has_profile and Game.profile.get("spawn_override", "") != "":
		spawn = _spawn_for(String(Game.profile["spawn_override"]))
		Game.profile["spawn_override"] = ""
	hero.global_position = spawn + Vector3(0, 0.2, 0)
	_portal_rest = ARRIVAL_REST
	# Looking north on arrival: the village, the halls and a zone laid out that way.
	var north := is_town or is_hall or bool(data.get("face_north", false))
	hero.set_facing(PI if north else PI * 0.5)
	# Refreshed on the spot (SelfRefresh): back where it stood, unhurt till the map is shown.
	var place := SelfRefresh.take_place(zone_id)
	if not place.is_empty():
		hero.global_position = place.pos
		hero.set_facing(float(place.yaw))
		hero.grace(120.0)
	camera_rig = ThirdPersonCamera.new()
	camera_rig.name = "CameraRig"
	camera_rig.target = hero
	BattleVfx.text_scale = 1.0 if is_town or is_hall else 1.8
	if is_town or is_hall:
		camera_rig.pitch_degrees = -22.0
		camera_rig.distance = 8.0
		camera_rig.max_distance = 15.0
		camera_rig.height_offset = 1.5
	else:
		# Fighting in the field: a high, pulled-back view of the whole battlefield
		# (like an action RPG), with only a small tilt range so it stays readable.
		camera_rig.pitch_degrees = -47.0
		camera_rig.min_pitch = -56.0
		camera_rig.max_pitch = -38.0
		camera_rig.distance = 22.0
		camera_rig.min_distance = 14.0
		camera_rig.max_distance = 32.0
		camera_rig.height_offset = 0.9
		camera_rig.base_fov = 40.0
		camera_rig.far_plane = 150.0
		if bool(data.get("guildwar", false)):
			# The castle siege: the view may be tilted up to take in the walls, the keep and
			# the kingdom behind them (the fighting view, tilted down, is as everywhere).
			# (SiegeLift lengthens the camera's reach only while it is tilted up.)
			camera_rig.max_pitch = 0.0
	# A zone may frame its own view (the fox's shrine: the whole fox against its moon).
	var view: Dictionary = data.get("camera", {})
	for key in view:
		camera_rig.set(String(key), view[key])
	add_child(camera_rig)
	camera_rig.add_excluded_body(hero)
	camera_rig.set_yaw_behind(float(place.cam) if not place.is_empty() else (0.0 if north else PI * 1.5))
	camera_rig.snap_to_target()
	hero.camera_rig = camera_rig
	# A ranked duel ends through PvpMatch, a duel with a real player through OnlineDuel
	# (the hero gets up where it fell); only a normal death sends the hero home.
	hero.died.connect(func():
		if not is_pvp and not is_tower and not OnlineDuel.holds_death():
			hero_died.emit())
	hero.target_changed.connect(func(mob: Mob): camera_rig.combat_focus = mob)
	Game.leveled_up.connect(func(_l): hero.level_up_fx())
	spawn_pet()


## The starter quest รับสัตว์เลี้ยงคู่ใจ (PetData.quest_open) in the village: a gold arrow
## floating over the hero's head points the way to the pet keeper (gone within ARROW_NEAR of
## it), and the quest is announced once a session.
const ARROW_NEAR := 6.0
## The arrow's lowest height over the hero's feet, and its gap over the top of the head gear.
const ARROW_Y := 3.1
const ARROW_CLEAR := 0.45
var pet_quest_arrow: Node3D
## Heroes already told about the quest this session (slot|name): told once, not on every visit.
static var _pet_quest_told: Dictionary = {}
var _pet_quest_timer := 0.0
## The arrow's height over the hero's feet (HeroVisual.head_top, measured twice a second).
var _arrow_lift := ARROW_Y
var _arrow_lift_timer := 0.0


func _tick_pet_quest() -> void:
	_pet_quest_timer -= get_process_delta_time()
	if _pet_quest_timer > 0.0 and (pet_quest_arrow == null or not pet_quest_arrow.visible):
		return
	_pet_quest_timer = 0.5
	var open := pet_pen != null and Game.has_profile and PetData.quest_open(Game.profile)
	var who := "%d|%s" % [Game.slot, String(Game.profile.get("name", ""))]
	if open and not _pet_quest_told.has(who):
		_pet_quest_told[who] = true
		Game.say("เควสต์ใหม่: %s — %s" % [PetData.QUEST_NAME, PetData.QUEST_TEXT], &"quest")
	var to := PetPen.KEEPER - hero.global_position
	to.y = 0.0
	var show := open and to.length() > ARROW_NEAR
	if show and pet_quest_arrow == null:
		pet_quest_arrow = _make_quest_arrow()
	if pet_quest_arrow == null:
		return
	pet_quest_arrow.visible = show
	if show:
		var dir := to.normalized()
		# Over the hero's head (the hero's body would hide it on the ground ahead), clear of
		# whatever it wears there (a tall helm or hat: HeroVisual.head_top) and centred over
		# it, so big wings (★500: up to the sides of the head) don't swallow it.
		_arrow_lift_timer -= get_process_delta_time()
		if _arrow_lift_timer <= 0.0:
			_arrow_lift_timer = 0.5
			_arrow_lift = ARROW_Y if hero.visual == null else maxf(ARROW_Y, hero.visual.head_top() + ARROW_CLEAR)
		pet_quest_arrow.global_position = hero.global_position + dir * 0.3 + Vector3(0, _arrow_lift + sin(Time.get_ticks_msec() * 0.004) * 0.1, 0)
		pet_quest_arrow.rotation.y = atan2(dir.x, dir.z)


## The arrow's outline (flat 2D, x across, y along its local +z): a chunky head and a
## swallow-tailed shaft.
const ARROW_SHAPE := [Vector2(0, 0.6), Vector2(0.4, 0.06), Vector2(0.15, 0.06), Vector2(0.15, -0.52),
		Vector2(0, -0.38), Vector2(-0.15, -0.52), Vector2(-0.15, 0.06), Vector2(-0.4, 0.06)]
## Half the arrow's thickness, and its outline's width.
const ARROW_HALF := 0.08
const ARROW_LINE := 0.028


## A gold cartoon arrow pointing along its local +z: a flat extruded arrow with a light top,
## darker sides and underside (baked in its vertex colours, so it reads as a solid shape by
## day and at night: no flat yellow block) and a dark brown outline hull.
func _make_quest_arrow() -> Node3D:
	var holder := Node3D.new()
	holder.name = "PetQuestArrow"
	add_child(holder)
	var shape := PackedVector2Array(ARROW_SHAPE)
	var body := MeshInstance3D.new()
	body.name = "Arrow"
	body.mesh = quest_arrow_mesh(shape, ARROW_HALF, Color("ffd84a"), Color("e3a021"), Color("b8740f"))
	body.material_override = _arrow_material(false)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(body)
	var hull := MeshInstance3D.new()
	hull.name = "Outline"
	var rim := Geometry2D.offset_polygon(shape, ARROW_LINE, Geometry2D.JOIN_MITER)
	var c := Color("5b3410")
	hull.mesh = quest_arrow_mesh(rim[0] if not rim.is_empty() else shape, ARROW_HALF + ARROW_LINE, c, c, c)
	hull.material_override = _arrow_material(true)
	hull.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(hull)
	return holder


static func _arrow_material(outline: bool) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	# The outline hull is the arrow grown a little and drawn inside out (its back faces).
	mat.cull_mode = BaseMaterial3D.CULL_FRONT if outline else BaseMaterial3D.CULL_BACK
	return mat


## `shape` (x across, y along +z) extruded `half` up and down: top, side and bottom faces in
## their own colours, wound to face out.
static func quest_arrow_mesh(shape: PackedVector2Array, half: float, top: Color, side: Color, bottom: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris := Geometry2D.triangulate_polygon(shape)
	for k in range(0, tris.size(), 3):
		var a := shape[tris[k]]
		var b := shape[tris[k + 1]]
		var c := shape[tris[k + 2]]
		_arrow_tri(st, Vector3(a.x, half, a.y), Vector3(b.x, half, b.y), Vector3(c.x, half, c.y), Vector3.UP, top)
		_arrow_tri(st, Vector3(a.x, -half, a.y), Vector3(b.x, -half, b.y), Vector3(c.x, -half, c.y), Vector3.DOWN, bottom)
	var turn := 1.0 if _area(shape) > 0.0 else -1.0
	for k in shape.size():
		var p := shape[k]
		var q := shape[(k + 1) % shape.size()]
		var d := q - p
		var out := Vector3(d.y, 0, -d.x).normalized() * turn
		var p_hi := Vector3(p.x, half, p.y)
		var p_lo := Vector3(p.x, -half, p.y)
		var q_hi := Vector3(q.x, half, q.y)
		var q_lo := Vector3(q.x, -half, q.y)
		_arrow_tri(st, p_lo, q_lo, q_hi, out, side)
		_arrow_tri(st, p_lo, q_hi, p_hi, out, side)
	return st.commit()


static func _area(shape: PackedVector2Array) -> float:
	var sum := 0.0
	for k in shape.size():
		var p := shape[k]
		var q := shape[(k + 1) % shape.size()]
		sum += p.x * q.y - q.x * p.y
	return sum * 0.5


## One triangle facing `normal` (Godot's front faces wind clockwise as seen from the front).
static func _arrow_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, normal: Vector3, color: Color) -> void:
	if (b - a).cross(c - a).dot(normal) > 0.0:
		var swap := b
		b = c
		c = swap
	for v in [a, b, c]:
		st.set_color(color)
		st.set_normal(normal)
		st.add_vertex(v)


## Brings the hero's pet into this zone (once; also right after it is chosen at the keeper).
## None before one is chosen, and none in the 1v1 duels (PetData.allowed_in).
func spawn_pet() -> Pet:
	if is_instance_valid(pet) or hero == null or not Game.has_profile or Game.pet_id() == "" or not PetData.allowed_in(data):
		return pet
	pet = Pet.new()
	pet.setup_pet(hero, Game.pet_id())
	add_child(pet)
	return pet


## Where someone walking into this zone appears (the hero's arrival point).
func entrance() -> Vector3:
	return _start


## A portal takes the hero who stands this near it (metres) for PORTAL_SECONDS.
const PORTAL_REACH := 2.6
const PORTAL_SECONDS := 0.45
## Someone who came through a portal appears this far from it, on the map's side: the way on
## never leads back through it.
const ARRIVAL_GAP := 5.5
## The portals rest this long after an arrival: a thumb still on the stick or a step the
## wrong way does not send the hero straight back.
const ARRIVAL_REST := 3.0


## Where to appear after arriving from another zone.
func _spawn_for(from_zone: String) -> Vector3:
	for portal in portals:
		if String(portal.to) == from_zone:
			if is_town:
				return JapanVillage.ARRIVAL
			var p: Vector3 = portal.pos
			return p - Vector3(p.x, 0, p.z).normalized() * ARRIVAL_GAP
	return _start


func _make_portal(portal: Dictionary) -> void:
	var holder := Node3D.new()
	holder.name = "Portal_" + String(portal.to)
	holder.position = portal.pos
	add_child(holder)
	var color := Color("5baea7") if portal.level <= Game.profile.get("level", 1) else Color("c88789")
	MeshKit.part(holder, MeshKit.cylinder(), WorldArt._mat(Color("88989b")), Vector3(0, 0.12, 0), Vector3(2.2, 0.24, 2.2))
	for i in 2:
		var ring := MeshInstance3D.new()
		ring.mesh = MeshKit.torus()
		ring.material_override = WorldArt._mat(color, 0.1)
		var s := 1.95 - i * 0.5
		ring.scale = Vector3(s, s, s)
		ring.rotation_degrees = Vector3(90, 0, 0)
		ring.position = Vector3(0, 1.6, 0)
		ring.visibility_range_begin = 2.8
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		holder.add_child(ring)
		var tween := ring.create_tween().set_loops()
		tween.tween_property(ring, "rotation:z", TAU * (1 if i == 0 else -1), 8.0)
	# An open rune and a small jewel replace the opaque additive light column.
	var jewel := MeshKit.part(holder, MeshKit.sphere_low(), WorldArt._mat(color.lightened(0.15), 0.1),
		Vector3(0, 1.6, 0), Vector3(0.35, 0.65, 0.35))
	jewel.visibility_range_begin = 2.8
	jewel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var label := Label3D.new()
	label.text = "▶ " + String(portal.label)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.005
	label.font_size = 40
	label.outline_size = 9
	label.modulate = Color("e5eee3")
	label.position = Vector3(0, 3.2, 0)
	label.visibility_range_begin = 4.0
	label.visibility_range_end = 24.0
	holder.add_child(label)


func _add_warp(pos: Vector3, title: String) -> void:
	var stone := WarpStone.new()
	stone.position = pos
	add_child(stone)
	stone.setup("warp", "เสาวาร์ป", &"mage", title)
	npcs.append(stone)


func _add_npc(role: String, npc_name: String, class_id: StringName, title: String, pos: Vector3, model := "", facing := Vector3.INF) -> void:
	var npc := Npc.new()
	npc.position = pos
	add_child(npc)
	npc.setup(role, npc_name, class_id, title, model, Npc.LOOKS.get(role, {}))
	npc.face(_start if facing == Vector3.INF else facing)
	npcs.append(npc)


# ---------------------------------------------------------------------------
# Portals and interaction
# ---------------------------------------------------------------------------

func _check_portals(delta: float) -> void:
	if _portal_rest > 0.0:
		_portal_rest -= delta
		return
	var near := false
	for portal in portals:
		var d: Vector3 = hero.global_position - portal.pos
		d.y = 0.0
		if d.length() < PORTAL_REACH:
			near = true
			var reason := ZoneData.access_reason(portal.to, int(Game.profile.level), int(Game.paragon().level))
			if not reason.is_empty():
				if _portal_hold == 0.0:
					Game.say(reason, &"warning")
				_portal_hold = 0.001
				continue
			_portal_hold += delta
			if _portal_hold > PORTAL_SECONDS:
				_portal_hold = 0.0
				travel_requested.emit(portal.to)
				return
	if not near:
		_portal_hold = 0.0


func _update_interact() -> void:
	var best: Npc = null
	var best_d := Npc.RADIUS
	for npc in npcs:
		var d := (npc.global_position - hero.global_position)
		d.y = 0.0
		if d.length() < best_d:
			best_d = d.length()
			best = npc
	var label := ""
	current_interact = {}
	if best:
		label = "คุย: " + best.display_name
		current_interact = {"npc": best}
	elif gw_match != null and gw_match.hero_can_capture():
		# Standing on the castle's altar: hold it for a minute to take the castle.
		label = "ยึดแท่นปราสาท"
		current_interact = {"altar": true}
	for npc in npcs:
		if npc.role == "pet":
			npc.marker.visible = PetData.quest_open(Game.profile)
		if npc.role == "elder":
			var quest_id := QuestData.current_quest()
			npc.marker.visible = quest_id != "" and Game.quest_status(quest_id) in ["new", "ready"] and QuestData.unlock_problem(QuestData.get_quest(quest_id)) == ""
		if npc.role == "shop":
			npc.marker.visible = Tutorial.target == "shop"
		if StoryChapter2.ROLES.has(npc.role):
			npc.marker.visible = StoryChapter2.marker_for(npc.role)
		if npc.role == AscensionData.ROLE:
			npc.marker.visible = AscensionData.marker()
	interact_changed.emit(label)


func interact() -> void:
	if current_interact.has("altar") and gw_match != null:
		gw_match.start_hero_capture()
		return
	if current_interact.has("npc"):
		var npc: Npc = current_interact.npc
		npc.face(hero.global_position)
		npc_interact.emit(npc.role)


## How close a finger must land to a player on screen (canvas pixels, from its body line).
const TAP_SLOP := 56.0


## The world player (hunting here or in the party) drawn under a tap at `screen`, or null.
## The living hostile monster (a rival guild's fighter too) drawn under a tap at
## `screen`, or null: tapping it makes it the hero's target.
func mob_at(screen: Vector2) -> Mob:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return null
	var best: Mob = null
	var best_d := TAP_SLOP
	for node in get_tree().get_nodes_in_group("mobs"):
		var mob := node as Mob
		if mob == null or not is_instance_valid(mob) or not mob.visible or mob.is_dead() or mob.is_queued_for_deletion():
			continue
		# A castle gate is a tall door: a tap anywhere up its middle picks it.
		var d := tap_distance(camera, mob.global_position, CastleGate.HEIGHT if mob is CastleGate else 2.4, screen)
		if d < best_d:
			best_d = d
			best = mob
	return best


## How far (pixels) a tap at `screen` lands from a body standing at `feet`, `height` tall
## (INF when it is behind the camera).
static func tap_distance(camera: Camera3D, feet: Vector3, height: float, screen: Vector2) -> float:
	var low := feet + Vector3(0, 0.2, 0)
	var high := feet + Vector3(0, height, 0)
	if camera.is_position_behind(low) or camera.is_position_behind(high):
		return INF
	return Geometry2D.get_closest_point_to_segment(screen, camera.unproject_position(low), camera.unproject_position(high)).distance_to(screen)


func player_at(screen: Vector2) -> FieldPlayer:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return null
	var best: FieldPlayer = null
	var best_d := TAP_SLOP
	var people: Array = get_tree().get_nodes_in_group("world_players")
	people.append_array(companions)
	for node in people:
		var p := node as FieldPlayer
		if p == null or not is_instance_valid(p) or not p.visible or p.is_queued_for_deletion() or p.get_parent() != self:
			continue
		var feet := p.global_position + Vector3(0, 0.2 + p.visual.position.y, 0)
		var head := p.global_position + Vector3(0, 2.3 + p.visual.position.y, 0)
		if camera.is_position_behind(feet) or camera.is_position_behind(head):
			continue
		var a := camera.unproject_position(feet)
		var b := camera.unproject_position(head)
		var d := Geometry2D.get_closest_point_to_segment(screen, a, b).distance_to(screen)
		if d < best_d:
			best_d = d
			best = p
	return best


# ---------------------------------------------------------------------------
# Monsters, bosses, drops
# ---------------------------------------------------------------------------

## The monster camp the point is inside (or just outside), or {}.
func camp_near(point: Vector3) -> Dictionary:
	var best: Dictionary = {}
	var best_d := INF
	for camp in _camps:
		var d := Vector2(point.x - camp.pos.x, point.z - camp.pos.y).length()
		if d <= float(camp.radius) + 3.0 and d < best_d:
			best = camp
			best_d = d
	return best


func _camp_spot(camp: Dictionary) -> Vector3:
	var angle := rng.randf() * TAU
	var r := sqrt(rng.randf()) * (float(camp.radius) - 1.5)
	return Vector3(camp.pos.x + cos(angle) * r, 0, camp.pos.y + sin(angle) * r)


func _refill_camp(camp: Dictionary) -> void:
	var alive: Array = []
	for m in camp.mobs:
		if is_instance_valid(m) and not m.is_dead():
			alive.append(m)
	camp.mobs = alive
	if alive.size() < int(camp.count):
		_spawn_in_camp(camp, false)


func _spawn_in_camp(camp: Dictionary, initial: bool) -> void:
	var spot := _camp_spot(camp)
	# Monsters keep spawning while the hero stands in the camp, just not on top of them.
	if not initial and hero:
		for attempt in 6:
			if Vector2(hero.global_position.x - spot.x, hero.global_position.z - spot.z).length() >= 6.0:
				break
			spot = _camp_spot(camp)
	var ids: Array = camp.monsters
	var mob := Mob.new()
	var level := rng.randi_range(int(camp.levels[0]), int(camp.levels[1]))
	mob.setup(ids[rng.randi() % ids.size()], level, spot, hero)
	mob.position = spot + Vector3(0, 0.3, 0)
	add_child(mob)
	camp.mobs.append(mob)


## Organic ground clearings are baked into Scenery.ground. Low stones and a
## readable wooden sign identify encounters without drawing UI rings on grass.
func _make_camp_marker(camp: Dictionary) -> void:
	var holder := Node3D.new()
	holder.name = "Camp"
	holder.position = Vector3(camp.pos.x, 0, camp.pos.y)
	add_child(holder)
	WorldArt.camp_details(holder, StringName(data.theme), float(camp.radius), int(camp.pos.x * 17 + camp.pos.y * 31))
	# Signpost on the side facing the village.
	var sign_pos := Vector3(-float(camp.radius) + 1.0, 0, 0)
	MeshKit.part(holder, MeshKit.cylinder(), MeshKit.toon(Color("7a5230")), sign_pos + Vector3(0, 1.1, 0), Vector3(0.16, 2.2, 0.16))
	MeshKit.part(holder, MeshKit.box(), MeshKit.toon(Color("a8763e")), sign_pos + Vector3(0, 2.1, 0), Vector3(1.9, 0.7, 0.14))
	var label := Label3D.new()
	label.text = "%s\nLv.%d-%d" % [camp.name, camp.levels[0], camp.levels[1]]
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.0065
	label.font_size = 40
	label.outline_size = 9
	label.modulate = Color("fff0d6")
	label.position = sign_pos + Vector3(0, 3.1, 0)
	label.visibility_range_end = 30.0
	holder.add_child(label)


## How close the hero may stand to the field boss and still see the world players'
## kill of it happen elsewhere: closer, their try of this slot does not happen here.
const BOSS_WATCH := 45.0
## How often the field boss's world state is looked at (seconds).
const BOSS_LOOK := 0.5


## The field boss (BossWorld): up in the world, it stands at its spot (full HP) from the
## moment the hero comes; down, its sign shows who took it and when it is back, and it
## comes back at that moment, told to the field. A world players' kill (BossWorld.ai_kill)
## that comes while it stands here takes it away when nobody fights or watches it,
## otherwise it does not happen on this screen (BossWorld.hold).
func _tick_boss(delta: float) -> void:
	if not data.has("boss") or int(Game.paragon().level) < int(data.boss.get("star",0)):
		return
	if not BossWorld.has_boss(zone_id):
		_tick_boss_local(delta)
		return
	_boss_timer -= delta
	if _boss_timer > 0.0:
		return
	_boss_timer = BOSS_LOOK
	var t := WorldPresence.clock()
	var s := BossWorld.state(zone_id, t)
	if _boss != null and is_instance_valid(_boss) and not _boss.is_dead():
		if bool(s.alive) or float(s.killed_at) < _boss_since:
			return
		# The world says somebody brought it down after it came here.
		if _boss.hp < _boss.max_hp or _boss.hostile or _hero_near_boss():
			BossWorld.hold(zone_id, t)
			return
		var gone := _boss
		_boss = null
		gone.queue_free()
		_boss_seen_down = true
		_boss_sign_in = 0.0
		Game.say("%s ถูก %s ปราบแล้ว" % [s.name, BossWorld.killer_text(s)], &"info")
		return
	if _boss != null and (not is_instance_valid(_boss) or _boss.is_dead()):
		_boss = null
	if not bool(s.alive):
		_boss_seen_down = true
		return
	_spawn_field_boss(_boss_seen_down)
	_boss_seen_down = false


## The zone boss of a field BossWorld does not keep (none today): its own timer.
func _tick_boss_local(delta: float) -> void:
	if _boss != null and is_instance_valid(_boss) and not _boss.is_dead():
		return
	_boss_timer -= delta
	if _boss_timer > 0.0:
		return
	_boss_timer = float(data.boss.respawn)
	_spawn_field_boss(true)


func _spawn_field_boss(tell: bool) -> void:
	var info: Dictionary = data.boss
	var mob := Mob.new()
	mob.setup(info.monster, int(info.level), _boss_spot, hero)
	mob.position = _boss_spot + Vector3(0, 0.3, 0)
	add_child(mob)
	_boss = mob
	_boss_since = WorldPresence.clock()
	_boss_sign_in = 0.0
	if tell:
		var title := String(MonsterData.get_monster(info.monster).name)
		Game.say("บอส %s ปรากฏตัวแล้ว!" % title, &"warning")
		if BossWorld.has_boss(zone_id):
			Announcer.show("บอส %s เกิดใหม่ที่%sแล้ว!" % [title, data.name], "rare")


func _hero_near_boss() -> bool:
	if not is_instance_valid(hero) or not is_instance_valid(_boss):
		return false
	var d := hero.global_position - _boss.global_position
	return Vector2(d.x, d.z).length() <= BOSS_WATCH


## The sign at the boss spot and nothing else: once a second, only while the boss is
## down in the world and not standing here (a mirror's boss included).
func _tick_boss_sign(delta: float) -> void:
	_boss_sign_in -= delta
	if _boss_sign_in > 0.0:
		return
	_boss_sign_in = 1.0
	if not data.has("boss") or not BossWorld.has_boss(zone_id):
		return
	var t := WorldPresence.clock()
	var s := BossWorld.state(zone_id, t)
	var here := _boss != null and is_instance_valid(_boss) and not _boss.is_dead()
	if not here and sync != null and sync.is_mirror():
		for m in sync.mirrors.values():
			if is_instance_valid(m) and m is MirrorMob and bool((m as Node).get_meta("field_boss", false)) and not (m as Mob).is_dead():
				here = true
				break
	if bool(s.alive) or here:
		if _boss_sign != null:
			_boss_sign.visible = false
		return
	if _boss_sign == null:
		_make_boss_sign()
	_boss_sign.visible = true
	_boss_sign_label.text = "%s\nถูก %s ปราบ%s\nเกิดใหม่ใน %s" % [s.name, BossWorld.killer_text(s),
		BossWorld.ago_text(t - float(s.killed_at)), BossWorld.clock_text(float(s.respawn_at) - t)]


func _make_boss_sign() -> void:
	_boss_sign = Node3D.new()
	_boss_sign.name = "BossSign"
	_boss_sign.position = _boss_spot
	add_child(_boss_sign)
	MeshKit.part(_boss_sign, MeshKit.cylinder(), MeshKit.toon(Color("6b4426")), Vector3(0, 1.2, 0), Vector3(0.18, 2.4, 0.18))
	MeshKit.part(_boss_sign, MeshKit.box(), MeshKit.toon(Color("9a6a36")), Vector3(0, 2.3, 0), Vector3(2.6, 1.1, 0.16))
	MeshKit.part(_boss_sign, MeshKit.box(), MeshKit.toon(Color("c23a2a")), Vector3(0, 2.95, 0), Vector3(2.7, 0.14, 0.18))
	_boss_sign_label = Label3D.new()
	_boss_sign_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_boss_sign_label.pixel_size = 0.011
	_boss_sign_label.font_size = 40
	_boss_sign_label.outline_size = 14
	_boss_sign_label.modulate = Color("ffe3c4")
	_boss_sign_label.position = Vector3(0, 4.0, 0)
	_boss_sign_label.visibility_range_end = 60.0
	_boss_sign.add_child(_boss_sign_label)


## The field boss fell here: who took it (the most damage: the hero's side, a real
## player of this zone, a world player), kept by BossWorld (and the save); the zone's
## host tells the server so every real player sees the same.
func _field_boss_fell(mob: Mob) -> void:
	if not BossWorld.has_boss(zone_id):
		return
	var who := _field_boss_killer(mob)
	BossWorld.record_kill(zone_id, String(who.name))
	_boss_seen_down = true
	_boss_sign_in = 0.0
	if Online.is_online() and not (mob is MirrorMob) and (sync == null or not sync.is_mirror()):
		Online.send("boss_kill", {"zone": String(zone_id), "by": String(who.id), "ai": String(who.ai)})


## {name, id (a real player's online id, "" for this game's hero), ai (a world player's
## name when one took it)}.
func _field_boss_killer(mob: Mob) -> Dictionary:
	var hero_name := String(Game.profile.get("name", "")) if Game.has_profile else ""
	var mine := Online.my_id() if Online.is_online() else ""
	var share: Dictionary = {}
	if mob is MirrorMob:
		var d: Variant = mob.get_meta("dead_data", {})
		if d is Dictionary and (d as Dictionary).get("share") is Dictionary:
			share = (d.share as Dictionary).duplicate()
		if share.is_empty() and d is Dictionary and String((d as Dictionary).get("killer", "")) != "":
			share[String(d.killer)] = 1
	else:
		share[mine] = mob.party_damage
		if sync != null and sync.is_host():
			var eid := int(mob.get_meta("eid", 0))
			for id in sync._share.get(eid, {}):
				share[String(id)] = int(sync._share[eid][id])
	var best_id := ""
	var best := -1
	for id in share:
		if int(share[id]) > best:
			best = int(share[id])
			best_id = String(id)
	var top_ai := ""
	var top_ai_dealt := 0
	for n in mob.world_dealt:
		if int(mob.world_dealt[n]) > top_ai_dealt:
			top_ai_dealt = int(mob.world_dealt[n])
			top_ai = String(n)
	if top_ai != "" and top_ai_dealt > best:
		return {"name": top_ai, "id": "", "ai": top_ai}
	if best_id == "" or best_id == mine:
		return {"name": hero_name, "id": "", "ai": ""}
	var p := Online.player(best_id)
	return {"name": Online.display_name(p) if not p.is_empty() else hero_name, "id": best_id, "ai": ""}


## The world boss (WorldEvents.boss_now): in its window, in the field of the day, the
## field's own boss once more at BOSS_HP_SCALE HP beside the boss spot, named บอสโลก.
## Spawned once a window: defeated, the day's flag (WorldEvents.flag_key) keeps it down.
func _tick_world_boss() -> void:
	if not data.has("boss") or bool(data.get("arena", false)) or not Game.has_profile:
		return
	if _wboss != null and is_instance_valid(_wboss) and not _wboss.is_dead():
		return
	var event := WorldEvents.boss_now(WorldPresence.clock())
	if event.is_empty() or StringName(event.zone) != zone_id or Game.profile.flags.has(WorldEvents.flag_key(int(event.day))):
		return
	if int(Game.paragon().level) < int(data.boss.get("star", 0)):
		return
	var info: Dictionary = data.boss
	var mob := Mob.new()
	mob.setup(info.monster, int(info.level), _boss_spot, hero)
	mob.template = mob.template.duplicate()
	mob.template["name"] = "%s %s" % [WorldEvents.NAME_BOSS, String(mob.template.name)]
	mob.max_hp = int(float(mob.max_hp) * WorldEvents.BOSS_HP_SCALE)
	mob.hp = mob.max_hp
	mob.set_meta("world_boss", int(event.day))
	mob.position = _boss_spot + Vector3(4.0, 0.3, 2.0)
	add_child(mob)
	# Its special moves (telegraphed) and roars live on a WorldBoss node.
	var special := WorldBoss.new()
	special.setup(mob, self)
	mob.add_child(special)
	_wboss = mob
	banner_requested.emit("%s ปรากฏตัวแล้ว!" % String(mob.template.name))
	Game.say("%s ปรากฏตัวแล้ว!" % String(mob.template.name), &"warning")


## The world boss is down: the day's window is spent (Game.world_boss_defeated for the
## achievements); the hero that fought it is paid the bounty (WorldEvents.boss_gold), the
## forge jewels of its progress (boss_jewels) and a piece for its class goes into the bag
## (boss_piece; on the ground when the bag is full).
func _on_world_boss_died(mob: Mob) -> void:
	Game.profile.flags[WorldEvents.flag_key(int(mob.get_meta("world_boss", 0)))] = 1
	Game.mark_dirty()
	if mob.party_share() <= 0.0:
		return
	var level := int(Game.profile.level)
	var stars := int(Game.paragon().level)
	var gold := WorldEvents.boss_gold(level)
	Game.add_gold(gold)
	var got: PackedStringArray = ["%s เหรียญ" % PlayerStall.thousands(gold)]
	# Sure jewels: a Santa jewel boost raises their count, as a boss's.
	var jewels := WorldEvents.boss_jewels(level, stars)
	for id in jewels:
		var jewel := ItemData.jewel(String(id), SantaBox.jewel_n(int(jewels[id])))
		if Game.give_or_store(jewel):
			got.append("%s x%d" % [ItemData.name_of(jewel), int(jewel.count)])
	var zone_name := String(data.get("name", ""))
	banner_requested.emit("ปราบบอสโลกที่ %s แล้ว! +%s เหรียญ" % [zone_name, PlayerStall.thousands(gold)])
	Game.say("ปราบบอสโลกที่ %s แล้ว! ได้รับ %s" % [zone_name, " · ".join(got)], &"info")
	# A Santa item boost (SantaBox.copies) may add copies of the sure piece.
	for c in SantaBox.copies(rng):
		var item := WorldEvents.boss_piece(ItemData.drop_class(Game.class_id(), rng), level, stars, rng)
		if Game.add_item(item):
			Game.say("บอสโลกทิ้ง %s%s" % [String(item.get("name", "")), _tag_text(item)], &"info")
		else:
			_spawn_loot(item, 0, mob.global_position)
	if Game.has_signal("world_boss_defeated"):
		Game.emit_signal("world_boss_defeated", Game.current_zone)


## พญานาค (LoyKrathong.naga_now): on the Loy Krathong night, in its windows, in every
## levelling field, the field boss's stats at LoyKrathong.NAGA_HP times its HP, drawn as
## the Naga (CelestialDragon "naga") rising beside the boss spot in a ring of rippling
## water, with the world boss's special moves; the world players hunting here join in
## (FieldPlayer._world_boss). Once a window: brought down, flags[NAGA_FLAG] keeps it down;
## when the window ends it sinks back.
func _tick_naga() -> void:
	if not Game.has_profile or is_town or is_pvp or is_tower or not data.has("boss") or not WorldEvents.golden_field(data):
		return
	var event := LoyKrathong.naga_now(WorldPresence.clock())
	if _naga != null and is_instance_valid(_naga) and not _naga.is_dead():
		if event.is_empty() or int(event.window) != int(_naga.get_meta("naga", -1)):
			Game.say("%sดำกลับลงน้ำไปแล้ว" % LoyKrathong.NAGA_NAME, &"info")
			_naga.queue_free()
			_naga = null
		return
	if event.is_empty() or LoyKrathong.naga_done(int(event.window)):
		return
	if int(Game.paragon().level) < int(data.boss.get("star", 0)):
		return
	var info: Dictionary = data.boss
	var mob := Mob.new()
	var spot := _boss_spot + Vector3(-6.0, 0, 4.0)
	mob.setup(info.monster, int(info.level), spot, hero)
	mob.template = mob.template.duplicate()
	mob.template["name"] = LoyKrathong.NAGA_NAME
	# (Its own body, not the field boss's: CelestialDragonVisual.make looks at these first.)
	for look in ["toon", "shade", "beast", "yaksha", "naga", "folk", "bird"]:
		mob.template.erase(look)
	mob.template["celestial"] = "naga"
	mob.template["height"] = LoyKrathong.NAGA_HEIGHT
	mob.template["boss"] = true
	mob.is_boss = true
	mob.max_hp = int(float(mob.max_hp) * LoyKrathong.NAGA_HP)
	mob.hp = mob.max_hp
	mob.set_meta("naga", int(event.window))
	mob.set_meta("world_boss", int(event.window))
	mob.position = spot + Vector3(0, 0.3, 0)
	add_child(mob)
	var special := WorldBoss.new()
	special.setup(mob, self)
	mob.add_child(special)
	if mob._label:
		mob._label.modulate = LoyKrathong.NAGA_COLOR
		mob._label.visibility_range_end = 40.0
	LoyKrathongPier.water_ring(mob)
	_naga = mob
	banner_requested.emit("%sขึ้นจากน้ำแล้ว!" % LoyKrathong.NAGA_NAME)
	Game.say("%sขึ้นจากน้ำที่ %s! เหลือเวลา %d นาที" % [LoyKrathong.NAGA_NAME, String(data.get("name", "")), maxi(1, int(ceil((float(event.until) - WorldPresence.clock()) / 60.0)))], &"warning")


## The Naga is down: its window is spent; the hero's side gets the bounty, its scales,
## festival pieces and points, and a roll for rares (told to the server).
func _on_naga_died(mob: Mob) -> void:
	Game.profile.flags[LoyKrathong.NAGA_FLAG] = int(mob.get_meta("naga", -1))
	Game.mark_dirty()
	if mob == _naga:
		_naga = null
	if mob.party_share() <= 0.0:
		return
	var from := mob.global_position
	var gold := LoyKrathong.NAGA_GOLD_PER_10 * maxi(1, int(Game.profile.level) / 10)
	_spawn_loot({}, gold, from)
	var drops := LoyKrathong.naga_drops(_loyk_rng, true)
	for item in drops.items:
		_spawn_loot(item, 0, from)
	LoyKrathong.add_points(LoyKrathong.NAGA_POINTS)
	VfxKit.sparks(self, from + Vector3(0, 1.5, 0), LoyKrathong.NAGA_COLOR, 48, 7.0, 1.2)
	var jackpot: Dictionary = drops.jackpot
	if not jackpot.is_empty():
		Game.screen_flash.emit(LoyKrathong.NAGA_COLOR, 0.25)
		Announcer.broadcast("%s ปราบ%sได้ %s!" % [String(Game.profile.get("name", "")), LoyKrathong.NAGA_NAME, ItemData.name_of(jackpot)], "jackpot")
	var text := "%s ปราบ%sแล้ว! เกล็ดพญานาคร่วงลงมา" % [String(Game.profile.get("name", "")), LoyKrathong.NAGA_NAME]
	banner_requested.emit("ปราบ%sแล้ว! +%d เหรียญ +%d แต้มลอยกระทง" % [LoyKrathong.NAGA_NAME, gold, LoyKrathong.NAGA_POINTS])
	Game.say(text, &"quest")
	Game.world_chat.emit("ประกาศ", text, LoyKrathong.NAGA_COLOR)


## The Loy Krathong festival's materials (LoyKrathong.kill_drops), on their own RNG.
func _loyk_drop(mob: Mob, from: Vector3) -> void:
	var kind := ""
	if mob == _wboss or mob.has_meta("world_boss"):
		kind = "world_boss"
	elif mob.has_meta("golden"):
		kind = "golden"
	elif mob.is_boss:
		kind = "boss"
	elif bool(mob.template.get("elite", false)):
		kind = "elite"
	var zone := data
	if is_town or is_pvp or is_tower:
		zone = {}
	for item in LoyKrathong.kill_drops(zone, kind, _drop_fortune(), WorldPresence.clock(), _loyk_rng):
		_spawn_loot(item, 0, from)


## Seconds left of its window below which the golden monster does not come any more.
const GOLDEN_LATE := 20.0

## The golden monster (WorldEvents.golden_now): in its window, in every levelling field
## (WorldEvents.golden_field), a gilded monster of the field in the window's camp
## (WorldEvents.golden_pick), GOLDEN_HP times the HP, named มอนทองคำ, with a sparkle.
## Once a window: killed (profile.flags[GOLDEN_FLAG]) it stays down; when the window
## ends it runs off. Its spot rolls on _event_rng so the zone's seeded rolls stay put.
func _tick_golden() -> void:
	if not Game.has_profile or is_town or is_pvp or is_tower or not WorldEvents.golden_field(data) or _camps.is_empty():
		return
	var event := WorldEvents.golden_now(WorldPresence.clock())
	if _golden != null and is_instance_valid(_golden) and not _golden.is_dead():
		if event.is_empty() or int(event.window) != int(_golden.get_meta("golden", -1)):
			Game.say("%s หนีไปแล้ว!" % WorldEvents.NAME_GOLDEN, &"info")
			_golden.queue_free()
			_golden = null
		return
	if event.is_empty():
		return
	var window := int(event.window)
	if window == _golden_window or int(Game.profile.flags.get(WorldEvents.GOLDEN_FLAG, -1)) == window:
		return
	if int(Game.paragon().level) < int(data.get("star", 0)):
		return
	# A hero who comes at the very end is not called to one that runs off at once.
	var left := float(event.until) - WorldPresence.clock()
	if left < GOLDEN_LATE:
		return
	var camp: Dictionary = _camps[WorldEvents.golden_pick(window, zone_id, _camps.size(), 1).x]
	var ids: Array = camp.monsters
	var pick := WorldEvents.golden_pick(window, zone_id, _camps.size(), ids.size())
	var angle := _event_rng.randf() * TAU
	var r := sqrt(_event_rng.randf()) * maxf(0.5, float(camp.radius) - 1.5)
	var spot := Vector3(camp.pos.x + cos(angle) * r, 0, camp.pos.y + sin(angle) * r)
	var mob := Mob.new()
	mob.setup(ids[pick.y], int(camp.levels[1]), spot, hero)
	mob.template = mob.template.duplicate()
	mob.template["name"] = WorldEvents.NAME_GOLDEN
	mob.template["tint"] = WorldEvents.GOLDEN_COLOR
	mob.max_hp = int(float(mob.max_hp) * WorldEvents.GOLDEN_HP)
	mob.hp = mob.max_hp
	mob.set_meta("golden", window)
	mob.position = spot + Vector3(0, 0.3, 0)
	add_child(mob)
	_golden_window = window
	_golden = mob
	# A gold label seen from afar and a looping sparkle round it.
	if mob._label:
		mob._label.modulate = WorldEvents.GOLDEN_COLOR
		mob._label.visibility_range_end = 26.0
	var sparkle := VfxKit.buff_emitter(mob, WorldEvents.GOLDEN_COLOR)
	sparkle.name = "GoldenSparkle"
	sparkle.emitting = true
	var text := "%s ปรากฏตัวที่ %s (%s)! เหลือเวลา %s" % [WorldEvents.NAME_GOLDEN, String(camp.name), String(data.get("name", "")),
			"%d นาที" % roundi(left / 60.0) if left >= 90.0 else "%d วินาที" % int(left)]
	banner_requested.emit("%s ปรากฏตัวแล้ว!" % WorldEvents.NAME_GOLDEN)
	Game.say(text, &"quest")
	Game.world_chat.emit("ประกาศ", text, WorldEvents.GOLDEN_COLOR)


## The golden monster is down: its window is spent, and the hero that beat it (most of
## the damage) gets a pile of gold (WorldEvents.golden_gold), a purple and a pink
## jewel and a chaos jewel at GOLDEN_CHAOS (on _event_rng).
func _on_golden_died(mob: Mob) -> void:
	Game.profile.flags[WorldEvents.GOLDEN_FLAG] = int(mob.get_meta("golden", -1))
	Game.mark_dirty()
	if mob == _golden:
		_golden = null
	if mob.party_share() < 0.5:
		Game.world_chat.emit("ประกาศ", "%s ถูกปราบแล้ว!" % WorldEvents.NAME_GOLDEN, WorldEvents.GOLDEN_COLOR)
		return
	Game.daily_progress("golden")
	DragonHunt.on_golden()
	var from := mob.global_position
	var gold := WorldEvents.golden_gold(data)
	_spawn_loot({}, gold, from)
	for item in golden_drops(_event_rng):
		_spawn_loot(item, 0, from)
	VfxKit.sparks(self, from + Vector3(0, 1.0, 0), WorldEvents.GOLDEN_COLOR, 40, 6.0, 1.0)
	var text := "%s ปราบ%sแล้ว! ทองตกเป็นกอง %d เหรียญ" % [String(Game.profile.get("name", "")), WorldEvents.NAME_GOLDEN, gold]
	banner_requested.emit("ปราบ%sแล้ว! +%d เหรียญ" % [WorldEvents.NAME_GOLDEN, gold])
	Game.say(text, &"quest")
	Game.world_chat.emit("ประกาศ", text, WorldEvents.GOLDEN_COLOR)


## The golden monster's items (its gold aside): a purple and a pink jewel always, a chaos
## jewel at GOLDEN_CHAOS.
## A Santa jewel boost (SantaBox) raises the sure jewels' count and the chance.
static func golden_drops(roll: RandomNumberGenerator) -> Array:
	var out: Array = [ItemData.jewel("purple", SantaBox.jewel_n(1)), ItemData.jewel("pink", SantaBox.jewel_n(1))]
	if roll.randf() < SantaBox.jewel(WorldEvents.GOLDEN_CHAOS):
		out.append(ItemData.jewel("chaos"))
	return out


## This field's own boss (or a party member's mirror of it, EntitySync): its drop table.
func _is_field_boss(mob: Mob) -> bool:
	return mob == _boss or (mob is MirrorMob and bool(mob.get_meta("field_boss", false)))


## EntitySync: another real player hosts this zone's monsters. Ours go away (no loot,
## nothing respawns) until the mirror ends.
func enter_shared_mirror() -> void:
	for child in get_children():
		var mob := child as Mob
		if mob == null or mob is MirrorMob or mob is GuildFighter or mob is CastleGate or mob.is_queued_for_deletion():
			continue
		mob.queue_free()
	for camp in _camps:
		camp.mobs = []
	_boss = null
	_wboss = null
	_naga = null
	_golden = null
	if is_instance_valid(hero) and hero.target != null and (not is_instance_valid(hero.target) or hero.target.is_queued_for_deletion()):
		hero.set_target(null)


## The mirror ended (the link broke or nobody else is left here): the camps fill up
## again at once and the boss comes back soon.
func leave_shared_mirror() -> void:
	if is_town or not is_inside_tree():
		return
	for camp in _camps:
		_refill_camp(camp)
		while (camp.mobs as Array).size() < int(camp.count):
			_spawn_in_camp(camp, true)
	_boss_timer = minf(_boss_timer, 1.0 if BossWorld.has_boss(zone_id) else 3.0)
	if is_instance_valid(hero) and hero.target != null and (not is_instance_valid(hero.target) or hero.target.is_queued_for_deletion()):
		hero.set_target(null)


## EntitySync: the old host left and this game hosts now; [param mob] (already in the
## zone) is one of its monsters, taken over as it stood. It is the field's boss, the world
## boss (its special moves) or the golden monster (its sparkle) again, or counts for the
## camp it lives in, so the camps do not fill up past their count.
func adopt_shared(mob: Mob, kind: String) -> void:
	match kind:
		"field_boss":
			_boss = mob
			_boss_since = WorldPresence.clock()
		"world_boss":
			_wboss = mob
			var special := WorldBoss.new()
			special.setup(mob, self)
			mob.add_child(special)
		"golden":
			_golden = mob
			_golden_window = int(mob.get_meta("golden", -1))
			if mob._label:
				mob._label.modulate = WorldEvents.GOLDEN_COLOR
				mob._label.visibility_range_end = 26.0
			var sparkle := VfxKit.buff_emitter(mob, WorldEvents.GOLDEN_COLOR)
			sparkle.name = "GoldenSparkle"
			sparkle.emitting = true
		"rare":
			if RareDragon.of(self) != null:
				RareDragon.of(self).adopt(mob)
		"fox":
			if FoxRaid.of(self) != null:
				FoxRaid.of(self).adopt(mob)
		_:
			for camp in _camps:
				if Vector2(mob.home.x - float(camp.pos.x), mob.home.z - float(camp.pos.y)).length() <= float(camp.radius) + 1.0:
					if (camp.mobs as Array).size() < int(camp.count):
						camp.mobs.append(mob)
					break


## EntitySync: the take-over is done. The camps fill up at the usual pace (no burst of
## fresh monsters next to the taken-over ones) and a boss that was not there comes back
## on its timer.
func resume_shared_takeover() -> void:
	if is_town or not is_inside_tree():
		return
	# A boss the world keeps (BossWorld) comes back on the world's clock; the rest on a timer.
	if (_boss == null or not is_instance_valid(_boss)) and data.has("boss") and not BossWorld.has_boss(zone_id):
		_boss_timer = maxf(_boss_timer, float(data.boss.get("respawn", 60.0)) * 0.5)
	_spawn_timer = minf(_spawn_timer, SPAWN_INTERVAL)
	if is_instance_valid(hero) and hero.target != null and (not is_instance_valid(hero.target) or hero.target.is_queued_for_deletion()):
		hero.set_target(null)


## Phase 1 and 2 of a boss: a handful of the field's monsters join the fight.
func _on_boss_phase(boss: Mob, _phase: int) -> void:
	var ids: Array = (data.get("boss", {}) as Dictionary).get("helpers", [])
	var own := not ids.is_empty()
	if not own:
		ids = []
		for camp in data.get("camps", []):
			ids.append_array(camp.monsters)
	if ids.is_empty():
		return
	for i in 3:
		var angle := TAU * float(i) / 3.0 + rng.randf()
		var spot := boss.global_position + Vector3(cos(angle), 0, sin(angle)) * 4.5
		var add := Mob.new()
		add.setup(ids[rng.randi() % ids.size()], maxi(1, boss.level - 4), spot, hero)
		add.position = spot + Vector3(0, 0.3, 0)
		if own:
			add.set_meta("summoned", true)
		add_child(add)
		add.hostile = true
		VfxKit.shockwave(self, spot + Vector3(0, 0.1, 0), Color("ffd84a"), 2.0)


func _on_mob_died(mob: Mob) -> void:
	if mob is Rival or mob is CastleGate:
		if is_instance_valid(hero) and hero.target == mob:
			hero.set_target(null)
		return
	if is_instance_valid(hero) and hero.target == mob:
		hero.set_target(null)
	if mob == _wboss or (mob is MirrorMob and mob.has_meta("world_boss")):
		_on_world_boss_died(mob)
	if _is_field_boss(mob):
		_field_boss_fell(mob)
	if mob.has_meta("golden"):
		_on_golden_died(mob)
	if mob.has_meta("naga"):
		_on_naga_died(mob)
	if mob.has_meta(RareDragon.META) and RareDragon.of(self) != null:
		RareDragon.of(self).died(mob)
	if mob.has_meta(FoxShrineData.META) and FoxRaid.of(self) != null:
		# Its prizes are FoxRaid's alone: no field loot.
		FoxRaid.of(self).died(mob)
		return
	if mob.monster_id == FoxShrineData.SPIRIT:
		return
	# A world player's kill is its own: the hero earns EXP by its share of the damage,
	# and the kill (loot, quests) only when it dealt most of it.
	var share := mob.party_share()
	if share <= 0.0:
		return
	_kills += 1
	var region_boost := 1.0 + maxf(0.0, float(data.get("gear_star",0)) / 25.0)
	# In a party the EXP is shared by everyone in it (Game.share_party_exp).
	var exp_gain := Game.share_party_exp(float(mob.stats.exp) * region_boost * share, int(mob.level))
	Game.add_exp(exp_gain)
	BattleVfx.floating_text(self, mob.global_position + Vector3(0, mob.visual.height + 1.0, 0), ("+%d EXP ปาร์ตี้" if not Game.party().is_empty() else "+%d EXP") % exp_gain, Color("66e0ff"), 0.8)
	if share < 0.5:
		return
	Game.report_kill(mob.monster_id, mob.is_boss, mob.level)
	_drop_loot(mob)


func _drop_loot(mob: Mob) -> void:
	var from := mob.global_position
	# Weekend gold bonus (WorldEvents) on every kill's drop.
	var gold: int = int(mob.stats.gold * rng.randf_range(0.7, 1.4) * WorldEvents.gold_multiplier(WorldPresence.clock()))
	_spawn_loot({}, gold, from)
	if bool(data.get("underworld_loot", false)):
		_underworld_loot(mob, from)
		return
	_drop_jewels(from)
	_weekly_drop(mob, from)
	_loyk_drop(mob, from)
	# The Christmas festival's gift boxes (Christmas.kill_drops), on the festival RNG.
	for item in Christmas.kill_drops(data if not (is_town or is_pvp or is_tower) else {}, mob.is_boss or mob == _wboss or mob.has_meta("world_boss"), WorldPresence.clock(), _loyk_rng):
		_spawn_loot(item, 0, from)
	_book_drop(mob, from)
	var boss := mob.is_boss
	var class_id := Game.class_id()
	# The two ★200-300 fields share one table (EndgameFields).
	if bool(data.get("endgame_loot", false)):
		_endgame_loot(mob, from)
		return
	# ดินแดนเทวาลัย has its own table (HeavenRealmData.kill_drops).
	if bool(data.get("heaven_loot", false)):
		_heaven_loot(mob, from)
		return
	# เกาะลอยฟ้าเทพมังกร has its own table (SkyIsleLoot).
	if bool(data.get("sky_isle_loot", false)):
		_sky_isle_loot(mob, from)
		return
	if StarProgression.is_region(zone_id):
		_star_loot(mob, from)
		return
	# Rich zones (the Lv.100 void) override the default drop odds.
	var loot: Dictionary = data.get("loot", {})
	var boost := float(loot.get("rarity_boost", 0.0))
	var luck := 1.0 + _drop_fortune()
	if boss:
		# The field's own boss follows its drop table: its own slots and chase
		# pieces with a pity counter. Tower / arena bosses do not.
		var table := _is_field_boss(mob) and BossLootData.has(mob.monster_id)
		var best := maxi(1, int(loot.get("boss_min_rarity", 3 if loot.has("boss_items") else 1)))
		for i in int(loot.get("boss_items", 3)):
			var rarity := maxi(1, ItemData.roll_rarity(rng, maxf(0.3, boost * 5.0)))
			if i < 2:
				rarity = maxi(rarity, best)
			var slot := BossLootData.slot_for(mob.monster_id, i) if table else ""
			# A Santa item boost may add copies of each sure piece (SantaBox.copies).
			for c in SantaBox.copies(rng):
				_spawn_loot(ItemData.generate(_gear_level(mob, loot), ItemData.drop_class(class_id, rng), rng, rarity, slot), 0, from)
		if table:
			_boss_chase(mob, from, class_id, loot)
		if int(mob.level) >= ItemData.WING_DROP_LEVEL and rng.randf() < SantaBox.gear(float(loot.get("boss_wing", WING_DROP_RATE)) * luck):
			_spawn_loot(ItemData.wings(rng, String(ItemData.drop_class(class_id, rng))), 0, from)
			Game.say("ปีกเทพตกจากบอส!", &"quest")
		if int(loot.get("boss_shards", 0)) > 0:
			var n := SantaBox.jewel_n(rng.randi_range(int(loot.boss_shards) / 2, int(loot.boss_shards)))
			Game.tower_add_shards(n)
			Game.say("ผลึกห้วงวิบัติ +%d" % n, &"quest")
		var top := mob.level >= 100
		_spawn_loot(ItemData.potion("hp_xl" if top else "hp_m", SantaBox.gear_n(3)), 0, from)
		_spawn_loot(ItemData.potion("mp_xl" if top else "mp_m", SantaBox.gear_n(2)), 0, from)
		return
	if rng.randf() < SantaBox.gear(float(loot.get("gear", DROP_RATE_GEAR)) * luck):
		var item := ItemData.generate(_gear_level(mob, loot), ItemData.drop_class(class_id, rng), rng, ItemData.roll_rarity(rng, boost) if boost > 0.0 else -1)
		_spawn_loot(item, 0, from)
	if rng.randf() < SantaBox.gear(float(loot.get("potion", DROP_RATE_POTION)) * luck):
		var tier := "s" if mob.level < 9 else ("m" if mob.level < 22 else "l")
		if mob.level >= 100:
			tier = "xl" if rng.randf() < 0.7 else "xxl"
		_spawn_loot(ItemData.potion(("hp_" if rng.randf() < 0.6 else "mp_") + tier, 1), 0, from)
	if float(loot.get("shard", 0.0)) > 0.0 and rng.randf() < SantaBox.jewel(float(loot.shard) * luck):
		Game.tower_add_shards(1)
		BattleVfx.floating_text(self, from + Vector3(0, 1.6, 0), "ผลึกห้วงวิบัติ +1", Color("c58aff"), 0.9)
	if float(loot.get("wing", 0.0)) > 0.0 and rng.randf() < SantaBox.gear(float(loot.wing) * luck):
		_spawn_loot(ItemData.wings(rng, String(ItemData.drop_class(class_id, rng))), 0, from)
		Game.say("ปีกเทพตกจากมอนสเตอร์!", &"quest")


## Skill books (SkillBook.drop_for): any field's monster may drop a book of any class
## near its level, bosses more often (not in town, a duel or the tower). On _book_rng so
## the zone's seeded rolls stay put.
func _book_drop(mob: Mob, from: Vector3) -> void:
	if is_town or is_pvp or is_tower:
		return
	var book := SkillBook.drop_for(int(mob.level), mob.is_boss, _book_rng, (1.0 + _drop_fortune()) * WorldEvents.drop_multiplier(WorldPresence.clock()))
	if book.is_empty():
		return
	_spawn_loot(book, 0, from)
	Game.say("%sตกแล้ว!" % ItemData.name_of(book), &"quest")


## Forge jewels: every monster of a levelling field may drop a purple, a pink and a
## chaos jewel (ItemData.JEWEL_DROP), bosses as well; fields of FEATHER_STARS stars
## and up may also drop a feather, more often the deeper the field; every field drops
## the mount materials (mount_mat_drops).
func _drop_jewels(from: Vector3) -> void:
	if is_town or is_pvp:
		return
	var luck := 1.0 + _drop_fortune()
	# The weekend jewel rush (WorldEvents.jewel_multiplier) doubles the jewels, not feathers.
	var rush := WorldEvents.jewel_multiplier(WorldPresence.clock())
	for item in jewel_drops(data, _drop_fortune(), rush, rng):
		_spawn_loot(item, 0, from)
		if String(item.id) == DrownedAbyssData.SET_CORE:
			Game.say("%sตกแล้ว! วัตถุดิบหายากสำหรับผสมชุดเซตที่ช่างตีเหล็ก" % ItemData.name_of(item), &"quest")
	if rng.randf() < SantaBox.jewel(ItemData.feather_chance(int(data.get("star", 0))) * luck):
		_spawn_loot(ItemData.jewel("feather"), 0, from)
		Game.say("ขนนกตกแล้ว! เอาไปตีปีก 100 ดาวที่ช่างตีเหล็ก", &"quest")
	# Mount materials (MountData: drop per kill, each mount its own), on _event_rng
	# so the zone's seeded rolls stay put.
	for item in mount_mat_drops(_drop_fortune(), _event_rng):
		_spawn_loot(item, 0, from)
		var mount := MountData.mount_of_mat(String(item.id))
		Game.say("%sตกแล้ว! เอาไปสร้าง/อัปเลเวล%sที่เมนู สัตว์ขี่" % [ItemData.name_of(item), String(MountData.info(mount).name)], &"quest")
	# Halloween: every monster may drop a Halloween potion. Its own RNG, so the
	# event leaves the zone's seeded rolls as they are.
	if WorldEvents.halloween_on(WorldPresence.clock()) and _event_rng.randf() < SantaBox.gear(WorldEvents.HALLOWEEN_DROP):
		_spawn_loot(ItemData.potion("halloween"), 0, from)
	# ลูกกวาด (Candy): every monster of every map, its own roll on _event_rng.
	if _event_rng.randf() < SantaBox.gear(Candy.DROP_CHANCE):
		_spawn_loot(Candy.item(), 0, from)


## The weekly rare collection (WeeklyCollect): the week's pieces, rolled on their own RNG
## so the zone's seeded rolls stay put; the legendary one is told to everyone.
func _weekly_drop(mob: Mob, from: Vector3) -> void:
	var kind := ""
	if mob == _wboss or mob.has_meta("world_boss"):
		kind = "world_boss"
	elif mob.has_meta("golden"):
		kind = "golden"
	elif mob.is_boss:
		kind = "boss"
	elif bool(mob.template.get("elite", false)):
		kind = "elite"
	var zone := data
	if is_town or is_pvp or is_tower:
		zone = {}
	for item in WeeklyCollect.kill_drops(zone, kind, _drop_fortune(), WorldPresence.clock(), _weekly_rng):
		if WeeklyCollect.rank_of(item) == WeeklyCollect.PIECES - 1:
			var drop := LootDrop.new()
			drop.setup(item, 0, hero, from)
			add_child(drop)
			VfxKit.loot_beam(drop, WeeklyCollect.RANK_COLORS[WeeklyCollect.PIECES - 1], 10.0)
			BattleVfx.floating_text(self, from + Vector3(0, 2.4, 0), "ของแรร์ระดับตำนาน! %s" % ItemData.name_of(item), WeeklyCollect.COLOR, 1.5)
			Game.screen_flash.emit(WeeklyCollect.COLOR, 0.2)
			Announcer.broadcast(WeeklyCollect.jackpot_text(String(Game.profile.get("name", "")), item), "jackpot")
			continue
		_spawn_loot(item, 0, from)


## The forge jewels one kill drops in a field: each of the field's "jewel_drop" rates
## (ItemData.JEWEL_DROP unless the field has its own, like the drowned abyss) times
## (1 + fortune) and the weekend rush, then the set material at the field's
## "set_core_drop" (rolled only where it drops; never doubled by the rush). The set
## material is dropped only once ItemData knows the item.
static func jewel_drops(zone: Dictionary, fortune: float, rush: float, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	var luck := 1.0 + fortune
	var rates: Dictionary = zone.get("jewel_drop", ItemData.JEWEL_DROP)
	for id in rates:
		if roll.randf() < SantaBox.jewel(float(rates[id]) * luck * rush):
			out.append(ItemData.jewel(String(id)))
	if set_core_roll(zone, fortune, roll) and ItemData.JEWELS.has(DrownedAbyssData.SET_CORE):
		out.append(ItemData.jewel(DrownedAbyssData.SET_CORE))
	return out


## Whether a kill in [param zone] drops the set material: its "set_core_drop" chance
## times (1 + fortune). Fields without one draw no roll, so their dice stay as they were.
static func set_core_roll(zone: Dictionary, fortune: float, roll: RandomNumberGenerator) -> bool:
	var chance := float(zone.get("set_core_drop", 0.0))
	if chance <= 0.0:
		return false
	return roll.randf() < SantaBox.jewel(chance * (1.0 + fortune) * WorldEvents.core_multiplier(WorldPresence.clock()))


## Chase pieces of a field boss; every miss raises the next kill's chance.
func _boss_chase(mob: Mob, from: Vector3, class_id: StringName, loot: Dictionary) -> void:
	var won := BossLootData.roll_chases(mob.monster_id, Game.boss_pity(), _gear_level(mob, loot), class_id, rng)
	for item in won:
		_spawn_loot(item, 0, from)
		Game.say("%s มอบ %s ที่รอคอย!" % [String(mob.template.name), ItemData.name_of(item)], &"quest")
	if won.is_empty():
		Game.say("โชคสะสม: อีก %d ครั้งจะได้ของหายากแน่นอน" % BossLootData.kills_left(mob.monster_id, Game.boss_pity()), &"info")


## วิหารบัวดารา and ห้วงสมุทรอสูร: EndgameFields.kill_drops (divine pieces, 200★
## jewellery, Lotus Scales, potions, wings), with a line for the rare ones.
func _endgame_loot(mob: Mob, from: Vector3) -> void:
	var elite := bool(mob.template.get("elite", false))
	for item in EndgameFields.kill_drops(Game.class_id(), mob.is_boss, elite, _drop_fortune(), rng):
		_spawn_loot(item, 0, from)
		if DivineGearData.is_item(item):
			Game.say("ชุดประจำอาชีพ 200 ดาวตกแล้ว! (ใช้ +10 ผสมชุดเซต 250 ดาว)%s" % _tag_text(item), &"quest")
		elif item.get("kind", "") == "jewel" and String(item.get("id", "")) == EndgameFields.SCALE:
			Game.say("%sตกแล้ว! ใช้ผสมแหวน/สร้อยชุดเซต 250 ดาวที่ช่างตีเหล็ก" % ItemData.name_of(item), &"quest")
		elif item.get("slot", "") == "wings":
			Game.say("ปีกเทพตกจากบอส!" if mob.is_boss else "ปีกเทพตกจากมอนสเตอร์!", &"quest")


## เกาะลอยฟ้าเทพมังกร: SkyIsleLoot.kill_drops with a line for the rare ones. A jackpot
## (the Dragon God weapon, the 300★ wings, the egg) always lands whatever the pickup
## filter says, under a tall gold beam, with the finder's own fanfare, and the whole
## server is told (SkyIsleLoot.announce).
func _sky_isle_loot(mob: Mob, from: Vector3) -> void:
	var elite := bool(mob.template.get("elite", false))
	for item in SkyIsleLoot.kill_drops(Game.class_id(), mob.is_boss, elite, _drop_fortune(), rng):
		if SkyIsleLoot.is_jackpot(item):
			var drop := LootDrop.new()
			drop.setup(item, 0, hero, from)
			add_child(drop)
			VfxKit.loot_beam(drop, Color("ffd84a"), 10.0)
			BattleVfx.floating_text(self, from + Vector3(0, 2.4, 0), "แจ็กพอต! %s" % ItemData.name_of(item), Color("ffd84a"), 1.5)
			SkyIsleLoot.celebrate(item)
			SkyIsleLoot.announce(item)
			continue
		_spawn_loot(item, 0, from)
		if item.get("kind", "") == "jewel":
			match String(item.get("id", "")):
				SkyIsleLoot.CHEST:
					Game.say("%sตกแล้ว! เปิดได้จากกระเป๋า" % ItemData.name_of(item), &"quest")
				SkyIsleLoot.FRAGMENT:
					Game.say("%sตกแล้ว! สะสมครบ %d ชิ้นแลกชุดคอสตูมมังกรหยก (มี %d + ที่เพิ่งตก)" % [ItemData.name_of(item), SkyIsleLoot.COSTUME_FRAGMENTS, SkyIsleLoot.fragments()], &"quest")
				EndgameFields.SCALE:
					Game.say("%sตกแล้ว! ใช้ผสมแหวน/สร้อยชุดเซต 250 ดาวที่ช่างตีเหล็ก" % ItemData.name_of(item), &"quest")
		elif DivineGearData.is_item(item):
			Game.say("ชุดประจำอาชีพ 200 ดาวตกแล้ว! (ใช้ +10 ผสมชุดเซต 250 ดาว)%s" % _tag_text(item), &"quest")


## ดินแดนเทวาลัย: HeavenRealmData.kill_drops with a line for the rare ones. A ★500 gear
## piece (Star500Gear, when that module is in the game) lands under a gold beam whatever
## the pickup filter says.
func _heaven_loot(mob: Mob, from: Vector3) -> void:
	var elite := bool(mob.template.get("elite", false))
	for item in HeavenRealmData.kill_drops(Game.class_id(), mob.is_boss, elite, _drop_fortune(), rng):
		if HeavenRealmData.is_star500_item(item):
			var drop := LootDrop.new()
			drop.setup(item, 0, hero, from)
			add_child(drop)
			VfxKit.loot_beam(drop, Color("ffe08a"), 10.0)
			BattleVfx.floating_text(self, from + Vector3(0, 2.4, 0), "อุปกรณ์ 500 ดาว! %s" % ItemData.name_of(item), Color("ffe08a"), 1.5)
			Game.say("อุปกรณ์ 500 ดาวตกแล้ว! %s" % ItemData.name_of(item), &"quest")
			continue
		_spawn_loot(item, 0, from)
		if item.get("kind", "") == "jewel":
			match String(item.get("id", "")):
				HeavenRealmData.SET_CORE:
					Game.say("%sตกแล้ว! วัตถุดิบหายากสำหรับผสมชุดเซตที่ช่างตีเหล็ก" % ItemData.name_of(item), &"quest")
				EndgameFields.SCALE:
					Game.say("%sตกแล้ว! ใช้ผสมแหวน/สร้อยชุดเซต 250 ดาวที่ช่างตีเหล็ก" % ItemData.name_of(item), &"quest")
		elif item.get("slot", "") == "wings":
			Game.say("ปีกเทพตกจากบอส!" if mob.is_boss else "ปีกเทพตกจากมอนสเตอร์!", &"quest")


func _underworld_loot(mob: Mob, from: Vector3) -> void:
	if mob.has_meta("summoned"):
		return
	var rush := WorldEvents.jewel_multiplier(WorldPresence.clock())
	for item in UnderworldData.kill_drops(Game.class_id(), mob.is_boss, _drop_fortune(), rush, rng):
		if not UnderworldData.is_allowed(item):
			continue
		if UnderworldData.is_chatur(item):
			var drop := LootDrop.new()
			drop.setup(item, 0, hero, from)
			add_child(drop)
			VfxKit.loot_beam(drop, Color("ff5a3c"), 10.0)
			BattleVfx.floating_text(self, from + Vector3(0, 2.4, 0), "%sตกแล้ว!" % ItemData.name_of(item), Color("ffb070"), 1.5)
			Game.say("%sตกแล้ว! ของชุด%sจาก%s" % [ItemData.name_of(item), ChaturGear.TAG, UnderworldData.TITLE], &"quest")
			continue
		if UnderworldData.is_star500(item):
			var piece := LootDrop.new()
			piece.setup(item, 0, hero, from)
			add_child(piece)
			VfxKit.loot_beam(piece, Star500Gear.COLOR, 10.0)
			BattleVfx.floating_text(self, from + Vector3(0, 2.4, 0), "%sตกแล้ว!" % ItemData.name_of(item), Star500Gear.COLOR, 1.5)
			Game.say("%sตกแล้ว! ชุดดาว %d จาก%s" % [ItemData.name_of(item), Star500Gear.STARS, UnderworldData.TITLE], &"quest")
			continue
		if UnderworldData.is_steed_horn(item):
			var horn := LootDrop.new()
			horn.setup(item, 0, hero, from)
			add_child(horn)
			var gold := MountData.info("dark_steed").color as Color
			VfxKit.loot_beam(horn, gold, 10.0)
			BattleVfx.floating_text(self, from + Vector3(0, 2.4, 0), "%sตกแล้ว!" % ItemData.name_of(item), gold, 1.5)
			Game.say("%sตกแล้ว! ใช้ทำ%sในเมนูสัตว์ขี่" % [ItemData.name_of(item), String(MountData.info("dark_steed").name)], &"quest")
			continue
		_spawn_loot(item, 0, from)
	for item in underworld_event_drops(WorldPresence.clock(), _event_rng):
		_spawn_loot(item, 0, from)
	_weekly_drop(mob, from)
	_loyk_drop(mob, from)
	for item in Christmas.kill_drops(data, mob.is_boss, WorldPresence.clock(), _loyk_rng):
		_spawn_loot(item, 0, from)


static func underworld_event_drops(t: float, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	if WorldEvents.halloween_on(t) and roll.randf() < SantaBox.gear(WorldEvents.HALLOWEEN_DROP):
		out.append(ItemData.potion("halloween"))
	if roll.randf() < SantaBox.gear(Candy.DROP_CHANCE):
		out.append(Candy.item())
	return out

## Chance that a ★ region kill drops a piece of that region's ★ gear.
const STAR_GEAR_NORMAL := 0.10
const STAR_GEAR_ELITE := 0.40


func _star_loot(mob: Mob, from: Vector3) -> void:
	# Each region drops its own ★ tier of class gear (weapon, armor, helm,
	# boots, ring, amulet). There is no forge: farming is the only source.
	var stars := int(data.gear_star)
	var elite := bool(mob.template.get("elite",false))
	var pieces := 0
	if mob.is_boss:
		pieces = 3
	elif rng.randf() < SantaBox.gear((STAR_GEAR_ELITE if elite else STAR_GEAR_NORMAL) * (1.0 + _drop_fortune())):
		pieces = 1
	# A boss's three are sure pieces: a Santa item boost may add copies of each (SantaBox.copies).
	for i in pieces:
		for c in (SantaBox.copies(rng) if mob.is_boss else 1):
			_spawn_loot(StarProgression.random_item(ItemData.drop_class(Game.class_id(), rng),stars,rng),0,from)
	if pieces > 0 and mob.is_boss:
		Game.say("บอสมอบอุปกรณ์ดาว %d %d ชิ้น!" % [stars, pieces],&"quest")
	if rng.randf() < SantaBox.gear(0.35) or mob.is_boss:
		_spawn_loot(ItemData.potion("hp_xl" if rng.randf()<0.55 else "mp_xl",SantaBox.gear_n(3) if mob.is_boss else 1),0,from)
	_star_wing_drop(mob, from)


## Lv.100 wings drop in every ★ region (and the divine one) as in the Lv.100 void:
## STAR_WING_DROP a monster, STAR_WING_BOSS a boss, both raised by the drop luck.
const STAR_WING_DROP := 0.006
const STAR_WING_BOSS := 0.6


func _star_wing_drop(mob: Mob, from: Vector3) -> void:
	var chance := SantaBox.gear((STAR_WING_BOSS if mob.is_boss else STAR_WING_DROP) * (1.0 + _drop_fortune()))
	if rng.randf() < chance:
		_spawn_loot(ItemData.wings(rng, String(ItemData.drop_class(Game.class_id(), rng))), 0, from)
		Game.say("ปีกเทพตกจากบอส!" if mob.is_boss else "ปีกเทพตกจากมอนสเตอร์!", &"quest")


## Gear level of a drop. Star zones (the Lv.100 void and tower) drop gear above
## Lv.100 (worn with paragon levels): about 70% of pieces carry a few stars above
## your own paragon level, and tower floors add more.
func _gear_level(mob: Mob, loot: Dictionary) -> int:
	if not bool(loot.get("stars", false)) or int(mob.level) < 100:
		return mob.level
	var bonus := 0
	if tower_run != null:
		bonus = tower_run.floor_no / 10
	return Game.star_gear_level(bonus)


## A ★ region (or the divine one): any field of one star or more.
func is_star_field() -> bool:
	return bool(data.get("star_region", false)) or bool(data.get("divine_region", false)) or int(data.get("star", 0)) >= 1


## Luck of the drops (not EXP): a running Halloween potion's bonus.
func _drop_fortune() -> float:
	return Game.boost_drop()


## Mount materials one kill drops: each mount's material at its MountData drop
## chance, raised by (1 + fortune) like the jewels.
static func mount_mat_drops(fortune: float, roll: RandomNumberGenerator) -> Array:
	var out: Array = []
	for id in MountData.ORDER:
		if roll.randf() < SantaBox.jewel(float(MountData.info(id).drop) * (1.0 + fortune)):
			out.append(ItemData.jewel(MountData.mat_of(id)))
	return out


## " (ของอาชีพ <ชื่อ>)" for gear of another class (ItemData.class_tag), "" otherwise.
static func _tag_text(item: Dictionary) -> String:
	var tag := ItemData.class_tag(item, String(Game.class_id()))
	return " (%s)" % tag if tag != "" else ""


func _spawn_loot(item: Dictionary, gold: int, from: Vector3) -> void:
	# Gear of grades switched off in the pickup filter is left behind.
	if gold <= 0 and not item.is_empty() and not Game.keeps_loot(item):
		return
	var drop := LootDrop.new()
	drop.setup(item, gold, hero, from)
	add_child(drop)


# ---------------------------------------------------------------------------
# Arena: three waves, the last one with a boss, then a reward chest
# ---------------------------------------------------------------------------

func _arena_tick(delta: float) -> void:
	match _arena_state:
		"wait", "rest":
			_arena_timer -= delta
			if _arena_timer <= 0.0:
				_arena_next_wave()
		"fight":
			_arena_mobs = _arena_mobs.filter(func(m): return is_instance_valid(m) and not m.is_dead())
			if _arena_mobs.is_empty():
				if _arena_wave >= 3:
					_arena_win()
				else:
					_arena_state = "rest"
					_arena_timer = 4.0
					banner_requested.emit("รอบที่ %d สำเร็จ!" % _arena_wave)


## The hunting field whose level range fits the hero (the last one for very high levels).
func _arena_source() -> Dictionary:
	var level: int = Game.profile.level
	var best := ZoneData.get_zone(&"meadow")
	for id in [&"meadow", &"dark_forest", &"desert", &"snow", &"volcano", &"graveyard", &"swamp", &"storm", &"sky", &"abyss"]:
		var info := ZoneData.get_zone(id)
		if level >= int(info.level[0]):
			best = info
	return best


func _arena_next_wave() -> void:
	_arena_wave += 1
	_arena_state = "fight"
	banner_requested.emit("รอบที่ %d / 3" % _arena_wave)
	var source := _arena_source()
	var ids: Array = []
	for camp in source.camps:
		ids.append_array(camp.monsters)
	var level: int = Game.profile.level
	var count: int = [4, 6, 2][_arena_wave - 1]
	for i in count:
		var angle := rng.randf() * TAU
		var spot := Vector3(cos(angle), 0, sin(angle)) * rng.randf_range(8.0, 14.0)
		_arena_spawn(ids[rng.randi() % ids.size()], level + _arena_wave - 1, spot)
	if _arena_wave == 3:
		_arena_spawn(source.boss.monster, level + 2, Vector3(0, 0, -10))
		Game.say("บอสปรากฏตัวแล้ว!", &"warning")


func _arena_spawn(id: StringName, level: int, spot: Vector3) -> void:
	var mob := Mob.new()
	mob.setup(id, level, spot, hero)
	mob.position = spot + Vector3(0, 0.3, 0)
	add_child(mob)
	mob.hostile = true
	_arena_mobs.append(mob)


func _arena_win() -> void:
	_arena_state = "done"
	banner_requested.emit("ชนะสนามประลอง!")
	AudioManager.play_sfx(&"quest_complete")
	var today := GoalsData.today()
	var full: bool = Game.profile.flags.get("arena_day", "") != today
	Game.profile.flags["arena_day"] = today
	var level: int = Game.profile.level
	var scale := 1.0 if full else 0.35
	_spawn_loot({}, int(level * 150 * scale), hero.global_position + Vector3(0, 0, 1.5))
	_spawn_loot(ItemData.jewel("purple", 2 if full else 1), 0, hero.global_position + Vector3(1.5, 0, 0))
	if full:
		_spawn_loot(ItemData.generate(level + 1, ItemData.drop_class(Game.class_id(), rng), rng, maxi(2, ItemData.roll_rarity(rng, 0.4))), 0, hero.global_position + Vector3(-1.5, 0, 0))
	Game.flag_add("arena_clears")
	Game.check_achievements()
	Game.say("ชนะแล้ว! รับรางวัลจากพื้น แล้วเดินกลับประตูเพื่อออกจากสนาม%s" % ("" if full else " (รางวัลลดลงเพราะชนะครั้งที่สองของวัน)"), &"success")
