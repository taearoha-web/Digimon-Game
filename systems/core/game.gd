extends Node
## Autoload "Game": the player's profile (class, level, items, quests), saving
## and loading, and every rule that changes it (EXP, equipment, potions, gold).
## The 3D hero node reads and writes current HP / MP here so they persist.

signal profile_changed()
signal inventory_changed()
signal gold_changed(gold: int)
signal exp_changed()
signal leveled_up(level: int)
signal paragon_leveled(level: int)
signal toast(text: String, kind: StringName)
signal autosaved()
signal item_gained(item: Dictionary)
signal quest_changed()
signal party_changed()
signal party_leveled(index: int, level: int)
signal party_roster_changed()
signal achievement_unlocked(name: String)
signal ending_requested()
signal screen_flash(color: Color, strength: float)
signal profile_imported()
signal guild_changed()
## A line of the world chat (WorldPresence): who says it, what, the name's colour.
signal world_chat(speaker: String, text: String, color: Color)
## A line of the party or guild chat (AiChat, PartyTalk): "party" or "guild", who says it,
## what, the name's colour. Only the hero's party / guild sees it; the world chat stays
## on world_chat. post_chat sends a line to either by its channel.
signal channel_chat(channel: String, speaker: String, text: String, color: Color)
## A world boss fell with the hero's help (Zone emits it; Achievements counts it).
signal world_boss_defeated(zone: StringName)
## A titled achievement (Achievements.TABLE id) was earned just now; the HUD may show a banner.
signal achievement_earned(id: String)
## The title above the hero's head changed ("" when taken off).
signal title_changed(title: String)
## The hero received a pair of the Legendary Guild Wings (LegendWings): the pair and the
## letter's text (Main shows the popup).
signal legend_wings_awarded(item: Dictionary, text: String)
## The owned mounts or the active one changed (MountData; the hero swaps the ridden body).
signal mount_changed()
## The reward shop's costume, walk trail or name colour worn changed (RewardShop.wear).
signal cosmetics_changed()
## Someone asked for the reward exchange (RewardShop): Main opens the menu on its tab.
signal reward_shop_requested()
## The hero chose its pet (PetData, choose_pet).
signal pet_changed()
## The hero's stall (PlayerStall: แผงของฉัน) changed: a lot listed, taken back or sold.
signal stall_changed()

## The original single save file; it becomes slot 1 the first time slots are used.
const LEGACY_SAVE_PATH := "user://toon_tale_save.json"
const SLOT_COUNT := 10
const META_PATH := "user://toon_tale_meta.json"
const SAVE_VERSION := 1
## The world this game's characters belong to: the reopening of Friday 25 Dec 2026 (it opens
## at 08:00 Thai time, WorldPlayers.START_UNIX; this epoch is 06:00 that day), for which every
## player's characters were deleted at the owner's order. Every profile is saved with it ("world_epoch"), the shared storage file
## and the cloud bundle too ("epoch", "storageEpoch"); a character or storage without it
## (or with an older one) is from before the reopening and is removed on start
## (reopen_world), refused as a save code and as a backup, dropped by the web page
## (tools/web/accounts.js bundleOf) and refused by the server (accounts.js WORLD_EPOCH).
const WORLD_EPOCH := 1798153200
## This device's record of the reopening: {"epoch": the WORLD_EPOCH it has wiped for,
## "noticed": the title's one-time notice shown, "removed": characters it removed}.
const REOPEN_PATH := "user://toon_tale_world_epoch.json"
const AUTOSAVE_INTERVAL := 10.0
## The autosave after something that would hurt to lose (save_soon): the frame after it, but
## never sooner than this many seconds after the last save.
const SAVE_SOON_GAP := 3.0
## The web audio mixer silent this long while the page is shown: iOS is often about to
## close it (a v0.9.4 report: 28 s without a mix, then gone). The game saves at once,
## once per silence, and marks it in the session report.
const AUDIO_STALL_SAVE_SECONDS := 5.0
## An iPhone closes the page after 20-35 minutes of play however light the game runs
## (five v0.9.4 reports: memory, video memory and the frame rate all steady, then gone).
## A map change refreshes the page by itself then (SelfRefresh). For a hero that stays in one
## map past IOS_REST_SECONDS the game saves and offers the same on the spot, at a moment with
## no screen open; a fresh page starts the count again.
const IOS_REST_SECONDS := SelfRefresh.LONG_SECONDS
## After the first, the prompt comes back this often while the game stays open.
const IOS_REST_AGAIN := 5 * 60
## Not the moment for it (a boss, an open screen): looked at again after this long.
const REST_RETRY := 15.0
var _rest_shown := false
var _rest_next := 0.0
## Above the HUD (10) and the travel fade (90).
const REST_PROMPT_LAYER := 100
var _audio_stall_saved := false
var stall_saves := 0
const BASE_BAG := 40
const MAX_BAG := 100
## Pieces a bag may hold past its size: a pair of the Legendary Guild Wings put on with
## the bag and the shared storage both full leaves the old pair in the bag anyway
## (LegendWings.give_to_hero); a full 100-slot bag then holds 101, and the whole hero
## used to be refused. accounts.js allows the same (MAX_INV).
const BAG_OVERFLOW := 8
const BAG_STEP := 10
## The storage every hero shares (SharedStorage): room for deposits.
const STORAGE_SIZE := SharedStorage.SIZE
## The old per-hero storage (profile.storage) older saves still carry.
const LEGACY_STORAGE_SIZE := SharedStorage.LEGACY_SIZE
const STAT_POINTS_PER_LEVEL := 3
const MAX_LEVEL := 100
const MAX_SKILL_RANK := 5
const MAX_SAVE_BYTES := 1048576
## Longest text a profile flag may hold (days, run ids).
const FLAG_TEXT_MAX := 64
const MAX_SAVE_NUMBER := 1000000000000
const ENDING_ZONE := &"eclipse_realm"
## Separate from the legacy magma ending, so old saves can earn the real finale.
const ENDING_FLAG := "eclipse_ending_seen"
## Area skills (burst / blast) grow this much wider per extra star.
const RADIUS_PER_STAR := SkillRank.RADIUS_PER_STAR

var profile: Dictionary = {}
var has_profile := false
var current_zone: StringName = &"town"
var rng := RandomNumberGenerator.new()
var _autosave_timer := 0.0
var _dirty := false
## The next autosave is wanted soon (save_soon).
var _save_soon := false
## Seconds since the AI buyers last looked at the hero's stall (PlayerStall.tick).
var _stall_timer := 0.0
## The browser owns authentication and async uploads. The game only sends
## committed local snapshots and pauses while its account dialog is visible.
const CLOUD_STATUS_INTERVAL := 0.2
var _cloud_status_timer := 0.0
var _cloud_modal_paused := false
var _cloud_previous_pause := false
var _web_next_sample_msec := 0
var last_save_work_ms := 0.0
var peak_save_work_ms := 0.0


func _ready() -> void:
	BootTrace.mark("game_ready_start")
	ZoneData.ensure()
	rng.randomize()
	process_mode = Node.PROCESS_MODE_ALWAYS
	_migrate_legacy_save()
	# The world reopened (WORLD_EPOCH): characters from before it are removed first.
	var wiped := reopen_world()
	# The heroes' old storages join the shared one (once; SharedStorage).
	SharedStorage.read_file()
	if not FileAccess.file_exists(SharedStorage.PATH):
		SharedStorage.store()
	if SharedStorage.migrate_slots() > 0 or wiped > 0:
		_queue_cloud_save()
	SaveBackup.maybe_daily()
	world_chat.connect(_on_world_chat)
	channel_chat.connect(func(_channel: String, speaker: String, text: String, color: Color): _on_world_chat(speaker, text, color))
	world_boss_defeated.connect(_on_world_boss_defeated)
	(func(): UIUtil.install_discard_holder(get_tree().root)).call_deferred()
	_listen_to_page()
	BootTrace.mark("game_ready_end")


func _process(delta: float) -> void:
	MemoryGuard.tick(get_tree(), delta)
	# Every three minutes of play the game tidies itself up, a little a frame.
	Housekeeping.tick(get_tree(), delta)
	if OS.has_feature("web"):
		RenderWatchdog.tick(get_tree(), delta, _render_watch_ok())
	if OS.has_feature("web"):
		_cloud_status_timer += delta
		if _cloud_status_timer >= CLOUD_STATUS_INTERVAL:
			_cloud_status_timer = fmod(_cloud_status_timer, CLOUD_STATUS_INTERVAL)
			_poll_cloud_modal()
		if Time.get_ticks_msec() >= _web_next_sample_msec:
			_web_next_sample_msec = Time.get_ticks_msec() + 5000
			_record_web_session_sample()
			if _render_watch_ok():
				SelfRefresh.note_base()
		SelfRefresh.keep_tick(get_tree(), delta)
	if _cloud_modal_paused:
		return
	# The guild league's frozen rounds: saved, fetched and posted (data/league_rounds.gd).
	LeagueRounds.process(delta)
	# The dragon tomb's weekly clear times (data/dungeon_ranking.gd).
	DungeonRanking.process(delta)
	if not has_profile:
		return
	if OS.has_feature("web"):
		_watch_audio_stall()
		_watch_ios_rest()
	profile["play_time"] = float(profile.get("play_time", 0.0)) + delta
	_ach_timer += delta
	if _ach_timer >= ACH_INTERVAL:
		_check_achievements()
	DailyPass.tick(delta)
	# เขาวงกตหนึ่งในใต้หล้า: the world players' week worked out ahead, a little a frame;
	# the next guild war's line-ups' gear, and the guilds' might of the rounds over (perf only).
	MazeWar.warm(1500)
	if GuildLeague.warm_power(1000):
		GuildWarData.warm_sides(1000)
	_gq_timer += delta
	if _gq_timer >= GQ_CHECK_INTERVAL:
		_gq_timer = 0.0
		if guild() > 0:
			_guild_quest_announce()
		GuildLeague.tick()
		_wings_due = true
	elif _wings_due:
		# The season's Legendary Guild Wings, minted once the season is over, one a frame.
		_wings_due = LegendWings.tick(-1.0, 1)
		# หนึ่งในใต้หล้า's weekly crown: awarded once, and gone at its end (MazeCrown).
		if not _wings_due:
			MazeCrown.settle()
	# The hero's stall sells to AI players anywhere, also after the game was closed.
	_stall_timer += delta
	if _stall_timer >= PlayerStall.TICK_EVERY:
		_stall_timer = 0.0
		PlayerStall.tick(WorldPresence.clock())
	_autosave_timer += delta
	if _dirty and _autosave_timer > (SAVE_SOON_GAP if _save_soon else AUTOSAVE_INTERVAL):
		_save_soon = false
		if save():
			autosaved.emit()
		else:
			# Retry at the next interval instead of opening a failing file every frame.
			_autosave_timer = 0.0


func _notification(what: int) -> void:
	# Leaving the tab / app, or closing it, saves right away.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if has_profile:
			save()
		if OS.has_feature("web"):
			_poll_cloud_modal()


## The web page calls this itself (window.toonLeaving, tools/web/session.js) as it is hidden,
## closed, reloaded or has lost its graphics: the browser build of the engine sends none of
## the notifications above, and a hidden page draws no more frames, so nothing would be saved
## after the last autosave. Runs to the end inside the page's own event.
var _leaving_callback: Variant = null


func _listen_to_page() -> void:
	if not OS.has_feature("web"):
		return
	_leaving_callback = JavaScriptBridge.create_callback(func(_args: Array): page_leaving())
	var window: Variant = JavaScriptBridge.get_interface("window")
	if window != null:
		window.toonLeaving = _leaving_callback


func page_leaving() -> void:
	if has_profile and playing:
		save()
	SelfRefresh.keep(get_tree())


# ---------------------------------------------------------------------------
# Profile
# ---------------------------------------------------------------------------

func new_profile(class_id: StringName, hero_name: String, look := {}) -> void:
	profile = {
		"version": SAVE_VERSION, "world_epoch": WORLD_EPOCH, "class": String(class_id), "name": hero_name.strip_edges(),
		"level": 1, "exp": 0, "points": 0, "skill_points": 0,
		"attrs": {"str": 0, "int": 0, "dex": 0, "vit": 0},
		# Skill books read (SkillBook: {stage id: 1}) and each skill's uses ([uses, worthy]).
		"books": {}, "skill_use": {},
		"skills": {}, "loadout": [], "bar_off": [], "gold": 150, "equip": {}, "inv": [],
		"hp": 1, "mp": 1, "zone": "town", "quests": {}, "kills": 0, "deaths": 0, "play_time": 0.0,
		"flags": {GUILD4_FLAG: 1}, "boss_kills": {}, "boss_pity": {}, "pvp": {}, "paragon": {}, "tower": {}, "storage": [], "bag_slots": BASE_BAG, "adv": 0,
		# The party is made of world players who join for a session (party_invite), not saved.
		"party": [],
		"mounts": {}, "mount": "",
		# The pet (PetData), chosen once at the pet keeper: "" until then.
		"pet": "",
		"stall": PlayerStall.empty(),
	}
	WorldPlayers.resume_all(WorldPresence.clock())
	world_party.clear()
	_party_members.clear()
	party_forge.clear()
	if not look.is_empty():
		profile["look"] = FaceKit.hero_look(look)
	has_profile = true
	# A new hero has no old Santa boxes to be given back (SantaBox.refund_old).
	(profile["flags"] as Dictionary)[SantaBox.REFUND_FLAG] = 1
	var starter := ItemData.generate(1, class_id, rng, 0, "weapon")
	starter["name"] = "%s ของมือใหม่" % ItemData.NAMES[starter.base][0]
	profile["equip"]["weapon"] = starter
	profile["inv"] = [ItemData.potion("hp_s", 5), ItemData.potion("mp_s", 3), ItemData.potion("town_scroll", 1)]
	fill_loadout()
	var stats := stats_now()
	profile["hp"] = stats.max_hp
	profile["mp"] = stats.max_mp
	current_zone = &"town"
	save()
	profile_changed.emit()
	inventory_changed.emit()


func class_id() -> StringName:
	return StringName(profile.get("class", "warrior"))


## The class with the skill bar loadout as [code]skills[/code] (always ClassData.BAR entries: 8 skills, 3 buffs; {} = empty slot).
func class_data() -> Dictionary:
	var data := JobData.resolve(class_id(), adv()).duplicate()
	data["skills"] = loadout_skills()
	return data


## The class's basic attack (class_data().attack, without working the bar out).
func class_attack() -> Dictionary:
	return JobData.resolve(class_id(), adv()).attack


## Every active skill of the class (the pool the bar is filled from). A class with
## skill lines (ClassData.has_lines): its 8 lines at the stage the hero has reached,
## then its star skills.
func skill_pool() -> Array:
	return ClassData.kit(class_id(), int(profile.get("level", 1)), class_tier(), books())


## The skill books the hero has read (SkillBook): {stage id: 1}.
func books() -> Dictionary:
	if not profile.get("books") is Dictionary:
		profile["books"] = {}
	return profile["books"]


## The read books whose stat need the hero meets now (SkillBook.lacks).
func usable_books() -> Dictionary:
	var out := {}
	var cls := class_id()
	for id in books():
		var stage := ClassData.find_skill(cls, String(id))
		if stage.is_empty() or SkillBook.lacks(profile, stage) <= 0:
			out[id] = 1
	return out


func passive_pool() -> Array:
	return ClassData.passives(class_id())


## The bar's skills; a line on the bar is cast at the stage the hero has reached.
func loadout_skills() -> Array:
	var cls := class_id()
	var bar := loadout()
	# Asked for by the HUD, the auto-hunt and every cast: kept while everything it is made
	# from stays as it is (class, step, level, bar, books, spent points, skill path).
	var para: Variant = profile.get("paragon")
	var key := [cls, adv(), int(profile.get("level", 1)), bar, books(), profile.get("attrs"), (para as Dictionary).get("skills") if para is Dictionary else null].hash()
	if key != _bar_key or _bar_skills.size() != bar.size():
		_bar_skills = _bar_now(cls, bar)
		_bar_key = key
	return _bar_skills.duplicate()


var _bar_key := 0
var _bar_skills: Array = []


func _bar_now(cls: StringName, bar: Array) -> Array:
	var out: Array = []
	for id in bar:
		var skill := ClassData.find_skill(cls, String(id))
		if skill.has("skill_line"):
			# A read book whose stat need is no longer met (after a stat reset) is skipped:
			# the line is cast at its last stage the hero can use, not locked whole.
			skill = ClassData.current_stage(cls, String(skill.skill_line), int(profile.get("level", 1)), class_tier(), usable_books())
		# A fully mastered line (SkillPath) is cast in its awakened colour.
		out.append(SkillPath.apply(profile, skill))
	return out


## The bar's ids (ClassData.BAR slots: 8 skills, then 3 buffs), "" for an empty slot.
func loadout() -> Array:
	if not profile.get("loadout") is Array or (profile["loadout"] as Array).size() != ClassData.BAR:
		fill_loadout()
	return profile["loadout"]


## The ids the player took off the bar: never put back by themselves.
func off_bar() -> Array:
	if not profile.get("bar_off") is Array:
		profile["bar_off"] = []
	return profile["bar_off"]


## Keeps the bar valid and puts newly unlocked skills into empty slots: the lines, then the
## star skills, the highest first.
func fill_loadout() -> void:
	if not profile.get("loadout") is Array:
		profile["loadout"] = []
	var off := off_bar()
	profile["loadout"] = ClassData.default_loadout(class_id(), int(profile.get("level", 1)), profile["loadout"], class_tier(), int(paragon().level), off)
	# A line whose book is not read yet waits off the bar (SkillBook).
	var bar: Array = profile["loadout"]
	for i in bar.size():
		var id := String(bar[i])
		if id == "":
			continue
		var skill := ClassData.find_skill(class_id(), id)
		if not skill.is_empty() and not SkillBook.learned(profile, skill):
			bar[i] = ""
	if bar.has("") and int(paragon().level) > 0:
		var stars := ClassData.pool(class_id()).filter(func(s): return s.has("star") and not bar.has(s.id) and not off.has(s.id) and not bool(s.get("requires_wings", false)) and skill_unlocked(s))
		stars.sort_custom(func(a, b): return int(a.star) > int(b.star))
		for skill in stars:
			var slot := ClassData.empty_slot(bar, skill)
			if slot >= 0:
				bar[slot] = skill.id
	_keep_signature_skill()


## The Defender always has เบ่งเลือด ("brace") on the bar once it is learnt: into the
## first empty buff slot, else in place of the last buff.
const SIGNATURE_SKILLS := {&"defender": "brace"}


func _keep_signature_skill() -> void:
	var id := String(SIGNATURE_SKILLS.get(class_id(), ""))
	if id == "":
		return
	var skill := ClassData.find_skill(class_id(), id)
	if skill.is_empty() or not skill_unlocked(skill) or (profile["loadout"] as Array).has(id):
		return
	put_on_bar(id)


## Puts a skill on the bar by itself: an empty slot of its kind, else the last one (never
## เบ่งเลือด's).
func put_on_bar(id: String) -> void:
	var skill := ClassData.find_skill(class_id(), id)
	var bar: Array = profile["loadout"]
	if skill.is_empty() or bar.has(id) or bar.size() != ClassData.BAR:
		return
	var slot := ClassData.empty_slot(bar, skill)
	if slot < 0:
		slot = ClassData.BAR - 1 if ClassData.in_buff_slot(skill) else ClassData.SLOTS - 1
		if String(bar[slot]) == String(SIGNATURE_SKILLS.get(class_id(), "-")):
			slot -= 1
		_take_off(String(bar[slot]))
	bar[slot] = id
	off_bar().erase(id)


func _take_off(id: String) -> void:
	if id != "" and not off_bar().has(id):
		off_bar().append(id)


## Puts a skill on a bar slot of its kind (buffs 8-10, everything else 0-7); a skill
## already on the bar swaps places.
func equip_skill(skill_id: String, slot: int) -> bool:
	# Any stage of a line goes on the bar as its line.
	skill_id = ClassData.line_of(class_id(), skill_id)
	var skill := ClassData.find_skill(class_id(), skill_id)
	if skill.is_empty() or not skill_unlocked(skill) or slot < 0 or slot >= ClassData.BAR:
		return false
	if ClassData.in_buff_slot(skill) != ClassData.is_buff_index(slot):
		say("สกิลบัฟใส่ได้เฉพาะช่องบัฟ B1-B3" if ClassData.in_buff_slot(skill) else "ช่อง B1-B3 ใส่ได้เฉพาะสกิลบัฟ", &"warning")
		return false
	var bar: Array = loadout()
	var from := bar.find(skill_id)
	# เบ่งเลือด stays on the bar: it can swap places, not be replaced by a skill from outside.
	if from < 0 and is_signature_slot(slot):
		say("เบ่งเลือดต้องอยู่ในช่องบัฟเสมอ ย้ายไปช่องบัฟอื่นได้", &"warning")
		return false
	if from >= 0:
		bar[from] = bar[slot]
	elif String(bar[slot]) != "":
		_take_off(String(bar[slot]))
	bar[slot] = skill_id
	off_bar().erase(skill_id)
	profile_changed.emit()
	mark_dirty()
	return true


## Empties a bar slot (the skill page's ถอด). Not เบ่งเลือด's.
func unequip_skill(slot: int) -> bool:
	var bar: Array = loadout()
	if slot < 0 or slot >= bar.size() or String(bar[slot]) == "":
		return false
	if is_signature_slot(slot):
		say("เบ่งเลือดต้องอยู่ในช่องบัฟเสมอ", &"warning")
		return false
	_take_off(String(bar[slot]))
	bar[slot] = ""
	profile_changed.emit()
	mark_dirty()
	return true


func is_signature_slot(slot: int) -> bool:
	var id := String(loadout()[slot])
	return id != "" and id == String(SIGNATURE_SKILLS.get(class_id(), ""))


## An old save still a Vagabond (the starter class before the class was chosen on the
## create screen) takes its class once, at any level (main.gd asks on load). Level, EXP
## and items stay; Vagabond weapons turn into the new class's weapon type with the same
## level, rarity and enhancement; the Vagabond's skill ranks and the stat points spent
## come back to spend again.
func change_class(new_class: StringName) -> bool:
	if not needs_class() or not ClassData.IDS.has(new_class):
		return false
	profile["class"] = String(new_class)
	profile["adv"] = 0
	var local := RandomNumberGenerator.new()
	local.randomize()
	for slot in profile["equip"]:
		_convert_weapon(profile["equip"][slot], new_class, local)
	for item in profile["inv"]:
		_convert_weapon(item, new_class, local)
	# Every stat point back (the Vagabond spent them for its own build).
	var attrs: Dictionary = profile.get("attrs", {})
	var spent := 0
	for key in attrs:
		spent += maxi(0, int(attrs[key]))
		attrs[key] = 0
	profile["points"] = int(profile.get("points", 0)) + spent
	# The Vagabond's skill ranks (not the new class's) are refunded as skill points.
	profile["loadout"] = []
	profile["bar_off"] = []
	_migrate_skills(profile)
	fill_loadout()
	var stats := stats_now()
	profile["hp"] = stats.max_hp
	profile["mp"] = stats.max_mp
	profile_changed.emit()
	inventory_changed.emit()
	party_changed.emit()
	mark_dirty()
	check_achievements()
	save()
	return true


## True while the loaded hero is an old Vagabond save that has not picked its class.
func needs_class() -> bool:
	return has_profile and class_id() == ClassData.LEGACY


func _convert_weapon(item: Dictionary, new_class: StringName, rng: RandomNumberGenerator) -> void:
	if item.get("kind", "") != "equip" or item.get("class", "") != String(ClassData.LEGACY):
		return
	var fresh := ItemData.generate(int(item.level), new_class, rng, int(item.rarity), "weapon")
	item["class"] = String(new_class)
	item["base"] = fresh.base
	var starter := String(item.get("name", "")).ends_with("ของมือใหม่")
	item["name"] = ("%s ของมือใหม่" % ItemData.NAMES[fresh.base][0]) if starter else fresh.name


## How many advancement steps (Lv.20/40/60/80, then the God step at ★300, then the
## Ascension at ★500 from the trial, AscensionData) the hero has taken (0-6).
func adv() -> int:
	return clampi(int(profile.get("adv", 0)), 0, JobData.MAX_ADV)


## True once the hero took the God promotion ("เทพเจ้าแห่ง<อาชีพ>", Lv.100 ★300).
func is_god() -> bool:
	return has_profile and JobData.is_god(adv())


## True once the hero passed the trial of the celestial halls (adv 6, AscensionData).
func is_ascended() -> bool:
	return has_profile and JobData.is_ascended(adv())


## The next advancement step the Job Master sells ({} when none is left, or an old
## Vagabond save). The Ascension past the God step is the trial's (AscensionData), never his.
func next_step() -> Dictionary:
	if class_id() == ClassData.LEGACY or adv() >= JobData.GOD_ADV:
		return {}
	return JobData.step(class_id(), adv())


func next_step_level() -> int:
	return int(JobData.TIER_LEVELS[adv()]) if adv() < JobData.GOD_ADV else 0


func next_step_cost() -> int:
	return int(JobData.TIER_COSTS[adv()]) if adv() < JobData.GOD_ADV else 0


## Stars the next advancement needs (★300 for the God step, otherwise 0).
func next_step_stars() -> int:
	return JobData.step_stars(adv()) if adv() < JobData.GOD_ADV else 0


## Why the next advancement cannot be taken yet ("" when it can): its level, its
## stars (the God step) and its fee, in that order.
func advance_problem() -> String:
	if next_step().is_empty():
		return "ไม่มีขั้นต่อไปแล้ว"
	if int(profile["level"]) < next_step_level():
		return "ต้องเลเวล %d" % next_step_level()
	if int(paragon().level) < next_step_stars():
		return "ต้องดาว %d (ตอนนี้ดาว %d)" % [next_step_stars(), int(paragon().level)]
	if int(profile["gold"]) < next_step_cost():
		return "เหรียญไม่พอ ต้องใช้ %s เหรียญ" % PlayerStall.thousands(next_step_cost())
	return ""


## Job Master: the next advancement needs its level, its stars (the God step) and
## its fee. Returns false if refused.
func advance() -> bool:
	if advance_problem() != "":
		return false
	profile["gold"] -= next_step_cost()
	profile["adv"] = adv() + 1
	fill_loadout()
	var stats := stats_now()
	profile["hp"] = stats.max_hp
	profile["mp"] = stats.max_mp
	gold_changed.emit(profile["gold"])
	profile_changed.emit()
	party_changed.emit()
	mark_dirty()
	check_achievements()
	# The God promotion puts on its title "เทพเจ้าแห่ง<อาชีพ>" over the hero's name at once.
	if is_god():
		_check_achievements()
		set_title(Achievements.index_of(Achievements.GOD_ID))
	return true


## The hero's running max-HP buff (เบ่งเลือด, Hero.refresh_stats): every stats_now
## caller (clamp_vitals, potions, the menus) sees the raised HP while it lasts.
var live_hp_buff := 0.0


func stats_now(buffs := {}) -> Dictionary:
	if live_hp_buff > 0.0 and not buffs.has("hp"):
		buffs = buffs.duplicate()
		buffs["hp"] = live_hp_buff
	var out := HeroStats.compute(profile, buffs)
	# A running Halloween potion also lifts the attack (BOOST_ATK).
	if has_profile and exp_boost_left() > 0.0:
		out["atk"] = float(out["atk"]) * (1.0 + BOOST_ATK)
	# The guild hall's blessing (GuildHallData, พรแห่งโถงกิลด์): +ATK% by the guild's league placement.
	if has_profile:
		var hall := GuildHallData.atk_bonus()
		if hall > 0.0:
			out["atk"] = float(out["atk"]) * (1.0 + hall)
	return out


## The whole save as one copyable text code (base64 of the JSON).
func export_code() -> String:
	if not has_profile:
		return ""
	var snapshot := profile.duplicate(true)
	snapshot["zone"] = String(current_zone)
	return Marshalls.utf8_to_base64(JSON.stringify(snapshot))


## Inspect a backup without changing the active hero or any save slot.
func preview_import(code: String) -> Dictionary:
	var candidate := _decode_import(code)
	if candidate.is_empty():
		return {}
	return {"name": candidate.name, "class": candidate["class"], "level": candidate.level,
		"adv": candidate.adv, "zone": candidate.zone, "play_time": candidate.play_time}


func _decode_import(code: String) -> Dictionary:
	var clean := code.strip_edges()
	if clean.is_empty() or clean.length() > MAX_SAVE_BYTES * 2:
		return {}
	var format := RegEx.new()
	format.compile("^[A-Za-z0-9+/]+={0,2}$")
	if clean.length() % 4 != 0 or format.search(clean) == null:
		return {}
	var decoded := Marshalls.base64_to_utf8(clean)
	if decoded.is_empty() or decoded.length() > MAX_SAVE_BYTES:
		return {}
	var json := JSON.new()
	if json.parse(decoded) != OK:
		return {}
	var parsed: Variant = json.data
	LoyKrathongSaves.clean_profile(parsed)
	if not parsed is Dictionary or not _valid_profile(parsed):
		return {}
	# A code of a character from before the world reopened: that character is gone.
	if old_world(parsed):
		return {}
	return _repair(parsed)


## Commit only after the backup and destination are valid and disk write succeeds.
func import_code(code: String, target_slot := -1) -> bool:
	var destination := slot if target_slot == -1 else target_slot
	if destination < 1 or destination > SLOT_COUNT:
		return false
	var candidate := _decode_import(code)
	if candidate.is_empty():
		return false
	candidate["resume"] = playing
	candidate["saved_at"] = int(Time.get_unix_time_from_system())
	# A code from before the shared storage brings its old storage into the shared one.
	SharedStorage.absorb_profile(candidate)
	if not _write_profile(candidate, destination):
		return false
	profile = candidate
	slot = destination
	has_profile = true
	WorldPlayers.resume_all(WorldPresence.clock())
	world_party.clear()
	_party_members.clear()
	party_forge.clear()
	current_zone = StringName(profile.zone)
	_dirty = false
	_autosave_timer = 0.0
	_party_gear.clear()
	_remember_slot()
	_migrate_costume_items()
	_queue_cloud_save()
	profile_changed.emit()
	inventory_changed.emit()
	quest_changed.emit()
	party_changed.emit()
	gold_changed.emit(int(profile.gold))
	exp_changed.emit()
	profile_imported.emit()
	return true


