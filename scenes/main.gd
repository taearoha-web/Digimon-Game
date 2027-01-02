extends Node
## The game's root: title → class select → zones. Owns the persistent UI
## (HUD, menu, shop, dialogs, toasts, fade) and moves between zones.

var zone: Zone
var hud: HUD
var menu: GameMenu
var shop: ShopScreen
var trainer: SkillTrainer
var storage: StorageScreen
var warp: WarpScreen
var town_map: TownMapScreen
var _hunt_shop: Node
var pvp_screen: PvpScreen
var guildwar_screen: GuildWarScreen
var guild_screen: GuildScreen
var registry: RegistryScreen
var player_card: PlayerCard
## The real players online (Online) and a real player's party invitation.
var online_screen: OnlineScreen
var friends_screen: FriendsScreen
var online_stall: OnlineStall
var online_prompt: OnlinePrompt
var ai_chat: AiChat
var tutorial: Tutorial
var story: StoryChapter
var tower_screen: TowerScreen
## The party raid keeper (RaidData) and its result.
var raid_screen: RaidScreen
## The mechanics dungeon's keeper (DungeonData): lobby, weekly ranking, exchange, result.
var dungeon_screen: DungeonScreen
## The pet keeper's screen (PetData): choose the pet once, then see it.
var pet_screen: PetScreen
## Online play with real players: trading (its window) and duels; idle while offline.
var trade: OnlineTrade
var trade_screen: TradeScreen
var duel: OnlineDuel
var _tower_floor := 1
var dialog: DialogBox
var _flash: ColorRect
var title_screen: CanvasLayer
var class_screen: CanvasLayer

var _fade: ColorRect
## On the fade while a zone builds: the map's picture, where to and how far along
## (Zone.load_progress).
var _loading: TravelScreen
var _traveling := false
## A second line on it while the game comes back from a refresh of its own (SelfRefresh).
var _loading_note := ""
## A refresh on the spot waits this long for the loot on the ground to reach the hero.
const LOOT_WAIT := 4.0


func _ready() -> void:
	BootTrace.mark("main_ready_start")
	# GuildWarSpectate finds the game's root here to travel to a watched war and back.
	add_to_group(&"game_main")
	GameSettings.load_settings()
	InputSetup.ensure_defaults()
	# Before the first text: letters go into atlases of their own size.
	GlyphRoom.setup(get_window())
	var fade_layer := CanvasLayer.new()
	fade_layer.layer = 90
	add_child(fade_layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.02, 0.03, 0.1, 1.0)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	fade_layer.add_child(_fade)
	_loading = TravelScreen.new()
	_fade.add_child(_loading)
	var answers := ToastLayer.new()
	answers.in_screen = _in_screen
	add_child(answers)
	var flash_layer := CanvasLayer.new()
	flash_layer.layer = 80
	add_child(flash_layer)
	_flash = ColorRect.new()
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash.color = Color(1, 1, 1, 0)
	flash_layer.add_child(_flash)
	Game.screen_flash.connect(func(color: Color, strength: float):
		_flash.color = Color(color.r, color.g, color.b, strength)
		create_tween().tween_property(_flash, "color:a", 0.0, 0.35))
	Game.ending_requested.connect(show_ending)
	Game.profile_imported.connect(_reload_imported_profile, CONNECT_DEFERRED)
	hud = HUD.new()
	hud.visible = false
	add_child(hud)
	hud.menu_requested.connect(_open_menu)
	hud.interact_pressed.connect(func(): if zone: zone.interact())
	menu = GameMenu.new()
	add_child(menu)
	menu.title_requested.connect(_back_to_title)
	# The reward exchange (RewardShop) asked for from the league page or the keeper.
	Game.reward_shop_requested.connect(_open_reward_shop)
	menu.raid_requested.connect(func():
		if zone != null and (zone.is_pvp or zone.is_tower):
			Game.say("เปิดดันเจี้ยนปาร์ตี้ได้นอกโคลีเซียม หอคอย และดันเจี้ยน", &"warning")
		elif not _screen_open():
			raid_screen.open_lobby())
	menu.dungeon_requested.connect(func():
		if zone != null and (zone.is_pvp or zone.is_tower):
			Game.say("เปิดสุสานมังกรโบราณได้นอกโคลีเซียม หอคอย และดันเจี้ยน", &"warning")
		elif not _screen_open():
			dungeon_screen.open_lobby())
	shop = ShopScreen.new()
	add_child(shop)
	trainer = SkillTrainer.new()
	add_child(trainer)
	storage = StorageScreen.new()
	add_child(storage)
	warp = WarpScreen.new()
	add_child(warp)
	warp.warp_chosen.connect(func(id: StringName): go(id, false, true))
	town_map = TownMapScreen.new()
	add_child(town_map)
	town_map.jump_chosen.connect(_town_jump)
	town_map.walk_chosen.connect(_town_walk)
	warp.town_map_requested.connect(func(): town_map.open_map(zone, "warp"))
	warp.keeper_requested.connect(_go_to_keeper)
	warp.hunt_shop_requested.connect(_open_hunt_shop)
	hud.town_map_requested.connect(func():
		if not _screen_open():
			player_card.close_card()
			town_map.open_map(zone))
	pvp_screen = PvpScreen.new()
	add_child(pvp_screen)
	pvp_screen.challenge_requested.connect(func(): go(&"pvp", false, true))
	pvp_screen.go_home_requested.connect(func(): go(&"town", false, true))
	guildwar_screen = GuildWarScreen.new()
	add_child(guildwar_screen)
	guildwar_screen.enter_requested.connect(func(): go(&"guildwar", false, true))
	guildwar_screen.go_home_requested.connect(func(): go(&"town", false, true))
	guild_screen = GuildScreen.new()
	add_child(guild_screen)
	guild_screen.war_requested.connect(func(): guildwar_screen.open_lobby())
	guild_screen.hall_requested.connect(_enter_hall)
	registry = RegistryScreen.new()
	add_child(registry)
	online_screen = OnlineScreen.new()
	add_child(online_screen)
	online_screen.registry_requested.connect(func(): registry.open_screen())
	online_stall = OnlineStall.new()
	add_child(online_stall)
	online_screen.stall_requested.connect(func(id: String): online_stall.view(id))
	online_prompt = OnlinePrompt.new()
	add_child(online_prompt)
	# The online count: the real players while connected (the registry is a tap away there).
	hud.registry_requested.connect(func():
		if not _screen_open():
			if Online.is_online():
				online_screen.open_screen()
			else:
				registry.open_screen())
	hud.online_member_tapped.connect(func(id: String):
		if not _screen_open():
			online_screen.open_player(id))
	player_card = PlayerCard.new()
	add_child(player_card)
	ai_chat = AiChat.new()
	add_child(ai_chat)
	online_screen.whisper_requested.connect(func(id: String): ai_chat.talk_whisper(id))
	friends_screen = FriendsScreen.new()
	add_child(friends_screen)
	friends_screen.talk_requested.connect(func(i: int): ai_chat.talk_to(i))
	friends_screen.whisper_requested.connect(func(id: String): ai_chat.talk_whisper(id))
	friends_screen.player_requested.connect(func(id: String): online_screen.open_player(id))
	friends_screen.counted.connect(hud.show_friends)
	friends_screen.accepted.connect(player_card.friend_accepted)
	registry.friends_requested.connect(func(): friends_screen.open_screen())
	online_screen.friends_requested.connect(func(): friends_screen.open_screen())
	menu.friends_requested.connect(func(): friends_screen.open_screen())
	hud.friends_requested.connect(func():
		if not _screen_open():
			player_card.close_card()
			friends_screen.open_screen("asks" if not Online.friends.asks.is_empty() else "friends"))
	# The chat chip types to the HUD chat's tab: โลก / ปาร์ตี้ / กิลด์ (ทั้งหมด: the world).
	hud.chat_requested.connect(func():
		if not _screen_open():
			ai_chat.talk_channel(hud.world_chat.compose_channel() if hud.world_chat != null else "world"))
	hud.world_tapped.connect(_on_world_tapped)
	# Tapping a player's name in the chat opens the typing bar to that player.
	if hud.world_chat != null:
		hud.world_chat.name_tapped.connect(func(player_name: String):
			var i := WorldPlayers.index_of(player_name)
			if i >= 0 and not _screen_open():
				ai_chat.talk_to(i))
		# A real player's name: whisper to them.
		hud.world_chat.real_name_tapped.connect(func(id: String):
			if not _screen_open():
				ai_chat.talk_whisper(id))
	# The first five minutes of a new hero (steps, hints, a world player as the guide); on
	# Main so it follows the hero from the village into the first field.
	tutorial = Tutorial.new()
	tutorial.main = self
	add_child(tutorial)
	# บทที่ 2: เงาเหนือดวงดาว (StoryChapter2): its NPCs' talk, escort, bosses and ending.
	story = StoryChapter.new()
	story.main = self
	add_child(story)
	# บททดสอบเทวาลัย (AscensionData): the celestial sage's ★500 trial.
	var ascension := AscensionFlow.new()
	ascension.main = self
	add_child(ascension)
	tower_screen = TowerScreen.new()
	add_child(tower_screen)
	tower_screen.climb_requested.connect(func(floor_no: int):
		_tower_floor = floor_no
		go(&"tower", false, true))
	tower_screen.go_home_requested.connect(func(): go(&"town", false, true))
	raid_screen = RaidScreen.new()
	add_child(raid_screen)
	raid_screen.enter_requested.connect(func(): go(RaidData.ID, false, true))
	raid_screen.go_home_requested.connect(func(): go(&"town", false, true))
	dungeon_screen = DungeonScreen.new()
	add_child(dungeon_screen)
	dungeon_screen.enter_requested.connect(func(): go(DungeonData.ID, false, true))
	dungeon_screen.go_home_requested.connect(func(): go(&"town", false, true))
	pet_screen = PetScreen.new()
	add_child(pet_screen)
	menu.maze_requested.connect(func(): go(MazeWar.ID, false, true))
	hud.maze_board_requested.connect(func(): _open_menu(MazeBoardView.TAB_ID))
	pet_screen.pet_chosen.connect(_on_pet_chosen)
	dialog = DialogBox.new()
	add_child(dialog)
	trade = OnlineTrade.new()
	add_child(trade)
	trade_screen = TradeScreen.new()
	add_child(trade_screen)
	trade_screen.bind(trade)
	duel = OnlineDuel.new()
	add_child(duel)
	trade.busy_check = duel.is_active
	duel.busy_check = trade.is_open
	Game.leveled_up.connect(_on_level_up)
	Game.paragon_leveled.connect(func(level: int):
		Game.say("ได้แต้มดาว +1 ใช้ได้ที่ต้นไม้ดาว (เมนูตัวละคร)", &"success")
		AudioManager.play_sfx(&"level_up")
		# ★300 opens the God promotion at the Job Master.
		if level >= JobData.GOD_STARS and Game.adv() == JobData.GOD_ADV - 1 and Game.class_id() != ClassData.LEGACY:
			Game.say("ไปหาปรมาจารย์ผู้เปลี่ยนชะตา เพื่อเลื่อนขั้นเป็น \"%s\"" % JobData.god_name(Game.class_id()), &"quest"))
	# The closed ones take no part in drawing.
	var rest := LayerRest.new()
	add_child(rest)
	rest.watch_all(self)
	BootTrace.mark("main_screens_built")
	# The page reopened itself to give memory back (SelfRefresh): straight on with the game.
	var note := SelfRefresh.take_return()
	if note.is_empty() or not Game.load_game(int(note.slot)) or Game.needs_class():
		_show_title()
	else:
		_come_back(note)


