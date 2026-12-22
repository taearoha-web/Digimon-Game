extends "res://combat/gunslinger_art/gun_fx.gd"

const Meshes := preload("res://combat/mechanic_art/mech_meshes.gd")

const STEAM := {"c_core": Color("ffffff"), "c_mid": Color("eef3f6"), "c_edge": Color("a8b4bf")}

const PAINTED_STEAM := {"c_core": Color("ffffff"), "c_mid": Color("dfeaf2"), "c_edge": Color("5f7890")}

const SMOKE := {"c_core": Color("c8c0b4"), "c_mid": Color("9a9288"), "c_edge": Color("6a625a")}

const FIRE := {"c_core": Color("fff2b0"), "c_mid": Color("ff8a1a"), "c_edge": Color("b0300a")}

const BLAST := {"c_core": Color("fff4c0"), "c_mid": Color("ff9a2a"), "c_edge": Color("a03a0a")}


## Painted steam keeps its shape over a sunlit field: a slate-blue edge round white.
func _solid(pal: Dictionary) -> Dictionary:
	return PAINTED_STEAM if toon and pal == STEAM else pal


func steam(at: Vector3, n: int, delay: float, life := 0.9, size := 0.7, rise := 1.2, radius := 0.3, pal := STEAM) -> void:
	pal = _solid(pal)
	var key := "st%s|%.2f|%.1f" % [(pal.c_mid as Color).to_html(), life, rise]
	var params: Dictionary = pal.merged({"mode": 8, "billboard": true, "gain": 0.85 if toon else 0.6, "life": life, "drift": Vector3(0, rise, 0), "sway": 0.25, "grow": Vector2(0.4, 1.3)})
	var count := n_of(maxi(1, int(ceil(float(n) * 0.6))), 1)
	for k in count:
		var s := K.rand(float(k) * 2.13 + at.x * 0.7 + at.z + delay * 3.0)
		_put(key, K.mesh("quad"), K.VEIL, params, K.card(at + K.scatter(k, count, radius, at.y) + Vector3.UP * 0.15 * s, size * 0.8 * (0.75 + 0.5 * s)), delay + 0.08 * s, life)


func jet(at: Vector3, dir: Vector3, length: float, delay: float, life := 0.6, size := 0.45, pal := STEAM) -> void:
	pal = _solid(pal)
	var key := "jt%s|%.2f" % [(pal.c_mid as Color).to_html(), life]
	var d := dir.normalized()
	var params: Dictionary = pal.merged({"mode": 8, "billboard": true, "gain": 0.85, "life": life, "burst": length * 2.0, "drift": Vector3(0, 0.6, 0), "grow": Vector2(0.35, 1.6)})
	var count := n_of(5, 2)
	for k in count:
		var f := float(k) / float(count)
		_put(key, K.mesh("quad"), K.VEIL, params, K.card(at + d * 0.1 * f, size * (0.7 + 0.6 * f), d), delay + 0.05 * float(k), life)


func smoke(at: Vector3, radius: float, n: int, delay: float, life := 1.2, size := 1.0) -> void:
	steam(at, n, delay, life, size * 0.7, 0.9, radius, SMOKE)


func fireball(at: Vector3, size: float, delay: float, ground := 0.0, puffs := 5) -> void:
	var key := "fb|%.1f" % size
	var life := 0.55
	var params: Dictionary = FIRE.merged({"mode": 8, "billboard": true, "gain": 1.0, "life": life, "burst": size * 2.2, "drift": Vector3(0, 0.8, 0), "grow": Vector2(0.5, 1.35)})
	var count := n_of(puffs, 3)
	for k in count:
		var a := float(k) * 2.39996 + at.x
		var out := Vector3(sin(a), 0.55 + 0.4 * K.rand(float(k) + at.z), cos(a)).normalized()
		_put(key, K.mesh("quad"), K.VEIL, params, K.card(at + out * size * 0.15, size * (0.6 + 0.3 * K.rand(a)), out), delay + 0.02 * float(k), life)
	_put(key + "c", K.mesh("quad"), K.VEIL, FIRE.merged({"mode": 8, "billboard": true, "gain": 1.0, "life": life * 0.9, "drift": Vector3(0, 1.0, 0), "grow": Vector2(0.6, 1.3)}), K.card(at, size * 0.95), delay, life * 0.9)
	flash(at, size * 1.3, BLAST, delay, 0.3)
	sparks(at, 8, BLAST, delay, 7.0 + size, 0.55, 0.16, Vector3.UP, 1.0)
	smoke(at + Vector3.UP * size * 0.3, size * 0.4, 2, delay + 0.25, 0.9, size * 0.6)
	scorch(Vector3(at.x, ground, at.z), size * 1.1, delay, 1.6)