func save_code_roundtrip() -> bool:
	var code := export_code()
	if code == "":
		return false
	var restored := _decode_import(code)
	var snapshot := profile.duplicate(true)
	snapshot["zone"] = String(current_zone)
	# JSON represents all numbers as floats; normalize both sides through JSON
	# so a type-only change never hides a real lost or changed field.
	return not restored.is_empty() and JSON.parse_string(JSON.stringify(restored)) == JSON.parse_string(JSON.stringify(_repair(snapshot)))


## Which of the save slots (1..SLOT_COUNT) the current profile belongs to.
var slot := 1


# --- The reopening (WORLD_EPOCH) --------------------------------------------------------

## True when a saved character is from before the world reopened: no "world_epoch", or an
## older one.
static func old_world(data: Dictionary) -> bool:
	var e: Variant = data.get("world_epoch")
	return not ((e is int or e is float) and int(e) >= WORLD_EPOCH)


## The reopening on this device: every character slot from before WORLD_EPOCH is deleted
## (its file, its .damaged.json copy; checked on every start, so a slot an old build or
## another tab wrote later goes too), and so is a shared storage without the current epoch
## (คลัง: its items and migration record). The first time on this device also everything else
## kept beside the characters: the backups holding its characters (SaveBackup: they
## would bring the old characters back), and the dungeon ranking, league rounds, stall lots
## bought and guild-war notes cached on this device. Gold, the reward shop's coins and costumes, pets, mounts, mail and
## legend items all live in the character's profile, so they go with it. The settings
## (GameSettings), the last-slot record and the account (the web page's) stay. The world
## players' own file resets itself (WorldPlayers.START_UNIX). Returns the number of
## characters removed; the caller sends the emptied set to the cloud.
func reopen_world() -> int:
	var removed := 0
	for i in range(1, SLOT_COUNT + 1):
		var path := save_path(i)
		if not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		var parsed: Variant = parse_save_text(file.get_as_text()) if file != null else null
		file = null
		if parsed is Dictionary and not old_world(parsed):
			continue
		if DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK:
			removed += 1
		_slot_json.erase(i)
		for extra in [path + ".damaged.json", path + ".tmp"]:
			if FileAccess.file_exists(extra):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(extra))
	if FileAccess.file_exists(LEGACY_SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LEGACY_SAVE_PATH))
	var record := reopen_record()
	var first := int(record.get("epoch", 0)) < WORLD_EPOCH
	# Judged by its own epoch, never by this device's record: the web page installs the online
	# save before the game starts, so a browser without the record yet (another phone, cleared
	# site data) already holds the new world's storage. It was once deleted here for that.
	if FileAccess.file_exists(SharedStorage.PATH) and SharedStorage.file_epoch() < WORLD_EPOCH:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SharedStorage.PATH))
		SharedStorage.read_file()
	if first:
		var beside: Array = [SharedStorage.BAD_PATH, SharedStorage.BAD_PATH + ".1", DungeonRanking.PATH, LeagueRounds.PATH, StallSold.PATH, SelfRefresh.PATH]
		for i in range(1, SLOT_COUNT + 1):
			beside.append(GuildWarResume.NOTE_PATH % i)
		for path in beside:
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		SaveBackup.remove_old_world()
		record = {"epoch": WORLD_EPOCH, "noticed": false, "removed": removed}
	elif removed > 0:
		record["removed"] = int(record.get("removed", 0)) + removed
	if first or removed > 0:
		_write_reopen_record(record)
	if has_profile and old_world(profile):
		has_profile = false
		profile = {}
	return removed


## This device's reopening record ({} before its first reopening).
func reopen_record() -> Dictionary:
	if not FileAccess.file_exists(REOPEN_PATH):
		return {}
	var file := FileAccess.open(REOPEN_PATH, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text()) if file != null else null
	return parsed if parsed is Dictionary else {}


func _write_reopen_record(record: Dictionary) -> void:
	var file := FileAccess.open(REOPEN_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(record))


## The title's one-time notice of the reopening ("" once shown: mark_reopen_noticed), as it
## reads at `now` (the world's clock).
func reopen_notice(now := -1.0) -> String:
	var record := reopen_record()
	if int(record.get("epoch", 0)) < WORLD_EPOCH or bool(record.get("noticed", false)):
		return ""
	return reopen_text(now)


func reopen_text(now := -1.0) -> String:
	if world_open(now):
		return "โลกเปิดใหม่! ตัวละครทั้งหมดถูกรีเซ็ต เริ่มผจญภัยใหม่ได้เลย"
	return "โลกเปิดใหม่! ตัวละครทั้งหมดถูกรีเซ็ต สร้างตัวละครรอได้เลย\nทุกคนเริ่มเลเวล 1 พร้อมกัน %s %s" % [WorldPlayers.open_day_text(), WorldPlayers.open_hour_text()]


## Whether the world is open at `now` (from WorldPlayers.START_UNIX on).
func world_open(now := -1.0) -> bool:
	return WorldPlayers.is_open(WorldPresence.clock() if now < 0.0 else now)


## Tests and desktop runs (TOON_EARLY=1) go in before the opening. The web page has no way
## in early: the opening is the same for everybody (a browser test moves the page's clock).
var early_entry := not OS.has_feature("web") and OS.get_environment("TOON_EARLY") == "1"


## Whether a hero may go into the world now. Until it opens, a new hero is made and waits at
## the title (MainMenu).
func may_enter() -> bool:
	return early_entry or world_open()


func mark_reopen_noticed() -> void:
	var record := reopen_record()
	if record.is_empty():
		record = {"epoch": WORLD_EPOCH}
	record["noticed"] = true
	_write_reopen_record(record)


## Before the reopening moment the world is closed (no world player online, no league
## round): the title's countdown line, "" once it is open.
func reopen_countdown(now := -1.0) -> String:
	var t := WorldPresence.clock() if now < 0.0 else now
	var left := float(WorldPlayers.START_UNIX) - t
	if left <= 0.0:
		return ""
	return "โลกเปิด %s %s · อีก %s" % [WorldPlayers.open_day_text(), WorldPlayers.open_hour_text(), wait_text(left)]


## How long is left, rounded up to whole minutes so that it never reads 0 before the time:
## "9 ชม. 05 นาที", "12 นาที", the last minute in seconds.
static func wait_text(left: float) -> String:
	if left <= 60.0:
		return "%d วินาที" % maxi(1, int(ceil(left)))
	var minutes := int(ceil(left / 60.0))
	if minutes < 60:
		return "%d นาที" % minutes
	return "%d ชม. %02d นาที" % [minutes / 60, minutes % 60]


func save_path(for_slot := -1) -> String:
	return "user://toon_tale_slot_%d.json" % (slot if for_slot < 1 else for_slot)


func _migrate_legacy_save() -> void:
	if FileAccess.file_exists(LEGACY_SAVE_PATH) and not FileAccess.file_exists(save_path(1)):
		var dir := DirAccess.open("user://")
		if dir:
			dir.rename(LEGACY_SAVE_PATH.get_file(), save_path(1).get_file())


## True when the given slot (default: the current one) holds a save.
func has_save(for_slot := -1) -> bool:
	return FileAccess.file_exists(save_path(for_slot))


func any_save() -> bool:
	for i in range(1, SLOT_COUNT + 1):
		if has_save(i):
			return true
	return false


## The first empty slot, or 0 when every slot is taken.
func free_slot() -> int:
	for i in range(1, SLOT_COUNT + 1):
		if not has_save(i):
			return i
	return 0


## The slot file parsed as JSON (null when it is missing, too big or not JSON).
func _read_slot_json(for_slot: int) -> Variant:
	if for_slot < 1 or for_slot > SLOT_COUNT or not has_save(for_slot):
		return null
	var file := FileAccess.open(save_path(for_slot), FileAccess.READ)
	if file == null or file.get_length() > MAX_SAVE_BYTES:
		return null
	return parse_save_text(file.get_as_text())


## A save's JSON text parsed. Godot writes a NaN or infinite float as a bare nan / inf,
## which no JSON reader accepts: one such number made a whole hero unreadable. Those
## numbers are read as 0 (salvage then checks the field like any other). What a past
## festival left in the save goes here, before any check (LoyKrathongSaves).
static func parse_save_text(text: String) -> Variant:
	var json := JSON.new()
	if json.parse(text) != OK and not (_NON_FINITE.search(text) and json.parse(_NON_FINITE.sub(text, "$1 0", true)) == OK):
		return null
	LoyKrathongSaves.clean_profile(json.data)
	return json.data


## A bare nan / inf where a JSON value starts (after ':' '[' or ','). Only tried when
## the text does not parse as it is.
static var _NON_FINITE: RegEx = _non_finite_regex()


static func _non_finite_regex() -> RegEx:
	var re := RegEx.new()
	re.compile("([:\\[,])\\s*-?(?:nan|inf)(?=\\s*[,\\]}])")
	return re


## The slot's profile, {} when the slot is empty or cannot be read at all. A save that
## fails _valid_profile is salvaged (salvage_profile: only the fields and items that fail
## go), never hidden: a check that refused legitimate data once made whole heroes vanish
## from the character select, and the cloud sync then deleted them everywhere.
func _read_slot(for_slot: int) -> Dictionary:
	var parsed: Variant = _read_slot_json(for_slot)
	if not parsed is Dictionary:
		return {}
	if _valid_profile(parsed):
		return parsed
	var saved := salvage_profile(parsed)
	if not saved.is_empty() and not _salvage_logged.has(for_slot):
		_salvage_logged[for_slot] = true
		push_warning("Slot %d failed the save check and was salvaged; dropped: %s" % [for_slot, ", ".join(profile_problems(parsed))])
	return saved


## Slots already reported as salvaged (one warning a run).
var _salvage_logged := {}


## True when the slot holds a file that cannot be read as a hero even after salvage: the
## character select shows it as damaged (เซฟเสียหาย), never as empty, and nothing
## overwrites it (free_slot skips it, the cloud never uploads the account without it).
func slot_damaged(for_slot: int) -> bool:
	return has_save(for_slot) and _read_slot(for_slot).is_empty()


## What the character select shows of a damaged slot: its name and class when they can
## still be read, "damaged": true.
func _damaged_summary(for_slot: int) -> Dictionary:
	var parsed: Variant = _read_slot_json(for_slot)
	var raw: Dictionary = parsed if parsed is Dictionary else {}
	var cls := String(raw.get("class", "")) if raw.get("class") is String else ""
	return {"damaged": true, "class": cls if ClassData.CLASSES.has(StringName(cls)) else String(ClassData.DEFAULT),
		"name": String(raw.get("name", "")).left(80) if raw.get("name") is String else "",
		"level": clampi(int(raw.get("level", 1)), 1, MAX_LEVEL) if _valid_number(raw.get("level")) else 1,
		"adv": 0, "zone": "town", "play_time": 0.0, "saved_at": 0, "rank": 0, "stars": 0, "look": {}, "equip": {}}


## A short summary of a slot for the title screen; {} when it is empty, {"damaged": true,
## ...} when a file is there that cannot be read (slot_damaged).
func slot_info(for_slot: int) -> Dictionary:
	var raw := _read_slot(for_slot)
	if raw.is_empty():
		return _damaged_summary(for_slot) if has_save(for_slot) else {}
	return _slot_summary(raw)


## slot_info plus the look and worn gear (slot_profile_preview) from one read of the
## file: the character select shows all ten slots at once.
func slot_overview(for_slot: int) -> Dictionary:
	var raw := _read_slot(for_slot)
	if raw.is_empty():
		return _damaged_summary(for_slot) if has_save(for_slot) else {}
	var out := _slot_summary(raw)
	var repaired := _repair(raw)
	out["look"] = repaired.get("look", {})
	out["equip"] = repaired.equip
	out["costume"] = _worn_costume(repaired)
	return out


func _slot_summary(raw: Dictionary) -> Dictionary:
	return {
		"class": String(raw.get("class", "warrior")), "name": String(raw.get("name", "?")),
		"level": int(raw.get("level", 1)), "adv": int(raw.get("adv", 0)), "zone": String(raw.get("zone", "town")),
		"play_time": float(raw.get("play_time", 0.0)), "saved_at": int(raw.get("saved_at", 0)),
		"rank": int(raw.get("pvp", {}).get("rp", 0)) if raw.get("pvp", {}) is Dictionary else 0,
		"stars": int(raw.get("paragon", {}).get("level", 0)) if raw.get("paragon", {}) is Dictionary else 0,
	}


## Cosmetic data for a title-screen preview; does not select or load the slot.
func slot_profile_preview(for_slot: int) -> Dictionary:
	var raw := _read_slot(for_slot)
	if raw.is_empty():
		return {}
	var repaired := _repair(raw)
	return {"class": repaired["class"], "adv": repaired.adv,
		"look": repaired.get("look", {}), "equip": repaired.equip, "costume": _worn_costume(repaired)}


## The reward-shop costume a saved profile wears ("" for none or an unknown id).
static func _worn_costume(profile_data: Dictionary) -> String:
	var shop: Variant = profile_data.get(RewardShop.KEY)
	var id := String((shop as Dictionary).get("cos", "")) if shop is Dictionary else ""
	return id if RewardShop.COSTUMES.has(id) else ""


func last_slot() -> int:
	if not FileAccess.file_exists(META_PATH):
		return 1
	var file := FileAccess.open(META_PATH, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(file.get_as_text()) if file else null
	if parsed is Dictionary and _valid_integer(parsed.get("slot", 1), 1, SLOT_COUNT):
		var n := int(parsed.get("slot", 1))
		if n >= 1 and n <= SLOT_COUNT:
			return n
	return 1


func _remember_slot() -> void:
	var file := FileAccess.open(META_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"slot": slot}))


## True while the player is in a zone (false on the title screen). Saved with
## the profile so a reloaded page can drop straight back into the game.
var playing := false

## How long after the last save a reloaded page resumes automatically (seconds).
const RESUME_WINDOW := 12 * 3600


## The browser can discard or reload the page while it is in the background
## (low memory, screen lock). If the last played slot says "in game" and was
## saved recently, the title screen is skipped.
func should_resume() -> bool:
	var raw := _read_slot(last_slot())
	if raw.is_empty():
		return false
	var age := Time.get_unix_time_from_system() - float(raw.get("saved_at", 0))
	return bool(raw.get("resume", false)) and age >= 0.0 and age < RESUME_WINDOW


func save() -> bool:
	if not has_profile:
		return false
	_check_achievements()
	var work_started := Time.get_ticks_usec()
	# Keep the last successful metadata and the dirty state until commit succeeds.
	var snapshot := profile.duplicate(true)
	snapshot["zone"] = String(current_zone)
	snapshot["resume"] = playing
	snapshot["saved_at"] = int(Time.get_unix_time_from_system())
	snapshot["world_epoch"] = WORLD_EPOCH
	if not _write_profile(snapshot, slot):
		_dirty = true
		_note_save_work(work_started)
		return false
	profile["zone"] = snapshot.zone
	profile["resume"] = snapshot.resume
	profile["saved_at"] = snapshot.saved_at
	profile["world_epoch"] = WORLD_EPOCH
	_remember_slot()
	_autosave_timer = 0.0
	_dirty = false
	_save_soon = false
	_queue_cloud_save()
	# The world players' party EXP is kept with the world, beside the slots.
	WorldPlayers.store()
	_note_save_work(work_started)
	SaveBackup.maybe_daily()
	return true


func _note_save_work(started: int) -> void:
	last_save_work_ms=float(Time.get_ticks_usec()-started)/1000.0
	peak_save_work_ms=maxf(peak_save_work_ms,last_save_work_ms)


## Same-directory rename keeps the previous save intact if writing fails.
func _write_profile(snapshot: Dictionary, destination: int) -> bool:
	if destination < 1 or destination > SLOT_COUNT:
		return false
	var path := save_path(destination)
	# Writing a profile the save check refuses is a bug of the code that wrote it: say so
	# loudly (tests fail on it), and the read salvages it rather than hiding the hero.
	var text := JSON.stringify(snapshot)
	# A NaN / infinite number would be written as a bare nan / inf that no JSON reader
	# (the game, the browser, the server) accepts: it is written as 0.
	var as_read: Variant = parse_save_text(text)
	if as_read is Dictionary and _NON_FINITE.search(text) and JSON.new().parse(text) != OK:
		push_error("SAVE CHECK: slot %d held a NaN / infinite number (written as 0)" % destination)
		text = JSON.stringify(as_read)
	if not as_read is Dictionary or not _valid_profile(as_read):
		push_error("SAVE CHECK: slot %d is written with fields the save check refuses: %s" % [destination, ", ".join(profile_problems(as_read)) if as_read is Dictionary else "not JSON"])
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(text)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		return false
	var dir := DirAccess.open("user://")
	if dir == null or dir.rename(path.get_file() + ".tmp", path.get_file()) != OK:
		return false
	_slot_json[destination] = {"stamp": _slot_stamp(destination), "text": text}
	return true


## Loads a slot (default: the current one) and makes it the active one.
func load_game(from_slot := -1) -> bool:
	var target := slot if from_slot < 1 else from_slot
	# A slot restored from a backup or written by an older game may still hold an
	# old storage: it joins the shared one first (SharedStorage.migrate_slots).
	if SharedStorage.migrate_slots() > 0:
		_queue_cloud_save()
	var raw := _read_slot(target)
	if raw.is_empty():
		return false
	# A salvaged save: the file as it was is kept aside once (toon_tale_slot_N.json.damaged.json)
	# and the salvaged hero is written back at once, so the next read is clean.
	var original: Variant = _read_slot_json(target)
	var salvaged: bool = original is Dictionary and not _valid_profile(original)
	if salvaged and not FileAccess.file_exists(save_path(target) + ".damaged.json"):
		var copy := FileAccess.open(save_path(target) + ".damaged.json", FileAccess.WRITE)
		if copy:
			copy.store_string(JSON.stringify(original))
			copy.close()
	slot = target
	profile = _repair(raw)
	has_profile = true
	fill_loadout()
	# Santa boxes opened when a box gave one boost are given back once (SantaBox.refund_old).
	SantaBox.refund_old()
	WorldPlayers.resume_all(WorldPresence.clock())
	world_party.clear()
	_party_members.clear()
	party_forge.clear()
	current_zone = StringName(profile.get("zone", "town"))
	_dirty = false
	_autosave_timer = 0.0
	_party_gear.clear()
	_remember_slot()
	if salvaged:
		var clean := profile.duplicate(true)
		clean["zone"] = String(current_zone)
		if _write_profile(clean, slot):
			_queue_cloud_save()
	_migrate_costume_items()
	_settle_account_guild()
	# หนึ่งในใต้หล้า's crown: the weeks ended while away, and every crown past its end.
	MazeWar.pace_now()
	MazeCrown.settle()
	profile_changed.emit()
	inventory_changed.emit()
	return true


## One guild leader an account (_sync_guild_leaders) and the Legendary Guild Wings
## record of the one played naming the character that holds each pair
## (LegendWings.settle_holders): an old save is put right on its load, written at once.
func _settle_account_guild() -> void:
	var changed := _sync_guild_leaders()
	if LegendWings.settle_holders():
		changed = true
	if changed:
		save()


## Costumes bought before they were items become items once (RewardShop.migrate_items),
## written at once so a reload never makes them again.
func _migrate_costume_items() -> void:
	var before := JSON.stringify(profile.get("flags", {}))
	RewardShop.migrate_items()
	if JSON.stringify(profile.get("flags", {})) != before:
		save()


func delete_save(for_slot := -1) -> void:
	var target := slot if for_slot < 1 else for_slot
	if target < 1 or target > SLOT_COUNT:
		return
	var existed := has_save(target)
	if existed and DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path(target))) != OK:
		return
	_slot_json.erase(target)
	if existed:
		SaveBackup.note_deleted(target)
	if target == slot:
		has_profile = false
		profile = {}
	if existed:
		_queue_cloud_save()


## Read every committed slot, without repairing or mutating its saved data.
## Empty / invalid slots stay absent, so deleting a slot reaches the cloud too.
## A slot whose file is there but cannot be read even after salvage is never left out
## (the server would delete that hero): its raw JSON goes up as it is, and a file that is
## not JSON at all stops the upload ({} here, "" from cloud_bundle_json).
func build_cloud_bundle() -> Dictionary:
	var slots: Dictionary = {}
	for i in range(1, SLOT_COUNT + 1):
		var saved := _read_slot(i)
		if saved.is_empty() and has_save(i):
			var raw: Variant = _read_slot_json(i)
			if not raw is Dictionary:
				return {}
			saved = raw
		if not saved.is_empty():
			slots[String.num_int64(i)] = saved
	var bundle := {"slots": slots, "selectedSlot": clampi(slot, 1, SLOT_COUNT)}
	# The storage every hero shares is part of the save set (SharedStorage).
	bundle.merge(SharedStorage.bundle_fields())
	return bundle


## JSON-encode the already serialized bundle as one JavaScript string value.
## Player names and imported strings must never become executable source.
func _cloud_save_script(serialized_bundle: String) -> String:
	var argument := JSON.stringify(serialized_bundle).replace("\u2028", "\\u2028").replace("\u2029", "\\u2029")
	return "if (typeof window.toonCloudSave === 'function') { window.toonCloudSave(%s); }" % argument


func _queue_cloud_save() -> void:
	if not OS.has_feature("web"):
		return
	var bundle := cloud_bundle_json()
	# "" = a slot file that is not JSON at all: an upload without it would delete it.
	if bundle == "":
		return
	# Handed over by a plain call: WebKit keeps the text of every script a page was ever given,
	# so as a script each autosave stayed in the page for good (WebKitGTK: 1.4 MB a minute with
	# a save of 50 KB, nothing this way).
	var page: Variant = JavaScriptBridge.get_interface("window")
	if page == null:
		JavaScriptBridge.eval(_cloud_save_script(bundle), true)
	elif JavaScriptBridge.eval("typeof window.toonCloudSave === 'function'", true):
		page.toonCloudSave(bundle)


## The JSON text of every saved slot, kept from the last read or write with the file's
## stamp (modified time and size): the autosave (every 10 s while playing) used to read,
## parse and encode all ten slot files again for each upload, a hitch of a frame or two
## on a phone. A slot file changed by anything else is read again.
var _slot_json: Dictionary = {}


func _slot_stamp(for_slot: int) -> String:
	var path := save_path(for_slot)
	if not FileAccess.file_exists(path):
		return ""
	var file := FileAccess.open(path, FileAccess.READ)
	var size := file.get_length() if file != null else -1
	return "%d:%d" % [FileAccess.get_modified_time(path), size]


## build_cloud_bundle() as JSON, from the cached slot texts (the same bytes the server
## gets either way: JSON.stringify of each slot's validated data).
func cloud_bundle_json() -> String:
	var parts: PackedStringArray = []
	for i in range(1, SLOT_COUNT + 1):
		var stamp := _slot_stamp(i)
		var kept: Variant = _slot_json.get(i)
		if stamp == "":
			_slot_json.erase(i)
			continue
		if kept == null or String(kept.stamp) != stamp:
			var saved := _read_slot(i)
			if saved.is_empty():
				# Damaged beyond salvage: its raw JSON goes up as it is (left out, the server
				# would delete the hero); not JSON at all: no upload until it is dealt with.
				var raw: Variant = _read_slot_json(i)
				if not raw is Dictionary:
					return ""
				saved = raw
			kept = {"stamp": stamp, "text": JSON.stringify(saved)}
			_slot_json[i] = kept
		if String(kept.text) != "":
			parts.append("\"%d\":%s" % [i, String(kept.text)])
	return "{\"slots\":{%s},\"selectedSlot\":%d%s}" % [",".join(parts), clampi(slot, 1, SLOT_COUNT), SharedStorage.bundle_fields_json()]


func open_cloud_account() -> void:
	if not OS.has_feature("web"):
		return
	# Commit before opening the panel; account switching itself is handled by
	# the browser, which suppresses old-session uploads before replacing saves.
	if not _save_before_cloud_account():
		return
	JavaScriptBridge.eval("if (typeof window.toonOpenAccountPanel === 'function') { window.toonOpenAccountPanel(); }", true)
	_poll_cloud_modal()


func _save_before_cloud_account() -> bool:
	if has_profile and not save():
		say("บันทึกไม่สำเร็จ กรุณาสำรองรหัสเซฟก่อนเปลี่ยนบัญชี", &"warning")
		return false
	return true


func _poll_cloud_modal() -> void:
	var raw: Variant = JavaScriptBridge.eval("typeof window.toonRuntimePauseMask === 'function' ? window.toonRuntimePauseMask() : (typeof window.toonCloudStatus === 'function' ? window.toonCloudStatus() : null)", true)
	if raw is float or raw is int:
		_apply_web_pause_mask(int(raw))
		return
	if not raw is String:
		return
	var status: Variant = JSON.parse_string(raw)
	if status is Dictionary and status.get("modalOpen") is bool:
		_set_cloud_modal_open(status.modalOpen)


func _apply_web_pause_mask(mask: int) -> void:
	AudioManager.set_backgrounded((mask & 1) != 0)
	_set_cloud_modal_open(mask != 0)


## The flat-screen watchdog only reads a frame of play: a zone, the HUD up, no menu,
## dialog or travel fade over the world.
func _render_watch_ok() -> bool:
	var main := get_tree().current_scene
	if main == null or not main.has_method("_screen_open") or main.get("zone") == null:
		return false
	var hud: Variant = main.get("hud")
	return hud is CanvasItem and (hud as CanvasItem).visible and not bool(main.call("_screen_open"))


func _record_web_session_sample() -> void:
	var hero := get_tree().get_first_node_in_group("hero")
	var sample := {"staticBytes": int(Performance.get_monitor(Performance.MEMORY_STATIC)),
		"videoBytes": int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)),
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"resources": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"orphans": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"fps": Engine.get_frames_per_second(), "quality": GameSettings.quality,
		"pressure": MemoryGuard.pressure, "pressureRaises": MemoryGuard.raises, "heapMB": MemoryGuard.heap_mb,
		"sweeps": Housekeeping.sweeps, "sweepPeakUsec": Housekeeping.peak_usec,
		"scale3d": MemoryGuard.scale_3d, "emitters": get_tree().root.find_children("*", "CPUParticles3D", true, false).size(),
		"renderFallback": RenderWatchdog.step, "flatScreens": RenderWatchdog.flat_count,
		"starvedFrames": RenderWatchdog.starved_count, "pixelReads": RenderWatchdog.pixel_reads,
		"vfx": VfxBudget.report(), "materialsHeld": MaterialKeeper.held(),
		"drawCalls": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"triangles": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"renderObjects": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"processMs": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		"physicsMs": Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
		"soundPlayRequests": AudioManager.sound_play_requests,
		"saveWorkMs": last_save_work_ms, "savePeakMs": peak_save_work_ms,
		"audioStreamMode": AudioManager.uses_stream_playback(), "audioStallSeconds": minf(AudioServer.get_time_since_last_mix(), 3600.0),
		"zone": String(current_zone), "class": String(class_id()),
		"audioState": str(JavaScriptBridge.eval("window.toonAudioState ? window.toonAudioState() : 'none'", true)),
		"loot": get_tree().get_nodes_in_group("loot").size(),
		"auto": hero is Hero and hero.auto, "kills": int(profile.get("kills", 0)),
		"saveAgeSeconds": maxi(0, int(Time.get_unix_time_from_system()) - int(profile.get("saved_at", Time.get_unix_time_from_system())))}
	for key in ["particles", "decorations", "lights"]:
		if sample.vfx is Dictionary and sample.vfx.has(key):
			sample[key] = sample.vfx[key]
	sample.merge(RenderWatchdog.camera_report(get_tree()))
	# What the game was doing (a report ended with the world standing still for a minute).
	var main := get_tree().current_scene
	sample["paused"] = get_tree().paused
	sample["screenOpen"] = main != null and main.has_method("_screen_open") and bool(main.call("_screen_open"))
	sample["heroDead"] = hero is Hero and (hero as Hero).is_dead()
	sample["hot"] = MemoryGuard.hot
	sample["hotSeconds"] = snappedf(MemoryGuard.hot_seconds, 1.0)
	sample["stallSaves"] = stall_saves
	if hero is Hero:
		sample["lastSkill"]=hero.last_cast_id
		if hero.field is Zone and hero.field.tower_run:
			var run:TowerRun=hero.field.tower_run
			sample.merge({"towerFloor":run.floor_no,"towerState":run.state,"pendingSpawns":run._pending.size(),"spawnWorkMs":run.last_spawn_ms,"spawnPeakMs":run.peak_spawn_ms})
	JavaScriptBridge.eval("if (window.toonSession) window.toonSession.sample(%s);" % JSON.stringify(JSON.stringify(sample)), true)


func _watch_ios_rest() -> void:
	var up := SelfRefresh.up()
	if up < float(IOS_REST_SECONDS) or up < _rest_next or not MemoryGuard.ios():
		return
	var main := get_tree().current_scene
	if main == null or not main.has_method("refresh_here") or main.has_node("RestPromptLayer"):
		return  # the last one is still up
	# Never in a war, a run or a boss fight, over an open screen, or where the page could not
	# come back (SelfRefresh.problem_here): asked again in a while.
	if SelfRefresh.problem_here(main) != "":
		_rest_next = up + REST_RETRY
		return
	_rest_shown = true
	_rest_next = up + float(IOS_REST_AGAIN)
	save()
	# On its own layer above the HUD (a CanvasLayer at 10): under it the HUD took the taps
	# and the button could not be pressed.
	var layer := CanvasLayer.new()
	layer.name = "RestPromptLayer"
	layer.layer = REST_PROMPT_LAYER
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	main.add_child(layer)
	# The game runs on under it: a hero hunting by itself hunts on until somebody answers.
	var now: bool = await ModalDialog.confirm(layer, "คืนหน่วยความจำ", "เปิดเกมต่อเนื่องมา %d นาทีแล้ว iPhone มักปิดเกมเองเมื่อเปิดนานเกินครึ่งชั่วโมง\n\nรีเฟรชตอนนี้ เกมจะเซฟ โหลดใหม่ แล้วกลับมาที่เดิมเอง" % int(up / 60.0), "รีเฟรชเลย", "ไว้ทีหลัง")
	if is_instance_valid(layer):
		layer.queue_free()
	_rest_next = maxf(_rest_next, SelfRefresh.up() + float(IOS_REST_AGAIN))
	if now and is_instance_valid(main):
		main.call("refresh_here")


