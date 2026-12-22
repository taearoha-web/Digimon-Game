# Sculpting the game's cartoon monsters

Each monster is a function in a `*_set.gd` here (`const IDS`, `func <id>(s: T) -> void`), drawn with
`toon_sculpt.gd` (it extends `characters/mount_sculpt.gd`), baked into `assets/models/monsters/toon/<id>.res`
by `bake.gd`, and moved by `monsters/toon_monster_visual.gd`. A template with `"toon": "<id>"` wears that look
wherever it appears, as soon as the `.res` exists. This folder is not shipped.

`field_set.gd` (pink_slime, forest_orc, fire_dragon) is the measure of quality and style.

## Space
Faces **+Z**, feet on y = 0, its left is **+X**. Any size: the game scales the sculpt's full height (lowest to
highest vertex) to the template's `height`. Fliers and floaters: leave `hover` to the game.

## Style
- Chibi and appealing: big head (about 40-50 % of the height), big glossy eyes (`eyes()`), short round limbs,
  thick readable shapes. Normal monsters are cute, elites cool, bosses majestic (crown, cape, wings, mane, aura parts),
  never gross or realistic.
- One clear idea per monster that tells its map and its Thai name at a glance; a strong silhouette; three main colours
  with one accent; gradients top to low; a few secondary details (belts, spots, crystals, leaves), nothing noisy.
- It must stand out against its own map's ground. The light brightens paint by about a half: paint creams and whites as
  pale tinted greys (`b2bcd4`, `d8cdb8`), not near-white.
- Glow (`paint(GLOW)`) for eyes of spirits, embers, runes, crystal cores: small and strong, never the whole body.
- No two monsters of the game may look like recolours of each other.

## Budget
Normal 3-7k triangles, boss at most 11k; at most 28 bones; one mesh, no textures, nothing transparent.

## Bones the animator moves (use the ones that fit)
`body` (root), `chest`, `neck`, `head`, `jaw`, `eyes` (made by eyes(), blinks), `leg_l/r`, `leg_fl/fr/bl/br`, `arm_l/r`,
`hand_l/r`, `wing_l/r` + `wing2_l/r`, `buzz_l/r` (insect wings), `tail`, `tail2`, `tail3`..., `ear_l/r`, `sway_*`
(hair, leaves, ribbons, lures), `spin_*` (turns about Y: halos, orbiting stones), `seg1`... (a snake's spine, in order).
Children follow parents, so hang `head` on `chest` or `neck`. Pivots go in the joint.

`s.rig`: `hop` (jellies, mushrooms, balls), `biped`, `quad`, `fly`, `float`, `slither`.
`s.strike` (else by rig, `cast` for ranged): `smash` (right arm), `punch`, `bite`, `cast`, `slam`, `spin`.

## Traps
- `tube()` has open ends: use `limb()` for arms, legs and fingers.
- `on_ball / patch / line_on / eyes / mouth / cheeks` lay things on an ellipsoid. For any other shape take
  `var first := s.tris()` before the skin and `s.cling(first)` after it: they then hug the real skin; `s.cling()` ends it.
- Keep horns, tusks, hats and cheeks out of the line between the camera and the eyes: the game looks down from about
  20 degrees, usually from the front quarter.
- Overlap neighbouring parts generously, so a turned joint never opens a gap.
