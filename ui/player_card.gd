class_name PlayerCard
extends CanvasLayer
## The card of a world player the hero tapped (walk up to someone, tap them): name, guild,
## class, level and play style, and the party buttons. A stranger asks to join the hero's
## party here (Game.party_invite) and answers above its head; a member can change its
## stance or be let go. The game keeps running while the card is up; it closes when the
## player is gone, out of reach or a screen opens.

signal closed()

## How near the hero must be to talk to someone (metres).
const RANGE := 12.0
const YES := ["ได้เลย ไปด้วยกัน!", "โอเค ลุยกัน!", "ยินดีเลย ไปกัน!", "จัดไป!"]
const FRIENDS := ["รับแอดแล้วนะ!", "เป็นเพื่อนกันแล้ว!", "ยินดีที่ได้เป็นเพื่อนกัน!"]
const BYE := ["ไว้เจอกันใหม่นะ!", "ขอบคุณที่ชวนนะ!", "ไปล่าต่อแล้วนะ!"]

var is_open := false
var player: FieldPlayer
var hero: Hero
var _root: Control
var _body: VBoxContainer


func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.visible = false
	add_child(_root)
	var panel := UIUtil.panel(&"GlassPanel")
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.offset_left = -300
	panel.offset_right = 300
	panel.offset_top = 104
	_root.add_child(panel)
	_body = UIUtil.vbox(8)
	panel.add_child(_body)
	Game.party_roster_changed.connect(func():
		if is_open:
			_build())


## A player said yes to being friends (FriendsScreen): the one on the card says so too.
func friend_accepted(i: int) -> void:
	if is_open and is_instance_valid(player) and player.world_index == i:
		player.say(FRIENDS[randi() % FRIENDS.size()], Color("8ff0ff"))
		_build()


## Whether `p` stands close enough to the hero to be talked to.
static func in_reach(p: FieldPlayer, h: Hero) -> bool:
	if p == null or h == null or not is_instance_valid(p) or not is_instance_valid(h):
		return false
	var d := p.global_position - h.global_position
	d.y = 0.0
	return d.length() <= RANGE


func open_card(p: FieldPlayer, h: Hero) -> void:
	player = p
	hero = h
	is_open = true
	_root.visible = true
	AudioManager.play_ui(&"ui_open")
	_build()
	UIUtil.pop_in(_root.get_child(0) as Control)


func close_card() -> void:
	if not is_open:
		return
	is_open = false
	_root.visible = false
	player = null
	UIUtil.clear(_body)
	closed.emit()


func _process(_delta: float) -> void:
	if not is_open:
		return
	# A screen opened over the world (they no longer pause it) closes the card too.
	var main := get_tree().current_scene
	var screen_up := main != null and main.has_method("_screen_open") and bool(main.call("_screen_open"))
	if get_tree().paused or screen_up or not is_instance_valid(player) or player.is_queued_for_deletion() or not player.visible \
			or not is_instance_valid(hero) or player.global_position.distance_to(hero.global_position) > RANGE * 1.6:
		close_card()


