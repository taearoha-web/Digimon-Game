class_name WorldChat
extends PanelContainer
## The chat in the HUD: the last few lines of the world chat (Game.world_chat: the world
## players and the server's announcements, from WorldPresence) and of the hero's party and
## guild (Game.channel_chat, from AiChat and PartyTalk). A small tab row picks what shows:
## ทั้งหมด (everything), โลก, ปาร์ตี้ or กิลด์; the typing bar (AiChat) sends to the tab's
## channel (compose_channel). Party lines are green and guild lines orange, each with its
## tag ([ปาร์ตี้] / [กิลด์]). The tabs take a tap, and so does a world player's name in a
## line (a link: name_tapped, to talk to that player). line_for picks what a player says.
## In a guild war its news (GuildWarHud: kills, plans, gates, who takes the castle) comes
## on the "war" channel: no speaker, tagged [สงคราม], shown on ทั้งหมด and กิลด์.
## Real players online (Online "chat" frames) talk here too, beside the world players:
## their lines carry a small "ผู้เล่นจริง" mark, their names are links (real_name_tapped:
## whisper to them), the party's lines go to ปาร์ตี้ and whispers come tagged [กระซิบ]
## in pink on ทั้งหมด and โลก. The hero's own world and party lines are shown when typed
## (AiChat), so the server's copy of those is not shown again; its whispers show when the
## server sends them back.

signal tab_changed(tab: String)
## A world player's name in a line was tapped: the hero talks to that player.
signal name_tapped(player_name: String)
## A real player's name in a line was tapped (their online id): whisper to them.
signal real_name_tapped(id: String)

const LINES := 6
## Lines of history the box holds for its tab: drag the box up to read back through them.
const HISTORY := 60
## A finger has to move this far (px) before a press on the box becomes a scroll.
const DRAG_START := 8.0
## The panel's height: room for the tabs and the lines, so the box keeps its size.
const HEIGHT := 184.0
const FONT_SIZE := 21
## Lines kept per channel for the tabs (the box shows the last LINES of the tab's).
const KEEP := 30
const TAB_HEIGHT := 34.0
const TAB_FONT := 17
## The tabs: [tab, label]. "all" shows every channel.
const TABS := [["all", "ทั้งหมด"], ["world", "โลก"], ["party", "ปาร์ตี้"], ["guild", "กิลด์"]]
const TAGS := {"party": "ปาร์ตี้", "guild": "กิลด์", "war": "สงคราม", "whisper": "กระซิบ"}
const PARTY_COLOR := Color("7dff8a")
const GUILD_COLOR := Color("ffa64d")
const WAR_COLOR := Color("ffd84a")
const WHISPER_COLOR := Color("ff9ee8")
const CHANNEL_COLORS := {"party": PARTY_COLOR, "guild": GUILD_COLOR, "war": WAR_COLOR, "whisper": WHISPER_COLOR}
## Channels shown on a tab besides its own (the war's news on the guild's tab, whispers
## on the world's).
const ALSO_ON := {"war": "guild", "whisper": "world"}
## A real player's line: the small mark before the name, and the name's colour.
const REAL_MARK := "ผู้เล่นจริง"
const REAL_MARK_COLOR := Color("6dffd0")
const REAL_MARK_SIZE := 14
const REAL_NAME_COLOR := Color("bfe8ff")
## The link prefix of a real player's name (the rest is the online id).
const REAL_LINK := "rp:"

var tab := "all"
var _text: RichTextLabel
var _tabs := {}
## Every line kept: {channel, line} (BBCode), oldest first.
var _all: Array = []
var _lines: PackedStringArray = []
## Channels with lines the hero has not seen on their tab yet.
var _unread := {}
## Every line of the tab now shown (up to HISTORY), oldest first.
var _history: PackedStringArray = []
## The reader scrolled up: new lines do not pull the box back to the bottom.
var _held := false
var _press := false
var _dragging := false
var _press_y := 0.0
var _press_scroll := 0.0
## Set while the box replaces its own text or follows the end (not the reader's scroll).
var _rendering := false


