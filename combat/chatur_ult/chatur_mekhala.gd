extends "res://combat/chatur_ult/_chatur_ult.gd"
## เมขลาล่อแก้ว (จอมเวทย์ร่ม): นางมณีเมขลา floats over a sea of clouds behind the seal and
## raises her jewel; three waves of lightning in the colours of the rainbow leap from it to
## every foe (from the jewel, from the clouds, then both at once), and a colossal crystal
## ฉัตร comes down in the middle of the seal.
const S := preload("res://combat/parasol_art/star_kit.gd")
const Goddess := preload("res://combat/parasol_art/thai_goddess.gd")
const Fx := S.Fx

const SIZE := 2.0
const AHEAD := 3.4
const TALL := 5.9
const LOOK := {"glow": Color("dffff6"), "rim": 0.45, "shadow": Color("3f7f92"), "whole": 1.0}
const CLOUD := {"tint": Color("f6fffc"), "ember": Color("f6fffc"), "shadow": Color("6fc3c4"), "glow": Color("ffffff"), "rim": 0.3, "whole": 1.0}
const CRYSTAL := {"tint": Color("7ff2dc"), "ember": Color("e8fff8"), "glow": Color("fff0ff"), "shadow": Color("2a7fb4"), "rim": 0.8, "whole": 1.0}
const AQUA := {"c_core": Color("f4fffb"), "c_mid": Color("5affc8"), "c_edge": Color("0f8f94")}
const DEEP := {"c_core": Color("1fa39c"), "c_mid": Color("0f6f7c"), "c_edge": Color("08404e")}
## The ฉัตร: its size (5.38 m tall at 1), where it falls from.
const CHATRA := 1.55
const CHATRA_FROM := 15.0

var _scale := SIZE
var _basis := Basis.IDENTITY
var _stand := Vector3.ZERO


static func warm() -> void:
	for kind in ["mekhala", "crystal_chatra", "jewel", "cloud"]:
		S.M.get_mesh(kind)
	for kind in ["fork0", "fork0c", "fork1", "fork1c"]:
		S.M.get_mesh(kind)
	S.P.get_mesh("petal")


func _jewel_world() -> Vector3:
	return god_spot() + _stand + _basis * (Goddess.JEWEL * _scale)