# ---------------------------------------------------------------------------
# Title / new game
# ---------------------------------------------------------------------------


## A restored save changes the hero, party and world together. Rebuild the scene
## after the import dialog's callback has returned so no old character survives.
func _reload_imported_profile() -> void:
	# The old field must not apply damage to the newly restored profile while
	# the transition fades. The replacement field starts processing normally.
	if zone:
		zone.process_mode = Node.PROCESS_MODE_DISABLED
	if menu and menu.is_open:
		menu.close_menu()
	if not Game.has_profile:
		return
	if title_screen:
		title_screen.queue_free()
		title_screen = null
	if class_screen:
		class_screen.queue_free()
		class_screen = null
	if Game.needs_class():
		_clear_zone()
		hud.visible = false
		Game.playing = false
		_pick_class(Game.slot)
		return
	Game.playing = true
	await go(await _first_map(Game.current_zone), false, true)
	_tell_war_waits()

## [param arrival]: a hero was just created in that slot and lands on its circle.
func _show_title(arrival := 0) -> void:
	_clear_zone()
	hud.visible = false
	if class_screen:
		class_screen.queue_free()
		class_screen = null
	if title_screen:
		title_screen.queue_free()
	# The hero was saved on the way here. On the character select no hero is in play:
	# nothing may save it again (a lost focus after deleting it would bring it back).
	Game.playing = false
	Game.has_profile = false
	# Heroes an older build hid (the save check refused them) and the cloud sync then
	# deleted come back from this device's daily backups (SaveBackup.recover_hidden).
	var back := SaveBackup.recover_hidden()
	if not back.is_empty():
		Game.say("กู้ตัวละครที่หายคืนจากสำเนาสำรองในเครื่องแล้ว (จุด %s)" % ", ".join(back.map(func(n): return str(n))), &"success")
	var screen := MainMenu.new()
	screen.arrival_slot = arrival
	title_screen = screen
	add_child(screen)
	screen.new_game_pressed.connect(_show_class_select)
	screen.continue_pressed.connect(_continue)
	# What the first zone would compile behind its loading bar starts while the player picks.
	SessionWarm.begin(get_tree(), screen.stage)


func _show_class_select(slot: int) -> void:
	if title_screen:
		title_screen.queue_free()
		title_screen = null
	var screen := ClassSelect.new()
	class_screen = screen
	add_child(screen)
	screen.cancelled.connect(func(): _show_title())
	# The new hero is saved in its slot and lands on its circle of the character
	# select (slot N on circle N); "เริ่มผจญภัย" then starts the game.
	# The slot becomes the active one only now: a cancelled creator must not leave the
	# hero still loaded pointing at an empty slot (a save would copy it there).
	screen.confirmed.connect(func(class_id: StringName, hero_name: String, look: Dictionary):
		Game.slot = slot
		Game.new_profile(class_id, hero_name, look)
		_show_title(slot))


func _continue(slot: int) -> void:
	if not Game.load_game(slot):
		return
	if title_screen:
		title_screen.queue_free()
		title_screen = null
	# An old save still a Vagabond picks its class once before it plays.
	if Game.needs_class():
		_pick_class(slot)
		return
	_enter_loaded()


## The class picker of the create screen, alone, for an old Vagabond save (ClassData.LEGACY):
## it blocks play until a class is chosen ("กลับ" goes back to the character select).
func _pick_class(slot: int) -> void:
	var screen := ClassSelect.new()
	screen.pick_only = true
	screen.hero_name_fixed = String(Game.profile.get("name", ""))
	class_screen = screen
	add_child(screen)
	screen.cancelled.connect(func(): _show_title(slot))
	screen.confirmed.connect(func(class_id: StringName, _hero_name: String, _look: Dictionary):
		if not Game.change_class(class_id):
			return
		if class_screen:
			class_screen.queue_free()
			class_screen = null
		Game.say("เลือกอาชีพ %s แล้ว! แต้มสถานะและแต้มสกิลที่คืนมา ไปแจกใหม่ได้ที่เมนู" % ClassData.get_class_data(class_id).name, &"success")
		_enter_loaded())


func _enter_loaded() -> void:
	hud.visible = true
	Game.playing = true
	_wake_fallen()
	BootTrace.mark("enter_world_start")
	await go(await _first_map(Game.current_zone if Game.current_zone != &"" else &"town"), true)
	BootTrace.mark("enter_world_done")
	_tell_war_waits()


## The page was closed while the hero lay beaten: it wakes in the village with half its
## health, as after any fall. (It stood in the field with 0 HP and fell again at the first
## touch, paying gold twice.)
func _wake_fallen() -> void:
	if int(Game.profile.get("hp", 1)) > 0:
		return
	var stats := Game.stats_now()
	Game.profile.hp = int(stats.max_hp * 0.5)
	Game.profile.mp = stats.max_mp
	if Game.current_zone != &"guildwar" and not bool(ZoneData.get_zone(Game.current_zone).get("revive_here", false)):
		Game.current_zone = &"town"


## Where a hero just loaded goes first: `to`, or straight back into the guild war it was cut
## off from (Game.GW_CKPT_LIFETIME) when the player says so on the card (WarReturnCard).
func _first_map(to: StringName) -> StringName:
	if Game.guildwar_rejoin_left() <= 0 or ZoneData.access_reason(&"guildwar", int(Game.profile.get("level", 1)), int(Game.paragon().level)) != "":
		return to
	if SelfRefresh.into_war:
		SelfRefresh.into_war = false
		Game.guildwar_go_back()
		return &"guildwar"
	_fade.modulate.a = 1.0
	var card := WarReturnCard.new()
	add_child(card)
	var back: bool = await card.answered
	card.queue_free()
	if not back:
		return to
	Game.guildwar_go_back()
	return &"guildwar"


## Not now: where the war can still be picked up from.
func _tell_war_waits() -> void:
	var rejoin := Game.guildwar_rejoin_left()
	if rejoin > 0 and Game.current_zone != &"guildwar":
		Game.say("สงครามกิลด์ยังค้างอยู่! กลับเข้าต่อได้อีก %d นาที ที่ผู้บัญชาการสงครามกิลด์ (ปุ่มต่อสงครามเดิม)" % maxi(1, int(ceil(rejoin / 60.0))), &"quest")


## The game goes on where it left off before it refreshed itself (or the phone closed the
## page under it): no title, the same black
## loading screen as any trip, the hero on its way (or on the spot) as it was.
func _come_back(note: Dictionary) -> void:
	SelfRefresh.restore(note)
	var fell := bool(note.get("fell", false))
	_loading_note = SelfRefresh.FELL_MESSAGE if fell else SelfRefresh.MESSAGE
	_fade.modulate.a = 1.0
	_loading.open(Game.current_zone, _loading_note)
	# The page can tell its heap from the first frame on (window.toonHeapBytes).
	await get_tree().process_frame
	MemoryGuard.read_now(get_tree())
	await _enter_loaded()
	_loading_note = ""
	SelfRefresh.into_war = false
	SelfRefresh.arrived(note, zone.hero if zone != null else null)
	if fell:
		Game.say(SelfRefresh.FELL_TOLD, &"info")


## Saves and reopens the page on the spot (the prompt's "รีเฟรชเลย", Game._watch_ios_rest).
func refresh_here() -> void:
	if SelfRefresh.problem_here(self) != "":
		Game.say("ตอนนี้ยังรีเฟรชไม่ได้ เกมจะถามอีกครั้ง", &"warning")
		return
	# What lies on the ground flies to the hero by itself; what a full bag leaves there
	# would be lost.
	var wait := LOOT_WAIT
	while wait > 0.0 and not get_tree().get_nodes_in_group("loot").is_empty():
		wait -= 0.25
		await get_tree().create_timer(0.25).timeout
	if not get_tree().get_nodes_in_group("loot").is_empty():
		Game.say("ยังมีของบนพื้นที่กระเป๋าใส่ไม่พอ เก็บก่อนแล้วค่อยรีเฟรช", &"warning")
		return
	if SelfRefresh.problem_here(self) != "":
		Game.say("ตอนนี้ยังรีเฟรชไม่ได้ เกมจะถามอีกครั้ง", &"warning")
		return
	_traveling = true
	var here := zone
	here.hero.grace(120.0)
	_loading.open(here.zone_id, SelfRefresh.MESSAGE)
	await _fade_to(1.0, 0.35)
	var note := SelfRefresh.place_note(here)
	note["reason"] = "asked"
	here.process_mode = Node.PROCESS_MODE_DISABLED
	if await SelfRefresh.leave(get_tree(), note):
		return
	here.process_mode = Node.PROCESS_MODE_INHERIT
	here.hero.grace(SelfRefresh.ARRIVE_GRACE)
	Game.say("รีเฟรชไม่สำเร็จ เล่นต่อได้ตามปกติ", &"warning")
	await _fade_to(0.0, 0.45)
	_loading.clear()
	_traveling = false