func _ready() -> void:
	name = "WorldChat"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.03, 0.05, 0.1, 0.62)
	box.set_corner_radius_all(10)
	box.content_margin_left = 10
	box.content_margin_right = 10
	box.content_margin_top = 4
	box.content_margin_bottom = 6
	add_theme_stylebox_override("panel", box)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 2)
	add_child(column)
	var row := HBoxContainer.new()
	row.name = "ChatTabs"
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size = Vector2(0, TAB_HEIGHT)
	column.add_child(row)
	for entry in TABS:
		var key := String(entry[0])
		var b := ChatTab.new()
		b.name = "Tab_%s" % key
		b.text = String(entry[1])
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		# (The longest word has the room it needs on the narrow chat of a small phone.)
		b.size_flags_stretch_ratio = 1.3 if key == "all" else 1.0
		b.custom_minimum_size = Vector2(0, TAB_HEIGHT)
		b.clip_text = true
		b.add_theme_font_size_override("font_size", TAB_FONT)
		var off := StyleBoxFlat.new()
		off.bg_color = Color(1, 1, 1, 0.08)
		off.set_corner_radius_all(8)
		var on := StyleBoxFlat.new()
		on.bg_color = Color(CHANNEL_COLORS.get(key, Color("8ff0ff")), 0.38)
		on.set_corner_radius_all(8)
		for state in ["normal", "hover", "focus", "disabled"]:
			b.add_theme_stylebox_override(state, off)
		for state in ["pressed", "hover_pressed"]:
			b.add_theme_stylebox_override(state, on)
		b.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
		b.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 1))
		b.add_theme_color_override("font_hover_pressed_color", Color(1, 1, 1, 1))
		b.pressed.connect(set_tab.bind(key))
		UIUtil.any_finger(b)
		row.add_child(b)
		_tabs[key] = b
	_text = RichTextLabel.new()
	_text.bbcode_enabled = true
	# A box of fixed size: the newest lines show at the bottom; drag (or wheel) to read
	# back through the last HISTORY lines. The scroll bar stays hidden.
	_text.fit_content = false
	_text.scroll_active = true
	_text.scroll_following = false
	_text.get_v_scroll_bar().modulate = Color(1, 1, 1, 0)
	_text.get_v_scroll_bar().mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Taps reach the label so a player's name can be tapped (name_tapped); a drag
	# scrolls the history and is kept from the camera (accept_event).
	_text.mouse_filter = Control.MOUSE_FILTER_STOP
	_text.gui_input.connect(_on_text_input)
	_text.meta_underlined = false
	_text.meta_clicked.connect(_on_meta)
	# Long lines wrap inside the panel: with wrapping off, the label's minimum width grew
	# with the longest line and pushed the panel over the skill slots.
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_text.clip_contents = true
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("normal_font_size", FONT_SIZE)
	_text.add_theme_constant_override("outline_size", 6)
	_text.add_theme_constant_override("line_separation", 2)
	_text.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	_text.add_theme_color_override("default_color", Color(1, 1, 1, 0.95))
	column.add_child(_text)
	custom_minimum_size = Vector2(0, HEIGHT)
	visible = false
	_show_tabs()
	Game.world_chat.connect(add_line)
	Game.channel_chat.connect(add_channel_line)
	Online.message.connect(_on_online)


func _on_meta(meta: Variant) -> void:
	var link := str(meta)
	if link.begins_with(REAL_LINK):
		real_name_tapped.emit(link.substr(REAL_LINK.length()))
	else:
		name_tapped.emit(link)


## Online's frames: a real player's chat line.
func _on_online(type: String, data: Dictionary) -> void:
	if type == "chat":
		add_real_line(data)


## A real player's line from a "chat" frame {ch, from, user, name, text, to?}: world,
## party or whisper (to the hero, or the hero's own one coming back). Anything else, and
## the hero's own world / party lines coming back (shown already when typed), are left out.
func add_real_line(data: Dictionary) -> void:
	var ch := str(data.get("ch", ""))
	var from := Online.id_of(data.get("from"))
	var text: Variant = data.get("text")
	if not ch in ["world", "party", "whisper"] or from == "" or not text is String or String(text).strip_edges() == "":
		return
	if from == Online.my_id():
		# The server sends every line back to its sender: the hero's world and party lines
		# were shown when typed (beside the world players' answers), its whisper shows now
		# that it went out.
		if ch == "whisper":
			var to := Online.display_name(Online.player(Online.id_of(data.get("to"))))
			var tint := WHISPER_COLOR.to_html(false)
			_add(ch, "[color=#%s][lb]%s[rb][/color] [color=#%s]%s[/color]: [color=#%s](ถึง %s) %s[/color]" % [tint, TAGS[ch],
				Color("ffe27a").to_html(false), _clean(Online.display_name({"name": data.get("name", ""), "user": data.get("user", "")})),
				tint, _clean(to), _clean(String(text).strip_edges().left(Online.CHAT_MAX))])
		return
	var who := Online.display_name({"name": data.get("name", ""), "user": data.get("user", "")})
	var mark := "[font_size=%d][color=#%s]%s[/color][/font_size]" % [REAL_MARK_SIZE, REAL_MARK_COLOR.to_html(false), REAL_MARK]
	var name_part := "%s [color=#%s][url=%s%s]%s[/url][/color]" % [mark, REAL_NAME_COLOR.to_html(false), REAL_LINK, _clean(from), _clean(who)]
	var body := _clean(String(text).strip_edges().left(Online.CHAT_MAX))
	var line := "%s: %s" % [name_part, body]
	if TAGS.has(ch):
		var tint := String((CHANNEL_COLORS[ch] as Color).to_html(false))
		line = "[color=#%s][lb]%s[rb][/color] %s: [color=#%s]%s[/color]" % [tint, TAGS[ch], name_part, tint, body]
	_add(ch, line)


