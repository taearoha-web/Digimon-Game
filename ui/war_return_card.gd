class_name WarReturnCard
extends CanvasLayer
## Before the first map of a hero whose guild war was cut off (Game.guildwar_checkpoint,
## still open for Game.GW_CKPT_LIFETIME): the war as it stood - who holds the castle, every
## guild's falls, the party that waits - and one big button straight back into it. Nothing
## is loaded behind it, so going back costs one map, not two. Answers once: true back to the
## war, false on to the game (also by itself when the time to come back runs out).

signal answered(back: bool)

const GOLD := Color("ffd76a")
const WIDTH := 860.0

var _done := false
var _left_label: Label
var _tick := 0.0
var _bold: Font
var _heading: Font


func _ready() -> void:
	name = "WarReturnCard"
	# Over the black of a trip (Main's fade, 90), under nothing.
	layer = 92
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _process(delta: float) -> void:
	_tick -= delta
	if _done or _tick > 0.0:
		return
	_tick = 0.25
	var left := Game.guildwar_rejoin_left()
	if left <= 0:
		Game.say("หมดเวลากลับเข้าสงครามเดิมแล้ว", &"warning")
		answer(false)
		return
	_left_label.text = "กลับเข้าได้อีก %d:%02d นาที" % [left / 60, left % 60]


func answer(back: bool) -> void:
	if _done:
		return
	_done = true
	answered.emit(back)


## The cut-off war in words: {castle, castle_color, scores: [[name, falls, colour, holds]],
## party: [names], time}. A practice war's hired guilds have no names in the save.
static func story(saved: Dictionary) -> Dictionary:
	var league: Array = saved.get("league", [])
	var scores: Array = saved.get("scores", [])
	var owner := int(saved.get("owner", -1))
	var rows: Array = []
	for t in scores.size():
		var title := "กิลด์ของคุณ" if t == 0 else "กิลด์คู่แข่ง"
		var color: Color = GuildWarMatch.HIRED_COLORS[t % GuildWarMatch.HIRED_COLORS.size()]
		if t < league.size():
			title = WorldPlayers.guild_name(int(league[t]))
			color = WorldPlayers.GUILD_COLORS.get(int(league[t]), color)
		rows.append([title, int(scores[t]), color, t == owner])
	var castle := "ยังไม่มีใครครองปราสาท"
	var castle_color := Color("dfe6f5")
	if owner == GuildFighter.TEAM_ALLY:
		castle = "กิลด์ของคุณครองปราสาทอยู่!"
		castle_color = GOLD
	elif owner > 0 and owner < rows.size():
		castle = "ปราสาทเป็นของ%s" % (("กิลด์ " + String(rows[owner][0])) if owner < league.size() else String(rows[owner][0]))
		castle_color = rows[owner][2]
	var party: Array = []
	var sides: Array = (saved.get("line", {}) as Dictionary).get("sides", [])
	if not sides.is_empty() and not (sides[0] as Array).is_empty():
		for row in sides[0][0]:
			party.append(String(row[0]))
	var left := int(saved.get("time_left", 0))
	return {"castle": castle, "castle_color": castle_color, "scores": rows, "party": party, "league": not league.is_empty(),
		"mine": "คุณล้มศัตรู %d คน · ถูกล้ม %d ครั้ง" % [int(saved.get("kills", 0)), int(saved.get("deaths", 0))],
		"time": "ต่อเวลา" if bool(saved.get("overtime", false)) else "เหลือเวลารบ %d:%02d นาที" % [left / 60, left % 60]}


## The theme's fonts with their weight really set: its fonts name the axis by text, which
## the engine does not read, so Latin letters and digits come out in the thinnest cut.
static func _heavy(path: String, weight: int) -> Font:
	var font := (load(path) as FontVariation).duplicate() as FontVariation
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"): weight}
	return font


func _text(text: String, size: int, color: Color, heading := false) -> Label:
	var l := UIUtil.label(text, &"BoldLabel", HORIZONTAL_ALIGNMENT_CENTER)
	l.add_theme_font_override("font", _heading if heading else _bold)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l


