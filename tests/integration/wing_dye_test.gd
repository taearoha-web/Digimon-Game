extends Node
## Wings wear the colours of the armour they are worn with (WingDye): for every class, tier of
## armour and pair, the same shapes and draw calls as the undyed pair, one mesh shared by
## every wearer and already made by HeroVisual.dress_ahead; and own colours with no armour,
## a plain one, or in an icon.
##   XDG_DATA_HOME=$(mktemp -d) godot --headless --path . res://tests/integration/wing_dye_test.tscn
const ARMORS := ["star50", "star100", "star150", "star200", "divine", "set", "sky", "heaven", "chatur"]

var checks := 0
var failures := 0


func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("  FAIL ", what)


static func armor(cls: String, tier: String, rng: RandomNumberGenerator) -> Dictionary:
	match tier:
		"divine": return DivineGearData.item(StringName(cls), "armor", rng)
		"set": return SetGearData.item(cls, "armor")
		"sky": return Star350Gear.item(cls, "armor")
		"heaven": return Star500Gear.item(cls, "armor")
		"chatur": return ChaturGear.item(cls, "armor")
	return {"kind": "equip", "slot": "armor", "class": cls, "star_class": cls, "star_tier": int(tier.substr(4)), "base": "armor", "rarity": 3, "level": 100, "name": ""}


## The meshes of a pair, but for a cape's cloth (each cape has its own: dyed in its shader).
static func meshes(root: Node3D) -> Array:
	return root.find_children("*", "MeshInstance3D", true, false).filter(func(m: MeshInstance3D) -> bool:
		var mat := m.material_override as ShaderMaterial
		return mat == null or mat.shader != CapeArt.SHADER).map(func(m: MeshInstance3D) -> Mesh: return m.mesh)


static func surfaces(list: Array) -> int:
	return list.reduce(func(n: int, m: Mesh) -> int: return n + (m.get_surface_count() if m != null else 0), 0)


static func corners(list: Array) -> int:
	var n := 0
	for m: Mesh in list:
		if m is ArrayMesh:
			for i in m.get_surface_count():
				n += m.surface_get_array_len(i)
	return n


## What dress_ahead makes for a hero is what dressing him then takes.
func _ahead(id: StringName, item: Dictionary, worn: Dictionary, what: String) -> void:
	StarGearArt.release_cache()
	var made: Array = HeroVisual.dress_ahead(id, FaceKit.default_look(), {"wings": item, "armor": worn}).map(func(step: Callable) -> Variant: return step.call())
	var keys := StarGearArt._cache.keys()
	var art := HeroVisual._wing_art(item, true, worn, id)
	check(StarGearArt._cache.keys() == keys, what + ": dressed ahead, nothing left to make")
	art.free()
	for thing in made:
		if thing is Node:
			thing.free()


func _ready() -> void:
	Game.set_process(false)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var took := PackedFloat32Array()
	for id in ClassData.IDS:
		var cls := String(id)
		var pairs := {"Lv.100": ItemData.wings(rng, cls, 3), "star": StarWingData.item(cls, rng, 4), "dragon": DragonGearData.wings(cls, rng)}
		for kind in pairs:
			var item: Dictionary = pairs[kind]
			StarGearArt.release_cache()
			var own := HeroVisual._wing_art(item, true, null, id)
			var bare := meshes(own)
			var plain := HeroVisual._wing_art(item, true, ItemData.generate(50, id, rng, 3, "armor"), id)
			check(meshes(plain) == bare, "%s %s: own colours over a plain armour" % [cls, kind])
			plain.free()
			for tier in ARMORS:
				var worn := armor(cls, tier, rng)
				var what := "%s %s over %s" % [cls, kind, tier]
				check(WingDye.armor_tier(worn) == tier, what + ": the armour's tier is known")
				var from := Time.get_ticks_usec()
				var first := HeroVisual._wing_art(item, true, worn, id)
				took.append((Time.get_ticks_usec() - from) / 1000.0)
				var made := StarGearArt._cache.size()
				var again := HeroVisual._wing_art(item, true, worn, id)
				check(StarGearArt._cache.size() == made and meshes(first) == meshes(again), what + ": one mesh for every wearer")
				# (The fighter's dragon robe has a cut of its own for the sky.)
				check(cls == "muaythai" and kind == "dragon" and tier == "sky" or surfaces(meshes(first)) == surfaces(bare) and corners(meshes(first)) == corners(bare), what + ": the same shapes and draw calls")
				first.free()
				again.free()
			_ahead(id, item, armor(cls, "sky" if kind == "dragon" else "star100", rng), "%s %s" % [cls, kind])
			check(meshes(own) == bare, "%s %s: the undyed pair is left alone" % [cls, kind])
			own.free()
	took.sort()
	print("BENCH a pair put on in a new dye: %.1f ms, the slowest of %d %.1f ms" % [took[took.size() / 2], took.size(), took[-1]])
	print("WING DYE: %s | %d checks, %d failures" % ["PASS" if failures == 0 else "FAIL", checks, failures])
	get_tree().quit(1 if failures else 0)