func god_art(g: GodRangedKit, life: float) -> void:
	var fit := GodSkillArt.fit(_field, god_spot() + cam_dir * AHEAD, TALL * SIZE + 0.6, 0.62) if is_instance_valid(_field) else 1.0
	_scale = SIZE * fit
	var s := _scale
	var lean := K.lean()
	var tilt := Vector3(-0.22, 0, 0)
	_basis = Basis(Vector3.UP, atan2(cam_dir.x, cam_dir.z)) * Basis.from_euler(tilt)
	var stand := Vector3(0.1 * s, 1.0 * s, AHEAD)
	_stand = Basis(Vector3.UP, atan2(cam_dir.x, cam_dir.z)) * stand
	# The seal lies on the deep sea, so its mint and gold show on grass.
	S.silk(g, 5, {"prism": 0.0, "c_a": Color("0b5f78"), "c_b": Color("073a5c"), "p1": 1.0, "gain": 1.15}, Vector3(0, 0.03, ChaturSkillData.REACH * 0.62), Vector3.ONE * ChaturSkillData.REACH * 1.06, 0.0, life, {"grow": 0.4, "from": 0.15, "fin": 0.2, "fout": 0.5, "priority": -3})
	# A disc of deep sea light behind her, gold sun-rays and a rainbow, so she stands clear
	# of the seal's own glare.
	var back := Vector3(0, 3.5 * s, AHEAD - 1.1)
	g.add(K.mesh("quad"), K.VEIL, DEEP.merged({"mode": 0, "p1": 0.4, "gain": 1.0}), back, Vector3.ONE * 2.9 * s, tilt, 0.05, life,
		{"grow": 0.4, "from": 0.2, "fin": 0.15, "fout": 0.5, "priority": 1})
	g.add(K.mesh("quad"), K.VEIL, {"c_core": Color("fffbe0"), "c_mid": Color("ffd878"), "c_edge": Color("e0a040"), "mode": 17, "p1": 12.0, "p2": 0.0, "gain": 0.9}, back + Vector3(0, 0, 0.06), Vector3.ONE * 2.35 * s, tilt, 0.1, life,
		{"grow": 0.4, "from": 0.3, "spin": Vector3(0, 0, 0.25), "fin": 0.2, "fout": 0.5, "priority": 2})
	g.add(K.mesh("quad"), S.P.SILK, {"mode": 4, "p1": 0.22, "gain": 0.95, "life": life + 1.2}, back + Vector3(0, -1.6 * s, 0.12), Vector3.ONE * 4.1 * s, tilt, 0.2, life - 0.1,
		{"fin": 0.05, "fout": 0.5, "priority": 3})
	g.add(S.M.get_mesh("mekhala"), K.SOLID, LOOK, stand + Vector3.UP * 0.9 * s, Vector3.ONE * s, tilt, 0.05, life - 0.05,
		{"grow": 0.35, "from": 0.65, "travel": Vector3.DOWN * 0.9 * s, "tw": Vector2(0.0, 0.45), "ease": 2, "bob": 0.12, "fin": 0.2, "fout": 0.5, "priority": 4})
	# ดวงแก้ว in her raised hand, flaring on every wave.
	var gem := stand + Basis.from_euler(tilt) * (Goddess.JEWEL * s)
	var pulse := [0.0, 0.7]
	for t in ChaturSkillData.WAVES:
		pulse.append_array([float(t) - 0.42, 0.9, float(t) - 0.27, 1.9, float(t) + 0.05, 1.0])
	pulse.append_array([life, 0.8])
	g.add(S.M.get_mesh("jewel"), K.SOLID, {"tint": Color.WHITE, "ember": Color("8affdc"), "glow": Color.WHITE, "shadow": Color("2f9a8a"), "rim": 1.2, "whole": 1.0}, gem, Vector3.ONE * 0.24 * s, Vector3.ZERO, 0.25, life - 0.3,
		{"grow": 0.2, "from": 0.2, "spin": Vector3(0, 2.0, 0), "bob": 0.12, "fin": 0.05, "fout": 0.4, "priority": 5})
	g.add(K.mesh("quad"), K.GLOW, AQUA.merged({"mode": 10, "billboard": true, "gain": 1.2, "prism": 0.4}), gem + Vector3(0, 0, 0.3), Vector3.ONE * 0.85 * s, Vector3.ZERO, 0.3, life - 0.3,
		{"scale_curve": pulse, "bob": 0.12, "fin": 0.1, "fout": 0.4, "priority": 6})
	# The sea of clouds she floats over.
	var banks := []
	var data := []
	var n := 6 if lean else 11
	for k in n:
		var f := (float(k) / float(n - 1)) * 2.0 - 1.0
		var near := 1.0 if k % 2 == 0 else 0.0
		var big := (0.95 - 0.35 * absf(f) + 0.18 * K.rand(float(k) * 3.7)) * s
		banks.append(K.standing(Vector3(f * 4.2 * s, (0.15 + 0.3 * absf(f)) * s, AHEAD - 0.6 + near * 1.3 - 0.8 * absf(f)), Vector3(big, big * 0.8, big), K.rand(float(k)) * 1.2 - 0.6))
		data.append(Color(0.03 * absf(f) * n, 0, 0, 0))
	g.swarm(S.M.get_mesh("cloud"), K.SOLID, CLOUD, banks, data, 0.0, life, {"bob": 0.1, "fin": 0.25, "fout": 0.5, "priority": 4})


## The base's white shock ring gives way to a ring of coloured silk.
func _draw_wave(index: int, _live: Array[Node3D]) -> void:
	var g := root(mid, 1.2, "Wave%d" % index)
	if g:
		S.silk(g, 3, {"p1": 0.9, "panels": 30.0}, Vector3.UP * 0.15, Vector3.ONE * ChaturSkillData.REACH * 1.05, 0.0, 0.75, {"fin": 0.01})


