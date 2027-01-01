class_name WarpScreen
extends CanvasLayer
## The warp crystal's page: the whole world as one painted map (WorldMapView), every map on
## the trail in the plan's order (MapPlan), and beside it the card of the map tapped: what it
## is hunted for, its real drops, its boss and the way there. "ท้าทายพิเศษ" turns the map over
## to the places outside the trail (WarpChallenges). It opens on the map that suits the hero.
##
## The drops (MapLoot), the hunt points (HuntPoints) and the field events (FieldEvents) are
## asked by path: a build without them shows the card without their lines.

signal warp_chosen(zone_id: StringName)
## The town map asked for (its button is there in the town only).
signal town_map_requested()
## The hero wants the keeper of `place` (TownGuide), in the town.
signal keeper_requested(place: String)
## The hunt points' exchange of a map.
signal hunt_shop_requested(zone_id: StringName)

const LOOT := "res://data/map_loot.gd"
const POINTS := "res://data/hunt_points.gd"
const EVENTS := "res://world/field_events.gd"
## The card's column beside the map (canvas px).
const SIDE := 424.0
const PICTURE := 158.0
## The challenges stand in rows of this many.
const TILES := 3

var is_open := false
var map: WorldMapView
## "world" or "trial": the side the page shows.
var view := "world"
var chosen: StringName = &""
var challenge: StringName = &"fox_shrine"
var _root: Control
var _side: PanelContainer
var _card: VBoxContainer
var _here: Label
var _tabs := {}
var _town: Button
var _chapters: HBoxContainer
var _foot: Control
var _trials: TouchScroll
var _tiles: GridContainer
var _tile_of := {}
## [Label, Callable -> String]: the lines that count time.
var _live: Array = []
var _tick := 0.0
var _seen := ""


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)
	var sea := ColorRect.new()
	sea.color = Color("1b2c4c")
	sea.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.add_child(sea)
	map = WorldMapView.new()
	map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map.picked.connect(choose)
	_root.add_child(map)
	_trials = TouchScroll.new()
	_trials.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_trials.visible = false
	_root.add_child(_trials)
	_tiles = GridContainer.new()
	_tiles.add_theme_constant_override("h_separation", 12)
	_tiles.add_theme_constant_override("v_separation", 12)
	_trials.add_child(_tiles)
	var safe := SafeAreaContainer.new()
	safe.min_margin = 10
	_root.add_child(safe)
	var row := UIUtil.hbox(12)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	safe.add_child(row)
	# Over the map: the two sides of the page and where the hero is, the chapters at its foot.
	var over := UIUtil.vbox(8)
	over.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(over)
	var head := UIUtil.hbox(8)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar := _plate(head, 14.0)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	over.add_child(bar)
	for tab in [["world", "แผนที่โลก"], ["trial", "ท้าทายพิเศษ"]]:
		var b := UIUtil.button(tab[1], &"TabButton", Vector2(150, 52))
		b.pressed.connect(show_view.bind(tab[0]))
		head.add_child(b)
		_tabs[tab[0]] = b
	_here = UIUtil.label("", &"SmallLabel")
	head.add_child(_here)
	var gap := UIUtil.spacer(false)
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	over.add_child(gap)
	_chapters = UIUtil.hbox(6)
	_chapters.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_foot = _plate(_chapters)
	over.add_child(_foot)
	for ch: Dictionary in MapPlan.CHAPTERS:
		var b := UIUtil.button(ch.name, &"TabButton", Vector2(0, 46))
		b.name = String(ch.id)
		b.add_theme_font_size_override("font_size", 16)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.add_theme_color_override("font_color", (ch.color as Color).lightened(0.3))
		b.pressed.connect(func() -> void: map.look_at_spot(_middle(ch), true))
		_chapters.add_child(b)
	_side = UIUtil.panel(&"GlassPanel")
	_side.name = "MapCard"
	_side.custom_minimum_size = Vector2(SIDE, 0)
	row.add_child(_side)
	var column := UIUtil.vbox(8)
	_side.add_child(column)
	var top := UIUtil.hbox(8)
	column.add_child(top)
	_town = UIUtil.button("", &"", Vector2(0, 52))
	_town.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_town.pressed.connect(_to_town)
	top.add_child(_town)
	var close := UIUtil.button("ปิด", &"", Vector2(110, 52))
	close.pressed.connect(close_warp)
	top.add_child(close)
	_card = UIUtil.vbox(6)
	_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_card)
	_side.item_rect_changed.connect(_fit)
	_root.resized.connect(_fit)
	set_process(false)


