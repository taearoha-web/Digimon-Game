extends RefCounted
## The rim: ท่าเรือเหาะ, ทุ่งลาเวนเดอร์, สวนผลไม้ทองคำ, ทุ่งดอกไม้สายรุ้ง, and what stands along
## the promenade between them, each in a script of its own beside this one.

const PLACES := [
	preload("res://world/town/quarters/rim_harbour.gd"),
	preload("res://world/town/quarters/rim_lavender.gd"),
	preload("res://world/town/quarters/rim_orchard.gd"),
	preload("res://world/town/quarters/rim_flowers.gd"),
	preload("res://world/town/quarters/rim_walk.gd"),
]


static func build(t: TownBuild) -> void:
	for place in PLACES:
		var first := t.root.get_child_count()
		await place.build(t)
		await t.pace()
		for i in range(first, t.root.get_child_count()):
			_weld(t.root.get_child(i) as MeshInstance3D)
		await t.pace()


## Joins the corners a piece's shapes share (same place, colour and normal): about a fifth
## fewer to hold and to draw.
static func _weld(piece: MeshInstance3D) -> void:
	if piece == null or piece.mesh == null:
		return
	var tool := SurfaceTool.new()
	tool.create_from(piece.mesh, 0)
	tool.deindex()
	tool.index()
	piece.mesh = tool.commit()
	piece.mesh.surface_set_material(0, TownKit.material())


static func life(t: TownBuild) -> void:
	for place in PLACES:
		if place.has_method(&"life"):
			place.life(t)