func _back_to_title() -> void:
	Game.playing = false
	LootDrop.take_all(get_tree())
	Game.save()
	await _fade_to(1.0, 0.3)
	_show_title()
	await _fade_to(0.0, 0.3)


# ---------------------------------------------------------------------------
# Zones
# ---------------------------------------------------------------------------

func _clear_zone() -> void:
	if zone:
		zone.queue_free()
		zone = null
	# An iPhone home-screen app has a limited process budget. Keep the authored
	# meshes/materials on live nodes, but stop retaining every visited map in
	# static caches after travel or returning to the title screen.
	NatureKit.release_cache()
	StorybookFinish.release_cache()
	ToonMonsterVisual.release_cache()
	HeroParts.release_cache()
	MeshKit.release_material_cache()
	WorldArt.release_material_cache()
	MeshMerge.release_cache()
	StarGearArt.release_cache()
	SeatedSkirt.release_cache()
	DivineGearArt.release_cache()
	OutfitDye.clear_cache()
	# The skill art of every class (world players cast theirs too) is wanted again in every
	# zone, the village included, and is warmed there behind the curtain (VfxArt.warm_up,
	# SpellSpectacle.warm_geometry): MeshLean made it some 7 MB, it stays, and each journey is
	# shorter by building it. What only the last field cast goes.
	SignatureKit.release_pool()
	MuayThaiArt.release_pool()
	SkillInk.release_mesh_cache()
	ShaderBurst.release_mesh_cache()
	ThunderStormArt.release_mesh_cache()
	VfxKit.release_mesh_cache()
	SkillLayers.release_cache(get_tree())


## warp = true arrives at the field's start (not at the portal you came through).
func go(zone_id: StringName, instant := false, warping := false) -> void:
	var access := ZoneData.access_reason(zone_id, int(Game.profile.get("level", 1)), int(Game.paragon().level))
	# Watching a guild war (GuildWarSpectate) is open to anyone; fighting in one needs Lv.100.
	if not access.is_empty() and not (zone_id == &"guildwar" and GuildWarSpectate.is_pending()):
		Game.say(access, &"warning")
		if instant: zone_id = &"town"
		else: return
	if _traveling:
		return
	# Memory nearly full on an iPhone: the page is reopened on this trip (SelfRefresh). Asked
	# while the old map still stands: a run, a war or a fallen hero say no.
	var refresh := "" if instant or String(zone_id) == String(Game.current_zone) else SelfRefresh.wanted(self, zone_id)
	_traveling = true
	player_card.close_card()
	var from_zone := String(Game.current_zone)
	_loading.open(zone_id, _loading_note if refresh == "" else SelfRefresh.MESSAGE)
	if instant:
		_fade.modulate.a = 1.0  # shut while the zone builds, then it fades in like any other trip
	else:
		await _fade_to(1.0, 0.35)
	# (A page about to reopen itself waits there, on its way in.)
	if refresh == "":
		var reached := await _fetch_map(zone_id)
		if reached == &"":
			await _fade_to(0.0, 0.45)
			_loading.clear()
			_traveling = false
			return
		if reached != zone_id:
			zone_id = reached
			_loading.open(zone_id, _loading_note)
	if dialog.is_open:
		dialog.close()
	LootDrop.take_all(get_tree())
	_clear_zone()
	await get_tree().process_frame
	Game.current_zone = zone_id
	if refresh != "":
		if await SelfRefresh.leave(get_tree(), {"reason": refresh, "spawn": "" if warping else from_zone}):
			return  # the next page builds the map
	Game.save()
	if from_zone != String(zone_id) and not warping:
		Game.profile["spawn_override"] = from_zone
	elif warping:
		Game.profile["spawn_override"] = ""
	if zone_id != &"town":
		GlyphRoom.open_field()
	var z := Zone.new()
	z.name = "Zone"
	z.zone_id = zone_id
	z.tower_start_floor = _tower_floor
	z.staged = true
	add_child(z)
	z.travel_requested.connect(func(to: StringName): go(to))
	z.npc_interact.connect(_on_npc)
	z.hero_died.connect(_on_hero_died)
	z.pvp_finished.connect(func(result: Dictionary): pvp_screen.show_result(result))
	z.guildwar_finished.connect(func(result: Dictionary):
		# A watched war shows its own result (GuildWarSpectate); nothing is paid.
		if not bool(result.get("spectated", false)):
			guildwar_screen.show_result(result))
	z.tower_finished.connect(func(result: Dictionary): tower_screen.show_result(result))
	z.raid_finished.connect(func(result: Dictionary): raid_screen.show_result(result))
	z.story_stage_finished.connect(func(result: Dictionary): story.on_stage_finished(result))
	z.story_speech.connect(func(speaker: String, text: String):
		if not dialog.is_open:
			dialog.say(speaker, text))
	z.dungeon_finished.connect(func(result: Dictionary): dungeon_screen.show_result(result))
	z.banner_requested.connect(func(text: String):
		if _fight_word(text):
			hud.show_banner(text))
	# The zone builds a slice per frame behind the black fade (no long freeze); wait for it,
	# then let two frames draw it once (first-draw shader/texture work) before fading in.
	if not z.is_built:
		z.load_progress.connect(func(share: float, what: String):
			if is_instance_valid(_loading):
				_loading.progress(share, what if _loading_note == "" else _loading_note))
		await z.built
	_loading.progress(1.0, "")
	BootTrace.mark("zone_built")
	zone = z
	await get_tree().process_frame
	await get_tree().process_frame
	hud.bind(z)
	# Watching a war: the spectator's own board instead of the hero's HUD (no skill bar).
	hud.visible = not z.watching()
	Game.save()
	await _fade_to(0.0, 0.45)
	_loading.clear()
	_traveling = false


## Behind the shut curtain: waits until the files that only this map needs are on the device
## (MapFiles, PackWait; there at once everywhere but in a web page's first minutes). Returns the
## map to build: this one, or, when the network is gone and the player gives up on it, the
## village (on the way into the game) or &"" to stay where the hero is.
func _fetch_map(zone_id: StringName) -> StringName:
	var files := MapFiles.of(zone_id)
	var state := PackWait.want(files)
	if state.done:
		return zone_id
	# The map left behind stands still meanwhile, and the hero in it is safe.
	var here := zone if is_instance_valid(zone) else null
	if here != null:
		here.process_mode = Node.PROCESS_MODE_DISABLED
	var choice: Array[StringName] = []
	var choose := func(what: StringName) -> void: choice.append(what)
	_loading.chosen.connect(choose)
	BootTrace.mark("fetch_map_start")
	while not state.done and choice.is_empty():
		var size := "%.1f / %.1f MB" % [state.have / 1048576.0, state.total / 1048576.0]
		var stay := ["leave", "อยู่แมพเดิมก่อน" if here != null else "ไปหมู่บ้านก่อน"]
		if state.gone:
			_loading.fetching(state.have / state.total, "เกมมีเวอร์ชันใหม่ ต้องเปิดเกมใหม่ก่อนไปแมพนี้")
			_loading.offer([["renew", "เปิดเกมใหม่"], stay])
		else:
			_loading.fetching(state.have / state.total, ("อินเทอร์เน็ตหลุด กำลังลองใหม่… %s" if state.trouble else "กำลังดาวน์โหลดแมพนี้ (ครั้งแรกครั้งเดียว) %s") % size)
			_loading.offer([stay] if state.trouble else [])
		await get_tree().create_timer(0.25).timeout
		state = PackWait.want(files)
	_loading.chosen.disconnect(choose)
	_loading.offer([])
	BootTrace.mark("fetch_map_done")
	if here != null and is_instance_valid(here):
		here.process_mode = Node.PROCESS_MODE_INHERIT
		if is_instance_valid(here.hero):
			here.hero.grace(SelfRefresh.ARRIVE_GRACE)
	if not choice.is_empty():
		if choice[0] == &"renew":
			if here != null:
				Game.save()
			PackWait.renew()
		return &"" if here != null else &"town"
	# The picture came with them; the bar starts again for the building of the map.
	_loading.show_picture(zone_id)
	_loading.fetching(0.0, _loading_note)
	return zone_id


func _fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, duration)
	await tween.finished


func show_ending() -> void:
	if get_tree().paused:
		return
	var ending := EndingScreen.new()
	add_child(ending)


func _on_hero_died() -> void:
	if Game.current_zone == &"guildwar":
		return  # the war itself brings the hero back to its base (GuildWarMatch)
	if zone != null and is_instance_valid(zone) and bool(zone.data.get("revive_here", false)):
		await _rise_at_gate()
		return
	var fallen_in := zone
	# The game runs under the menu: a fall closes it so the player sees what happened.
	if menu and menu.is_open:
		menu.close_menu()
	_close_screens_on_death()
	hud.show_death(true)
	await get_tree().create_timer(2.6).timeout
	var stats := Game.stats_now()
	Game.profile.hp = int(stats.max_hp * 0.5)
	Game.profile.mp = stats.max_mp
	var lost := int(Game.profile.gold * 0.05)
	Game.add_gold(-lost)
	if lost > 0:
		Game.say("เสีย %s เหรียญจากการพ่ายแพ้" % PlayerStall.thousands(lost), &"warning")
	hud.show_death(false)
	# A trip started meanwhile (a town scroll used from the bag during the pause) finishes
	# first; forcing a second trip on top of it built two zones at once.
	var guard := 0
	while _traveling and guard < 900:
		await get_tree().process_frame
		guard += 1
	if zone != fallen_in and zone != null:
		return
	# Back at the character select (the player quit during the pause): keep the revive,
	# but never build the town under the title.
	if title_screen != null or not Game.playing:
		Game.save()
		return
	_traveling = false
	await go(&"town")