func wave_art(index: int, live: Array[Node3D]) -> void:
	var g := root(mid, 1.2, "Lightning")
	if not g:
		return
	var fx := Fx.new(g)
	var gem := _jewel_world() - mid
	var reach := ChaturSkillData.REACH
	var cap := 5 if K.lean() else 9
	var sky := 9.0
	var bolts := []
	for i in mini(live.size(), cap):
		var foe := live[i]
		var at := foot(foe) - mid
		var h := height(foe)
		var c := index * 2 + i
		var d := 0.025 * float(i % 4)
		if index != 1:
			bolts.append([gem, at + Vector3.UP * h * 0.5, S.hue(c), d, 1.3])
		if index != 0:
			bolts.append([at + Vector3((K.rand(float(i)) - 0.5) * 3.0, sky * GodSkillArt.fit(_field, foot(foe), sky, 0.5), 0), at, S.hue(c + 3), d + 0.02, 1.6])
		fx.bloom_ring(at, 1.9 + Kit.body(foe), d + 0.03, 0.5, {}, 1.0)
		fx.flash(at + Vector3.UP * h, 1.3 + Kit.body(foe), AQUA, d + 0.02, 0.28)
		fx.sparks(at + Vector3.UP * h, 7, AQUA, d + 0.03, 8.0, 0.5, 0.2)
	# Forks run from the jewel to the seal as well, a whole fan of the bow; then from the
	# clouds; then both.
	var n: int = [4, 7, 9][K.quality()]
	for k in n:
		var a := TAU * (float(k) + 0.33 * index) / float(n) + 0.4
		var at := Vector3(sin(a), 0, cos(a)) * reach * (0.55 + 0.3 * K.rand(float(k) + index * 5.0))
		var from := gem
		if index == 1 or (index == 2 and k % 2 == 0):
			from = at + Vector3(sin(a * 3.0) * 1.2, sky * GodSkillArt.fit(_field, mid + at, sky, 0.45), 0)
		bolts.append([from, at, S.hue(k), 0.02 * float(k), 1.8])
		fx.bloom_ring(at, 1.6, 0.02 * float(k) + 0.03, 0.5, {}, 0.9)
	S.bolts(g, bolts, 0.0, 0.5)
	fx.flush()
	if index == ChaturSkillData.WAVES.size() - 1:
		_fall()


## The crystal ฉัตร comes down over the last stretch, its shade growing on the seal.
func _fall() -> void:
	var wait := ChaturSkillData.FINALE_AT - float(ChaturSkillData.WAVES[2])
	var g := facing_root(mid, wait + 0.1, "ChatraFall")
	if not g:
		return
	g.add(S.M.get_mesh("crystal_chatra"), K.SOLID, CRYSTAL, Vector3.UP * CHATRA_FROM, Vector3.ONE * CHATRA, Vector3.ZERO, 0.0, wait + 0.03,
		{"travel": Vector3.DOWN * CHATRA_FROM, "tw": Vector2(0.0, wait), "ease": 1, "spin": Vector3(0, 1.2, 0), "fin": 0.1, "fout": 0.02})
	S.silk(g, 5, {"prism": 0.0, "c_a": Color("0f6f7c"), "c_b": Color("0a4a5a"), "p1": 0.5, "gain": 1.0}, Vector3.UP * 0.14, Vector3.ONE * 4.2, 0.0, wait, {"grow": wait, "from": 0.2, "fin": 0.2, "fout": 0.05})
	S.silk(g, 6, {"p1": 1.0, "panels": 12.0}, Vector3.ZERO, Vector3(1.7, 9.0, 1.7), wait * 0.2, wait * 0.8, {"fin": 0.15, "fout": 0.05, "spin": Vector3(0, 1.2, 0)})


## The base's finale burns to white in daylight; hers keeps the colours of the crystal.
func _draw_finale(_live: Array[Node3D]) -> void:
	_lift_screen()
	if own:
		var cam := SkillFeel._camera(caster)
		if cam:
			cam.feel_shake(Vector3(0.1, 0, 1), ThirdPersonCamera.FEEL_MAX_OFFSET, 0.6, 0.12)
		_flash_screen()


