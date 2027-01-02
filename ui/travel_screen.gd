class_name TravelScreen
extends Control
## What a trip shows while the next map is built (Main.go): the map's own picture
## (assets/ui/loading/ZONE.webp, photographed in the game by tests/tools/loading_art), its name
## and level, how far along the building is and a line of advice, in the colours of the start page.
## It lives on Main's fade, which brings it in and out.
##
## One picture is held at a time and only while it is seen: `clear` lets it go, so a map never
## carries it in the phone's memory. Without a picture everything stands on the dark ground.

## The headings' own font: its figures are as strong as its letters. It has no ★, and a browser
## lends none (heading_font).
const HEAD := preload("res://assets/fonts/Mitr-Medium.ttf")
const SYMBOLS := preload("res://assets/fonts/DejaVuSans-Symbols.ttf")
const ART := "res://assets/ui/loading/%s.webp"
const NIGHT := Color("12030f")
const CREAM := Color("fff1cf")
const GOLD := Color("ffc93c")
const EMBER := Color("ff9a2e")
const BLOOD := Color("ff3b1f")
## The picture starts this much larger and settles as the map comes together.
const ZOOM := 0.07
const EMBERS := 16
const TIP_SECONDS := 7.0
## What the player chose while the files of the map ahead do not come (fetching).
signal chosen(what: StringName)
const TIPS: Array[String] = [
	"แตะปุ่มดาบใหญ่มุมขวาล่าง ฮีโร่จะล็อกเป้าแล้วตีให้เอง",
	"ลากนิ้วบนจอครึ่งขวาเพื่อหมุนกล้อง ถ่างสองนิ้วเพื่อซูม",
	"ช่องขอบทอง 3 ช่องเหนือสกิลไว้ใส่บัฟ อย่าลืมกดก่อนสู้บอส",
	"เดินเข้าใกล้เสาวาร์ป แล้วกดปุ่มที่โผล่ขึ้นมาเพื่อข้ามแมพ",
	"ใช้ไอดีเดียวเล่นต่อได้ทั้งมือถือและคอมพิวเตอร์",
]

var share := 0.0
var _shown := 0.0
var _clock := 0.0
var _tip_at := 0.0
var _tip := 0
var _tips: Array[String] = []
var _art: TextureRect
var _shade: TextureRect
var _embers: Control
var _over: Label
var _name: Label
var _stage: Label
var _percent: Label
var _advice: Label
var _ways: HBoxContainer
var _bar: Control
var _safe: SafeAreaContainer
var _seeds: Array[Vector4] = []


func _init() -> void:
	name = "TravelScreen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	clip_contents = true
	visible = false
	var ground := ColorRect.new()
	ground.color = NIGHT
	_fill(ground)
	_art = TextureRect.new()
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_fill(_art)
	_shade = TextureRect.new()
	_shade.texture = _dusk()
	_shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_shade.stretch_mode = TextureRect.STRETCH_SCALE
	_fill(_shade)
	_embers = Control.new()
	_embers.draw.connect(_draw_embers)
	_fill(_embers)
	var dice := RandomNumberGenerator.new()
	dice.seed = 9
	for i in EMBERS:
		_seeds.append(Vector4(dice.randf(), dice.randf(), dice.randf_range(0.05, 0.13), dice.randf_range(1.6, 3.6)))
	_safe = SafeAreaContainer.new()
	# (It asks the browser where the notch is every second: only while it is seen.)
	_safe.process_mode = Node.PROCESS_MODE_DISABLED
	_fill(_safe)
	var frame := UIUtil.margin(0)
	for side in ["left", "right"]:
		frame.add_theme_constant_override("margin_" + side, 44)
	frame.add_theme_constant_override("margin_bottom", 18)
	_safe.add_child(frame)
	var box := UIUtil.vbox(4)
	box.alignment = BoxContainer.ALIGNMENT_END
	frame.add_child(box)
	# The map on the left, how far along it is on the right, both standing on the bar.
	var row := UIUtil.hbox(24)
	box.add_child(row)
	var place := UIUtil.vbox(-4)
	place.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(place)
	_over = _line(&"TitleLabel", 27, GOLD)
	place.add_child(_over)
	_name = _line(&"TitleLabel", 64, CREAM)
	_name.add_theme_constant_override("outline_size", 12)
	place.add_child(_name)
	var work := UIUtil.vbox(-4)
	work.alignment = BoxContainer.ALIGNMENT_END
	row.add_child(work)
	_percent = _line(&"TitleLabel", 38, GOLD)
	_percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	work.add_child(_percent)
	_stage = _line(&"BoldLabel", 25, CREAM)
	_stage.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	work.add_child(_stage)
	_bar = Control.new()
	_bar.custom_minimum_size = Vector2(0, 28)
	_bar.draw.connect(_draw_bar)
	box.add_child(_bar)
	_advice = _line(&"BoldLabel", 25, Color(CREAM, 0.88))
	_advice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_advice)
	_ways = UIUtil.hbox(16)
	_ways.alignment = BoxContainer.ALIGNMENT_END
	_ways.visible = false
	box.add_child(_ways)
	for node in find_children("*", "Control", true, false):
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_process(visible)


