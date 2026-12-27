class_name HUD
extends CanvasLayer
## Always-on screen UI (landscape, touch first):
##   left            joystick
##   bottom          eight skills in one row, big Attack button at the right
##   above skills    HP potion, MP potion, auto, target and the raven in one row
##   top left        hero panel, self / ally buffs, companions
##   top centre      target or boss health
##   top right       gold, zone name, menu
## All state is read from [Game] and the hero every frame.

signal menu_requested(tab: StringName)
## The online count was tapped: open the game registry.
signal registry_requested()
## The friends chip was tapped (FriendsScreen).
signal friends_requested()
## The chat chip: type a line to the world chat (AiChat).
signal chat_requested()
## A tap on the 3D world that did not turn the camera (Zone.player_at picks who is there).
signal world_tapped(position: Vector2)
signal interact_pressed()
## The minimap tapped in the town: the town map (TownMapScreen).
signal town_map_requested()
## A real party member's card was tapped (Online): their id.
signal online_member_tapped(id: String)
## The maze's live board was tapped: the full board (the game menu's MazeBoardView tab).
signal maze_board_requested()

## One bottom row leaves the joystick's touch circle clear on the left.
const SKILL_SPACING := 82.0
## The skill row's centre from the bottom: its lower edge lines up with the attack button's.
const SKILL_ROW_Y := -54.0
const ATTACK_RADIUS := 62.0
## The party cards' width and their kick button's size (compact: one name line and the HP).
const PARTY_CARD_WIDTH := 236.0
const KICK_SIZE := 24.0
const WIDE_TAP := preload("res://ui/components/wide_tap.gd")
## How far around the small round cross and "ตาม" of a party card a thumb still hits them
## (left, top, right, bottom): the card's height, the gap to the neighbour, the free edge.
const KICK_REACH := Vector4(3, 8, 14, 8)
const FOLLOW_REACH := Vector4(8, 8, 2, 8)
## The wing / mount chips' height and the "on" (riding) colour.
const CHIP_HEIGHT := 38.0
const CHIP_ON := Color(0.78, 0.47, 0.08, 0.95)
## Room the world chat leaves before the first skill slot's centre.
const SKILL_SLOT_CLEAR := 44.0
## The chat's gap past the joystick's resting ring (a thumb on the stick's edge must not
## land on the chat).
const CHAT_STICK_GAP := 40.0
## The potion / auto / target / raven row's gap above the skill medallions.
const UTILITY_ROW_GAP := 10.0
## Between the centres of the utility row's 56 px buttons.
const UTILITY_SPACING := 66.0
## The three buff slots over skills 1-3, in the utility row.
const BUFF_RADIUS := 30.0
## The target / boss bar: at most this wide, centred between the hero panel and the
## gold / menu row, never under either.
const TOP_CENTER_MAX := 500.0
const TOP_CENTER_GAP := 12.0
## How much of the notch side's inset the hero panel and buffs keep: they are above the
## notch (it sits in the middle of the edge), and this much (what the far side gets)
## keeps them clear of the screen's rounded corner.
const LEFT_TOP_KEEP := 0.35
## The skill slots' radius (smaller medallions leave the world chat room).
const SKILL_RADIUS := 32.0
## The world chat shrinks (never below this) so the party cards above it stay clear.
const CHAT_MIN_HEIGHT := 120.0
## The gap the world chat keeps under the last party card (or wing chips).
const CHAT_CARD_GAP := 8.0
## The last skill slot's centre from the frame's right edge (clear of the attack button).
const SKILL_ROW_RIGHT := -194.0
## The tracker and the world-event chip under the minimap: their top and right edge
## (lined up with the minimap's right edge: the action buttons sit above the skill row)
## and the gap the chip keeps under the tracker's lines.
const TRACKER_TOP := 252.0
const TRACKER_RIGHT := -6.0
const EVENT_CHIP_GAP := 6.0
## What the raven mode button announces for each mode (DarkRaven.Mode).
const RAVEN_MODE_TIPS := ["โจมตีเดี่ยว จิกเป้าหมายของเราแรงขึ้น", "โจมตีหมู่ จิกทีละกลุ่มรอบเป้าหมาย", "ออโต้ เลือกเหยื่อเองและจิกเป็นกลุ่มเมื่อศัตรูรวมตัว"]

var hero: Hero
var zone: Zone
var joystick: VirtualJoystick
var camera_area: TouchCameraArea
var attack_button: TouchButton
var skill_slots: Array[SkillSlot] = []
var hp_potion: TouchButton
var mp_potion: TouchButton
var target_button: TouchButton
var auto_button: TouchButton
## The Dark Lord's raven: attack on its own / come back to the arm.
var raven_button: TouchButton
## How the raven hunts: single (เดี่ยว), group (หมู่) or auto (ออโต้); tap to cycle.
var raven_mode_button: TouchButton
var interact_button: TouchButton
## The guild war's team-buff button (บัฟทีม): the hero's war party casts its buffs now
## (GuildWarMatch.team_buff); greyed with the seconds left while it rests.
var team_buff_button: TouchButton
var _team_buff_tap := -1000000
## The rally button (รวมพล): shown while an AI Dark Lord is in the hero's party (a
## companion, or a war mate in the hero's war party); a press makes it cast Summon now,
## pulling the party to the hero, wherever the hero is.
var rally_button: TouchButton
var _rally_tap := -1000000
var _rally_check := -1000000

var _root: Control
var _frame: Control
var _controls: Array[Control] = []
var _name_label: Label
var _level_label: Label
var _star_row: HBoxContainer
var _hp_bar: ProgressBar
var _hp_label: Label
var _mp_bar: ProgressBar
var _mp_label: Label
var _exp_bar: ProgressBar
var _portrait: HeroPortrait
var _badge_panel: PanelContainer
var _target_panel: PanelContainer
var _boss_panel: PanelContainer
## The guild war's 10-minute call (GuildLeague.call_text) at the top centre of the screen.
var _call_panel: PanelContainer
var _call_title: Label
var _call_sub: Label
## How far the call pushes the target / boss bars down while it shows.
var _call_drop := 0.0
var _timers: TimerBars
var _tracker: Label
## The zone / countdown banner's top (logical px) when no guild war board is up.
const BANNER_TOP := 174.0
var _tracker_timer := 0.0
## World event chip under the tracker (WorldEvents.describe), refreshed once a second
## and placed by _place_event_chip under however many tracker lines there are.
var _event_chip: PanelContainer
var _event_label: Label
## The events with a page: [id, chip text (t), colour, menu page]. Their line in the event
## box is a button that opens the page; it shows only while the event runs.
var EVENT_BUTTONS := [
	[&"hunt", DragonHunt.chip_text, DragonHunt.COLOR, &"hunt"],
	[&"weekly", WeeklyCollect.chip_text, WeeklyCollect.COLOR, &"weekly"],
	[&"xmas", Christmas.chip_text, Christmas.COLOR, &"reward"],
]
var _event_buttons := {}
var _event_in := 0.0
var _boss_name: Label
var _boss_bar: ProgressBar
var _target_name: Label
var _target_bar: ProgressBar
var _target_hp: Label
var _gold_label: Label
var _online_label: Label
var _friends_label: Label
var _friends_dot: Label
var world_chat: WorldChat
var _online_in := 0.0
var _zone_label: Label
var _banner: Label
## Server-wide announcements (Announcer): a strip under the top bars, above the toasts.
var announce: AnnounceBanner
## The weekly rare collection's drop pop-up (WeeklyDropPopup) and its top (share of the height).
var weekly_popup: WeeklyDropPopup
const WEEKLY_POPUP_TOP := 0.6
const ANNOUNCE_TOP := 80.0
const ANNOUNCE_WIDTH := 760.0
var _death_panel: ColorRect
var _death_title: Label
var _death_sub: Label
var _combat_controls: Array[Control] = []
var _badge_class: StringName = &""
var _gw_hud: GuildWarHud
## เขาวงกตหนึ่งในใต้หล้า's live board (MazeHud), while the hero is in the maze.
var maze_hud: MazeHud
## The nine-tailed fox's strip and board (FoxRaidPanel), in its map only.
var fox_panel: FoxRaidPanel
var _party_cards: Array[Dictionary] = []
## The pet's chip above the party cards (PetData / Pet): element badge, name and level,
## its health, or the seconds until it comes back. Hidden without a pet in this zone.
var _pet_card: PanelContainer
var _pet_badge: PanelContainer
var _pet_letter: Label
var _pet_title: Label
var _pet_bar: ProgressBar
var _pet_key := ""
## "ปาร์ตี้ของคุณ" above the cards in a guild war (the cards then show the war party).
var _party_head: Label
## The wing pose chip (fly / stand / fold, a tap moves on) under the party cards, while wings are worn.
var _wing_row: HBoxContainer
var _wing_chips: Array[PanelContainer] = []
var _wing_shown := -1
## The row holding the wing chip and the mount chip.
var _gear_row: HBoxContainer
## The mount chip ("ขี่" / "ลง") beside the wing chip, shown while a mount is owned.
var _mount_row: HBoxContainer
var _mount_chip: PanelContainer
var _mount_shown := -1
var minimap: Minimap
## Over the minimap in the town only (elsewhere a finger there turns the camera).
var _map_button: Button
## The chat / online / gold / menu row at the top right.
var _top_row: HBoxContainer
## The left column under the hero panel: buffs, party cards, wing chips.
var _status_column: VBoxContainer
## The party cards and gear chips inside the left column, indented clear of a notch.
var _party_indent: MarginContainer
## The world chat's height right now (WorldChat.HEIGHT, less when the party column is long).
var _chat_height := WorldChat.HEIGHT


var _save_label: Label
## The red dot on the menu button (DailyPass.claimable).
var pass_dot: Label


func _ready() -> void:
	layer = 10
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	camera_area = TouchCameraArea.new()
	camera_area.anchor_left = 0.0
	camera_area.anchor_right = 1.0
	camera_area.anchor_bottom = 1.0
	camera_area.tapped.connect(func(at: Vector2): world_tapped.emit(at))
	_root.add_child(camera_area)
	joystick = VirtualJoystick.new()
	joystick.anchor_top = 0.3
	joystick.anchor_right = 0.32
	joystick.anchor_bottom = 1.0
	_root.add_child(joystick)
	var safe := SafeAreaContainer.new()
	_root.add_child(safe)
	_frame = Control.new()
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(_frame)
	_build_status(_frame)
	_build_top_right(_frame)
	_build_action_buttons(_frame)
	_build_banner(_frame)
	_build_announce(_frame)
	_build_weekly_popup(_frame)
	_build_world_chat(_frame)
	_frame.resized.connect(_layout_actions)
	_layout_actions()
	_build_death_overlay()
	_controls = [joystick, camera_area, attack_button, hp_potion, mp_potion, target_button, auto_button, interact_button]
	_controls.append_array(skill_slots)
	_combat_controls = [attack_button, hp_potion, mp_potion, target_button, auto_button]
	_combat_controls.append_array(skill_slots)
	Game.gold_changed.connect(func(_g): _refresh_gold())
	# Equipment can change while the menu pauses gameplay. The portrait's
	# one-shot capture also runs safely during that pause.
	Game.inventory_changed.connect(_refresh_portrait)
	# The costume slot (RewardShop) dresses the portrait too.
	Game.cosmetics_changed.connect(_refresh_portrait)
	_save_label = UIUtil.label("บันทึกอัตโนมัติ", &"SmallLabel")
	_save_label.modulate.a = 0.0
	_save_label.anchor_left = 1.0
	_save_label.anchor_right = 1.0
	_save_label.offset_left = -270.0
	_save_label.offset_right = -140.0
	_save_label.offset_top = 70.0
	_save_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.add_child(_save_label)
	Game.autosaved.connect(_flash_saved)
	Game.toast.connect(func(text: String, _k: StringName): pass)
	_refresh_gold()


func _flash_saved() -> void:
	var tw := create_tween()
	tw.tween_property(_save_label, "modulate:a", 0.85, 0.2)
	tw.tween_interval(1.2)
	tw.tween_property(_save_label, "modulate:a", 0.0, 0.6)