func finale_art(live: Array[Node3D]) -> void:
	var reach := ChaturSkillData.REACH
	var lean := K.lean()
	var g := facing_root(mid, 2.7, "ChatraLand")
	if not g:
		return
	# It stands a moment, ringing, and dissolves into light.
	g.add(S.M.get_mesh("crystal_chatra"), K.SOLID, CRYSTAL, Vector3.ZERO, Vector3.ONE * CHATRA, Vector3(0, 0.84, 0), 0.0, 1.7,
		{"spin": Vector3(0, 0.5, 0), "fin": 0.01, "fout": 0.7, "curves": {"heat": [0.0, 0.75, 0.25, 0.0, 1.1, 0.0, 1.6, 0.5]}, "scale_curve": [0.0, 1.0, 0.06, 1.1, 0.2, 1.0]})
	S.silk(g, 6, {"p1": 0.6, "panels": 16.0, "gain": 1.1}, Vector3.ZERO, Vector3(reach * 0.36, 8.5, reach * 0.36), 0.02, 1.2, {"grow": 0.15, "from": 0.3, "fout": 0.6, "spin": Vector3(0, 0.9, 0)})
	S.silk(g, 3, {"p1": 1.3, "panels": 30.0}, Vector3.UP * 0.2, Vector3.ONE * reach * 1.25, 0.0, 1.0, {"fin": 0.01})
	S.silk(g, 3, S.AQUA_SILK.merged({"p1": 1.0, "panels": 24.0}), Vector3.UP * 0.18, Vector3.ONE * reach * 0.8, 0.12, 0.85, {"fin": 0.01})
	S.printed(g, Vector3.UP * 0.1, reach * 0.62, S.AQUA_SILK, 0.05, 2.4, 0.25, 0.3)
	# Rainbow rays run out through the crystal, shards of it fly to the rim.
	var rays := []
	for k in (8 if lean else 14):
		var a := TAU * float(k) / (8.0 if lean else 14.0)
		var out := Vector3(sin(a), 0, cos(a))
		rays.append([out * 1.4 + Vector3.UP * 1.6, out * reach * 0.88 + Vector3.UP * 0.5, 0.95, S.hue(k), 0.01 * float(k % 3)])
	S.rays(g, rays, 0.0, 0.8, 0.2)
	for k in (4 if lean else 8):
		var a := TAU * float(k) / (4.0 if lean else 8.0) + 0.3
		var out := Vector3(sin(a), 0, cos(a)) * reach * (0.5 + 0.25 * K.rand(float(k) + 1.1))
		g.add(K.mesh("crystal"), K.SOLID, {"tint": S.hue(k), "ember": S.hue(k).lightened(0.4), "glow": Color.WHITE, "shadow": S.hue(k).darkened(0.4), "rim": 0.9}, Vector3.UP * 1.2, Vector3.ONE * 0.75, Vector3(0.4, a, 0), 0.0, 0.8,
			{"travel": out, "lob": 1.6, "ease": 2, "spin": Vector3(6.0, 3.0, 0), "fin": 0.01, "fout": 0.25})
	var fx := Fx.new(g)
	fx.flash(Vector3.UP * 2.0, 4.6, AQUA, 0.0, 0.35)
	fx.sparks(Vector3.UP * 1.6, 26, AQUA, 0.0, 13.0, 0.9, 0.26)
	fx.petal_wave(Vector3.UP * 0.25, reach, 34, S.JADE_PETALS, 0.04, 1.0, 0.5)
	fx.motes(Vector3.ZERO, reach * 0.8, 22, AQUA, 0.3, 1.6, 1.4)
	for i in mini(live.size(), 5 if lean else 9):
		var local := g.global_basis.inverse() * (foot(live[i]) - mid)
		fx.bloom_ring(local, 2.4 + Kit.body(live[i]), 0.05, 0.6)
		fx.flash(local + Vector3.UP * height(live[i]), 2.0 + Kit.body(live[i]), AQUA, 0.04, 0.3)
	fx.flush()