## Seconds a hero lies before it gets up at the entrance of a "revive_here" map.
const GATE_COUNT := 5


## A fall in a map that keeps its fallen (the nine-tailed fox's): after a short count the
## hero stands up at the map's entrance with full health, and no gold is lost.
func _rise_at_gate() -> void:
	var fallen_in := zone
	if menu and menu.is_open:
		menu.close_menu()
	_close_screens_on_death()
	hud.show_death(true, "คุณล้มลง!", "ลุกขึ้นที่ทางเข้าในอีก %d วินาที" % GATE_COUNT)
	for k in GATE_COUNT:
		await get_tree().create_timer(1.0).timeout
		hud.death_word("ลุกขึ้นที่ทางเข้าในอีก %d วินาที" % (GATE_COUNT - 1 - k))
		# Gone meanwhile (a town scroll, the character select): the trip brings the hero up.
		if zone != fallen_in or not is_instance_valid(fallen_in) or title_screen != null or not Game.playing:
			break
	hud.show_death(false)
	var stats := Game.stats_now()
	Game.profile.hp = int(stats.max_hp)
	Game.profile.mp = stats.max_mp
	if zone != fallen_in or not is_instance_valid(fallen_in) or not is_instance_valid(fallen_in.hero) or title_screen != null or not Game.playing:
		return
	var hero := fallen_in.hero
	hero.global_position = fallen_in.entrance() + Vector3(randf_range(-1.5, 1.5), 0.3, 0.0)
	hero.velocity = Vector3.ZERO
	hero.revive()
	hero.grace(3.0)
	if hero.auto_at_fall:
		hero.set_auto(true)
	VfxKit.level_up(fallen_in, hero.global_position)


## The game runs under the shop, the storage and the other desks too: a fall closes the
## one that is open. A result screen holding the game paused (holds_pause) stays: its
## run is over and the hero cannot fall under it.
func _close_screens_on_death() -> void:
	if shop != null and shop.is_open:
		shop.close_shop()
	if trainer != null and trainer.is_open:
		trainer.close_trainer()
	if storage != null and storage.is_open:
		storage.close_storage()
	if _hunt_shop != null and bool(_hunt_shop.get("is_open")):
		_hunt_shop.call("close_screen")
	if warp != null and warp.is_open:
		warp.close_warp()
	if town_map != null and town_map.is_open:
		town_map.close_screen()
	if registry != null and registry.is_open:
		registry.close_screen()
	if friends_screen != null and friends_screen.is_open:
		friends_screen.close_screen()
	if guild_screen != null and guild_screen.is_open:
		guild_screen.close_screen()
	if pet_screen != null and pet_screen.is_open:
		pet_screen.close_screen()
	for s in [pvp_screen, guildwar_screen, tower_screen, raid_screen, dungeon_screen]:
		if s != null and s.is_open and not s.holds_pause:
			s.close_screen()


## Esc on a keyboard closes the screen that is open, as its "ปิด" does. (A sheet, a question
## and the trade over it answer first; a result waits for one of its own buttons.)
func _unhandled_input(event: InputEvent) -> void:
	if _traveling or not event.is_action_pressed("ui_cancel"):
		return
	if menu.is_open:
		menu.close_menu()
	elif player_card.is_open:
		player_card.close_card()
	elif online_screen != null and online_screen.is_open:
		online_screen.close_screen()
	elif online_stall != null and online_stall.is_open:
		online_stall.close_screen()
	else:
		_close_screens_on_death()


## The hero may be moved about the town now: it stands in it, on its feet, on no trip.
func _in_town_free() -> bool:
	return zone != null and is_instance_valid(zone) and zone.is_built and zone.is_town and not _traveling and is_instance_valid(zone.hero) and not zone.hero.is_dead()


## Nearer than this the hero walks there instead of jumping: a jump shorter than
## RemotePlayer.TELEPORT looks like a slide on the other real players' screens (a longer one
## is a warp to them), and it is there in three seconds anyway.
const TOWN_JUMP_FROM := RemotePlayer.TELEPORT + 2.0


## "ไปทันที" on the town map: the picture closes and opens on the place, as on any other warp,
## the hero, its party and the camera there at once. Free, in the town only.
func _town_jump(place: Dictionary) -> void:
	if not _in_town_free():
		return
	var there: Vector3 = place.stand
	if there.distance_to(zone.hero.global_position) < TOWN_JUMP_FROM:
		_town_walk(place)
		return
	_traveling = true
	var from := zone
	VfxKit.flash(zone, zone.hero.global_position + Vector3(0, 1.0, 0), Color("bfe8ff"), 1.4)
	AudioManager.play_sfx(&"star_release", -6.0)
	await _fade_to(1.0, 0.2)
	if zone == from and is_instance_valid(from) and is_instance_valid(from.hero) and not from.hero.is_dead():
		from.jump_to(there, place.look)
		await get_tree().process_frame
		await get_tree().process_frame
		if is_instance_valid(from) and is_instance_valid(from.hero):
			VfxKit.flash(from, from.hero.global_position + Vector3(0, 1.0, 0), Color("bfe8ff"), 1.4)
			Game.say("ถึง%sแล้ว" % place.title, &"success")
	await _fade_to(0.0, 0.3)
	_traveling = false


## "ไปหาผู้เฝ้า…" on the world map: to the keeper of `place` (TownGuide), home first when the
## hero is out on another map.
func _go_to_keeper(place: String) -> void:
	if zone == null or not zone.is_town:
		await go(&"town", false, true)
	var there := TownGuide.place(place)
	if not there.is_empty():
		_town_jump(there)


## The hunt points' exchange of map `id` (HuntPointsView), over the world map.
func _open_hunt_shop(id: StringName) -> void:
	const VIEW := "res://ui/hunt_points_view.gd"
	if not ResourceLoader.exists(VIEW):
		return
	if _hunt_shop == null:
		_hunt_shop = (load(VIEW) as Script).new()
		add_child(_hunt_shop)
	_hunt_shop.call("open", id)


## "เดินไป" on the town map: the hero walks there by itself, the gold arrow before it.
func _town_walk(place: Dictionary) -> void:
	if _in_town_free():
		zone.hero.walk_to(TownPlan.free_near(place.stand), String(place.title), place.look)


func use_town_scroll() -> void:
	if zone and not zone.is_town:
		Game.say("ใช้ใบวาร์ป — กลับหมู่บ้าน", &"info")
		await get_tree().create_timer(0.4).timeout
		go(&"town")


## Opens the menu on the reward exchange's tab (closing the guild registrar's page first).
func _open_reward_shop() -> void:
	if guild_screen != null and guild_screen.is_open:
		guild_screen.close_screen()
	if menu.is_open:
		menu.show_tab(&"reward")
	else:
		_open_menu(&"reward")


func _open_menu(tab: StringName) -> void:
	if _screen_open():
		return
	player_card.close_card()
	menu.open_menu(tab)


## True while a menu, shop, dialog or other screen is up (or the hero is travelling).
func _screen_open() -> bool:
	return menu.is_open or shop.is_open or trainer.is_open or storage.is_open or warp.is_open or town_map.is_open or pvp_screen.is_open or guildwar_screen.is_open \
		or guild_screen.is_open or registry.is_open or tower_screen.is_open or (raid_screen != null and raid_screen.is_open) or (dungeon_screen != null and dungeon_screen.is_open) or (pet_screen != null and pet_screen.is_open) or dialog.is_open or trade_screen.is_open or _traveling \
		or (_hunt_shop != null and bool(_hunt_shop.get("is_open"))) or (online_screen != null and online_screen.is_open) or (online_stall != null and online_stall.is_open) or (friends_screen != null and friends_screen.is_open)


## A screen the player presses things in is up: their answers show there (ToastLayer).
func _in_screen() -> bool:
	return not Game.playing or player_card.is_open or (_screen_open() and not _traveling)


## Nothing is told over the field while the hero walks and hunts. What a fight it chose to
## enter runs by still shows: the count-in and the result, a trial's or a dungeon's calls.
## (The guild war and the maze have their boards.)
func _fight_word(text: String) -> bool:
	if text.is_valid_int() or text.ends_with("!!") or duel.is_active() or OnlineDuel.RESULTS.values().has(text):
		return true
	var data: Dictionary = zone.data if zone != null else {}
	if data.get("guildwar", false) or data.get("maze", false):
		return false
	return ["pvp", "tower", "ascend_trial", "story_stage"].any(func(key): return bool(data.get(key, false)))


## Walk up to a world player and tap them: their card, to ask them into the party.
func _on_world_tapped(at: Vector2) -> void:
	if zone == null or not zone.is_built or _screen_open() or not is_instance_valid(zone.hero) or zone.hero.is_dead():
		return
	# A tapped monster or rival fighter becomes the target. A player under the finger
	# wins unless a monster is clearly nearer the tap (players fight beside monsters).
	var mob := zone.mob_at(at) if GameSettings.tap_target_mode < 2 else null
	var p := zone.player_at(at)
	# A real player (Online) under the finger: what to do with them (whisper, party, trade, duel).
	var real := Online.remote_at(at)
	if real != null and mob == null and (p == null or Zone.tap_distance(zone.get_viewport().get_camera_3d(), real.global_position, 2.3, at) \
			< Zone.tap_distance(zone.get_viewport().get_camera_3d(), p.global_position, 2.3, at)):
		online_screen.open_player(real.id)
		return
	if mob != null:
		var camera := zone.get_viewport().get_camera_3d()
		if p == null or Zone.tap_distance(camera, mob.global_position, 2.4, at) + 12.0 < Zone.tap_distance(camera, p.global_position, 2.3, at):
			zone.hero.tap_target(mob)
			return
	if p == null:
		return
	if not PlayerCard.in_reach(p, zone.hero):
		Game.say("เดินเข้าไปใกล้ %s อีกหน่อย แล้วแตะที่ตัวอีกครั้ง" % p.member.name, &"info")
		return
	player_card.open_card(p, zone.hero)