func _watch_audio_stall() -> void:
	var stalled := AudioServer.get_time_since_last_mix() > AUDIO_STALL_SAVE_SECONDS
	if SelfRefresh.awaiting_touch:
		# Back from a refresh of its own, the page is silent until somebody touches it.
		SelfRefresh.awaiting_touch = stalled
		return
	if stalled == _audio_stall_saved:
		return
	_audio_stall_saved = stalled
	if stalled and str(JavaScriptBridge.eval("document.visibilityState", true)) == "hidden":
		return  # a hidden page stops mixing on purpose; leaving it already saved
	JavaScriptBridge.eval("if (window.toonSession && window.toonSession.mark) window.toonSession.mark('%s');" % ("audio_stall" if stalled else "audio_back"), true)
	if stalled:
		stall_saves += 1
		save()


func _set_cloud_modal_open(open: bool) -> void:
	if open == _cloud_modal_paused:
		return
	if open:
		_cloud_previous_pause = get_tree().paused
		get_tree().paused = true
	else:
		get_tree().paused = _cloud_previous_pause
	_cloud_modal_paused = open


## Reject wrong types before any typed gameplay code can touch imported JSON.
## Missing optional fields are supported for older saves; malformed ones are not.
func _valid_profile(data: Dictionary) -> bool:
	if not data.get("class") is String or not ClassData.CLASSES.has(StringName(data["class"])):
		return false
	if not _valid_integer(data.get("level"), 1, MAX_LEVEL):
		return false
	if not _valid_integer(data.get("version", SAVE_VERSION), 1, SAVE_VERSION):
		return false
	for key in ["exp", "points", "skill_points", "gold", "hp", "mp", "kills", "deaths", "saved_at"]:
		if not _valid_integer(data.get(key, 0)):
			return false
	if not _valid_number(data.get("play_time", 0.0)) or not _valid_integer(data.get("adv", 0), 0, JobData.MAX_ADV):
		return false
	# The God step exists only at Lv.100 with ★300.
	if int(data.get("adv", 0)) >= JobData.GOD_ADV and (int(data.get("level", 1)) < MAX_LEVEL or not data.get("paragon", {}) is Dictionary or not _valid_integer(data.get("paragon", {}).get("level", 0), JobData.GOD_STARS, PARAGON_MAX)):
		return false
	# The Ascension (adv 6) exists only at ★500 (JobData.ASCEND_STARS, AscensionData).
	if int(data.get("adv", 0)) >= JobData.ASCEND_ADV and not _valid_integer(data.get("paragon", {}).get("level", 0), JobData.ASCEND_STARS, PARAGON_MAX):
		return false
	if not _valid_integer(data.get("bag_slots", BASE_BAG), BASE_BAG, MAX_BAG):
		return false
	for key in ["name", "zone", "job", "spawn_override"]:
		if data.has(key) and not data[key] is String:
			return false
	for key in ["resume", "job3"]:
		if data.has(key) and not data[key] is bool:
			return false
	for key in ["attrs", "skills", "equip", "quests", "flags", "boss_kills", "boss_pity", "pvp", "tower", "paragon", "ach", "look", "daily", "books", "skill_use"]:
		if data.has(key) and not data[key] is Dictionary:
			return false
	for id in data.get("books", {}):
		if not id is String or not _valid_integer(data.books[id], 1, 1):
			return false
	for id in data.get("skill_use", {}):
		var v: Variant = data.skill_use[id]
		if not id is String or not v is Array or (v as Array).size() != 2 or not _valid_integer(v[0]) or not _valid_integer(v[1], 0, int(v[0]) if _valid_integer(v[0]) else 0):
			return false
	for key in ["inv", "storage", "loadout", "bar_off", "party"]:
		if data.has(key) and not data[key] is Array:
			return false
	# Mounts (MountData): {id: level} and the active id. Old saves kept a list of owned
	# ids (level 1). Unknown ids are dropped by _repair.
	if data.has("mounts"):
		if data.mounts is Array:
			if (data.mounts as Array).size() > 64:
				return false
			for id in data.mounts:
				if not id is String:
					return false
		elif data.mounts is Dictionary:
			if (data.mounts as Dictionary).size() > 64:
				return false
			for id in data.mounts:
				if not id is String or not _valid_integer(data.mounts[id], 0, MountData.MAX_LEVEL):
					return false
		else:
			return false
	if data.has("mount") and not data.mount is String:
		return false
	# The pet (PetData): an id, "" before one is chosen. Saves from before pets have none;
	# an unknown id is dropped by _repair.
	if data.has("pet") and (not data.pet is String or (data.pet as String).length() > PET_ID_MAX):
		return false
	for key in ["attrs", "skills", "boss_kills", "boss_pity", "pvp", "tower", "look"]:
		for value in data.get(key, {}).values():
			if not _valid_integer(value):
				return false
	# Flags are counters (integers) or short text such as a day ("2026-11-06") or the
	# party raid's open run ("2026-11-06#2"). A text flag never makes a hero unreadable:
	# an earlier check allowed only two named ones, so the raid's day flags hid the
	# whole hero after a reload.
	for key in data.get("flags", {}):
		var value: Variant = data.flags[key]
		if value is String:
			if (value as String).length() > FLAG_TEXT_MAX:
				return false
		elif not _valid_integer(value):
			return false
	# The hero's stall (PlayerStall): its lots are items like the bag's.
	if data.has("stall") and not PlayerStall.valid(data.stall):
		return false
	# Daily / weekly quests and the reward pass (DailyPass).
	if data.has(DailyPass.KEY) and not DailyPass.valid(data[DailyPass.KEY]):
		return false
	# The field bosses this hero saw fall (BossWorld): {zone: {at, by}}.
	if data.has(BossWorld.KEY) and not BossWorld.valid(data[BossWorld.KEY]):
		return false
	# เขาวงกตหนึ่งในใต้หล้า: the hero's kills a week and the champions seen (MazeWar).
	if data.has(MazeWar.KEY) and not MazeWar.valid(data[MazeWar.KEY]):
		return false
	# The dragon hunt week's record (DragonHunt).
	if data.has(DragonHunt.KEY) and not DragonHunt.valid(data[DragonHunt.KEY]):
		return false
	# The hero's friends among the world players (Friends).
	if data.has(Friends.KEY) and not Friends.valid(data[Friends.KEY]):
		return false
	for value in data.get("ach", {}).values():
		if not value is bool:
			return false
	# Who leads each guild (set_guild_leader): {"<guild id>": "<member name>" | ""}.
	if data.has("guild_leaders"):
		var leaders: Variant = data.guild_leaders
		if not leaders is Dictionary or (leaders as Dictionary).size() > 8:
			return false
		for key in leaders:
			if not key is String or not leaders[key] is String or String(leaders[key]).length() > GUILD_LEADER_NAME_MAX:
				return false
	# The weekly guild league record (GuildLeague).
	if data.has(GuildLeague.KEY) and not GuildLeague.valid(data[GuildLeague.KEY]):
		return false
	# The Legendary Guild Wings record (LegendWings): who holds each season's pair.
	if data.has(LegendWings.KEY) and not LegendWings.valid_record(data[LegendWings.KEY]):
		return false
	# The reward exchange's currencies and unlocks (RewardShop).
	if data.has(RewardShop.KEY) and not RewardShop.valid(data[RewardShop.KEY]):
		return false
	# หนึ่งในใต้หล้า's crown record (MazeCrown).
	if data.has(MazeCrown.KEY) and not MazeCrown.valid_record(data[MazeCrown.KEY]):
		return false
	# The week's rare collection record (WeeklyCollect).
	if data.has(WeeklyCollect.KEY) and not WeeklyCollect.valid(data[WeeklyCollect.KEY]):
		return false
	if data.has("gw_last"):
		var last: Variant = data.gw_last
		if not last is Dictionary or not last.get("rows", []) is Array or (last.get("rows", []) as Array).size() > 200:
			return false
		for key in ["our_guild", "their_guild"]:
			if not last.get(key, "") is String:
				return false
		for key in ["score_us", "score_them", "at"]:
			if not _valid_integer(last.get(key, 0)):
				return false
		for r in last.get("rows", []):
			if not r is Dictionary or not r.get("name", "") is String or not r.get("class", "") is String:
				return false
			for key in ["team", "kills", "deaths"]:
				if not _valid_integer(r.get(key, 0)):
					return false
	for key in ["inv", "storage"]:
		if data.get(key, []).size() > (MAX_BAG + BAG_OVERFLOW if key == "inv" else LEGACY_STORAGE_SIZE):
			return false
		for item in data.get(key, []):
			if not _valid_item(item):
				return false
	for equip_slot in data.get("equip", {}):
		var item: Variant = data.equip[equip_slot]
		if not ItemData.EQUIP_SLOTS.has(equip_slot) or not _valid_item(item):
			return false
		if item.kind != "equip" or item.slot != equip_slot:
			return false
	for skill_id in data.get("loadout", []) + data.get("bar_off", []):
		if not skill_id is String:
			return false
	for state in data.get("quests", {}).values():
		if not state is Dictionary or state.get("status", "new") not in ["new", "active", "ready", "done"] or not _valid_integer(state.get("progress", 0)):
			return false
	var para: Dictionary = data.get("paragon", {})
	for key in para:
		if key not in ["level", "exp", "points", "spent", "alloc", "special", "tree", "skills"]:
			return false
	if not _valid_integer(para.get("level", 0), 0, PARAGON_MAX) or not para.get("alloc", {}) is Dictionary:
		return false
	for key in ["exp", "points", "spent"]:
		if not _valid_integer(para.get(key, 0)):
			return false
	for key in para.get("alloc", {}):
		if not PARAGON_STATS.has(key) or not _valid_integer(para.alloc[key], 0, int(PARAGON_STATS[key][2])):
			return false
	# The special pool (★301+): ints 0..40 a stat, no more in all than the stars earned.
	if para.has("special"):
		if not para.special is Dictionary:
			return false
		for key in para.special:
			if not SPECIAL_STATS.has(key) or not _valid_integer(para.special[key], 0, int(SPECIAL_STATS[key][2])):
				return false
		if special_spent_of(para.special) > special_earned(int(para.get("level", 0))):
			return false
	# The star tree (StarTree): known nodes, ints 0..their max, open, no more than earned.
	if para.has("tree"):
		if not para.tree is Dictionary:
			return false
		for key in para.tree:
			if not StarTree.NODES.has(key) or not _valid_integer(para.tree[key], 0, int(StarTree.NODES[key][5])):
				return false
		if StarTree.repair(para.tree, int(para.get("level", 0)), SkillPath.spent_of(SkillPath.clean(para.get("skills"), data.get("class", "")))) != StarTree.clean(para.tree):
			return false
	# The skill path (SkillPath): its class's damage lines, [strength, mastery] in range.
	if para.has("skills"):
		if not para.skills is Dictionary:
			return false
		var lines := SkillPath.lines(data.get("class", ""))
		for key in para.skills:
			var v: Variant = para.skills[key]
			if not lines.has(key) or not v is Array or (v as Array).size() != 2 or not _valid_integer(v[0], 0, SkillPath.STRENGTH_MAX) or not _valid_integer(v[1], 0, SkillPath.MASTERY_MAX):
				return false
			if int(v[0]) < SkillPath.OPEN_AT and int(v[1]) > 0:
				return false
		if SkillPath.spent_of(para.skills) > StarTree.earned(int(para.get("level", 0))):
			return false
	for member in data.get("party", []):
		if not member is Dictionary or not member.get("class") is String or not ClassData.IDS.has(StringName(member["class"])):
			return false
		if not member.get("name", "") is String or not _valid_integer(member.get("level", 1), 1, MAX_LEVEL) or not _valid_integer(member.get("exp", 0)):
			return false
		if not _valid_integer(member.get("stars", 0), 0, PARAGON_MAX) or not _valid_integer(member.get("star_exp", 0)):
			return false
		if member.get("stance", "follow") not in STANCES or member.get("trait", "brave") not in TRAIT_NAMES:
			return false
		for key in ["potions", "mp_potions", "hp", "mp"]:
			if not _valid_integer(member.get(key, 0)):
				return false
		if not member.get("look", {}) is Dictionary:
			return false
		for value in member.get("look", {}).values():
			if not _valid_integer(value):
				return false
	if data.has("daily"):
		var daily_data: Dictionary = data.daily
		if not daily_data.get("chest", false) is bool:
			return false
		if not daily_data.get("date", "") is String or not daily_data.get("zone", "town") is String or not daily_data.get("quests", []) is Array:
			return false
		for entry in daily_data.get("quests", []):
			if not entry is Dictionary or not entry.get("id") is String or daily_template(entry.id).is_empty():
				return false
			if not _valid_integer(entry.get("progress", 0)) or not _valid_integer(entry.get("target", 0)) or not entry.get("claimed", false) is bool:
				return false
	return true


## The fields salvage_profile rebuilds rather than drops: a hero cannot be read without them.
const SALVAGE_CORE: Array[String] = ["class", "level", "version", "paragon", "adv"]


## The smallest profile salvage checks a field against: the class (unknown = {}), the
## level, the stars and the advancement, each repaired if it fails on its own.
func _salvage_core(data: Dictionary) -> Dictionary:
	# The class and the level are never salvaged: without them (or with a level no hero
	# can have) it is not a hero's save.
	if not data.get("class") is String or not ClassData.CLASSES.has(StringName(data["class"])) or not _valid_integer(data.get("level"), 1, MAX_LEVEL):
		return {}
	var core := {"class": data["class"], "version": SAVE_VERSION, "level": data.level}
	var para: Variant = _salvage_value(func(v): return core.merged({"paragon": v}), data.get("paragon", {}), 2, [], "paragon")
	core["paragon"] = para if para is Dictionary else {}
	if _valid_profile(core.merged({"adv": data.get("adv", 0)})):
		core["adv"] = data.get("adv", 0)
	elif _valid_number(data.get("adv"), -INF, INF):
		core["adv"] = clampi(int(data.adv), 0, JobData.LEGEND_ADV)
	return core


## A profile that fails _valid_profile with only what fails taken out: each field (and
## inside it each entry, each item, each flag) is checked beside the core on its own;
## what passes stays, what fails goes. {} when even the class cannot be read. The game
## then repairs it as it does every save (_repair). [param dropped] gets the paths taken out.
func salvage_profile(data: Dictionary, dropped: Array = []) -> Dictionary:
	var core := _salvage_core(data)
	if core.is_empty():
		dropped.append("class")
		return {}
	var out := core.duplicate(true)
	for key in data:
		if not key is String:
			dropped.append(str(key))
			continue
		if key in SALVAGE_CORE:
			if key != "version" and not _same_value(data[key], core.get(key)):
				dropped.append(String(key))
			continue
		var kept: Variant = _salvage_value(func(v): return core.merged({key: v}), data[key], 2, dropped, String(key))
		if typeof(kept) != TYPE_NIL:
			out[key] = kept
	# Fields that pass alone but not together (none today): drop them one by one.
	if not _valid_profile(out):
		for key in out.keys():
			if key in SALVAGE_CORE:
				continue
			var trial := out.duplicate()
			trial.erase(key)
			if _valid_profile(trial):
				dropped.append(String(key))
				return trial
		return {}
	return out


## Value [param value] salvaged where [param place] puts it into a probe profile: kept
## when the probe passes; else (a dictionary or list, [param depth] levels down) only the
## entries that pass; null when nothing of it can stay.
func _salvage_value(place: Callable, value: Variant, depth: int, dropped: Array, path: String) -> Variant:
	if _valid_profile(place.call(value)):
		return value
	if depth > 0 and value is Dictionary:
		var kept := {}
		for k in value:
			var sub: Variant = _salvage_value(func(v): return place.call({k: v}), value[k], depth - 1, dropped, "%s.%s" % [path, str(k)])
			if typeof(sub) != TYPE_NIL:
				kept[k] = sub
		if _valid_profile(place.call(kept)):
			return kept
	elif depth > 0 and value is Array:
		var kept := []
		for i in (value as Array).size():
			var sub: Variant = _salvage_value(func(v): return place.call([v]), value[i], depth - 1, dropped, "%s[%d]" % [path, i])
			if typeof(sub) != TYPE_NIL:
				kept.append(sub)
		# Too many entries (a size limit): the last ones go, not the whole list.
		var guard := 0
		while not kept.is_empty() and not _valid_profile(place.call(kept)) and guard < 64:
			kept.pop_back()
			dropped.append("%s[%d]" % [path, kept.size()])
			guard += 1
		if _valid_profile(place.call(kept)):
			return kept
	dropped.append(path)
	return null


## The same JSON value (1 and 1.0 are).
func _same_value(a: Variant, b: Variant) -> bool:
	if (a is int or a is float) and (b is int or b is float):
		return float(a) == float(b)
	return typeof(a) == typeof(b) and a == b


## What salvage_profile would take out of [param data] ([] for a valid profile).
func profile_problems(data: Dictionary) -> Array:
	if _valid_profile(data):
		return []
	var dropped: Array = []
	salvage_profile(data, dropped)
	return dropped


func _valid_number(value: Variant, minimum := 0.0, maximum := float(MAX_SAVE_NUMBER)) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) >= minimum and float(value) <= maximum


func _valid_integer(value: Variant, minimum := 0, maximum := MAX_SAVE_NUMBER) -> bool:
	return _valid_number(value, float(minimum), float(maximum)) and float(value) == floor(float(value))


func _valid_item(value: Variant) -> bool:
	if not value is Dictionary:
		return false
	var item: Dictionary = value
	# The player's lock (ItemData.LOCK_KEY) is only ever true.
	if item.has(ItemData.LOCK_KEY) and item[ItemData.LOCK_KEY] != true:
		return false
	if item.get("kind") in ["potion", "jewel"]:
		# Stack items never contain equipment fields. Refuse ambiguous data before
		# item repair or UI code can accidentally interpret those nested values.
		for key in ["stats", "gems", "level", "rarity", "price", "plus", "sockets"]:
			if item.has(key):
				return false
		if item.kind == "jewel":
			return _valid_integer(item.get("count", 1), 1) and ItemData.JEWELS.has(item.get("id"))
		return _valid_integer(item.get("count", 1), 1) and ItemData.POTIONS.has(item.get("id"))
	# A skill book (SkillBook.item): a book stage id, that stage's class and a count, nothing else.
	if item.get("kind") == SkillBook.KIND:
		return SkillBook.valid_item(item)
	# A reward-shop costume (RewardShop.costume_item): its id and grade, nothing else.
	if item.get("kind") == "costume":
		return RewardShop.valid_costume_item(item)
	if item.get("kind") != "equip" or not item.get("slot") is String or not ItemData.EQUIP_SLOTS.has(item.get("slot")):
		return false
	for key in ["uid", "name", "class", "set", "base", "boss"]:
		if not item.get(key, "") is String:
			return false
	if item.has("star_tier"):
		if not _valid_integer(item.star_tier, 50, 200) or not StarProgression.TIERS.has(int(item.star_tier)) or not ClassData.IDS.has(StringName(item.get("star_class", ""))): return false
	if item.has("collection"):
		if not DivineGearData.is_item(item) or not DivineGearData.SLOTS.has(item.slot): return false
		if item.get("star_tier") != 200 or item.get("level") != 300 or item.get("class") != item.get("star_class"): return false
		if item.get("set") != DivineGearData.set_id(String(item.get("class", ""))): return false
	# A 250-star set piece (SetGearData): its class, slot, base and Lv.350 must agree.
	if item.has("set_gear") and (item.has("star_tier") or item.has("collection") or not SetGearData.valid(item)):
		return false
	# A Dragon God weapon or pair of 300★ wings (DragonGearData): fixed fields, stats in range.
	if item.has(DragonGearData.KEY) and not DragonGearData.valid(item):
		return false
	# A ★500 piece (Star500Gear): its class, slot, base, Lv.600 and stats in range.
	if item.has(Star500Gear.KEY) and not Star500Gear.valid(item):
		return false
	if item.has(ChaturGear.KEY) and not ChaturGear.valid(item):
		return false
	# A ★350 piece (Star350Gear): its class, slot, base, Lv.450 and stats in range.
	if item.has(Star350Gear.KEY) and not Star350Gear.valid(item):
		return false
	# A pair of the Legendary Guild Wings (LegendWings): its fixed fields and stats.
	if (item.has("legend_week") or item.has("legend_guild")) and not LegendWings.valid_item(item):
		return false
	if not item.get("stats", {}) is Dictionary:
		return false
	# Gems and sockets are gone (the gem system was removed): gear carries neither.
	if item.has("gems") or item.has("sockets"):
		return false
	if item.get("base", "") != "wings" and not ItemData.NAMES.has(item.get("base")):
		return false
	if item.get("slot") == "wings" and not (ItemData.WING_INFO.has(item.get("wing")) or ItemData.LEGACY_WING_KINDS.has(item.get("wing"))):
		return false
	if item.get("class", "") != "" and not ClassData.CLASSES.has(StringName(item["class"])):
		return false
	if not _valid_integer(item.get("level"), 1) or not _valid_integer(item.get("rarity", 0), 0, 4):
		return false
	if not _valid_integer(item.get("plus", 0), 0, ItemData.MAX_PLUS) or not _valid_integer(item.get("price", 0)):
		return false
	for key in item.get("stats", {}):
		if not ItemData.STAT_LABELS.has(key) or not _valid_number(item.stats[key], 0.0, 10000000.0):
			return false
	return true


## JSON turns ints into floats: restore the types the game expects.
func _repair(data: Dictionary) -> Dictionary:
	var has_hp := data.has("hp")
	var has_mp := data.has("mp")
	for key in ["level", "exp", "points", "skill_points", "gold", "hp", "mp", "kills", "deaths"]:
		data[key] = int(data.get(key, 0))
	data["level"] = maxi(1, int(data["level"]))
	data["version"] = SAVE_VERSION
	data["name"] = String(data.get("name", "ฮีโร่")).strip_edges().left(80)
	data["play_time"] = float(data.get("play_time", 0.0))
	var zone := StringName(data.get("zone", "town"))
	data["zone"] = String(zone) if ZoneData.ZONES.has(zone) and zone not in [&"pvp", &"tower", &"guildwar"] else "town"
	# The guild hall's notice the hero wrote as leader (GuildHallData): short text or nothing.
	if data.has(GuildHallData.NOTICE_KEY):
		if data[GuildHallData.NOTICE_KEY] is String:
			data[GuildHallData.NOTICE_KEY] = String(data[GuildHallData.NOTICE_KEY]).left(GuildHallData.NOTICE_MAX)
		else:
			data.erase(GuildHallData.NOTICE_KEY)
	# Only the body is kept: an old save's hair / eye / skin colours and accessory are
	# dropped (heroes wear their body's own look).
	if data.get("look") is Dictionary:
		data["look"] = FaceKit.hero_look(data["look"])
	for key in ["attrs", "skills", "equip", "quests", "flags", "boss_kills", "boss_pity", "pvp"]:
		if not data.get(key) is Dictionary:
			data[key] = {}
	if not data.get("inv") is Array:
		data["inv"] = []
	if not data.get("storage") is Array:
		data["storage"] = []
	data["bag_slots"] = int(data.get("bag_slots", BASE_BAG))
	for stored in data["storage"]:
		_repair_item(stored)
	for key in ["str", "int", "dex", "vit"]:
		data.attrs[key] = int(data.attrs.get(key, 0))
	for skill_id in data.skills.keys():
		data.skills[skill_id] = clampi(int(data.skills[skill_id]), 0, MAX_SKILL_RANK)
	# Older saves: "job" (first advancement) and "job3" (second) became the "adv" step count.
	if not data.has("adv"):
		data["adv"] = 0
		if data.get("job", "") != "":
			data["adv"] = 2 if bool(data.get("job3", false)) else 1
	data.erase("job")
	data.erase("job3")
	data["adv"] = clampi(int(data["adv"]), 0, JobData.MAX_ADV)
	for key in data["flags"]:
		if data["flags"][key] is float:
			data["flags"][key] = int(data["flags"][key])
	for key in data["pvp"]:
		data["pvp"][key] = int(data["pvp"][key])
	for key in data["boss_pity"]:
		data["boss_pity"][key] = maxi(0, int(data["boss_pity"][key]))
	if data.get(BossWorld.KEY) is Dictionary:
		var book: Dictionary = data[BossWorld.KEY]
		for key in book.keys():
			var e: Variant = book[key]
			if e is Dictionary:
				book[key] = {"at": int(e.get("at", 0)), "by": String(e.get("by", "")).left(BossWorld.NAME_MAX)}
		BossWorld.prune(book, WorldPresence.clock())
	else:
		data.erase(BossWorld.KEY)
	if not data.get("tower") is Dictionary:
		data["tower"] = {}
	for key in data["tower"]:
		data["tower"][key] = int(data["tower"][key])
	if not data.get("paragon") is Dictionary:
		data["paragon"] = {}
	for key in data["paragon"]:
		if data["paragon"][key] is Dictionary:
			for k2 in data["paragon"][key]:
				data["paragon"][key][k2] = int(data["paragon"][key][k2])
		else:
			data["paragon"][key] = int(data["paragon"][key])
	_migrate_skills(data)
	for item in data.inv:
		_repair_item(item)
	for slot in data.equip:
		_repair_item(data.equip[slot])
	# Wings from before class wings turn into this class's pair.
	for item in data.inv + data.storage + data.equip.values():
		if item is Dictionary:
			ItemData.migrate_wings(item, String(data.get("class", "warrior")))
	StarWingData.migrate_profile(data)
	LegendWings.repair(data)
	_repair_mounts(data)
	data["pet"] = PetData.chosen(data)
	# Saves from before the stall get an empty one.
	PlayerStall.repair(data)
	DailyPass.repair(data)
	DragonHunt.repair(data)
	Friends.repair(data)
	MazeWar.repair(data)
	# The four guilds: every hero from before them leaves its guild once and picks again
	# at the guild registrar (everything else stays).
	migrate_guild4(data)
	# Guild leaders: only the world's guilds, a name each ("" = the default leader).
	if data.has("guild_leaders"):
		var leaders := {}
		var raw_leaders: Variant = data.guild_leaders
		if raw_leaders is Dictionary:
			for key in raw_leaders:
				var g := String(key)
				if g.is_valid_int() and WorldPlayers.GUILD_NAMES.has(int(g)) and raw_leaders[key] is String:
					leaders[str(int(g))] = String(raw_leaders[key]).strip_edges().left(GUILD_LEADER_NAME_MAX)
		data["guild_leaders"] = leaders
	GuildLeague.repair(data)
	RewardShop.repair(data)
	MazeCrown.repair(data)
	WeeklyCollect.repair(data)
	# Recover overflow stranded by saves from before the Lv.100 handoff fix.
	if int(data.level) == MAX_LEVEL and int(data.exp) > 0:
		var para: Dictionary = data.paragon
		para["level"] = int(para.get("level", 0))
		para["exp"] = int(para.get("exp", 0)) + int(data.exp)
		para["points"] = int(para.get("points", 0))
		while int(para.level) < PARAGON_MAX:
			var need := HeroStats.star_need(int(para.level))
			if int(para.exp) < need:
				break
			para["exp"] = int(para.exp) - need
			para["level"] = int(para.level) + 1
			if int(para.level) <= PARAGON_BASE_MAX:
				para["points"] = int(para.points) + 1
		if int(para.level) == PARAGON_MAX:
			para["exp"] = 0
		data["exp"] = 0
	# The special pool (★301+): its five stats only, 0..40 each, no more than earned.
	repair_special(data.paragon)
	# The star tree: known nodes, open ones, no more than the stars earned.
	var path := SkillPath.clean(data.paragon.get("skills", {}), data.get("class", ""))
	if SkillPath.spent_of(path) > StarTree.earned(int(data.paragon.get("level", 0))):
		path = {}
	data.paragon["skills"] = path
	data.paragon["tree"] = StarTree.repair(data.paragon.get("tree", {}), int(data.paragon.get("level", 0)), SkillPath.spent_of(path))
	# Skill books: only its class's; uses: [uses, worthy] ints, the ranks they give.
	data["books"] = SkillBook.clean_books(data.get("books"), data.get("class", ""))
	data["skill_use"] = SkillBook.clean_uses(data.get("skill_use"))
	for id in data.skill_use:
		data.skills[id] = maxi(int(data.skills.get(id, 1)), SkillBook.rank_of(int(data.skill_use[id][0]), int(data.skill_use[id][1])))
	# The Ascension needs ★500: below it the hero is back to the God step.
	if int(data["adv"]) >= JobData.ASCEND_ADV and int(data.paragon.get("level", 0)) < JobData.ASCEND_STARS:
		data["adv"] = JobData.GOD_ADV
	# The God step needs Lv.100 and ★300: anything less falls back to the legend step.
	if int(data["adv"]) >= JobData.GOD_ADV and (int(data.level) < MAX_LEVEL or int(data.paragon.get("level", 0)) < JobData.GOD_STARS):
		data["adv"] = JobData.LEGEND_ADV
	# Milestone skill points used to be claimed in the retired Star Path menu.
	StarProgression.grant_milestones(data)
	# The hired AI companion retired: the party is made of world players now (party_invite).
	if data.has("party"):
		data["party"] = []
	for entry in data.get("daily", {}).get("quests", []):
		entry["progress"] = int(entry.get("progress", 0))
		if entry.has("target"):
			entry["target"] = int(entry["target"])
		entry["claimed"] = bool(entry.get("claimed", false))
	var stats := HeroStats.compute(data)
	data["hp"] = clampi(int(data.hp), 0, int(stats.max_hp)) if has_hp else int(stats.max_hp)
	data["mp"] = clampi(int(data.mp), 0, int(stats.max_mp)) if has_mp else int(stats.max_mp)
	return data


