class_name SkillBarView
extends RefCounted
## The game menu's skill page (GameMenu "skills"): the bar's 11 slots fixed at the top
## (three buff slots in gold, eight for attacks, summons, songs and the Priest's heals in
## blue), a hint line, the tabs สกิลต่อสู้ / สกิลบัฟ / ติดตัว and two columns of skill
## cards with one button, ใส่ or ถอด. A slot tapped is picked and ใส่ puts the skill
## there; with none picked it takes the first empty slot. A second slot of the same kind
## tapped swaps the two. A card tapped opens its full details under its row.
## [param state] ({tab, slot, open}) belongs to the menu and survives its rebuilds;
## `refresh.call(to_top)` rebuilds the page.

const BUFF_COLOR := Color("ffcf5a")
const SKILL_COLOR := Color("7fb8ff")
const TABS := [["fight", "สกิลต่อสู้"], ["buff", "สกิลบัฟ"], ["passive", "ติดตัว"]]
## Card rows (two cards each) built at once, and per frame after that.
const FIRST_ROWS := 4
const ROWS_PER_FRAME := 3
const ICON := 56.0


static func build(parent: Control, state: Dictionary, refresh: Callable, sliced: bool) -> TouchScroll:
	var tab := String(state.get("tab", "fight"))
	var root := UIUtil.vbox(8)
	root.name = "SkillBarView"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(root)
	root.add_child(_bar(state, refresh))
	var hint := UIUtil.label(_hint(state), &"SmallLabel")
	hint.name = "SkillHint"
	hint.clip_text = true
	hint.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	root.add_child(hint)
	var tabs := UIUtil.hbox(8)
	root.add_child(tabs)
	for entry in TABS:
		var id := String(entry[0])
		var b := UIUtil.button(String(entry[1]), &"PrimaryButton" if tab == id else &"", Vector2(0, 48))
		b.name = "SkillTab_" + id
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(func():
			if String(state.get("tab", "fight")) == id:
				return
			state["tab"] = id
			state["open"] = ""
			# A picked slot of the other kind is let go.
			if int(state.get("slot", -1)) >= 0 and (id == "passive" or ClassData.is_buff_index(int(state.slot)) != (id == "buff")):
				state["slot"] = -1
			refresh.call(true))
		tabs.add_child(b)
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(scroll)
	var box := UIUtil.vbox(8)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	_fill(box, tab, state, refresh, sliced)
	return scroll


## The cards of a tab, a few rows a frame when [param sliced] (one long frame on a phone
## stalled the sound).
static func _fill(box: VBoxContainer, tab: String, state: Dictionary, refresh: Callable, sliced: bool) -> void:
	if tab == "passive":
		for skill in Game.passive_pool():
			box.add_child(_passive(skill))
		return
	var list := Game.skill_pool().filter(func(s): return ClassData.in_buff_slot(s) == (tab == "buff"))
	var rows := ceili(list.size() / 2.0)
	for r in rows:
		if sliced and r >= FIRST_ROWS and (r - FIRST_ROWS) % ROWS_PER_FRAME == 0:
			await Engine.get_main_loop().process_frame
			if not is_instance_valid(box) or not box.is_inside_tree() or box.is_queued_for_deletion():
				return
		var row := UIUtil.vbox(8)
		var line := UIUtil.hbox(12)
		row.add_child(line)
		for skill in list.slice(r * 2, r * 2 + 2):
			line.add_child(_card(skill, state, refresh, row))
		if list.size() == r * 2 + 1:
			line.add_child(UIUtil.spacer())
		for skill in list.slice(r * 2, r * 2 + 2):
			if ClassData.rank_id(skill) == String(state.get("open", "")):
				row.add_child(_details(skill))
		box.add_child(row)


# --- the bar ---------------------------------------------------------------

