class_name Candy
extends RefCounted
## ลูกกวาด (candy): a potion every monster of every map may drop (DROP a kill, the item
## drops' luck and boosts on it), eaten from the bag: for TIME seconds of REAL time (it
## keeps running while the game is closed, like the Halloween potion) EXP gained x EXP
## and every drop chance of the hero's own kills x DROP (items and jewels alike, through
## SantaBox.gear / jewel, so a Santa box's N multiplies on top and the cap CHANCE_CAP
## holds). Sure counts (a boss's guaranteed drops) stay as they are. One at a time: a
## candy eaten while one runs is refused (it is kept).
## Saved as Game.profile.flags[UNTIL] (the unix time it ends).
##
## The world players find candies too: at REF_PACE kills a minute a candy comes about
## every 5 minutes, more than an hour's worth of candy an hour, so from FROM (the moment
## candies came into the game) every minute they play runs under one: EXP x EXP
## (WorldPlayers.candy_work), and in the forge's simulation (WorldGear.santa_shares) half
## the kills for that work and every item and jewel find x DROP.

const ID := "candy"
const NAME := "ลูกกวาด"
const DROP_CHANCE := 0.01
const TIME := 3600
const EXP := 2.0
const DROP := 1.5
const UNTIL := "cd_until"
## When candies came into the game (3 Dec 2026, 02:40 Thai time): the world players'
## candy minutes start here.
const FROM := 1796259600
## Whether the world players use candies at all (tests read a plain week's pace without).
static var ai_on := true


static func item(count := 1) -> Dictionary:
	return ItemData.potion(ID, count)


## Seconds left on the candy (0 when none runs).
static func left() -> float:
	if not Game.has_profile or not Game.profile.get("flags") is Dictionary:
		return 0.0
	return maxf(0.0, float((Game.profile.flags as Dictionary).get(UNTIL, 0)) - WorldPresence.clock())


static func exp_mult() -> float:
	return EXP if left() > 0.0 else 1.0


static func drop_mult() -> float:
	return DROP if left() > 0.0 else 1.0


## The HUD line ("" when none runs): "ลูกกวาด: EXP x2 ดรอป x1.5 เหลือ 42 นาที".
static func text() -> String:
	var l := left()
	if l <= 0.0:
		return ""
	# (A second of rounding when eaten never shows as a 61st minute.)
	return "%s: EXP x%d ดรอป x%s เหลือ %d นาที" % [NAME, int(EXP), String.num(DROP, 1), clampi(int(ceil(l / 60.0)), 1, TIME / 60)]


## Eats one (the caller takes it from the bag on true): false while one still runs.
static func eat() -> bool:
	if not Game.has_profile:
		return false
	if left() > 0.0:
		Game.say("%sยังออกฤทธิ์อยู่ (%s)" % [NAME, text()], &"warning")
		return false
	Game.profile.flags[UNTIL] = int(round(WorldPresence.clock())) + TIME
	Game.say("กิน%s: EXP x%d ดรอป x%s นาน 1 ชั่วโมง!" % [NAME, int(EXP), String.num(DROP, 1)], &"success")
	Game.mark_dirty()
	return true