func _build() -> void:
	if not is_instance_valid(player):
		close_card()
		return
	UIUtil.clear(_body)
	var i := player.world_index
	var s := WorldPlayers.state(i, WorldPresence.clock())
	var g := int(s.guild)
	var head := UIUtil.hbox(10)
	_body.add_child(head)
	var title := UIUtil.label(("[%s] %s" % [WorldPlayers.guild_name(g), s.name]) if g > 0 else String(s.name), &"HeaderLabel")
	title.add_theme_color_override("font_color", WorldPlayers.GUILD_COLORS.get(g, Color.WHITE))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var shut := UIUtil.button("ปิด", &"", Vector2(110, 54))
	shut.name = "Close"
	shut.pressed.connect(close_card)
	head.add_child(shut)
	var style := String(WorldPlayers.STYLES[String(s.style)].label)
	var line := UIUtil.label("%s · %s · %s" % [ClassData.get_class_data(StringName(s["class"])).name, WorldPlayers.level_text(s), style], &"BoldLabel")
	_body.add_child(line)
	var god := WorldPlayers.god_title(s)
	if god != "":
		var god_line := UIUtil.label("✦ %s ✦" % god, &"BoldLabel")
		god_line.name = "GodTitle"
		god_line.add_theme_color_override("font_color", Color("ffe27a"))
		_body.add_child(god_line)
	# The week's หนึ่งในใต้หล้า (MazeCrown): its crown title and costume, and until when.
	if MazeCrown.ai_holds(i):
		var crown := MazeCrown.holder()
		var crown_line := UIUtil.label("%s %s %s · %d คิล · ชุด%s · %s" % [MazeCrown.CROWN, MazeCrown.TITLE_NAME, MazeCrown.CROWN, int(crown.get("kills", 0)), MazeCrown.COSTUME_NAME, MazeCrown.left_text(int(crown.get("until", 0)))], &"BoldLabel")
		crown_line.name = "CrownTitle"
		crown_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		crown_line.add_theme_color_override("font_color", MazeCrown.COLOR)
		crown_line.add_theme_color_override("font_outline_color", MazeCrown.EDGE)
		crown_line.add_theme_constant_override("outline_size", 6)
		_body.add_child(crown_line)
	# What it really wears (WorldGear: the same pieces its fighter and its body use).
	var gear_text := gear_lines(i, WorldPresence.clock())
	if gear_text != "":
		var gear_line := UIUtil.label(gear_text, &"SmallLabel")
		gear_line.name = "Gear"
		gear_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_body.add_child(gear_line)
	var team: Array = s.get("party_members", [])
	if not team.is_empty() and int(s.get("party_leader", -1)) >= 0:
		var names: Array[String] = []
		for k in team:
			names.append(String(WorldPlayers.entry(int(k)).name))
		var party_line := UIUtil.label("ปาร์ตี้ของ %s · %d คน: %s" % [WorldPlayers.entry(int(s.party_leader)).name, team.size(), ", ".join(names)], &"SmallLabel")
		party_line.name = "AiParty"
		party_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		party_line.add_theme_color_override("font_color", Color("7dff8a"))
		_body.add_child(party_line)
	var member := Game.in_party(i)
	var note := ""
	if member:
		note = "อยู่ในปาร์ตี้ของคุณ · แบ่ง EXP กันทุกตัวที่ล้มได้"
	elif Game.party().size() >= Game.PARTY_MAX:
		note = "ปาร์ตี้ของคุณเต็มแล้ว (ปาร์ตี้ละ %d คนรวมคุณ)" % Game.PARTY_SIZE
	else:
		var mate := Game.guild() > 0 and g == Game.guild()
		if mate:
			note = "เพื่อนร่วมกิลด์ ชวนได้เสมอ"
		elif int(Game.profile.level) >= Game.MAX_LEVEL:
			note = "ระดับดาว (Lv.100) ชวนกันได้ทุกคนที่ Lv.100 ไม่จำกัดดาว · เลเวลต่ำกว่าต้องห่างไม่เกิน %d" % Game.PARTY_LEVEL_GAP
		else:
			note = "ชวนได้ถ้าเลเวลห่างจากคุณไม่เกิน %d" % Game.PARTY_LEVEL_GAP
	var hint := UIUtil.label(note, &"SmallLabel")
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(hint)
	var row := UIUtil.hbox(10)
	_body.add_child(row)
	if member:
		var k := Game.world_party.find(i)
		var stance := String(Game.party()[k].get("stance", "follow"))
		var stance_button := UIUtil.button("ท่าที: %s" % Game.STANCE_NAMES.get(stance, stance), &"", Vector2(220, 60))
		stance_button.name = "Stance"
		stance_button.pressed.connect(func():
			Game.cycle_stance(Game.world_party.find(i))
			_build())
		row.add_child(stance_button)
		var leave := UIUtil.button("ออกจากปาร์ตี้", &"", Vector2(220, 60))
		leave.name = "Leave"
		leave.pressed.connect(func():
			var who := player
			Game.party_kick(i, "%s ออกจากปาร์ตี้แล้ว" % s.name)
			if is_instance_valid(who):
				who.say(BYE[randi() % BYE.size()]))
		row.add_child(leave)
	else:
		var invite := UIUtil.button("ชวนเข้าปาร์ตี้", &"PrimaryButton", Vector2(240, 60))
		invite.name = "Invite"
		invite.disabled = Game.party().size() >= Game.PARTY_MAX
		invite.pressed.connect(invite_party)
		row.add_child(invite)
	# Talk to them (AI chat), and a stall keeper's wares.
	var talk_row := UIUtil.hbox(10)
	_body.add_child(talk_row)
	var talk := UIUtil.button("คุย", &"", Vector2(160, 60))
	talk.name = "Talk"
	talk.pressed.connect(talk_to)
	talk_row.add_child(talk)
	talk_row.add_child(FriendsScreen.add_button(i, _build, Vector2(180, 60)))
	if String(s.get("doing", "")) == "stall" and not member:
		var wares := UIUtil.button("ดูร้าน", &"PrimaryButton", Vector2(200, 60))
		wares.name = "Stall"
		wares.pressed.connect(open_stall)
		talk_row.add_child(wares)