func _on_level_up(level: int) -> void:
	# Several levels can come at once: what each of them opens is told.
	var gain := maxi(1, Game.level_gain)
	var before_level := level - gain
	Game.say("ได้แต้มสถานะ +%d (เปิดเมนูเพื่อใช้)" % (Game.STAT_POINTS_PER_LEVEL * gain), &"success")
	for skill in Game.skill_pool():
		if int(skill.level) > before_level and int(skill.level) <= level:
			if Game.skill_unlocked(skill) and int(skill.get("stage", 0)) > 0:
				# A skill line evolved (ClassData.has_lines): same slot, same stars.
				var before: Dictionary = ClassData.line_stages(Game.class_id(), ClassData.rank_id(skill))[int(skill.stage) - 1]
				Game.say("สกิล %s วิวัฒน์เป็น %s! (ช่องเดิม ดาวเดิม)" % [before.name, skill.name], &"quest")
			elif Game.skill_unlocked(skill):
				# It takes an empty slot of its kind by itself (Game.fill_loadout).
				var on_bar := Game.loadout().has(String(skill.id))
				Game.say("ปลดล็อกสกิลใหม่: %s! (%s)" % [skill.name, "อยู่ในช่องสกิลแล้ว กดใช้ได้เลย" if on_bar else "ใส่ในแถบสกิลได้ที่เมนูสกิล"], &"quest")
			elif not SkillBook.is_book(skill):
				Game.say("สกิล %s ต้อง%s ก่อน — ไปหาปรมาจารย์ผู้เปลี่ยนชะตา" % [skill.name, Game.skill_lock_reason(skill).trim_prefix("ต้อง")], &"quest")
	# Books whose level has come (SkillBook): the Skill Master sells them.
	for stage in SkillBook.stages(Game.class_id()):
		if int(stage.level) > before_level and int(stage.level) <= level and not SkillBook.learned(Game.profile, stage):
			var why := Game.book_problem(stage)
			Game.say("ท่า %s เรียนได้แล้วจาก%s (ปรมาจารย์สกิลขาย %d เหรียญ)%s" % [stage.name, SkillBook.name_of({"id": String(stage.id)}), SkillBook.price(stage), "" if why == "" else " · " + why], &"quest")
	if Game.class_id() != ClassData.LEGACY and Game.adv() < JobData.GOD_ADV and level >= Game.next_step_level() and before_level < Game.next_step_level() and Game.next_step_stars() <= int(Game.paragon().level):
		Game.say("สกิลเลเวล %d ขึ้นไปต้องเปลี่ยนอาชีพ ไปหาปรมาจารย์ผู้เปลี่ยนชะตา" % Game.next_step_level(), &"quest")


# ---------------------------------------------------------------------------
# Villagers
# ---------------------------------------------------------------------------

