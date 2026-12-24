class_name FoxRaidPanel
extends Control
## The HUD of the nine-tailed fox's map (FoxRaid), only there. A slim strip at the top
## centre: while the fox sleeps, when it wakes and what this map is about; in the fight its
## name, the time left and how many stand against it, one wide health bar with its steps
## marked (FoxMoves.PHASES), and under it the move it is winding up. Under the minimap a
## small board: the three who dealt the most and the hero's own place and share.
## The HUD places the strip (HUD._place_top_center) and hides its own boss bar, the quest
## lines and the event box while the fight is on.

const GOLD := Color("ffd98a")
const WARN := Color("ff8f7a")
const SOFT := Color(1, 1, 1, 0.82)
const RANK_COLORS := [Color("ffd84a"), Color("dfe8f5"), Color("f0a868")]
const MINE := Color("8fffb0")
const BOARD_W := 214.0
const EVERY := 0.25

var raid: FoxRaid
## The strip at the top (the HUD sets its left and right).
var strip: PanelContainer
var board: PanelContainer
var _title: Label
var _clock: Label
var _people: Label
var _bar: HealthBar
var _word: Label
var _rows: Array[HBoxContainer] = []
var _mine: Label
var _in := 0.0
var _shown_state := ""


## The fox's health: a deep track, the fire in it, the steps as notches and what the last
## blows took as a pale trail.
class HealthBar:
	extends Control
	var ratio := 1.0
	var trail := 1.0
	var text := ""
	var winding := -1.0

	func _init() -> void:
		custom_minimum_size = Vector2(0, 17)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_ratio(to: float) -> void:
		ratio = clampf(to, 0.0, 1.0)
		if ratio > trail:
			trail = ratio

	func _process(delta: float) -> void:
		if trail > ratio:
			trail = maxf(ratio, trail - delta * maxf(0.02, (trail - ratio) * 1.6))
		if is_visible_in_tree():
			queue_redraw()

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		var track := Color(0.05, 0.03, 0.1, 0.92)
		_round(r, track)
		var inner := r.grow(-2.0)
		if trail > ratio + 0.001:
			_round(Rect2(inner.position, Vector2(inner.size.x * trail, inner.size.y)), Color(1.0, 0.86, 0.7, 0.75))
		if ratio > 0.0:
			var w := maxf(4.0, inner.size.x * ratio)
			var low := Color("c22a3c") if ratio >= 0.15 else Color("e0203a")
			_round(Rect2(inner.position, Vector2(w, inner.size.y)), low)
			draw_rect(Rect2(inner.position + Vector2(2, 1), Vector2(maxf(0.0, w - 4.0), inner.size.y * 0.42)), Color(1.0, 0.56, 0.3, 0.75))
			draw_rect(Rect2(inner.position + Vector2(w - 2.0, 0), Vector2(2, inner.size.y)), Color(1.0, 0.93, 0.7, 0.9))
		for at in FoxMoves.PHASES:
			var x := inner.position.x + inner.size.x * float(at)
			var passed := ratio < float(at)
			draw_rect(Rect2(Vector2(x - 1.0, 0.0), Vector2(2.0, size.y)), Color(1, 1, 1, 0.3) if passed else Color(1.0, 0.92, 0.6, 0.95))
			var tip := PackedVector2Array([Vector2(x - 4.0, 0.0), Vector2(x + 4.0, 0.0), Vector2(x, 5.0)])
			draw_colored_polygon(tip, Color(1, 1, 1, 0.3) if passed else Color(1.0, 0.92, 0.6, 0.95))
		# The move under way: a thin line that closes until it lands.
		if winding >= 0.0:
			draw_rect(Rect2(Vector2(0, size.y - 2.0), Vector2(size.x * clampf(winding, 0.0, 1.0), 2.0)), Color("ffe27a"))
		var font := get_theme_default_font()
		if font != null and text != "":
			var fs := 13
			var wide := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at := Vector2((size.x - wide) * 0.5, size.y * 0.5 + 5.0)
			draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0, 0, 0, 0.8))
			draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color.WHITE)

	var _boxes := {}

	func _round(r: Rect2, c: Color) -> void:
		var box: StyleBoxFlat = _boxes.get(c)
		if box == null:
			box = StyleBoxFlat.new()
			box.bg_color = c
			box.set_corner_radius_all(5)
			box.anti_aliasing = true
			_boxes[c] = box
		draw_style_box(box, r)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip = _card("FoxStrip")
	strip.anchor_left = 0.33
	strip.anchor_right = 0.7
	strip.offset_top = 8
	add_child(strip)
	var col := UIUtil.vbox(2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(col)
	var head := UIUtil.hbox(8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(head)
	_title = _small(head, GOLD, 17)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_people = _small(head, SOFT, 14)
	_clock = _small(head, Color.WHITE, 17)
	_bar = HealthBar.new()
	col.add_child(_bar)
	_word = _small(col, SOFT, 14)
	_word.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_word.clip_text = true
	_word.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	board = _card("FoxBoard")
	board.anchor_left = 1.0
	board.anchor_right = 1.0
	board.offset_left = HUD.TRACKER_RIGHT - BOARD_W
	board.offset_right = HUD.TRACKER_RIGHT
	board.offset_top = HUD.TRACKER_TOP
	add_child(board)
	var lines := UIUtil.vbox(1)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board.add_child(lines)
	for k in 3:
		var row := UIUtil.hbox(5)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lines.add_child(row)
		var place := _small(row, RANK_COLORS[k], 14)
		place.text = "%d" % (k + 1)
		var who := _small(row, Color.WHITE, 14)
		who.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		who.clip_text = true
		who.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_small(row, RANK_COLORS[k], 14)
		_rows.append(row)
	_mine = _small(lines, MINE, 14)
	board.visible = false


func _card(id: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.name = id
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.09, 0.07, 0.19, 0.78)
	style.set_corner_radius_all(12)
	style.set_border_width_all(1)
	style.border_color = Color(1.0, 0.55, 0.35, 0.55)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 4
	style.content_margin_bottom = 5
	card.add_theme_stylebox_override("panel", style)
	return card


func _small(parent: Control, color: Color, points: int) -> Label:
	var l := UIUtil.label("", &"SmallLabel")
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color", color)
	l.add_theme_constant_override("outline_size", 5)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	l.add_theme_font_size_override("font_size", points)
	parent.add_child(l)
	return l


func bind(p_raid: FoxRaid) -> void:
	raid = p_raid
	refresh()


## Whether the fight is on (the HUD's quest lines and event box give way to the board).
func fighting() -> bool:
	return raid != null and is_instance_valid(raid) and raid.alive()


## How far down the strip reaches (the target bar goes under it).
func band() -> float:
	return strip.offset_top + strip.get_combined_minimum_size().y if strip != null else 0.0


func _process(delta: float) -> void:
	if raid == null or not is_instance_valid(raid):
		return
	_in -= delta
	if _in <= 0.0:
		_in = EVERY
		refresh()
	if fighting():
		_bar.set_ratio(float(raid.mob.hp) / float(maxi(1, raid.mob.max_hp)))
		var c: Dictionary = raid.casts.back() if not raid.casts.is_empty() else {}
		_bar.winding = clampf(float(c.t) / maxf(0.01, float(c.lead)), 0.0, 1.0) if not c.is_empty() and float(c.t) < float(c.lead) else -1.0


func refresh() -> void:
	if raid == null or not is_instance_valid(raid) or strip == null:
		return
	var t := WorldPresence.clock()
	if fighting():
		_fight(t)
	else:
		_calm(t)


## Asleep (or fallen): when it wakes, and what to know.
func _calm(t: float) -> void:
	board.visible = false
	_bar.visible = false
	var down := FoxRaid.is_down(int(FoxShrineData.window_at(t).window)) and not FoxShrineData.now(t).is_empty()
	var next := FoxShrineData.opens_in(t)
	if down:
		var w := FoxShrineData.window_at(t)
		next = float(w.from) + float(FoxShrineData.PERIOD) - t
	_title.text = "ปราบ%sแล้ว!" % FoxShrineData.BOSS_NAME if down else "%sหลับอยู่ในผนึก" % FoxShrineData.BOSS_NAME
	_clock.text = clock_text(next)
	_clock.add_theme_color_override("font_color", WARN if next < 60.0 else Color.WHITE)
	_people.text = "ตื่นอีกใน"
	var here := raid.fighters()
	if down:
		_word.text = "คุณอันดับ %d · ดาเมจ %.1f%%" % [raid.my_rank(), 100.0 * raid.my_share()] if raid.my_rank() > 0 else "รอบหน้ามาด้วยกันใหม่"
	elif FoxShrineData.gathering(t):
		_word.text = "มารวมตัวกันแล้ว %d คน · ล้มมันให้ได้ใน %d นาที" % [here, FoxShrineData.LENGTH / 60]
	else:
		_word.text = "ผู้คนจะมารวมตัว %d นาทีก่อนผนึกแตก" % (FoxShrineData.GATHER / 60)
	_word.add_theme_color_override("font_color", SOFT)


func _fight(t: float) -> void:
	_bar.visible = true
	var mob := raid.mob
	_title.text = FoxShrineData.BOSS_NAME + ["", "", " · เดือดดาล", " · คลั่ง!"][clampi(mob.phase, 0, 3)]
	_people.text = "สู้อยู่ %d คน" % raid.fighters()
	var w := FoxShrineData.window_at(t)
	var left := float(w.until) - t
	_clock.text = clock_text(left)
	_clock.add_theme_color_override("font_color", WARN if left < 120.0 else Color.WHITE)
	_bar.text = "%.1f%%" % (100.0 * float(mob.hp) / float(maxi(1, mob.max_hp)))
	var c: Dictionary = raid.casts.back() if not raid.casts.is_empty() else {}
	if not c.is_empty():
		_word.text = _hint(String(c.kind))
		_word.add_theme_color_override("font_color", WARN)
	else:
		_word.text = "หลบวงแดงที่พื้น · ตีให้ล้มก่อนหมดเวลา"
		_word.add_theme_color_override("font_color", SOFT)
	var rows := raid.ranking()
	var sum := 0
	for r in rows:
		sum += int(r.dealt)
	board.visible = sum > 0
	for k in 3:
		var r: Dictionary = {}
		for e in rows:
			if int(e.rank) == k + 1:
				r = e
				break
		_rows[k].visible = not r.is_empty()
		if r.is_empty():
			continue
		(_rows[k].get_child(1) as Label).text = String(r.name)
		(_rows[k].get_child(1) as Label).add_theme_color_override("font_color", MINE if bool(r.me) else Color.WHITE)
		(_rows[k].get_child(2) as Label).text = "%.1f%%" % (100.0 * float(r.dealt) / float(maxi(1, sum)))
	var mine := raid.my_rank()
	_mine.text = "คุณ อันดับ %d · %.1f%%" % [mine, 100.0 * raid.my_share()] if mine > 0 else "คุณยังไม่ได้ตี"
	_mine.visible = mine == 0 or mine > 3


## The move under way and what to do about it.
static func _hint(kind: String) -> String:
	return "%s! %s" % [FoxMoves.title(kind), {"claw": "ออกจากด้านหน้า", "tails": "หลบแนวหาง", "rain": "อย่ายืนในวง", "beam": "ออกจากแนวลำแสง",
		"spirits": "ฆ่าวิญญาณก่อนถึงตัวมัน", "moon": "วิ่งเข้าวงแสง!"}.get(kind, "")]


static func clock_text(secs: float) -> String:
	var s := maxi(0, int(ceil(secs)))
	if s >= 3600:
		return "%d:%02d:%02d" % [s / 3600, s % 3600 / 60, s % 60]
	return "%d:%02d" % [s / 60, s % 60]
