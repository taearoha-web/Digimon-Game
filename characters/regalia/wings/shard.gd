extends RefCounted
## The crystal feathers of the mage's great wings (★500 and Chatur): a long cut gem, slim at
## the quill, broad at its shoulders, pointed; each facet flat in its own tone.

## Down the feather: how far, half its width, half the width of its flat table, its height.
const CUT := [[0.0, 0.2, 0.06, 0.3], [0.2, 0.62, 0.24, 0.85], [0.7, 1.0, 0.46, 1.0], [1.0, 0.0, 0.0, 0.0]]


## One feather from [param root] along angle [param a] (0 up, PI/2 out), [param l] long and
## [param w] wide: [param ramp] its colours from quill to tip, [param rim] its edge of light
## [param edge] wide, [param heart] the light inside it. [param faces]: -1 rear, 1 front.
static func draw(b: Dictionary, root: Vector3, a: float, l: float, w: float, ramp: Array, rim: Color, heart: Color, edge := 0.03, faces := [-1.0, 1.0], fat := 0.13) -> void:
	var d := Vector3(sin(a), cos(a), 0.0)
	var side := Vector3(d.y, -d.x, 0.0)
	for face: float in faces:
		var pts := []
		for row: Array in CUT:
			var mid := root + d * l * float(row[0])
			var up := Vector3(0, 0, face * w * fat * float(row[3]))
			var line: Array = [mid - side * w * 0.5 * float(row[1]), mid - side * w * 0.5 * float(row[2]) + up, mid + side * w * 0.5 * float(row[2]) + up, mid + side * w * 0.5 * float(row[1])]
			pts.append(line)
		for i in 3:
			var c0 := Tailor.shade(ramp, float(CUT[i][0]))
			var c1 := Tailor.shade(ramp, float(CUT[i + 1][0]))
			for j in 3:
				# The light side, the table, the dark side; the point's facets turn the other way.
				var tone: float = [0.3, 0.08, -0.2][j] if i < 2 else [-0.06, 0.4, 0.16][j]
				_quad(b, "solid", [pts[i][j], pts[i][j + 1], pts[i + 1][j + 1], pts[i + 1][j]], [_tone(c0, tone), _tone(c0, tone), _tone(c1, tone), _tone(c1, tone)], face)
		# The light burning in the stone, just over its table.
		var z := Vector3(0, 0, face * (w * fat + 0.006))
		var low := root + d * l * 0.16 + Vector3(0, 0, face * w * fat * 0.75)
		var mid_at := root + d * l * 0.58 + z
		var pale := heart.lerp(Color.WHITE, 0.55)
		_quad(b, "glow", [low, mid_at - side * w * 0.12, root + d * l * 0.84 + Vector3(0, 0, face * w * fat * 0.62), mid_at + side * w * 0.12], [heart, pale, heart, heart], face)
	# The edge of light: one flat outline behind the facets.
	var out := []
	for s: float in [-1.0, 1.0]:
		var line := []
		for i in 4:
			var far: float = float(CUT[i][0]) * l + (edge * 2.2 if i == 3 else (-edge if i == 0 else 0.0))
			line.append(root + d * far + side * s * (w * 0.5 * float(CUT[i][1]) + (edge if i < 3 else 0.0)))
		out.append(line)
	for i in 3:
		_quad(b, "glow", [out[0][i], out[1][i], out[1][i + 1], out[0][i + 1]], [rim, rim, rim, rim], -1.0)


static func _tone(c: Color, tone: float) -> Color:
	return c.lightened(tone) if tone >= 0.0 else c.darkened(-tone)


## Four corners as two flat triangles, lit from the side [param face] looks to.
static func _quad(b: Dictionary, layer: String, p: Array, c: Array, face: float) -> void:
	var st: SurfaceTool = b[layer]
	for tri: Array in [[0, 1, 2], [0, 2, 3]]:
		var normal: Vector3 = ((p[tri[1]] as Vector3) - p[tri[0]]).cross((p[tri[2]] as Vector3) - p[tri[0]])
		if normal.length_squared() < 1.0e-12:
			continue
		var order: Array = tri
		normal = normal.normalized()
		if normal.z * face > 0.0:
			order = [tri[0], tri[2], tri[1]]
		else:
			normal = -normal
		for i: int in order:
			st.set_color(c[i])
			st.set_normal(normal)
			st.add_vertex(p[i])
		b[layer + "_count"] += 3