## Saves from before the Priston Tale skill system: refund the skill points
## spent on the old skills and start with a fresh bar.
## Skills that changed id: the rank and the bar slot carry over.
const RENAMED_SKILLS := {"wind_drake": "fairy_spirit"}


func _migrate_skills(data: Dictionary) -> void:
	var cls := StringName(data.get("class", "warrior"))
	for old in RENAMED_SKILLS:
		var now: String = RENAMED_SKILLS[old]
		if data.skills.has(old):
			if not data.skills.has(now):
				data.skills[now] = data.skills[old]
			data.skills.erase(old)
		if data.get("loadout") is Array:
			for i in (data["loadout"] as Array).size():
				if data["loadout"][i] == old:
					data["loadout"][i] = now
	# A class with skill lines: the old skills' ranks go to their lines (refunding
	# what no longer counts) and the bar holds the lines (ClassData.migrate_ranks).
	if ClassData.has_lines(cls):
		data["skill_points"] = int(data["skill_points"]) + ClassData.migrate_ranks(cls, data.skills)
		if data.get("loadout") is Array:
			data["loadout"] = ClassData.migrate_bar(cls, data["loadout"])
	var valid := {}
	for skill in ClassData.pool(cls):
		if not ClassData.has_lines(cls) or ClassData.is_line(cls, String(skill.id)) or skill.has("star"):
			valid[skill.id] = true
	for skill in ClassData.passives(cls):
		valid[skill.id] = true
	for skill_id in data.skills.keys():
		if not valid.has(skill_id):
			data["skill_points"] = int(data["skill_points"]) + maxi(0, int(data.skills[skill_id]) - 1)
			data.skills.erase(skill_id)
	if not data.get("loadout") is Array:
		data["loadout"] = []
	# The skills taken off the bar by hand: this class's own, once each.
	var off: Array = []
	for id in (data["bar_off"] if data.get("bar_off") is Array else []):
		var own := ClassData.line_of(cls, String(id))
		if not off.has(own) and not ClassData.find_skill(cls, own).is_empty():
			off.append(own)
	data["bar_off"] = off
	# A bar of 8 from before the buff slots: its buffs move there (ClassData.default_loadout).
	data["loadout"] = ClassData.default_loadout(cls, int(data["level"]), data["loadout"], ClassData.tier_of(cls, int(data.get("adv", 0))), int(data.get("paragon", {}).get("level", 0)), off)


## Weapon kinds of the spell casters (converted between when a class's kind changes).
const CASTER_WEAPONS := ["staff", "wand", "lantern"]


func _repair_item(item: Dictionary) -> void:
	# Rings and amulets cannot be forged: a + on one (old stall stock) is cleared.
	if item.get("kind", "") == "equip" and not EnhanceFx.can_enhance(item) and int(item.get("plus", 0)) != 0:
		item["plus"] = 0
	# A class's weapon kind can change (priest staff -> wand, summoner staff ->
	# lantern): spell-caster weapons become the class's kind at the same tier,
	# renamed from the old kind's name list (the priest's first wands included).
	var base := String(item.get("base", ""))
	if item.get("slot", "") == "weapon" and base in CASTER_WEAPONS and ClassData.CLASSES.has(StringName(item.get("class", ""))):
		var want := String(ClassData.get_class_data(StringName(item["class"])).weapon_kind)
		if want in CASTER_WEAPONS:
			var named := String(item.get("name", ""))
			var lists: Array = [ItemData.LEGACY_WAND_NAMES] if base == "wand" else []
			if base != want:
				lists.push_front(ItemData.NAMES[base])
			for names in lists:
				for tier in names.size():
					var old := String(names[tier])
					if named == old or named.begins_with(old + " "):
						item["name"] = String(ItemData.NAMES[want][tier]) + named.substr(old.length())
						break
				if String(item.get("name", "")) != named:
					break
			item["base"] = want
	if item.get("kind") == "equip":
		for key in ["price", "plus", "rarity"]:
			item[key] = int(item.get(key, 0))
		item["stats"] = item.get("stats", {})
	elif item.get("kind") == "costume":
		# One piece, no count: its grade follows the costume's price; the crown's end
		# (MazeCrown) back to an int.
		item["rarity"] = RewardShop.costume_rarity(String(item.get("id", "")))
		if item.has("expires"):
			item["expires"] = int(item.expires)
		return
	else:
		item["count"] = int(item.get("count", 1))
	# Older saves may hold gear above the star cap (the 250-star set pieces are
	# Lv.350 by design: SetGearData.LEVEL).
	var level_cap := maxi(ItemData.MAX_GEAR_LEVEL, SetGearData.LEVEL) if SetGearData.is_item(item) else ItemData.MAX_GEAR_LEVEL
	# The Dragon God's gear is Lv.400 (★300: DragonGearData.LEVEL).
	if DragonGearData.is_item(item):
		level_cap = maxi(level_cap, DragonGearData.LEVEL)
		item[DragonGearData.KEY] = 1
	# The ★500 set is Lv.600 (Star500Gear.LEVEL).
	if Star500Gear.is_item(item):
		level_cap = maxi(level_cap, Star500Gear.LEVEL)
		item[Star500Gear.KEY] = 1
	if ChaturGear.is_item(item):
		level_cap = maxi(level_cap, ChaturGear.LEVEL)
		item[ChaturGear.KEY] = 1
	# The ★350 set is Lv.450 (Star350Gear.LEVEL).
	if Star350Gear.is_item(item):
		level_cap = maxi(level_cap, Star350Gear.LEVEL)
		item[Star350Gear.KEY] = 1
	if item.has("level") and int(item.level) > level_cap:
		item["level"] = level_cap
	for key in ["count", "rarity", "level", "price", "plus"]:
		if item.has(key):
			item[key] = int(item[key])
	for key in item.get("stats", {}):
		if key != "crit":
			item.stats[key] = int(item.stats[key])


func mark_dirty() -> void:
	_dirty = true


## Something was gained or spent that must not be lost if the page goes down (a legendary
## drop, gold, jewels at the forge): the autosave comes early instead of within ten seconds.
## Many of them close together share one save (SAVE_SOON_GAP), and the ten seconds start
## again after it, so this moves a save rather than adding one. A level and a trade save at
## once by themselves.
func save_soon() -> void:
	_dirty = true
	_save_soon = true


func say(text: String, kind: StringName = &"info") -> void:
	toast.emit(text, kind)


# ---------------------------------------------------------------------------
# EXP / level
# ---------------------------------------------------------------------------

## How many levels the last EXP gave at once (a quest pays several to a new hero):
## leveled_up comes once, with the last of them.
var level_gain := 0


func add_exp(amount: int) -> void:
	if amount <= 0 or not has_profile:
		return
	# The evening EXP x2 event (WorldEvents) doubles every EXP the hero earns; a
	# Halloween potion multiplies on top of it, and so does a Santa box's EXP boost (SantaBox).
	# The guild league Castle King's (ราชันปราสาท) members earn GuildLeague.EXP_BONUS more for a week,
	# and the guild hall's blessing (GuildHallData) adds its share for half an hour after a rest.
	amount = int(round(float(amount) * WorldEvents.exp_multiplier(WorldPresence.clock()) * exp_boost_mult() * SantaBox.exp_mult() * Candy.exp_mult() * GuildLeague.exp_mult() * GuildHallData.exp_mult()))
	if profile["level"] >= MAX_LEVEL:
		_add_paragon_exp(amount)
		return
	profile["exp"] += amount
	var gained := false
	level_gain = 0
	while profile["level"] < MAX_LEVEL and profile["exp"] >= HeroStats.exp_to_next(profile["level"]):
		profile["exp"] -= HeroStats.exp_to_next(profile["level"])
		profile["level"] += 1
		profile["points"] += STAT_POINTS_PER_LEVEL
		level_gain += 1
		gained = true
	# The same reward can reach Lv.100 and start earning Paragon immediately.
	if int(profile["level"]) >= MAX_LEVEL and int(profile["exp"]) > 0:
		var overflow := int(profile["exp"])
		profile["exp"] = 0
		_add_paragon_exp(overflow)
	exp_changed.emit()
	if gained:
		fill_loadout()
		var stats := stats_now()
		profile["hp"] = stats.max_hp
		profile["mp"] = stats.max_mp
		leveled_up.emit(profile["level"])
		profile_changed.emit()
		check_achievements()
		save()
	mark_dirty()


# ---------------------------------------------------------------------------
# Party: online world players (WorldPlayers) who join the hero for a while
# ---------------------------------------------------------------------------

## The chibi body of a companion sheet without a look of its own (0 boy, 1 girl).
func party_gender(member: Dictionary) -> int:
	return int(member.get("gender", 0))


## What a companion sheet's chibi wears: a world player's own look (WorldPlayers.look:
## its body and colouring), else the original body of its gender (no colours).
func party_look(member: Dictionary) -> Dictionary:
	var i := WorldPlayers.index_of(String(member.get("name", ""))) if String(member.get("name", "")) != "" else -1
	if i >= 0 and int(WorldPlayers.entry(i).gender) == party_gender(member):
		return WorldPlayers.look(i)
	return {"gender": party_gender(member)}


## The hero as others see it (PlayerLook: class, job step, face, worn pieces with their
## plus, wing pose, level and stars); Online sends it as `look`, and a
## RemotePlayer is dressed from it exactly like a FieldPlayer.
func hero_look() -> Dictionary:
	return PlayerLook.of_profile(profile) if not profile.is_empty() else {}


var _party_gear: Dictionary = {}

## A party is at most three people: the hero and two world players.
const PARTY_SIZE := 5
const PARTY_MAX := PARTY_SIZE - 1
## A world player says yes to a stranger within this many levels (guild mates always do).
const PARTY_LEVEL_GAP := 20


## Whether two levels may party up as strangers: within PARTY_LEVEL_GAP, and at the
## star tier (both Lv.100, whatever their stars) always.
static func party_levels_ok(a: int, b: int) -> bool:
	return (a >= MAX_LEVEL and b >= MAX_LEVEL) or absi(a - b) <= PARTY_LEVEL_GAP
## Kill EXP in a party is shared: the pot grows by this much per member and is split
## evenly between everyone in the party.
const PARTY_EXP_BONUS := 0.3
const STANCES := ["follow", "aggressive", "guard"]
const STANCE_NAMES := {"follow": "ตามติด", "aggressive": "บุกลุย", "guard": "ป้องกัน"}
const TRAIT_NAMES := {"brave": "กล้าหาญ", "careful": "ระมัดระวัง"}

## The party, like in an online game, lasts a session: who joined, in order (world player
## indices). It is not saved; a member leaves when its own session ends (party_refresh)
## or when the hero changes character.
var world_party: Array[int] = []
var _party_members := {}
## Members gone to the village's blacksmith on a forge trip (WorldGear.forge_window): their
## enhancing is done there and only there, so one whose trip comes due says so in the party
## chat and goes (party_refresh), staying in the party while away (its card dimmed while it
## is not in the hero's map, no share of the party's EXP until it is back: share_party_exp);
## after it, by a roll of its own (FORGE_BACK of a hundred), it comes back to keep levelling
## or says goodbye and leaves the party. Index -> {trip, back, left (when it went), place
## (where it is now)}.
var party_forge := {}
const FORGE_BACK := 60


## The members as companion sheets (class, name, level, stars, stance, potions...).
func party() -> Array:
	var out := []
	for i in world_party:
		out.append(_party_members[i])
	return out


func in_party(i: int) -> bool:
	return world_party.has(i)


## Member i is away on its forge trip (in the party all the same).
func party_away(i: int) -> bool:
	return world_party.has(i) and party_forge.has(i)


## Member i walks with the hero now (in the party and not away).
func party_with_hero(i: int) -> bool:
	return world_party.has(i) and not party_forge.has(i)


## The members walking with the hero now (world player indices, party order).
func party_here() -> Array[int]:
	var out: Array[int] = []
	for i in world_party:
		if not party_forge.has(i):
			out.append(int(i))
	return out


## The members walking with the hero now, as companion sheets.
func party_here_members() -> Array:
	var out := []
	for i in party_here():
		out.append(_party_members[i])
	return out


## An away member's card is dimmed while it is not in the hero's map.
func party_dimmed(i: int) -> bool:
	return party_away(i) and StringName(party_forge[i].get("place", "")) != current_zone


## Asks world player i to join. Returns "" when it joins, otherwise why not (offline,
## party full, too far apart in level for a stranger). `force` skips the asking (tests, the
## tutorial's guide, who says hello itself: `quiet`).
func party_invite(i: int, force := false, quiet := false) -> String:
	if not has_profile or i < 0 or i >= WorldPlayers.size():
		return "ไม่พบผู้เล่น"
	if world_party.has(i):
		return "อยู่ในปาร์ตี้แล้ว"
	if world_party.size() >= PARTY_MAX:
		return "ปาร์ตี้เต็มแล้ว (ปาร์ตี้ละ %d คนรวมคุณ)" % PARTY_SIZE
	var t := WorldPresence.clock()
	var s := WorldPlayers.state(i, t)
	if not force:
		if not bool(s.online):
			return "%s ออฟไลน์อยู่" % s.name
		# At the blacksmith on its forge trip: it comes once it is done.
		if String(s.doing) == "errand" and String(s.errand) == "enhance":
			return "%s: ขอตีบวกที่ช่างตีเหล็กให้เสร็จก่อนนะ เดี๋ยวค่อยชวนใหม่" % s.name
		if _on_war_duty(s):
			return "%s: ขอไปสงครามกิลด์ก่อนนะ เดี๋ยวค่อยชวนใหม่" % s.name
		var mate := guild() > 0 and int(s.guild) == guild()
		if not mate and not party_levels_ok(int(s.level), int(profile.level)):
			return "%s: เลเวลห่างกันเกินไป ไว้คราวหน้านะ" % s.name
		# In a party of world players (WorldParties) it comes alone, leaving its party; now
		# and then it would rather stay with them (a guild mate or a friend always comes).
		if not mate and not Friends.has(i) and WorldParties.refuses(i, t):
			return "%s: ขอโทษนะ ตอนนี้ตี้กับ%sอยู่ ไว้คราวหน้านะ" % [s.name, _ai_party_names(s)]
	var m := WorldPlayers.member(i, t)
	m["stance"] = "follow"
	_party_members[i] = m
	world_party.append(i)
	party_forge.erase(i)
	# In the party a member levels by the party's shared EXP only (WorldPlayers.add_exp),
	# not by its own schedule as well.
	WorldPlayers.pause_schedule(i, t)
	if not quiet:
		say("%s เข้าร่วมปาร์ตี้แล้ว!" % s.name, &"success")
	party_changed.emit()
	party_roster_changed.emit()
	return ""


## "เพื่อน" or the first other person of the world-player party in state s.
static func _ai_party_names(s: Dictionary) -> String:
	for k in s.get("party_members", []):
		if int(k) != int(s.index):
			return " %s " % WorldPlayers.entry(int(k)).name
	return "เพื่อน"


## Member i leaves the party (`why` is said if given).
func party_kick(i: int, why := "") -> void:
	if not world_party.has(i):
		return
	world_party.erase(i)
	_party_members.erase(i)
	party_forge.erase(i)
	WorldPlayers.resume_schedule(i, WorldPresence.clock())
	if why != "":
		say(why, &"info")
	party_changed.emit()
	party_roster_changed.emit()


## The party for a page that refreshes itself (SelfRefresh): who is in it, in order, their
## stance and potions, and who is away and why. By name: an index may change with the build.
func party_note() -> Array:
	var out := []
	for i in world_party:
		var m: Dictionary = _party_members[i]
		var e := {"name": String(m.get("name", "")), "stance": String(m.get("stance", "follow")),
			"potions": int(m.get("potions", 0)), "mp_potions": int(m.get("mp_potions", 0))}
		if party_forge.has(i):
			e["away"] = (party_forge[i] as Dictionary).duplicate()
		out.append(e)
	return out


## The party of party_note again, without a word: nobody left it. One whose session ended
## meanwhile is let go by party_refresh, as always.
func party_from_note(list: Variant) -> void:
	if not list is Array:
		return
	var t := WorldPresence.clock()
	for e in list:
		var i := WorldPlayers.index_of(String(e.get("name", ""))) if e is Dictionary else -1
		if i < 0 or world_party.has(i) or world_party.size() >= PARTY_MAX:
			continue
		var m := WorldPlayers.member(i, t)
		m["stance"] = String(e.get("stance", "follow")) if STANCES.has(String(e.get("stance", "follow"))) else "follow"
		m["potions"] = clampi(int(e.get("potions", 0)), 0, WorldPlayers.POTIONS)
		m["mp_potions"] = clampi(int(e.get("mp_potions", 0)), 0, WorldPlayers.MP_POTIONS)
		_party_members[i] = m
		world_party.append(i)
		if e.get("away") is Dictionary:
			var away: Dictionary = e.away
			party_forge[i] = {"trip": int(away.get("trip", -1)), "back": bool(away.get("back", true)), "left": float(away.get("left", t)),
				"place": String(away.get("place", "town")), "why": String(away.get("why", "forge"))}
		else:
			WorldPlayers.pause_schedule(i, t)
	party_changed.emit()
	party_roster_changed.emit()


func dismiss_party() -> void:
	WorldPlayers.resume_all(WorldPresence.clock())
	world_party.clear()
	_party_members.clear()
	party_forge.clear()
	party_changed.emit()
	party_roster_changed.emit()


## Keeps the members' sheets in step with their schedules (levels up on screen), lets go
## of those whose session has ended and of those whose forge trip came due (party_forge),
## and takes back those done at the blacksmith who come back.
func party_refresh(t: float) -> void:
	for i in world_party.duplicate():
		if not world_party.has(i):
			continue
		var s := WorldPlayers.state(i, t)
		if not bool(s.online):
			party_forge.erase(i)
			party_kick(i, "%s ออกจากเกม — ออกจากปาร์ตี้" % s.name)
			continue
		if party_forge.has(i):
			# Away at the blacksmith: where it is now (its card), nothing else till it is back.
			party_forge[i]["place"] = String(s.get("place", ""))
			continue
		if String(s.doing) == "errand" and String(s.errand) == "enhance":
			_forge_leave(i, t, s)
			continue
		if _on_war_duty(s):
			_war_leave(i, t, s)
			continue
		var m: Dictionary = _party_members[i]
		var up := int(s.level) > int(m.level) or int(s.stars) > int(m.get("stars", 0))
		WorldPlayers.sync_member(m, s)
		if up:
			party_leveled.emit(world_party.find(i), int(s.level))
	_forge_return(t)
	party_changed.emit()


## Member i's forge trip came due (its party EXP held at the trip's start: WorldPlayers.
## add_exp): it says so and goes to the village (Zone._spawn_party: out of a field in a flash,
## in the village it walks to the blacksmith), its own schedule carrying it through the trip.
## It stays in the party (its card dimmed away from the hero's map, no party EXP meanwhile).
func _forge_leave(i: int, t: float, s: Dictionary) -> void:
	var trip := int(WorldGear.forge_trip_at(i, WorldPlayers.work_at(i, t))[0])
	var name := String(WorldPlayers.entry(i).name)
	party_forge[i] = {"trip": trip, "back": hash("forge_back|%s|%d" % [name, trip]) % 100 < FORGE_BACK, "left": WorldPresence.clock(), "place": String(s.get("place", "town"))}
	WorldPlayers.resume_schedule(i, t)
	PartyTalk.forge_line(i, "go", trip)
	say("%s กลับหมู่บ้านไปตีบวกที่ช่างตีเหล็ก (ยังอยู่ในปาร์ตี้)" % name, &"info")
	party_changed.emit()
	party_roster_changed.emit()


## A member in its guild's line-up for a league round (WorldPlayers.war_duty): it goes to
## the war's call at the commander and into the war, still in the party (its card dimmed
## away from it), and comes back when the round is over (_forge_return).
static func _on_war_duty(s: Dictionary) -> bool:
	return String(s.get("doing", "")) == "war" or (String(s.get("doing", "")) == "errand" and String(s.get("errand", "")) == "guildwar")


func _war_leave(i: int, t: float, s: Dictionary) -> void:
	var name := String(WorldPlayers.entry(i).name)
	party_forge[i] = {"trip": -1, "back": true, "left": WorldPresence.clock(), "place": String(s.get("place", "town")), "why": "war"}
	WorldPlayers.resume_schedule(i, t)
	PartyTalk.war_line(i, "go")
	say("%s ไปรวมพลสงครามกิลด์ของกิลด์ตัวเอง (ยังอยู่ในปาร์ตี้)" % name, &"info")
	party_changed.emit()
	party_roster_changed.emit()


## Why member i is away: "war" (its guild's war) or "forge" (the blacksmith); "" when here.
func party_away_why(i: int) -> String:
	if not party_away(i):
		return ""
	return String(party_forge[i].get("why", "forge"))


## Those done at the blacksmith: back with the hero (it says so) when it comes back,
## otherwise a goodbye and it leaves the party. One logged off meanwhile is gone
## (party_refresh).
func _forge_return(t: float) -> void:
	for i in party_forge.keys():
		if not party_forge.has(i):
			continue
		if not world_party.has(i):
			party_forge.erase(i)
			continue
		# Read from when it left at the earliest (its schedule resumed then).
		var info: Dictionary = party_forge[i]
		if t <= float(info.left):
			continue
		var s := WorldPlayers.state(i, t)
		if not bool(s.online):
			continue
		if String(info.get("why", "forge")) == "war":
			if _on_war_duty(s):
				continue
			party_forge.erase(i)
			WorldPlayers.pause_schedule(i, t)
			WorldPlayers.sync_member(_party_members[i], s)
			PartyTalk.war_line(i, "back")
			say("%s กลับจากสงครามกิลด์ มาร่วมปาร์ตี้แล้ว!" % String(s.name), &"success")
			party_changed.emit()
			party_roster_changed.emit()
			continue
		if String(s.doing) == "errand" and String(s.errand) == "enhance":
			continue
		# Done at the blacksmith: the party EXP its gear waited on is its own now (its level
		# and stars had it all along), the forging it missed caught up there.
		WorldPlayers.release_held(i)
		s = WorldPlayers.state(i, t)
		# (The catch-up may stand it at a later trip's anvil: it stays there for that one.)
		if String(s.doing) == "errand" and String(s.errand) == "enhance":
			continue
		var trip := int(info.trip)
		if bool(info.back) and has_profile:
			party_forge.erase(i)
			WorldPlayers.pause_schedule(i, t)
			var m: Dictionary = _party_members[i]
			WorldPlayers.sync_member(m, s)
			PartyTalk.forge_line(i, "back", trip)
			say("%s กลับมาร่วมปาร์ตี้แล้ว!" % String(s.name), &"success")
			party_changed.emit()
			party_roster_changed.emit()
		else:
			party_forge.erase(i)
			PartyTalk.forge_line(i, "bye", trip)
			party_kick(i, "%s ไม่กลับมาตี้ต่อ — ออกจากปาร์ตี้" % String(s.name))


## How much of a monster's EXP a character of `level` gets (less for monsters far below).
static func exp_gap_scale(level: int, mob_level: int) -> float:
	var gap := level - mob_level
	return 1.0 if gap <= 4 else maxf(0.15, 1.0 - 0.17 * float(gap - 4))


## A kill worth `base` EXP shared by the party: everyone gets an even part of the pot
## (PARTY_EXP_BONUS more per member), each scaled by its own level against the monster's.
## The members' parts go to them (WorldPlayers.add_exp); returns the hero's.
func share_party_exp(base: float, mob_level: int) -> int:
	# Those away on a forge trip get none and take no part (party_forge).
	var here := party_here()
	var n := 1 + here.size()
	var each := base * (1.0 + PARTY_EXP_BONUS * float(n - 1)) / float(n)
	for i in here:
		var m: Dictionary = _party_members[i]
		# A member under its own Halloween potion (WorldPlayers.halloween_mult) earns its part x2 / x3.
		var potion := float(WorldPlayers.halloween_mult(i, WorldPresence.clock()))
		WorldPlayers.add_exp(i, each * potion * exp_gap_scale(int(m.level), mob_level), int(m.level), int(m.get("stars", 0)))
	return int(round(each * exp_gap_scale(int(profile.level), mob_level)))


## Tap a party card: follow -> aggressive -> guard for that member.
func cycle_stance(k := 0) -> String:
	var list := party()
	if k < 0 or k >= list.size():
		return ""
	var member: Dictionary = list[k]
	var i := STANCES.find(String(member.get("stance", "follow")))
	member["stance"] = STANCES[(i + 1) % STANCES.size()]
	party_changed.emit()
	return String(member.stance)


## The hero's typed order sets every member's stance at once (PartyTalk.command).
func set_party_stance(stance: String) -> void:
	if not STANCES.has(stance):
		return
	for m in party():
		m["stance"] = stance
	party_changed.emit()


## A fake profile so [HeroStats] can work out a companion's stats.
func party_profile(member: Dictionary) -> Dictionary:
	var stars := party_stars(member)
	var level := int(member.level)
	var adv := JobData.adv_for_level(level)
	var equip := party_equip(member)
	# Its stat points and star tree spent like a player of its role would (StatBuild,
	# StarTree): what its gear needs first.
	var style := StatBuild.style_for_class(member["class"])
	return {"class": member["class"], "level": level, "adv": adv, "equip": equip,
		"attrs": StatBuild.ai_attrs(StatBuild.points_for(level, stars), member["class"], adv, equip, style, level),
		"paragon": {"level": stars}.merged(StarTree.auto_all(stars, style, member["class"]))}


## A companion's ★ (0-500).
func party_stars(member: Dictionary) -> int:
	return clampi(int(member.get("stars", 0)), 0, PARAGON_MAX)


## The star tier of gear a companion wears: none below 50 stars.
func party_gear_tier(member: Dictionary) -> int:
	var tier := 0
	for t in StarProgression.TIERS:
		if party_stars(member) >= t:
			tier = t
	return tier


## Gear that grows with the companion's level (same pieces until the next tier).
## Past Lv.100 it wears the star set that matches its stars.
func party_equip(member: Dictionary) -> Dictionary:
	var stars := party_stars(member)
	var gear_tier := party_gear_tier(member)
	var tier := ItemData.tier_for(int(member.level))
	var key := "%s|%d|%d|%d|%d" % [member.name, tier, int(member.level) / 3, gear_tier, 1 if stars > 0 else 0]
	if _party_gear.has(key):
		return _party_gear[key]
	var local := RandomNumberGenerator.new()
	local.seed = hash(key)
	var gear := {}
	for slot in ["weapon", "armor", "helm"]:
		if gear_tier > 0:
			gear[slot] = StarProgression.item(StringName(member["class"]), gear_tier, slot, local)
		elif stars > 0:
			gear[slot] = ItemData.generate(MAX_LEVEL + mini(stars, 20), StringName(member["class"]), local, 1, slot)
		else:
			gear[slot] = ItemData.generate(maxi(1, int(member.level)), StringName(member["class"]), local, 1, slot)
	# Wings once the companion reaches the wing level, like the hero: its class's
	# Lv.100 wings, then the star wings from 100 stars.
	if int(member.level) >= ItemData.WING_DROP_LEVEL:
		if stars >= StarWingData.REQUIRED_STARS:
			gear["wings"] = StarWingData.item(String(member["class"]), local, 3)
		else:
			gear["wings"] = ItemData.wings(local, String(member["class"]), 3)
	_party_gear[key] = gear
	return gear


func exp_ratio() -> float:
	if int(profile["level"]) >= MAX_LEVEL:
		var need := paragon_need()
		return 1.0 if need <= 0 else float(paragon().exp) / float(need)
	return float(profile["exp"]) / float(HeroStats.exp_to_next(profile["level"]))


# ---------------------------------------------------------------------------
# Void Tower and Void Shards
# ---------------------------------------------------------------------------

func tower() -> Dictionary:
	if not profile.get("tower") is Dictionary:
		profile["tower"] = {}
	var t: Dictionary = profile["tower"]
	for key in ["best", "shards", "runs", "best_before"]:
		t[key] = int(t.get(key, 0))
	return t


## Kills of a field boss since its last chase piece (see BossLootData); the dictionary
## is the save's own, so changes persist with the next save.
func boss_pity() -> Dictionary:
	if not profile.get("boss_pity") is Dictionary:
		profile["boss_pity"] = {}
	mark_dirty()
	return profile["boss_pity"]


func tower_add_shards(amount: int) -> void:
	tower()["shards"] = int(tower().shards) + amount
	mark_dirty()


func tower_floor_cleared(floor_no: int) -> void:
	var t := tower()
	if floor_no > int(t.best):
		t["best"] = floor_no
	flag_max("tower_best", int(t.best))
	check_achievements()
	mark_dirty()


func tower_begin_run() -> void:
	var t := tower()
	t["runs"] = int(t.runs) + 1
	t["best_before"] = int(t.best)


func tower_spend(cost: int) -> bool:
	var t := tower()
	if int(t.shards) < cost:
		return false
	t["shards"] = int(t.shards) - cost
	mark_dirty()
	return true


## Re-rolls the random stats and rarity of a pair of wings (same class, the plus stays).
func tower_reroll_wings(item: Dictionary) -> String:
	if String(item.get("slot", "")) != "wings":
		return "ใช้กับปีกเท่านั้น"
	# The ★500 wings' stats are fixed (Star500Gear.stats_for): nothing to re-roll.
	if Star500Gear.is_item(item):
		return "ปีกเทวาลัยมีค่าพลังตายตัว สุ่มใหม่ไม่ได้"
	if ChaturGear.is_item(item):
		return "ปีกจตุรเทพมีค่าพลังตายตัว สุ่มใหม่ไม่ได้"
	if int(tower().shards) < TowerData.COST_REROLL:
		return "ผลึกไม่พอ (ต้องใช้ %d)" % TowerData.COST_REROLL
	var fresh := StarWingData.item(String(item.get("wing","warrior")),rng) if StarWingData.is_wing(item) else ItemData.wings(rng, String(item.get("wing", "warrior")))
	# The 300★ Dragon God wings stay what they are: a fresh roll inside their own range.
	if DragonGearData.is_wings(item):
		fresh = DragonGearData.wings(StringName(DragonGearData.item_class(item)), rng)
	tower_spend(TowerData.COST_REROLL)
	item["stats"] = fresh.stats
	item["rarity"] = fresh.rarity
	item["name"] = fresh.name
	item["price"] = fresh.price
	clamp_vitals()
	profile_changed.emit()
	inventory_changed.emit()
	mark_dirty()
	return "ok"