## A line of the world chat.
func add_line(speaker: String, text: String, color: Color) -> void:
	add_channel_line("world", speaker, text, color)


## A line on `channel` ("world", "party", "guild" or "war"); an empty speaker leaves
## the name out (the war's news), the line in `color`.
func add_channel_line(channel: String, speaker: String, text: String, color: Color) -> void:
	if not is_instance_valid(_text):
		return
	var who := _name_link(speaker)
	var line := "[color=#%s]%s[/color]: %s" % [color.to_html(false), who, _clean(text)]
	if speaker == "" and TAGS.has(channel):
		var tag_tint := String((CHANNEL_COLORS[channel] as Color).to_html(false))
		line = "[color=#%s][lb]%s[rb][/color] [color=#%s]%s[/color]" % [tag_tint, TAGS[channel], color.to_html(false), _clean(text)]
	elif TAGS.has(channel):
		var tint := String((CHANNEL_COLORS[channel] as Color).to_html(false))
		line = "[color=#%s][lb]%s[rb][/color] [color=#%s]%s[/color]: [color=#%s]%s[/color]" % [tint, TAGS[channel], color.to_html(false), who, tint, _clean(text)]
	_add(channel, line)


## Keeps `line` (BBCode) on `channel` and shows it.
func _add(channel: String, line: String) -> void:
	_all.append({"channel": channel, "line": line, "shown": UIUtil.breakable(line)})
	# Each channel keeps its own last KEEP lines, so a busy world chat never pushes the
	# party's lines out of its tab.
	var count := 0
	for n in range(_all.size() - 1, -1, -1):
		if String(_all[n].channel) == channel:
			count += 1
			if count > KEEP:
				_all.remove_at(n)
				break
	if tab != "all" and not _shows(tab, channel):
		_unread[String(ALSO_ON.get(channel, channel))] = true
		_show_tabs()
	_render()
	visible = true


## Shows `t` ("all", "world", "party" or "guild").
func set_tab(t: String) -> void:
	if not _tabs.has(t):
		return
	var changed := t != tab
	tab = t
	_unread.erase(t)
	if t == "all":
		_unread.clear()
	_show_tabs()
	if changed:
		_held = false
	_render()
	if changed:
		tab_changed.emit(tab)


## The channel the typing bar sends to on this tab (ทั้งหมด and โลก: the world chat).
func compose_channel() -> String:
	return tab if tab == "party" or tab == "guild" else "world"


## The newest lines of the tab (the last LINES; tests).
func lines() -> PackedStringArray:
	return _lines


## Every line the tab holds now (up to HISTORY), oldest first.
func history() -> PackedStringArray:
	return _history


## True while the reader has scrolled up into the history.
func is_held() -> bool:
	return _held


## Scrolls the history by `pixels` (negative: back to older lines); tests and the drag.
func scroll_by(pixels: float) -> void:
	var bar := _text.get_v_scroll_bar()
	bar.value = clampf(bar.value + pixels, 0.0, maxf(0.0, bar.max_value - bar.page))
	_reader_scrolled()


## Back to the newest line, following new ones again.
func scroll_to_end() -> void:
	_held = false
	_follow_end()


func _at_bottom() -> bool:
	var bar := _text.get_v_scroll_bar()
	return bar.value >= bar.max_value - bar.page - 4.0


## After the reader's own scroll (a drag, the wheel, scroll_by): held unless back at the
## end. The label re-laying out its lines never changes this.
func _reader_scrolled() -> void:
	_held = not _at_bottom()


func _follow_end() -> void:
	if _held or not is_instance_valid(_text):
		return
	_rendering = true
	_text.scroll_to_line(maxi(0, _text.get_line_count() - 1))
	_rendering = false


