extends RefCounted
## The line the three code-drawn wings (wing_rig.gd) are feathered along.


## The arm's line: shoulder, elbow, wrist, hand.
static func arm(u: float) -> Vector3:
	var pts := [Vector3.ZERO, Vector3(0.44, 0.36, -0.04), Vector3(0.84, 0.94, -0.08), Vector3(1.2, 1.46, -0.1)]
	var line := Tailor.curve(pts, 8)
	var at := clampf(u, 0.0, 1.0) * (line.size() - 1)
	var i := mini(int(at), line.size() - 2)
	return (line[i] as Vector3).lerp(line[i + 1], at - i)


## A basis for Tailor.panel pointing its length at [param deg] (0 up, 90 out, 180 down).
static func aim(deg: float) -> Basis:
	return Basis(Vector3.BACK, PI - deg_to_rad(deg))


static func toward(deg: float) -> Vector3:
	return Vector3(sin(deg_to_rad(deg)), cos(deg_to_rad(deg)), 0)