func _on_npc(role: String) -> void:
	if dialog.is_open:
		return
	if StoryChapter2.ROLES.has(role):
		story.talk(role)
		return
	if role == AscensionData.ROLE:
		(get_node("AscensionFlow") as AscensionFlow).talk()
		return
	match role:
		"elder":
			_talk_elder()
		"shop":
			dialog.say("พ่อค้าเก่งกาจ", "ยินดีต้อนรับ! ยา อาวุธ เกราะ มีครบ ของที่เก็บมาก็ขายได้ราคาดี ขายผิดก็มาซื้อคืนได้นะ", [
				{"label": "ดูสินค้า", "action": func(): shop.open_shop()}, {"label": "ไว้ก่อน"}])
		"job":
			_talk_job()
		"storage":
			dialog.say("เจ้าของคลัง", "ของที่ยังไม่ใช้ฝากไว้กับข้าได้ปลอดภัย คลังนี้ใช้ร่วมกันทุกตัวละคร (จุ %d ช่อง) ชุดเกราะและอาวุธของอาชีพอื่นเบิกได้เฉพาะตัวละครอาชีพนั้น หรือจะจ่ายเหรียญขยายกระเป๋าเพิ่มทีละ %d ช่องก็ได้ ตอนนี้กระเป๋ามี %d ช่อง" % [Game.STORAGE_SIZE, Game.BAG_STEP, Game.bag_size()], [
				{"label": "เปิดคลัง", "action": func(): storage.open_storage()}, {"label": "ไว้ก่อน"}])
		"skill":
			dialog.say("ปรมาจารย์สกิล", "ท่าใหม่และท่าวิวัฒน์ต้องเรียนจากตำรา ข้าขายตำราของอาชีพเจ้า หรือจะหาจากมอนสเตอร์ที่ดรอปก็ได้ อ่านได้เมื่อเลเวลถึงและอัปค่าพลังถึงเกณฑ์ ส่วนดาวสกิล 1-5 ขึ้นเองเมื่อใช้ท่านั้นสู้ ดาว 4-5 ต้องใช้กับบอสหรือมอนเลเวลใกล้ตัว", [
				{"label": "ดูตำราและสกิล", "action": func(): trainer.open_trainer()}, {"label": "ไว้ก่อน"}])
		"registry":
			dialog.say("นายทะเบียนเกม", "สมุดทะเบียนเล่มนี้จดชื่อทุกคนที่เล่นในโลกนี้ อาชีพ เลเวล กิลด์ และใครออนไลน์อยู่ที่แมพไหนตอนนี้ อยากออกล่ากับใคร ไปหาเขาที่แมพนั้นแล้วแตะที่ตัวเพื่อชวนเข้าปาร์ตี้ (ปาร์ตี้ละ %d คนรวมคุณ แบ่ง EXP กันทุกตัวที่ล้มได้) ถูกใจใครก็กดเพิ่มเพื่อนไว้ จะได้เห็นว่าเขาออนไลน์อยู่ไหนและชวนได้จากทุกที่ คนแปลกหน้าจะตอบรับถ้าเลเวลห่างกันไม่เกิน %d (ระดับดาว Lv.100 ด้วยกันชวนกันได้หมด) เพื่อนร่วมกิลด์ตอบรับเสมอ" % [Game.PARTY_SIZE, Game.PARTY_LEVEL_GAP], [
				{"label": "เปิดทะเบียน", "action": func(): registry.open_screen()}, {"label": "ดูคนที่ออนไลน์", "action": func(): registry.open_screen("online")}, {"label": "ไว้ก่อน"}])
		"daily":
			_talk_daily()
		"warp":
			warp.open_warp()
		"pvp":
			pvp_screen.open_lobby()
		"guildwar":
			guildwar_screen.open_lobby()
		"guild":
			var mine := Game.guild()
			var t := WorldPresence.clock()
			var counts: PackedStringArray = []
			for g in WorldPlayers.GUILDS:
				counts.append("%s %d คน" % [WorldPlayers.guild_name(g), WorldPlayers.members_at(g, t).size()])
			var text := "โลกนี้มี 4 กิลด์: Alpha, Neverdie, Titan และ 3DLnw ทุกคนเลือกกิลด์ของตัวเอง และเข้ากิลด์ได้เมื่อถึงเลเวล %d (ตอนนี้ %s) สงครามกิลด์เปิดตามเวลาจริงวันละ 3 รอบ (%s) แต่ละกิลด์ส่งคนที่เก่งที่สุด %d คน สมัครก่อนเริ่ม %d นาที แต้มรวมเป็นลีกรายสัปดาห์" % [Game.GUILD_LEVEL, " · ".join(counts), GuildWarScreen._slot_list(), GuildWarData.GUILD_SIDE, GuildLeague.REGISTER_CLOSE / 60]
			if mine > 0:
				text = "เจ้าอยู่กิลด์ %s แล้ว ดูรายชื่อสมาชิก ใครออนไลน์อยู่แมพไหน หรือจะย้ายกิลด์ก็ได้ ทำภารกิจกิลด์รายวันกับเพื่อนร่วมกิลด์ แล้วเอาแต้มกิลด์มาแลกของได้ที่นี่" % WorldPlayers.guild_name(mine)
			var choices: Array = [{"label": "ดูกิลด์ / สมัคร", "action": func(): guild_screen.open_roster()}]
			if mine > 0:
				choices.append({"label": "ภารกิจกิลด์ / ร้านแต้ม", "action": func(): guild_screen.open_quests()})
				choices.append({"label": "ไปสงครามกิลด์", "action": func(): guildwar_screen.open_lobby()})
			choices.append({"label": "ลีกกิลด์ / ร้านลับราชันปราสาท" if GuildLeague.hero_champion() else "ลีกกิลด์รายสัปดาห์", "action": func(): guild_screen.open_league()})
			choices.append({"label": "ไว้ก่อน"})
			dialog.say("นายทะเบียนกิลด์", text, choices)
		"hall_door":
			_enter_hall()
		"steward":
			_talk_steward()
		"hall_notice":
			_talk_hall_notice()
		"hall_rest":
			_rest_in_hall()
		"tower":
			tower_screen.open_lobby()
		"raid":
			dialog.say(RaidData.KEEPER, "วิหารอสูรโลหิตเปิดรับปาร์ตี้ %d คนขึ้นไป วันละ %d รอบ (%s) ลงไปสามชั้น ชั้นสุดท้ายคือ%s ให้ผู้พิทักษ์รับการทุบ คนอื่นหลบวงแดงแล้วฆ่าสมุนให้ไว ใครชนะครั้งแรกของวันได้หีบใหญ่!" % [RaidData.MIN_PARTY, RaidData.RUNS_PER_DAY, RaidData.runs_text(), RaidData.BOSS_NAME], [
				{"label": "ดูดันเจี้ยน", "action": func(): raid_screen.open_lobby()}, {"label": "ไว้ก่อน"}])
		"dungeon":
			dialog.say(DungeonData.KEEPER, "สุสานมังกรโบราณรับปาร์ตี้ %d คนพอดี เลเวล %d ขึ้นไป วันละ %d รอบ (%s) ข้างในมี%s กลไกสามอย่าง: ถูกมาร์คให้กระจายตัว ผู้พิทักษ์ล่อบอสรับกรงเล็บ และสลับไปทุบศิลาเมื่อบอสไร้เทียมทาน ใครเคลียร์เร็วที่สุดในสัปดาห์ติดอันดับ เกล็ดมังกรที่ได้เอามาแลกเครื่องรางมังกรกับข้าได้" % [DungeonData.PARTY_SIZE, DungeonData.SHOWN_MIN_LEVEL, DungeonData.RUNS_PER_DAY, DungeonData.runs_text(), DungeonData.BOSS_NAME], [
				{"label": "ดูดันเจี้ยน", "action": func(): dungeon_screen.open_lobby()},
				{"label": "อันดับสัปดาห์", "action": func(): dungeon_screen.open_lobby("ranking")},
				{"label": "แลกเกล็ดมังกร", "action": func(): dungeon_screen.open_lobby("shop")}, {"label": "ไว้ก่อน"}])
		"pet":
			_talk_pet_keeper()
		"maze":
			_talk_maze_keeper()
		"reward":
			dialog.say(RewardShop.KEEPER, "ที่นี่รับแลก%sกับ%s! %sได้จากทุกรอบลีกกิลด์ที่เจ้าลงสนาม (อันดับ %s ต่อรอบ ยึดปราสาท +%d ครองปราสาทตอนจบ +%d) และโบนัสอันดับทุกสิ้นสัปดาห์ ส่วน%sได้จากการช่วยปราบบอสโลก (+%d) และการล่าช่วง EXP x2 หรือเทศกาล (วันละไม่เกิน %d) มีคอสตูม เอฟเฟกต์ท่าเดิน สีชื่อ และหินเสริมพลัง (จำกัดต่อสัปดาห์) ของทุกชิ้นผูกกับตัวละคร ขายหรือส่งต่อไม่ได้นะ ตอนนี้เจ้ามี%s %d และ%s %d" % [
				RewardShop.COIN_NAME, RewardShop.POINT_NAME, RewardShop.COIN_NAME, "/".join(RewardShop.PLACE_COINS.map(func(v): return str(v))), RewardShop.CAPTURE_COINS, RewardShop.HOLD_COINS,
				RewardShop.POINT_NAME, RewardShop.BOSS_EP, RewardShop.KILL_CAP, RewardShop.COIN_NAME, RewardShop.coins(), RewardShop.POINT_NAME, RewardShop.points()], [
				{"label": "เปิดร้านแลกของรางวัล", "action": func(): _open_menu(&"reward")}, {"label": "ไว้ก่อน"}])
		"forge":
			dialog.say("ช่างตีเหล็กหนวดแดง", "ฮ่าๆ มีของดีมาให้ตีไหม? เอาเพชรมาด้วยนะ: เพชรม่วงตี +1 ถึง +6 ติดทุกครั้ง, เพชรชมพูตี +7 ถึง +9 ลุ้นครึ่งต่อครึ่ง, +10 ใช้เพชรม่วง ชมพู ชาออส อย่างละเม็ด ลุ้นครึ่งต่อครึ่ง แล้วขั้นต่อไปเพิ่มอย่างละเม็ดจนถึง +15 (45%% 40%% 35%% 30%% 25%%) พลาดก็เสียแค่เพชร ของไม่พัง! เพชรหาได้จากมอนสเตอร์ทุกด่านเก็บเลเวล ส่วนปีกเลเวล 100 เอามาตีเป็นปีก 100 ดาวได้ ใช้เพชรชาออส 1 เม็ดกับขนนก 1 ขน ลุ้น 30%% (ขนนกหาได้ในด่าน 50 ดาวขึ้นไป ด่านยิ่งลึกยิ่งดรอปง่าย 0.1%%, 0.2%%, 0.3%%, 0.4%%) ส่วนใครไปถึง 250 ดาว เอาแก่นเทพหลอมเซต 1 ชิ้นกับเพชรม่วง ชมพู ชาออส อย่างละ 20 เม็ดมา ข้าผสมชุดเซตประจำอาชีพให้ได้ทุกชิ้น อาวุธ เกราะ หมวก รองเท้า แหวน สร้อย ลุ้นครึ่งต่อครึ่ง (กดปุ่ม ผสมชุดเซต ในเตาตี) (แหวน/สร้อยใช้เกล็ดบัวดารา 5 หรือแหวน/สร้อยชุดประจำอาชีพแทนก็ได้) แล้วชุดดาวของอาชีพเจ้า ข้าก็อัปเกรดขึ้นขั้นถัดไปให้ได้ทุกชิ้น อาวุธ เกราะ หมวก รองเท้า แหวน สร้อย: 50 ดาวเป็น 100 ดาว เป็น 150 ดาว เป็น 200 ดาว แล้วชุดสุริยคราส 200 ดาวเป็นชุดประจำอาชีพ ใช้เพชรม่วง ชมพู ชาออส ครั้งละอย่างละ %s ตามขั้น ลุ้น %d%% ที่ +0 ยิ่งตีบวกไว้สูงยิ่งง่าย +%d ขึ้นไปติดแน่นอน พลาดก็เสียแค่เพชร ของไม่หาย สำเร็จแล้วชิ้นใหม่เริ่ม +0 ต้องตีบวกใหม่ ชิ้นแดงก็ยังแดง (เลือกชิ้นในเตาตี หรือดูในหน้า ผสมชุดเซต)" % ["/".join(GearUpgrade.STEPS.map(func(s): return str(int(s[2].purple)))), int(round(GearUpgrade.BASE * 100.0)), GearUpgrade.SURE_PLUS], [
				{"label": "เปิดเตาตี", "action": func():
					menu.forge_mode = true
					_open_menu(&"inventory")}, {"label": "ไว้ก่อน"}])
		"healer":
			var stats := Game.stats_now()
			Game.profile.hp = stats.max_hp
			Game.profile.mp = stats.max_mp
			VfxKit.heal(zone, zone.hero.global_position)
			AudioManager.play_sfx(&"heal")
			dialog.say("ซิสเตอร์เมตตา", "ขอแสงสว่างคุ้มครองเจ้า... HP และ MP ฟื้นเต็มแล้วจ้ะ ไม่ต้องเสียเงินเลย")
		"guide":
			dialog.say("ครูฝึกใจดี", "• แตะปุ่มดาบใหญ่เพื่อล็อกเป้าและโจมตีอัตโนมัติ\n• อาชีพที่เลือกตอนสร้างตัวละครใช้ท่าแรกได้ตั้งแต่เลเวล 1 พอถึงเลเวล %d ไปหาปรมาจารย์ผู้เปลี่ยนชะตาเพื่อเลื่อนขั้นอาชีพ\n• ท่าใหม่เรียนจากตำรา (ปรมาจารย์สกิลขาย หรือมอนสเตอร์ดรอป) เมื่อเลเวลและค่าพลังถึง เลือกใส่ช่องสกิล %d ช่องและช่องบัฟ %d ช่องได้ที่เมนูสกิล ส่วนดาวสกิลขึ้นเองเมื่อใช้ท่านั้นสู้บ่อยๆ\n• เมนูมุมขวาบนใช้อัปแต้มสถานะ จัดแถบสกิล และสวมใส่ไอเทม\n• เสาวาร์ปคริสตัลสีฟ้า (ในเมืองและทุกแมพ) พาไปแมพที่เลเวลถึงหรือกลับเมืองได้ฟรี\n• อยากมีเพื่อนร่วมทาง เดินเข้าไปหาผู้เล่นคนอื่นในแมพแล้วแตะที่ตัวเขาเพื่อชวนเข้าปาร์ตี้ (ปาร์ตี้ละ %d คนรวมคุณ แบ่ง EXP กัน) ส่วนปุ่มออนไลน์มุมขวาบนบอกว่าใครเล่นอยู่ที่แมพไหน\n• เมืองกว้าง แตะแผนที่เล็กมุมขวาบนเพื่อเปิดแผนที่เมือง เลือกคนที่จะไปหาแล้วกด \"ไปทันที\" ได้ฟรี\n• ออกประตูเมืองทางใต้ สุดถนนประตูเมือง เพื่อไปล่ามอนสเตอร์ในทุ่งหญ้า" % [JobData.TIER_LEVELS[0], ClassData.SLOTS, ClassData.BUFF_SLOTS, Game.PARTY_SIZE])


## The keeper of เขาวงกตหนึ่งในใต้หล้า: the rules, this week's board and the way in.
func _talk_maze_keeper() -> void:
	var t := MazeWar.now()
	var crown := MazeCrown.holder(t)
	var mine := MazeWar.hero_rank(MazeWar.week_of(t), t)
	var text := "เขาวงกตหนึ่งในใต้หล้าเปิดตลอดเวลา ใครเข้าไปก็เป็นศัตรูกันหมด ทั้งผู้เล่นจริงและผู้เล่น AI นับเฉพาะจำนวนคนที่ล้มได้ ตายแล้วเกิดใหม่ที่จุดสุ่มทั่วเขาวงกต มีที่หลบภัย %d แห่ง เข้าไปแล้วไม่มีใครทำร้ายได้ (แต่ก็โจมตีใครไม่ได้) ตัดรอบทุกวันจันทร์ ที่ 1 ได้ยศ %s กับชุด เทพราชันหนึ่งในใต้หล้า ครองหนึ่งสัปดาห์ ต้อง Lv.%d ขึ้นไปนะ" % [MazeLayout.safe_count(), MazeCrown.TITLE_NAME, MazeWar.MIN_LEVEL]
	if not crown.is_empty():
		text += " ตอนนี้%sคือ %s" % [MazeCrown.TITLE_NAME, String(crown.name)]
	if int(mine.rank) > 0:
		text += " ส่วนเจ้าอยู่อันดับ %d ด้วย %d คิล" % [int(mine.rank), int(mine.kills)]
	dialog.say("ผู้เฝ้าเขาวงกต", text, [
		{"label": "เข้าเขาวงกต", "action": func(): go(MazeWar.ID, false, true)},
		{"label": "ดูตารางอันดับ", "action": func(): _open_menu(MazeBoardView.TAB_ID)},
		{"label": "ไว้ก่อน"}])


