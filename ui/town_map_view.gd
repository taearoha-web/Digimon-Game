class_name TownMapView
extends Control
## The picture of the town on the town map's page (TownMapArt), a pin for every service of
## it (TownGuide.places) pushed apart where they crowd, the quarters' names, the place chosen
## and the way there, and the hero ("คุณอยู่ที่นี่") moving on it. A tap takes the nearest pin,
## else the quarter under the finger.

signal picked(id: String)

## Metres from the middle of the picture to its edge.
const REACH := 152.0
## A pin's radius and the finger's reach round it (px).
const PIN := 17.0
const FINGER := 40.0
const FONT := 15
const NAME_FONT := 17

var zone: Zone
var chosen := ""
var _land: ArrayMesh
var _pins: ArrayMesh
## Place id -> where its pin stands (px).
var spots := {}
## Quarter id -> the middle of its name (px).
var names := {}
var _you: Control
var _tick := 0.0
var _laid := Vector2.ZERO


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true
	resized.connect(_lay)
	_you = Control.new()
	_you.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_you.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_you.draw.connect(_draw_you)
	add_child(_you)


func show_town(p_zone: Zone, id: String) -> void:
	zone = p_zone
	chosen = id
	if _land == null:
		_land = TownMapArt.town()
	_lay()


func choose(id: String) -> void:
	chosen = id
	_pin_up()
	queue_redraw()


## Lets the picture go (the page is closed).
func let_go() -> void:
	_land = null
	_pins = null
	zone = null
	_laid = Vector2.ZERO


func _process(delta: float) -> void:
	_tick -= delta
	if _tick <= 0.0 and is_visible_in_tree():
		_tick = 0.1
		_you.queue_redraw()


func _scale() -> float:
	return minf(size.x, size.y) * 0.5 / REACH


## Where a spot of the town is on the picture.
func to_map(at: Vector3) -> Vector2:
	return size * 0.5 + Vector2(at.x, at.z) * _scale()


# --- The pins ---------------------------------------------------------------------------------

func _label_width(text: String, font_size: int) -> float:
	return get_theme_default_font().get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x


## Stands every pin where its place is, then pushes apart the ones that would cover each other
## (a pin with its name under it is one box), never off the picture.
func _lay() -> void:
	if zone == null or size.x < 50.0:
		return
	if _laid != size:
		_laid = size
		spots.clear()
		var ids: Array[String] = []
		var at: Array[Vector2] = []
		var home: Array[Vector2] = []
		var half: Array[Vector2] = []
		for p in TownGuide.places():
			if p.kind != "npc":
				continue
			ids.append(p.id)
			home.append(to_map(p.at) + Vector2(0, 7))
			at.append(home[-1])
			half.append(Vector2(maxf(_label_width(p.name, FONT) * 0.5 + 3.0, PIN + 4.0), PIN + 12.0))
		for turn in 260:
			var moved := false
			for i in ids.size():
				for j in range(i + 1, ids.size()):
					var gap := at[j] - at[i]
					var over := half[i] + half[j] - gap.abs()
					if over.x <= 0.0 or over.y <= 0.0:
						continue
					moved = true
					var push := Vector2(signf(gap.x) if gap.x != 0.0 else 1.0, 0) * over.x if over.x < over.y else Vector2(0, signf(gap.y) if gap.y != 0.0 else 1.0) * over.y
					at[i] -= push * 0.26
					at[j] += push * 0.26
			for i in ids.size():
				if turn < 200:
					at[i] = at[i].lerp(home[i], 0.03)
				at[i] = at[i].clamp(half[i], size - half[i])
			if not moved and turn > 20:
				break
		var taken: Array[Rect2] = []
		for i in ids.size():
			spots[ids[i]] = at[i] - Vector2(0, 11)
			taken.append(pin_box(ids[i]))
		_lay_names(taken)
	_pin_up()
	queue_redraw()


