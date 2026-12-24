class_name SkillTrainer
extends CanvasLayer
## The Skill Master: sells the hero's class's skill books (SkillBook) and reads the ones
## in the bag; shows every skill's star rank and how far its uses are from the next star
## (ranks grow by use, not here). The eight bar slots are picked in the menu.

signal closed()

var is_open := false
var _root: Control
var _box: VBoxContainer
var _info: Label
var _gold: Label
var _scroll: TouchScroll


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.1, 0.8)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var safe := SafeAreaContainer.new()
	_root.add_child(safe)
	var frame := Control.new()
	safe.add_child(frame)
	var panel := UIUtil.panel(&"GlassPanel")
	panel.anchor_right = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = 16
	panel.offset_top = 12
	panel.offset_right = -16
	panel.offset_bottom = -12
	frame.add_child(panel)
	var column := UIUtil.vbox(10)
	panel.add_child(column)
	var head := UIUtil.hbox(14)
	column.add_child(head)
	var title := UIUtil.label("ปรมาจารย์สกิล", &"HeaderLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	_gold = UIUtil.label("", &"SubHeaderLabel")
	_gold.add_theme_color_override("font_color", UIPalette.GOLD)
	head.add_child(_gold)
	var close := UIUtil.button("ปิด", &"PrimaryButton", Vector2(140, 60))
	close.pressed.connect(close_trainer)
	head.add_child(close)
	_info = UIUtil.label("", &"SubHeaderLabel")
	column.add_child(_info)
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_scroll = scroll
	_box = UIUtil.vbox(6)
	_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_box)
	Game.profile_changed.connect(_queue_rebuild)
	Game.gold_changed.connect(func(_g): _queue_rebuild())


func open_trainer() -> void:
	is_open = true
	# The game keeps running under it (auto-hunt goes on; Main._screen_open holds back world taps).
	_root.visible = true
	AudioManager.play_ui(&"ui_open")
	_rebuild()


func close_trainer() -> void:
	is_open = false
	_build_gen += 1
	_root.visible = false
	# A closed screen keeps nothing: its lists are built again when it opens.
	UIUtil.clear(_box)
	closed.emit()



## The rows built with the screen, then how many more each frame after (_rebuild).
const FIRST_ROWS := 5
const ROWS_PER_FRAME := 8
var _build_gen := 0


## Several signals usually fire for one action (an upgrade changes the skill points and
## the gold, a sale the bag and the gold); rebuild once, at the end of the frame.
var _rebuild_queued := false


func _queue_rebuild() -> void:
	if not is_open or _rebuild_queued:
		return
	_rebuild_queued = true
	(func():
		_rebuild_queued = false
		if is_open:
			_rebuild()).call_deferred()

func _rebuild() -> void:
	_gold.text = "เหรียญ: %s" % PlayerStall.thousands(int(Game.profile.gold))
	_info.text = "ท่าใหม่และท่าวิวัฒน์เรียนจากตำรา (ซื้อที่นี่ หรือมอนดรอป) อ่านได้เมื่อเลเวลถึงและอัปค่าพลังถึงเกณฑ์ ดาวสกิลขึ้นเองเมื่อใช้ท่านั้นสู้ (ดาว 4-5 ต้องใช้กับบอสหรือมอนเลเวลใกล้ตัว)\nทุกดาว: ดาเมจ +%d%%  รัศมี +%d%%  คูลดาวน์ -%d%%  ฮีล +%d%%  บัฟ +%d%%  มึน/ช้า/ยั่วยุ/ลดเกราะ/อ่อนแรง +%d%%  MP +%d%%  (ดาว 3 และ 5 เพิ่มเป้า/ลูกธนู)" % [
			_pct(SkillRank.POWER_PER_STAR), _pct(SkillRank.RADIUS_PER_STAR),
			_pct(SkillRank.CD_PER_STAR), _pct(SkillRank.HEAL_PER_STAR), _pct(SkillRank.BUFF_PER_STAR), _pct(SkillRank.CONTROL_PER_STAR), _pct(SkillRank.MP_PER_STAR)]
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Upgrading rebuilds the list: keep the page where the player was.
	var keep_y := _scroll.retained_vertical_position() if is_instance_valid(_scroll) else 0
	UIUtil.clear(_box)
	_build_gen += 1
	var gen := _build_gen
	var rows: Array = []
	var shelf: Array = []
	for stage in SkillBook.stages(Game.class_id()):
		if not SkillBook.learned(Game.profile, stage):
			shelf.append([stage, "book"])
	shelf.sort_custom(func(x, y): return int(x[0].level) < int(y[0].level))
	rows.append_array(shelf)
	for skill in Game.skill_pool():
		rows.append([skill, false])
	for skill in Game.passive_pool():
		rows.append([skill, true])
	# Opening at the top: the rows on screen first, the rest a few a frame after (one
	# long frame on a phone stalled the sound). A rebuild below the top (an upgrade) is
	# built whole so the list stays where it was.
	var first := rows.size() if keep_y > 0 or not is_inside_tree() else FIRST_ROWS
	for i in mini(first, rows.size()):
		_box.add_child(_row(rows[i][0], rows[i][1]))
	if is_instance_valid(_scroll):
		_scroll.restore_vertical_position(keep_y)
	var next := first
	while next < rows.size():
		await get_tree().process_frame
		if gen != _build_gen or not is_open:
			return
		for i in range(next, mini(next + ROWS_PER_FRAME, rows.size())):
			_box.add_child(_row(rows[i][0], rows[i][1]))
		next += ROWS_PER_FRAME