## The guild hall (GuildHallData): a member goes into its own guild's hall; anyone else is
## told, in the door's words, who the hall is for.
func _enter_hall() -> void:
	var g := Game.guild()
	var id := GuildHallData.id_of(g) if g > 0 else GuildHallData.id_of(WorldPlayers.ALPHA)
	var problem := GuildHallData.enter_problem(id)
	if problem != "":
		if dialog.is_open:
			dialog.close()
		dialog.say("ประตูโถงกิลด์", problem)
		return
	if zone != null and zone.is_hall and zone.zone_id == id:
		Game.say("เจ้าอยู่ในโถงกิลด์อยู่แล้ว", &"info")
		return
	go(id, false, true)


## The steward (พ่อบ้านกิลด์): the blessing, the next war and registration for it.
func _talk_steward() -> void:
	var g := Game.guild()
	var t := WorldPresence.clock()
	var text := "%s\n\n%s" % [GuildHallData.buff_text(g, t), GuildHallData.war_text(t)]
	var next := GuildLeague.next_slot(t)
	var choices: Array = []
	if GuildLeague.registered(next):
		choices.append({"label": "ยกเลิกสมัคร%s" % GuildLeague.round_name(next), "action": func():
			var result := GuildLeague.unregister()
			Game.say("ยกเลิกการสมัคร%s แล้ว" % GuildLeague.round_name(next) if result == "ok" else result, &"info" if result == "ok" else &"warning")})
	else:
		choices.append({"label": "สมัคร%s" % GuildLeague.round_name(next), "action": func():
			var result := GuildLeague.register()
			if result == "ok":
				AudioManager.play_ui(&"ui_open")
				Game.say("สมัครสงครามกิลด์%s แล้ว — เริ่มเมื่อไหร่จะแจ้งเตือน" % GuildLeague.round_name(next), &"success")
			else:
				Game.say(result, &"warning")})
	choices.append({"label": "ไปสงครามกิลด์", "action": func(): guildwar_screen.open_lobby()})
	choices.append({"label": "ลีกกิลด์", "action": func(): guild_screen.open_league()})
	choices.append({"label": "ไว้ก่อน"})
	dialog.say(GuildHallData.STEWARD, text, choices)


## The hall's notice board: the leader's message; the hero writes it when it leads.
func _talk_hall_notice() -> void:
	var g := Game.guild()
	var t := WorldPresence.clock()
	var notice := GuildHallData.notice(g, t)
	var text := "%s\n\n— %s, หัวหน้ากิลด์ %s" % [String(notice.text), String(notice.by), WorldPlayers.guild_name(g)]
	var choices: Array = []
	if bool(notice.mine):
		choices.append({"label": "เขียนประกาศ", "action": _write_hall_notice})
	choices.append({"label": "ปิด"})
	dialog.say("กระดานประกาศกิลด์", text, choices)


var _notice_box: CanvasLayer


## A typing bar for the leader's notice (GuildHallData.set_notice).
func _write_hall_notice() -> void:
	if is_instance_valid(_notice_box):
		_notice_box.queue_free()
	_notice_box = CanvasLayer.new()
	_notice_box.layer = 70
	add_child(_notice_box)
	var panel := UIUtil.panel(&"GlassPanel")
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.offset_left = -340
	panel.offset_right = 340
	panel.offset_top = 16
	_notice_box.add_child(panel)
	var column := UIUtil.vbox(8)
	panel.add_child(column)
	column.add_child(UIUtil.label("ประกาศถึงสมาชิกกิลด์ %s (ไม่เกิน %d ตัวอักษร)" % [WorldPlayers.guild_name(Game.guild()), GuildHallData.NOTICE_MAX], &"BoldLabel"))
	var row := UIUtil.hbox(8)
	column.add_child(row)
	var edit := LineEdit.new()
	edit.name = "NoticeText"
	edit.placeholder_text = "เช่น นัดรวมพลรอบ 20:30 คืนนี้"
	edit.max_length = GuildHallData.NOTICE_MAX
	edit.text = String(Game.profile.get(GuildHallData.NOTICE_KEY, ""))
	edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	edit.custom_minimum_size = Vector2(0, 52)
	row.add_child(edit)
	var save := UIUtil.button("บันทึก", &"PrimaryButton", Vector2(120, 52))
	row.add_child(save)
	var shut := UIUtil.button("ยกเลิก", &"", Vector2(100, 52))
	row.add_child(shut)
	var finish := func(text: String, write: bool):
		if is_instance_valid(_notice_box):
			_notice_box.queue_free()
		_notice_box = null
		if not write:
			return
		var result := GuildHallData.set_notice(text)
		if result == "ok":
			AudioManager.play_ui(&"ui_open")
			Game.say("ติดประกาศบนกระดานกิลด์แล้ว", &"success")
		else:
			Game.say(result, &"warning")
	save.pressed.connect(func(): finish.call(edit.text, true))
	edit.text_submitted.connect(func(t: String): finish.call(t, true))
	shut.pressed.connect(func(): finish.call("", false))
	edit.grab_focus()


## The rest area: HP and MP back, and the hall's blessing (once per half hour).
func _rest_in_hall() -> void:
	var g := Game.guild()
	var t := WorldPresence.clock()
	var stats := Game.stats_now()
	Game.profile.hp = stats.max_hp
	Game.profile.mp = stats.max_mp
	var result := GuildHallData.grant(t)
	if result == "ok":
		if zone != null and zone.hero != null:
			VfxKit.heal(zone, zone.hero.global_position, GuildLeague.CROWN_COLOR)
			zone.hero.refresh_stats()
		AudioManager.play_sfx(&"heal")
		dialog.say("ลานพักกิลด์", "นั่งพักสักครู่... HP และ MP ฟื้นเต็ม และได้รับ%s %s นาน %d นาที ขอให้ล่าโชคดี!" % [
			GuildHallData.BUFF_NAME, GuildHallData.tier_text(GuildHallData.tier(t)), GuildHallData.BUFF_TIME / 60])
	else:
		dialog.say("ลานพักกิลด์", "HP และ MP ฟื้นเต็มแล้ว แต่%s" % result)


## The pet keeper: before a pet is chosen it offers the three; afterwards it talks about
## the hero's own pet (its level, skills unlocked and the next one).
func _talk_pet_keeper() -> void:
	var mine := Game.pet_id()
	if mine == "":
		dialog.say(PetScreen.KEEPER, "สัตว์เลี้ยงในคอกนี้พร้อมออกผจญภัยกับเจ้าแล้ว! เลือกได้ 1 ตัวจาก 3 ธาตุ: คาอิจูเร็กซ์ (ไฟ) สายบุก, โกเลมน้ำแข็ง (น้ำ) สายฮีล, ดรูอิดป่า (ดิน) สายแทงค์ มันจะเดินตามเจ้าทุกแมพและสู้เองอัตโนมัติ เก่งขึ้นตามเลเวลของเจ้า มีสกิล 8 อย่างปลดล็อกที่เลเวล 1, 10, 20, 35, 50, 65, 80, 100 แต่จำไว้นะ เลือกแล้วเปลี่ยนไม่ได้! (เควสต์ %s: เลือกแล้วรับ %d เหรียญกับยาอีกนิดหน่อย)" % [PetData.QUEST_NAME, PetData.QUEST_GOLD], [
			{"label": "ดูสัตว์เลี้ยง", "action": func(): pet_screen.open_screen()}, {"label": "ไว้ก่อน"}])
		return
	var pet := PetData.get_pet(mine)
	var level := int(Game.profile.level)
	var have := PetData.unlocked(mine, level).size()
	var next := ""
	if have < PetData.UNLOCK_LEVELS.size():
		next = " สกิลถัดไป %s ปลดล็อกที่เลเวล %d" % [String(pet.skills[have].name), PetData.unlock_level(have)]
	var stage := PetData.stage_for(level, PetData.profile_stars(Game.profile))
	var form := " อยู่ใน%s" % PetData.form_name(stage)
	if stage + 1 < PetData.STAGE_NAMES.size():
		form += " (%sเมื่อเจ้าถึง %s)" % [PetData.form_name(stage + 1), PetData.form_requirement(stage + 1)]
	else:
		form += " ร่างสูงสุดแล้ว เปล่งรัศมีดั่งเทพเลยทีเดียว!"
	dialog.say(PetScreen.KEEPER, "%s (%s) ของเจ้าแข็งแรงดี!%s ตอนนี้ Lv.%d เท่าเจ้า ใช้สกิลได้ %d/8 อย่าง%s ดูแลกันดีๆ นะ" % [String(pet.name), String(pet.element_name), form, level, have, next], [
		{"label": "ดูข้อมูลสัตว์เลี้ยง", "action": func(): pet_screen.open_screen()}, {"label": "ไว้ก่อน"}])


## The pet was chosen at the keeper: it comes out at once and walks with the hero.
func _on_pet_chosen(id: String) -> void:
	var pet := PetData.get_pet(id)
	Game.say("%s จะเดินตามคุณทุกแมพและช่วยสู้อัตโนมัติ" % String(pet.name), &"success")
	if zone != null and is_instance_valid(zone.hero):
		var fresh := zone.spawn_pet()
		if fresh:
			VfxKit.level_up(zone, fresh.global_position)