## What pin `id` covers with its name under it (px).
func pin_box(id: String) -> Rect2:
	var half := maxf(_label_width(String(TownGuide.place(id).name), FONT) * 0.5 + 2.0, PIN + 2.0)
	return Rect2((spots[id] as Vector2) - Vector2(half, PIN + 2.0), Vector2(half * 2.0, PIN * 2.0 + FONT + 7.0))


## What the name of quarter `id` covers (px).
func name_box(id: String) -> Rect2:
	var room := Vector2(_label_width(String(TownPlan.district(id).name), NAME_FONT) + 8.0, NAME_FONT + 7.0)
	return Rect2((names[id] as Vector2) - room * 0.5, room)


## Writes every quarter's name on the nearest clear ground to its spot, off the pins, the
## other names and the picture's edge.
func _lay_names(taken: Array[Rect2]) -> void:
	names.clear()
	var picture := Rect2(Vector2.ZERO, size).grow(-3.0)
	for d in TownPlan.DISTRICTS:
		var id := String(d.id)
		var home := size * 0.5 + _name_spot(d) * _scale()
		names[id] = home
		var room := name_box(id).size
		var least := INF
		var best := home
		for y in range(-9, 10):
			for x in range(-9, 10):
				var middle := home + Vector2(x * 10.0, y * 7.0)
				var box := Rect2(middle - room * 0.5, room)
				if not picture.encloses(box):
					continue
				var cost := absf(x * 10.0) + absf(y * 7.0) * 1.3
				for other in taken:
					cost += box.intersection(other).get_area() * 4.0
				if cost < least:
					least = cost
					best = middle
		names[id] = best
		taken.append(name_box(id))


func _pin_up() -> void:
	if zone == null or spots.is_empty():
		return
	var art := TownMapArt.new()
	art.soft = 0.8
	for p in TownGuide.places():
		if not spots.has(p.id):
			continue
		var true_spot := to_map(p.at)
		if true_spot.distance_to(spots[p.id]) > PIN + 3.0:
			# Pushed off its place: a line leads to it.
			art.line(PackedVector2Array([spots[p.id], true_spot]), 2.0, Color(1, 1, 1, 0.75))
			art.disc(true_spot, 3.6, Color.WHITE)
	for p in TownGuide.places():
		if spots.has(p.id) and p.id != chosen:
			art.badge(spots[p.id], PIN, pin_color(p), p.id)
	if spots.has(chosen):
		art.badge(spots[chosen], PIN + 3.0, pin_color(TownGuide.place(chosen)), chosen, true)
	_pins = art.mesh()


## A pin's colour: its quarter's, deep enough for the white sign on it.
static func pin_color(p: Dictionary) -> Color:
	var c: Color = TownPlan.district(String(p.district)).color
	return Color.from_hsv(c.h, clampf(c.s * 1.25 + 0.15, 0.5, 0.95), minf(c.v, 0.78))


# --- Drawing ----------------------------------------------------------------------------------

func _draw() -> void:
	if _land == null or zone == null:
		return
	draw_set_transform(size * 0.5, 0.0, Vector2.ONE * _scale())
	draw_mesh(_land, null)
	draw_set_transform(Vector2.ZERO)
	var font := get_theme_default_font()
	var picked_place := TownGuide.place(chosen)
	if not picked_place.is_empty() and picked_place.kind == "view":
		var d := TownPlan.district(String(picked_place.district))
		if d.has("radius"):
			draw_arc(size * 0.5 + (d.center as Vector2) * _scale(), float(d.radius) * _scale(), 0, TAU, 64, Color.WHITE, 4.0, true)
		else:
			var r: Rect2 = d.rect
			draw_rect(Rect2(size * 0.5 + r.position * _scale(), r.size * _scale()), Color.WHITE, false, 4.0)
	for d in TownPlan.DISTRICTS:
		_name(font, String(d.name), names.get(String(d.id), size * 0.5), NAME_FONT, (d.color as Color).lightened(0.55), TownGuide.VIEW + String(d.id) == chosen)
	if _pins != null:
		draw_mesh(_pins, null)
	for p in TownGuide.places():
		if spots.has(p.id):
			_name(font, String(p.name), spots[p.id] + Vector2(0, PIN + 12.0), FONT, Color("ffe9a8") if p.id == chosen else Color.WHITE, p.id == chosen)