func bind(p_zone: Zone) -> void:
	zone = p_zone
	hero = zone.hero
	# Show the new zone's status on the next frame, without carrying the old
	# hero's timer phase or a partially elapsed HUD refresh across travel.
	_refresh_in = 0.0
	_timer_elapsed = 0.0
	minimap.zone = zone
	minimap.visible = true
	_map_button.visible = zone.is_town
	# One link to the current hero (bind runs for every zone), and a thumb that is
	# still on the stick keeps steering the new hero straight away.
	if _stick_link.is_valid() and joystick.input_changed.is_connected(_stick_link):
		joystick.input_changed.disconnect(_stick_link)
	_stick_link = func(v: Vector2):
		if hero and is_instance_valid(hero):
			hero.move_input = v
	joystick.input_changed.connect(_stick_link)
	hero.move_input = joystick.output
	camera_area.drag.connect(zone.camera_rig.rotate_by_pixels)
	camera_area.pinch.connect(zone.camera_rig.zoom)
	hero.message.connect(func(text: String): Game.say(text, &"warning"))
	zone.interact_changed.connect(_on_interact_changed)
	hero.target_changed.connect(func(_t): _refresh_target())
	var town := zone.is_town
	for control in _combat_controls:
		control.visible = not town
	for slot in skill_slots:
		slot.visible = not town
	_zone_label.text = String(zone.data.name)
	# The loading picture has just named it; a new hero's first words come alone (Tutorial).
	if not Tutorial.leading():
		show_banner(String(zone.data.name))
	_target_panel.visible = false
	_death_panel.visible = false
	_death_title.text = "คุณพ่ายแพ้…"
	_death_sub.text = "กำลังกลับหมู่บ้านเพื่อพักฟื้น"
	_on_interact_changed("")
	if _gw_hud != null:
		_gw_hud.queue_free()
		_gw_hud = null
	if zone.gw_match != null:
		_gw_hud = GuildWarHud.new()
		_frame.add_child(_gw_hud)
		_gw_hud.bind(zone.gw_match)
		zone.gw_match.hero_down.connect(func(_s: float): show_death(true, "คุณล้มลง!", "รอเกิดใหม่ที่ฐาน"))
		zone.gw_match.hero_back.connect(func(): show_death(false))
	if maze_hud != null:
		maze_hud.queue_free()
		maze_hud = null
	if fox_panel != null:
		fox_panel.queue_free()
		fox_panel = null
	if FoxRaid.of(zone) != null:
		fox_panel = FoxRaidPanel.new()
		fox_panel.name = "FoxRaidPanel"
		_frame.add_child(fox_panel)
		fox_panel.bind(FoxRaid.of(zone))
	if zone.maze_match != null:
		maze_hud = MazeHud.new()
		maze_hud.name = "MazeHud"
		_frame.add_child(maze_hud)
		maze_hud.bind(zone.maze_match)
		maze_hud.board_requested.connect(func(): maze_board_requested.emit())
		zone.maze_match.hero_down.connect(func(_s: float): show_death(true, "คุณล้มลง!", "เกิดใหม่ที่จุดสุ่มในเขาวงกต"))
		zone.maze_match.hero_back.connect(func(): show_death(false))


func set_controls_visible(value: bool) -> void:
	for c in _controls:
		if c == interact_button:
			continue
		var in_town := zone != null and zone.is_town
		c.visible = value and not (in_town and c in _combat_controls)
	team_buff_button.visible = value and _war() != null and not (zone != null and zone.is_town)
	if not value:
		joystick.output = Vector2.ZERO
		if hero:
			hero.move_input = Vector2.ZERO


func show_banner(text: String) -> void:
	_banner.text = text
	_banner.offset_top = BANNER_TOP
	_place_banner()
	_banner.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_banner, "modulate:a", 1.0, 0.4)
	tween.tween_interval(1.6)
	tween.tween_property(_banner, "modulate:a", 0.0, 0.6)


## Under the guild war's board and the toasts: they come with most banners (a level gained,
## an advancement) and would cover it. It only ever moves down while it shows.
func _place_banner() -> void:
	var top := maxf(_banner.offset_top, maxf(GuildWarHud.top_band, ToastLayer.lane_bottom) + 8.0)
	_banner.offset_top = top
	_banner.offset_bottom = top + 70.0


func show_death(visible_flag: bool, title := "คุณพ่ายแพ้…", sub := "กำลังกลับหมู่บ้านเพื่อพักฟื้น") -> void:
	_death_title.text = title
	_death_sub.text = sub
	_death_panel.visible = visible_flag
	if visible_flag:
		_death_panel.modulate.a = 0.0
		create_tween().tween_property(_death_panel, "modulate:a", 1.0, 0.6)


## The count on the death screen while it is up.
func death_word(sub: String) -> void:
	_death_sub.text = sub


var _refresh_in := 0.0
var _timer_elapsed := 0.0
var _stick_link := Callable()


func _process(delta: float) -> void:
	if hero == null or not is_instance_valid(hero) or Game.profile.is_empty():
		return
	# Status snapshots and timer chips share the 20 Hz HUD refresh. Building the
	# buff/summon dictionaries and redrawing their text every rendered frame is
	# unnecessary during combat. Accumulate real elapsed time so warning pulses
	# keep their speed when the render rate changes.
	_timer_elapsed += delta
	if _banner.modulate.a > 0.0:
		_place_banner()
	_online_in -= delta
	if _online_in <= 0.0:
		_online_in = 5.0
		update_online()
	_refresh_in -= delta
	if _refresh_in <= 0.000001:
		# Preserve the remainder, avoiding refresh-rate drift at 60/120 Hz. After
		# a long frame, one snapshot is enough; skip missed work rather than loop.
		_refresh_in = maxf(_refresh_in + 0.05, 0.0)
		_refresh()
		_update_timers(_timer_elapsed)
		_timer_elapsed = 0.0
		_place_left_column()
		_fit_chat()
	_update_tracker(delta)
	_event_in -= delta
	if _event_in <= 0.0:
		_event_in = 1.0
		var t := WorldPresence.clock()
		announce.hold = _war() != null or Tutorial.leading() or ToastLayer.hint_up()
		Announcer.tick(t)
		_update_event_box(t)


## The round told as called (GuildLeague.call_slot): once per round a session.
static var _called := -1


## The war's call (GuildLeague.CALL_AHEAD before a round): told once, a toast and the
## world chat, so whoever sees it can come and get ready at the war commander.
func _call_to_war(t: float) -> void:
	var at := GuildLeague.call_slot(t)
	if at < 0 or at == _called:
		return
	_called = at
	var left := maxi(1, int(ceil((float(at) - t) / 60.0)))
	var line := "สงครามกิลด์รอบ %s จะเริ่มในอีก %d นาที — %s" % [GuildLeague.clock_text(at), left, "รวมพลที่ผู้บัญชาการสงครามกิลด์ จัดปาร์ตี้ให้พร้อม" if Game.guild() > 0 else GuildLeague.gather_text()]
	Game.say(line, &"quest")
	Game.post_chat("world", "ประกาศสงครามกิลด์", line, GuildLeague.CROWN_COLOR)


## The war's call at the top centre: the round and its countdown big, where to gather
## smaller; hidden outside GuildLeague.call_slot, in the guild war and in the maze.
func _update_call(t: float) -> void:
	var text := GuildLeague.call_text(t)
	var show := text != "" and _war() == null and maze_hud == null
	_call_panel.visible = show
	_call_drop = (_call_panel.size.y + 6.0) if show else 0.0
	if not show:
		return
	var lines := text.split("\n")
	var first := String(lines[0]).split(" · ", true, 1)
	_call_title.text = String(first[0])
	_call_sub.text = " · ".join(PackedStringArray(([String(first[1])] if first.size() > 1 else []) + (Array(lines.slice(1)))))


