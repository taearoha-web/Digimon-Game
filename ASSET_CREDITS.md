# Asset Credits

| Asset | Source | License |
|---|---|---|
| `assets/models/characters/**`, `assets/models/weapons/**` (heroes, villagers, animations) | KayKit Adventurers Character Pack 1.0 and 2.0 (FREE) by Kay Lousberg | CC0 (`LICENSE-KayKit.txt`) |
| `assets/models/monsters/{big,blob,flying}/**` | "Ultimate Monsters" by Quaternius | CC0 (`LICENSE-Quaternius.txt`) |
| `assets/models/monsters/cute/**` | "Cute Animated Monsters" by Quaternius | CC0 (`LICENSE-Quaternius.txt`) |
| `assets/models/nature/**` (trees, bushes, rocks, plants) | "Ultimate Stylized Nature" by Quaternius | CC0 (`LICENSE-Quaternius.txt`) |
| `assets/fonts/*` | Fredoka, Nunito, Mitr, Noto Sans Thai | SIL Open Font License 1.1 (OFL files alongside) |
| `assets/fonts/DejaVuSans-Symbols.ttf` | DejaVu Sans (subset: ★ ● ✕ ✓ and other UI symbols, emoji faces; 「 」 drawn for the game) | Bitstream Vera license + public domain (`LICENSE-DejaVu.txt` alongside) |
| `assets/icons/**` | Hand-written SVG for this project | Project |
| `assets/vfx/kenney-particles/**` | [Particle Pack 1.1 by Kenney](https://kenney.nl/assets/particle-pack) | CC0-1.0 (`LICENSE.txt` and original-file SHA-256 hashes in `SOURCE.json`) |
| `assets/vfx/rpicster/**` | [Godot Particle and VFX Textures by RPicster](https://github.com/RPicster/Godot-particle-and-vfx-textures), 256 px alpha textures | CC0-1.0 (`LICENSE.txt` and original-file SHA-256 hashes in `SOURCE.json`) |
| `assets/textures/surfaces/surface_detail.jpg` (toon detail of grass, earth, sand, cobble, stone wall, roof tiles, planks, rock) | [Poly Haven](https://polyhaven.com) textures (leafy_grass, forest_ground_04, sand_01, cobblestone_floor_01, japanese_stone_wall, grey_roof_tiles_02, hinoki_planks, rock_01), simplified by `tools/make_surface_textures.py` | CC0-1.0 (`LICENSE.txt` and source URLs / SHA-256 hashes in `SOURCE.json`) |
| `audio/sfx/*.wav` | Synthesized by `tools/generate_placeholder_audio.py` and `tools/generate_skill_sfx.py` | Project |
| `assets/ui/title_stage.jpg` (character select sky platform) | Provided by the game's owner as the character-select design | Project |
| `assets/ui/world_map/world_map.webp` (the warp crystal's world map) | Modelled and rendered by `tests/tools/world_map_art.py` (own geometry only, no outside model or picture) | Project |
| `assets/ui/world_map/challenges.webp` | The travel screen's own pictures, cut by `tests/tools/world_map_tiles.py` | Project |
| `assets/sky/painted_clouds.png` (painted cloud cover of every zone's sky) | Stylised cloud mask derived from [Kloofendal 48d Partly Cloudy (Pure Sky)](https://polyhaven.com/a/kloofendal_48d_partly_cloudy_puresky) by Greg Zaal and Jarod Guest, Poly Haven | CC0-1.0 (`assets/vendor/polyhaven_sky/PROVENANCE.md`) |
| `audio/music/*.ogg` | One original track per place, synthesized by `tools/generate_zone_music.py` (Ogg Vorbis) | Project |

The nature pack ships without textures; `NatureKit` and `shaders/foliage.gdshader` / `rock.gdshader`
recolour it procedurally.

The world props of `world/prop_dressing.gd` (field ruins, standing stones, logs, toadstools, wildflowers,
lily pads and reeds; the village's potted plants, bonsai, crates, lantern posts and signposts; the guild
war's torches, weapon racks and war banners; the Lotus Sanctum's wayside shrines and lanterns; the
Drowned Abyss's shells and starfish) are original project geometry built from primitives at run time.
No model or texture files were added for them.

## Sound effects (CC0)

| Files | Source |
|---|---|
| `audio/sfx/ui_*.ogg`, `hit_*.ogg`, `crit.ogg`, `portal.ogg`, `step.ogg`, `chop.ogg` | Kenney (kenney.nl): Interface Sounds, Impact Sounds, RPG Audio, CC0 |
| `audio/ambient/wind.ogg` | Wind Loop by sketchman3 (opengameart.org), CC0 |
| `audio/ambient/fire.ogg` | Fire Crackle by Pag (opengameart.org), CC0 |
| `audio/ambient/water.ogg`, `hum.ogg` | 30 CC0 SFX Loops by rubberduck (opengameart.org), CC0 |

Music and the remaining effects are synthesized for this project.

## Star expansion monster families (CC0)

| Files | Source | License / evidence |
|---|---|---|
| `assets/models/monsters/star/{Fox,Deer,Stag,Alpaca,Husky,Wolf,Bull,Horse_White}.glb` | [Ultimate Animated Animals by Quaternius](https://quaternius.com/packs/ultimateanimatedanimals.html); source bytes from the [pinned public mirror](https://github.com/benjaminpjones/catch-the-animal/tree/cf8e52eeb64429a210cebb4b12fe62b3ab06af2b/models/glTF) because original Drive downloads reached their quota | CC0-1.0; author-page license evidence and exact original/download/runtime SHA-256 hashes in `assets/vendor/star_monsters/` |
| `assets/models/monsters/star/Skeleton_*.glb` | [KayKit Character Pack Skeletons 1.0 by Kay Lousberg](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0/tree/15b62b9bad122f72926c10fb14d622c73819fa54) | CC0-1.0; original `LICENSE-KayKit-Skeletons.txt`, exact original and runtime SHA-256 hashes retained |

These are 12 newly imported base models, used for 28 enemy definitions. Elite and boss variants share their family base model and add original bone-attached geometry; they are not claimed to be 28 distinct downloaded meshes. Runtime files retain six authored animation clips and original mesh/rig data, remove unused animation buffers and rename clips to gameplay aliases. `StarMonsterArt` decorations are original project geometry. Vendoring used a closed-roster custom integrity/admission receipt because the `game-dev` CLI was not installed; engine import and runtime rendering are separate validations.

## Pets (CC0)

| Files | Source | License / evidence |
|---|---|---|
| `assets/models/pets/KaijuRex.glb`, `skins/kaiju_rex_flame.png` (fire pet คาอิจูเร็กซ์) | Monster (Monster Costume) from KayKit Mystery Monthly S4 by Kay Lousberg, via [jam-ready-assets @ ab1b21f](https://github.com/series-ai/jam-ready-assets/tree/ab1b21fe61bc3adeb759c286e770033563f18a97/kaykit-mystery-monthly-4); flame skin is a gradient-mapped copy of its palette atlas (`tools/pet_skin_retex.py`) | CC0-1.0; license text, pinned URLs and original/runtime SHA-256 in `assets/vendor/pets/` |
| `assets/models/pets/FrostGolem.glb` (water pet โกเลมน้ำแข็ง) | FrostGolem from KayKit Mystery Monthly S5 by Kay Lousberg, same pinned commit | CC0-1.0; `assets/vendor/pets/` |
| `assets/models/pets/GroveDruid.glb` (earth pet ดรูอิดป่า) | Druid from KayKit Adventurers by Kay Lousberg, same pinned commit | CC0-1.0; `assets/vendor/pets/` |
| Pet animation clips inside the three GLBs (idle, walk, run, three attacks, hit, death) | KayKit Character Animations (Rig_Medium / Rig_Large General, MovementBasic, CombatMelee, CombatRanged) by Kay Lousberg, same pinned commit; copied onto each model's skeleton by `tools/bake_pets.gd` | CC0-1.0; `assets/vendor/pets/LICENSE-KayKit-Character-Animations.txt` |

## Uploaded 100-star class wings (v0.9.2)

Six GLB wing models supplied by the user in `ปีก ดาว100.rar` for this game. Names and original designs retained; geometry combined and simplified for the web runtime. These uploads are not described as CC0. Source hashes, conversion details and rendered checks are recorded with the star-wing asset package.

## Uploaded divine equipment and Lotus Sanctum (v0.9.3)

In v0.9.4, the divine wardrobe uses colour masks on the original chibi body and compact original ChibiGear trims, matching the level 1–100 silhouette. Armour colours the shirt, trousers and gloves; boots have their own mask; headpieces are hair-visible circlets. Uploaded weapons, shields and books retain their supplied models. The uploaded wardrobe source and provenance remain archived; wardrobe shells are no longer attached at runtime.

`assets/models/divine_gear/` uses the six class collections provided in `ชุด+อาวุธ200ดาว.rar`: พันดาบเทวะ, พฤกษาเทพ, มังกรเทพเพลิง, นภาจักรวาล, เซราฟิม and ราชินีผีเสื้อ. Supplied male/female shirts, trousers and gloves form each armor item; headpieces and boots are separate equipment. Uploaded weapons, shield and grimoires retain their designs. Runtime processing combines materials, reduces geometry and transfers wardrobe deformation to the existing hero rigs. These user uploads are not described as CC0. Source/runtime hashes and processing details are retained in the package's `PROVENANCE.json`.

Lotus Sanctum monsters reuse the CC0 Quaternius Ultimate Monsters models already in `assets/models/monsters/` (Ghost, YellowDragon, Frog, Monkroose, Armabee_Evolved, Goleling_Evolved, Alpaking_Evolved), tinted in data. `world/divine_region_art.gd` and the divine attack effects are original project geometry. Repeated scenery is batched. Native software rendering checks do not establish iPhone performance.

`assets/models/monsters/dawn/` holds the dawn forest monsters: Bee, Crab, Enemy, Skull and the Character (as Bunny) from the Quaternius Ultimate Platformer Pack, and Bat, Slime and Dragon from the Quaternius Animated Monster Pack. All CC0 1.0; see the LICENSE file in that folder. They replace the realistic Fox, Deer and Stag models.
