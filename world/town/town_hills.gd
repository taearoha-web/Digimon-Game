class_name TownHills
extends RefCounted
## The lie of the land beyond the town's walkable ground (TownPlan.RADIUS): long low hills.
## The baked ground (tools/bake_town_ground.gd) and what stands on them (TownSky) share it.

## Where the ground begins to rise.
const FOOT := 147.0

static var _noise: FastNoiseLite


## The ground's height at `p`: 0 wherever a hero can walk.
static func height(p: Vector2) -> float:
	var past := p.length() - FOOT
	if past <= 0.0:
		return 0.0
	if _noise == null:
		_noise = FastNoiseLite.new()
		_noise.seed = 11
		_noise.frequency = 0.0085
		_noise.fractal_octaves = 3
	var roll := _noise.get_noise_2dv(p) * 0.5 + 0.5
	return smoothstep(0.0, 70.0, past) * (1.5 + 13.0 * roll) + smoothstep(60.0, 190.0, past) * 9.0 * roll


static func slope(p: Vector2) -> Vector3:
	var e := 4.0
	return Vector3(height(p - Vector2(e, 0)) - height(p + Vector2(e, 0)), 2.0 * e, height(p - Vector2(0, e)) - height(p + Vector2(0, e))).normalized()