## Dresses the screen for a trip to `zone_id`. `note` is the line of a game that comes back by
## itself (SelfRefresh), kept under the bar instead of the building steps.
func open(zone_id: StringName, note := "") -> void:
	var zone := ZoneData.get_zone(zone_id)
	_name.text = String(zone.get("name", ""))
	_over.text = headline(zone_id)
	_over.visible = _over.text != ""
	show_picture(zone_id)
	offer([])
	share = 0.0
	_shown = 0.0
	_clock = 0.0
	_tips = tips_for(zone_id)
	_tip = randi() % _tips.size()
	_tip_at = 0.0
	_stage.text = note
	visible = true
	set_process(true)
	_safe.process_mode = Node.PROCESS_MODE_INHERIT
	_safe._update_margins()
	_refresh()


func show_picture(zone_id: StringName) -> void:
	var path := picture_of(zone_id)
	_art.texture = ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) if path != "" else null


## The files of the map are still on their way (Main._fetch_map): `p_share` of them are here.
func fetching(p_share: float, what: String) -> void:
	share = p_share
	_shown = minf(_shown, share)
	_stage.text = what


## Buttons under the bar: [[id, text], ...], none for an empty list. A tap emits `chosen`.
func offer(ways: Array) -> void:
	var ids := ways.map(func(way: Array) -> String: return String(way[0]))
	if _ways.get_meta(&"ids", []) == ids:
		return
	_ways.set_meta(&"ids", ids)
	UIUtil.clear(_ways)
	_ways.visible = not ways.is_empty()
	for way: Array in ways:
		var b := UIUtil.button(String(way[1]), &"PrimaryButton" if way == ways[0] else &"", Vector2(210, 60))
		b.pressed.connect(func() -> void: chosen.emit(StringName(way[0])))
		_ways.add_child(b)


## The map is `p_share` built (0 to 1); `what` is what is being done now.
func progress(p_share: float, what: String) -> void:
	share = maxf(share, clampf(p_share, 0.0, 1.0))
	_stage.text = what


func clear() -> void:
	visible = false
	set_process(false)
	_safe.process_mode = Node.PROCESS_MODE_DISABLED
	_art.texture = null


## The picture of a map: its own, one for every guild's hall, "" when there is none or it is
## still on its way to this device (PackWait).
static func picture_of(zone_id: StringName) -> String:
	var path := picture_path(zone_id)
	return path if path != "" and PackWait.here([path]) else ""


static func picture_path(zone_id: StringName) -> String:
	var path := ART % ("guild_hall" if GuildHallData.is_hall(zone_id) else String(zone_id))
	return path if ResourceLoader.exists(path) else ""


## The line over the map's name: who it is for and the boss that waits there.
static func headline(zone_id: StringName) -> String:
	var zone := ZoneData.get_zone(zone_id)
	var parts: PackedStringArray = []
	var level: Array = zone.get("level", [])
	if bool(zone.get("safe", false)):
		parts.append("เขตปลอดภัย")
	elif int(zone.get("star", 0)) > 1:
		parts.append("★%d ขึ้นไป" % int(zone.star))
	elif level.size() == 2:
		parts.append("เลเวล %d" % int(level[0]) if level[0] == level[1] else "เลเวล %d-%d" % [int(level[0]), int(level[1])])
	var boss := String(zone.get("boss", {}).get("monster", ""))
	if zone_id == FoxShrineData.ID:
		boss = String(FoxShrineData.BOSS)
		parts.append("บอสโลก %s" % String(FoxShrineData.monster(FoxShrineData.BOSS).name))
	elif boss != "":
		parts.append("บอส %s" % String(MonsterData.get_monster(StringName(boss)).name))
	var hunted := hunted_for(zone_id, WorldPresence.clock())
	if hunted != "":
		parts.append("ล่า%s" % hunted)
	return "  ·  ".join(parts)


## What the map is hunted for (MapPlan.say), "" while that is not true yet: a find that the
## plan brings starts with it, one that the map always had is told at once.
static func hunted_for(zone_id: StringName, t: float) -> String:
	if not MapPlan.has(zone_id) or not (MapPlan.open(t) or String(MapPlan.MAPS[zone_id].feature.kind) == "own"):
		return ""
	return MapPlan.say(zone_id).replace(" · ", " และ")


## The advice for a trip: what this map alone gives first, then the rest.
static func tips_for(zone_id: StringName) -> Array[String]:
	var out: Array[String] = []
	for id in MountData.ALL:
		if MountData.drop_place(id) == String(ZoneData.get_zone(zone_id).get("name", "")):
			out.append("%s %s" % [String(MountData.info(id).name), MountData.drop_text(id)])
	out.append_array(plan_tips(zone_id, WorldPresence.clock()))
	if zone_id != FoxShrineData.ID:
		out.append("%sเปิดทุก %d ชั่วโมง ครั้งละ %d นาที ชวนกันไปรุมบอสโลก" % [FoxShrineData.TITLE, FoxShrineData.PERIOD / 3600, FoxShrineData.LENGTH / 60])
	out.append_array(TIPS)
	return out