func _on_text_input(event: InputEvent) -> void:
	var press := (event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch
	if event is InputEventMouseButton and (event as InputEventMouseButton).button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_reader_scrolled.call_deferred()
		return
	if press:
		if event.is_pressed():
			_press = true
			_dragging = false
			_press_y = event.position.y
			_press_scroll = _text.get_v_scroll_bar().value
		else:
			if _dragging:
				_text.accept_event()
			_press = false
			_dragging = false
		return
	var moved := (event is InputEventMouseMotion or event is InputEventScreenDrag) and _press
	if moved:
		var dy: float = event.position.y - _press_y
		if not _dragging and absf(dy) >= DRAG_START:
			_dragging = true
		if _dragging:
			var bar := _text.get_v_scroll_bar()
			bar.value = clampf(_press_scroll - dy, 0.0, maxf(0.0, bar.max_value - bar.page))
			_reader_scrolled()
			_text.accept_event()


func _render() -> void:
	_history = PackedStringArray()
	var shown := PackedStringArray()
	for entry in _all:
		if tab == "all" or _shows(tab, String(entry.channel)):
			_history.append(String(entry.line))
			shown.append(String(entry.shown))
	if _history.size() > HISTORY:
		_history = _history.slice(_history.size() - HISTORY)
		shown = shown.slice(shown.size() - HISTORY)
	_lines = _history.slice(maxi(0, _history.size() - LINES)) if _history.size() > LINES else _history.duplicate()
	var keep := _text.get_v_scroll_bar().value
	_rendering = true
	_text.text = "\n".join(shown)
	if _held:
		# Reading back: stay on the same lines while new ones arrive below.
		_text.get_v_scroll_bar().value = keep
	else:
		_text.scroll_to_line(maxi(0, _text.get_line_count() - 1))
	_rendering = false
	# The label lays its lines out later: follow the end again once it has.
	_follow_end.call_deferred()


func _show_tabs() -> void:
	for entry in TABS:
		var key := String(entry[0])
		var b := _tabs[key] as Button
		b.set_pressed_no_signal(key == tab)
		b.text = String(entry[1]) + (" •" if _unread.has(key) else "")


static func _shows(on_tab: String, channel: String) -> bool:
	return channel == on_tab or String(ALSO_ON.get(channel, "")) == on_tab


## A world player's name as a tappable link (others, like ระบบ or the hero, stay plain).
static func _name_link(speaker: String) -> String:
	var clean := _clean(speaker)
	return "[url=%s]%s[/url]" % [clean, clean] if WorldPlayers.index_of(speaker) >= 0 else clean


## Names and lines are the game's own, but a bracket must never open a tag.
static func _clean(text: String) -> String:
	return text.replace("[", "(").replace("]", ")")


# --- What players say ----------------------------------------------------------------

## What a player says only ever holds for it: its level, class, guild and place, its real
## gear and the news of its last ChatThreads.NEWS_WORLD_HOURS world hours (WorldGear,
## ChatThreads.news: %drop, %eslot / %efrom / %eto, %fslot / %fnext / %flost / %fails,
## %wingsnew, %mnew / %mupname / %muplv, %mywings, %mydplus...), the party it is really in
## and the game's rules. A line may start with conditions on the speaker
## (ChatThreads.cond_ok, and "{room}" / "{noheal}" / "{near100}" here), and
## one whose placeholder has no real value for it is never said.

## Lines anyone may say (no facts); the scheduled players are out levelling, never in
## the village.
const ANY := ["เพลง%zone เพราะจัง", "มีเพื่อนออนด้วยกันแล้วอุ่นใจดี", "ขอให้วันนี้ดวงดีกันทุกคน", "ใครดรอปของดีเอามาอวดกันบ้างนะ",
	"{played:60}ฟาร์มเพลินจนลืมเวลา 555", "พักดื่มน้ำแป๊บ เดี๋ยวมาต่อ", "วันนี้มอนใจดี ล้มง่ายจัง 555"]
## What anyone may tell of the town (TOWN_SHARE): its places, the way to each and what there
## is to see are read off the town's plan (TownGuide.vars).
const TOWN := ["เมืองใหม่กว้างมาก แตะแผนที่เล็กในเมืองแล้วกดไปทันทีสิ ไม่ต้องเดิน", "ใครยังไม่เคยไป%tnlake บ้าง มี%tslake นะ อยู่%twlake ของเมือง",
	"ถ้าจะถ่ายรูปในเมือง ลอง%tntemple ดู มี%tstemple", "%tnlavender อยู่%twlavender ของเมือง เดินเล่นเพลินดี", "จาก%ttreeไป%twforest จะเจอ%tnforest นะ",
	"หลงทางในเมืองให้กดเดินไปในแผนที่เมือง มีลูกศรทองพาไปเลย", "แผงขายของของผู้เล่นอยู่ที่%tnmarket ทั้งหมดเลยนะ", "ชอบ%tnflowers มี%tsflowers"]
const TOWN_SHARE := 0.08
## A player's own news, said now and then while it hunts (NEWS_SHARE).
const NEWS := ["เมื่อกี้ได้%drop ด้วย", "ตีบวก%eslot ติด +%eto แล้ว!", "ตีบวก%fslot +%fnext ไม่ติด เศร้า", "ได้%wingsnew แล้ว บินสบายเลย",
	"ทำ%mnew สำเร็จแล้ว!", "อัป%mupname เลเวล %muplv แล้ว", "หลอม%setname ได้ชิ้นที่ %newpiece แล้ว!"]
const NEWS_SHARE := 0.3
const LOW := ["{newbie}มือใหม่%kha ฝากตัวด้วย", "{field}%zone มอนเยอะดีจัง", "{newbie}ยังใหม่อยู่%kha กำลังหัดเล่น", "มอนตัวใหญ่ตีไม่ไหวเลย 555",
	"{field}เก็บเลเวลที่%zone เพลินดี", "{nextskill}อีกนิดจะได้%nextname แล้ว รอเลย", "ตี้ได้ EXP รวมเพิ่ม %pbonus เปอร์เซ็นต์ต่อเพื่อนหนึ่งคน เพิ่งรู้", "รอช่วง %expname อยู่ %exptime"]
const JOB := ["%job สนุกกว่าที่คิด", "เล่น%job มา ชอบท่ามันมาก", "{lvmin:5}%job ลง %mystat แล้วตีแรงขึ้นเยอะเลย"]
const MID := ["{field}เก็บเลเวลที่%zone อยู่ มอนกำลังดี", "{near100}อีกนิดจะถึง Lv.%maxlv แล้ว", "ตีบวกพลาด %fails รอบแล้ว เศร้า",
	"{field}ล่าที่%zone อยู่ เพิ่งได้%drop ด้วย!", "{nextskill}อีก %nextin เลเวลจะได้%nextname แล้ว", "ช่วง %exptime มี %expname จะรีบเก็บให้คุ้ม", "ตื่นเต้นแทนคนตีบวกเลย 555"]
const HIGH := ["{guild}กิลด์ %guild รับสมาชิกตั้งแต่ Lv.%guildlv", "กิลด์วอรอบหน้า %wartime ใครว่างลงชื่อด้วย", "ใส่%mywings บินสบายเลย",
	"{field,starmin:30,under500}ดาวขึ้นช้าจังที่%zone", "{waiting}อีก %left ดาวจะได้เป็นเทพเจ้า สู้ต่อ", "{guild}%guild ต้องชนะกิลด์วอรอบหน้าให้ได้!", "ถึง ★%nexttier เมื่อไหร่จะได้ใส่ชุดใหม่แล้ว"]
const TOP := ["รับพาเก็บดาว ทักมาได้", "{boss}ล่าบอสที่%zone อยู่ ตามมาได้เลย", "มือใหม่ถามได้นะ ยินดีช่วย", "{guild}%guild สู้ ๆ",
	"{s500}เก็บแก่น%chatur อยู่ ตัวละ %chjewel เปอร์เซ็นต์ ใจต้องนิ่ง", "{chaturhalf}ของ%chatur มี %mychatur ชิ้นแล้ว ค่อย ๆ สะสมไป", "{weapglow}อาวุธ +%mywplus แล้ว ภูมิใจ",
	"{glow,hasset}เปลี่ยนชุดแล้วแสงบนตัวเปลี่ยนสีตาม ชอบมาก", "{town}ขี่%mymount วนรอบหมู่บ้านเล่น เพลินดี", "{inunder}%zone น่ากลัวดี แต่ของคุ้ม",
	"{s500}ดาวเต็มแล้ว เหลือแต่ล่าของล้วน ๆ", "{parasol}เล็งให้มอนเรียงแถวแล้วยิง%beam นี่ฟินมาก"]
## Hunting on เกาะลอยฟ้าเทพมังกร (ISLE_SHARE of such a player's lines): the isle's drops and
## its rare dragon, every number from the game's constants (ChatThreads.isle_vars).
const ISLE := ["{inisle}ฟาร์ม%isle อยู่ ลุ้น%isleweapon %dweapon เปอร์เซ็นต์ต่อตัว", "{inisle}%islewings โอกาสแค่ %dwing เปอร์เซ็นต์ต่อตัว ใจต้องนิ่ง",
	"{inisle}ใครเห็นลำแสงสีรุ้งบอกด้วย จะไปตี%rare", "{inisle}%rare มาวันละ %raretimes รอบ รอบละ %raremin นาที ต้องเฝ้าเอา",
	"{inisle}เก็บชิ้นส่วนคอสตูมอยู่ ต้องครบ %fragneed ถึงแลกชุดได้", "{inisle}ถึง ★%islestar แล้วมา%isle กันได้นะ", "{inisle}ลุ้นไข่สัตว์ขี่ที่%isle โอกาส %degg เปอร์เซ็นต์ต่อตัว"]
const ISLE_SHARE := 0.35
## The map plan (MapPlan, from its opening on): what the map it is in is hunted for, hunt
## points, an exchange it really made and the field event it is at (ChatMaps.vars).
const MAPS := ["%evname มาแล้วที่%zone เหลืออีก %evleft นาที", "{evhere}เจอ%evnameใน%zone กำลังรีบไป ใครอยู่แถวนี้มาด้วยกัน", "%zone เด่นเรื่อง%mapsay ฟาร์มอยู่พอดี",
	"{field}เก็บแต้มล่า%zone อยู่ ครบ %mapcost เมื่อไหร่แลก%mapoffer เลย", "แลก%myswap ด้วยแต้มล่าของ%swapzone มาแล้ว คุ้มดี", "แต้มล่า%zone เอาไปแลก%mapoffer ได้นะ %mapcost แต้ม"]
const MAPS_SHARE := 0.12
## Lines about the weekly rare collection (WeeklyCollect.chat_line) while it runs.
const WEEKLY_SHARE := 0.1
## Lines about a player's own running Santa box (SantaBox.chat_line).
const SANTA_SHARE := 0.15
## Stall keepers: players taking a break in the village, selling what they found.
## %gear / %potion / %jewel name a lot this stall really has (StallStock.lot_name); a line
## naming goods the stall does not have is never said. Potions are under the merchant's
## price (StallStock.POTION_DISCOUNT), the stall pays more than the merchant
## (SELL_BONUS), haggling is once a lot a window and the stock changes every RESTOCK.
const STALL := ["ร้านเปิดแล้ว %potion ถูกกว่าพ่อค้า", "ขาย%gear ทักได้เลย", "รับซื้อของจากกระเป๋า ให้ราคาดีกว่าพ่อค้า", "ขาย%jewel ของแท้ราคาเป็นมิตร",
	"AFK อยู่นะ ซื้อของวางเงินไว้ได้", "พักจากล่ามอน เอาของดีที่เก็บได้มาขาย", "ต่อราคาได้นะ แวะมาก่อนออกล่า",
	"แตะที่ตัวแล้วดูร้านได้เลย", "ของในร้านเปลี่ยนทุก %restock ชั่วโมง", "เพลงหมู่บ้านเพราะจัง นั่งขายของเพลิน ๆ"]
const STALL_GOODS := {"%gear": "equip", "%potion": "potion", "%jewel": "jewel"}
## Stall lines that name no goods, for when the named kind is not in stock.
const STALL_PLAIN := ["AFK อยู่นะ ซื้อของวางเงินไว้ได้", "พักจากล่ามอน เอาของดีที่เก็บได้มาขาย", "แตะที่ตัวแล้วดูร้านได้เลย", "รับซื้อของจากกระเป๋า ให้ราคาดีกว่าพ่อค้า"]
## A player in a party of world players (WorldParties) talks about it now and then
## (%leader: whose party, %n: how many, %room: places left, %zone: where it hunts); one
## hunting alone who likes parties asks for one (LFG).
const PARTY_IN := ["{room}ตี้ %leader ฟาร์มที่%zone อยู่ มาเพิ่มได้อีก %room คน", "ไปฟาร์มที่%zone กัน ตี้เรา %n คนแล้ว", "{noheal}ตี้ %leader ขาดฮีล ใครว่างมาหน่อย",
	"{grows}ตีกับตี้ %leader สนุกดี EXP ไหลเลย", "{grows}ตี้ %n คนที่%zone เก็บ EXP ไวขึ้นเยอะ", "ไปฟาร์มที่%zone กันต่อนะทุกคน"]
const PARTY_LEAD := ["ตี้ผมฟาร์มที่%zone อยู่ ใคร Lv.%level ใกล้ ๆ มาด้วยกัน", "{room}ไปฟาร์มที่%zone กัน ตี้ %n คนแล้ว ยังรับได้อีก %room คน",
	"หัวตี้ขอพาไป%zone นะ ตามมาทุกคน"]
const LFG := ["ใครว่างมาตี้ด้วย Lv.%level", "หาตี้ฟาร์ม%zone ครับ", "ขอเข้าตี้หน่อย Lv.%level %job", "ใครไป%zone ตี้กันไหม", "หาตี้ครับ ฟาร์มคนเดียวช้ามาก"]
## A scheduled player in the village on a short errand, by the errand.
const ERRAND := {
	"quest": ["ส่งเควสก่อนนะ", "แวะส่งเควสที่ผู้ใหญ่บ้าน เดี๋ยวกลับไปล่าต่อ", "รับเควสใหม่แล้ว ไปต่อกัน", "เควสนี้ให้ของดีด้วย"],
	"enhance": ["ตีบวก%eslot ติด +%eto แล้ว!", "ตีบวก%fslot จาก +%ffrom ไม่ติด %flost", "ลุ้นตีบวกอยู่ ขอให้ติดที", "%eslot +%efrom ไป +%eto ผ่าน! ไปล่าต่อ"],
	"skill": ["เรียนท่าใหม่เสร็จแล้ว", "ได้ท่าใหม่แล้ว ไปลองของที่%field", "แวะหาปรมาจารย์สกิลมา ได้ตำราเรียบร้อย"],
	"stroll": ["เดินเที่ยวเมืองอยู่ ตอนนี้อยู่%strollat", "พักจากล่ามอน มาเดินเล่นแถว%strollat", "แวะมาดู%strollat แป๊บนึง เดี๋ยวกลับไปล่าต่อ"],
}
## Stand-ins for the stall goods while the other placeholders are filled.
const GOODS_MARK := {"%gear": "<<gear>>", "%potion": "<<potion>>", "%jewel": "<<jewel>>"}


## What player state s says now (seed picks the line); t: the real time it is said
## (WorldPresence.clock() by default), for its news.
static func line_for(s: Dictionary, seed_value: int, t := -1.0) -> String:
	if t < 0.0:
		t = WorldPresence.clock()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var level := int(s.get("level", 1))
	var stars := int(s.get("stars", 0)) if level >= Game.MAX_LEVEL else 0
	var doing := String(s.get("doing", ""))
	# A starred player now and then speaks of บทที่ 2 (StoryChapter2.chat_lines): each line
	# is gated on the hero's real progress, so nothing is said before it happened.
	# Its own roll (from the seed's hash), so the other lines' picks stay as they were.
	if stars >= DrownedAbyssData.ENTRY_STAR and float(hash(seed_value * 7919 + 13) % 1000) < 120.0:
		var story := StoryChapter2.chat_lines()
		if not story.is_empty():
			return String(story[absi(hash(seed_value * 31 + 5)) % story.size()])
	# While the weekly rare collection runs (WeeklyCollect), a player now and then talks of
	# the week's theme and the pieces it really found. Its own roll, so the other lines'
	# picks stay as they were.
	if float(hash(seed_value * 6271 + 29) % 1000) < WEEKLY_SHARE * 1000.0:
		var weekly := WeeklyCollect.chat_line(s, seed_value, t)
		if weekly != "":
			return weekly
	# A player whose own Santa box runs (SantaBox.chat_line: its kind, N and the minutes
	# left, read off SantaBox.ai_plan) now and then says so. Its own roll, too.
	if float(hash(seed_value * 7451 + 53) % 1000) < SANTA_SHARE * 1000.0:
		var santa := SantaBox.chat_line(s, seed_value, t)
		if santa != "":
			return santa
	# During the Christmas and New Year festival (Christmas.chat_line): greetings, the snow,
	# the tree, the countdown. Its own roll, too.
	if float(hash(seed_value * 5153 + 61) % 1000) < Christmas.CHAT_SHARE * 1000.0:
		var xmas := Christmas.chat_line(s, seed_value, t)
		if xmas != "":
			return xmas
	# Now and then somebody tells of the town. Its own roll, too.
	if doing != "stall" and float(hash(seed_value * 4241 + 17) % 1000) < TOWN_SHARE * 1000.0:
		var of_town := _lines_that_hold(TOWN, s, {}, ChatThreads.rule_vars(t), [])
		if not of_town.is_empty():
			return String(of_town[absi(hash(seed_value * 37 + 11)) % of_town.size()])
	# From the map plan's opening on, somebody tells of the map it hunts in, its hunt points
	# and the field event it is at (ChatMaps.vars: only what is so now). Its own roll, too.
	if MapPlan.open(t) and doing in ["hunt", "boss"] and float(hash(seed_value * 3461 + 43) % 1000) < MAPS_SHARE * 1000.0:
		var mine := ChatThreads.news(int(s.get("index", -1)), t)
		var of_maps := _lines_that_hold(MAPS, s, mine, ChatThreads.person_vars(s, mine), [])
		if not of_maps.is_empty():
			return String(of_maps[absi(hash(seed_value * 41 + 19)) % of_maps.size()])
	var pool: Array = []
	var errand := String(s.get("errand", ""))
	if doing == "errand" and ERRAND.has(errand):
		pool = ERRAND[errand]
	elif doing == "stall":
		pool = STALL
	elif doing == "fox":
		return FoxGang.world_line(t, rng)
	elif bool(s.get("divine", false)):
		pool = TOP
	elif level >= Game.GUILD_LEVEL:
		pool = HIGH
	elif level >= 40:
		pool = MID
	elif level < 20 and rng.randf() < 0.4:
		pool = JOB
	else:
		pool = LOW
	if rng.randf() < (0.1 if doing in ["stall", "errand"] else 0.25):
		pool = ANY
	# On the isle (a roll only there, so everyone else's picks stay as they were).
	if doing in ["hunt", "boss"] and String(s.get("place", "")) == String(SkyIsleData.ID) and rng.randf() < ISLE_SHARE:
		pool = ISLE
	var leader := int(s.get("party_leader", -1))
	var members: Array = s.get("party_members", [])
	var party_n := members.size()
	if doing in ["hunt", "boss"]:
		if leader >= 0 and rng.randf() < 0.3:
			pool = PARTY_LEAD if leader == int(s.get("index", -2)) else PARTY_IN
		elif leader < 0 and s.has("index") and rng.randf() < 0.12 * WorldParties.taste(int(s.index)) / 0.5:
			pool = LFG
	var n := ChatThreads.news(ChatThreads.index_of_state(s), t)
	var place := StringName(s.get("place", ""))
	var guild := WorldPlayers.guild_name(int(s.get("guild", 0)))
	var rep := ChatThreads.rule_vars(t)
	rep.merge(ChatThreads.news_vars(n), true)
	rep.merge(ChatThreads.my_vars(n), true)
	var set_name := String((n.get("gear", {}) as Dictionary).get("set_name", ""))
	if set_name != "":
		rep["%setname"] = set_name
	rep["%zone"] = "หมู่บ้าน" if place == &"town" or place == &"" else String(ZoneData.get_zone(place).get("name", "สนาม"))
	if guild != "":
		rep["%guild"] = guild
	if int(s.get("sight", -1)) >= 0:
		rep["%strollat"] = String(TownPlan.district(String(TownPlan.SIGHTS[int(s.sight)].id)).name)
	rep["%level"] = str(level)
	rep["%guildlv"] = str(Game.GUILD_LEVEL)
	rep["%maxlv"] = str(Game.MAX_LEVEL)
	rep["%restock"] = str(int(StallStock.RESTOCK / 3600.0))
	var field_id := place if place != &"" and place != &"town" else WorldPlayers.home_field(level, stars, t)
	rep["%field"] = String(ZoneData.get_zone(field_id).get("name", "สนาม"))
	for tier in [50, 100, 150, 200, SetGearData.STARS, Star350Gear.STARS, Star500Gear.STARS]:
		if stars < tier:
			rep["%nexttier"] = str(tier)
			break
	rep.merge(ChatThreads.person_vars(s, n))
	if leader >= 0 and leader < WorldPlayers.size():
		rep["%leader"] = String(WorldPlayers.entry(leader).name)
		rep["%n"] = str(party_n)
		if party_n < WorldParties.SIZE_MAX:
			rep["%room"] = str(WorldParties.SIZE_MAX - party_n)
	if doing in ["hunt", "boss", "help"] and rng.randf() < NEWS_SHARE:
		var told := _lines_that_hold(NEWS, s, n, rep, members)
		if not told.is_empty():
			return String(told[rng.randi() % told.size()])
	var said := _lines_that_hold(pool, s, n, rep, members)
	if said.is_empty():
		said = _lines_that_hold(ANY, s, n, rep, members)
	return _with_goods(String(said[rng.randi() % said.size()]), s, rng)


## A stall keeper's call: what it has, its prices, how its stall works (STALL).
static func stall_call(s: Dictionary, seed_value: int) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var rep := ChatThreads.rule_vars(WorldPresence.clock())
	rep["%restock"] = str(int(StallStock.RESTOCK / 3600.0))
	rep["%zone"] = "หมู่บ้าน"
	var said := _lines_that_hold(STALL, s, {}, rep, [])
	return "" if said.is_empty() else _with_goods(String(said[rng.randi() % said.size()]), s, rng)


## `line` with the stall goods it names (GOODS_MARK) filled in from the stall's stock.
static func _with_goods(line: String, s: Dictionary, rng: RandomNumberGenerator) -> String:
	for key in STALL_GOODS:
		if line.contains(String(GOODS_MARK[key])):
			var lot := StallStock.lot_name(int(s.get("index", -1)), STALL_GOODS[key], rng.randi())
			line = line.replace(String(GOODS_MARK[key]), lot) if lot != "" else STALL_PLAIN[rng.randi() % STALL_PLAIN.size()]
	return line


## The lines of `pool` that hold for player state s (news n), filled in with `rep`; the
## stall goods (%gear, %potion, %jewel) stay as GOODS_MARK for line_for to fill from the
## stock.
static func _lines_that_hold(pool: Array, s: Dictionary, n: Dictionary, rep: Dictionary, members: Array) -> Array:
	var out: Array = []
	var level := int(s.get("level", 1))
	for raw in pool:
		var line := String(raw)
		var ok := true
		while ok and line.begins_with("{"):
			var close := line.find("}")
			if close < 0:
				break
			for cond in line.substr(1, close - 1).split(","):
				match String(cond):
					"room":
						ok = ok and rep.has("%room")
					"noheal":
						ok = ok and not members.is_empty() and not members.any(func(m): return int(m) >= 0 and int(m) < WorldPlayers.size() and String(WorldPlayers.entry(int(m))["class"]) == "priest")
					"near100":
						ok = ok and level >= Game.MAX_LEVEL - 10 and level < Game.MAX_LEVEL
					_:
						ok = ok and ChatThreads.cond_ok(String(cond), s, n)
			line = line.substr(close + 1)
		if not ok:
			continue
		for key in GOODS_MARK:
			line = line.replace(String(key), String(GOODS_MARK[key]))
		line = ChatThreads.apply(line, rep)
		if line != "":
			out.append(line)
	return out


## A tab a thumb can hit: a tap just above its thin plate counts too.
class ChatTab extends Button:
	func _has_point(point: Vector2) -> bool:
		return Rect2(Vector2.ZERO, size).grow_individual(2.0, 14.0, 2.0, 3.0).has_point(point)
