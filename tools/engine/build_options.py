# Build options of the game's own web engine (Godot's `scons profile=` file; build.sh passes it
# together with target=template_release).
# Everything that is off was searched for in the scripts, scenes, resources and in the exported
# pack first. Set a line back to "yes" when the game starts to use the feature.

threads = "no"
dlink_enabled = "no"

# --- Modules the game has no use for ---
# 3D model files: the editor turns .glb / .gltf / .fbx into scenes, the pack holds only those.
module_gltf_enabled = "no"
module_fbx_enabled = "no"
module_csg_enabled = "no"
module_gridmap_enabled = "no"
module_meshoptimizer_enabled = "no"  # detail levels are made at import, never in the game
module_vhacd_enabled = "no"
module_xatlas_unwrap_enabled = "no"
# Image files: every picture in the pack is a .ctex (WebP inside, or ETC2 / S3TC for the
# surface array); PNG, WebP and SVG stay in.
module_basis_universal_enabled = "no"
module_ktx_enabled = "no"
module_dds_enabled = "no"
module_bmp_enabled = "no"
module_tga_enabled = "no"
module_hdr_enabled = "no"
module_tinyexr_enabled = "no"
module_jpg_enabled = "no"
# Sound and film: the pack holds WAV samples and Ogg Vorbis only.
module_minimp3_enabled = "no"
module_theora_enabled = "no"
module_interactive_music_enabled = "no"
# Network: the game talks through the browser (WebSocketPeer, and fetch from the page).
module_enet_enabled = "no"
module_upnp_enabled = "no"
module_webrtc_enabled = "no"
module_multiplayer_enabled = "no"
module_mbedtls_enabled = "no"  # the browser does TLS; hashes come from the core, not from here
module_jsonrpc_enabled = "no"
# Headsets, navigation meshes, distance-field fonts, zip files.
module_webxr_enabled = "no"
module_mobile_vr_enabled = "no"
module_openxr_enabled = "no"
module_navigation_enabled = "no"
module_msdfgen_enabled = "no"
module_zip_enabled = "no"
minizip = "no"
# Brotli stays in: the engine's own fallback font is a WOFF2 file.

# The memory block the engine starts with (MiB). Growing it may need the old and the new block
# at once, the worst moment on an iPhone, so it should hold what a normal game needs.
# 320 does not do that yet: the title and the menus fit, but real play has grown it to 384-553
# (world players' gear, December 2026). Measure a walk through meadow and village before changing
# it; only the link runs again.
initial_memory = 320
