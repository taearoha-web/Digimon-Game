class_name FoxRaidPanel
extends Control
## The HUD of the nine-tailed fox's map (FoxRaid), only there. At the top centre, while the
## fox sleeps, a card: when it wakes and what this map is about. In the fight one slim bar
## at the very edge (the fox's head is right under it): its health with its steps marked
## (FoxMoves.PHASES), its name and the time left written in it, and under it, only while a
## move winds up, what it is and what to do. Under the minimap a small board: how many
## fight, the three who dealt the most, the hero's own place and share.
## The HUD places the strip (HUD._place_top_center) and hides its own boss bar, the quest
## lines and the event box while the fight is on.

const GOLD := Color("ffd98a")
const WARN := Color("ff8f7a")
const SOFT := Color(1, 1, 1, 0.82)
const RANK_COLORS := [Color("ffd84a"), Color("dfe8f5"), Color("f0a868")]
const MINE := Color("8fffb0")
const BOARD_W := 214.0
const BAR_HIGH := 25.0
## The figures are thin in the plain font: over a fight they are written in a heavy cut of it.
const PLAIN := preload("res://ui/theme/fonts/bold_font.tres")
## The strip's top edge: the card's, the fight's bar.
const TOP := 8.0
const TOP_FIGHT := 3.0
const EVERY := 0.25

var raid: FoxRaid
## The strip at the top (the HUD sets its left and right).
var strip: PanelContainer
var board: PanelContainer
var _card_style: StyleBoxFlat
var _head: HBoxContainer
var _title: Label
var _clock: Label
var _people: Label
var _bar: HealthBar
var _word: Label
var _rows: Array[HBoxContainer] = []
var _mine: Label
var _count: Label
var _in := 0.0
var _shown_state := ""


## The fox's health: a deep track, the fire in it, the steps as notches and what the last
## blows took as a pale trail.
class HealthBar:
	extends Control
	var ratio := 1.0
	var trail := 1.0
	## Its name on the left, the share left in the middle, the time on the right.
	var texts: Array[String] = ["", "", ""]
	var hurry := false
	var winding := -1.0

	func _init() -> void:
		custom_minimum_size = Vector2(0, BAR_HIGH)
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
		var font := FoxRaidPanel.heavy()
		var fs := 17
		var line := size.y * 0.5 + (font.get_ascent(fs) - font.get_descent(fs)) * 0.5
		for k in 3:
			var wide := font.get_string_size(texts[k], HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
			var at := Vector2([9.0, (size.x - wide) * 0.5, size.x - wide - 9.0][k], line)
			draw_string_outline(font, at, texts[k], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 5, Color(0.12, 0.02, 0.06, 0.95))
			draw_string(font, at, texts[k], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("ffe27a") if k == 2 and hurry else (Color("fff0c8") if k == 0 else Color.WHITE))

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


static var _heavy: FontVariation

## The theme's bold font names its weight by a tag the text server does not know ("wght"),
## so its Latin letters and figures come out thin; here the weight is set by its number.
static func heavy() -> Font:
	if _heavy == null:
		var weight := TextServerManager.get_primary_interface().name_to_tag("weight")
		_heavy = PLAIN.duplicate() as FontVariation
		_heavy.variation_opentype = {weight: 850}
		var others: Array[Font] = []
		for f in PLAIN.fallbacks:
			var thai := f as FontVariation
			if thai != null:
				thai = thai.duplicate() as FontVariation
				thai.variation_opentype = {weight: 700}
			others.append(thai if thai != null else f)
		_heavy.fallbacks = others
	return _heavy


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strip = _card("FoxStrip")
	_card_style = strip.get_theme_stylebox("panel")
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
	_head = head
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
	_count = _small(lines, SOFT, 13)
	lines.move_child(_count, 0)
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
	l.add_theme_font_override("font", heavy())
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


## The card while it sleeps; in the fight the bar alone, no frame, as high as it goes.
func _dress(fight: bool) -> void:
	_bar.visible = fight
	_head.visible = not fight
	_card_style.bg_color.a = 0.0 if fight else 0.78
	_card_style.border_color.a = 0.0 if fight else 0.55
	_card_style.content_margin_left = 0.0 if fight else 10.0
	_card_style.content_margin_right = _card_style.content_margin_left
	_card_style.content_margin_top = 0.0 if fight else 4.0
	_word.add_theme_font_size_override("font_size", 17 if fight else 14)


func top() -> float:
	return TOP_FIGHT if fighting() else TOP


## Asleep (or fallen): when it wakes, and what to know.
func _calm(t: float) -> void:
	board.visible = false
	_dress(false)
	_word.visible = true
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
	_dress(true)
	var mob := raid.mob
	var w := FoxShrineData.window_at(t)
	var left := float(w.until) - t
	_clock.text = clock_text(left)
	_bar.hurry = left < 120.0
	_bar.texts = [FoxShrineData.BOSS_NAME + ["", "", " · เดือดดาล", " · คลั่ง!"][clampi(mob.phase, 0, 3)],
		"%.1f%%" % (100.0 * float(mob.hp) / float(maxi(1, mob.max_hp))), clock_text(left)]
	_count.text = "สู้อยู่ %d คน" % raid.fighters()
	var c: Dictionary = raid.casts.back() if not raid.casts.is_empty() else {}
	_word.visible = not c.is_empty()
	if not c.is_empty():
		_word.text = _hint(String(c.kind))
		_word.add_theme_color_override("font_color", Color("ffd0a0"))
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