## "gear": a Lv.100 piece of legendary-or-better gear (the shard shop's only buy).
func tower_buy(kind: String) -> String:
	if kind != "gear":
		return "ไม่มีสินค้านี้"
	var cost := TowerData.COST_GEAR
	if int(tower().shards) < cost:
		return "ผลึกไม่พอ (ต้องใช้ %d)" % cost
	if inventory_free() <= 0:
		return "กระเป๋าเต็ม"
	var item := ItemData.generate(star_gear_level(), class_id(), rng, maxi(3, ItemData.roll_rarity(rng, 0.45)))
	if not add_item(item):
		return "กระเป๋าเต็ม"
	tower_spend(cost)
	return "ok:" + ItemData.name_of(item)


# ---------------------------------------------------------------------------
# Paragon: after Lv.100 EXP keeps levelling the hero up to ★500. Each ★ gives a point
# for the star tree (StarTree, tree_spend). PARAGON_STATS and SPECIAL_STATS are the old
# pools, kept only so the saves that still carry them load. ★300 also opens the God promotion
# (JobData.GOD_STARS).
# ---------------------------------------------------------------------------

const PARAGON_MAX := 500
## The stars whose points go to PARAGON_STATS; every star past it goes to SPECIAL_STATS.
const PARAGON_BASE_MAX := 300
## The special pool (HeroStats.SPECIAL_STATS): unlocked at ★301, 40 points a stat.
const SPECIAL_STATS := HeroStats.SPECIAL_STATS
const SPECIAL_FROM := PARAGON_BASE_MAX + 1
## Gold to give every special point back (the five old stats keep their own reset).
const SPECIAL_RESET_COST := 1000000
## key: [name, bonus per point, max points, what it does]. The caps add up to
## PARAGON_BASE_MAX, so every point up to ★300 has somewhere to go (crit and haste
## grew from 50 / 40 when the cap rose from ★200; atk/def/hp stay at 60).
const PARAGON_STATS := {
	"atk": ["พลังโจมตี", 0.003, 60, "พลังโจมตี +0.3%% ต่อแต้ม"],
	"def": ["พลังป้องกัน", 0.005, 60, "พลังป้องกัน +0.5%% ต่อแต้ม"],
	"hp": ["พลังชีวิต", 0.008, 60, "HP สูงสุด +0.8%% ต่อแต้ม"],
	"crit": ["คริติคอล", 0.001, 60, "คริติคอล +0.1%% ต่อแต้ม"],
	"haste": ["ความเร็วสกิล", 0.001, 60, "ความเร็วสกิล +0.1%% ต่อแต้ม"],
}


func paragon() -> Dictionary:
	if not profile.get("paragon") is Dictionary:
		profile["paragon"] = {}
	var p: Dictionary = profile["paragon"]
	for key in ["level", "exp", "points", "spent"]:
		p[key] = int(p.get(key, 0))
	if not p.get("alloc") is Dictionary:
		p["alloc"] = {}
	for key in PARAGON_STATS:
		p["alloc"][key] = int(p["alloc"].get(key, 0))
	if not p.get("special") is Dictionary:
		p["special"] = {}
	for key in SPECIAL_STATS:
		p["special"][key] = int(p["special"].get(key, 0))
	if not p.get("tree") is Dictionary or (p["tree"] as Dictionary).size() != StarTree.NODES.size():
		p["tree"] = StarTree.clean(p.get("tree"))
	if not p.get("skills") is Dictionary:
		p["skills"] = {}
	return p


# --- The star tree (StarTree): one point a star, spent on the three paths ---------------

## Star tree points the hero can still spend.
func tree_points() -> int:
	var p := paragon()
	return maxi(0, StarTree.earned(int(p.level)) - StarTree.spent_of(p.tree) - SkillPath.spent_of(p.skills))


## Spends up to `count` star points on a skill line's strength or mastery (SkillPath).
func skill_path_spend(line: String, mastery: bool, count := 1) -> bool:
	var p := paragon()
	if SkillPath.spend(p.skills, class_id(), line, mastery, count, tree_points()) <= 0:
		return false
	profile_changed.emit()
	mark_dirty()
	return true


## Spends up to `count` points on node `id` (fewer when the points or the node's max run
## out; none on a closed node).
func tree_spend(id: String, count := 1) -> bool:
	var p := paragon()
	if StarTree.spend(p.tree, id, count, tree_points()) <= 0:
		return false
	clamp_vitals()
	profile_changed.emit()
	mark_dirty()
	return true


func tree_reset_cost() -> int:
	return StarTree.reset_cost(paragon().tree) + StarTree.RESET_PER_POINT * SkillPath.spent_of(paragon().skills)


## Gives every tree point back for gold.
func tree_reset() -> bool:
	var p := paragon()
	if StarTree.spent_of(p.tree) + SkillPath.spent_of(p.skills) <= 0 or not spend_gold(tree_reset_cost()):
		return false
	p["tree"] = StarTree.clean({})
	p["skills"] = {}
	clamp_vitals()
	profile_changed.emit()
	mark_dirty()
	return true


## Makes a paragon's "special" whole: the five SPECIAL_STATS, ints 0..cap, no more in
## all than special_earned (the first stats in SPECIAL_STATS' order keep theirs). Idempotent.
static func repair_special(para: Dictionary) -> void:
	var raw: Variant = para.get("special", {})
	var room := special_earned(int(para.get("level", 0)))
	var spec := {}
	for key in SPECIAL_STATS:
		var v: Variant = (raw as Dictionary).get(key, 0) if raw is Dictionary else 0
		var put := mini(clampi(int(v) if (v is int or v is float) else 0, 0, int(SPECIAL_STATS[key][2])), room)
		spec[key] = put
		room -= put
	para["special"] = spec


## Special points ★`stars` has earned (one a star past ★300, 0 below ★301).
static func special_earned(stars: int) -> int:
	return clampi(stars, 0, PARAGON_MAX) - PARAGON_BASE_MAX if stars > PARAGON_BASE_MAX else 0


## Special points spent ({cdmg, pierce, ...} of the paragon's "special").
static func special_spent_of(spec: Variant) -> int:
	var total := 0
	if spec is Dictionary:
		for key in spec:
			total += maxi(0, int(spec[key]))
	return total


## EXP for the next ★ (grows with each ★).
func paragon_need() -> int:
	var lv := int(paragon().level)
	if lv >= PARAGON_MAX:
		return 0
	return HeroStats.star_need(lv)


func _add_paragon_exp(amount: int) -> void:
	var p := paragon()
	if int(p.level) >= PARAGON_MAX:
		exp_changed.emit()
		return
	p["exp"] = int(p.exp) + amount
	var gained := 0
	while int(p.level) < PARAGON_MAX and int(p.exp) >= paragon_need():
		p["exp"] = int(p.exp) - paragon_need()
		p["level"] = int(p.level) + 1
		# p.points: the old pools' count (kept in saves; the star tree counts the stars: StarTree.earned).
		if int(p.level) <= PARAGON_BASE_MAX:
			p["points"] = int(p.points) + 1
		# Every star is also a stat point (StatBuild.points_for).
		profile["points"] = int(profile.get("points", 0)) + StatBuild.STAR_POINTS
		gained += 1
		flag_max("paragon_level", int(p.level))
		if int(p.level) % 25 == 0:
			add_gold(int(p.level) * 2000)
			say("เหรียญรางวัลหลักไมล์ ดาว %d: +%d" % [int(p.level), int(p.level) * 2000], &"success")
	if int(p.level) >= PARAGON_MAX:
		p["exp"] = 0
	exp_changed.emit()
	if gained > 0:
		fill_loadout()
		if StarProgression.grant_milestones(profile) > 0:
			say("ถึงดาว %d! ปลดล็อกสกิลดาวใหม่ (ดูที่เมนูสกิล)" % int(p.level), &"success")
		paragon_leveled.emit(int(p.level))
		profile_changed.emit()
		check_achievements()
		save()
	mark_dirty()


## Level of a star-zone gear drop: Lv.100 (30%) or 100 + a few stars above your
## paragon level (the extra is the tower floor bonus).
func star_gear_level(bonus := 0) -> int:
	if rng.randf() < 0.15:
		return MAX_LEVEL
	var star := int(paragon().level) + rng.randi_range(1, 8) + bonus
	return MAX_LEVEL + clampi(star, 1, 20)


## Gold for giving every spent stat point back (the first time free).
func attr_reset_cost() -> int:
	if int(profile.get("flags", {}).get(StatBuild.RESET_FREE_FLAG, 0)) == 0:
		return 0
	return StatBuild.RESET_COST_BASE + StatBuild.RESET_COST_PER_POINT * StatBuild.total_spent(profile)


## Gives every spent stat point back (the first time free, then attr_reset_cost gold).
## Worn pieces whose need is no longer met stay on and give nothing until it is.
func attr_reset() -> bool:
	var spent := StatBuild.total_spent(profile)
	if spent <= 0:
		return false
	var cost := attr_reset_cost()
	if cost > 0 and not spend_gold(cost):
		return false
	for key in StatBuild.KEYS:
		profile["attrs"][key] = 0
	profile["points"] = int(profile.get("points", 0)) + spent
	if not profile.get("flags") is Dictionary:
		profile["flags"] = {}
	profile["flags"][StatBuild.RESET_FREE_FLAG] = 1
	clamp_vitals()
	profile_changed.emit()
	mark_dirty()
	return true


## Spends the fewest free points for every worn piece's and read book's need
## (StatBuild.missing_with_books), as
## far as they go. Returns the points spent.
func attr_fill_for_gear() -> int:
	var lack := StatBuild.missing_with_books(profile)
	var put := 0
	for key in StatBuild.KEYS:
		var n := mini(int(lack.get(key, 0)), int(profile["points"]))
		if n > 0 and spend_point(key, n):
			put += n
	return put


## Allocate the requested number atomically, retaining the one-point default.
func spend_point(attr: String, amount: int = 1) -> bool:
	if amount <= 0 or profile.is_empty() or attr not in ["str", "int", "dex", "vit"]:
		return false
	if amount > int(profile["points"]) or not profile["attrs"].has(attr):
		return false
	profile["points"] = int(profile["points"]) - amount
	profile["attrs"][attr] = int(profile["attrs"][attr]) + amount
	profile_changed.emit()
	mark_dirty()
	return true


func skill_rank(skill_id: String) -> int:
	return int(profile["skills"].get(skill_id, 0))


## The hero's stars (paragon().level).
func stars() -> int:
	var p: Variant = profile.get("paragon")
	return int((p as Dictionary).get("level", 0)) if p is Dictionary else 0


func skill_unlocked(skill: Dictionary) -> bool:
	return profile["level"] >= int(skill.level) and class_tier() >= ClassData.skill_tier(skill) and stars() >= int(skill.get("star", 0)) and SkillBook.learned(profile, skill) and SkillBook.lacks(profile, skill) <= 0 and (not ChaturSkillData.is_chatur(skill) or ChaturSkillData.wears_full(profile))


## 1 the class, then 2..5 for the four advancements (Lv.20/40/60/80); 0 an old Vagabond save.
func class_tier() -> int:
	return ClassData.tier_of(class_id(), adv())


## Why a skill cannot be used yet ("" when it can).
func skill_lock_reason(skill: Dictionary) -> String:
	if ChaturSkillData.is_chatur(skill) and int(paragon().level) >= int(skill.get("star", 0)) and not ChaturSkillData.wears_full(profile):
		return "ต้องสวมชุด%sครบ %d ชิ้น (ตอนนี้ %d/%d)" % [ChaturGear.TAG, ChaturSkillData.FULL, ChaturSkillData.worn(profile), ChaturSkillData.FULL]
	if bool(skill.get("ascend", false)) and int(paragon().level) >= int(skill.get("star", 0)) and adv() < JobData.ASCEND_ADV:
		return "ต้องผ่าน%s เป็น%s" % [AscensionData.TITLE, JobData.ascend_step(class_id()).get("name", "")]
	if skill.has("star") and int(paragon().level) < int(skill.star):
		return "ปลดล็อกที่เลเวล 100 ดาว %d" % int(skill.star)
	if profile["level"] < int(skill.level):
		return "ปลดล็อกที่เลเวล %d" % int(skill.level)
	var need := ClassData.skill_tier(skill)
	if class_tier() < need:
		return "ต้องเปลี่ยนเป็น%s (Lv.%d)" % [JobData.tier_name(class_id(), need), JobData.tier_level(need)]
	return SkillBook.lock_text(profile, skill)


## A skill line's stage and next evolution for the skill screens, "" for a skill
## that is no line stage: "ขั้น 1/3 • วิวัฒน์ที่ Lv.60 → Triple Impact".
func evolution_note(skill: Dictionary) -> String:
	if not skill.has("skill_line"):
		return ""
	var cls := class_id()
	var stages := ClassData.line_stages(cls, String(skill.skill_line))
	var text := "ขั้น %d/%d" % [int(skill.get("stage", 0)) + 1, stages.size()]
	var next := ClassData.next_stage(cls, String(skill.skill_line), int(profile.get("level", 1)), class_tier(), books())
	if next.is_empty():
		return text + " • ร่างสุดท้าย" if stages.size() > 1 else text
	text += " • วิวัฒน์ที่ Lv.%d → %s" % [int(next.level), String(next.name)]
	var need := ClassData.skill_tier(next)
	if int(profile.get("level", 1)) >= int(next.level) and class_tier() < need:
		text += " (ต้องเปลี่ยนเป็น%s ก่อน)" % JobData.tier_name(cls, need)
	elif not SkillBook.learned(profile, next):
		text += " (ต้องอ่าน%s)" % SkillBook.name_of({"id": String(next.id)})
	return text


## Skills start at rank 1 once their level is reached; ranks 2-5 cost a skill point.
func effective_rank(skill: Dictionary) -> int:
	return maxi(1, skill_rank(ClassData.rank_id(skill))) if skill_unlocked(skill) else 0


## Radius multiplier of an area skill at a star rank.
func radius_scale(rank: int) -> float:
	return SkillRank.radius_scale(rank)


# --- Skill books and use ranks (SkillBook) -----------------------------------------------

## Why the hero can't read book stage `stage` now ("" when it can).
func book_problem(stage: Dictionary) -> String:
	if not SkillBook.is_book(stage) or String(SkillBook.class_of(String(stage.get("id", "")))) != String(class_id()):
		return "ตำรานี้เป็นของอาชีพอื่น"
	if SkillBook.learned(profile, stage):
		return "เรียนท่านี้แล้ว"
	if int(profile.level) < int(stage.level):
		return "ต้องถึงเลเวล %d" % int(stage.level)
	var need := ClassData.skill_tier(stage)
	if class_tier() < need:
		return "ต้องเปลี่ยนเป็น%s ก่อน" % JobData.tier_name(class_id(), need)
	var short := SkillBook.lacks(profile, stage)
	if short > 0:
		var n := SkillBook.need(stage, class_id(), adv())
		return StatBuild.need_line(String(n.stat), int(n.points), profile)
	return ""


func _learn(stage: Dictionary) -> void:
	books()[String(stage.id)] = 1
	fill_loadout()
	say("เรียนท่า %s แล้ว!" % String(stage.name), &"success")
	profile_changed.emit()
	mark_dirty()


## Reads the book at bag slot `index`: one used, its stage learnt. "" when read, else why not.
func read_book(index: int) -> String:
	if index < 0 or index >= (profile.inv as Array).size() or not SkillBook.is_item(profile.inv[index]):
		return "ไม่มีตำรานี้"
	var stage := SkillBook.stage(String(profile.inv[index].id))
	var problem := book_problem(stage)
	if problem != "":
		return problem
	var it: Dictionary = profile.inv[index]
	if int(it.get("count", 1)) > 1:
		it["count"] = int(it.count) - 1
	else:
		(profile.inv as Array).remove_at(index)
	inventory_changed.emit()
	_learn(stage)
	return ""


## The Skill Master sells the hero's own class's books: read at once when the hero can,
## else into the bag. "" when bought, else why not.
func buy_book(stage_id: String) -> String:
	var stage := SkillBook.stage(stage_id)
	if stage.is_empty() or SkillBook.class_of(stage_id) != String(class_id()):
		return "ไม่มีตำรานี้ขาย"
	if SkillBook.learned(profile, stage):
		return "เรียนท่านี้แล้ว"
	var cost := SkillBook.price(stage)
	if int(profile.gold) < cost:
		return "เหรียญไม่พอ (ต้องใช้ %d)" % cost
	var now := book_problem(stage) == ""
	if not now and not add_item(SkillBook.item(stage_id)):
		return "กระเป๋าเต็ม"
	add_gold(-cost)
	if now:
		_learn(stage)
	else:
		say("ซื้อ%s เก็บไว้ในกระเป๋า (%s)" % [SkillBook.name_of({"id": stage_id}), book_problem(stage)], &"info")
	return ""


## A cast of `skill` that met an enemy: its uses grow (SkillBook.weight), and its worthy
## uses when `worthy`; its rank follows (SkillBook.rank_of).
func note_skill_use(skill: Dictionary, worthy: bool) -> void:
	if skill.is_empty():
		return
	var id := ClassData.rank_id(skill)
	_add_uses(id, SkillBook.weight(skill), worthy)


## A kill: every passive the hero has grows by one use (passives grow by fighting).
func note_kill_use(worthy: bool) -> void:
	for passive in ClassData.passives(class_id()):
		if int(profile.level) >= int(passive.level) and ClassData.skill_tier(passive) <= class_tier():
			_add_uses(String(passive.id), 1, worthy)


func _add_uses(id: String, n: int, worthy: bool) -> void:
	if not profile.get("skill_use") is Dictionary:
		profile["skill_use"] = {}
	var v: Array = profile.skill_use.get(id, [0, 0])
	v = [int(v[0]) + n, int(v[1]) + (n if worthy else 0)]
	profile.skill_use[id] = v
	var rank := SkillBook.rank_of(int(v[0]), int(v[1]))
	if rank > int(profile.skills.get(id, 1)):
		profile.skills[id] = rank
		var skill := ClassData.find_skill(class_id(), id)
		if skill.is_empty():
			for passive in ClassData.passives(class_id()):
				if String(passive.id) == id:
					skill = passive
		say("สกิล %s ขึ้นเป็น ★%d จากการใช้งาน!" % [String(skill.get("name", id)), rank], &"success")
		profile_changed.emit()
	mark_dirty()


## [uses, worthy] of a skill line (or passive) id.
func skill_uses(id: String) -> Array:
	var v: Variant = (profile.get("skill_use", {}) as Dictionary).get(id)
	return v if v is Array and (v as Array).size() == 2 else [0, 0]


# ---------------------------------------------------------------------------
# Gold & inventory
# ---------------------------------------------------------------------------

func add_gold(amount: int) -> void:
	profile["gold"] = maxi(0, int(profile["gold"]) + amount)
	gold_changed.emit(profile["gold"])
	mark_dirty()
	if amount < 0:
		save_soon()


func spend_gold(amount: int) -> bool:
	if profile["gold"] < amount:
		return false
	add_gold(-amount)
	return true


# ---------------------------------------------------------------------------
# The pet (PetData)
# ---------------------------------------------------------------------------

## The longest pet id a save may carry (the ids are short words).
const PET_ID_MAX := 16


## The hero's pet ("fire" / "water" / "earth"), or "" before one is chosen.
func pet_id() -> String:
	return PetData.chosen(profile)


## Chooses the hero's pet. A pet is chosen once and kept for good: false (and nothing
## changes) when the hero already has one or [param id] is not a pet.
func choose_pet(id: String) -> bool:
	if not has_profile or not PetData.exists(id) or pet_id() != "":
		return false
	profile["pet"] = id
	# The starter quest (PetData.QUEST_NAME) pays once, whenever the pet is chosen.
	if int(profile.flags.get(PetData.QUEST_FLAG, 0)) == 0:
		profile.flags[PetData.QUEST_FLAG] = 1
		add_gold(PetData.QUEST_GOLD)
		for pair in PetData.QUEST_ITEMS:
			give_or_store(ItemData.potion(String(pair[0]), int(pair[1])))
		say("เควสต์สำเร็จ: %s! ได้รับ %d เหรียญ และยา" % [PetData.QUEST_NAME, PetData.QUEST_GOLD], &"quest")
	save()
	pet_changed.emit()
	profile_changed.emit()
	return true


# ---------------------------------------------------------------------------
# Mounts (MountData)
# ---------------------------------------------------------------------------

## Keeps known mounts as {id: level 1-MAX_LEVEL}; an old list of owned ids becomes
## level 1 each. The active one must be owned ("" = none).
func _repair_mounts(data: Dictionary) -> void:
	var owned := {}
	var raw: Variant = data.get("mounts", {})
	if raw is Array:
		for id in raw:
			if id is String and MountData.exists(id):
				owned[id] = 1
	elif raw is Dictionary:
		for id in raw:
			var level: Variant = raw[id]
			if id is String and MountData.exists(id) and (level is int or level is float) and int(level) >= 1:
				owned[id] = mini(int(level), MountData.MAX_LEVEL)
	data["mounts"] = owned
	var active: Variant = data.get("mount", "")
	data["mount"] = active if active is String and owned.has(active) else ""


## Owned mount ids, in menu order.
func owned_mounts() -> Array:
	var out: Array = []
	var levels: Variant = profile.get("mounts", {})
	if levels is Dictionary:
		for id in MountData.ALL:
			if int(levels.get(id, 0)) > 0:
				out.append(id)
	return out


func owns_mount(id: String) -> bool:
	return mount_level(id) > 0


## A mount's level (0 = not crafted yet).
func mount_level(id: String) -> int:
	var levels: Variant = profile.get("mounts", {})
	return clampi(int(levels.get(id, 0)), 0, MountData.MAX_LEVEL) if levels is Dictionary else 0


## The mount the HUD's "ขี่" button rides ("" when none is owned).
func active_mount() -> String:
	var id := String(profile.get("mount", ""))
	return id if owns_mount(id) else ""


## Mount materials (ItemData.JEWELS) of `id`'s mount in the bag.
func mount_mats(id: String) -> int:
	var mat := MountData.mat_of(id)
	return jewel_count(mat) if mat != "" else 0


## Why the next step of a mount (craft at Lv.0, upgrade after) can't happen now
## ("" when it can).
func mount_step_problem(id: String) -> String:
	if not MountData.exists(id):
		return "ไม่มีสัตว์ขี่ตัวนี้"
	var next := mount_level(id) + 1
	if next > MountData.MAX_LEVEL:
		return "เลเวลสูงสุดแล้ว"
	var cost := MountData.cost(id, next)
	if mount_mats(id) < int(cost.mat):
		return "%s ไม่พอ (ต้องใช้ %d)" % [ItemData.JEWELS[MountData.mat_of(id)].name, int(cost.mat)]
	if jewel_count("chaos") < int(cost.chaos):
		return "เพชรชาออสไม่พอ (ต้องใช้ %d)" % int(cost.chaos)
	return ""


## Crafts a mount (Lv.0 -> 1) or levels it up (to MAX_LEVEL) with its material and
## chaos jewels (MountData.cost). The step succeeds with MountData.chance: a failed
## try uses up the materials and chaos jewels and keeps the level (like enhance_item).
## The first mount crafted becomes the active one. `roll` (0-1) replaces the random
## roll (tests); below 0 rolls Game.rng. Returns "ok", "fail" or why not (Thai).
func craft_mount(id: String, roll := -1.0) -> String:
	var problem := mount_step_problem(id)
	if problem != "":
		return problem
	var next := mount_level(id) + 1
	var cost := MountData.cost(id, next)
	_spend_jewels(MountData.mat_of(id), int(cost.mat))
	_spend_jewels("chaos", int(cost.chaos))
	if roll < 0.0:
		roll = rng.randf()
	if roll >= MountData.chance(id):
		mark_dirty()
		inventory_changed.emit()
		profile_changed.emit()
		return "fail"
	var levels: Dictionary = profile.get("mounts", {}) if profile.get("mounts") is Dictionary else {}
	levels[id] = next
	profile["mounts"] = levels
	if active_mount() == "":
		profile["mount"] = id
	mark_dirty()
	inventory_changed.emit()
	mount_changed.emit()
	profile_changed.emit()
	return "ok"


## Tries a mount can take now at most: its next step's cost again and again while the
## materials and chaos jewels last (every try a miss; a hit costs more next time).
func mount_max_tries(id: String) -> int:
	if mount_step_problem(id) != "":
		return 0
	var cost := MountData.cost(id, mount_level(id) + 1)
	var by_mat := mount_mats(id) / maxi(1, int(cost.mat))
	var by_chaos := jewel_count("chaos") / int(cost.chaos) if int(cost.chaos) > 0 else by_mat
	return mini(by_mat, by_chaos)


## "อัปหลายครั้ง": up to [param tries] craft_mount steps in a row, each its own roll
## and its own cost exactly as one tap; stops at the top level or when a step cannot be
## paid. Returns {tries, ok, fail, from, to, stopped}.
func craft_mount_many(id: String, tries: int) -> Dictionary:
	var out := {"tries": 0, "ok": 0, "fail": 0, "from": mount_level(id), "to": mount_level(id), "stopped": ""}
	while int(out.tries) < tries:
		var problem := mount_step_problem(id)
		if problem != "":
			out.stopped = problem
			break
		var result := craft_mount(id)
		out.tries = int(out.tries) + 1
		if result == "ok":
			out.ok = int(out.ok) + 1
		else:
			out.fail = int(out.fail) + 1
	out.to = mount_level(id)
	return out


## Picks the owned mount the HUD button rides (and whose stats count).
func select_mount(id: String) -> bool:
	if not owns_mount(id):
		return false
	profile["mount"] = id
	mark_dirty()
	mount_changed.emit()
	profile_changed.emit()
	return true


func bag_size() -> int:
	return clampi(int(profile.get("bag_slots", BASE_BAG)), BASE_BAG, MAX_BAG)


func inventory_free() -> int:
	return bag_size() - profile["inv"].size()


## Gold for the next +10 bag slots at the storage keeper (0 when maxed).
func bag_expand_cost() -> int:
	if bag_size() >= MAX_BAG:
		return 0
	return 1500 * ((bag_size() - BASE_BAG) / BAG_STEP + 1)


func expand_bag() -> bool:
	var cost := bag_expand_cost()
	if cost <= 0 or int(profile["gold"]) < cost:
		return false
	add_gold(-cost)
	profile["bag_slots"] = bag_size() + BAG_STEP
	inventory_changed.emit()
	mark_dirty()
	return true


# --- storage (the warehouse in the village) ----------------------------------

## The storage every hero of this save set shares (SharedStorage, its own file).
func storage() -> Array:
	return SharedStorage.items()


## Why this hero cannot take [param item] out of the shared storage ("" when it can):
## gear locked to another class stays for a hero of that class.
func storage_lock(item: Dictionary) -> String:
	return SharedStorage.lock_reason(item, String(class_id()))


## A storage change is written at once with the hero's slot. The order keeps a crash
## between the two files from losing the item (it can only be in both): a deposit
## writes the storage first, a withdrawal the hero first.
func _commit_storage(storage_first: bool) -> void:
	mark_dirty()
	if storage_first:
		SharedStorage.store()
	if has_profile:
		save()
	if not storage_first:
		SharedStorage.store()
		_queue_cloud_save()


## Puts [param amount] of this hero's gold into the shared storage (at most what the hero
## carries). It is only moved, never earned or spent: no quest or record counts it.
## Returns what moved.
func deposit_gold(amount: int) -> int:
	if not has_profile:
		return 0
	var moved := mini(amount, mini(int(profile["gold"]), MAX_SAVE_NUMBER - SharedStorage.gold()))
	if moved <= 0:
		return 0
	SharedStorage.add_gold(moved)
	profile["gold"] = int(profile["gold"]) - moved
	_commit_storage(true)
	gold_changed.emit(profile["gold"])
	return moved


## The other way: gold out of the shared storage into this hero's hand. Returns what moved.
func withdraw_gold(amount: int) -> int:
	if not has_profile:
		return 0
	var moved := mini(amount, mini(SharedStorage.gold(), MAX_SAVE_NUMBER - int(profile["gold"])))
	if moved <= 0:
		return 0
	profile["gold"] = int(profile["gold"]) + moved
	SharedStorage.add_gold(-moved)
	_commit_storage(false)
	gold_changed.emit(profile["gold"])
	return moved


func _stack_into(list: Array, item: Dictionary) -> bool:
	if ItemData.is_stackable(item):
		for existing in list:
			if existing.get("kind", "") == item.get("kind", "") and existing.id == item.id:
				existing["count"] = int(existing["count"]) + int(item.get("count", 1))
				ItemData.merge_lock(existing, item)
				return true
	return false


## SharedStorage.put that keeps a locked stack's lock on the pile it joins.
func _store_keeping_lock(item: Dictionary) -> bool:
	var pile: Variant = null
	if ItemData.is_stackable(item) and ItemData.is_locked(item):
		for existing in SharedStorage.items():
			if existing.get("kind", "") == item.get("kind", "") and existing.get("id") == item.get("id"):
				pile = existing
				break
	if not SharedStorage.put(item):
		return false
	if pile is Dictionary:
		ItemData.merge_lock(pile, item)
	return true


## Moves a whole bag entry into the shared storage (any hero, any item). Returns false
## when the storage is full.
func deposit_item(index: int) -> bool:
	if index < 0 or index >= profile["inv"].size():
		return false
	var item: Dictionary = profile["inv"][index]
	# หนึ่งในใต้หล้า's costume stays with its champion (MazeCrown.deposit_lock).
	var lock := MazeCrown.deposit_lock(item)
	if lock != "":
		say(lock, &"warning")
		return false
	if not _store_keeping_lock(item):
		say("คลังรวมเต็ม (%d/%d) — เบิกของออกก่อน" % [SharedStorage.size(), STORAGE_SIZE], &"warning")
		return false
	profile["inv"].remove_at(index)
	_commit_storage(true)
	inventory_changed.emit()
	return true