## World player i's gear at real time t as the card shows it: each worn piece with its +,
## the wings, the 250★ set and divine pieces, the mount (WorldGear.gear).
static func gear_lines(i: int, t: float) -> String:
	var g := WorldGear.gear(i, t)
	var parts: PackedStringArray = []
	for slot in ["weapon", "armor", "helm", "boots", "ring", "amulet"]:
		var piece: Dictionary = g.get(slot, {})
		if String(piece.get("name", "")) == "":
			continue
		var plus := int(piece.get("plus", 0))
		parts.append("%s: %s%s" % [ItemData.SLOT_NAMES[slot], piece.name, " +%d" % plus if plus > 0 else ""])
	var wings: Dictionary = g.get("wings", {})
	if int(wings.get("tier", 0)) > 0:
		parts.append("ปีก: %s%s" % [wings.name, " +%d" % int(wings.plus) if int(wings.get("plus", 0)) > 0 else ""])
	if int(g.get("set_pieces", 0)) > 0:
		parts.append("%s %d/%d ชิ้น" % [g.set_name, int(g.set_pieces), SetGearData.SLOTS.size()])
	if int(g.get("divine_pieces", 0)) > 0:
		parts.append("ชุดเทพ %d/%d ชิ้น" % [int(g.divine_pieces), DivineGearData.SLOTS.size()])
	var mount: Dictionary = g.get("mount", {})
	if not mount.is_empty():
		parts.append("สัตว์ขี่: %s Lv.%d" % [mount.name, int(mount.level)])
	# The stars it bought at the Skill Master.
	var skills := WorldPlayers.skill_summary(i, t)
	if int(skills.skills) > 0:
		parts.append("สกิล: %d สกิล ดาวรวม %d/%d" % [int(skills.skills), int(skills.stars), int(skills.max)])
	return " · ".join(parts)


## Opens the typing bar to talk to the player on the card (AiChat).
func talk_to() -> void:
	if not is_instance_valid(player):
		return
	var main := get_parent()
	if main != null and "ai_chat" in main and main.ai_chat != null:
		main.ai_chat.talk_to(player.world_index)


## Opens a stall keeper's wares (ShopScreen.open_stall).
func open_stall() -> void:
	if not is_instance_valid(player):
		return
	var i := player.world_index
	var main := get_parent()
	close_card()
	if main != null and "shop" in main and main.shop != null and main.shop.has_method("open_stall"):
		main.shop.open_stall(i)


## Asks the player on the card to join; it answers above its head.
func invite_party() -> String:
	if not is_instance_valid(player):
		return "ไม่พบผู้เล่น"
	var who := player
	var why := Game.party_invite(who.world_index)
	if why == "":
		who.say(YES[randi() % YES.size()], Color("8ff0ff"))
	else:
		if why.contains("เลเวล"):
			who.say("เลเวลห่างกันไปหน่อยนะ ไว้คราวหน้า!", Color("ffb0b0"))
		elif why.contains("ตี้กับ"):
			who.say("ขอโทษนะ ตี้กับเพื่อนอยู่ ไว้รอบหน้านะ!", Color("ffe0a0"))
		Game.say(why, &"warning")
	if is_open:
		_build()
	return why