func _build() -> void:
	_bold = _heavy("res://ui/theme/fonts/bold_font.tres", 850)
	_heading = _heavy("res://ui/theme/fonts/heading_font.tres", 600)
	var tale := story(Game.guildwar_checkpoint())
	var back := Backdrop.new()
	back.flag = tale.castle_color
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	back.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(back)
	var safe := SafeAreaContainer.new()
	safe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(safe)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(center)
	var card := PanelContainer.new()
	card.name = "Card"
	card.custom_minimum_size = Vector2(WIDTH, 0)
	card.add_theme_stylebox_override("panel", _frame())
	center.add_child(card)
	var box := UIUtil.vbox(12)
	card.add_child(box)
	var title := _text("สงครามกิลด์ยังไม่จบ!" if tale.league else "ศึกซ้อมรบยังไม่จบ!", 42, GOLD, true)
	title.name = "Title"
	box.add_child(title)
	var castle := _text(tale.castle, 30, tale.castle_color, true)
	castle.name = "Castle"
	box.add_child(castle)
	var scores := UIUtil.hbox(10)
	scores.name = "Scores"
	scores.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(scores)
	for row in tale.scores:
		scores.add_child(_score(row))
	var mine := _text(String(tale.mine) + " (นับต่อจากเดิม)", 26, GOLD)
	mine.name = "Mine"
	box.add_child(mine)
	if not (tale.party as Array).is_empty():
		box.add_child(_text("ปาร์ตี้เดิมรออยู่ สู้ต่อจากจุดเดิม", 22, Color("cfd8ee")))
		var party := HFlowContainer.new()
		party.name = "Party"
		party.alignment = FlowContainer.ALIGNMENT_CENTER
		party.add_theme_constant_override("h_separation", 8)
		party.add_theme_constant_override("v_separation", 6)
		box.add_child(party)
		party.add_child(_chip("คุณ", GOLD))
		for who in tale.party:
			party.add_child(_chip(who, GuildWarMatch.PARTY_COLOR))
	var times := UIUtil.hbox(26)
	times.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(times)
	times.add_child(_text(tale.time, 25, Color.WHITE))
	_left_label = _text("", 25, Color("ffb27a"))
	_left_label.name = "Left"
	times.add_child(_left_label)
	var buttons := UIUtil.hbox(16)
	box.add_child(buttons)
	var later := UIUtil.button("ไว้ทีหลัง", &"GhostButton", Vector2(220, 88))
	later.name = "Later"
	later.add_theme_font_size_override("font_size", 25)
	later.pressed.connect(answer.bind(false))
	buttons.add_child(later)
	var go := UIUtil.button("กลับเข้าสงคราม!", &"PrimaryButton", Vector2(0, 88))
	go.name = "Back"
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go.add_theme_font_override("font", _heading)
	go.add_theme_font_size_override("font_size", 36)
	go.pressed.connect(answer.bind(true))
	buttons.add_child(go)
	var tween := go.create_tween().set_loops()
	tween.tween_property(go, "modulate", Color(1.12, 1.08, 0.95), 0.7).set_trans(Tween.TRANS_SINE)
	tween.tween_property(go, "modulate", Color.WHITE, 0.7).set_trans(Tween.TRANS_SINE)
	AudioManager.play_ui(&"ui_open")


static func _frame() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.05, 0.07, 0.16, 0.86)
	s.border_color = GOLD
	s.set_border_width_all(3)
	s.set_corner_radius_all(24)
	s.shadow_color = Color(1.0, 0.72, 0.25, 0.28)
	s.shadow_size = 22
	s.content_margin_left = 30
	s.content_margin_right = 30
	s.content_margin_top = 18
	s.content_margin_bottom = 22
	return s


static func _pill(color: Color, strong: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(color, 0.26 if strong else 0.13)
	s.border_color = Color(color, 1.0 if strong else 0.55)
	s.set_border_width_all(2)
	s.set_corner_radius_all(14)
	s.content_margin_left = 14
	s.content_margin_right = 14
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s


## A guild's falls; the castle's holder is the brighter one.
func _score(row: Array) -> Control:
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(180, 0)
	p.add_theme_stylebox_override("panel", _pill(row[2], row[3]))
	var box := UIUtil.vbox(0)
	p.add_child(box)
	box.add_child(_text(row[0], 22, (row[2] as Color).lightened(0.25)))
	box.add_child(_text("ล้มได้ %d" % row[1], 25, Color.WHITE))
	return p


func _chip(text: String, color: Color) -> Control:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _pill(color, false))
	p.add_child(_text(text, 24, Color.WHITE))
	return p


## Dusk over the castle: its keep and towers against the last light, the holder's banners.
class Backdrop extends Control:
	var flag := Color.WHITE

	func _draw() -> void:
		var w := size.x
		var h := size.y
		draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(w, 0), Vector2(w, h), Vector2(0, h)]),
			PackedColorArray([Color("0a1030"), Color("0a1030"), Color("b4552f"), Color("b4552f")]))
		# The low sun behind the keep.
		for k in 7:
			draw_circle(Vector2(w * 0.5, h * 0.8), h * (0.62 - 0.075 * k), Color(1.0, 0.68, 0.3, 0.055))
		var rng := RandomNumberGenerator.new()
		rng.seed = 7
		for k in 60:
			draw_circle(Vector2(rng.randf() * w, rng.randf() * h * 0.45), rng.randf_range(0.8, 2.0), Color(1, 1, 1, rng.randf_range(0.25, 0.8)))
		var dark := Color("141025")
		var u := h / 720.0
		var mid := w * 0.5
		# Walls to both sides, the towers rising towards the keep.
		draw_rect(Rect2(0, h - 170 * u, w, 170 * u), dark)
		var x := 0.0
		while x < w:
			draw_rect(Rect2(x, h - 186 * u, 22 * u, 18 * u), dark)
			x += 40 * u
		for side in [-1.0, 1.0]:
			for t in [[600.0, 330.0, 84.0], [490.0, 430.0, 74.0], [360.0, 560.0, 92.0]]:
				_tower(mid + side * t[0] * u, h, t[1] * u, t[2] * u, dark, u)
		_tower(mid, h, 690 * u, 190 * u, dark, u)

	func _tower(x: float, ground: float, tall: float, wide: float, dark: Color, u: float) -> void:
		var top := ground - tall
		draw_rect(Rect2(x - wide * 0.5, top, wide, tall), dark)
		draw_colored_polygon(PackedVector2Array([Vector2(x - wide * 0.68, top + 4 * u), Vector2(x, top - wide * 0.85), Vector2(x + wide * 0.68, top + 4 * u)]), dark)
		for k in 4:
			draw_rect(Rect2(x - 5 * u, top + (34 + 62 * k) * u, 10 * u, 22 * u), Color(1.0, 0.8, 0.42, 0.85))
		var tip := top - wide * 0.85
		draw_line(Vector2(x, tip), Vector2(x, tip - 34 * u), dark, 3 * u)
		draw_colored_polygon(PackedVector2Array([Vector2(x, tip - 34 * u), Vector2(x + 34 * u, tip - 25 * u), Vector2(x, tip - 15 * u)]), flag)