## Moves a shared storage entry back into the bag. Returns false when the bag is full
## or the entry is gear of another class (storage_lock; it stays for that class).
func withdraw_item(index: int) -> bool:
	var list := storage()
	if index < 0 or index >= list.size():
		return false
	var item: Dictionary = list[index]
	var lock := storage_lock(item)
	if lock != "":
		say(lock, &"warning")
		return false
	if not _stack_into(profile["inv"], item):
		if profile["inv"].size() >= bag_size():
			return false
		profile["inv"].append(item)
	list.remove_at(index)
	_commit_storage(false)
	inventory_changed.emit()
	return true


## Adds an item (stacking potions). Returns false when the bag is full.
func add_item(item: Dictionary) -> bool:
	if ItemData.is_stackable(item):
		for existing in profile["inv"]:
			if existing.get("kind", "") == item.get("kind", "") and existing.id == item.id:
				existing["count"] = int(existing["count"]) + int(item.get("count", 1))
				inventory_changed.emit()
				item_gained.emit(item)
				mark_dirty()
				return true
	if profile["inv"].size() >= bag_size():
		return false
	profile["inv"].append(item)
	if item.get("kind", "") == "equip" and int(item.get("rarity", 0)) >= 3:
		flag_max("got_legend", 1)
		if int(item.get("rarity", 0)) >= 4:
			flag_max("got_mythic", 1)
		check_achievements()
		save_soon()
	inventory_changed.emit()
	item_gained.emit(item)
	mark_dirty()
	return true


## A reward into the bag, or into storage when the bag is full (stackables join a pile
## there too). Returns false only when both are full.
func give_or_store(item: Dictionary) -> bool:
	if add_item(item):
		return true
	# The shared storage (every hero's): a stack joins its pile there.
	var stacks := ItemData.is_stackable(item)
	if SharedStorage.put(item):
		if not stacks:
			say("กระเป๋าเต็ม — %s ถูกส่งเข้าคลัง" % ItemData.name_of(item), &"warning")
		SharedStorage.store()
		mark_dirty()
		return true
	say("กระเป๋าและคลังเต็ม — รับ %s ไม่ได้" % ItemData.name_of(item), &"warning")
	return false


## Jewels of `id` in the bag that can be used (a locked stack, ItemData.is_locked, is
## never used up as a material, so it is not counted).
func jewel_count(id: String) -> int:
	var n := 0
	for item in profile["inv"]:
		if item.get("kind", "") == "jewel" and String(item.get("id", "")) == id and not ItemData.is_locked(item):
			n += int(item.get("count", 1))
	return n


## Takes `count` jewels of `id` from the bag (the caller checked there are enough).
func _spend_jewels(id: String, count: int) -> void:
	save_soon()
	var left := count
	for i in range(profile["inv"].size() - 1, -1, -1):
		var item: Dictionary = profile["inv"][i]
		if left <= 0:
			break
		if item.get("kind", "") != "jewel" or String(item.get("id", "")) != id or ItemData.is_locked(item):
			continue
		var take := mini(left, int(item.get("count", 1)))
		item["count"] = int(item.get("count", 1)) - take
		left -= take
		if int(item.count) <= 0:
			profile["inv"].remove_at(i)


## One forge attempt (+1) with jewels (ItemData.JEWELS). Returns "ok", "fail" (the
## jewels are used up, the piece keeps its grade) or a reason.
func enhance_item(item: Dictionary) -> String:
	if item.get("kind", "") != "equip":
		return "ไอเทมนี้ตีบวกไม่ได้"
	if not EnhanceFx.can_enhance(item):
		return "แหวนกับสร้อยตีบวกไม่ได้"
	var plus := int(item.get("plus", 0))
	if plus >= ItemData.MAX_PLUS:
		return "บวกสูงสุดแล้ว"
	var cost := ItemData.enhance_cost(item)
	for id in cost:
		if jewel_count(id) < int(cost[id]):
			return "เพชรไม่พอ (ต้องใช้ %s)" % ItemData.jewel_cost_text(cost)
	for id in cost:
		if int(cost[id]) > 0:
			_spend_jewels(id, int(cost[id]))
	daily_progress("enhance")
	# The forge weekend (WorldEvents.enhance_chance_at) adds to the plain odds.
	if rng.randf() < WorldEvents.enhance_chance_at(plus, WorldPresence.clock()):
		item["plus"] = plus + 1
		item["price"] = int(int(item.price) * 1.12)
		flag_max("best_plus", plus + 1)
		guild_quest_progress("enhance", 1)
		check_achievements()
		clamp_vitals()
		inventory_changed.emit()
		profile_changed.emit()
		mark_dirty()
		return "ok"
	inventory_changed.emit()
	mark_dirty()
	return "fail"


## Crafts Lv.100 wings in the bag into this class's 100★ wings with a chaos jewel and
## a feather (StarWingData.CRAFT_COST). Returns "ok", "fail" (the jewels are used up,
## the wings stay) or a reason. The crafted wings keep their uid and plus.
func craft_star_wings(item: Dictionary) -> String:
	if not StarWingData.can_craft(item):
		return "ใช้ปีกเลเวล 100 เท่านั้น"
	if not profile["inv"].any(func(piece): return is_same(piece, item)):
		return "ถอดปีกเก็บเข้ากระเป๋าก่อน"
	var cost: Dictionary = StarWingData.CRAFT_COST
	for id in cost:
		if jewel_count(id) < int(cost[id]):
			return "เพชรไม่พอ (ต้องใช้ เพชรชาออส %d เม็ด + ขนนก %d ขน)" % [int(cost.chaos), int(cost.feather)]
	for id in cost:
		_spend_jewels(id, int(cost[id]))
	if rng.randf() >= StarWingData.CRAFT_CHANCE:
		inventory_changed.emit()
		mark_dirty()
		return "fail"
	var fresh := StarWingData.item(String(class_id()), rng)
	for key in fresh:
		if key not in ["uid", "plus"]:
			item[key] = fresh[key]
	inventory_changed.emit()
	profile_changed.emit()
	mark_dirty()
	return "ok"


## Text of the refusal when the piece to upgrade is the worn one and the player has not
## confirmed (upgrade_gear's allow_worn).
const GEAR_UP_WORN_CONFIRM := "ชิ้นนี้สวมอยู่ ต้องยืนยันก่อนจึงจะอัปเกรดได้"


## Where [param item] is: "bag", "equip" (worn) or "" (anywhere else, the storage too).
func _gear_up_where(item: Variant) -> String:
	if not item is Dictionary:
		return ""
	for piece in profile["inv"]:
		if is_same(piece, item):
			return "bag"
	if is_same(profile["equip"].get(String((item as Dictionary).get("slot", ""))), item):
		return "equip"
	return ""


## The hero's own pieces the forge can take one tier up (GearUpgrade.can_upgrade:
## ★50 → ★100 → ★150 → ★200 → ชุดประจำอาชีพ, ★250 ชุดเซต → ★350 → ★500) in [param slot]
## (every slot for ""): [{"where": "bag" | "equip", "item": the live piece}], the bag's
## first (the highest tier, then the highest +: the best odds), then the worn ones in slot order.
func gear_upgrade_choices(slot := "") -> Array[Dictionary]:
	var cls := String(class_id())
	var out: Array[Dictionary] = []
	for item in profile["inv"]:
		if GearUpgrade.can_upgrade(item, cls) and (slot == "" or String(item.slot) == slot):
			out.append({"where": "bag", "item": item})
	out.sort_custom(func(a, b):
		var ta := GearUpgrade.tier_of(a.item)
		var tb := GearUpgrade.tier_of(b.item)
		return ta > tb or (ta == tb and int(a.item.get("plus", 0)) > int(b.item.get("plus", 0))))
	for s in GearUpgrade.SLOTS:
		var worn: Variant = profile["equip"].get(s)
		if (slot == "" or s == slot) and GearUpgrade.can_upgrade(worn, cls):
			out.append({"where": "equip", "item": worn})
	return out


## Why the forge cannot try to upgrade [param item] now ("" when it can): no own-class
## star piece that can go up (GearUpgrade.piece_problem), not in the bag or worn, the worn
## piece without [param allow_worn] or before the hero has the stars to wear what it
## becomes, or too few jewels (its step's GearUpgrade cost).
func gear_upgrade_problem(item: Variant, allow_worn := false) -> String:
	var problem := GearUpgrade.piece_problem(item, String(class_id()))
	if problem != "":
		return problem
	var where := _gear_up_where(item)
	if where == "":
		return "ใช้ชิ้นที่อยู่ในกระเป๋าหรือที่สวมอยู่ (นำออกจากคลังก่อน)"
	var step := GearUpgrade.step_of(item)
	if where == "equip":
		var need := GearUpgrade.stars_for(step)
		if int(profile["level"]) < MAX_LEVEL or int(paragon().level) < need:
			return "ชิ้นที่สวมอยู่อัปเกรดได้เมื่อถึง ดาว %d (ถอดเก็บกระเป๋าก่อนก็อัปเกรดได้เลย)" % need
		if not allow_worn:
			return GEAR_UP_WORN_CONFIRM
	var cost: Dictionary = step.cost
	for id in cost:
		if jewel_count(id) < int(cost[id]):
			# The jewels first ("เพชรไม่พอ"), then the set steps' egg / แก่นเทวาลัย by name.
			var what := "เพชร" if id in ["purple", "pink", "chaos"] else String(ItemData.JEWELS[id].name)
			return "%sไม่พอ (ต้องใช้ %s)" % [what, GearUpgrade.cost_text(cost)]
	return ""


## One try at taking the hero's star piece [param item] (in the bag, or worn with
## [param allow_worn]) one tier up (GearUpgrade): it costs its step's jewels whatever
## happens and succeeds at GearUpgrade.chance(its +). A failed try leaves the piece exactly
## as it was; a success turns it, where it is (a worn piece stays worn), into
## GearUpgrade.upgraded: the next tier's piece (or ชุดประจำอาชีพ) with its uid and lock, at +0.
## [param roll] (0-1) replaces the random roll (tests); below 0 rolls Game.rng. Returns
## "ok", "fail" or why not (Thai).
func upgrade_gear(item: Dictionary, roll := -1.0, allow_worn := false) -> String:
	var problem := gear_upgrade_problem(item, allow_worn)
	if problem != "":
		return problem
	var cost: Dictionary = GearUpgrade.cost_of(item)
	for id in cost:
		_spend_jewels(id, int(cost[id]))
	if roll < 0.0:
		roll = rng.randf()
	if not GearUpgrade.hits(GearUpgrade.chance(int(item.get("plus", 0))), roll):
		inventory_changed.emit()
		mark_dirty()
		return "fail"
	var piece := GearUpgrade.upgraded(item, rng)
	item.clear()
	item.merge(piece)
	clamp_vitals()
	check_achievements()
	inventory_changed.emit()
	profile_changed.emit()
	mark_dirty()
	return "ok"


## Text of the refusal when the only fitting divine piece is the worn one and the
## player has not confirmed (craft_set_piece's allow_worn).
const SET_WORN_CONFIRM := "ชิ้นประจำอาชีพที่เข้าเงื่อนไขมีแค่ชิ้นที่สวมอยู่ ต้องยืนยันก่อนจึงจะใช้ได้"


## The divine pieces that fit this hero's [param slot] set piece (SetGearData.divine_fits:
## +10 up, a ring / amulet at any +): [{"where": "bag" | "storage" | "equip", "item": the
## live piece}], the lowest + first, bag before storage on a tie, the worn piece always last.
func set_divine_choices(slot: String) -> Array[Dictionary]:
	var cls := String(class_id())
	var out: Array[Dictionary] = []
	# A locked piece (ItemData.is_locked) is never used up in the forge.
	for item in profile["inv"]:
		if SetGearData.divine_fits(item, cls, slot) and not ItemData.is_locked(item):
			out.append({"where": "bag", "item": item})
	for item in storage():
		if SetGearData.divine_fits(item, cls, slot) and storage_lock(item) == "" and not ItemData.is_locked(item):
			out.append({"where": "storage", "item": item})
	out.sort_custom(func(a, b): return int(a.item.get("plus", 0)) < int(b.item.get("plus", 0)) or (int(a.item.get("plus", 0)) == int(b.item.get("plus", 0)) and a.where == "bag" and b.where != "bag"))
	var worn: Variant = profile["equip"].get(slot)
	if SetGearData.divine_fits(worn, cls, slot) and not ItemData.is_locked(worn):
		out.append({"where": "equip", "item": worn})
	return out


## The [param pick] of a ring / amulet set piece that asks for the Lotus Scales instead of
## a divine piece (craft_set_piece).
const SET_USE_SCALES := {"use": "scales"}


## Whether [param pick] asks for the scales (SET_USE_SCALES).
static func _set_pick_scales(pick: Dictionary) -> bool:
	return String(pick.get("use", "")) == "scales"


## What a [param slot] set piece uses up with [param pick]: "scales", "divine" or "" (nothing
## fits). A ring / amulet (SetGearData.recipe "either") takes the scales when picked or, with
## no pick, when there are enough; otherwise its divine piece.
func set_source(slot: String, pick: Dictionary = {}) -> String:
	var cls := String(class_id())
	var need := SetGearData.recipe(cls, slot)
	if need.is_empty():
		return ""
	var scales_ok := int(need.scales) > 0 and jewel_count(String(need.scale_id)) >= int(need.scales)
	if _set_pick_scales(pick):
		return "scales" if scales_ok else ""
	if pick.is_empty() and scales_ok:
		return "scales"
	return "divine" if not set_divine_pick(slot, pick).is_empty() else ""


## The choice craft_set_piece uses for [param slot]: [param pick] (one of the
## set_divine_choices items) when given and still there, else the first choice
## ({} when none fits).
func set_divine_pick(slot: String, pick: Dictionary = {}) -> Dictionary:
	if _set_pick_scales(pick):
		return {}
	var choices := set_divine_choices(slot)
	if not pick.is_empty():
		for choice in choices:
			if is_same(choice.item, pick):
				return choice
		return {}
	return choices[0] if not choices.is_empty() else {}


## Why the forge cannot make a 250-star set piece for [param slot] now ("" when it can):
## an unknown slot, an old Vagabond save, no fitting divine piece (+10 up) or too few Lotus
## Scales (SetGearData.recipe), the worn piece without [param allow_worn], missing
## core / jewels, or no room in the bag and storage.
func set_piece_problem(slot: String, pick: Dictionary = {}, allow_worn := false) -> String:
	if not SetGearData.SLOTS.has(slot):
		return "ชุดเซตไม่มีชิ้นนี้"
	var cls := String(class_id())
	if not SetGearData.THEMES.has(cls):
		return "เลือกอาชีพก่อนจึงจะผสมชุดเซตได้"
	var need := SetGearData.recipe(cls, slot)
	var from_bag := false
	var source := set_source(slot, pick)
	if source == "divine":
		var choice := set_divine_pick(slot, pick)
		if choice.where == "equip" and not allow_worn:
			return SET_WORN_CONFIRM
		from_bag = choice.where == "bag"
	elif source == "":
		var scales := "%s %d (ตอนนี้ %d)" % [ItemData.JEWELS[String(need.scale_id)].name, int(need.scales), jewel_count(String(need.scale_id))]
		if _set_pick_scales(pick):
			return "ต้องมี " + scales
		var where := "ชุดประจำอาชีพ ดรอปที่%sและ%s หรืออัปเกรดจากชุดสุริยคราส 200 ดาวที่ช่างตีเหล็ก" % [DivineRegionData.TITLE, DrownedAbyssData.TITLE]
		if bool(need.either):
			return "ต้องมี %s หรือ %s (%s)" % [scales, SetGearData.divine_need_text(cls, slot), where]
		return "ต้องมี %s (%s)" % [SetGearData.divine_need_text(cls, slot), where]
	for id in SetGearData.CRAFT_COST:
		if jewel_count(id) < int(SetGearData.CRAFT_COST[id]):
			return "วัตถุดิบไม่พอ (ต้องใช้ %s)" % SetGearData.cost_text()
	if not from_bag and inventory_free() <= 0 and SharedStorage.full():
		return "กระเป๋าและคลังเต็ม ทำที่ว่างก่อนผสม"
	return ""


## Forges one piece of this class's 250-star set (SetGearData.recipe): one set core
## and 20 purple, 20 pink and 20 chaos jewels (SetGearData.CRAFT_COST), plus the
## class's divine piece of the slot at +10 up (weapon, armour, helm, boots; [param
## pick] or the lowest + one, set_divine_choices; the worn one only with [param
## allow_worn]); a ring / amulet SetGearData.SCALES Lotus Scales or its divine ring /
## amulet instead (set_source: [param pick] SET_USE_SCALES or a divine piece; with no
## pick the scales when there are enough). It succeeds at
## SetGearData.CRAFT_CHANCE; a failed try uses up the core and the jewels but keeps
## the divine piece and the scales. The piece comes out at +0 and goes to the bag, or
## to storage when the bag is full (give_or_store). `roll` (0-1) replaces the random roll (tests); below 0 rolls Game.rng.
## Returns "ok", "fail" or why not (Thai).
func craft_set_piece(slot: String, roll := -1.0, pick: Dictionary = {}, allow_worn := false) -> String:
	var problem := set_piece_problem(slot, pick, allow_worn)
	if problem != "":
		return problem
	var cls := String(class_id())
	var need := SetGearData.recipe(cls, slot)
	var choice := set_divine_pick(slot, pick) if set_source(slot, pick) == "divine" else {}
	for id in SetGearData.CRAFT_COST:
		_spend_jewels(id, int(SetGearData.CRAFT_COST[id]))
	if roll < 0.0:
		roll = rng.randf()
	if roll >= float(need.chance):
		flag_add("set_fail")
		inventory_changed.emit()
		mark_dirty()
		return "fail"
	if not choice.is_empty():
		var used: Dictionary = choice.item
		match String(choice.where):
			"bag", "storage":
				var list: Array = profile["inv"] if choice.where == "bag" else storage()
				for k in list.size():
					if is_same(list[k], used):
						list.remove_at(k)
						break
			"equip":
				profile["equip"].erase(slot)
				clamp_vitals()
	else:
		_spend_jewels(String(need.scale_id), int(need.scales))
	var piece := SetGearData.item(cls, slot)
	give_or_store(piece)
	if not choice.is_empty() and choice.where == "storage":
		# The hero (with the new piece) first, then the storage without the old one.
		_commit_storage(false)
	flag_add("set_made")
	check_achievements()
	inventory_changed.emit()
	profile_changed.emit()
	mark_dirty()
	return "ok"


func remove_item_at(index: int, count := 1) -> void:
	if index < 0 or index >= profile["inv"].size():
		return
	var item: Dictionary = profile["inv"][index]
	if ItemData.is_stackable(item) and int(item.count) > count:
		item["count"] = int(item.count) - count
	else:
		profile["inv"].remove_at(index)
	inventory_changed.emit()
	mark_dirty()


func potion_count(id: String) -> int:
	for item in profile["inv"]:
		if item.get("kind", "") == "potion" and item.id == id:
			return int(item.count)
	return 0


func total_potions(kind: String) -> int:
	var total := 0
	for item in profile["inv"]:
		if item.get("kind", "") == "potion" and ItemData.POTIONS[item.id].has(kind):
			total += int(item.count)
	return total


## Uses the smallest potion that still helps: "hp" or "mp". Returns its id or "".
func quick_potion(kind: String) -> String:
	var stats := stats_now()
	var missing: int = (stats.max_hp - profile["hp"]) if kind == "hp" else (stats.max_mp - profile["mp"])
	if missing <= 0:
		return ""
	var best_index := -1
	var best_value := 0
	for i in profile["inv"].size():
		var item: Dictionary = profile["inv"][i]
		if item.get("kind", "") != "potion" or not ItemData.POTIONS[item.id].has(kind):
			continue
		var value: int = ItemData.POTIONS[item.id][kind]
		if best_index == -1 or (best_value < missing and value > best_value) or (value >= missing and value < best_value):
			best_index = i
			best_value = value
	if best_index == -1:
		return ""
	var id: String = profile["inv"][best_index].id
	use_potion_at(best_index)
	return id


## A companion drinks from the shared bag: takes the smallest potion that covers
## `missing` (or the biggest one available) and returns its restore value, 0 if none.
func take_potion_for_ally(kind: String, missing: int) -> int:
	if in_duel() or missing <= 0:
		return 0
	var best_index := -1
	var best_value := 0
	for i in profile["inv"].size():
		var item: Dictionary = profile["inv"][i]
		if item.get("kind", "") != "potion" or not ItemData.POTIONS[item.id].has(kind):
			continue
		var value: int = ItemData.POTIONS[item.id][kind]
		if best_index == -1 or (best_value < missing and value > best_value) or (value >= missing and value < best_value):
			best_index = i
			best_value = value
	if best_index == -1:
		return 0
	remove_item_at(best_index)
	profile_changed.emit()
	return best_value


## True while inside a ranked duel (no potions, no escaping).
func in_duel() -> bool:
	return current_zone == &"pvp"


## The Halloween potion's EXP boost, kept in profile.flags as the real (unix) time it
## ends and its multiplier, so it runs out on time even while the game is closed.
const BOOST_UNTIL := "xb_until"
const BOOST_MULT := "xb_mult"
## While it runs the potion also gives +10% attack and +10% drop chance.
const BOOST_ATK := 0.1
const BOOST_DROP := 0.1


## The potion's extra drop chance (0 when none is running), added to the luck of drops.
func boost_drop() -> float:
	return BOOST_DROP if exp_boost_left() > 0.0 else 0.0


## Seconds left on the EXP potion (0 when none is running).
func exp_boost_left() -> float:
	if not has_profile:
		return 0.0
	return maxf(0.0, float(profile["flags"].get(BOOST_UNTIL, 0)) - WorldPresence.clock())


func exp_boost_mult() -> float:
	if exp_boost_left() <= 0.0:
		return 1.0
	return float(clampi(int(profile["flags"].get(BOOST_MULT, 1)), 1, 3))


## The HUD line of a running EXP potion ("" when none).
func exp_boost_text() -> String:
	var left := exp_boost_left()
	if left <= 0.0:
		return ""
	return "น้ำยาฮาโลวีน EXP x%d โจมตี +10%% ดรอป +10%% เหลือ %d นาที" % [int(exp_boost_mult()), maxi(1, int(ceil(left / 60.0)))]


## Drinks a Halloween potion: EXP x2 or x3 for an hour of real time. Refused while
## one still runs (the potion is kept). Returns the multiplier, or 0.
func drink_exp_potion() -> int:
	if exp_boost_left() > 0.0:
		say("น้ำยาฮาโลวีนยังออกฤทธิ์อยู่ (%s)" % exp_boost_text(), &"warning")
		return 0
	var mult: int = ItemData.EXP_BOOST_MULTS[rng.randi() % ItemData.EXP_BOOST_MULTS.size()]
	profile["flags"][BOOST_UNTIL] = int(round(WorldPresence.clock())) + ItemData.EXP_BOOST_TIME
	profile["flags"][BOOST_MULT] = mult
	say("น้ำยาฮาโลวีน: EXP x%d โจมตี +10%% ดรอป +10%% นาน 1 ชั่วโมง!" % mult, &"success")
	var hero := get_tree().get_first_node_in_group("hero")
	if hero is Hero:
		(hero as Hero).refresh_stats()
	return mult


func use_potion_at(index: int) -> String:
	var item: Dictionary = profile["inv"][index]
	if item.get("kind", "") != "potion":
		return ""
	if in_duel():
		say("ใช้ยาในสนามจัดอันดับไม่ได้", &"warning")
		return ""
	var def: Dictionary = ItemData.POTIONS[item.id]
	if def.has("exp_boost") and drink_exp_potion() == 0:
		return ""
	if def.has("candy") and not Candy.eat():
		return ""
	var stats := stats_now()
	if def.has("hp"):
		profile["hp"] = mini(stats.max_hp, profile["hp"] + int(def.hp))
	if def.has("mp"):
		profile["mp"] = mini(stats.max_mp, profile["mp"] + int(def.mp))
	var id: String = item.id
	remove_item_at(index)
	profile_changed.emit()
	return id


# ---------------------------------------------------------------------------
# Equipment
# ---------------------------------------------------------------------------

## null-safe reason an item cannot be worn ("" = ok).
func equip_problem(item: Dictionary) -> String:
	# A costume goes in the costume slot: any class, any level.
	if ItemData.is_costume(item):
		return "" if RewardShop.COSTUMES.has(String(item.get("id", ""))) else "ใส่ไม่ได้"
	if item.get("kind", "") != "equip":
		return "ใส่ไม่ได้"
	# Gear above Lv.100 (dropped in the arena and the tower) needs paragon levels:
	# Lv.101 needs ★1, Lv.102 needs ★2 and so on.
	if int(item.level) > int(profile["level"]):
		if int(item.level) <= MAX_LEVEL:
			return "ต้องเลเวล %d" % int(item.level)
		var star := int(item.level) - MAX_LEVEL
		if int(profile["level"]) < MAX_LEVEL or int(paragon().level) < star:
			return "ต้องเลเวล 100 และระดับเหนือเลเวล ดาว %d" % star
	# Gear of another class (it drops for every class: ItemData.drop_class) is for
	# selling, the stall (PlayerStall) or the storage, never for wearing.
	var locked := ItemData.gear_class(item)
	if locked != "" and locked != String(profile["class"]):
		return "สำหรับอาชีพอื่น"
	# The stat points the piece needs (StatBuild.need).
	var short := StatBuild.short_of(profile, item)
	if short > 0:
		var n := StatBuild.need(item, profile["class"], adv())
		return StatBuild.need_line(String(n.stat), int(n.points), profile)
	return ""


func equip_from_bag(index: int) -> bool:
	if index < 0 or index >= profile["inv"].size():
		return false
	var item: Dictionary = profile["inv"][index]
	if ItemData.is_costume(item):
		var worn := RewardShop.wear_from_bag(index)
		if worn != "ok":
			say(worn, &"warning")
		return worn == "ok"
	var problem := equip_problem(item)
	if problem != "":
		say(problem, &"warning")
		return false
	var slot: String = item.slot
	var old: Variant = profile["equip"].get(slot)
	profile["equip"][slot] = item
	profile["inv"].remove_at(index)
	if old != null:
		profile["inv"].insert(index, old)
	clamp_vitals()
	inventory_changed.emit()
	profile_changed.emit()
	mark_dirty()
	return true


func unequip(slot: String) -> bool:
	if slot == COSTUME_SLOT:
		if RewardShop.worn_costume() == "":
			return false
		var off := RewardShop.take_off_costume()
		if off != "ok":
			say(off, &"warning")
		return off == "ok"
	if not profile["equip"].has(slot) or profile["inv"].size() >= bag_size():
		return false
	profile["inv"].append(profile["equip"][slot])
	profile["equip"].erase(slot)
	clamp_vitals()
	inventory_changed.emit()
	profile_changed.emit()
	mark_dirty()
	return true


## The paper doll's costume slot (RewardShop: the worn costume item). It is kept apart from
## profile.equip and ItemData.EQUIP_SLOTS: a costume has no stats, no level and no plus,
## so stats, gear score, the forge and the sale code never see it.
const COSTUME_SLOT := "costume"


## What a paper-doll slot holds (the gear of profile.equip, or the costume item), or null.
func equipped(slot: String) -> Variant:
	if slot == COSTUME_SLOT:
		return RewardShop.worn_costume_item()
	return profile.get("equip", {}).get(slot)


func clamp_vitals() -> void:
	var stats := stats_now()
	profile["hp"] = clampi(profile["hp"], 0, stats.max_hp)
	profile["mp"] = clampi(profile["mp"], 0, stats.max_mp)


func sell_item(index: int, count := 1) -> void:
	if index < 0 or index >= profile["inv"].size():
		return
	var item: Dictionary = profile["inv"][index]
	if LegendWings.is_item(item):
		say(LegendWings.SELL_TEXT, &"warning")
		return
	if ItemData.is_costume(item):
		say(COSTUME_SELL_TEXT, &"warning")
		return
	if ItemData.is_locked(item):
		say(ItemData.LOCK_TEXT, &"warning")
		return
	var each := ItemData.unit_sell_price(item)
	var qty := count if ItemData.is_stackable(item) else 1
	add_gold(each * qty)
	remove_item_at(index, qty)
	daily_progress("trade")


const COSTUME_SELL_TEXT := "คอสตูมขายไม่ได้ (ฝากคลังเพื่อส่งให้ตัวละครอื่นได้)"


## "ล็อก / ปลดล็อก" on a bag, worn or storage item (ItemData.set_locked). Returns the new
## state; saves like any bag change (the storage is written when [param item] is there).
func toggle_item_lock(item: Dictionary) -> bool:
	if not ItemData.can_lock(item):
		return false
	var on := not ItemData.is_locked(item)
	ItemData.set_locked(item, on)
	say("ล็อก%s แล้ว" % ItemData.name_of(item) if on else "ปลดล็อก%s แล้ว" % ItemData.name_of(item), &"success")
	if storage().any(func(entry): return is_same(entry, item)):
		SharedStorage.store()
	inventory_changed.emit()
	mark_dirty()
	return on


# --- bulk actions (sell many / move many in one pass) ------------------------------

## Why a bag piece of gear cannot be picked in the "เลือกหลายชิ้น" bulk sale ("" when
## it can): enhanced gear, wings and every special piece (set, star, divine,
## dragon, the 250★ set, the Legendary Guild Wings) stay out, as in auto-sell. Gear worn
## is in profile.equip, never in the bag, so it can never be picked.
func bulk_sell_lock(item: Dictionary) -> String:
	if ItemData.is_locked(item):
		return "ล็อกอยู่"
	if item.get("kind", "") != "equip":
		return "ไม่ใช่อุปกรณ์"
	if LegendWings.is_item(item) or item.get("slot", "") == "wings":
		return "ปีกไม่ขายแบบหลายชิ้น"
	if int(item.get("plus", 0)) > 0:
		return "ตีบวกแล้ว"
	if str(item.get("set", "")) != "" or SetGearData.is_item(item) or DragonGearData.is_item(item) or DivineGearData.is_item(item) or StarGearData.is_star(item) or Star500Gear.is_item(item) or ChaturGear.is_item(item) or Star350Gear.is_item(item):
		return "ของพิเศษ (ชุดเซต/ดาว/เทพ/มังกร/มังกรฟ้า/เทวาลัย/จตุรเทพ)"
	if ItemData.sell_price(item) <= 0:
		return "ขายไม่ได้"
	return ""