static func _bar(state: Dictionary, refresh: Callable) -> Control:
	var bar: Array = Game.loadout_skills()
	var row := UIUtil.hbox(10)
	row.name = "SkillBar"
	row.add_child(_group("ช่องบัฟ", BUFF_COLOR, bar, range(ClassData.SLOTS, ClassData.BAR), state, refresh))
	var skills := _group("ช่องสกิล", SKILL_COLOR, bar, range(ClassData.SLOTS), state, refresh)
	skills.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(skills)
	return row


static func _group(title: String, color: Color, bar: Array, slots: Array, state: Dictionary, refresh: Callable) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _box(Color(color, 0.10), Color(color, 0.75), 2, 16, 8))
	var col := UIUtil.vbox(4)
	panel.add_child(col)
	var on := slots.filter(func(i): return not (bar[i] as Dictionary).is_empty()).size()
	var head := UIUtil.label("%s %d/%d%s" % [title, on, slots.size(), "" if ClassData.is_buff_index(int(slots[0])) else "  (โจมตี + ซัมมอน)"], &"BoldLabel")
	head.add_theme_color_override("font_color", color)
	col.add_child(head)
	var line := UIUtil.hbox(5)
	col.add_child(line)
	for i in slots:
		line.add_child(_slot(int(i), bar[i], color, state, refresh))
	return panel


static func _slot(index: int, skill: Dictionary, color: Color, state: Dictionary, refresh: Callable) -> Control:
	var picked := int(state.get("slot", -1)) == index
	var col := UIUtil.vbox(0)
	var b := UIUtil.button("" if not skill.is_empty() else "+", &"", Vector2.ONE * (ICON + 10.0))
	b.name = "BarSlot_%s" % ClassData.slot_name(index)
	var edge := Color.WHITE if picked else color
	var fill := Color(0.05, 0.09, 0.16)
	for look in ["normal", "hover", "pressed", "disabled", "focus"]:
		b.add_theme_stylebox_override(look, _box(fill.lightened(0.12) if look == "pressed" else fill, edge, 4 if picked else 2, 14, 0))
	b.add_theme_color_override("font_color", Color(color, 0.6))
	b.pressed.connect(_tap_slot.bind(index, state, refresh))
	col.add_child(b)
	if not skill.is_empty():
		var art := SkillIcons.portrait(skill, ICON)
		b.add_child(art)
		art.position = Vector2(5.0, 5.0)
		if not Game.skill_unlocked(skill):
			art.modulate = Color(1, 1, 1, 0.35)
	var name_label := UIUtil.label(ClassData.slot_name(index), &"BoldLabel", HORIZONTAL_ALIGNMENT_CENTER)
	name_label.add_theme_font_size_override("font_size", 16)
	if picked:
		name_label.add_theme_color_override("font_color", Color.WHITE)
	col.add_child(name_label)
	return col


static func _tap_slot(index: int, state: Dictionary, refresh: Callable) -> void:
	var before := int(state.get("slot", -1))
	var bar := Game.loadout()
	if before == index:
		state["slot"] = -1
	elif before >= 0 and ClassData.is_buff_index(before) == ClassData.is_buff_index(index) and String(bar[before]) != "":
		# The picked skill moves here; the one here takes its place.
		state["slot"] = -1
		Game.equip_skill(String(bar[before]), index)
	else:
		state["slot"] = index
	var tab := "buff" if ClassData.is_buff_index(index) else "fight"
	var moved := String(state.get("tab", "fight")) != tab
	if moved:
		state["tab"] = tab
		state["open"] = ""
	refresh.call(moved)


static func _hint(state: Dictionary) -> String:
	var slot := int(state.get("slot", -1))
	if slot < 0:
		return "กด \"ใส่\" เพื่อใส่ช่องว่าง หรือแตะช่องที่จะเปลี่ยนก่อน   •   แตะการ์ดสกิลดูรายละเอียด   •   ดาวขึ้นจากการใช้"
	var skill: Dictionary = Game.loadout_skills()[slot]
	if skill.is_empty():
		return "เลือกช่อง %s อยู่ (ว่าง)   •   กด \"ใส่\" ที่สกิลด้านล่าง" % ClassData.slot_name(slot)
	return "เลือกช่อง %s อยู่: %s   •   กด \"ใส่\" ที่สกิลด้านล่างเพื่อเปลี่ยน   •   แตะอีกช่องเพื่อสลับที่" % [ClassData.slot_name(slot), skill.name]