func _build_call(frame: Control) -> void:
	_call_panel = UIUtil.panel(&"HudPanel")
	_call_panel.name = "WarCall"
	_call_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_call_panel.anchor_left = 0.5
	_call_panel.anchor_right = 0.5
	_call_panel.offset_left = -260
	_call_panel.offset_right = 260
	_call_panel.offset_top = 8
	_call_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_call_panel.visible = false
	frame.add_child(_call_panel)
	var col := UIUtil.vbox(2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_call_panel.add_child(col)
	_call_title = UIUtil.label("", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_call_title.add_theme_font_size_override("font_size", 22)
	_call_title.add_theme_color_override("font_color", Color("ffd84a"))
	col.add_child(_call_title)
	_call_sub = UIUtil.label("", &"SmallLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_call_sub.add_theme_font_size_override("font_size", 15)
	_call_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_call_sub)


## The event box under the minimap at time t: the events with a page as buttons, the
## rest as lines; hidden when empty, in the guild war and in the maze.
func _update_event_box(t: float) -> void:
	var lines := PackedStringArray()
	# The field boss of this field while it is down (who took it, when it is back).
	var boss_line := BossWorld.chip_text(zone.zone_id, t) if is_instance_valid(zone) and zone.data.has("boss") else ""
	# The events with a page of their own are buttons (tap: that page); each shows only
	# while its event runs (its chip_text is "" outside it), the rest are plain lines.
	var shown := 0
	for e in EVENT_BUTTONS:
		var text := String((e[1] as Callable).call(t))
		var button: Button = _event_buttons.get(e[0])
		if button == null:
			continue
		button.visible = text != ""
		if text != "":
			shown += 1
			var dot := " ●" if e[0] == &"hunt" and Game.has_profile and DragonHunt.claimable() > 0 else ""
			button.text = text + dot + "  ›"
	var page_lines := [DragonHunt.chip_text(t), WeeklyCollect.chip_text(t), Christmas.chip_text(t)]
	_call_to_war(t)
	_update_call(t)
	for line in [Game.exp_boost_text(), SantaBox.text(), Candy.text(), GuildLeague.chip_text(t), GuildHallData.chip_text(t), boss_line] + WorldEvents.chip_lines(t):
		# In the fox's own map its strip says it already.
		if line != "" and not line in page_lines and (fox_panel == null or line != WorldEvents.fox_text(t)):
			lines.append(line)
	_event_label.text = "\n".join(lines)
	_event_label.visible = _event_label.text != ""
	pass_dot.visible = DailyPass.claimable() > 0
	_event_chip.visible = (_event_label.text != "" or shown > 0) and _war() == null and maze_hud == null and not (fox_panel != null and fox_panel.fighting())
	_place_event_chip()

## The target and boss bars sit between the hero panel and the top-right row, centred in
## the gap and never wider than it (they ran under the gold and online chips on a phone).
func _place_top_center() -> void:
	if _top_row == null or _status_column == null or _status_column.get_child_count() == 0:
		return
	var origin := _frame.global_position.x
	var left := (_status_column.get_child(0) as Control).get_global_rect().end.x - origin + TOP_CENTER_GAP
	var right := _top_row.get_global_rect().position.x - origin - TOP_CENTER_GAP
	for row in _top_row.get_children():
		var chip := row as Control
		if chip != null and chip.visible:
			right = chip.get_global_rect().position.x - origin - TOP_CENTER_GAP
			break
	var width := minf(TOP_CENTER_MAX, right - left)
	if width < 120.0:
		return
	var from := roundf((left + right - width) * 0.5)
	for panel in [_target_panel, _boss_panel, _call_panel] + ([fox_panel.strip] if fox_panel != null else []):
		var c := panel as Control
		if c.anchor_left != 0.0 or c.anchor_right != 0.0 or not is_equal_approx(c.offset_left, from) or not is_equal_approx(c.offset_right, from + width):
			c.anchor_left = 0.0
			c.anchor_right = 0.0
			c.custom_minimum_size.x = 0.0
			c.offset_left = from
			c.offset_right = from + width


func _refresh() -> void:
	var p := Game.profile
	var stats := hero.stats
	var class_id := StringName("%s|%d" % [Game.class_id(), Game.adv()])
	if class_id != _badge_class:
		_badge_class = class_id
		var data := Game.class_data()
		var style := StyleBoxFlat.new()
		style.bg_color = (data.color as Color).darkened(0.65)
		style.set_corner_radius_all(36)
		style.set_border_width_all(2)
		style.border_color = (data.color as Color).lerp(Color.WHITE, 0.65)
		style.content_margin_left = 4
		style.content_margin_top = 4
		style.content_margin_right = 4
		style.content_margin_bottom = 4
		_badge_panel.add_theme_stylebox_override("panel", style)
	# The portrait captures the actual head gear when its appearance changes,
	# then displays the cached image without an ongoing 3D render.
	_refresh_portrait()
	_refresh_gold()  # a hero continued from the title: no gold_changed comes with it
	_name_label.text = String(p.name)
	_update_pet_card()
	_update_party()
	_update_wing_row()
	_update_mount_row()
	_level_label.text = "Lv.%d" % int(p.level)
	var stars := int(Game.paragon().level)
	_star_row.visible = stars > 0
	(_star_row.get_node("StarValue") as Label).text = str(stars)
	UIUtil.set_bar(_hp_bar, p.hp, stats.max_hp)
	UIUtil.tint_hp_bar(_hp_bar, float(p.hp) / float(maxi(1, stats.max_hp)))
	_hp_label.text = "%d/%d" % [p.hp, stats.max_hp]
	UIUtil.set_bar(_mp_bar, p.mp, stats.max_mp)
	_mp_label.text = "%d/%d" % [p.mp, stats.max_mp]
	_exp_bar.max_value = 1000.0
	_exp_bar.value = Game.exp_ratio() * 1000.0
	if not zone.is_town:
		_update_skills()
		_update_potions()
		attack_button.set_toggled(hero.engaged)
		auto_button.set_toggled(hero.auto)
	raven_button.visible = hero.raven != null and not zone.is_town and auto_button.visible
	raven_mode_button.visible = raven_button.visible
	_update_team_buff()
	_update_rally()
	if raven_button.visible:
		raven_button.set_toggled(hero.raven.attack)
		raven_mode_button.text = DarkRaven.MODE_NAMES[hero.raven.mode]
	_update_target_frame()
	_update_boss_bar()
	_place_top_center()


func _update_skills() -> void:
	var skills: Array = Game.class_data().skills
	for i in skill_slots.size():
		var skill: Dictionary = skills[i]
		var slot := skill_slots[i]
		if skill.is_empty():
			slot.apply({}, 0.0, 0.0, false, false, 0, false)
			continue
		var cost := hero.mp_cost(skill)
		var unlocked := Game.skill_unlocked(skill)
		slot.cost = cost
		slot.apply(skill, hero.cooldown_ratio(skill), float(hero.cooldowns.get(skill.id, 0.0)), int(Game.profile.mp) >= cost,
				unlocked, maxi(1, Game.skill_rank(ClassData.rank_id(skill))) if unlocked else 0, false)
		slot.set_held(ParasolBeam.left(hero, skill), float((skill.get("beam", {}) as Dictionary).get("secs", 10.0)))


func _update_potions() -> void:
	hp_potion.set_label("×%d" % Game.total_potions("hp"))
	mp_potion.set_label("×%d" % Game.total_potions("mp"))


func _refresh_target() -> void:
	var mob := hero.target if hero else null
	_target_panel.visible = mob != null and is_instance_valid(mob) and not mob.is_dead()
	if _target_panel.visible:
		_target_name.text = "Lv.%d %s" % [mob.level, mob.template.name]
		_target_name.add_theme_color_override("font_color", Color("ffd84a") if mob.is_boss else Color.WHITE)


## Buff / summon countdown rows below the hero status card.
func _update_timers(delta: float) -> void:
	if hero == null or not is_instance_valid(hero) or zone == null or zone.is_town:
		_timers.update_entries([], delta)
		return
	_timers.update_entries(hero.timer_status(), delta)


## Wide bar at the top while a boss that noticed the hero is alive nearby.
func _update_boss_bar() -> void:
	var boss: Mob = null
	if hero and not zone.is_town and zone.gw_match == null and zone.maze_match == null:
		for node in get_tree().get_nodes_in_group("mobs"):
			var mob := node as Mob
			if mob and mob.is_boss and mob.hostile and not mob.is_dead() \
					and (zone.is_pvp or mob.global_position.distance_to(hero.global_position) < 40.0):
				boss = mob
				break
	if fox_panel != null:
		# The fox's own strip tells its health; another target's bar goes under it.
		_boss_panel.hide()
		fox_panel.strip.offset_top = fox_panel.top() + _call_drop
		if hero.target != null and is_instance_valid(hero.target) and hero.target.rooted():
			_target_panel.hide()
		_target_panel.offset_top = fox_panel.band() + 6.0
		return
	_boss_panel.visible = boss != null
	if boss != null and hero.target == boss:
		_target_panel.hide()
	elif boss != null:
		_target_panel.offset_top = 92.0 + _call_drop
	else:
		_target_panel.offset_top = 8.0 + _call_drop
	_boss_panel.offset_top = 8.0 + _call_drop
	if boss == null:
		return
	var phase_text: String = ["", "  (เรียกพวก)", "  (คลั่ง!)"][clampi(boss.phase, 0, 2)]
	_boss_name.text = "Lv.%d %s%s" % [boss.level, boss.template.name, phase_text]
	if zone.is_pvp and zone.pvp_match != null:
		var left := int(ceil(maxf(zone.pvp_match.time_left, 0.0)))
		_boss_name.text = "%s   เวลา %d:%02d" % [_boss_name.text, left / 60, left % 60]
	UIUtil.set_bar(_boss_bar, boss.hp, boss.max_hp)
	UIUtil.tint_hp_bar(_boss_bar, float(boss.hp) / float(boss.max_hp))


## Two lines under the minimap: the story quest and the daily board.
func _update_tracker(delta: float) -> void:
	_tracker_timer -= delta
	if _tracker_timer > 0.0:
		return
	_tracker_timer = 0.5
	# In a guild war its board and lanes own the top centre: no quest lines beside them.
	if Game.profile.is_empty() or zone.is_town or _war() != null or zone.maze_match != null or (fox_panel != null and fox_panel.fighting()):
		_tracker.visible = false
		_place_event_chip()
		return
	_tracker.visible = true
	var lines: PackedStringArray = []
	var quest_id := QuestData.current_quest()
	if quest_id != "" and Game.quest_status(quest_id) in ["active", "ready"]:
		var quest := QuestData.get_quest(quest_id)
		var have := int(Game.quest_state(quest_id).get("progress", 0))
		lines.append("เควสต์: %s %d/%d" % [quest.name, have, int(quest.count)] if have < int(quest.count) else "เควสต์: %s เสร็จแล้ว กลับไปรายงาน" % quest.name)
	var story_line := StoryChapter2.tracker_line()
	if story_line != "":
		lines.append(story_line)
	var ascend_line := AscensionData.tracker_line()
	if ascend_line != "":
		lines.append(ascend_line)
	if PetData.quest_open(Game.profile):
		lines.append("เควสต์: %s (ผู้ดูแลสัตว์เลี้ยงในหมู่บ้าน)" % PetData.QUEST_NAME)
	var done := 0
	for entry in Game.daily().quests:
		if int(entry.progress) >= Game.daily_target(entry):
			done += 1
	lines.append("รายวัน: เสร็จ %d/3" % done)
	_tracker.text = "\n".join(lines)
	_place_event_chip()


## The event chip sits under the tracker's lines, however many there are (or where
## the tracker starts when the town hides it), so it never covers the daily text.
func _place_event_chip() -> void:
	if _event_chip == null:
		return
	var tracker_height := _tracker.get_combined_minimum_size().y if _tracker.visible and _tracker.text != "" else -EVENT_CHIP_GAP
	var rect := event_chip_rect(_frame.size, tracker_height, _event_chip.get_combined_minimum_size())
	_event_chip.offset_top = rect.position.y
	_event_chip.offset_bottom = rect.position.y


## Where the event chip goes in a safe frame of [param frame_size]: right-aligned with
## the tracker, EVENT_CHIP_GAP under a tracker [param tracker_height] tall (tracker
## hidden: -EVENT_CHIP_GAP). Shared with tests/tools/ui_polish_review.gd.
static func event_chip_rect(frame_size: Vector2, tracker_height: float, chip_size: Vector2) -> Rect2:
	return Rect2(frame_size.x + TRACKER_RIGHT - chip_size.x, TRACKER_TOP + tracker_height + EVENT_CHIP_GAP, chip_size.x, chip_size.y)


func _build_tracker(frame: Control) -> void:
	_tracker = UIUtil.label("", &"SmallLabel", HORIZONTAL_ALIGNMENT_RIGHT)
	_tracker.anchor_left = 1.0
	_tracker.anchor_right = 1.0
	_tracker.offset_left = -480
	_tracker.offset_right = TRACKER_RIGHT
	_tracker.offset_top = TRACKER_TOP
	_tracker.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tracker.add_theme_constant_override("outline_size", 6)
	_tracker.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	frame.add_child(_tracker)
	_event_chip = PanelContainer.new()
	_event_chip.anchor_left = 1.0
	_event_chip.anchor_right = 1.0
	_event_chip.offset_left = TRACKER_RIGHT
	_event_chip.offset_right = TRACKER_RIGHT
	_event_chip.offset_top = TRACKER_TOP
	_event_chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_event_chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.12, 0.2, 0.72)
	style.set_corner_radius_all(14)
	style.set_border_width_all(2)
	style.border_color = Color(UIPalette.GOLD, 0.7)
	style.set_content_margin_all(6)
	style.content_margin_left = 12
	style.content_margin_right = 12
	_event_chip.add_theme_stylebox_override("panel", style)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 2)
	rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_chip.add_child(rows)
	for e in EVENT_BUTTONS:
		var button := Button.new()
		button.name = "Event_" + String(e[0])
		button.flat = true
		button.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 16)
		for key in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
			button.add_theme_color_override(key, e[2])
		button.add_theme_constant_override("outline_size", 4)
		button.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
		button.custom_minimum_size = Vector2(0, 36)
		var pad := StyleBoxFlat.new()
		pad.bg_color = Color(1, 1, 1, 0.06)
		pad.set_corner_radius_all(8)
		pad.content_margin_left = 6
		pad.content_margin_right = 4
		for st in ["normal", "hover", "pressed", "focus"]:
			button.add_theme_stylebox_override(st, pad)
		button.visible = false
		var tab: StringName = e[3]
		button.pressed.connect(func(): menu_requested.emit(tab))
		UIUtil.any_finger(button)
		rows.add_child(button)
		_event_buttons[e[0]] = button
	_event_label = UIUtil.label("", &"SmallLabel", HORIZONTAL_ALIGNMENT_RIGHT)
	_event_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_event_label.add_theme_color_override("font_color", UIPalette.GOLD)
	rows.add_child(_event_label)
	_event_chip.visible = false
	frame.add_child(_event_chip)