## Bag indices of the gear the "เลือกทั้งหมด ≤ [param max_rarity]" quick pick takes:
## unlocked (bulk_sell_lock) pieces of rarity 0..max_rarity, never above "หายาก".
func bulk_sell_pick(max_rarity: int) -> Array[int]:
	var out: Array[int] = []
	var top := clampi(max_rarity, 0, 2)
	for i in profile["inv"].size():
		var item: Dictionary = profile["inv"][i]
		if bulk_sell_lock(item) == "" and int(item.get("rarity", 0)) <= top:
			out.append(i)
	return out


## Sells the bag entries at [param indices] in one pass: gear whole (only pieces
## bulk_sell_lock allows), stackables whole stacks. One gold change, one bag refresh,
## one save mark. Returns {count (entries), gold}.
func sell_many(indices: Array) -> Dictionary:
	var picked: Array[int] = []
	for v in indices:
		var i := int(v)
		if i < 0 or i >= profile["inv"].size() or picked.has(i):
			continue
		var item: Dictionary = profile["inv"][i]
		if ItemData.is_costume(item) or LegendWings.is_item(item) or ItemData.is_locked(item) or ItemData.sell_price(item) <= 0:
			continue
		if item.get("kind", "") == "equip" and bulk_sell_lock(item) != "":
			continue
		picked.append(i)
	picked.sort()
	var total := 0
	for k in range(picked.size() - 1, -1, -1):
		total += ItemData.sell_price(profile["inv"][picked[k]])
		profile["inv"].remove_at(picked[k])
	if not picked.is_empty():
		add_gold(total)
		inventory_changed.emit()
		daily_progress("trade")
		mark_dirty()
	return {"count": picked.size(), "gold": total}


## Bag entries [param indices] into the shared storage in one pass and one write
## (deposit_item, many at once). Stops when the storage is full. Returns {moved, left}.
func deposit_many(indices: Array) -> Dictionary:
	var sorted: Array[int] = []
	for v in indices:
		var i := int(v)
		if i >= 0 and i < profile["inv"].size() and not sorted.has(i):
			sorted.append(i)
	sorted.sort()
	var moved := 0
	var left := 0
	for k in range(sorted.size() - 1, -1, -1):
		var item: Dictionary = profile["inv"][sorted[k]]
		if MazeCrown.deposit_lock(item) != "" or not _store_keeping_lock(item):
			left += 1
			continue
		profile["inv"].remove_at(sorted[k])
		moved += 1
	if moved > 0:
		_commit_storage(true)
		inventory_changed.emit()
	return {"moved": moved, "left": left}


## Bag indices of the materials "ฝากวัตถุดิบ" moves: every jewel stack.
func material_indices() -> Array[int]:
	var out: Array[int] = []
	for i in profile["inv"].size():
		if profile["inv"][i].get("kind", "") == "jewel":
			out.append(i)
	return out


## Everything in the shared storage this hero may take (storage_lock) into the bag in
## one pass and one write, while the bag has room (stacks join a pile in the bag even
## when it is full). Returns {moved, left}.
func withdraw_all() -> Dictionary:
	var list := storage()
	var moved := 0
	var left := 0
	var i := 0
	while i < list.size():
		var item: Dictionary = list[i]
		if storage_lock(item) != "":
			left += 1
			i += 1
			continue
		if not _stack_into(profile["inv"], item):
			if profile["inv"].size() >= bag_size():
				left += 1
				i += 1
				continue
			profile["inv"].append(item)
		list.remove_at(i)
		moved += 1
	if moved > 0:
		_commit_storage(false)
		inventory_changed.emit()
	return {"moved": moved, "left": left}


## Bag items auto-sell would sell: unworn gear of the chosen grades (bit per
## rarity in [param mask]) below [param below_level] (0 = any level). Enhanced
## gear and wings are always kept, and so is gear of other classes
## (kept for the stall) unless "ขายของอาชีพอื่นอัตโนมัติ" is on (sells_other_class).
func auto_sell_indices(mask: int, below_level: int) -> Array[int]:
	var out: Array[int] = []
	var other_ok := sells_other_class()
	for i in profile["inv"].size():
		var item: Dictionary = profile["inv"][i]
		if item.get("kind", "") != "equip" or item.get("slot", "") == "wings" or SetGearData.is_item(item) or DragonGearData.is_item(item) or Star500Gear.is_item(item) or ChaturGear.is_item(item) or Star350Gear.is_item(item):
			continue
		if (not other_ok and is_other_class(item)) or ItemData.is_locked(item):
			continue
		if int(item.get("plus", 0)) > 0:
			continue
		if (mask >> clampi(int(item.get("rarity", 0)), 0, 4)) & 1 == 0:
			continue
		if below_level > 0 and int(item.get("level", 1)) >= below_level:
			continue
		out.append(i)
	return out


## Sells everything [method auto_sell_indices] picks. Returns {count, gold}.
func auto_sell(mask: int, below_level: int) -> Dictionary:
	var picked := auto_sell_indices(mask, below_level)
	var total := 0
	for k in range(picked.size() - 1, -1, -1):
		total += ItemData.sell_price(profile["inv"][picked[k]])
		profile["inv"].remove_at(picked[k])
	profile.flags["autosell_mask"] = mask
	profile.flags["autosell_level"] = below_level
	if not picked.is_empty():
		add_gold(total)
		inventory_changed.emit()
		say("ขายอัตโนมัติ %d ชิ้น ได้ %s เหรียญ" % [picked.size(), PlayerStall.thousands(total)], &"success")
	mark_dirty()
	return {"count": picked.size(), "gold": total}


## Grades of dropped gear the hero picks up (bit per rarity; all by default).
func loot_mask() -> int:
	return int(profile.get("flags", {}).get("loot_mask", 31))


func set_loot_mask(mask: int) -> void:
	profile.flags["loot_mask"] = clampi(mask, 0, 31)
	mark_dirty()


## "ขายของอาชีพอื่นอัตโนมัติ" (off by default, so the pieces can go on the stall): gear
## of another class is sold to the merchant the moment it is picked up (wings and
## enhanced gear excepted: pickup_sale), and the bulk auto-sell takes it too.
const AUTOSELL_OTHER_FLAG := "autosell_other"


func sells_other_class() -> bool:
	return int(profile.get("flags", {}).get(AUTOSELL_OTHER_FLAG, 0)) == 1


func set_sells_other_class(on: bool) -> void:
	profile.flags[AUTOSELL_OTHER_FLAG] = 1 if on else 0
	mark_dirty()


## True for gear locked to another class than the hero's (ItemData.gear_class).
func is_other_class(item: Dictionary) -> bool:
	var locked := ItemData.gear_class(item)
	return locked != "" and locked != String(profile.get("class", ""))


## Gold a picked-up [param item] is sold for at once (sells_other_class), 0 to keep it.
func pickup_sale(item: Dictionary) -> int:
	if not has_profile or not sells_other_class() or not is_other_class(item) or item.get("slot", "") == "wings" or DragonGearData.is_item(item) or Star500Gear.is_item(item) or ChaturGear.is_item(item) or Star350Gear.is_item(item):
		return 0
	if int(item.get("plus", 0)) > 0:
		return 0
	return ItemData.sell_price(item)


## Whether a drop is kept: potions, jewels, gold and wings always are; gear only
## when its grade is switched on in the pickup filter (gear of every class alike).
func keeps_loot(item: Dictionary) -> bool:
	if item.get("kind", "") != "equip" or item.get("slot", "") == "wings" or DragonGearData.is_item(item) or Star500Gear.is_item(item) or ChaturGear.is_item(item) or Star350Gear.is_item(item):
		return true
	return (loot_mask() >> clampi(int(item.get("rarity", 0)), 0, 4)) & 1 == 1


func buy_item(item: Dictionary) -> bool:
	var price := ItemData.buy_price(item) * (int(item.get("count", 1)) if ItemData.is_stackable(item) else 1)
	if profile["gold"] < price:
		say("เหรียญไม่พอ", &"warning")
		return false
	# Potions stack onto a bottle already in the bag; a new kind needs a free slot.
	var stacks: bool = ItemData.is_stackable(item) and profile["inv"].any(func(e): return e.get("kind", "") == item.get("kind", "") and e.get("id") == item.id)
	if not stacks and inventory_free() <= 0:
		say("กระเป๋าเต็ม", &"warning")
		return false
	spend_gold(price)
	add_item(item)
	daily_progress("trade")
	return true


# ---------------------------------------------------------------------------
# Quests (see QuestData)
# ---------------------------------------------------------------------------

func quest_state(quest_id: String) -> Dictionary:
	return profile["quests"].get(quest_id, {})


func quest_status(quest_id: String) -> String:
	return String(quest_state(quest_id).get("status", "new"))


func set_quest(quest_id: String, status: String, progress := -1) -> void:
	var state: Dictionary = profile["quests"].get(quest_id, {"progress": 0})
	state["status"] = status
	if progress >= 0:
		state["progress"] = progress
	profile["quests"][quest_id] = state
	quest_changed.emit()
	mark_dirty()


func ending_unlocked() -> bool:
	return int(profile.get("flags", {}).get(ENDING_FLAG, 0)) > 0


## Counts a kill for every active quest hunting this monster.
func report_kill(monster_id: StringName, is_boss := false, monster_level := -1) -> void:
	profile["kills"] = int(profile["kills"]) + 1
	note_kill_use(SkillBook.worthy(int(profile.level), monster_level if monster_level >= 0 else int(profile.level), is_boss))
	for quest_id in profile["quests"]:
		var state: Dictionary = profile["quests"][quest_id]
		if state.get("status", "") != "active":
			continue
		var quest := QuestData.get_quest(quest_id)
		if quest.is_empty() or StringName(quest.target) != monster_id:
			continue
		state["progress"] = mini(int(state.get("progress", 0)) + 1, int(quest.count))
		if int(state["progress"]) >= int(quest.count):
			state["status"] = "ready"
			say("เควสต์ \"%s\" เสร็จแล้ว! กลับไปรายงาน" % quest.name, &"quest")
		quest_changed.emit()
	# บทที่ 2's kill and boss quests (StoryChapter2) count the same kill.
	StoryChapter2.on_kill(monster_id)
	# บททดสอบเทวาลัย (AscensionData): the trial's hunt and its tokens.
	AscensionData.on_kill(monster_id, is_boss)
	if is_boss:
		profile["boss_kills"][String(monster_id)] = int(profile["boss_kills"].get(String(monster_id), 0)) + 1
	# The same emperor also appears in the tower; only the final field ends
	# the adventure. An old magma ending must not suppress this first victory.
	if is_boss and current_zone == ENDING_ZONE and monster_id == ZoneData.get_zone(ENDING_ZONE).boss.monster and not ending_unlocked():
		profile["flags"][ENDING_FLAG] = 1
		var victorious_profile := profile
		var victorious_slot := slot
		# Wait for menus to close, and never show another character's finale
		# after a save switch, import, or departure during the victory delay.
		get_tree().create_timer(2.5, false).timeout.connect(func():
			if has_profile and playing and slot == victorious_slot and is_same(profile, victorious_profile) and current_zone == ENDING_ZONE:
				ending_requested.emit()
		, CONNECT_ONE_SHOT)
	daily_progress("kills", 1)
	daily_progress("zone_kills", 1)
	if is_boss:
		daily_progress("boss", 1)
	# Event points for a kill in the event hours (RewardShop).
	RewardShop.kill()
	guild_quest_progress("kills", 1)
	if is_boss:
		guild_quest_progress("boss", 1)
	check_achievements()
	mark_dirty()


# ---------------------------------------------------------------------------
# Daily quests and achievements (see GoalsData)
# ---------------------------------------------------------------------------

## Today's three daily quests, created the first time they are needed each day.
func daily() -> Dictionary:
	var today := GoalsData.today()
	var current: Variant = profile.get("daily")
	if current is Dictionary and current.get("date", "") == today and (current.get("quests", []) as Array).size() == 3:
		return current
	var quests: Array = []
	for template in GoalsData.pick_for_date(today):
		quests.append({"id": template.id, "progress": 0, "claimed": false, "target": GoalsData.target_for(template, int(profile["level"]))})
	profile["daily"] = {"date": today, "quests": quests, "zone": String(current_zone)}
	return profile["daily"]


func daily_template(id: String) -> Dictionary:
	for template in GoalsData.DAILY_POOL:
		if template.id == id:
			return template
	return {}


## The entry's own target, set when the day's quests were drawn: a level gained on the way
## must not move the goal (a finished quest would be unfinished again).
func daily_target(entry: Dictionary) -> int:
	if int(entry.get("target", 0)) > 0:
		return int(entry["target"])
	return GoalsData.target_for(daily_template(entry.id), int(profile["level"]))


## The one call the game makes when something a quest counts happens (kinds: kills,
## zone_kills, boss, golden, gold, skills, trade, stall_sell, enhance, party_min, chat,
## world_boss, raid, guild_war, league): the town board's three quests and the daily /
## weekly quests of the pass (DailyPass).
func daily_progress(kind: String, amount := 1) -> void:
	if not has_profile:
		return
	DailyPass.progress(kind, amount)
	if kind == "zone_kills" and (current_zone == &"town" or current_zone == &"arena"):
		return
	for entry in daily().quests:
		var template := daily_template(entry.id)
		if template.get("kind", "") != kind or entry.claimed:
			continue
		var target := daily_target(entry)
		if int(entry.progress) < target:
			entry["progress"] = mini(int(entry.progress) + amount, target)
			if int(entry.progress) >= target:
				say("เควสต์รายวัน \"%s\" เสร็จแล้ว! รับรางวัลที่กระดานในหมู่บ้าน" % template.name, &"quest")


## Consecutive days the daily board was claimed (bonus grows up to 7 days).
func daily_streak() -> int:
	var last := String(profile["flags"].get("daily_last", ""))
	var streak := int(profile["flags"].get("daily_streak", 0))
	if last == GoalsData.today() or last == GoalsData.yesterday():
		return streak
	return 0


## Claims every finished daily quest; returns how many were paid out. The first
## claim of a day extends the streak, and finishing all three adds a bonus chest.
func daily_claim_all() -> int:
	var count := 0
	var today := GoalsData.today()
	for entry in daily().quests:
		if entry.claimed or int(entry.progress) < daily_target(entry):
			continue
		if String(profile["flags"].get("daily_last", "")) != today:
			profile["flags"]["daily_streak"] = daily_streak() + 1
			profile["flags"]["daily_last"] = today
		var bonus := 1.0 + 0.1 * minf(float(daily_streak()) - 1.0, 6.0)
		entry["claimed"] = true
		var reward := GoalsData.reward_for(int(profile["level"]), int(paragon().level))
		add_exp(int(reward.exp * bonus))
		add_gold(int(reward.gold * bonus))
		profile["flags"]["dailies"] = int(profile["flags"].get("dailies", 0)) + 1
		count += 1
	if count > 0:
		var all_done := true
		for entry in daily().quests:
			all_done = all_done and bool(entry.claimed)
		if all_done and not bool(daily().get("chest", false)):
			daily()["chest"] = true
			_daily_chest()
		flag_max("best_streak", daily_streak())
		check_achievements()
		mark_dirty()
	return count


## Bonus for completing the whole daily board: rare gear plus a purple forge jewel.
func _daily_chest() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var level := int(profile["level"])
	var item := ItemData.generate(level, class_id(), rng, maxi(2, ItemData.roll_rarity(rng, 0.25)))
	# A full bag sends the chest to the storage; only what really arrived is announced.
	var got: PackedStringArray = []
	for prize in [item, ItemData.jewel("purple")]:
		if give_or_store(prize):
			got.append(ItemData.name_of(prize))
	if not got.is_empty():
		say("หีบรางวัลรายวัน: ได้ %s" % " และ".join(got), &"success")


## Current value of an achievement's counter.
func achievement_value(key: String) -> int:
	match key:
		"kills": return int(profile["kills"])
		"level": return int(profile["level"])
		"job": return 1 if adv() >= 1 else 0
		"job3": return 1 if adv() >= 2 else 0
		"job5": return 1 if adv() >= 4 else 0
		"bosses":
			var n := 0
			for id in profile["boss_kills"]:
				n += int(profile["boss_kills"][id])
			return n
		"boss_types": return (profile["boss_kills"] as Dictionary).size()
		"gold": return int(profile["gold"])
		_: return int(profile["flags"].get(key, 0))


func check_achievements() -> void:
	if not has_profile:
		return
	if not profile.get("ach") is Dictionary:
		profile["ach"] = {}
	for ach in GoalsData.ACHIEVEMENTS:
		if profile["ach"].has(ach.id) or achievement_value(ach.check) < int(ach.goal):
			continue
		profile["ach"][ach.id] = true
		var reward: Dictionary = ach.reward
		if reward.has("gold"):
			add_gold(int(reward.gold))
		profile_changed.emit()
		achievement_unlocked.emit(String(ach.name))
		say("ความสำเร็จ: %s — รับรางวัลแล้ว" % ach.name, &"success")
		mark_dirty()
	_check_achievements()


# ---------------------------------------------------------------------------
# Titled achievements (Achievements): the title shows above the hero's head
# ---------------------------------------------------------------------------

## Seconds between two checks from _process (check_achievements and save check at once).
const ACH_INTERVAL := 2.0
var _ach_timer := 0.0


## Marks the titled achievements earned by now, announces each and tells the HUD.
func _check_achievements() -> void:
	_ach_timer = 0.0
	if not has_profile:
		return
	for id in Achievements.check_all(profile, {"party": world_party.size()}):
		say("ได้รับความสำเร็จ: %s" % Achievements.entry(id).name, &"success")
		achievement_earned.emit(id)
		mark_dirty()


## The title above the hero's head: the title of the earned achievement at index in
## Achievements.TABLE, or none for a negative index. False (and no change) otherwise.
func set_title(index: int) -> bool:
	if not has_profile or not Achievements.set_title(profile, index):
		return false
	mark_dirty()
	title_changed.emit(Achievements.title_of(profile))
	return true


## A chat line on its channel: "world" goes to world_chat, "party" / "guild" to channel_chat.
func post_chat(channel: String, speaker: String, text: String, color: Color) -> void:
	if channel == "party" or channel == "guild" or channel == "whisper":
		channel_chat.emit(channel, speaker, text, color)
	else:
		world_chat.emit(speaker, text, color)


func _on_world_chat(speaker: String, _text: String, _color: Color) -> void:
	if has_profile and speaker == String(profile.get("name", "")):
		daily_progress("chat")
	if has_profile and speaker == String(profile.get("name", "")) and int(profile["flags"].get(Achievements.CHAT_FLAG, 0)) == 0:
		flag_max(Achievements.CHAT_FLAG, 1)
		_check_achievements()


func _on_world_boss_defeated(_zone: StringName) -> void:
	if has_profile:
		flag_add(Achievements.WORLD_BOSS_FLAG)
		daily_progress("world_boss")
		RewardShop.boss_defeated()
		_check_achievements()


## Opens the reward exchange (RewardShop): the league page and the keeper call this.
func open_reward_shop() -> void:
	reward_shop_requested.emit()


# ---------------------------------------------------------------------------
# Ranked duels (PvP against AI players)
# ---------------------------------------------------------------------------

func pvp() -> Dictionary:
	if not profile.get("pvp") is Dictionary:
		profile["pvp"] = {}
	var p: Dictionary = profile["pvp"]
	for key in ["rp", "wins", "losses", "streak", "best_streak", "peak_rp"]:
		p[key] = int(p.get(key, 0))
	return p


func pvp_rp() -> int:
	return int(pvp().rp)


## Wins that still pay the star bonus today (Thai day).
func pvp_bonus_left() -> int:
	var p := pvp()
	if int(p.get("day", -1)) != WorldEvents.day_of(WorldPresence.clock()):
		return PvpData.STAR_WINS
	return clampi(PvpData.STAR_WINS - int(p.get("day_wins", 0)), 0, PvpData.STAR_WINS)


## What the next win's gold and EXP are multiplied by (GoalsData.star_pay while
## pvp_bonus_left, else 1).
func pvp_bonus() -> float:
	return GoalsData.star_pay(int(paragon().level)) if pvp_bonus_left() > 0 else 1.0


## Applies the result of a duel: rank points, gold, EXP and a reward for
## reaching a new league. Returns everything the result screen shows.
func pvp_finish(won: bool, timeout: bool, info: Dictionary, opponent: String) -> Dictionary:
	var p := pvp()
	var before := int(p.rp)
	var streak := int(p.streak)
	var delta := PvpData.rp_change(won, timeout, streak)
	var after := maxi(PvpData.tier_floor(before), before + delta) if delta < 0 else before + delta
	after = clampi(after, 0, 99999)
	p["rp"] = after
	p["peak_rp"] = maxi(int(p.peak_rp), after)
	if won:
		p["wins"] = int(p.wins) + 1
		p["streak"] = streak + 1
		p["best_streak"] = maxi(int(p.best_streak), int(p.streak))
		flag_add("pvp_wins")
	else:
		p["losses"] = int(p.losses) + 1
		p["streak"] = 0
	flag_max("pvp_best_step", PvpData.step(after))
	var level := int(profile.level)
	# A ★ hero's first wins of the day pay the star bonus (PvpData.STAR_WINS).
	var bonus := pvp_bonus() if won else 1.0
	var gold := int(round(PvpData.gold_reward(level, before, won) * bonus))
	var exp_gain := int(round(PvpData.exp_reward(level, before, won) * bonus))
	if won:
		p["day_wins"] = PvpData.STAR_WINS - pvp_bonus_left() + 1
		p["day"] = WorldEvents.day_of(WorldPresence.clock())
	var promoted: bool = int(PvpData.place(PvpData.step(after)).tier) > int(PvpData.place(PvpData.step(before)).tier)
	var item_name := ""
	if promoted:
		var tier := int(PvpData.place(PvpData.step(after)).tier)
		gold += level * 300 * tier
		var gear := ItemData.generate(level, class_id(), rng, clampi(1 + tier / 2, 1, 4))
		if add_item(gear):
			item_name = ItemData.name_of(gear)
	add_gold(gold)
	add_exp(exp_gain)
	var stats := stats_now()
	profile["hp"] = stats.max_hp
	profile["mp"] = stats.max_mp
	check_achievements()
	mark_dirty()
	save()
	return {
		"won": won, "timeout": timeout, "opponent": opponent, "opponent_level": int(info.member.level),
		"opponent_class": String(info.member["class"]), "rp_before": before, "rp_after": after, "delta": after - before,
		"gold": gold, "exp": exp_gain, "promoted": promoted, "item": item_name, "streak": int(p.streak),
	}


## The war in progress, kept in the save so a page the phone threw away in the background
## (or a closed tab) can pick the same war up again: line-ups come from the seed, the rest
## is the clock and the score. Plain ints in the flags, so it travels with every save.
const GW_CKPT_KEYS := ["gw_r_seed", "gw_r_time", "gw_r_us", "gw_r_them", "gw_r_kills", "gw_r_deaths", "gw_r_ot", "gw_r_at", "gw_r_t0", "gw_r_g0", "gw_r_g1", "gw_r_g2", "gw_r_owner", "gw_r_pc", "gw_r_p0", "gw_r_p1", "gw_r_p2", "gw_r_p3", "gw_r_la", "gw_r_lb",
	"gw_r_g3", "gw_r_g4", "gw_r_n", "gw_r_lg0", "gw_r_lg1", "gw_r_lg2", "gw_r_lg3", "gw_r_s0", "gw_r_s1", "gw_r_s2", "gw_r_s3", "gw_r_sw", "gw_r_sw0", "gw_r_sw1", "gw_r_b0", "gw_r_b1", "gw_r_b2", "gw_r_b3"]
## A war cut off (the page closed, the phone dropped it) can be rejoined for 10 minutes.
const GW_CKPT_LIFETIME := 10 * 60
## Set by the lobby's "continue" button; the next guild war zone takes it.
var guildwar_resuming := false
## The party screen's choice for the next guild war (GuildWarScreen): the names of the
## teammates picked into the hero's party, and whether the player chose at all (the war
## takes the choice once; the names stay to be offered again next time).
var guildwar_party_picks: PackedStringArray = []
var guildwar_party_chosen := false
## How many gates a checkpoint keeps (SiegeArena: two on each of the first two tiers, one on the third).
const GW_GATES := 5
## The league war the next guild war zone fights ({guilds, at}: GuildLeague.enter_match),
## {} for a practice war of hired guilds (no league points). The war takes it once.
var guildwar_league := {}


## `siege`: {gates: [what is left of each gate, 0..1000; GuildWarMatch.gates order], owner: the
## castle's holder (-1 none, else the team), picks: our roster's indices in the hero's party,
## chosen: whether the player picked them, league: the round's guilds in team order (ours
## first; its start is started_at), teams: how many guilds fight}. `score`: one entry a team.
func guildwar_save_checkpoint(rng_seed: int, time_left: float, overtime: bool, score: Array, kills: int, deaths: int, started_at := 0, siege := {}) -> void:
	var flags: Dictionary = profile["flags"]
	var left: Array = siege.get("gates", [])
	for k in GW_GATES:
		flags["gw_r_g%d" % k] = clampi(int(left[k]), 0, 1000) if k < left.size() else 1000
	# Saved flags are never negative: 0 nobody, team + 1 otherwise.
	flags["gw_r_owner"] = clampi(int(siege.get("owner", -1)), -1, 3) + 1
	flags["gw_r_n"] = clampi(int(siege.get("teams", 2)), 2, 4)
	# (The castle's switches are gone: an older checkpoint's gw_r_sw / gw_r_sw0 / gw_r_sw1
	# are ignored, and cleared with the rest: GW_CKPT_KEYS.)
	for key in ["gw_r_sw", "gw_r_sw0", "gw_r_sw1"]:
		flags.erase(key)
	# The hero's party: roster index + 1 per pick (0 for an empty place).
	var picks: Array = siege.get("picks", [])
	flags["gw_r_pc"] = 1 if bool(siege.get("chosen", false)) else 0
	for k in 4:
		flags["gw_r_p%d" % k] = clampi(int(picks[k]) + 1, 0, 999) if k < picks.size() else 0
	var league: Array = siege.get("league", [])
	for k in 4:
		flags["gw_r_lg%d" % k] = clampi(int(league[k]), 0, 99) if k < league.size() else 0
	# Each guild's capture count on the altar so far (whole seconds).
	var counts: Array = siege.get("banked", [])
	for k in 4:
		flags["gw_r_b%d" % k] = clampi(int(float(counts[k])), 0, 3600) if k < counts.size() else 0
	flags["gw_r_la"] = 0
	flags["gw_r_lb"] = 0
	flags["gw_r_seed"] = rng_seed
	# When the war began: the guilds line up as their members were at that moment.
	flags["gw_r_t0"] = started_at
	flags["gw_r_time"] = int(ceil(time_left))
	flags["gw_r_us"] = int(score[0])
	flags["gw_r_them"] = int(score[1])
	for k in 4:
		flags["gw_r_s%d" % k] = maxi(0, int(score[k])) if k < score.size() else 0
	flags["gw_r_kills"] = kills
	flags["gw_r_deaths"] = deaths
	flags["gw_r_ot"] = 1 if overtime else 0
	flags["gw_r_at"] = int(Time.get_unix_time_from_system())
	# Who fights beside whom, and where everybody stood (GuildWarResume).
	if siege.get("line") is Dictionary:
		profile[GuildWarResume.KEY] = siege.line
	else:
		profile.erase(GuildWarResume.KEY)
	mark_dirty()


## Seconds left to rejoin a war that was cut off (0: none to rejoin).
func guildwar_rejoin_left() -> int:
	if not _guildwar_open():
		return 0
	return maxi(0, GW_CKPT_LIFETIME - (int(Time.get_unix_time_from_system()) - int(profile["flags"]["gw_r_at"])))


## Whether an unfinished war can still be gone back to (asked often: reads no file).
func _guildwar_open() -> bool:
	if not has_profile:
		return false
	var flags: Dictionary = profile.get("flags", {})
	return flags.has("gw_r_seed") and flags.has("gw_r_at") and int(Time.get_unix_time_from_system()) - int(flags["gw_r_at"]) <= GW_CKPT_LIFETIME


## The unfinished war, or {} when there is none (or it is too old to matter).
func guildwar_checkpoint() -> Dictionary:
	if not _guildwar_open():
		return {}
	var flags: Dictionary = profile["flags"]
	var saved := {"seed": int(flags["gw_r_seed"]), "time_left": float(flags.get("gw_r_time", 0)), "us": int(flags.get("gw_r_us", 0)),
			"them": int(flags.get("gw_r_them", 0)), "kills": int(flags.get("gw_r_kills", 0)), "deaths": int(flags.get("gw_r_deaths", 0)),
			"overtime": int(flags.get("gw_r_ot", 0)) == 1, "t0": int(flags.get("gw_r_t0", 0)),
			"gates": _guildwar_saved_gates(flags), "owner": clampi(int(flags.get("gw_r_owner", 0)), 0, 4) - 1,
			"chosen": int(flags.get("gw_r_pc", 0)) == 1, "picks": _guildwar_saved_picks(flags),
			"league": _guildwar_saved_league(flags), "scores": _guildwar_saved_scores(flags),
			"banked": [int(flags.get("gw_r_b0", 0)), int(flags.get("gw_r_b1", 0)), int(flags.get("gw_r_b2", 0)), int(flags.get("gw_r_b3", 0))],
			"line": GuildWarResume.clean(profile.get(GuildWarResume.KEY))}
	# The falls since that save was written (GuildWarResume.write_note).
	GuildWarResume.catch_up(saved)
	return saved


