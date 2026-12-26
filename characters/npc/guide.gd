extends RefCounted
## ครูฝึกใจดี: stands in until the real outfit does.
const LOOK := {"gender": 1, "body": 0, "npc_paint": {"skin_tone": 0, "hair_tint": Color("5fb8e8"), "eye_tint": Color("3f8ae8"), "acc": 0}}
const CLOTH := {"cloth": Color("4aa8e0"), "sheen": 0.1, "glow": Color.BLACK}
const SIZE := 1.0
const IDLE := "Idle"
const PALETTE := {"metal": Color("eeb556"), "edge": Color("ffe3a0"), "cloth": Color("4aa8e0"), "gem": Color("ff5f98"), "dark": Color("1f4a78"), "light": Color("bfe8ff")}
const PARTS := ["held_r"]
const MOTIF := ""
const C := preload("res://characters/regalia/court_kit.gd")


static func draw(b: Dictionary, part: String, p: Dictionary, _side: float) -> void:
	if part == "held_r":
		C.ball(b, Vector3.ZERO, 0.05, p.gem, 9)