# --- the cards -------------------------------------------------------------

static func _card(skill: Dictionary, state: Dictionary, refresh: Callable, row: VBoxContainer) -> Control:
	var id := ClassData.rank_id(skill)
	var buff := ClassData.in_buff_slot(skill)
	var unlocked := Game.skill_unlocked(skill)
	var rank := Game.effective_rank(skill)
	var at := Game.loadout().find(id)
	var panel := UIUtil.panel(&"CardPanel")
	panel.name = "SkillCard_" + id
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# The whole card opens the details; its own button lies over it.
	var tap := Button.new()
	tap.name = "Open"
	tap.flat = true
	tap.focus_mode = Control.FOCUS_NONE
	tap.pressed.connect(_toggle_details.bind(skill, state, row))
	panel.add_child(tap)
	var line := UIUtil.hbox(10)
	panel.add_child(line)
	var art := SkillIcons.portrait(skill, 60.0)
	line.add_child(art)
	var info := UIUtil.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	line.add_child(info)
	var title := UIUtil.hbox(8)
	info.add_child(title)
	var name_label := UIUtil.label(String(skill.name), &"BoldLabel")
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_child(name_label)
	if at >= 0:
		title.add_child(UIUtil.chip(ClassData.slot_name(at), BUFF_COLOR if buff else SKILL_COLOR, 13))
	elif unlocked and String(skill.shape) == "summon":
		title.add_child(UIUtil.chip("ซัมมอน", SKILL_COLOR, 13))
	if unlocked:
		info.add_child(StarRow.new(rank, Game.MAX_SKILL_RANK, 14.0))
		info.add_child(UIUtil.label("MP %d  •  คูลดาวน์ %.1f วิ" % [SkillRank.mp(skill, maxi(rank, 1)), SkillRank.cooldown(skill, maxi(rank, 1))], &"SmallLabel"))
	else:
		name_label.add_theme_color_override("font_color", UIPalette.TEXT_MUTED)
		art.modulate = Color(1, 1, 1, 0.45)
		var why := UIUtil.label(Game.skill_lock_reason(skill), &"SmallLabel")
		why.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_child(why)
	_let_taps_through(line)
	if unlocked:
		line.add_child(_card_button(id, at, buff, state, refresh))
	return panel


static func _card_button(id: String, at: int, buff: bool, state: Dictionary, refresh: Callable) -> Button:
	var b: Button
	if at >= 0:
		b = UIUtil.button("ถอด", &"", Vector2(84, 50))
		if Game.is_signature_slot(at):
			b.text = "ใส่ไว้เสมอ"
			b.disabled = true
			b.add_theme_font_size_override("font_size", 15)
		b.pressed.connect(func():
			state["slot"] = -1
			if Game.unequip_skill(at):
				AudioManager.play_ui(&"ui_select")
			refresh.call(false))
	else:
		b = UIUtil.button("ใส่", &"PrimaryButton", Vector2(84, 50))
		b.pressed.connect(func():
			var slot := int(state.get("slot", -1))
			if slot < 0 or ClassData.is_buff_index(slot) != buff:
				slot = ClassData.empty_slot(Game.loadout(), {"buff_slot": buff})
			if slot < 0:
				Game.say("%sเต็มแล้ว แตะช่องด้านบนที่ต้องการเปลี่ยนก่อน" % ("ช่องบัฟ" if buff else "ช่องสกิล"), &"warning")
				return
			if Game.equip_skill(id, slot):
				AudioManager.play_ui(&"ui_select")
				state["slot"] = -1
			refresh.call(false))
	b.name = "Equip"
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return b