## A dark plate under buttons that lie on the picture: no name of the map shows through them.
static func _plate(content: Control, right := 5.0) -> PanelContainer:
	var plate := PanelContainer.new()
	plate.mouse_filter = Control.MOUSE_FILTER_STOP
	var dark := StyleBoxFlat.new()
	dark.bg_color = Color("10192b", 0.9)
	dark.set_corner_radius_all(18)
	dark.set_content_margin_all(5)
	dark.content_margin_right = right
	plate.add_theme_stylebox_override("panel", dark)
	plate.add_child(content)
	return plate


## The map fills what the card leaves, to the edges of the screen.
func _fit() -> void:
	if not is_open:
		return
	var right := _side.global_position.x - 8.0
	map.offset_right = right - _root.size.x
	_trials.offset_right = right - _root.size.x
	_trials.offset_left = _side.get_parent_control().global_position.x
	_trials.offset_top = 82.0
	_trials.offset_bottom = -8.0
	var room := right - _trials.offset_left
	# (A square screen has the height for larger ones, two in a row.)
	var across := 2 if _root.size.y >= 900.0 else TILES
	_tiles.columns = across
	var wide := floorf((room - 12.0 * across) / across)
	var rows := ceili(float(WarpChallenges.ORDER.size()) / across)
	var high := clampf((_root.size.y - 90.0) / rows - 12.0, 130.0, maxf(130.0, wide * 0.6))
	for id in _tile_of:
		(_tile_of[id] as Control).custom_minimum_size = Vector2(wide, floorf(high))


## Every place the crystal can send the hero, in travel order.
static func destinations() -> Array[StringName]:
	ZoneData.ensure()
	var out: Array[StringName] = [&"town"]
	var id: StringName = &"meadow"
	while id != &"" and ZoneData.ZONES.has(id) and not out.has(id):
		out.append(id)
		id = StringName(ZoneData.get_zone(id).get("next", &""))
	return out


static func unlocked(zone_id: StringName, level: int) -> bool:
	return ZoneData.access_reason(zone_id, level, int(Game.paragon().level)).is_empty()


func open_warp() -> void:
	is_open = true
	# The game keeps running under it (auto-hunt goes on; Main._screen_open holds back world taps).
	_root.visible = true
	AudioManager.play_ui(&"ui_open")
	set_process(true)
	_tick = 1.0
	var best := MapPlan.best_for(int(Game.profile.get("level", 1)), int(Game.paragon().level))
	chosen = best
	map.open(_states())
	_head()
	show_view("world")
	_fit()
	map.look_at_map(best)
	# (Once more when the boxes have their places: the card's width is not known before.)
	_settle.call_deferred(best)


func _settle(best: StringName) -> void:
	if is_open and chosen == best:
		_fit()
		map.look_at_map(best)


func close_warp() -> void:
	is_open = false
	_root.visible = false
	set_process(false)
	# A closed screen keeps nothing: its card and picture are made again when it opens.
	_live.clear()
	UIUtil.clear(_card)
	UIUtil.clear(_tiles)
	_tile_of.clear()
	map.let_go()


func show_view(which: String) -> void:
	view = which
	for id in _tabs:
		UIUtil.mark_tab(_tabs[id], id == which, &"TabButton")
	map.visible = which == "world"
	_foot.visible = which == "world"
	_trials.visible = which == "trial"
	if which == "trial":
		_fill_tiles()
		_choose_challenge(challenge)
	else:
		UIUtil.clear(_tiles)
		_tile_of.clear()
		choose(chosen)


## Shows map `id`'s card.
func choose(id: StringName) -> void:
	chosen = id
	map.choose(id)
	# The chapter the map belongs to is lit at the foot of the picture.
	var at := MapPlan.chapter_of(id)
	for i in _chapters.get_child_count():
		(_chapters.get_child(i) as Button).theme_type_variation = &"ChosenTab" if i == at else &"TabButton"
	_build_card()


# --- What is shown ------------------------------------------------------------------------------

