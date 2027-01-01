class_name WorldMapView
extends Control
## The picture of the whole world on the warp crystal's page (assets/ui/world_map/world_map.webp,
## a diorama drawn by tests/tools/world_map_art.py): every map's own spot on the trail in
## MapPlan's order, with its name, its band and how it stands to the hero. A finger or the mouse
## drags it about (it glides on); a tap takes the map under it.
##
## The names and spots are drawn once on the paper, which then only moves: dragging draws
## nothing new. `let_go` drops the picture when the page closes.

signal picked(id: StringName)

const ART := "res://assets/ui/world_map/world_map.webp"
## The paper's size (canvas px) and where each map's spot is on it (world_map_art's JSON).
const PAPER := Vector2(3600, 1080)
const SPOTS := {
	&"town": Vector2(0.0472, 0.6481), &"meadow": Vector2(0.1139, 0.7963), &"dark_forest": Vector2(0.1472, 0.4907), &"desert": Vector2(0.2111, 0.7778),
	&"snow": Vector2(0.2417, 0.4259), &"volcano": Vector2(0.3, 0.6759), &"graveyard": Vector2(0.3611, 0.8426), &"swamp": Vector2(0.3944, 0.5648),
	&"storm": Vector2(0.4222, 0.3056), &"sky": Vector2(0.4806, 0.4444), &"abyss": Vector2(0.4861, 0.8241), &"void": Vector2(0.5556, 0.6667),
	&"dawn_forest": Vector2(0.5917, 0.3796), &"crystal_valley": Vector2(0.6472, 0.713), &"sky_citadel": Vector2(0.6778, 0.3704), &"eclipse_realm": Vector2(0.7333, 0.6667),
	&"lotus_sanctum": Vector2(0.775, 0.3519), &"drowned_abyss": Vector2(0.8083, 0.7685), &"sky_dragon_isle": Vector2(0.8583, 0.4722), &"heaven_realm": Vector2(0.9306, 0.3704),
	&"underworld": Vector2(0.95, 0.7778),
}
const SPOT_R := 23.0
const NAME_FONT := 18
const BAND_FONT := 16
const CHAPTER_FONT := 30
## A finger that moved this far drags the map; one that did not picks.
const SLIDE := 10.0
const GLIDE := 5.0
## How a map stands to the hero.
enum { HERE, BEST, OPEN, BELOW, LOCKED }

const GOOD := Color("7df08a")
const INK := Color("10192b")

var chosen: StringName = &""
## Map id -> {state, here (bool)}: what the marks were last drawn from.
var states := {}
## Map id -> the box a tap on it counts in (paper px).
var boxes := {}
var _paper: Control
var _art: TextureRect
var _marks: Control
var _pin: Control
var _pin_at := Vector2.ZERO
var _clock := 0.0
var _held := false
var _dragging := false
var _from := Vector2.ZERO
var _speed := Vector2.ZERO
var _last_move := 0
var _slide: Tween


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	_paper = Control.new()
	_paper.size = PAPER
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_paper)
	_art = TextureRect.new()
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_SCALE
	_art.size = PAPER
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.add_child(_art)
	_marks = Control.new()
	_marks.size = PAPER
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	_paper.add_child(_marks)
	_pin = Control.new()
	_pin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pin.draw.connect(_draw_pin)
	_paper.add_child(_pin)
	resized.connect(func() -> void: _move_to(_paper.position))
	set_process(false)


## Shows the picture and the marks of `p_states` ({id: {state, here}}).
func open(p_states: Dictionary) -> void:
	if _art.texture == null and ResourceLoader.exists(ART):
		_art.texture = ResourceLoader.load(ART, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE)
	set_states(p_states)
	set_process(true)


func set_states(p_states: Dictionary) -> void:
	states = p_states
	_pin.visible = false
	for id: StringName in states:
		if bool(states[id].here) and SPOTS.has(id):
			_pin_at = spot(id) - Vector2(0, SPOT_R + 6.0)
			_pin.visible = true
	_lay()


func choose(id: StringName) -> void:
	chosen = id
	_marks.queue_redraw()