func _build_boss_bar(frame: Control) -> void:
	_build_tracker(frame)
	_boss_panel = UIUtil.panel(&"HudPanel")
	_boss_panel.anchor_left = 0.33
	_boss_panel.anchor_right = 0.7
	_boss_panel.offset_top = 8
	_boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_panel.visible = false
	frame.add_child(_boss_panel)
	var col := UIUtil.vbox(3)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss_panel.add_child(col)
	_boss_name = UIUtil.label("", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_boss_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_boss_name.clip_text = true
	_boss_name.add_theme_color_override("font_color", Color("ffd84a"))
	col.add_child(_boss_name)
	_boss_bar = _bar(&"HPBar", 16)
	col.add_child(_boss_bar)


func _update_target_frame() -> void:
	var mob := hero.target
	if mob == null or not is_instance_valid(mob) or mob.is_dead():
		_target_panel.visible = false
		return
	if not _target_panel.visible:
		_refresh_target()
	UIUtil.set_bar(_target_bar, mob.hp, mob.max_hp)
	UIUtil.tint_hp_bar(_target_bar, float(mob.hp) / float(mob.max_hp))
	_target_hp.text = "%d/%d" % [mob.hp, mob.max_hp]


func _refresh_gold() -> void:
	if _gold_label and not Game.profile.is_empty():
		_gold_label.text = PlayerStall.thousands(int(Game.profile.gold))


func _refresh_portrait() -> void:
	if _portrait != null and not Game.profile.is_empty():
		_portrait.refresh_profile(Game.profile)


func _on_interact_changed(label: String) -> void:
	interact_button.visible = label != ""
	if label != "":
		interact_button.set_label(label)


# ---------------------------------------------------------------------------
# Building
# ---------------------------------------------------------------------------

func _build_status(frame: Control) -> void:
	var column := UIUtil.vbox(5)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(column)
	_status_column = column
	var panel := UIUtil.panel(&"HudPanel")
	panel.custom_minimum_size = Vector2(350, 0)
	panel.gui_input.connect(_tap(func(): menu_requested.emit(&"character")))
	column.add_child(panel)
	var row := UIUtil.hbox(12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	_badge_panel = PanelContainer.new()
	_badge_panel.custom_minimum_size = Vector2(84, 84)
	_badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_badge_panel)
	_portrait = HeroPortrait.new()
	_portrait.name = "HeroPortrait"
	_portrait.custom_minimum_size = Vector2(76, 76)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge_panel.add_child(_portrait)
	var info := UIUtil.vbox(3)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var name_row := UIUtil.hbox(8)
	name_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(name_row)
	_name_label = UIUtil.label("", &"HudLabel")
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	name_row.add_child(_name_label)
	# "Lv.100 [star] 5" is one unit on one line: level, star icon and star count.
	var level_row := UIUtil.hbox(6)
	level_row.alignment = BoxContainer.ALIGNMENT_END
	level_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	name_row.add_child(level_row)
	_level_label = UIUtil.label("", &"ValueLabel")
	_level_label.add_theme_color_override("font_color", UIPalette.GOLD)
	_level_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_level_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	level_row.add_child(_level_label)
	_star_row = UIUtil.star_count(0, 22, &"ValueLabel")
	_star_row.visible = false
	level_row.add_child(_star_row)
	var hp_row := UIUtil.hbox(6)
	hp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(hp_row)
	_hp_bar = _bar(&"HPBar", 16)
	hp_row.add_child(_hp_bar)
	_hp_label = UIUtil.label("", &"SmallLabel")
	_hp_label.custom_minimum_size = Vector2(86, 0)
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hp_row.add_child(_hp_label)
	var mp_row := UIUtil.hbox(6)
	mp_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(mp_row)
	_mp_bar = _bar(&"SPBar", 12)
	mp_row.add_child(_mp_bar)
	_mp_label = UIUtil.label("", &"SmallLabel")
	_mp_label.custom_minimum_size = Vector2(86, 0)
	_mp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	mp_row.add_child(_mp_label)
	_exp_bar = _bar(&"EXPBar", 8)
	info.add_child(_exp_bar)

	_target_panel = UIUtil.panel(&"HudPanel")
	_target_panel.custom_minimum_size = Vector2(350, 0)
	_target_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_panel.visible = false
	_target_panel.anchor_left = 0.33
	_target_panel.anchor_right = 0.70
	_target_panel.offset_top = 8
	frame.add_child(_target_panel)
	var tcol := UIUtil.vbox(3)
	tcol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_target_panel.add_child(tcol)
	_target_name = UIUtil.label("", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_target_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_target_name.clip_text = true
	tcol.add_child(_target_name)
	var trow := UIUtil.hbox(6)
	trow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tcol.add_child(trow)
	_target_bar = _bar(&"HPBar", 14)
	trow.add_child(_target_bar)
	_target_hp = UIUtil.label("", &"SmallLabel")
	_target_hp.custom_minimum_size = Vector2(110, 0)
	_target_hp.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	trow.add_child(_target_hp)
	_timers = CompactTimers.new()
	column.add_child(_timers)
	# The party cards and the gear chips sit in their own box: on a phone held with the
	# notch on the left they keep clear of it (_place_left_column), while the hero panel
	# and the buffs above the notch move to the edge.
	_party_indent = MarginContainer.new()
	_party_indent.name = "PartyIndent"
	_party_indent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(_party_indent)
	var party_column := UIUtil.vbox(5)
	party_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_party_indent.add_child(party_column)
	_build_pet_card(party_column)
	_build_party(party_column)
	_build_online_party(party_column)
	_build_wing_row(party_column)
	_build_mount_row(party_column)
	minimap = Minimap.new()
	minimap.anchor_left = 1.0
	minimap.anchor_right = 1.0
	minimap.offset_left = -146
	minimap.offset_right = -6
	minimap.offset_top = 102
	minimap.offset_bottom = 242
	frame.add_child(minimap)
	_map_button = Button.new()
	_map_button.name = "TownMapButton"
	_map_button.focus_mode = Control.FOCUS_NONE
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		_map_button.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	_map_button.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UIUtil.any_finger(_map_button)
	_map_button.pressed.connect(func() -> void:
		AudioManager.play_ui(&"ui_click")
		town_map_requested.emit())
	_map_button.visible = false
	minimap.add_child(_map_button)

## The world chat (WorldChat): along the bottom edge just right of the joystick's resting
## place, clear of the skill row; it never takes a tap.
func _build_world_chat(frame: Control) -> void:
	world_chat = WorldChat.new()
	world_chat.anchor_top = 1.0
	world_chat.anchor_bottom = 1.0
	world_chat.offset_left = 250.0
	world_chat.offset_right = 650.0
	world_chat.offset_top = -12.0
	world_chat.offset_bottom = -12.0
	world_chat.grow_vertical = Control.GROW_DIRECTION_BEGIN
	frame.add_child(world_chat)


## "ออนไลน์ N": the world players online now plus the hero, and the real players (Online).
func update_online() -> void:
	if _online_label:
		_online_label.text = "ออนไลน์ %d" % (WorldPresence.online_count() + 1 + Online.players().size())


## How many friends are online now and how many ask to be one (FriendsScreen.counted).
func show_friends(online: int, waiting: int) -> void:
	if _friends_label == null:
		return
	_friends_label.text = "เพื่อน %d" % online if online > 0 else "เพื่อน"
	_friends_dot.visible = waiting > 0


## The real party's cards (Online), under the world players': the same compact card with
## the class badge, name and level, a "ผู้เล่นจริง" tag and the HP their game reports; the
## leader sees a cross to let a member go. Hidden without a real party.
var _online_cards: Array[Dictionary] = []
## Real party cards shown now: the world players' cards make room for them, so the column
## never holds more than Game.PARTY_MAX cards (the phone layout's tallest case).
var _online_shown := 0


func _build_online_party(column: Control) -> void:
	for i in Game.PARTY_MAX:
		var card := UIUtil.panel(&"HudPanel")
		card.name = "OnlineCard%d" % i
		card.custom_minimum_size = Vector2(PARTY_CARD_WIDTH, 0)
		card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var compact := StyleBoxFlat.new()
		compact.bg_color = Color(0.03, 0.12, 0.12, 0.72)
		compact.border_color = Color(0.43, 1.0, 0.82, 0.35)
		compact.set_border_width_all(1)
		compact.set_corner_radius_all(12)
		compact.content_margin_left = 5
		compact.content_margin_right = 4
		compact.content_margin_top = 3
		compact.content_margin_bottom = 3
		card.add_theme_stylebox_override("panel", compact)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.visible = false
		var entry := {"card": card, "key": "", "id": ""}
		card.gui_input.connect(_tap(func():
			if String(entry.id) != "":
				online_member_tapped.emit(String(entry.id))))
		column.add_child(card)
		var row := UIUtil.hbox(5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)
		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(22, 22)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(badge)
		var letter := UIUtil.label("", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.add_theme_font_size_override("font_size", 12)
		badge.add_child(letter)
		var info := UIUtil.vbox(1)
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var title := UIUtil.label("", &"SmallLabel")
		title.clip_text = true
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title.add_theme_font_size_override("font_size", 13)
		info.add_child(title)
		var bar := _bar(&"HPBar", 5)
		info.add_child(bar)
		var tag := UIUtil.label("ผู้เล่นจริง", &"SmallLabel", HORIZONTAL_ALIGNMENT_CENTER)
		tag.name = "RealTag"
		tag.add_theme_font_size_override("font_size", 11)
		tag.add_theme_color_override("font_color", Color("6dffd0"))
		tag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tag.visible = false
		row.add_child(tag)
		# "ตาม": the hero walks after this member (and fights around them in the fields).
		var follow := WIDE_TAP.new()
		follow.reach = FOLLOW_REACH
		UIUtil.any_finger(follow)
		follow.name = "Follow"
		follow.text = "ตาม"
		follow.focus_mode = Control.FOCUS_NONE
		follow.custom_minimum_size = Vector2(54, KICK_SIZE + 4)
		follow.add_theme_font_size_override("font_size", 13)
		follow.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		follow.pressed.connect(func():
			if String(entry.id) == "":
				return
			AudioManager.play_ui(&"ui_click")
			if Online.follow_id == String(entry.id):
				Online.stop_follow("หยุดเดินตามแล้ว")
			else:
				Online.set_follow(String(entry.id))
			_update_online_party())
		row.add_child(follow)
		var kick := WIDE_TAP.new()
		kick.reach = KICK_REACH
		UIUtil.any_finger(kick)
		kick.name = "Kick"
		kick.text = "✕"
		kick.focus_mode = Control.FOCUS_NONE
		kick.custom_minimum_size = Vector2(KICK_SIZE, KICK_SIZE)
		kick.add_theme_font_size_override("font_size", 13)
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			var round := StyleBoxFlat.new()
			round.bg_color = Color(1, 1, 1, 0.22) if state in ["pressed", "hover_pressed"] else Color(0.02, 0.04, 0.12, 0.7)
			round.border_color = Color(1, 1, 1, 0.3)
			round.set_border_width_all(1)
			round.set_corner_radius_all(int(KICK_SIZE * 0.5))
			round.set_content_margin_all(0)
			kick.add_theme_stylebox_override(state, round)
		kick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		kick.pressed.connect(func():
			if String(entry.id) != "":
				AudioManager.play_ui(&"ui_cancel")
				Online.kick(String(entry.id)))
		row.add_child(kick)
		entry.merge({"badge": badge, "letter": letter, "title": title, "bar": bar, "kick": kick, "follow": follow})
		_online_cards.append(entry)


func _update_online_party() -> void:
	var ids: Array = []
	# In a guild war the cards show the war party (GuildWarMatch) instead.
	if Online.in_party() and zone != null and _war() == null:
		for id in Online.party().get("members", []):
			if id != Online.my_id() and Online.players().has(id):
				ids.append(id)
	var leader := Online.is_leader()
	_online_shown = mini(ids.size(), _online_cards.size())
	for i in _online_cards.size():
		var entry: Dictionary = _online_cards[i]
		var card: Control = entry.card
		card.visible = i < ids.size()
		if not card.visible:
			entry["id"] = ""
			continue
		var id := String(ids[i])
		var p: Dictionary = Online.players()[id]
		entry["id"] = id
		(entry.kick as Control).visible = leader
		var following := Online.follow_id == id
		var follow_button := entry.follow as Button
		follow_button.text = "หยุด" if following else "ตาม"
		follow_button.modulate = Color(0.55, 1.0, 0.85) if following else Color.WHITE
		var stars := int(p.stars)
		var cls := StringName(String(p.cls)) if String(p.cls) != "" else StringName(String((p.look as Dictionary).get("class", ClassData.DEFAULT)))
		var here := String(p.zone) == String(zone.net_id())
		var key := "%s|%s|%d|%d|%s|%s" % [id, Online.display_name(p), int(p.level), stars, cls, here]
		if key != entry.key:
			entry["key"] = key
			var data := ClassData.get_class_data(cls)
			var style := StyleBoxFlat.new()
			style.bg_color = data.color
			style.set_corner_radius_all(17)
			style.set_border_width_all(2)
			style.border_color = Color("6dffd0")
			(entry.badge as PanelContainer).add_theme_stylebox_override("panel", style)
			(entry.letter as Label).text = String(data.badge)
			(entry.title as Label).text = "%s  Lv.%d%s" % [Online.display_name(p), int(p.level), " ★%d" % stars if stars > 0 else ""]
			# A member in another zone shows dimmed (the shared fights are per zone).
			card.modulate = Color.WHITE if here else Color(1, 1, 1, 0.6)
		var bar := entry.bar as ProgressBar
		var max_hp := maxi(1, int(p.max_hp))
		UIUtil.set_bar(bar, int(p.hp), max_hp)
		UIUtil.tint_hp_bar(bar, float(p.hp) / float(max_hp))


## The pet's compact chip: the same card as a party member's, with the element's colour.
func _build_pet_card(column: Control) -> void:
	_pet_card = UIUtil.panel(&"HudPanel")
	_pet_card.name = "PetCard"
	_pet_card.custom_minimum_size = Vector2(PARTY_CARD_WIDTH, 0)
	_pet_card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_pet_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pet_card.visible = false
	var compact := StyleBoxFlat.new()
	compact.bg_color = Color(0.05, 0.12, 0.08, 0.72)
	compact.border_color = Color(0.8, 1.0, 0.7, 0.22)
	compact.set_border_width_all(1)
	compact.set_corner_radius_all(12)
	compact.content_margin_left = 5
	compact.content_margin_right = 4
	compact.content_margin_top = 3
	compact.content_margin_bottom = 3
	_pet_card.add_theme_stylebox_override("panel", compact)
	column.add_child(_pet_card)
	var row := UIUtil.hbox(5)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pet_card.add_child(row)
	_pet_badge = PanelContainer.new()
	_pet_badge.custom_minimum_size = Vector2(30, 22)
	_pet_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_pet_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_pet_badge)
	_pet_letter = UIUtil.label("", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_pet_letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_pet_letter.add_theme_font_size_override("font_size", 11)
	_pet_badge.add_child(_pet_letter)
	var info := UIUtil.vbox(1)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	_pet_title = UIUtil.label("", &"SmallLabel")
	_pet_title.clip_text = true
	_pet_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_pet_title.add_theme_font_size_override("font_size", 13)
	info.add_child(_pet_title)
	_pet_bar = _bar(&"HPBar", 5)
	info.add_child(_pet_bar)


## The pet chip's line now ("" while hidden): tests read it.
func pet_card_text() -> String:
	return _pet_title.text if _pet_card != null and _pet_card.visible else ""


func _update_pet_card() -> void:
	if _pet_card == null:
		return
	var pet: Pet = zone.pet if zone != null and is_instance_valid(zone) and is_instance_valid(zone.pet) else null
	_pet_card.visible = pet != null
	if pet == null:
		return
	var data := pet.pet
	var key := "%s|%d" % [pet.pet_id, pet.stage]
	if _pet_key != key:
		_pet_key = key
		_pet_letter.text = {"fire": "ไฟ", "water": "น้ำ", "earth": "ดิน"}.get(pet.pet_id, "?")
		# The star forms wear a gold rim on the badge (thicker for the god form).
		var star := pet.stage >= PetData.STAR_STAGE
		var style := StyleBoxFlat.new()
		style.bg_color = (data.color as Color).darkened(0.15)
		style.set_corner_radius_all(11)
		style.set_border_width_all(2 if pet.stage >= PetData.GOD_STAGE else 1)
		style.border_color = PetForm.DIVINE if star else (data.glow as Color)
		_pet_badge.add_theme_stylebox_override("panel", style)
	if pet.is_dead():
		_pet_title.text = "%s · กลับมาใน %d วิ" % [String(data.name), int(ceil(pet.respawn_left))]
		UIUtil.set_bar(_pet_bar, 0, 1)
	else:
		_pet_title.text = "%s · %s Lv.%d" % [String(data.name), pet.form_name(), int(pet.pstats.get("level", 1))]
		UIUtil.set_bar(_pet_bar, pet.hp, pet.max_hp)
		UIUtil.tint_hp_bar(_pet_bar, float(pet.hp) / float(maxi(1, pet.max_hp)))


## Small cards for the party (world players who joined): badge, name, level, progress.
## A tap switches that member between follow, aggressive and guard; the cross lets it go.
func _build_party(column: Control) -> void:
	_party_head = UIUtil.label("", &"SmallLabel")
	_party_head.name = "WarPartyHead"
	_party_head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_party_head.add_theme_font_size_override("font_size", 15)
	_party_head.add_theme_color_override("font_color", GuildWarMatch.PARTY_COLOR)
	_party_head.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_party_head.add_theme_constant_override("outline_size", 5)
	_party_head.visible = false
	column.add_child(_party_head)
	for i in Game.PARTY_MAX:
		var card := UIUtil.panel(&"HudPanel")
		# Compact: four of these stand above the chat on a phone, ~34 px each.
		card.custom_minimum_size = Vector2(PARTY_CARD_WIDTH, 0)
		card.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var compact := StyleBoxFlat.new()
		compact.bg_color = Color(0.05, 0.08, 0.2, 0.72)
		compact.border_color = Color(1, 1, 1, 0.14)
		compact.set_border_width_all(1)
		compact.set_corner_radius_all(12)
		compact.content_margin_left = 5
		compact.content_margin_right = 4
		compact.content_margin_top = 3
		compact.content_margin_bottom = 3
		card.add_theme_stylebox_override("panel", compact)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.gui_input.connect(_tap(func():
			if _war() != null:
				return
			var stance := Game.cycle_stance(i)
			if stance != "":
				Game.say("%s: %s" % [Game.party()[i].name, Game.STANCE_NAMES[stance]], &"info")))
		column.add_child(card)
		var row := UIUtil.hbox(5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(row)
		var badge := PanelContainer.new()
		badge.custom_minimum_size = Vector2(22, 22)
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(badge)
		var letter := UIUtil.label("", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.add_theme_font_size_override("font_size", 12)
		badge.add_child(letter)
		var info := UIUtil.vbox(1)
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)
		var title := UIUtil.label("", &"SmallLabel")
		title.clip_text = true
		title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(title)
		title.add_theme_font_size_override("font_size", 13)
		var bar := _bar(&"HPBar", 5)
		info.add_child(bar)
		var exp_bar := _bar(&"EXPBar", 2)
		info.add_child(exp_bar)
		# The stance (ติดตาม / บุก / เฝ้า) in a small tag: the name keeps the room.
		var stance := UIUtil.label("", &"SmallLabel", HORIZONTAL_ALIGNMENT_CENTER)
		stance.name = "Stance"
		stance.add_theme_font_size_override("font_size", 11)
		stance.add_theme_color_override("font_color", Color("bcd3e9"))
		stance.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		stance.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(stance)
		# The cross lets this member go (the card itself changes its stance): a small
		# round button without the theme's button padding (that made each card 60 px tall).
		var kick := WIDE_TAP.new()
		kick.reach = KICK_REACH
		UIUtil.any_finger(kick)
		kick.name = "Kick"
		kick.text = "✕"
		kick.focus_mode = Control.FOCUS_NONE
		kick.custom_minimum_size = Vector2(KICK_SIZE, KICK_SIZE)
		kick.add_theme_font_size_override("font_size", 13)
		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
			var round := StyleBoxFlat.new()
			round.bg_color = Color(1, 1, 1, 0.22) if state in ["pressed", "hover_pressed"] else Color(0.02, 0.04, 0.12, 0.7)
			round.border_color = Color(1, 1, 1, 0.3)
			round.set_border_width_all(1)
			round.set_corner_radius_all(int(KICK_SIZE * 0.5))
			round.set_content_margin_all(0)
			kick.add_theme_stylebox_override(state, round)
		kick.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		kick.pressed.connect(func():
			AudioManager.play_ui(&"ui_click")
			kick_party_member(i))
		row.add_child(kick)
		_party_cards.append({"card": card, "badge": badge, "letter": letter, "title": title, "bar": bar, "exp": exp_bar, "stance": stance, "kick": kick, "key": ""})


## Lets the i-th party member go (the cross on its card); it says goodbye.
func kick_party_member(i: int) -> void:
	if i < 0 or i >= Game.world_party.size():
		return
	var who: Dictionary = Game.party()[i]
	Game.party_kick(Game.world_party[i], "%s ออกจากปาร์ตี้แล้ว" % who.name)
	AudioManager.play_ui(&"ui_cancel")


const WING_LABELS := ["ยืน", "บิน", "หุบปีก"]
## The Dark Lord's cape: walk, float, gather it up.
const CAPE_LABELS := ["เดิน", "ลอย", "เก็บผ้าคลุม"]
## Chip order on screen: fly, stand, fold.
const WING_ORDER := [HeroVisual.WING_FLY, HeroVisual.WING_STAND, HeroVisual.WING_FOLD]


var _cape_shown := false


func _build_wing_row(column: Control) -> void:
	# One row for the wing / cape chip and the mount chip (they were three wing chips
	# and a mount chip on two rows, 100 px of the left column).
	_gear_row = UIUtil.hbox(8)
	_gear_row.name = "GearRow"
	_gear_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gear_row.visible = false
	column.add_child(_gear_row)
	_wing_row = UIUtil.hbox(8)
	_wing_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wing_row.visible = false
	_gear_row.add_child(_wing_row)
	# A single chip: it says the pose now ("ปีก · บิน") and a tap moves to the next one.
	var chip := TapChip.new()
	chip.name = "WingChip"
	chip.custom_minimum_size = Vector2(0, CHIP_HEIGHT)
	chip.mouse_filter = Control.MOUSE_FILTER_STOP
	chip.gui_input.connect(_tap(tap_wing_chip))
	var label := UIUtil.label("", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 15)
	chip.add_child(label)
	_wing_row.add_child(chip)
	_wing_chips.append(chip)
	_style_chip(chip, false)


## The wing / cape chip: the next pose in fly -> stand -> fold.
func tap_wing_chip() -> void:
	if hero == null or not is_instance_valid(hero) or not is_instance_valid(hero.visual):
		return
	var at := WING_ORDER.find(hero.visual.wing_mode)
	hero.set_wing_mode(WING_ORDER[(at + 1) % WING_ORDER.size()])
	_update_wing_row()


## Text on the wing / cape chip right now ("" while it is hidden).
func wing_chip_text() -> String:
	return (_wing_chips[0].get_child(0) as Label).text if _wing_row.visible else ""


## A HUD chip's look: dark with a white label, or (on) amber with a white label. White
## text with the theme's dark outline reads on both; dark text on gold did not (the
## outline turned it into a black smudge on a phone).
func _style_chip(chip: PanelContainer, on: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = CHIP_ON if on else Color(0.1, 0.12, 0.2, 0.78)
	style.set_corner_radius_all(14)
	style.set_border_width_all(2)
	style.border_color = Color(1, 0.93, 0.7) if on else Color(UIPalette.GOLD, 0.55)
	style.content_margin_left = 14
	style.content_margin_right = 14
	chip.add_theme_stylebox_override("panel", style)
	var label := chip.get_child(0) as Label
	if label != null:
		label.add_theme_color_override("font_color", Color.WHITE)
		label.add_theme_color_override("font_outline_color", Color(0.08, 0.05, 0.0, 0.9))
		label.add_theme_constant_override("outline_size", 5)


func _update_wing_row() -> void:
	var worn := hero != null and is_instance_valid(hero.visual) and hero.visual.has_wings()
	_wing_row.visible = worn
	_gear_row.visible = _wing_row.visible or _mount_row.visible
	var cape := worn and CapeArt.wears_cape(String(hero.visual.class_id))
	if not worn or (hero.visual.wing_mode == _wing_shown and cape == _cape_shown):
		return
	_wing_shown = hero.visual.wing_mode
	_cape_shown = cape
	var label := _wing_chips[0].get_child(0) as Label
	label.text = "%s · %s" % ["ผ้าคลุม" if cape else "ปีก", (CAPE_LABELS if cape else WING_LABELS)[_wing_shown]]


func _build_mount_row(_column: Control) -> void:
	_mount_row = UIUtil.hbox(8)
	_mount_row.name = "MountRow"
	_mount_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mount_row.visible = false
	_gear_row.add_child(_mount_row)
	_mount_chip = TapChip.new()
	_mount_chip.name = "MountChip"
	_mount_chip.custom_minimum_size = Vector2(76, CHIP_HEIGHT)
	_mount_chip.mouse_filter = Control.MOUSE_FILTER_STOP
	_mount_chip.gui_input.connect(_tap(tap_mount))
	var label := UIUtil.label("ขี่", &"HudLabel", HORIZONTAL_ALIGNMENT_CENTER)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 15)
	_mount_chip.add_child(label)
	_mount_row.add_child(_mount_chip)
	_style_chip(_mount_chip, false)


## The mount chip: get on the active mount, or off it.
func tap_mount() -> void:
	if hero != null and is_instance_valid(hero):
		hero.toggle_ride()
		_update_mount_row()


## Text on the mount chip right now ("" while it is hidden).
func mount_chip_text() -> String:
	return (_mount_chip.get_child(0) as Label).text if _mount_row.visible else ""


func _update_mount_row() -> void:
	var shown := hero != null and is_instance_valid(hero) and Game.active_mount() != "" and hero.can_ride_here()
	_mount_row.visible = shown
	_gear_row.visible = _wing_row.visible or _mount_row.visible
	if not shown:
		return
	var riding := 1 if hero.is_riding() else 0
	if riding == _mount_shown:
		return
	_mount_shown = riding
	(_mount_chip.get_child(0) as Label).text = "ลง" if riding == 1 else "ขี่"
	_style_chip(_mount_chip, riding == 1)


## The team-buff button: shown only in a guild war (with the other combat buttons),
## greyed with a countdown while it rests.
func _update_team_buff() -> void:
	var war := _war()
	team_buff_button.visible = war != null and auto_button.visible
	if war == null:
		return
	var left := ceili(war.team_buff_left)
	var resting := left > 0
	if resting != team_buff_button.disabled:
		team_buff_button.disabled = resting
	var label := ("%d" % left) if resting else TEAM_BUFF_LABEL
	if label != team_buff_button.text:
		team_buff_button.font_size_override = 24 if resting else 16
		team_buff_button.set_label(label)


## The AI Dark Lords of the hero's party that know Summon: party companions, and in a
## guild war the Dark Lords of the hero's war party. Dead ones are left out.
func rally_lords() -> Array[Node]:
	var out: Array[Node] = []
	if hero == null or not is_instance_valid(hero) or not is_inside_tree():
		return out
	for node in get_tree().get_nodes_in_group("companions"):
		if not is_instance_valid(node) or node.is_queued_for_deletion() or not node.has_method("summon_skill"):
			continue
		if node is GuildFighter and not (node as GuildFighter).in_hero_party():
			continue
		if node is FieldPlayer and not (node as FieldPlayer).party_mode:
			continue
		if node.has_method("is_dead") and node.is_dead():
			continue
		if not (node.summon_skill() as Dictionary).is_empty():
			out.append(node)
	return out


## The rally button shows while an AI Dark Lord can summon for the hero (4 checks a second).
func _update_rally() -> void:
	if rally_button == null:
		return
	var now := Time.get_ticks_msec()
	if now - _rally_check < 250:
		return
	_rally_check = now
	rally_button.visible = auto_button.visible and zone != null and is_instance_valid(zone) and not zone.is_town and not rally_lords().is_empty()


## รวมพล pressed: the readiest AI Dark Lord of the party casts Summon now (the party to
## the hero); a toast says who, or how long until one can.
func press_rally() -> void:
	var now := Time.get_ticks_msec()
	if now - _rally_tap < TAP_DEDUP_MS:
		return
	_rally_tap = now
	var lords := rally_lords()
	if lords.is_empty():
		Game.say("ไม่มีดาร์กลอร์ดในปาร์ตี้", &"warning")
		return
	var why := ""
	for lord in lords:
		var answer := String(lord.order_summon())
		if answer == "":
			var who := String(lord.member.get("name", "ดาร์กลอร์ด")) if lord is Companion else String((lord as GuildFighter).rival_name)
			Game.say("%s ใช้ Summon เรียกทุกคนมาหาคุณ" % who, &"success")
			return
		if why == "" or answer.begins_with("พร้อม"):
			why = answer
	Game.say("Summon %s" % why, &"warning")


## บัฟทีม pressed: the hero's war party buffs now, and a short toast tells how many did.
## A TouchButton press, so one phone tap (touch + the click Godot emulates) counts once.
func press_team_buff() -> void:
	var war := _war()
	if war == null:
		return
	# Belt and braces against a doubled tap (see TAP_DEDUP_MS); the rest blocks the next one anyway.
	var now := Time.get_ticks_msec()
	if now - _team_buff_tap < TAP_DEDUP_MS:
		return
	_team_buff_tap = now
	if war.team_buff_left > 0.0:
		Game.say("บัฟทีมพร้อมในอีก %d วินาที" % ceili(war.team_buff_left), &"warning")
		return
	var buffed := war.team_buff()
	if buffed > 0:
		Game.say("ทีมบัฟแล้ว %d คน" % buffed, &"success")
	elif buffed == 0:
		Game.say("ยังไม่มีใครบัฟได้", &"warning")
	_update_team_buff()


## The guild war being fought in this zone, or null.
func _war() -> GuildWarMatch:
	if zone == null or not is_instance_valid(zone) or zone.gw_match == null or not is_instance_valid(zone.gw_match):
		return null
	return zone.gw_match


## A party member away on its forge trip, not in the hero's map (Game.party_dimmed).
const PARTY_AWAY_TINT := Color(0.55, 0.55, 0.6, 0.85)


func _update_party() -> void:
	_update_online_party()
	var war := _war()
	_party_head.visible = war != null
	if war != null:
		_update_war_party(war)
		return
	var party := Game.party()
	for i in _party_cards.size():
		var entry: Dictionary = _party_cards[i]
		var card: Control = entry.card
		card.visible = i < party.size() and (zone != null) and i < Game.PARTY_MAX - _online_shown
		if not card.visible:
			continue
		var wi: int = Game.world_party[i]
		# Away on its forge trip and not in this map: dimmed dark, no party EXP till it is back.
		var dim := Game.party_dimmed(wi)
		card.modulate = PARTY_AWAY_TINT if dim else Color.WHITE
		(entry.kick as Control).visible = true
		(entry.exp as Control).visible = true
		var member: Dictionary = party[i]
		var data := ClassData.get_class_data(StringName(member["class"]))
		var key := "%s|%d|%d" % [member.name, int(member.level), Game.party_stars(member)]
		var level_text := "Lv.%d%s" % [int(member.level), " ★%d" % Game.party_stars(member) if Game.party_stars(member) > 0 else ""]
		if key != entry.key:
			entry["key"] = key
			var style := StyleBoxFlat.new()
			style.bg_color = data.color
			style.set_corner_radius_all(17)
			style.set_border_width_all(2)
			style.border_color = Color.WHITE
			(entry.badge as PanelContainer).add_theme_stylebox_override("panel", style)
			(entry.letter as Label).text = String(data.badge)
			(entry.title as Label).text = "%s  %s" % [member.name, level_text]
			(entry.card as Control).tooltip_text = ClassRoles.tooltip(StringName(member["class"]))
		entry["name_text"] = "%s  %s" % [member.name, level_text]
		(entry.title as Label).text = entry.name_text
		(entry.stance as Label).visible = true
		var away_war := Game.party_away_why(wi) == "war"
		(entry.stance as Label).text = ((("ไปกิลด์วอ" if away_war else "ไปตีบวก") + " · ไม่ได้ EXP") if dim else ("รวมพลกิลด์วอ" if away_war else "ตีบวกในหมู่บ้าน")) if Game.party_away(wi) else Game.STANCE_NAMES[String(member.get("stance", "follow"))]
		var bar := entry.bar as ProgressBar
		var buddy: Companion = zone.party_body(wi) if zone != null else null
		if buddy:
			UIUtil.set_bar(bar, buddy.hp, buddy.max_hp)
			UIUtil.tint_hp_bar(bar, float(buddy.hp) / float(maxi(1, buddy.max_hp)))
		else:
			UIUtil.set_bar(bar, 1, 1)
		# Their own progress to the next level or star (they level on their own schedule).
		var exp_bar := entry.exp as ProgressBar
		exp_bar.max_value = 1000.0
		exp_bar.value = float(member.get("frac", 0.0)) * 1000.0


## In a guild war the party cards show the hero's war party: class badge, name and
## level, HP (a fallen member greyed with its respawn), no stance and no cross.
func _update_war_party(war: GuildWarMatch) -> void:
	var members := war.hero_party_members()
	_party_head.text = "◆ ปาร์ตี้ของคุณ %d/%d · บัฟถึงเฉพาะในปาร์ตี้" % [members.size() + 1, GuildWarMatch.PARTY_SIZE]
	for i in _party_cards.size():
		var entry: Dictionary = _party_cards[i]
		var card: Control = entry.card
		card.visible = i < members.size()
		(entry.kick as Control).visible = false
		(entry.exp as Control).visible = false
		(entry.stance as Control).visible = false
		if not card.visible:
			continue
		var f := members[i]
		var data := ClassData.get_class_data(f.fighter_class())
		var level_text := String(f.tag) if String(f.tag) != "" else "Lv.%d" % int(f.member.get("level", 100))
		var key := "gw|%s|%s" % [f.member.name, level_text]
		if key != entry.key:
			entry["key"] = key
			var style := StyleBoxFlat.new()
			style.bg_color = data.color
			style.set_corner_radius_all(17)
			style.set_border_width_all(2)
			style.border_color = GuildWarMatch.PARTY_COLOR
			(entry.badge as PanelContainer).add_theme_stylebox_override("panel", style)
			(entry.letter as Label).text = String(data.badge)
			(entry.card as Control).tooltip_text = ClassRoles.tooltip(f.fighter_class())
		var dead := f.is_dead()
		(entry.title as Label).text = "%s  %s" % [f.member.name, ("ล้ม · เกิดใน %d" % int(ceil(f.respawn_left))) if dead else level_text]
		card.modulate = Color(1, 1, 1, 0.5) if dead else Color.WHITE
		var bar := entry.bar as ProgressBar
		UIUtil.set_bar(bar, 0 if dead else f.hp, maxi(1, f.max_hp))
		UIUtil.tint_hp_bar(bar, 0.0 if dead else f.hp_ratio())


func _build_top_right(frame: Control) -> void:
	var row := UIUtil.hbox(10)
	row.name = "TopRight"
	_top_row = row
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.anchor_left = 1.0
	row.anchor_right = 1.0
	row.offset_left = -560
	row.offset_right = 0
	row.alignment = BoxContainer.ALIGNMENT_END
	frame.add_child(row)
	# Talk to the world players: a tap opens the typing bar for the world chat.
	var chat := UIUtil.panel(&"HudPanel")
	chat.name = "ChatChip"
	chat.mouse_filter = Control.MOUSE_FILTER_STOP
	chat.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chat.gui_input.connect(_tap(func(): chat_requested.emit()))
	var chat_label := UIUtil.label("แชท", &"HudLabel")
	chat_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	chat.add_child(chat_label)
	row.add_child(chat)
	# Who else is playing: the world players online plus the hero; a tap opens the registry.
	var online := UIUtil.panel(&"HudPanel")
	online.name = "OnlineChip"
	online.mouse_filter = Control.MOUSE_FILTER_STOP
	online.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	online.gui_input.connect(_tap(func(): registry_requested.emit()))
	var online_row := UIUtil.hbox(6)
	online_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	online.add_child(online_row)
	var dot := UIUtil.label("●", &"HudLabel")
	dot.add_theme_color_override("font_color", Color("6dff9a"))
	online_row.add_child(dot)
	_online_label = UIUtil.label("", &"HudLabel")
	online_row.add_child(_online_label)
	row.add_child(online)
	# The friends online now, with a red dot while someone waits for an answer.
	var friends := UIUtil.panel(&"HudPanel")
	friends.name = "FriendsChip"
	friends.mouse_filter = Control.MOUSE_FILTER_STOP
	friends.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	friends.gui_input.connect(_tap(func(): friends_requested.emit()))
	var friends_row := UIUtil.hbox(6)
	friends_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	friends.add_child(friends_row)
	_friends_label = UIUtil.label("เพื่อน", &"HudLabel")
	_friends_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	friends_row.add_child(_friends_label)
	_friends_dot = UIUtil.label("●", &"HudLabel")
	_friends_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_friends_dot.add_theme_color_override("font_color", UIPalette.DANGER)
	_friends_dot.visible = false
	friends_row.add_child(_friends_dot)
	row.add_child(friends)
	var money := UIUtil.panel(&"HudPanel")
	money.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var money_row := UIUtil.hbox(6)
	money_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	money.add_child(money_row)
	money_row.add_child(UIUtil.texture_rect(load("res://assets/icons/ui/coin.svg"), Vector2(26, 26)))
	_gold_label = UIUtil.label("0", &"HudLabel")
	money_row.add_child(_gold_label)
	row.add_child(money)
	var menu := UIUtil.icon_button("res://assets/icons/ui/menu.svg", Vector2(76, 76))
	menu.pressed.connect(func(): menu_requested.emit(&"inventory"))
	row.add_child(menu)
	# A red dot on the menu while a daily / weekly quest or a pass tier waits (DailyPass).
	pass_dot = UIUtil.label("●", &"HudLabel")
	pass_dot.name = "PassDot"
	pass_dot.add_theme_color_override("font_color", UIPalette.DANGER)
	pass_dot.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	pass_dot.add_theme_constant_override("outline_size", 4)
	pass_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pass_dot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pass_dot.offset_left = -22
	pass_dot.offset_top = -6
	pass_dot.visible = false
	menu.add_child(pass_dot)
	_zone_label = UIUtil.label("", &"SmallLabel", HORIZONTAL_ALIGNMENT_RIGHT)
	_zone_label.anchor_left = 1.0
	_zone_label.anchor_right = 1.0
	_zone_label.offset_left = -480
	_zone_label.offset_top = 90
	_zone_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.9))
	_zone_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	_zone_label.add_theme_constant_override("outline_size", 6)
	_zone_label.offset_right = -160
	frame.add_child(_zone_label)


func _build_action_buttons(frame: Control) -> void:
	# Everything is positioned from the bottom-right corner.
	attack_button = TouchButton.new()
	attack_button.radius = ATTACK_RADIUS
	attack_button.icon = load("res://assets/icons/ui/fight.svg")
	attack_button.accent = UIPalette.ORANGE
	attack_button.toggle_mode = false
	_place_corner(attack_button, Vector2(-30, -30), ATTACK_RADIUS)
	attack_button.pressed.connect(func(): if hero: hero.tap_attack())
	frame.add_child(attack_button)

	for i in ClassData.BAR:
		var slot := SkillSlot.new()
		slot.buff_slot = ClassData.is_buff_index(i)
		slot.slot_number = i - ClassData.SLOTS + 1 if slot.buff_slot else i + 1
		# No name under the medallion on the field: it was too small to read on a phone
		# (the illustration, the number and the MP cost say which skill it is).
		slot.show_name = false
		slot.pressed.connect(func(): if hero: hero.use_skill(i))
		frame.add_child(slot)
		skill_slots.append(slot)

	hp_potion = _small_button("res://assets/icons/ui/heart_potion.svg", UIPalette.DANGER, Vector2.ZERO)
	hp_potion.pressed.connect(func(): if hero: hero.use_potion("hp"))
	frame.add_child(hp_potion)
	mp_potion = _small_button("res://assets/icons/ui/mana_potion.svg", UIPalette.SP, Vector2.ZERO)
	mp_potion.pressed.connect(func(): if hero: hero.use_potion("mp"))
	frame.add_child(mp_potion)
	auto_button = _small_button("", UIPalette.SUCCESS, Vector2.ZERO)
	auto_button.toggle_mode = true
	auto_button.text = "ออโต้"
	auto_button.font_size_override = 17
	auto_button.pressed.connect(func(): if hero: hero.toggle_auto())
	frame.add_child(auto_button)
	target_button = _small_button("res://assets/icons/ui/target.svg", UIPalette.GOLD, Vector2.ZERO)
	target_button.pressed.connect(func(): if hero: hero.cycle_target())
	frame.add_child(target_button)
	raven_button = _small_button("", Color("8a4dff"), Vector2.ZERO)
	raven_button.toggle_mode = true
	raven_button.text = "อีกา"
	raven_button.font_size_override = 17
	raven_button.visible = false
	raven_button.pressed.connect(func():
		if hero and hero.raven:
			hero.set_raven_attack(not hero.raven.attack)
			Game.say("อีกา: %s" % ("บุกโจมตีเอง" if hero.raven.attack else "กลับมาเกาะแขน"), &"info"))
	frame.add_child(raven_button)
	# Violet like the raven button, with a raven over the mode name, so it never
	# reads as the auto-hunt button beside it.
	raven_mode_button = _small_button("res://assets/icons/ui/raven.svg", Color("8a4dff"), Vector2.ZERO)
	raven_mode_button.text = DarkRaven.MODE_NAMES[DarkRaven.Mode.AUTO]
	raven_mode_button.font_size_override = 13
	raven_mode_button.visible = false
	raven_mode_button.pressed.connect(func():
		if hero and hero.raven:
			hero.set_raven_mode((hero.raven.mode + 1) % 3)
			raven_mode_button.text = DarkRaven.MODE_NAMES[hero.raven.mode]
			Game.say("อีกา: %s" % RAVEN_MODE_TIPS[hero.raven.mode], &"info"))
	frame.add_child(raven_mode_button)

	# บัฟทีม: only in a guild war, left of the target button (_layout_actions).
	team_buff_button = TouchButton.new()
	team_buff_button.name = "TeamBuffButton"
	team_buff_button.radius = TEAM_BUFF_RADIUS
	team_buff_button.accent = GuildWarMatch.PARTY_COLOR
	team_buff_button.text = TEAM_BUFF_LABEL
	team_buff_button.font_size_override = 16
	team_buff_button.visible = false
	team_buff_button.pressed.connect(press_team_buff)
	frame.add_child(team_buff_button)

	# รวมพล: left of บัฟทีม, while an AI Dark Lord is in the party (_update_rally).
	rally_button = TouchButton.new()
	rally_button.name = "RallyButton"
	rally_button.radius = TEAM_BUFF_RADIUS
	rally_button.accent = Color("8a4dff")
	rally_button.text = RALLY_LABEL
	rally_button.font_size_override = 16
	rally_button.visible = false
	rally_button.pressed.connect(press_rally)
	frame.add_child(rally_button)

	interact_button = TouchButton.new()
	interact_button.radius = 52.0
	interact_button.icon = load("res://assets/icons/ui/interact.svg")
	interact_button.accent = UIPalette.ORANGE
	interact_button.text = "คุย"
	_place_corner(interact_button, Vector2(-30, -30), 52.0)
	interact_button.pressed.connect(func(): interact_pressed.emit())
	frame.add_child(interact_button)


const TEAM_BUFF_LABEL := "บัฟทีม"
const RALLY_LABEL := "รวมพล"
## 60 px across: a thumb's size on a phone.
const TEAM_BUFF_RADIUS := 30.0
const TEAM_BUFF_SPACING := 72.0


## Positions are calculated together so every skill retains its own touch area.
## The virtual canvas expands beyond 1280 x 720 on wide phones/tablets.
static func action_layout(canvas_size: Vector2) -> Dictionary:
	var spacing := clampf((canvas_size.x - 550.0) / float(ClassData.SLOTS - 1), 80.0, SKILL_SPACING)
	var centers: Array[Vector2] = []
	for i in ClassData.SLOTS:
		centers.append(Vector2(SKILL_ROW_RIGHT - (ClassData.SLOTS - 1 - i) * spacing, SKILL_ROW_Y))
	# The potions, auto, target and the raven's two buttons in one row just above the
	# skill row, over its right-hand slots (the owner's layout: the right edge under the
	# minimap stays free for the event box), close together so the three buff slots fit in
	# the same row over skills 1-3.
	var row_y := SKILL_ROW_Y - SKILL_RADIUS - UTILITY_ROW_GAP - 28.0
	var utility: Array[Vector2] = []
	for k in 4:
		utility.append(Vector2(SKILL_ROW_RIGHT - UTILITY_SPACING * k, row_y))
	var raven := Vector2(SKILL_ROW_RIGHT - UTILITY_SPACING * 4.0, row_y)
	var raven_mode := Vector2(SKILL_ROW_RIGHT - UTILITY_SPACING * 5.0, row_y)
	var buffs: Array[Vector2] = []
	for i in ClassData.BUFF_SLOTS:
		buffs.append(Vector2(centers[i].x, row_y - 2.0))
	# A second row, only while they show: บัฟทีม over the HP potion, รวมพล beside it.
	var row2_y := row_y - 28.0 - UTILITY_ROW_GAP - TEAM_BUFF_RADIUS
	var team_buff := Vector2(utility[0].x, row2_y)
	var rally := Vector2(utility[0].x - TEAM_BUFF_SPACING, row2_y)
	return {"skills": centers, "buffs": buffs, "skill_spacing": spacing, "utility": utility, "raven": raven, "raven_mode": raven_mode, "attack": Vector2(-84, -84), "team_buff": team_buff, "rally": rally}


func _layout_actions() -> void:
	if attack_button == null or skill_slots.size() != ClassData.BAR:
		return
	var positions := action_layout(_frame.size)
	for i in skill_slots.size():
		var slot := skill_slots[i]
		slot.radius = BUFF_RADIUS if slot.buff_slot else SKILL_RADIUS
		slot.name_width = minf(86.0, positions.skill_spacing - 6.0)
		slot.queue_redraw()
		var at: Vector2 = positions.buffs[i - ClassData.SLOTS] if slot.buff_slot else positions.skills[i]
		_place_corner(slot, at + Vector2.ONE * slot.radius, slot.radius)
	var utilities := [hp_potion, mp_potion, auto_button, target_button]
	for i in utilities.size():
		var button: TouchButton = utilities[i]
		_place_corner(button, positions.utility[i] + Vector2.ONE * button.radius, button.radius)
	# The raven's buttons follow on in the same row.
	_place_corner(raven_button, positions.raven + Vector2.ONE * raven_button.radius, raven_button.radius)
	_place_corner(raven_mode_button, positions.raven_mode + Vector2.ONE * raven_mode_button.radius, raven_mode_button.radius)
	_place_corner(team_buff_button, positions.team_buff + Vector2.ONE * TEAM_BUFF_RADIUS, TEAM_BUFF_RADIUS)
	_place_corner(rally_button, positions.rally + Vector2.ONE * TEAM_BUFF_RADIUS, TEAM_BUFF_RADIUS)
	_place_corner(attack_button, positions.attack + Vector2.ONE * ATTACK_RADIUS, ATTACK_RADIUS)
	_place_corner(interact_button, positions.attack + Vector2.ONE * interact_button.radius, interact_button.radius)
	# The world chat sits between the joystick's resting ring and the first skill slot,
	# whatever the screen's width (a narrow screen gets a narrower chat).
	if world_chat != null:
		var first: Vector2 = positions.skills[0]
		# Just past the joystick's ring, which is placed on the screen while the chat
		# lives in the safe-area frame.
		var after_stick := 250.0
		if joystick != null:
			after_stick = joystick.global_position.x + joystick.rest_offset.x + joystick.base_radius + CHAT_STICK_GAP - _frame.global_position.x
		world_chat.offset_left = after_stick
		world_chat.offset_right = maxf(_frame.size.x + first.x - SKILL_SLOT_CLEAR, after_stick + 160.0)
		_apply_chat_height()


## The left column nearer the screen's left edge. A phone held sideways keeps the
## notch's inset on the left only when the notch may be there (the page reports the
## full inset on the notch side, a third on the other, the same on both when it cannot
## tell). The notch covers the middle of that edge, not its top: the hero panel and the
## buffs move LEFT_TOP_KEEP of the way into the inset; the party cards and gear chips,
## level with the notch, stay clear of it on that side.
func _place_left_column() -> void:
	var safe := _frame.get_parent() as SafeAreaContainer
	if safe == null or _status_column == null:
		return
	var left := float(safe.get_theme_constant("margin_left") - safe.min_margin)
	var right := float(safe.get_theme_constant("margin_right") - safe.min_margin)
	var notch_left := left > 1.0 and left >= right - 1.0
	var shift := roundf(left * (1.0 - LEFT_TOP_KEEP)) if notch_left else 0.0
	if not is_equal_approx(_status_column.offset_left, -shift):
		_status_column.offset_left = -shift
		_status_column.offset_right = -shift
		_party_indent.add_theme_constant_override("margin_left", int(shift))


## The world chat keeps clear of the party cards: when the left column (buffs, party
## cards, wing chips) reaches down into the chat's box, the chat gets shorter, down to
## CHAT_MIN_HEIGHT. Runs with the 20 Hz refresh, as cards come and go.
func _fit_chat() -> void:
	if world_chat == null or _status_column == null:
		return
	var column_bottom := 0.0
	for child in _status_column.get_children():
		var control := child as Control
		if control != null and control.visible and control.size.y > 0.0:
			column_bottom = maxf(column_bottom, control.get_global_rect().end.y - _frame.global_position.y)
	var chat_bottom := _frame.size.y + world_chat.offset_bottom
	var height := clampf(chat_bottom - column_bottom - CHAT_CARD_GAP, CHAT_MIN_HEIGHT, WorldChat.HEIGHT)
	if not is_equal_approx(height, _chat_height):
		_chat_height = height
		_apply_chat_height()


func _apply_chat_height() -> void:
	world_chat.custom_minimum_size = Vector2(0.0, _chat_height)
	world_chat.offset_top = world_chat.offset_bottom - _chat_height
	world_chat.size = Vector2(world_chat.offset_right - world_chat.offset_left, _chat_height)


func _place_corner(control: Control, offset_from_corner: Vector2, r: float) -> void:
	control.anchor_left = 1.0
	control.anchor_right = 1.0
	control.anchor_top = 1.0
	control.anchor_bottom = 1.0
	control.offset_left = offset_from_corner.x - r * 2.0
	control.offset_right = offset_from_corner.x
	control.offset_top = offset_from_corner.y - r * 2.0
	control.offset_bottom = offset_from_corner.y


## Small round button centred [param center_rel] from the bottom-right corner.
func _small_button(icon_path: String, accent: Color, center_rel: Vector2) -> TouchButton:
	var b := TouchButton.new()
	b.radius = 28.0
	if ResourceLoader.exists(icon_path):
		b.icon = load(icon_path)
	b.accent = accent
	_place_corner(b, center_rel + Vector2(28, 28), 28.0)
	return b


func _build_banner(frame: Control) -> void:
	_build_boss_bar(frame)
	_build_call(frame)
	_banner = UIUtil.label("", &"TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_banner.add_theme_font_size_override("font_size", 28)
	_banner.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.anchor_left = 0.33
	_banner.anchor_right = 0.70
	_banner.anchor_top = 0.0
	_banner.anchor_bottom = 0.0
	_banner.offset_top = BANNER_TOP
	_banner.offset_bottom = BANNER_TOP + 70.0
	_banner.modulate.a = 0.0
	frame.add_child(_banner)


## The weekly rare collection's drop pop-up (WeeklyDropPopup): centred a little under the
## hero, clear of the toasts at the top, the joystick and the skill buttons.
func _build_weekly_popup(frame: Control) -> void:
	weekly_popup = WeeklyDropPopup.new()
	weekly_popup.anchor_left = 0.5
	weekly_popup.anchor_right = 0.5
	weekly_popup.anchor_top = WEEKLY_POPUP_TOP
	weekly_popup.anchor_bottom = WEEKLY_POPUP_TOP
	weekly_popup.offset_left = -WeeklyDropPopup.WIDTH * 0.5
	weekly_popup.offset_right = WeeklyDropPopup.WIDTH * 0.5
	weekly_popup.offset_bottom = WeeklyDropPopup.HEIGHT
	frame.add_child(weekly_popup)


## The announcement strip: centred, never wider than the gap between the hero panel and
## the top-right column, so it stays clear of both on a phone.
func _build_announce(frame: Control) -> void:
	announce = AnnounceBanner.new()
	announce.anchor_left = 0.5
	announce.anchor_right = 0.5
	announce.offset_left = -ANNOUNCE_WIDTH * 0.5
	announce.offset_right = ANNOUNCE_WIDTH * 0.5
	announce.offset_top = ANNOUNCE_TOP
	announce.offset_bottom = ANNOUNCE_TOP + AnnounceBanner.HEIGHT
	frame.add_child(announce)


func _build_death_overlay() -> void:
	_death_panel = ColorRect.new()
	_death_panel.color = Color(0.25, 0.0, 0.02, 0.62)
	_death_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_death_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_death_panel.visible = false
	_root.add_child(_death_panel)
	var label := UIUtil.label("คุณพ่ายแพ้…", &"TitleLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_death_title = label
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.offset_left = -300
	label.offset_right = 300
	label.offset_top = -50
	_death_panel.add_child(label)
	var sub := UIUtil.label("กำลังกลับหมู่บ้านเพื่อพักฟื้น", &"HeaderLabel", HORIZONTAL_ALIGNMENT_CENTER)
	_death_sub = sub
	sub.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	sub.offset_left = -300
	sub.offset_right = 300
	sub.offset_top = 30
	_death_panel.add_child(sub)


func _bar(variation: StringName, height: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.theme_type_variation = variation
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, height)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return bar


## On a phone one tap arrives twice (the touch and the mouse click Godot emulates
## from it), so presses closer together than TAP_DEDUP_MS count once; otherwise a
## toggle such as the mount chip turns on and straight back off.
const TAP_DEDUP_MS := 250


func _tap(callback: Callable) -> Callable:
	var last := [-TAP_DEDUP_MS]
	return func(event: InputEvent):
		if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
				or (event is InputEventScreenTouch and event.pressed):
			var now := Time.get_ticks_msec()
			if now - int(last[0]) < TAP_DEDUP_MS:
				return
			last[0] = now
			AudioManager.play_ui(&"ui_click")
			callback.call()


func _unhandled_input(event: InputEvent) -> void:
	if hero == null or not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.physical_keycode:
		KEY_SPACE, KEY_F:
			if interact_button.visible:
				interact_pressed.emit()
			else:
				hero.tap_attack()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8:
			hero.use_skill(event.physical_keycode - KEY_1)
		KEY_Z, KEY_X, KEY_V:
			hero.use_skill(ClassData.SLOTS + [KEY_Z, KEY_X, KEY_V].find(event.physical_keycode))
		KEY_H:
			hero.use_potion("hp")
		KEY_M:
			hero.use_potion("mp")
		KEY_TAB, KEY_R:
			hero.cycle_target()
		KEY_I:
			menu_requested.emit(&"inventory")
		KEY_K:
			menu_requested.emit(&"skills")
		KEY_C:
			menu_requested.emit(&"character")
		KEY_J:
			menu_requested.emit(&"quests")


## A chip a thumb can hit: it takes the taps just above and below its thin plate too.
class TapChip extends PanelContainer:
	func _has_point(point: Vector2) -> bool:
		return Rect2(Vector2.ZERO, size).grow_individual(4.0, 10.0, 4.0, 14.0).has_point(point)


## The buff lanes on the field HUD as one compact block: the lanes (own, from friends,
## the song, summons) side by side and wrapping, each a short two-line label ("ใช้เอง /
## 1/2") and a row of round icons with the seconds left on each icon (no buff names).
class CompactTimers extends TimerBars:
	const LABELS := {"self": "ใช้เอง", "ally": "เพื่อน", "song": "เพลง", "summon": "อัญเชิญ"}
	var _flow: HFlowContainer

	func _ready() -> void:
		super()
		_flow = HFlowContainer.new()
		_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_flow.add_theme_constant_override("h_separation", 8)
		_flow.add_theme_constant_override("v_separation", 4)
		add_child(_flow)
		for group in _rows:
			var row: HBoxContainer = _rows[group]
			row.add_theme_constant_override("separation", 3)
			remove_child(row)
			_flow.add_child(row)
			var label := row.get_child(0) as Label
			label.custom_minimum_size = Vector2.ZERO
			label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size", 12)
			label.add_theme_constant_override("line_spacing", -4)
			label.add_theme_color_override("font_color", Color.WHITE)
			label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
			label.add_theme_constant_override("outline_size", 5)
		_summon_flow.size_flags_horizontal = Control.SIZE_FILL

	func update_entries(entries: Array, delta: float) -> void:
		var seen := {}
		var groups := {}
		for entry in entries:
			var id := String(entry.id)
			var group := "summon" if String(entry.kind) == "summon" else ("song" if bool(entry.get("song", false)) else ("ally" if bool(entry.ally) else "self"))
			seen[id] = true
			groups[group] = int(groups.get(group, 0)) + 1
			if not _chips.has(id):
				var chip := BuffChip.new()
				if group == "summon":
					_summon_flow.add_child(chip)
				else:
					_rows[group].add_child(chip)
				_chips[id] = chip
			if group == "summon":
				_summon_flow.move_child(_chips[id], int(groups[group]) - 1)
			else:
				_rows[group].move_child(_chips[id], int(groups[group]))
			(_chips[id] as TimerChip).show_values(entry, delta)
		for id in _chips.keys():
			if not seen.has(id):
				(_chips[id] as Control).hide()
				(_chips[id] as Control).queue_free()
				_chips.erase(id)
		for group in _rows:
			_rows[group].visible = groups.has(group)
			var limit := BuffBook.SONG_LIMIT if group == "song" else BuffBook.own_limit(Game.profile.get("class", "") if Game.has_profile else "")
			var n := int(groups.get(group, 0))
			if group == "summon":
				_rows[group].get_child(0).text = LABELS[group]
			elif group == "ally":
				_rows[group].get_child(0).text = "%s\n%d" % [LABELS[group], n]
			else:
				_rows[group].get_child(0).text = "%s\n%d/%d" % [LABELS[group], n, limit]
			if group != "summon":
				# Stacked like cards past TimerBars.STACK_AT icons: the label keeps clear
				# of the first icon and only the top (newest) icon shows its seconds.
				var gap := TimerBars.stack_gap(n, BuffChip.DIAMETER + 2.0, 3)
				var row: HBoxContainer = _rows[group]
				row.add_theme_constant_override("separation", gap)
				var label := row.get_child(0) as Label
				label.custom_minimum_size.x = 0.0 if gap >= 0 else 40.0 - float(gap)
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if gap >= 0 else HORIZONTAL_ALIGNMENT_LEFT
				for i in range(1, row.get_child_count()):
					var chip := row.get_child(i) as BuffChip
					if chip != null:
						var was := chip.covered
						chip.covered = gap < 0 and i < row.get_child_count() - 1
						if was != chip.covered:
							chip.queue_redraw()
		visible = not _chips.is_empty()


## One buff on the field HUD: the round icon with its unwinding ring, the seconds left
## in white with a dark outline on the icon's lower edge, the friend's "+" (or the
## summons' count) at its upper / lower right. No name: the icon says which buff.
class BuffChip extends TimerChip:
	## 34 px: own, friends' and the song's buffs fit one row under the hero panel.
	const DIAMETER := 34.0
	## Under the next icon of a stacked lane: no seconds / "+" (the top icon shows its own).
	var covered := false

	func show_values(entry: Dictionary, delta: float) -> void:
		super.show_values(entry, delta)
		custom_minimum_size = Vector2(DIAMETER + 2.0, DIAMETER + 4.0)

	func _draw() -> void:
		var c := Vector2(size.x * 0.5, DIAMETER * 0.5 + 1.0)
		var warn := ratio < WARN_RATIO
		var r := DIAMETER * 0.5 * (1.0 + (0.05 * sin(_pulse) if warn else 0.0))
		var ring_color := accent
		if warn:
			ring_color = accent.lerp(Color("ff3a2a"), 0.6 + 0.4 * (0.5 + 0.5 * sin(_pulse)))
		draw_circle(c + Vector2(0, 3), r, Color(0, 0, 0, 0.3))
		draw_circle(c, r, Color(0.03, 0.06, 0.17, 0.88))
		draw_arc(c, r - 1.5, 0.0, TAU, 48, Color(1, 1, 1, 0.14), 2.5, true)
		if ratio > 0.002:
			draw_arc(c, r - 1.5, -PI * 0.5, -PI * 0.5 + TAU * ratio, 64, ring_color, 3.0, true)
		draw_circle(c, r - 4.0, Color(accent.r, accent.g, accent.b, 0.16))
		if _illustration:
			var extent := Vector2.ONE * (r - 4.0) * 2.0
			draw_texture_rect(_illustration, Rect2(c - extent * 0.5, extent), false)
		else:
			_draw_glyph(c + Vector2(0, -5), 9.0, accent.lerp(Color.WHITE, 0.35))
		var font := get_theme_default_font()
		if font != null and not covered:
			var font_size := 13
			var width := font.get_string_size(time_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			var at := Vector2(c.x - width * 0.5, c.y + r - 3.0)
			draw_string_outline(font, at, time_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 6, Color(0, 0, 0, 0.92))
			draw_string(font, at, time_text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, ring_color.lerp(Color.WHITE, 0.6) if warn else Color.WHITE)
		if ally and not covered:
			draw_circle(c + Vector2(r * 0.74, -r * 0.74), 6.5, Color("5aff9a"))
			_text("+", c + Vector2(r * 0.74, -r * 0.74 + 4.5), 12, Color(0.02, 0.1, 0.05))
		if summon and count > 1:
			draw_circle(c + Vector2(r * 0.74, -r * 0.74), 9.0, Color(0.05, 0.1, 0.3))
			_text("×%d" % count, c + Vector2(r * 0.74, -r * 0.74 + 5), 12, Color.WHITE)
