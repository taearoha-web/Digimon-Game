class_name MageUltimateArt
extends CasterArt
## The natural, layered dressing of the Mage's Thunder Storm, over its own sequence art
## (ThunderStormArt; Armageddon and Judgment Ray are painted, combat/skill_art/_mage_finale.gd).
## Cosmetic only: each entry point is called at a beat its sequence already owns, after or
## beside the hit, and never picks victims, deals damage or moves a timer.
##   A rolling deck of dark cloud turns under the sky ring, sheets of rain fall through it;
##   every strike is a forked channel with a long afterglow, a scorch and thrown sparks.
## Meshes come from CasterArt's shared kinds (one node per layer, budgeted); the
## particles, rings and lights come from SkillLayers' shared pool.

## Dark storm cloud: slate body, a pale lit top, a near-black rim.
const STORM_CLOUD := [Color("4c5672"), Color("aab6d0"), Color("161a26")]

## Off: the storm draws only its sequence art (before / after renders).
static var enabled := true


static func _art(parent: Node3D, at: Vector3, label: String, full: int, cost := 3) -> MageUltimateArt:
	if not enabled or not _alive(parent) or not VfxBudget.can_decorate(cost + RESERVE):
		return null
	var art := MageUltimateArt.new()
	art.name = label
	art.cap = maxi(2, int(float(full) * [0.3, 0.6, 1.0][VfxBudget.quality()] * MemoryGuard.effect_scale()))
	parent.add_child(art)
	art.global_position = at
	return art


# ---------------------------------------------------------------------------
# Thunder Storm
# ---------------------------------------------------------------------------

## The cloud deck rolling under the sky ring and the rain falling through it, for
## the storm's [param seconds] (root at the storm centre, [param height]: the ring).
static func storm_sky(parent: Node3D, radius: float, height: float, seconds: float) -> void:
	var art := _art(parent, parent.global_position, "MageUltimate_StormDeck", 18)
	if art == null:
		return
	var n := count(12)
	for k in n:
		var a := TAU * float(k) / float(n)
		var ring := radius * (0.55 + 0.25 * fmod(float(k) * 0.618, 1.0))
		var puff := 3.8 + 1.6 * fmod(float(k) * 0.37, 1.0)
		var y := height - 0.6 - 0.5 * fmod(float(k) * 0.53, 1.0)
		# Dark rolling bodies with paler lit tops, turning slowly round the storm.
		art.layer("smoke", false, STORM_CLOUD, Vector3(0, y, 0), Vector3(puff * 1.3, puff, puff), Vector3(0, 0, a), 0.05 * float(k), seconds,
			{"initial": 0.7, "grow": 1.2, "orbit": ring, "orbit_speed": 0.35, "phase": a, "sway": 0.3, "sway_rate": 0.3, "roll": 0.05,
			"face_camera": true, "fade_in": 0.25, "decay": 0.85, "opacity": 0.8, "tier": TIER_CORE if k % 3 == 0 else (TIER_MID if k % 3 == 1 else TIER_DEBRIS)})
	# A faint glow inside the deck, as if lit from within.
	art.layer("bloom", true, THUNDER, Vector3(0, height - 0.8, 0), Vector3.ONE * radius * 0.8, Vector3(PI, 0, 0), 0.1, seconds,
		{"initial": 0.5, "grow": 1.5, "spin": 0.4, "pulse": 9.0, "fade_in": 0.25, "decay": 0.8, "opacity": 0.22, "tier": TIER_MID})
	SkillLayers.ultimate(parent, "thunder_storm", "storm_rain", parent.global_position, radius, seconds)


## One strike landing at [param at] (global): a forked channel from the cloud with a
## long afterglow, a scorch on the ground, sparks thrown off.
static func storm_strike(field: Node3D, at: Vector3, height: float) -> void:
	SkillLayers.ultimate(field, "thunder_storm", "storm_strike", at, 2.0)
	var art := _art(field, Vector3(at.x, 0.0, at.z), "MageUltimate_StormStrike", 6)
	if art == null:
		return
	art._bolt(THUNDER, Vector3.ZERO, height, 0.0, 1.8)
	# A second, thinner fork beside the main channel.
	art.layer("bolt%d" % (randi() % 3), true, THUNDER, Vector3(0.35, 0, 0.2), Vector3(0.9, height * 0.8, 1.0), Vector3(0, 0, randf_range(-0.2, 0.2)), 0.04, 0.5,
		{"initial": 1.0, "face_camera": true, "fade_in": 0.01, "decay": 0.25, "opacity": 0.6, "tier": TIER_MID})
	art.layer("bloom", true, THUNDER, Vector3.UP * 0.05, Vector3.ONE * 1.6, Vector3.ZERO, 0.0, 0.5,
		{"initial": 0.3, "grow": 7.0, "decay": 0.4, "opacity": 0.6, "tier": TIER_MID})
	art.layer("scorch", false, SCORCH, Vector3.UP * 0.035, Vector3.ONE * 1.25, Vector3(0, randf() * TAU, 0), 0.0, 1.7,
		{"initial": 0.5, "grow": 8.0, "decay": 0.6, "opacity": 0.6})