static func state_of(id: StringName) -> int:
	var level := int(Game.profile.get("level", 1))
	var stars := int(Game.paragon().level)
	if not unlocked(id, level):
		return WorldMapView.LOCKED
	if id == &"town":
		return WorldMapView.OPEN
	if id == MapPlan.best_for(level, stars):
		return WorldMapView.BEST
	return WorldMapView.BELOW if MapPlan.fit(id, level, stars) < 0 else WorldMapView.OPEN


func _states() -> Dictionary:
	var out := {}
	for id in destinations():
		out[id] = {"state": state_of(id), "here": id == Game.current_zone}
	return out


func _head() -> void:
	var level := int(Game.profile.get("level", 1))
	var stars := int(Game.paragon().level)
	_seen = "%d|%d|%s" % [level, stars, Game.current_zone]
	_here.text = "%s · อยู่ที่ %s" % ["Lv.%d" % level if stars <= 0 else "★%d" % stars, ZoneData.get_zone(Game.current_zone).name]
	_town.text = "แผนที่เมือง" if Game.current_zone == &"town" else "กลับหมู่บ้าน"


func _to_town() -> void:
	close_warp()
	if Game.current_zone == &"town":
		town_map_requested.emit()
	else:
		warp_chosen.emit(&"town")


static func _middle(ch: Dictionary) -> Vector2:
	var sum := Vector2.ZERO
	for id: StringName in ch.zones:
		sum += WorldMapView.spot(id)
	return sum / (ch.zones as Array).size()


func _process(delta: float) -> void:
	_tick -= delta
	if _tick > 0.0:
		return
	_tick = 1.0
	for pair in _live:
		if is_instance_valid(pair[0]):
			_say(pair[0], String((pair[1] as Callable).call()))
	# The hero levels up or is carried home while the page is open.
	if _seen != "%d|%d|%s" % [int(Game.profile.get("level", 1)), int(Game.paragon().level), Game.current_zone]:
		_head()
		map.set_states(_states())
		if view == "world":
			_build_card()


static func _say(line: Label, text: String) -> void:
	if line.text != text:
		line.text = text
		line.visible = text != ""


func _live_line(variation: StringName, color: Color, say: Callable) -> Label:
	var line := _wrapped("", variation, color)
	line.visible = false
	_say(line, String(say.call()))
	_live.append([line, say])
	return line


static func _wrapped(text: String, variation: StringName, color := Color.TRANSPARENT) -> Label:
	var line := UIUtil.label(text, variation)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if color.a > 0.0:
		line.add_theme_color_override("font_color", color)
	return line


static func _ask(path: String, method: StringName, args: Array) -> Variant:
	return (load(path) as Script).callv(method, args) if ResourceLoader.exists(path) else null


## The picture over the card, with `tag` in its corner.
func _picture(texture: Texture2D, tag: String, color: Color) -> void:
	var frame := PanelContainer.new()
	var edge := StyleBoxFlat.new()
	edge.bg_color = Color("0c1424")
	edge.border_color = Color("f5d692")
	edge.set_border_width_all(2)
	edge.set_corner_radius_all(8)
	edge.set_content_margin_all(2)
	frame.add_theme_stylebox_override("panel", edge)
	_card.add_child(frame)
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.custom_minimum_size = Vector2(0, PICTURE)
	frame.add_child(art)
	if tag == "":
		return
	var chip := Label.new()
	chip.text = tag
	chip.add_theme_font_size_override("font_size", 17)
	chip.add_theme_color_override("font_color", Color("10192b"))
	var pill := StyleBoxFlat.new()
	pill.bg_color = color
	pill.set_corner_radius_all(11)
	pill.content_margin_left = 11
	pill.content_margin_right = 11
	pill.content_margin_top = 2
	pill.content_margin_bottom = 2
	chip.add_theme_stylebox_override("normal", pill)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	chip.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var inset := UIUtil.margin(7)
	inset.add_child(chip)
	frame.add_child(inset)


func _title(text: String, beside: String, color: Color) -> void:
	var line := UIUtil.hbox(8)
	_card.add_child(line)
	var title := UIUtil.label(text, &"SubHeaderLabel")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	line.add_child(title)
	if beside != "":
		var band := UIUtil.label(beside, &"BoldLabel")
		band.add_theme_color_override("font_color", color)
		line.add_child(band)


