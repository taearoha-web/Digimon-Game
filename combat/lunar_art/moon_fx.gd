extends "res://combat/gunslinger_art/gun_fx.gd"

const Meshes := preload("res://combat/lunar_art/moon_meshes.gd")


func feathers(at: Vector3, radius: float, n: int, look: Dictionary, delay: float, life := 1.6, size := 0.9, height := 2.6) -> void:
	var params: Dictionary = look.merged({"motion": 3, "hold": life, "drift": Vector3(0.15, -0.75, 0), "sway": 0.55, "tumble": 1.8})
	var count := n_of(n, 2)
	for k in count:
		var s := K.rand(float(k) * 2.9 + radius + at.z)
		var spot := at + K.scatter(k, count, radius, at.x) + Vector3.UP * (height * (0.55 + 0.45 * s))
		var xf := Transform3D(Basis.from_euler(Vector3(s * 2.0, s * TAU, 0.4)).scaled(Vector3.ONE * size * (0.75 + 0.5 * s)), spot)
		_put("fe%s|%.2f" % [(look.get("glow", Color.WHITE) as Color).to_html(), life], K.mesh("feather"), K.SOLID, params, xf, delay + 0.4 * s, life)


func stardust(at: Vector3, radius: float, n: int, pal: Dictionary, delay: float, life := 1.2, height := 2.0, size := 0.22) -> void:
	var key := "sd%s|%.2f" % [pal.c_mid.to_html(), life]
	var params: Dictionary = pal.merged({"mode": 10, "billboard": true, "gain": 1.25, "life": life, "drift": Vector3(0, 0.45, 0), "sway": 0.25})
	var count := n_of(n, 3)
	for k in count:
		var s := K.rand(float(k) * 1.73 + radius * 3.1 + at.x)
		var spot := at + K.scatter(k, count, radius, at.z + 1.3) + Vector3.UP * (0.2 + height * s)
		_put(key, K.mesh("quad"), K.GLOW, params, K.card(spot, size * (0.6 + 0.8 * K.rand(s * 9.1))), delay + 0.5 * life * K.rand(s * 5.3), life)


func trail(points: Array, times: Array, pal: Dictionary, life := 0.45, size := 0.3) -> void:
	var key := "tl%s|%.2f" % [pal.c_mid.to_html(), life]
	var params: Dictionary = pal.merged({"mode": 10, "billboard": true, "gain": 1.1, "life": life, "drift": Vector3(0, -0.3, 0), "grow": Vector2(1.0, 0.3)})
	for i in points.size():
		var s := K.rand(float(i) * 3.3 + 0.7)
		_put(key, K.mesh("quad"), K.GLOW, params, K.card(points[i] + Vector3(s - 0.5, s * 0.4, 0.5 - s) * 0.2, size * (0.6 + 0.7 * s)), float(times[i]), life)


func shards(xforms: Array, delays: Array, look: Dictionary, hold := 0.9) -> void:
	var params: Dictionary = look.merged({"motion": 2, "hold": hold})
	for i in xforms.size():
		_put("sh%s|%.2f" % [(look.get("glow", Color.WHITE) as Color).to_html(), hold], Meshes.get_mesh("blade"), K.SOLID, params, xforms[i], float(delays[i]), hold + 0.4)