func _talk_daily() -> void:
	var speaker := "กระดานเควสต์รายวัน"
	var paid := Game.daily_claim_all()
	var lines: PackedStringArray = []
	for entry in Game.daily().quests:
		var template := Game.daily_template(entry.id)
		var target := Game.daily_target(entry)
		var mark := "[เสร็จ]" if entry.claimed else ("[รับ]" if int(entry.progress) >= target else "[ ]")
		lines.append("%s %s — %s (%s/%s)" % [mark, template.name, String(template.desc).replace("%d", PlayerStall.thousands(target)), PlayerStall.thousands(int(entry.progress)), PlayerStall.thousands(target)])
	var streak := Game.daily_streak()
	if streak > 0:
		lines.append("ติดต่อกัน %d วัน (โบนัสรางวัล +%d%%)  ทำครบทั้ง 3 งานรับหีบรางวัลพิเศษ" % [streak, int(minf(float(streak) - 1.0, 6.0) * 10.0)])
	var text := "\n".join(lines)
	if paid > 0:
		AudioManager.play_sfx(&"quest_complete")
		text = "รับรางวัลแล้ว %d งาน!\n\n%s" % [paid, text]
		Game.save()
	dialog.say(speaker, text)


func _talk_job() -> void:
	var speaker := "ปรมาจารย์ผู้เปลี่ยนชะตา"
	# An old Vagabond save picks its class on load (_pick_class); it never gets here as one.
	if Game.class_id() == ClassData.LEGACY:
		dialog.say(speaker, "เจ้ายังไม่ได้เลือกอาชีพ กลับไปหน้าเลือกตัวละครแล้วเข้าเกมใหม่ จะได้เลือกอาชีพที่ใจเจ้าเรียกหา")
		return
	if Game.adv() >= JobData.ASCEND_ADV:
		dialog.say(speaker, "ข้าน้อยขอคารวะ \"%s\" — %s ท่านผ่าน%sแล้ว แม้แต่เทพเจ้ายังต้องก้มหัวให้ท่าน!" % [Game.class_data().name, Game.class_data().title, AscensionData.TITLE])
		return
	if Game.adv() >= JobData.GOD_ADV:
		dialog.say(speaker, "ข้าน้อยขอคารวะ \"%s\" — %s ท่านก้าวพ้นขั้นตำนานสู่ความเป็นเทพแล้ว ไม่มีสิ่งใดที่ข้าจะสอนได้อีก! แต่เหนือเทพยังมี%s (ดาว %d) — ถาม%sข้างข้าดู" % [Game.class_data().name, Game.class_data().title, AscensionData.TITLE, JobData.ASCEND_STARS, AscensionData.SAGE])
		return
	_show_advance()


func _show_advance() -> void:
	var speaker := "ปรมาจารย์ผู้เปลี่ยนชะตา"
	var info := Game.next_step()
	var need := Game.next_step_level()
	if int(Game.profile.level) < need:
		dialog.say(speaker, "ขั้นต่อไปของเจ้าคือ \"%s\" ฝึกฝนจนถึงเลเวล %d แล้วมาหาข้า จะได้พลังที่เพิ่มขึ้นและเรียนท่าชุดใหม่ได้" % [info.name, need])
		return
	var stars := Game.next_step_stars()
	if int(Game.paragon().level) < stars:
		dialog.say(speaker, "เจ้าคือตำนานแล้ว แต่ยังมีอีกขั้นที่เหนือกว่า... \"%s\" — %s\nสะสมดาวจนถึงดาว %d (ตอนนี้ดาว %d) แล้วกลับมาหาข้า จะได้ค่าสถานะเพิ่มอีกมหาศาล: %s  %s" % [info.name, info.title, stars, int(Game.paragon().level), JobData.attr_text(info.attrs), JobData.bonus_text(info.bonus)])
		return
	var lines: PackedStringArray = ["พร้อมเปลี่ยนอาชีพแล้ว! \"%s\" — %s" % [info.name, info.title], info.desc]
	lines.append("ค่าสถานะเพิ่มทันที: %s  (พลังโจมตี/ป้องกัน/HP เพิ่มตามสาย)" % JobData.attr_text(info.attrs))
	if bool(info.get("god", false)):
		lines.append("โบนัสเปลี่ยนอาชีพขั้นเทพเจ้า: %s" % JobData.bonus_text(info.bonus))
	lines.append("ค่าเปลี่ยนอาชีพ %d เหรียญ (ท่าใหม่ของขั้นนี้เรียนจากตำราที่ปรมาจารย์สกิล)" % Game.next_step_cost())
	dialog.say(speaker, "\n".join(lines), [{"label": "เปลี่ยนอาชีพ", "action": func(): _confirm_advance()}, {"label": "ไว้ก่อน"}])


func _confirm_advance() -> void:
	if int(Game.profile.gold) < Game.next_step_cost():
		dialog.say("ปรมาจารย์ผู้เปลี่ยนชะตา", "เหรียญไม่พอนะ ต้องใช้ %d เหรียญ ไปล่ามอนสเตอร์มาก่อนแล้วกลับมาใหม่" % Game.next_step_cost())
		return
	if not Game.advance():
		return
	VfxKit.level_up(zone, zone.hero.global_position)
	AudioManager.play_sfx(&"quest_complete")
	if Game.is_god():
		Game.say("ก้าวสู่ความเป็นเทพ! \"%s\" — %s พลังทุกด้านพุ่งสูงขึ้น" % [Game.class_data().name, Game.class_data().title], &"success")
	else:
		Game.say("เปลี่ยนอาชีพแล้ว! พลังและค่าสถานะเพิ่มขึ้น เรียนท่าชุดใหม่ได้จากตำราที่ปรมาจารย์สกิล", &"success")
	Game.save()


## " (เข้าได้เมื่อถึงเลเวล 7)" when the quest's map does not let the hero in yet: the elder
## gives the first quest of a map a level early.
func _not_yet_open(quest: Dictionary) -> String:
	var zone_id := StringName(quest.zone)
	if ZoneData.access_reason(zone_id, int(Game.profile.level), int(Game.paragon().level)) == "":
		return ""
	var level := int(ZoneData.get_zone(zone_id).get("level", [1, 1])[0])
	return " (เข้าได้เมื่อถึงเลเวล %d)" % level if int(Game.profile.level) < level else ""


## What a quest gives besides EXP and gold (_reward_quest): " • ยาเลือดเล็ก ×5 • อาวุธหายาก Lv.8".
func _quest_things(quest: Dictionary) -> String:
	var out := ""
	for entry in quest.items:
		out += " • %s ×%d" % [ItemData.name_of(ItemData.potion(String(entry[0]), 1)), int(entry[1])]
	if quest.has("gear"):
		out += " • อาวุธ%s Lv.%d" % [ItemData.RARITY_NAMES[int(quest.gear[1])], int(quest.gear[0])]
	if quest.has("star_gear"):
		out += " • อุปกรณ์ %d ดาว 1 ชิ้น" % int(quest.star_gear)
	return out


func _talk_elder() -> void:
	var quest_id := QuestData.current_quest()
	if quest_id == "":
		dialog.say("ผู้ใหญ่บ้านโชคดี", "เจ้าคือวีรบุรุษของมิสต์วูดอย่างแท้จริง! ตอนนี้ไม่มีเควสต์ใหม่แล้ว แต่เจ้าจะล่ามอนสเตอร์ต่อก็ได้นะ")
		return
	var quest := QuestData.get_quest(quest_id)
	var status := Game.quest_status(quest_id)
	var name_text := "ผู้ใหญ่บ้านโชคดี"
	match status:
		"new":
			var problem := QuestData.unlock_problem(quest)
			if problem != "":
				dialog.say(name_text, problem)
				return
			dialog.say(name_text, "เควสต์: %s\n%s\nเป้าหมาย: ปราบ%s %d ตัว ที่%s%s\nรางวัล: EXP %s • เหรียญ %s%s" % [quest.name, quest.desc,
				MonsterData.get_monster(StringName(quest.target)).name, int(quest.count), ZoneData.get_zone(StringName(quest.zone)).name, _not_yet_open(quest),
				PlayerStall.thousands(int(quest.exp)), PlayerStall.thousands(int(quest.gold)), _quest_things(quest)], [
				{"label": "รับเควสต์", "action": func():
					Game.set_quest(quest_id, "active", 0)
					Game.say("รับเควสต์: %s" % quest.name, &"success")}, {"label": "ไว้ก่อน"}])
		"active":
			var progress := int(Game.quest_state(quest_id).get("progress", 0))
			dialog.say(name_text, "ยังไม่เสร็จนะ... %s %d/%d ตัว ที่%s%s สู้ๆ!" % [MonsterData.get_monster(StringName(quest.target)).name, progress, int(quest.count),
				ZoneData.get_zone(StringName(quest.zone)).name, _not_yet_open(quest)])
		"ready":
			dialog.say(name_text, "เยี่ยมมาก! เจ้าทำได้จริงๆ นี่คือรางวัลสำหรับ \"%s\"" % quest.name, [
				{"label": "รับรางวัล", "action": func(): _reward_quest(quest_id)}])


## Pays a finished quest; what a full bag cannot take goes to the storage (give_or_store).
func _reward_quest(quest_id: String) -> void:
	var quest := QuestData.get_quest(quest_id)
	Game.set_quest(quest_id, "done")
	Game.add_exp(int(quest.exp))
	Game.add_gold(int(quest.gold))
	for entry in quest.items:
		Game.give_or_store(ItemData.potion(String(entry[0]), int(entry[1])))
	if quest.has("gear"):
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var item := ItemData.generate(int(quest.gear[0]), Game.class_id(), rng, int(quest.gear[1]), "weapon")
		if Game.give_or_store(item):
			Game.say("ได้รับ %s!" % ItemData.name_of(item), &"success")
	if quest.has("star_gear"):
		var rng := RandomNumberGenerator.new()
		rng.randomize()
		var piece := StarProgression.random_item(Game.class_id(), int(quest.star_gear), rng)
		if Game.give_or_store(piece):
			Game.say("ได้รับ %s!" % ItemData.name_of(piece), &"success")
	AudioManager.play_sfx(&"quest_complete")
	Game.say("เควสต์สำเร็จ! EXP +%s เหรียญ +%s" % [PlayerStall.thousands(int(quest.exp)), PlayerStall.thousands(int(quest.gold))], &"success")
	Game.save()