func _build_card() -> void:
	_live.clear()
	UIUtil.clear(_card)
	var id := chosen
	var s := state_of(id)
	var here := id == Game.current_zone
	var tags := {WorldMapView.BEST: ["เหมาะกับคุณ", WorldMapView.GOOD], WorldMapView.LOCKED: ["ยังไม่เปิด", Color("c3cad8")], WorldMapView.BELOW: ["ต่ำกว่าคุณ", Color("c9d6ea")]}
	var tag: Array = tags.get(s, ["", Color.WHITE])
	if here:
		tag = ["คุณอยู่ที่นี่", Color("ffb0a0")]
	var path := TravelScreen.picture_of(id)
	_picture(ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) if path != "" else null, tag[0], tag[1])
	_title(WorldMapView.name_of(id), "" if id == &"town" else MapPlan.band(id), WorldMapView.color_of(id).lightened(0.25))
	if id == &"town":
		_card.add_child(_wrapped("ปลอดภัย มีร้านค้า ช่างตีเหล็ก คลัง และทางเข้าดันเจี้ยนทุกแห่ง", &"SmallLabel"))
		_gap()
	else:
		_map_lines(id)
	var go := UIUtil.button("วาร์ป", &"PrimaryButton", Vector2(0, 62))
	go.name = "WarpButton"
	var reason := ZoneData.access_reason(id, int(Game.profile.get("level", 1)), int(Game.paragon().level))
	if here:
		go.text = "อยู่ที่นี่แล้ว"
	elif reason != "":
		go.text = reason
	go.disabled = here or reason != ""
	go.pressed.connect(func() -> void:
		close_warp()
		warp_chosen.emit(id))
	_card.add_child(go)


func _map_lines(id: StringName) -> void:
	_card.add_child(_live_line(&"BoldLabel", Color("ffd98a"), func() -> String:
		var hunted := TravelScreen.hunted_for(id, WorldPresence.clock())
		return "ล่าที่นี่เพื่อ%s" % hunted if hunted != "" else "เร็วๆ นี้ ล่าที่นี่เพื่อ%s" % MapPlan.say(id).replace(" · ", " และ")))
	if BossWorld.has_boss(id):
		_card.add_child(_live_line(&"SmallLabel", Color("ffc0b4"), func() -> String:
			var down := BossWorld.chip_text(id)
			return down if down != "" else "บอส%s อยู่ในแมพ พร้อมให้ล่า" % BossWorld.boss_name(id)))
	if ResourceLoader.exists(EVENTS):
		_card.add_child(_live_line(&"SmallLabel", Color("a9e6ff"), func() -> String:
			return String(_ask(EVENTS, &"chip_text", [id, WorldPresence.clock()]))))
	if ResourceLoader.exists(POINTS):
		var line := UIUtil.hbox(8)
		_card.add_child(line)
		var mine := _live_line(&"SmallLabel", Color("ffe9a8"), func() -> String:
			var text := String(_ask(POINTS, &"line", [id]))
			line.visible = text != ""
			return text)
		mine.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mine.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(mine)
		var shop := UIUtil.button("แลกแต้มล่า", &"", Vector2(136, 46))
		shop.add_theme_font_size_override("font_size", 17)
		shop.pressed.connect(func() -> void: hunt_shop_requested.emit(id))
		line.add_child(shop)
	var rows: Variant = _ask(LOOT, &"rows", [id, WorldPresence.clock()])
	if not rows is Array or (rows as Array).is_empty():
		_gap()
		return
	_card.add_child(UIUtil.label("ดรอปต่อมอนสเตอร์หนึ่งตัว", &"DimLabel"))
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_child(scroll)
	var list := UIUtil.vbox(3)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for r: Dictionary in rows:
		list.add_child(_drop_row(r))


## One find: its name (a ★ before what the map is hunted for), what the boss surely gives
## and the chance.
func _drop_row(r: Dictionary) -> Control:
	var line := UIUtil.hbox(8)
	var best := bool(r.get("featured", false))
	var what := ("★ " if best else "") + String(r.name)
	if String(r.get("boss", "")) != "":
		what += "  (บอส: %s)" % r.boss
	var name_line := _wrapped(what, &"SmallLabel", Color("ffe08a") if best else Color.TRANSPARENT)
	name_line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(name_line)
	var chance := float(r.get("chance", 0.0))
	var right := UIUtil.label("%s%%" % ChatFacts.pct(chance) if chance > 0.0 else "เฉพาะบอส", &"BoldLabel", HORIZONTAL_ALIGNMENT_RIGHT)
	right.add_theme_color_override("font_color", Color("ffe08a") if best else Color("dfe8f4"))
	line.add_child(right)
	# (Room for the scroll bar.)
	line.add_child(UIUtil.margin(2))
	return line