## Back into the unfinished war: the next guild war zone takes it (a yes in time stays in
## time while the map loads).
func guildwar_go_back() -> void:
	if guildwar_checkpoint().is_empty():
		return
	profile["flags"]["gw_r_at"] = int(Time.get_unix_time_from_system())
	guildwar_resuming = true
	guildwar_league = {}


## Whether the unfinished war is the league round `league` ({guilds, at}): going into that
## round again is going back to it, not a new war with new parties.
func guildwar_resumes(league: Dictionary) -> bool:
	var saved := guildwar_checkpoint()
	if saved.is_empty() or league.is_empty() or (saved.league as Array).is_empty():
		return false
	var order: Array = league.get("guilds", [])
	return not order.is_empty() and int(saved.league[0]) == int(order[0]) and int(saved.t0) == int(league.get("at", -1))


## The castle's gates in a checkpoint: one value a gate (GW_GATES), or, from a save before
## the doubled gates (no gw_r_n), one a tier.
func _guildwar_saved_gates(flags: Dictionary) -> Array:
	var out: Array = []
	var count := GW_GATES if flags.has("gw_r_n") else 3
	for k in count:
		out.append(int(flags.get("gw_r_g%d" % k, 1000)))
	return out


## The league round's guilds in team order ([] for a practice war); an older two-guild
## checkpoint's pair.
func _guildwar_saved_league(flags: Dictionary) -> Array:
	var out: Array = []
	for k in 4:
		var g := int(flags.get("gw_r_lg%d" % k, 0))
		if g > 0:
			out.append(g)
	if out.is_empty() and int(flags.get("gw_r_la", 0)) > 0:
		out = [int(flags.get("gw_r_la", 0)), int(flags.get("gw_r_lb", 0))]
	return out


func _guildwar_saved_scores(flags: Dictionary) -> Array:
	if not flags.has("gw_r_s0"):
		return [int(flags.get("gw_r_us", 0)), int(flags.get("gw_r_them", 0))]
	var out: Array = []
	for k in clampi(int(flags.get("gw_r_n", 2)), 2, 4):
		out.append(int(flags.get("gw_r_s%d" % k, 0)))
	return out


func _guildwar_saved_picks(flags: Dictionary) -> Array:
	var out: Array = []
	for k in 4:
		var v := int(flags.get("gw_r_p%d" % k, 0))
		if v > 0:
			out.append(v - 1)
	return out


# ---------------------------------------------------------------------------
# Guild: one of the four (Alpha, Neverdie, Titan, 3DLnw), with the world players (WorldPlayers)
# ---------------------------------------------------------------------------

const GUILD_FLAG := "guild"
## Set once a save has been through the four-guild re-pick (migrate_guild4).
const GUILD4_FLAG := "guild4"
## A guild takes heroes from this level on.
const GUILD_LEVEL := 100


## The hero's guild (one of WorldPlayers.GUILDS), 0 before joining one.
func guild() -> int:
	if not has_profile:
		return 0
	var g := int(profile.get("flags", {}).get(GUILD_FLAG, 0))
	return g if WorldPlayers.GUILD_NAMES.has(g) else 0


## The four guilds came: a save from before them leaves its guild (and its leader picks)
## once, so the hero picks one of the four again; the flag keeps it from happening twice.
## True when it cleared something now.
static func migrate_guild4(data: Dictionary) -> bool:
	if not data.get("flags") is Dictionary:
		data["flags"] = {}
	var flags: Dictionary = data.flags
	if int(flags.get(GUILD4_FLAG, 0)) > 0:
		return false
	flags[GUILD4_FLAG] = 1
	var had := int(flags.get(GUILD_FLAG, 0)) > 0
	flags.erase(GUILD_FLAG)
	data.erase("guild_leaders")
	if data.get(GuildLeague.KEY) is Dictionary:
		(data[GuildLeague.KEY] as Dictionary).erase("reg")
	return had


## Joins (or moves to) a guild at the guild registrar, from Lv.100. False if already in it.
func join_guild(g: int) -> bool:
	if not has_profile or not WorldPlayers.GUILD_NAMES.has(g) or guild() == g or int(profile.level) < GUILD_LEVEL:
		return false
	var before := guild()
	var t := WorldPresence.clock()
	# Read before the move: who leads the new guild and the old one for the account.
	var lead_new := account_guild_leader(g, t)
	var lead_old := account_guild_leader(before, t) if before > 0 else {}
	profile["flags"][GUILD_FLAG] = g
	# A new guild: the hero leads it until the player picks someone else, unless another
	# character of the account leads it already (it keeps the seat: a character joining
	# never takes it; รับตำแหน่งหัวหน้ากิลด์ does). The guild it left goes back to its own
	# leader (its strongest member), unless another character of the account leads it.
	var decided := {}
	decided[g] = lead_new if lead_new.has("slot") and int(lead_new.slot) != slot else {"slot": slot}
	if before > 0 and not (lead_old.has("slot") and int(lead_old.slot) != slot):
		decided[before] = {}
	_sync_guild_leaders(decided, t)
	mark_dirty()
	guild_changed.emit()
	return true


# --- Guild leaders (หัวหน้ากิลด์): the player picks who leads each guild ---------
# profile.guild_leaders = {"<guild id>": pick}. A pick is "" (or missing), a world
# player's name, or "@<slot>" for one of the player's other characters (guild_alts).
# For the hero's own guild "" means the hero leads; for the other guild "" means its
# strongest member (WorldPlayers.guild_leader). A pick that is no longer in that guild
# (moved, deleted, not at Lv.100) falls back to that default. Another character of the
# player is not being played but still fights in the guild war, played by the AI with its
# own build (alt_war_fighter), so picked to lead it leads there too (guild_war_leader).

## How long a saved pick may be (world player names are short).
const GUILD_LEADER_NAME_MAX := 64
const ALT_PICK := "@"


func _guild_leader_picks() -> Dictionary:
	var raw: Variant = profile.get("guild_leaders", {}) if has_profile else {}
	return (raw as Dictionary).duplicate() if raw is Dictionary else {}


## The pick saved for guild `g` ("" when none: the default).
func guild_leader_pick(g: int) -> String:
	return String(_guild_leader_picks().get(str(g), ""))


## The pick for one of the player's other characters (save slot `for_slot`).
static func alt_pick(for_slot: int) -> String:
	return "%s%d" % [ALT_PICK, for_slot]


## True when world player `who` is a member of guild `g` at time t.
static func is_guild_member(g: int, who: String, t: float) -> bool:
	var i := WorldPlayers.index_of(who)
	return i >= 0 and WorldPlayers.members_at(g, t).has(i)


## The player's other character in guild `g` that `pick` names ("@<slot>"), {} if none.
func _alt_of_pick(g: int, pick: String) -> Dictionary:
	if not pick.begins_with(ALT_PICK) or not pick.substr(1).is_valid_int():
		return {}
	var want := int(pick.substr(1))
	for alt in guild_alts(g):
		if int(alt.slot) == want:
			return alt
	return {}


## Who leads guild `g` at time t (default: now), as the guild screen shows it:
## {kind: "hero" | "member" | "alt" | "none", name, pick, slot (alt)}.
func guild_leader_of(g: int, t := -1.0) -> Dictionary:
	if t < 0.0:
		t = WorldPresence.clock()
	var pick := guild_leader_pick(g)
	if pick != "":
		if pick.begins_with(ALT_PICK):
			var alt := _alt_of_pick(g, pick)
			if not alt.is_empty():
				return {"kind": "alt", "name": String(alt.name), "pick": pick, "slot": int(alt.slot)}
		elif is_guild_member(g, pick, t):
			return {"kind": "member", "name": pick, "pick": pick}
	if g > 0 and g == guild():
		return {"kind": "hero", "name": String(profile.get("name", "")), "pick": ""}
	var best := WorldPlayers.guild_leader(g, t)
	return {"kind": "member" if best != "" else "none", "name": best, "pick": ""}


## Who leads guild `g` (the chosen one): "" is the hero (the hero's own guild) or nobody,
## else a world player's or another character's name.
func guild_leader_name(g: int, t := -1.0) -> String:
	var lead := guild_leader_of(g, t)
	return "" if String(lead.kind) == "hero" else String(lead.name)


## Who leads guild `g` in the guild war, as chosen: "" is the hero, else a world player's
## name or the name of another character of the player (it fights the war as an AI,
## alt_war_fighter; guild_war_alt_leader gives its slot). `alts` false: such a character
## counts as not there and the default leads (the hero for its own guild, else its
## strongest member), for what only the hero or a world player can hold (LegendWings).
func guild_war_leader(g: int, t := -1.0, alts := true) -> String:
	if t < 0.0:
		t = WorldPresence.clock()
	var lead := guild_leader_of(g, t)
	match String(lead.kind):
		"hero":
			return ""
		"alt":
			if alts:
				return String(lead.name)
			if g > 0 and g == guild():
				return ""
			return WorldPlayers.guild_leader(g, t)
	return String(lead.name)


## The save slot of the player's other character chosen to lead guild `g` (0: none).
func guild_war_alt_leader(g: int, t := -1.0) -> int:
	var lead := guild_leader_of(g, t)
	return int(lead.get("slot", 0)) if String(lead.kind) == "alt" else 0


## True when the hero leads its own guild `g`.
func hero_leads_guild(g: int, t := -1.0) -> bool:
	return g > 0 and g == guild() and String(guild_leader_of(g, t).kind) == "hero"


## The leader as the guild screen shows it: "คุณ (name)" for the hero, another character
## tagged as the player's, "ยังไม่มี" for nobody.
func guild_leader_label(g: int, t := -1.0) -> String:
	var lead := guild_leader_of(g, t)
	match String(lead.kind):
		"hero":
			return "คุณ (%s)" % String(lead.name)
		"alt":
			return "%s (%s)" % [String(lead.name), ALT_WAR_TAG]
		"none":
			return "ยังไม่มี"
	return String(lead.name)


## Saves who leads guild `g`: "" for the hero (own guild) or the default (other guild),
## a member of that guild, or alt_pick(slot) for another character of the player in it.
## The pick is the account's: every other character's save says the same in its own
## words (_sync_guild_leaders), so the leader stays the leader while another character
## is played. False when the pick cannot lead it.
func set_guild_leader(g: int, pick: String, t := -1.0) -> bool:
	if not has_profile or not WorldPlayers.GUILD_NAMES.has(g):
		return false
	if t < 0.0:
		t = WorldPresence.clock()
	var decided := {}
	if pick.begins_with(ALT_PICK):
		if _alt_of_pick(g, pick).is_empty():
			return false
		decided[g] = {"slot": int(pick.substr(1))}
	elif pick != "":
		if not is_guild_member(g, pick, t):
			return false
		decided[g] = {"name": pick}
	else:
		decided[g] = {"slot": slot} if g == guild() else {}
	_sync_guild_leaders(decided, t)
	mark_dirty()
	guild_changed.emit()
	return true


## รับตำแหน่งหัวหน้ากิลด์: the character played takes the lead of its own guild from
## another character of the account that leads it (the only way the seat moves to it;
## the guild screen asks first). The Legendary Guild Wings stay with whoever holds them.
## False when it is not in a guild or another character of the account does not lead it.
func take_guild_leadership(t := -1.0) -> bool:
	var g := guild()
	if g <= 0 or String(guild_leader_of(g, t).kind) != "alt":
		return false
	return set_guild_leader(g, "", t)


# --- One leader an account (หัวหน้ากิลด์ของบัญชี) ----------------------------------
# Each save keeps its own guild_leaders, in its own words ("" itself, "@<slot>" another
# character, a world player's name). An account has one leader a guild: every explicit
# change (set_guild_leader, join_guild) writes it into every saved character's picks, and
# a load (load_game) settles saves that disagree (written before this: each character in
# a guild thought it led it, so switching slot handed the seat to the one played, or to
# the AI for a guild the one played is not in). Nothing is written when all agree.

## Every saved character of the account: {slot: {guild (0: none or under Lv.100),
## picks, score, legend: the latest Legendary Guild Wings week it holds, by guild}}.
func _account_characters() -> Dictionary:
	var out := {}
	for i in range(1, SLOT_COUNT + 1):
		var p: Dictionary = profile if has_profile and i == slot else _read_slot(i)
		if p.is_empty():
			continue
		var g := 0
		if has_profile and i == slot:
			g = guild()
		else:
			var flags: Variant = p.get("flags", {})
			if flags is Dictionary and int((flags as Dictionary).get(GUILD4_FLAG, 0)) > 0:
				g = int((flags as Dictionary).get(GUILD_FLAG, 0))
		var level := int(p.get("level", 1)) if p.get("level") is int or p.get("level") is float else 1
		if level < GUILD_LEVEL or not WorldPlayers.GUILD_NAMES.has(g):
			g = 0
		var para: Variant = p.get("paragon", {})
		var stars := int((para as Dictionary).get("level", 0)) if para is Dictionary else 0
		var legend := {}
		var lists: Array = [p.get("inv", []), p.get("storage", []), (p.get("equip", {}) as Dictionary).values() if p.get("equip") is Dictionary else []]
		for list in lists:
			if not list is Array:
				continue
			for piece in list:
				if LegendWings.is_item(piece):
					var lg := str(int(piece.get("legend_guild", 0)))
					legend[lg] = maxi(int(legend.get(lg, 0)), int(piece.legend_week))
		var picks: Variant = p.get("guild_leaders", {})
		out[i] = {"guild": g, "picks": (picks as Dictionary) if picks is Dictionary else {}, "score": level * 1000 + stars, "legend": legend}
	return out


## Who leads guild `g` for the account, read from every saved character's picks:
## {"slot": k} (a character of the account), {"name": n} (a world player) or {} (none
## chosen: the default). When saves disagree (an old save): the character holding this
## guild's Legendary Guild Wings (the latest), then the most saves naming it, then an own
## character over a world player, then the strongest, then the lowest slot.
func account_guild_leader(g: int, t := -1.0, chars := {}) -> Dictionary:
	if not WorldPlayers.GUILD_NAMES.has(g):
		return {}
	if t < 0.0:
		t = WorldPresence.clock()
	if chars.is_empty():
		chars = _account_characters()
	var votes := {}
	for s in chars:
		var picks: Dictionary = chars[s].picks
		if not picks.has(str(g)) or not picks[str(g)] is String:
			continue
		var p := String(picks[str(g)])
		var key := ""
		if p == "":
			if int(chars[s].guild) == g:
				key = "s%d" % int(s)
		elif p.begins_with(ALT_PICK):
			var k := int(p.substr(1)) if p.substr(1).is_valid_int() else 0
			if k != int(s) and chars.has(k) and int(chars[k].guild) == g:
				key = "s%d" % k
		elif is_guild_member(g, p, t):
			key = "n" + p
		if key != "":
			votes[key] = int(votes.get(key, 0)) + 1
	if votes.is_empty():
		return {}
	var best := ""
	for key in votes:
		if best == "" or _leader_vote_beats(String(key), best, g, votes, chars):
			best = String(key)
	return {"slot": int(best.substr(1))} if best.begins_with("s") else {"name": best.substr(1)}


func _leader_vote_beats(a: String, b: String, g: int, votes: Dictionary, chars: Dictionary) -> bool:
	var wa := int(chars[int(a.substr(1))].legend.get(str(g), 0)) if a.begins_with("s") else 0
	var wb := int(chars[int(b.substr(1))].legend.get(str(g), 0)) if b.begins_with("s") else 0
	if wa != wb:
		return wa > wb
	if int(votes[a]) != int(votes[b]):
		return int(votes[a]) > int(votes[b])
	if a.begins_with("s") != b.begins_with("s"):
		return a.begins_with("s")
	if a.begins_with("s"):
		var sa := int(chars[int(a.substr(1))].score)
		var sb := int(chars[int(b.substr(1))].score)
		if sa != sb:
			return sa > sb
		return int(a.substr(1)) < int(b.substr(1))
	return a < b


## The account's leader of a guild in save slot `for_slot`'s words (null: no pick).
static func _leader_pick_for(lead: Dictionary, for_slot: int) -> Variant:
	if lead.has("slot"):
		return "" if int(lead.slot) == for_slot else alt_pick(int(lead.slot))
	if lead.has("name"):
		return String(lead.name)
	return null


## Makes every saved character's picks say the account's leader of each guild: `decided`
## {g: lead} for a change made now ({} = back to the default), the others as the saves
## agree (account_guild_leader). The one played changes in memory (dirty), the others are
## written to their slots (never loaded). True when anything changed.
func _sync_guild_leaders(decided := {}, t := -1.0) -> bool:
	if not has_profile:
		return false
	if t < 0.0:
		t = WorldPresence.clock()
	var chars := _account_characters()
	var leads := {}
	for g in WorldPlayers.GUILD_NAMES:
		if decided.has(g):
			leads[g] = decided[g]
		else:
			var lead := account_guild_leader(int(g), t, chars)
			if not lead.is_empty():
				leads[g] = lead
	var changed := false
	for s in chars:
		var want: Dictionary = (chars[s].picks as Dictionary).duplicate()
		for g in leads:
			var pick: Variant = _leader_pick_for(leads[g], int(s))
			if pick == null:
				want.erase(str(g))
			else:
				want[str(g)] = pick
		if want == chars[s].picks:
			continue
		if int(s) == slot:
			profile["guild_leaders"] = want
			mark_dirty()
			changed = true
			continue
		var raw: Variant = _read_slot_json(int(s))
		if not raw is Dictionary or not _valid_profile(raw):
			continue  # a damaged save is never written here (it is salvaged on its load)
		raw["guild_leaders"] = want
		if _write_profile(raw, int(s)):
			changed = true
	if changed:
		_queue_cloud_save()
	return changed


## The player's other characters (the other save slots, read without loading them)
## that are in guild `g`: Lv.100 or more with that guild. [{slot, name, class, adv,
## level, stars}]. They count as members and fight in the guild war for that guild,
## played by the AI (alt_war_fighter), even against the hero's own guild. Kept by the
## slot files' stamps (the guild screen refreshes).
var _alt_cache := {}


func guild_alts(g: int) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if g <= 0:
		return out
	for found in all_alts():
		if int(found.guild) == g:
			out.append(found)
	return out


## How another character of the player is tagged in the guild war (its name, its leader
## line): it is the player's, played by the AI.
const ALT_WAR_TAG := "ตัวละครของคุณ · AI"
## What of a save makes its fighter's sheet (HeroStats.compute, the AI's skills, its mount).
const ALT_WAR_KEYS: Array[String] = ["class", "level", "attrs", "equip", "adv", "paragon", "skills", "loadout", "mounts", "mount"]


## The player's other character in save slot `for_slot` as a guild-war fighter
## (GuildFighter.setup_fighter), built as it really is from its save (read, never written,
## never loaded): class, level, stars and their points, job advancement, stat points,
## skill ranks, worn gear (its +plus and wings), mount and face. `alt` holds the slot
## and the tag reads ALT_WAR_TAG. {} when the slot cannot be read, is the one played or
## is under Lv.100 (no guild).
func alt_war_fighter(for_slot: int) -> Dictionary:
	if for_slot < 1 or for_slot > SLOT_COUNT or (has_profile and for_slot == slot):
		return {}
	var raw := _read_slot(for_slot)
	if raw.is_empty():
		return {}
	var p := _repair(raw.duplicate(true))
	var level := int(p.get("level", 1))
	if level < GUILD_LEVEL or not ClassData.CLASSES.has(StringName(p.get("class", ""))):
		return {}
	var sheet := {}
	for key in ALT_WAR_KEYS:
		if p.has(key):
			var v: Variant = p[key]
			sheet[key] = v.duplicate(true) if v is Dictionary or v is Array else v
	if not sheet.get("equip") is Dictionary:
		sheet["equip"] = {}
	if not sheet.get("attrs") is Dictionary:
		sheet["attrs"] = {}
	var para: Variant = sheet.get("paragon", {})
	var stars := int((para as Dictionary).get("level", 0)) if para is Dictionary else 0
	var s := {"level": level, "stars": stars}
	return {
		"member": {"class": String(p["class"]), "name": String(p.get("name", "")), "level": level},
		"profile": sheet,
		"mults": {"hp": 1.0, "atk": 1.0, "def": 1.0},
		"difficulty": GuildWarData.SKILL,
		"look": (p.get("look", {}) as Dictionary).duplicate(true) if p.get("look") is Dictionary else {},
		"grade": WorldPlayers.grade_of(level, stars, false),
		"tag": "%s · %s" % [WorldPlayers.level_text(s), ALT_WAR_TAG],
		"power": GuildWarData.power_of(HeroStats.compute(sheet)),
		"alt": for_slot,
		# Played as the save plays (Rival.faithful): skill ranks, haste, its own buffs.
		"faithful": true,
	}


## Every other character of the player (the other save slots, any level or guild), read
## without loading them: [{slot, name, class, adv, level, stars, guild (0: none)}].
func all_alts() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for i in range(1, SLOT_COUNT + 1):
		if has_profile and i == slot:
			continue
		var stamp := _slot_stamp(i)
		if stamp == "":
			_alt_cache.erase(i)
			continue
		var kept: Variant = _alt_cache.get(i)
		if kept == null or String(kept.stamp) != stamp:
			var raw := _read_slot(i)
			var info := {}
			if not raw.is_empty():
				var flags: Variant = raw.get("flags", {})
				var their_guild := int((flags as Dictionary).get(GUILD_FLAG, 0)) if flags is Dictionary and int((flags as Dictionary).get(GUILD4_FLAG, 0)) > 0 else 0
				info = _slot_summary(raw)
				info["guild"] = their_guild if WorldPlayers.GUILD_NAMES.has(their_guild) and int(info.level) >= GUILD_LEVEL else 0
				info["slot"] = i
			kept = {"stamp": stamp, "info": info}
			_alt_cache[i] = kept
		var found: Dictionary = kept.info
		if not found.is_empty():
			out.append(found.duplicate())
	return out


# --- Guild daily quests and the guild points shop (GuildQuestData) ---------------
# Saved as ints in profile.flags: gq_day (the Thai day the counters belong to), gq_<kind>
# (the hero's own work today), gq_c<slot> (claimed), gq_n<slot> (announced) and gpoints.

const GQ_CHECK_INTERVAL := 30.0
var _gq_timer := 0.0
## The guilds' check of this half minute still has its wings and crown to look at.
var _wings_due := false
## Today's drawn quests by "guild|day" (the draw never changes within a day).
var _gq_cache := {}


func guild_quest_day(t := -1.0) -> int:
	return WorldEvents.day_of(WorldPresence.clock() if t < 0.0 else t)


## Clears yesterday's counters and claims when a new Thai day begins.
func _guild_quest_roll(t := -1.0) -> void:
	var today := guild_quest_day(t)
	var flags: Dictionary = profile["flags"]
	if int(flags.get(GuildQuestData.DAY_FLAG, 0)) == today:
		return
	for key in flags.keys():
		if String(key).begins_with("gq_"):
			flags.erase(key)
	flags[GuildQuestData.DAY_FLAG] = today
	mark_dirty()


func guild_points() -> int:
	if not has_profile:
		return 0
	return int(profile["flags"].get(GuildQuestData.POINTS_FLAG, 0))


## Today's guild quests with their progress: [{slot, kind, name, target, points, gold,
## hero, mates, progress, done, claimed}]; [] outside a guild.
func guild_quests(t := -1.0) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var g := guild()
	if g <= 0:
		return out
	if t < 0.0:
		t = WorldPresence.clock()
	_guild_quest_roll(t)
	var day := guild_quest_day(t)
	var key := "%d|%d" % [g, day]
	if not _gq_cache.has(key):
		_gq_cache.clear()
		var first := GuildLeague.slot_start(day, 0)
		var war_ok := GuildWarData.guild_war_blocked(g, GuildLeague.opponent(g, first), GuildQuestData.day_start(day)) == ""
		_gq_cache[key] = GuildQuestData.quests_for(g, day, war_ok)
	var flags: Dictionary = profile["flags"]
	for base in _gq_cache[key]:
		var q: Dictionary = base.duplicate()
		var hero := int(flags.get("gq_" + String(q.kind), 0))
		var mates := GuildQuestData.mate_share(g, q, t)
		q["hero"] = hero
		q["mates"] = mates
		q["progress"] = mini(hero + mates, int(q.target))
		q["done"] = hero + mates >= int(q.target)
		q["claimed"] = int(flags.get("gq_c%d" % int(q.slot), 0)) > 0
		out.append(q)
	return out


## The hero's own work for the guild quests (kills, boss, enhance, war, jewels).
func guild_quest_progress(kind: String, amount := 1) -> void:
	if not has_profile or guild() <= 0 or amount <= 0:
		return
	_guild_quest_roll()
	if GuildQuestData.template(kind).is_empty():
		return
	flag_add("gq_" + kind, amount)
	mark_dirty()
	_guild_quest_announce(kind)


## Toasts each quest that has just been finished (by the hero or the guild), once
## (only the quests of `kind` when given).
func _guild_quest_announce(kind := "") -> void:
	for q in guild_quests():
		var key := "gq_n%d" % int(q.slot)
		if kind != "" and String(q.kind) != kind:
			continue
		if bool(q.done) and not bool(q.claimed) and int(profile["flags"].get(key, 0)) == 0:
			profile["flags"][key] = 1
			mark_dirty()
			say("ภารกิจกิลด์ \"%s\" สำเร็จ! รับแต้มกิลด์ที่นายทะเบียนกิลด์" % String(q.name), &"quest")


## Claims a finished guild quest once: guild points and gold. "ok" or a reason.
func guild_quest_claim(slot: int) -> String:
	for q in guild_quests():
		if int(q.slot) != slot:
			continue
		if bool(q.claimed):
			return "รับรางวัลภารกิจนี้ไปแล้ว"
		if not bool(q.done):
			return "ภารกิจยังไม่สำเร็จ"
		profile["flags"]["gq_c%d" % slot] = 1
		flag_add(GuildQuestData.POINTS_FLAG, int(q.points))
		add_gold(int(q.gold))
		mark_dirty()
		return "ok"
	return "ไม่มีภารกิจนี้" if guild() > 0 else "ต้องอยู่ในกิลด์ก่อน"


## Buys from the guild points shop (GuildQuestData.SHOP). "ok" or a reason.
func guild_shop_buy(id: String) -> String:
	if guild() <= 0:
		return "ต้องอยู่ในกิลด์ก่อน"
	var e := GuildQuestData.shop_entry(id)
	if e.is_empty():
		return "ไม่มีสินค้านี้"
	if guild_points() < int(e.price):
		return "แต้มกิลด์ไม่พอ (ต้องใช้ %d แต้ม)" % int(e.price)
	if not give_or_store(GuildQuestData.shop_item(e)):
		return "กระเป๋าและคลังเต็ม"
	profile["flags"][GuildQuestData.POINTS_FLAG] = guild_points() - int(e.price)
	mark_dirty()
	return "ok"


## War rations: tops the bag up to GuildWarData.SUPPLY_COUNT war potions.
func guildwar_issue_supply() -> void:
	var missing := GuildWarData.SUPPLY_COUNT - potion_count(GuildWarData.SUPPLY_POTION)
	if missing > 0:
		add_item(ItemData.potion(GuildWarData.SUPPLY_POTION, missing))


## What is left of the rations goes back to the guild when the war ends.
func guildwar_return_supply() -> void:
	for i in range(profile["inv"].size() - 1, -1, -1):
		var item: Dictionary = profile["inv"][i]
		if item.get("kind", "") == "potion" and item.id == GuildWarData.SUPPLY_POTION:
			profile["inv"].remove_at(i)
	inventory_changed.emit()
	mark_dirty()


func guildwar_clear_checkpoint() -> void:
	var flags: Dictionary = profile["flags"]
	for key in GW_CKPT_KEYS:
		flags.erase(key)
	profile.erase(GuildWarResume.KEY)
	profile.erase(GuildWarResume.SPOT_KEY)
	GuildWarResume.drop_note()
	mark_dirty()


## Ends a guild war: gold (and on a win EXP, pink jewels and feathers; holding the castle
## also chaos jewels and more pink: GuildWarData.win_jewels), the record in
## the flags, and the last war's scoreboard (`rows`: name, class, team, kills, deaths)
## in profile.gw_last for the war desk.
func guildwar_finish(won: bool, score_us: int, score_them: int, kills: int, deaths: int, our_guild: String, their_guild: String, rows: Array = [], castle_ours := false) -> Dictionary:
	guildwar_clear_checkpoint()
	guildwar_return_supply()
	var level := int(profile.level)
	var gold := GuildWarData.gold_reward(won)
	var exp_gain := GuildWarData.exp_reward(level, won)
	add_gold(gold)
	add_exp(exp_gain)
	var jewels: Dictionary = GuildWarData.win_jewels(won, castle_ours)
	for id in jewels:
		give_or_store(ItemData.jewel(id, int(jewels[id])))
	var board: Array = []
	for r in rows:
		board.append({"name": String(r.get("name", "")), "class": String(r.get("class", "")), "team": int(r.get("team", 0)),
			"kills": int(r.get("kills", 0)), "deaths": int(r.get("deaths", 0))})
	profile["gw_last"] = {"won": won, "score_us": score_us, "score_them": score_them, "our_guild": our_guild,
		"their_guild": their_guild, "at": int(WorldPresence.clock()), "rows": board}
	flag_add("gw_played")
	flag_add("gw_wins" if won else "gw_losses")
	if won:
		guild_quest_progress("war", 1)
	flag_add("gw_kills", kills)
	flag_max("gw_best_kills", kills)
	var stats := stats_now()
	profile["hp"] = stats.max_hp
	profile["mp"] = stats.max_mp
	check_achievements()
	mark_dirty()
	save()
	return {"won": won, "score_us": score_us, "score_them": score_them, "kills": kills, "deaths": deaths, "gold": gold, "exp": exp_gain, "jewels": jewels,
		"our_guild": our_guild, "their_guild": their_guild, "wins": int(profile.flags.get("gw_wins", 0)), "losses": int(profile.flags.get("gw_losses", 0)),
		"best_kills": int(profile.flags.get("gw_best_kills", 0))}


func flag_add(key: String, amount := 1) -> void:
	profile["flags"][key] = int(profile["flags"].get(key, 0)) + amount


func flag_max(key: String, value: int) -> void:
	profile["flags"][key] = maxi(int(profile["flags"].get(key, 0)), value)