static func _pct(value: float) -> int:
	return int(round(value * 100.0))


func _row(skill: Dictionary, passive: Variant) -> Control:
	if passive is String:
		return _book_row(skill)
	var panel := UIUtil.panel(&"CardPanel")
	var line := UIUtil.hbox(12)
	panel.add_child(line)
	if not passive:
		line.add_child(SkillIcons.portrait(skill))
	var info := UIUtil.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(info)
	var unlocked := Game.skill_unlocked(skill)
	var rank := Game.effective_rank(skill)
	var tag := "[ติดตัว] " if bool(passive) else ""
	var title_row := UIUtil.hbox(12)
	info.add_child(title_row)
	var title_label := UIUtil.label(tag + String(skill.name), &"BoldLabel")
	if not unlocked:
		title_label.add_theme_color_override("font_color", UIPalette.TEXT_MUTED)
	title_row.add_child(title_label)
	if unlocked:
		title_row.add_child(StarRow.new(rank, Game.MAX_SKILL_RANK, 20.0))
	else:
		var lock := UIUtil.label(Game.skill_lock_reason(skill), &"SmallLabel")
		title_row.add_child(lock)
	var shown := maxi(rank, 1)
	var text := String(skill.desc) if passive else "%s  •  MP %d  •  คูลดาวน์ %.1f วิ" % [skill.desc, SkillRank.mp(skill, shown), SkillRank.cooldown(skill, shown)]
	var desc := UIUtil.label(text, &"SmallLabel")
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc)
	var evolve := "" if passive else Game.evolution_note(skill)
	if evolve != "":
		var evo := UIUtil.label(evolve, &"SmallLabel")
		evo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		evo.add_theme_color_override("font_color", UIPalette.GOLD)
		info.add_child(evo)
	info.add_child(SkillRankTable.build(SkillRank.passive_table(skill) if passive else SkillRank.table(skill), rank))
	if unlocked:
		var use: Array = Game.skill_uses(String(skill.id) if passive else ClassData.rank_id(skill))
		var text_use := SkillBook.progress_text(int(use[0]), int(use[1]))
		if passive:
			text_use = "ล้มมอน: " + text_use.replace("ใช้ ", "").replace(" ครั้ง", " ตัว")
		var progress := UIUtil.label(text_use, &"SmallLabel")
		progress.add_theme_color_override("font_color", UIPalette.SUCCESS)
		info.add_child(progress)
	return panel


## A book of the hero's class not read yet: its move, level, stat need and price; "ซื้อ"
## (read at once when the hero can, else kept in the bag) or "อ่าน" for one in the bag.
func _book_row(stage: Dictionary) -> Control:
	var panel := UIUtil.panel(&"CardPanel")
	panel.name = "Book_" + String(stage.id)
	var line := UIUtil.hbox(12)
	panel.add_child(line)
	line.add_child(SkillIcons.portrait(stage))
	var info := UIUtil.vbox(2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(info)
	info.add_child(UIUtil.label("%s  (Lv.%d)" % [SkillBook.name_of({"id": String(stage.id)}), int(stage.level)], &"BoldLabel"))
	var desc := UIUtil.label(SkillBook.desc_of(SkillBook.item(String(stage.id))) + "\n" + String(stage.desc), &"SmallLabel")
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.add_child(desc)
	var why := Game.book_problem(stage)
	if why != "":
		var lock := UIUtil.label(why, &"SmallLabel")
		lock.add_theme_color_override("font_color", UIPalette.TEXT_MUTED)
		info.add_child(lock)
	if _held(String(stage.id)) >= 0:
		var read := UIUtil.button("อ่าน", &"PrimaryButton", Vector2(150, 56))
		read.name = "Read"
		read.disabled = why != ""
		read.pressed.connect(func():
			var r := Game.read_book(_held(String(stage.id)))
			if r != "":
				Game.say(r, &"warning"))
		line.add_child(read)
		return panel
	var price := SkillBook.price(stage)
	var buy := UIUtil.button(("ซื้อและเรียน %s" if why == "" else "ซื้อเก็บ %s") % PlayerStall.thousands(price), &"PrimaryButton", Vector2(190, 56))
	buy.name = "Buy"
	buy.disabled = int(Game.profile.gold) < price
	buy.pressed.connect(func():
		var r := Game.buy_book(String(stage.id))
		if r != "":
			Game.say(r, &"warning")
		else:
			AudioManager.play_sfx(&"coin"))
	line.add_child(buy)
	return panel


## The bag slot holding book `id`, -1 for none.
static func _held(id: String) -> int:
	for k in (Game.profile.inv as Array).size():
		var it: Variant = Game.profile.inv[k]
		if SkillBook.is_item(it) and String(it.id) == id:
			return k
	return -1
