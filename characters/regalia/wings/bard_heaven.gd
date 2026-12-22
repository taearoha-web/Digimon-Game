extends RefCounted
## The bard's heavenly pair (★500, Star500WingArt places and beats it): a gold lyre with a
## wing's whole body behind it. Feathers of pearl deepening to rose hang from its horn, past
## the strings of light and the low bar to a hem of gold; the horn curls over into a scroll,
## jade feathers fringe the bar.

const Couture := preload("res://characters/regalia/couture.gd")
const Web := preload("res://characters/regalia/wings/webbing.gd")
const Cuts := preload("res://characters/regalia/hunt_cuts.gd")
const HORN := [Vector3(0, 0, 0), Vector3(0.24, 0.56, -0.03), Vector3(0.58, 1.18, -0.05), Vector3(1.04, 1.56, -0.06), Vector3(1.46, 1.62, -0.06), Vector3(1.76, 1.5, -0.06)]
const BAR := [Vector3(0.02, -0.1, -0.05), Vector3(0.55, -0.32, -0.07), Vector3(1.1, -0.3, -0.08), Vector3(1.66, 0.06, -0.08)]
const SCROLL := Vector3(1.84, 1.83, -0.06)


## [param p] Star500GearArt's palette, [param t] the class's own three colours.
static func draw(b: Dictionary, p: Dictionary, t: Array) -> void:
	var horn := Tailor.curve(HORN, 3)
	var bar := Tailor.curve(BAR, 4)
	var pearl := Color("fff4ea")
	# The body: long feathers from the scroll in to the shoulder, a nearer row half as long.
	Web.fan(b, horn, 14, 1.0, 0.12, 4.0, -98.0, 0.9, 1.16, 0.4, [pearl, t[0], t[1]], p.metal, 0.03, Web.REAR, 0.04, 5, 0.72)
	Web.fan(b, horn, 11, 0.98, 0.1, -4.0, -98.0, 0.62, 0.74, 0.36, [Color("ffe2ee"), pearl, (t[0] as Color).lightened(0.35)], p.metal, -0.02, Web.REAR, 0.0, 4, 0.75)
	Web.fan(b, horn, 10, 0.98, 0.1, -4.0, -98.0, 0.62, 0.74, 0.4, [pearl, t[0]], p.metal, 0.08, Vector3.BACK, 0.0, 4, 0.7)
	# The strings, then the lyre before them.
	for k in 6:
		var u := lerpf(0.26, 0.93, k / 5.0)
		var top := Web.along(horn, u)
		var foot := Web.along(bar, clampf(top.x / 1.76, 0.0, 1.0))
		Web.strip(b, [top + Vector3(0, 0, -0.1), foot + Vector3(0, 0, -0.08)], 0.034, t[2] if k % 2 == 0 else p.gold, 0.0, true, false)
	Web.fan(b, bar, 10, 1.0, 0.06, -28.0, -98.0, 0.5, 0.4, 0.24, [(p.jade as Color).lightened(0.3), p.jade, (p.jade as Color).darkened(0.35)], p.metal, -0.05, Web.REAR, 0.0, 3)
	Tailor.horn(b, bar, Cuts.spread([0.05, 0.062, 0.05], bar.size(), 1.0), [p.metal, p.gold, p.metal], false, 7)
	Web.arm(b, horn, 0.082, p.metal, [0.3, 0.55, 0.8], p.gold)
	var curl := []
	var fat := []
	for k in 15:
		var u := k / 14.0
		var a := deg_to_rad(lerpf(-104.0, 370.0, u))
		curl.append(SCROLL + Vector3(cos(a), sin(a), 0) * lerpf(0.33, 0.12, u) + Vector3(0, 0, -0.03 * u))
		fat.append(lerpf(0.076, 0.048, u))
	Tailor.horn(b, curl, fat, [p.metal, p.gold], false, 7)
	Cuts.orb(b, SCROLL + Vector3(0, 0, -0.03), 0.1, t[2])
	var foot_at: Vector3 = BAR[3]
	Cuts.orb(b, foot_at, 0.1, p.gold, false)
	# The class's sigil in its ring where the horn rises, a pair of notes on the strings.
	var hub := Web.along(horn, 0.3) + Vector3(0, 0, -0.09)
	Tailor.turn(b, hub, Basis(Vector3.RIGHT, -PI * 0.5), [Vector2(0.0, 0.05), Vector2(0.13, 0.05), Vector2(0.17, 0.03), Vector2(0.17, 0.0)], [p.jade, p.jade, p.gold, p.metal], 12)
	SetGearArt._sigil(b, p, "bard", hub + Vector3(0, 0, -0.07), 0.12)
	for k in 2:
		Couture.note(b, [Vector3(0.86, 0.5, -0.2), Vector3(1.42, 0.72, -0.2)][k], Basis(Vector3.UP, PI), 0.42 - 0.06 * k, p.metal, k == 0)
