class_name TimerBars
extends VBoxContainer
## Compact status lanes below the hero: self / friends / the song / summons. The
## song (a Bard's) has a lane of its own, as it has its own slot (BuffBook.SONG_LIMIT), and
## so has the Dark Lord's merged form (BuffBook.is_form).
var _chips: Dictionary = {}
var _rows: Dictionary = {}
var _summon_flow: HFlowContainer

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_constant_override("separation", 2)
	for group in ["self", "form", "ally", "song", "summon"]:
		var row := HBoxContainer.new()
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_theme_constant_override("separation", 5)
		add_child(row)
		var label := Label.new()
		label.text = {"self": "ใช้เอง", "form": "ร่าง", "ally": "จากเพื่อน", "song": "เพลง", "summon": "อัญเชิญ"}[group]
		label.custom_minimum_size.x = 62
		label.add_theme_font_size_override("font_size", 13)
		label.add_theme_color_override("font_color", Color("bcd3e9"))
		label.add_theme_color_override("font_outline_color", Color("182137"))
		label.add_theme_constant_override("outline_size", 4)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(label)
		if group == "summon":
			_summon_flow = HFlowContainer.new()
			_summon_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_summon_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(_summon_flow)
		_rows[group] = row
		row.hide()
	visible = false

## Past STACK_AT icons a lane overlaps them like a fanned hand of cards, so many
## buffs (friends' buffs have no limit) keep a short row: newest on top.
const STACK_AT := 3
const STACK_SHOW := 0.42


## Spacing for [param count] icons [param width] px wide: [param base] while few,
## then overlapping so the lane stays about STACK_AT icons long.
static func stack_gap(count: int, width: float, base: int) -> int:
	if count <= STACK_AT:
		return base
	var room := float(STACK_AT) * width + float(STACK_AT - 1) * float(base)
	var step := maxf(width * STACK_SHOW, (room - width) / float(count - 1))
	return int(round(step - width))


## The lane an entry belongs to.
static func lane(entry: Dictionary) -> String:
	if String(entry.kind) == "summon":
		return "summon"
	if bool(entry.get("song", false)):
		return "song"
	if bool(entry.get("form", false)):
		return "form"
	return "ally" if bool(entry.ally) else "self"


func update_entries(entries: Array, delta: float) -> void:
	var seen := {}
	var groups := {}
	for entry in entries:
		var id := String(entry.id)
		var group := lane(entry)
		seen[id] = true
		groups[group] = int(groups.get(group, 0)) + 1
		if not _chips.has(id):
			var chip := TimerChip.new()
			if group == "summon":
				_summon_flow.add_child(chip)
			else:
				_rows[group].add_child(chip)
			_chips[id] = chip
		if group == "summon":
			_summon_flow.move_child(_chips[id], int(groups[group]) - 1)
		else:
			_rows[group].move_child(_chips[id], int(groups[group]))
		(_chips[id] as TimerChip).show_values(entry, delta)
	for id in _chips.keys():
		if not seen.has(id):
			(_chips[id] as Control).hide()
			(_chips[id] as Control).queue_free()
			_chips.erase(id)
	for group in _rows:
		_rows[group].visible = groups.has(group)
		if group == "song":
			_rows[group].get_child(0).text = "เพลง\n%d/%d" % [int(groups.get(group, 0)), BuffBook.SONG_LIMIT]
		elif group == "ally":
			_rows[group].get_child(0).text = "จากเพื่อน\n%d" % int(groups.get(group, 0))
		elif group == "self":
			_rows[group].get_child(0).text = "%s\n%d/%d" % ["ใช้เอง", int(groups.get(group, 0)), BuffBook.own_limit(Game.profile.get("class", "") if Game.has_profile else "")]

	visible = not _chips.is_empty()
