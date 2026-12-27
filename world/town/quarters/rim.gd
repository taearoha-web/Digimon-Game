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
	TownKit.weld = true
	for place in PLACES:
		await place.build(t)
		await t.pace()
	TownKit.weld = false


static func life(t: TownBuild) -> void:
	for place in PLACES:
		if place.has_method(&"life"):
			place.life(t)