## What is new with the map plan, from its opening on (MapPlan, HuntPoints, FieldEvents): what
## the map ahead is hunted for, its points and what they buy, the events in it.
static func plan_tips(zone_id: StringName, t: float) -> Array[String]:
	var out: Array[String] = []
	if not MapPlan.open(t) or not MapPlan.has(zone_id):
		return out
	out.append("แมพนี้เหมาะกับ %s เด่นเรื่อง%s" % [MapPlan.band(zone_id), MapPlan.say(zone_id)])
	if MapLife.has_points(t):
		var offer := ChatMaps.first_offer(zone_id)
		if not offer.is_empty():
			out.append("ล่าในแมพนี้ได้แต้มล่า ครบ %s แต้มแลก%sได้" % [ChatFacts.thousands(int(offer.cost)), offer.name])
	if MapLife.has_events(t):
		out.append("ทุก %d นาทีมีหีบสมบัติ ฝูงบุก หรือจ่าฝูงในแมพ ดูจุดบนแผนที่เล็ก" % (MapPlan.EVENT_PERIOD / 60))
	return Array(out.map(ChatMaps.spaced), TYPE_STRING, &"", null)


func _process(delta: float) -> void:
	# A slow frame of the building must not make the picture jump.
	var step := minf(delta, 0.05)
	_clock += step
	_shown = move_toward(_shown, share, step * maxf(0.25, (share - _shown) * 5.0))
	_tip_at -= delta
	if _tip_at <= 0.0:
		_tip_at = TIP_SECONDS
		_advice.text = _tips[_tip % _tips.size()]
		_tip += 1
	_refresh()


func _refresh() -> void:
	_art.pivot_offset = size * Vector2(0.5, 0.45)
	_art.scale = Vector2.ONE * (1.0 + ZOOM * (1.0 - smoothstep(0.0, 1.0, minf(_clock / 9.0, 1.0))))
	_percent.text = "%d%%" % int(round(_shown * 100.0))
	_bar.queue_redraw()
	_embers.queue_redraw()


func _draw_bar() -> void:
	var r := Rect2(0, 7, _bar.size.x, 14)
	var track := StyleBoxFlat.new()
	track.bg_color = Color(NIGHT, 0.85)
	track.border_color = Color(GOLD, 0.7)
	track.set_border_width_all(2)
	track.set_corner_radius_all(7)
	_bar.draw_style_box(track, r)
	var inner := r.grow(-3.0)
	var w := inner.size.x * _shown
	if w < 3.0:
		return
	var points := PackedVector2Array([inner.position, inner.position + Vector2(w, 0), inner.position + Vector2(w, inner.size.y), inner.position + Vector2(0, inner.size.y)])
	_bar.draw_polygon(points, PackedColorArray([BLOOD, GOLD, GOLD, BLOOD]))
	# The bright head of the bar.
	var head := inner.position + Vector2(w, inner.size.y * 0.5)
	var beat := 0.8 + 0.2 * sin(_clock * 5.0)
	for k in 4:
		_bar.draw_circle(head, 15.0 - k * 3.4, Color(EMBER.lerp(CREAM, k / 3.0), (0.12 + 0.2 * k) * beat))


## Sparks rising over the picture, as on the start page.
func _draw_embers() -> void:
	for s in _seeds:
		var t := fposmod(s.y + _clock * s.z, 1.0)
		var at := Vector2((s.x + sin((t + s.y) * TAU) * 0.02) * size.x, size.y * (1.04 - t * 1.05))
		var life := sin(t * PI)
		_embers.draw_circle(at, s.w * 2.4, Color(EMBER, 0.16 * life))
		_embers.draw_circle(at, s.w * (1.0 - 0.5 * t), Color(GOLD.lerp(BLOOD, t), 0.85 * life))


func _fill(node: Control) -> void:
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)


## HEAD, with the symbols it lacks.
static func heading_font() -> FontVariation:
	var font := FontVariation.new()
	font.base_font = HEAD
	font.fallbacks = [SYMBOLS]
	return font


func _line(variation: StringName, font_size: int, color: Color) -> Label:
	var line := UIUtil.label("", variation)
	if variation == &"TitleLabel":
		line.add_theme_font_override("font", heading_font())
	line.add_theme_font_size_override("font_size", font_size)
	line.add_theme_color_override("font_color", color)
	line.add_theme_color_override("font_outline_color", Color(NIGHT, 0.9))
	line.add_theme_constant_override("outline_size", 6)
	return line


## Dark at the foot, where the words stand, and a breath of it at the top.
static func _dusk() -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.16, 0.45, 0.72, 1.0])
	g.colors = PackedColorArray([Color(NIGHT, 0.45), Color(NIGHT, 0.0), Color(NIGHT, 0.0), Color(NIGHT, 0.62), Color(NIGHT, 0.96)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.width = 4
	t.height = 128
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(0, 1)
	return t
