class_name TownMapScreen
extends CanvasLayer
## แผนที่เมือง: the town drawn as a picture (TownMapView) with every service on it, the place
## tapped on the right with what it is for and two ways to it: "ไปทันที" puts the hero there at
## once (free, in the town only) and "เดินไป" walks it there with the arrow; under it all the
## places by name. Opened by a tap on the minimap in the town or from the warp crystal's list.
## Main moves the hero (Main._town_jump, Main._town_walk).

signal jump_chosen(place: Dictionary)
signal walk_chosen(place: Dictionary)

## The list under the chosen place: heading, the kind of place, the services in it.
const GROUPS := [
	["บริการในเมือง", ["elder", "daily", "healer", "storage", "shop", "forge", "job", "skill", "pet", "reward", "registry", "guide", "warp"]],
	["ผจญภัยและกิลด์", ["tower", "raid", "dungeon", "maze", "arena", "pvp", "guild", "guildwar", "hall_door", "sage", "scholar", "gate"]],
	["ย่านและที่เที่ยว", []],
]
## The words' column beside the map (canvas px).
const SIDE := 392.0
const GAP := 14

var is_open := false
var zone: Zone
var view: TownMapView
var chosen := ""
var _root: Control
var _row: HBoxContainer
var _list: VBoxContainer
var _scroll: TouchScroll
var _title: Label
var _what: Label
var _where: Label
var _jump: Button
var _walk: Button
var _buttons := {}


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.04, 0.12, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)
	var safe := SafeAreaContainer.new()
	safe.min_margin = 8
	_root.add_child(safe)
	var middle := CenterContainer.new()
	safe.add_child(middle)
	var panel := UIUtil.panel(&"GlassPanel")
	panel.name = "TownMapPanel"
	middle.add_child(panel)
	_row = UIUtil.hbox(GAP)
	panel.add_child(_row)
	var frame := UIUtil.panel(&"CardPanel")
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("24453f")
	paper.border_color = Color("f5d692")
	paper.set_border_width_all(2)
	paper.set_corner_radius_all(14)
	paper.set_content_margin_all(3)
	frame.add_theme_stylebox_override("panel", paper)
	_row.add_child(frame)
	view = TownMapView.new()
	view.picked.connect(choose)
	frame.add_child(view)
	var side := UIUtil.vbox(8)
	side.custom_minimum_size = Vector2(SIDE, 0)
	_row.add_child(side)
	var head := UIUtil.hbox(10)
	side.add_child(head)
	var title := UIUtil.label("แผนที่เมือง", &"HeaderLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	var close := UIUtil.button("ปิด", &"", Vector2(100, 52))
	close.pressed.connect(close_screen)
	head.add_child(close)
	var card := UIUtil.panel(&"CardPanel")
	side.add_child(card)
	var box := UIUtil.vbox(4)
	card.add_child(box)
	_title = UIUtil.label("", &"SubHeaderLabel")
	_title.clip_text = true
	_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	box.add_child(_title)
	_what = UIUtil.label("", &"BoldLabel")
	_what.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_what)
	_where = UIUtil.label("", &"SmallLabel")
	_where.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_where)
	var go := UIUtil.hbox(10)
	box.add_child(go)
	_jump = UIUtil.button("ไปทันที", &"PrimaryButton", Vector2(0, 56))
	_jump.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_jump.pressed.connect(func() -> void: _go(jump_chosen))
	go.add_child(_jump)
	_walk = UIUtil.button("เดินไป", &"", Vector2(0, 56))
	_walk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_walk.pressed.connect(func() -> void: _go(walk_chosen))
	go.add_child(_walk)
	_scroll = TouchScroll.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(_scroll)
	_list = UIUtil.vbox(6)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_list)
	safe.resized.connect(_fit)
	_root.resized.connect(_fit)


## The map as big a square as the screen leaves beside the words' column.
func _fit() -> void:
	if view == null or not is_open:
		return
	# (The container itself grows with the map in it: a screen that got lower would never tell.)
	var safe := _root.get_child(1) as SafeAreaContainer
	var room := _root.size - Vector2(safe.get_theme_constant("margin_left") + safe.get_theme_constant("margin_right"),
		safe.get_theme_constant("margin_top") + safe.get_theme_constant("margin_bottom"))
	var edge := (_row.get_parent() as Control).get_theme_stylebox("panel").get_minimum_size() + Vector2(6, 6)
	var side := floorf(minf(room.y - edge.y, room.x - edge.x - SIDE - GAP))
	view.custom_minimum_size = Vector2(side, side)


## Opens on `p_zone`, the town, with `id` chosen (the elder at first).
func open_map(p_zone: Zone, id := "") -> void:
	if p_zone == null or not p_zone.is_town or not is_instance_valid(p_zone.hero):
		return
	zone = p_zone
	is_open = true
	# The town goes on under it (Main._screen_open holds back what is tapped behind it).
	_root.visible = true
	AudioManager.play_ui(&"ui_open")
	_fit()
	_fill_list()
	view.show_town(zone, "")
	choose(id if id != "" else (Tutorial.target if TownGuide.SERVICES.has(Tutorial.target) else "elder"))


func close_screen() -> void:
	is_open = false
	_root.visible = false
	# A closed screen keeps nothing: its list and picture are made again when it opens.
	UIUtil.clear(_list)
	_buttons.clear()
	view.let_go()
	zone = null


func choose(id: String) -> void:
	var p := TownGuide.place(id)
	if p.is_empty() or zone == null or not is_instance_valid(zone.hero):
		return
	if _buttons.has(chosen):
		UIUtil.mark_tab(_buttons[chosen], false)
	chosen = id
	if _buttons.has(id):
		UIUtil.mark_tab(_buttons[id], true)
	view.choose(id)
	_title.text = String(p.title)
	_what.text = String(p["for"])
	var far := roundi(TownPlan.walk_length(zone.hero.global_position, p.stand))
	_where.text = "%s\nห่าง %d ม." % [TownGuide.where_text(p), far]


func _go(way: Signal) -> void:
	var p := TownGuide.place(chosen)
	close_screen()
	if not p.is_empty():
		way.emit(p)


func _fill_list() -> void:
	UIUtil.clear(_list)
	_buttons.clear()
	for group in GROUPS:
		_list.add_child(UIUtil.label(String(group[0]), &"SmallLabel"))
		var grid := GridContainer.new()
		grid.columns = 2
		grid.add_theme_constant_override("h_separation", 6)
		grid.add_theme_constant_override("v_separation", 6)
		_list.add_child(grid)
		var ids: Array = group[1]
		if ids.is_empty():
			ids = TownPlan.DISTRICTS.map(func(d: Dictionary) -> String: return TownGuide.VIEW + String(d.id))
			grid.columns = 1
		for id: String in ids:
			var b := UIUtil.button(String(TownGuide.place(id).name), &"TabButton", Vector2(0, 48))
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.clip_text = true
			b.pressed.connect(choose.bind(id))
			grid.add_child(b)
			_buttons[id] = b
			UIUtil.mark_tab(b, false)