func _gap() -> void:
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(gap)


# --- ท้าทายพิเศษ -----------------------------------------------------------------------------------

func _sheet() -> Texture2D:
	return ResourceLoader.load(WarpChallenges.SHEET, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) if ResourceLoader.exists(WarpChallenges.SHEET) else null


func _fill_tiles() -> void:
	UIUtil.clear(_tiles)
	_tile_of.clear()
	var sheet := _sheet()
	for c in WarpChallenges.all(WorldPresence.clock()):
		var tile := UIUtil.button("", &"", Vector2(200, 130))
		tile.pressed.connect(_choose_challenge.bind(StringName(c.id)))
		_tiles.add_child(tile)
		_tile_of[c.id] = tile
		var art := TextureRect.new()
		art.texture = WarpChallenges.picture(sheet, c.id) if sheet != null else null
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 4)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if String(c.problem) != "":
			art.modulate = Color(0.62, 0.66, 0.76)
		tile.add_child(art)
		var foot := PanelContainer.new()
		var shade := StyleBoxFlat.new()
		shade.bg_color = Color(0.04, 0.07, 0.14, 0.86)
		shade.content_margin_left = 10
		shade.content_margin_right = 10
		shade.content_margin_top = 4
		shade.content_margin_bottom = 5
		foot.add_theme_stylebox_override("panel", shade)
		foot.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE, Control.PRESET_MODE_MINSIZE, 4)
		foot.grow_vertical = Control.GROW_DIRECTION_BEGIN
		foot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(foot)
		var words := UIUtil.vbox(0)
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		foot.add_child(words)
		var name_line := UIUtil.label(c.name, &"BoldLabel")
		name_line.clip_text = true
		words.add_child(name_line)
		var need := UIUtil.label(c.need if String(c.problem) != "" else c.runs, &"SmallLabel")
		need.clip_text = true
		need.add_theme_color_override("font_color", Color("ffb4a8") if String(c.problem) != "" else Color("a8efb6"))
		words.add_child(need)
	_fit()


func _choose_challenge(id: StringName) -> void:
	challenge = id
	for other in _tile_of:
		(_tile_of[other] as Button).theme_type_variation = &"PrimaryButton" if other == id else &""
	_live.clear()
	UIUtil.clear(_card)
	var c := WarpChallenges.one(id, WorldPresence.clock())
	var ready := String(c.problem) == ""
	var path := TravelScreen.picture_of(id)
	_picture(ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) if path != "" else null, "เข้าได้" if ready else "ยังไม่ถึงเงื่อนไข",
		WorldMapView.GOOD if ready else Color("c3cad8"))
	_title(c.name, "", Color.WHITE)
	_card.add_child(_wrapped(c.need, &"BoldLabel", Color("a8efb6") if ready else Color("ffb4a8")))
	_card.add_child(_live_line(&"BoldLabel", Color("ffd98a"), func() -> String: return String(WarpChallenges.one(id, WorldPresence.clock()).runs)))
	_card.add_child(_live_line(&"SmallLabel", Color("a9e6ff"), func() -> String: return String(WarpChallenges.one(id, WorldPresence.clock()).state)))
	var scroll := TouchScroll.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card.add_child(scroll)
	var list := UIUtil.vbox(6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	for text: String in c.gives:
		list.add_child(_wrapped(text, &"SmallLabel"))
	var place := String(c.place)
	var go := UIUtil.button("วาร์ป", &"PrimaryButton", Vector2(0, 62))
	go.name = "WarpButton"
	if place == "":
		var here: bool = id == Game.current_zone
		if here or not ready:
			go.text = "อยู่ที่นี่แล้ว" if here else String(c.problem)
			go.disabled = true
	else:
		go.text = "ไปหา%s" % TownGuide.place(place).title
		go.clip_text = true
	go.pressed.connect(func() -> void:
		close_warp()
		if place == "":
			warp_chosen.emit(id)
		else:
			keeper_requested.emit(place))
	_card.add_child(go)