## A quarter's name stands clear of its pins: at the foot of it (metres), or over it.
static func _name_spot(d: Dictionary) -> Vector2:
	match String(d.id):
		"plaza":
			return Vector2(0, 33)
		"market":
			return Vector2(77, 28)
		"academy":
			return Vector2(-82, 28)
		"temple":
			return Vector2(0, -60)
		"portals":
			return Vector2(66, -44)
		"arena":
			return Vector2(92, 108)
		"forest":
			return Vector2(-66, -92)
		"lake":
			return Vector2(-66, 95)
		"avenue":
			return Vector2(0, 84)
	return (d.center as Vector2) + Vector2(0, 15)


func _name(font: Font, text: String, at: Vector2, font_size: int, color: Color, strong := false) -> void:
	var width := _label_width(text, font_size)
	var x := clampf(at.x - width * 0.5, 3.0, size.x - width - 3.0)
	var p := Vector2(x, clampf(at.y + font_size * 0.35, font_size + 2.0, size.y - 5.0))
	draw_string_outline(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 8 if strong else 6, Color(0.1, 0.13, 0.24, 0.92))
	draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


## The hero, its party and the way it is walking.
func _draw_you() -> void:
	if zone == null or not is_instance_valid(zone) or not is_instance_valid(zone.hero):
		return
	var hero := zone.hero
	var here := to_map(hero.global_position)
	if hero.walking_to.is_finite():
		var way := PackedVector2Array([here])
		for p in hero.way_ahead():
			way.append(to_map(p))
		_you.draw_polyline(way, Color(0.2, 0.12, 0.02, 0.8), 7.0, true)
		_you.draw_polyline(way, Color("ffd24a"), 4.0, true)
	for buddy in zone.companions:
		if is_instance_valid(buddy):
			_you.draw_circle(to_map(buddy.global_position), 4.5, Color("12304a"))
			_you.draw_circle(to_map(buddy.global_position), 3.2, Color("5af0ff"))
	var beat := fposmod(Time.get_ticks_msec() * 0.001, 1.4) / 1.4
	_you.draw_arc(here, 11.0 + beat * 13.0, 0, TAU, 32, Color(1.0, 0.95, 0.5, 0.9 * (1.0 - beat)), 3.0, true)
	var dir := Vector2(sin(hero.facing()), cos(hero.facing()))
	var side := dir.orthogonal()
	_you.draw_colored_polygon(PackedVector2Array([here + dir * 16.0, here - dir * 11.0 + side * 11.0, here - dir * 5.0, here - dir * 11.0 - side * 11.0]), Color("3a1410"))
	_you.draw_colored_polygon(PackedVector2Array([here + dir * 12.0, here - dir * 8.0 + side * 8.0, here - dir * 3.0, here - dir * 8.0 - side * 8.0]), Color("ff5548"))


# --- Taps -------------------------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	var tap := event as InputEventMouseButton
	if tap == null or tap.button_index != MOUSE_BUTTON_LEFT or not tap.pressed:
		return
	accept_event()
	var id := place_at(tap.position)
	if id != "":
		picked.emit(id)


## The place a finger at `at` (px) means, "" for none.
func place_at(at: Vector2) -> String:
	var best := ""
	var near := FINGER
	for id: String in spots:
		# (The name under a pin belongs to it.)
		var d := minf(at.distance_to(spots[id]), at.distance_to((spots[id] as Vector2) + Vector2(0, PIN + 8.0)) + 4.0)
		if d < near:
			near = d
			best = id
	if best != "":
		return best
	var world := (at - size * 0.5) / _scale()
	var d := TownPlan.district_at(Vector3(world.x, 0, world.y))
	return "" if d.is_empty() else TownGuide.VIEW + String(d.id)