static func _let_taps_through(node: Control) -> void:
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		if child is Control:
			_let_taps_through(child)


static func _toggle_details(skill: Dictionary, state: Dictionary, row: VBoxContainer) -> void:
	var id := ClassData.rank_id(skill)
	var was := String(state.get("open", ""))
	state["open"] = "" if was == id else id
	# The open one, in whatever row it is, closes; the page is not built again.
	var box := row.get_parent()
	for other in box.get_children() if box != null else [row]:
		for child in other.get_children():
			if String(child.name).begins_with("SkillDetails"):
				child.hide()
				child.queue_free()
	if was != id:
		row.add_child(_details(skill))
	AudioManager.play_ui(&"ui_click")


## Everything about a skill: what it does, its line's next stage, the uses counted toward
## its next star and what that star brings.
static func _details(skill: Dictionary) -> Control:
	var panel := PanelContainer.new()
	panel.name = "SkillDetails"
	panel.add_theme_stylebox_override("panel", _box(Color(0.05, 0.09, 0.16, 0.85), Color(BUFF_COLOR if ClassData.in_buff_slot(skill) else SKILL_COLOR, 0.6), 2, 14, 12))
	var info := UIUtil.vbox(4)
	panel.add_child(info)
	var unlocked := Game.skill_unlocked(skill)
	var rank := Game.effective_rank(skill)
	info.add_child(UIUtil.label(String(skill.name), &"BoldLabel"))
	info.add_child(_line(String(skill.desc)))
	var evolve := Game.evolution_note(skill)
	if evolve != "":
		info.add_child(_line(evolve, UIPalette.GOLD))
	if not unlocked:
		info.add_child(_line(Game.skill_lock_reason(skill), UIPalette.DANGER))
		return panel
	var use: Array = Game.skill_uses(ClassData.rank_id(skill))
	var progress := _line(SkillBook.progress_text(int(use[0]), int(use[1])))
	progress.name = "SkillUse_" + ClassData.rank_id(skill)
	info.add_child(progress)
	var upcoming := SkillRank.next_changes(SkillRank.table(skill), rank)
	if not upcoming.is_empty():
		info.add_child(_line("ดาว %d จะได้: %s" % [rank + 1, ",  ".join(upcoming)], UIPalette.SUCCESS))
	return panel


static func _line(text: String, color := Color.TRANSPARENT) -> Label:
	var l := UIUtil.label(text, &"SmallLabel")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if color.a > 0.0:
		l.add_theme_color_override("font_color", color)
	return l


static func _passive(skill: Dictionary) -> Control:
	var panel := UIUtil.panel(&"CardPanel")
	var info := UIUtil.vbox(2)
	panel.add_child(info)
	var unlocked := Game.skill_unlocked(skill)
	var title := UIUtil.hbox(12)
	info.add_child(title)
	var name_label := UIUtil.label(String(skill.name), &"BoldLabel")
	title.add_child(name_label)
	if unlocked:
		title.add_child(StarRow.new(Game.effective_rank(skill), Game.MAX_SKILL_RANK, 18.0))
	else:
		name_label.add_theme_color_override("font_color", UIPalette.TEXT_MUTED)
		title.add_child(UIUtil.label(Game.skill_lock_reason(skill), &"SmallLabel"))
	info.add_child(_line(String(skill.desc)))
	if unlocked:
		# A passive grows by fighting: every kill is one use (Game.note_kill_use).
		var use: Array = Game.skill_uses(String(skill.id))
		info.add_child(_line("ล้มมอน: " + SkillBook.progress_text(int(use[0]), int(use[1])).replace("ใช้ ", "").replace(" ครั้ง", " ตัว")))
	info.add_child(_line("สกิลติดตัวทำงานเองตลอด ไม่ต้องใส่ช่อง", UIPalette.TEXT_MUTED))
	return panel


static func _box(fill: Color, edge: Color, width: int, corner: int, pad: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill
	sb.border_color = edge
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(corner)
	sb.set_content_margin_all(pad)
	return sb