func debris(at: Vector3, n: int, look: Dictionary, delay: float, reach := 2.2, size := 0.22, hold := 0.6) -> void:
	var count := n_of(n, 2)
	var travel := 10.0
	for k in count:
		var s := K.rand(float(k) * 3.1 + at.x * 1.3 + at.z)
		var a := float(k) * 2.39996 + at.z
		var out := Vector3(sin(a), 0, cos(a))
		var land := Vector3(at.x, 0.06, at.z) + out * reach * (0.55 + 0.45 * s)
		var from := at + Vector3.UP * (0.4 + 0.6 * s)
		var dir := (land - from).normalized()
		var sz := size * (0.7 + 0.6 * K.rand(s * 7.0))
		var factor := land.distance_to(from) / (travel * sz)
		var mesh := Meshes.get_mesh("gear" if k % 2 == 0 else "nut")
		_put("db%d|%s|%.2f" % [k % 2, (look.get("glow", Color.WHITE) as Color).to_html(), hold], mesh, K.SOLID,
			look.merged({"motion": 1, "travel": travel, "flight": 0.35, "stick": 1.0, "hold": hold, "accelerate": 0.0}),
			K.falling(land, dir, sz, s * TAU), delay + 0.03 * s, 0.35 + hold + 0.1, factor)


func arc(from: Vector3, to: Vector3, pal: Dictionary, delay: float, life := 0.25, width := 0.6, gain := 1.2) -> void:
	var d := from - to
	if d.length() < 0.05:
		return
	var y := d / 9.0
	var ref := Vector3.UP if absf(d.normalized().dot(Vector3.UP)) < 0.95 else Vector3.RIGHT
	var x := ref.cross(d).normalized() * width
	var z := x.cross(y).normalized() * width
	_put("ar%s|%.2f" % [(pal.c_mid as Color).to_html(), life], K.mesh("bolt"), K.GLOW, pal.merged({"mode": 13, "gain": gain, "life": life}), Transform3D(Basis(x, y, z), to), delay, life)


func steam_ring(at: Vector3, radius: float, delay: float, life := 0.8, pal := STEAM) -> void:
	var count := n_of(10, 5)
	var key := "sr%s|%.2f|%.1f" % [(pal.c_mid as Color).to_html(), life, radius]
	var params: Dictionary = pal.merged({"mode": 8, "billboard": true, "gain": 0.6, "life": life, "burst": radius * 3.2, "drift": Vector3(0, 0.5, 0), "grow": Vector2(0.4, 1.6)})
	for k in count:
		var a := TAU * float(k) / float(count)
		var out := Vector3(sin(a), 0.08, cos(a)).normalized()
		_put(key, K.mesh("quad"), K.VEIL, params, K.card(at + Vector3.UP * 0.35, 0.55 + 0.1 * radius, out), delay + 0.01 * float(k % 3), life)


func dazed(at: Vector3, pal: Dictionary, delay: float) -> void:
	for k in 4:
		var a := TAU * float(k) / 4.0
		sparks(at + Vector3(sin(a) * 0.45, 0.2, cos(a) * 0.45), 1, pal, delay + 0.05 * float(k), 0.6, 0.7, 0.26, Vector3.UP, 0.2)