## Lets the picture go (the page is closed).
func let_go() -> void:
	_art.texture = null
	states = {}
	boxes = {}
	_held = false
	_speed = Vector2.ZERO
	if _slide != null:
		_slide.kill()
	set_process(false)


static func spot(id: StringName) -> Vector2:
	return (SPOTS[id] as Vector2) * PAPER


## The map in the middle of the view: at once, or gliding there.
func look_at_map(id: StringName, gently := false) -> void:
	if SPOTS.has(id):
		look_at_spot(spot(id), gently)


func look_at_spot(at: Vector2, gently := false) -> void:
	_speed = Vector2.ZERO
	if _slide != null:
		_slide.kill()
	var to := _kept(size * 0.5 - (at + Vector2(0, -30)) * _paper.scale.x)
	if not gently or not is_inside_tree():
		_move_to(to)
		return
	_slide = create_tween()
	_slide.tween_method(_move_to, _paper.position, to, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Where the map's spot is on the screen now.
func on_screen(id: StringName) -> Vector2:
	return _paper.position + spot(id) * _paper.scale.x


## The map whose mark is at `at` (this control's px), &"" for none.
func map_at(at: Vector2) -> StringName:
	var p := (at - _paper.position) / _paper.scale.x
	var best: StringName = &""
	var near := INF
	for id: StringName in boxes:
		if (boxes[id] as Rect2).grow(6.0).has_point(p):
			var far := p.distance_to((boxes[id] as Rect2).get_center())
			if far < near:
				near = far
				best = id
	return best


# --- The hand -----------------------------------------------------------------------------------

func _kept(at: Vector2) -> Vector2:
	var k := _paper.scale.x
	var least := size - PAPER * k
	return Vector2(clampf(at.x, minf(least.x, 0.0), 0.0), clampf(at.y, minf(least.y, 0.0), 0.0))


func _move_to(at: Vector2) -> void:
	# (A screen larger than the paper: the paper grows to fill it.)
	var k := maxf(1.0, maxf(size.x / PAPER.x, size.y / PAPER.y))
	if not is_equal_approx(k, _paper.scale.x):
		_paper.scale = Vector2(k, k)
	_paper.position = _kept(at)


func _gui_input(event: InputEvent) -> void:
	var press := event as InputEventMouseButton
	if press != null:
		if press.button_index == MOUSE_BUTTON_LEFT:
			if press.pressed:
				_held = true
				_dragging = false
				_from = press.position
				_speed = Vector2.ZERO
				if _slide != null:
					_slide.kill()
			elif _held:
				_held = false
				if not _dragging:
					var id := map_at(press.position)
					if id != &"":
						picked.emit(id)
				elif Time.get_ticks_msec() - _last_move > 90:
					_speed = Vector2.ZERO
			accept_event()
		elif press.pressed and press.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
			_move_to(_paper.position + Vector2(120, 0))
			accept_event()
		elif press.pressed and press.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
			_move_to(_paper.position - Vector2(120, 0))
			accept_event()
		return
	var move := event as InputEventMouseMotion
	if move != null and _held:
		if not _dragging and move.position.distance_to(_from) < SLIDE:
			return
		_dragging = true
		var now := Time.get_ticks_msec()
		var gap := clampf((now - _last_move) / 1000.0, 0.004, 0.1)
		_last_move = now
		_speed = _speed.lerp(move.relative / gap, 0.35).limit_length(4200.0)
		_move_to(_paper.position + move.relative)
		accept_event()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not _held and _speed.length_squared() > 400.0:
		_move_to(_paper.position + _speed * delta)
		_speed *= exp(-GLIDE * delta)
	if _pin.visible:
		_clock += delta
		_pin.position = _pin_at - Vector2(0, absf(sin(_clock * 3.2)) * 9.0)


# --- The marks ------------------------------------------------------------------------------------

func _font() -> Font:
	return get_theme_font("font", &"BoldLabel")


func _width(text: String, font_size: int) -> float:
	return _font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


func _lay() -> void:
	boxes = {}
	for id: StringName in states:
		if not SPOTS.has(id):
			continue
		var at := spot(id)
		var plate := _plate(id)
		boxes[id] = plate.merge(Rect2(at - Vector2(SPOT_R, SPOT_R), Vector2(SPOT_R, SPOT_R) * 2.0))
	_marks.queue_redraw()
	_pin.queue_redraw()


## The name's plate under a map's spot.
func _plate(id: StringName) -> Rect2:
	var w := _width(name_of(id), NAME_FONT)
	w = maxf(w, _width(band_of(id), BAND_FONT)) + 24.0
	var at := spot(id)
	return Rect2(at.x - w * 0.5, at.y + SPOT_R + 3.0, w, 50.0)


static func name_of(id: StringName) -> String:
	return String(ZoneData.get_zone(id).name)


static func band_of(id: StringName) -> String:
	return "เมือง · ปลอดภัย" if id == &"town" else MapPlan.band(id)


static func color_of(id: StringName) -> Color:
	var chapter := MapPlan.chapter_of(id)
	return Color("ffd98a") if chapter < 0 else MapPlan.CHAPTERS[chapter].color


func _draw_marks() -> void:
	if states.is_empty():
		return
	var font := _font()
	for ch: Dictionary in MapPlan.CHAPTERS:
		_draw_chapter(ch)
	var box := StyleBoxFlat.new()
	box.set_corner_radius_all(13)
	box.shadow_color = Color(0, 0, 0, 0.35)
	box.shadow_size = 5
	box.shadow_offset = Vector2(0, 3)
	for id: StringName in states:
		if not SPOTS.has(id):
			continue
		var s: int = states[id].state
		var at := spot(id)
		var color := color_of(id)
		var plate := _plate(id)
		var on := id == chosen
		box.bg_color = Color(INK, 0.9) if s != LOCKED else Color("2b3140", 0.86)
		if s == BEST:
			box.bg_color = Color("12402c", 0.94)
		box.border_color = Color("ffe08a") if on else (GOOD if s == BEST else (Color(color, 0.85) if s != LOCKED else Color("7d879b")))
		box.set_border_width_all(3 if on or s == BEST else 2)
		_marks.draw_style_box(box, plate)
		var text := Color("fff4de") if s != LOCKED else Color("b9c0cd")
		if s == BELOW:
			text = Color("cfd6e2")
		font.draw_string(_marks.get_canvas_item(), Vector2(plate.position.x, plate.position.y + 21), name_of(id), HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, NAME_FONT, text)
		font.draw_string(_marks.get_canvas_item(), Vector2(plate.position.x, plate.position.y + 41), band_of(id), HORIZONTAL_ALIGNMENT_CENTER, plate.size.x, BAND_FONT, color.lightened(0.25) if s != LOCKED else Color("9aa3b4"))
		_draw_spot(at, s, color, on)
		if s == BEST or bool(states[id].get("best", false)):
			_draw_tag(at - Vector2(0, SPOT_R + 20.0 + (46.0 if bool(states[id].here) else 0.0)), "เหมาะกับคุณ", GOOD, INK)


## A map's medal on the trail: a star for an open one, a tick for one the hero outgrew, a
## padlock for a locked one.
func _draw_spot(at: Vector2, s: int, color: Color, on: bool) -> void:
	if on:
		_marks.draw_circle(at, SPOT_R + 9.0, Color("ffe08a", 0.55), true, -1.0, true)
	elif s == BEST:
		_marks.draw_circle(at, SPOT_R + 9.0, Color(GOOD, 0.5), true, -1.0, true)
	_marks.draw_circle(at + Vector2(0, 3), SPOT_R + 1.0, Color(0, 0, 0, 0.35), true, -1.0, true)
	_marks.draw_circle(at, SPOT_R, Color("fff3d0") if s != LOCKED else Color("aab2c2"), true, -1.0, true)
	var inner := color.darkened(0.18)
	match s:
		BEST:
			inner = Color("25a65a")
		BELOW:
			inner = color.lerp(Color("7c8798"), 0.55)
		LOCKED:
			inner = Color("535c6e")
	_marks.draw_circle(at, SPOT_R - 4.0, inner, true, -1.0, true)
	_marks.draw_circle(at - Vector2(0, 4), SPOT_R - 9.0, Color(1, 1, 1, 0.13), true, -1.0, true)
	match s:
		LOCKED:
			_marks.draw_arc(at - Vector2(0, 3), 5.5, PI, TAU, 12, Color("e6eaf2"), 3.0, true)
			_marks.draw_rect(Rect2(at - Vector2(8, 3), Vector2(16, 12)), Color("e6eaf2"))
			_marks.draw_circle(at + Vector2(0, 3), 2.2, Color("535c6e"), true, -1.0, true)
		BELOW:
			_marks.draw_polyline(PackedVector2Array([at + Vector2(-8, 0), at + Vector2(-2, 7), at + Vector2(9, -7)]), Color("f2f6ff"), 4.0, true)
		_:
			var star := PackedVector2Array()
			for k in 10:
				var a := -PI * 0.5 + PI * 0.2 * k
				star.append(at + Vector2(cos(a), sin(a)) * (12.5 if k % 2 == 0 else 5.6))
			_marks.draw_colored_polygon(star, Color("ffe57a"))


func _draw_tag(at: Vector2, text: String, color: Color, ink: Color) -> void:
	var w := _width(text, 17) + 24.0
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = Color("f4fff0")
	box.set_border_width_all(2)
	box.set_corner_radius_all(13)
	_marks.draw_style_box(box, Rect2(at.x - w * 0.5, at.y - 14.0, w, 28.0))
	_font().draw_string(_marks.get_canvas_item(), Vector2(at.x - w * 0.5, at.y + 6.0), text, HORIZONTAL_ALIGNMENT_CENTER, w, 17, ink)


## A chapter's name over its land.
func _draw_chapter(ch: Dictionary) -> void:
	var top := INF
	var mid := 0.0
	for id: StringName in ch.zones:
		top = minf(top, spot(id).y)
		mid += spot(id).x / (ch.zones as Array).size()
	var font := TravelScreen.heading_font()
	var at := chapter_spot(ch)
	var w := font.get_string_size(ch.name, HORIZONTAL_ALIGNMENT_LEFT, -1, CHAPTER_FONT).x + 60.0
	var rid := _marks.get_canvas_item()
	font.draw_string_outline(rid, at - Vector2(w * 0.5, 0), ch.name, HORIZONTAL_ALIGNMENT_CENTER, w, CHAPTER_FONT, 12, Color(INK, 0.85))
	font.draw_string(rid, at - Vector2(w * 0.5, 0), ch.name, HORIZONTAL_ALIGNMENT_CENTER, w, CHAPTER_FONT, (ch.color as Color).lightened(0.35))


## Where a chapter's name stands.
static func chapter_spot(ch: Dictionary) -> Vector2:
	var mid := 0.0
	for id: StringName in ch.zones:
		mid += spot(id).x / (ch.zones as Array).size()
	return Vector2(mid, 128.0)


## "คุณอยู่ที่นี่" over the map the hero stands on.
func _draw_pin() -> void:
	var w := _width("คุณอยู่ที่นี่", 17) + 24.0
	var box := StyleBoxFlat.new()
	box.bg_color = Color("ff5a4a")
	box.border_color = Color("fff3d0")
	box.set_border_width_all(2)
	box.set_corner_radius_all(13)
	_pin.draw_colored_polygon(PackedVector2Array([Vector2(-10, -16), Vector2(10, -16), Vector2(0, 0)]), Color("fff3d0"))
	_pin.draw_style_box(box, Rect2(-w * 0.5, -43.0, w, 28.0))
	_pin.draw_colored_polygon(PackedVector2Array([Vector2(-7, -17.5), Vector2(7, -17.5), Vector2(0, -4)]), Color("ff5a4a"))
	_font().draw_string(_pin.get_canvas_item(), Vector2(-w * 0.5, -23.0), "คุณอยู่ที่นี่", HORIZONTAL_ALIGNMENT_CENTER, w, 17, Color.WHITE)
