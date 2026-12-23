#!/usr/bin/env python3
"""Which engine classes does the game use, and which can its web engine leave out?

  class_use.py API.json RESOURCES.json [--write tools/engine/build_profile.json]

API.json is `Godot --headless --dump-extension-api`, RESOURCES.json the output of
list_resource_classes.gd. A class is kept when a script names it (also inside a string: ClassDB,
is_class, find_children), a scene or resource stores it, it is a parent of a kept class, the API
of such a class mentions it (a call can hand out a class no script names), or KEEP below says so.
For the engine's singletons and the KEEP list only the API that the scripts speak of counts.
The rest, and DROP, goes into build_profile.json ("disabled_classes")."""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
# Folders that never reach the pack (export_presets.cfg, exclude_filter).
SKIP = ("tests/", "tools/", "docs/", "build/", "assets/branding/", "handoff/", "hosting/", ".godot/", ".git/")
TOKEN = re.compile(r'"""(?:.|\n)*?"""|"(?:\\.|[^"\\\n])*"|\'(?:\\.|[^\'\\\n])*\'|#[^\n]*|[A-Za-z_][A-Za-z_0-9]*')
WORD = re.compile(r"[A-Za-z_][A-Za-z_0-9]*")

# Kept although no script or resource names them.
KEEP = {
    # The engine itself makes these by name or falls back to them.
    "SceneState": "small base class", "ScriptLanguage": "small base class", "TriangleMesh": "mesh picking",
    "MultiplayerAPIExtension": "SceneTree's multiplayer object once the multiplayer module is out",
    "MultiplayerPeerExtension": "goes with it",
    "OfflineMultiplayerPeer": "goes with it",
    "MissingNode": "scene loading falls back to it", "MissingResource": "resource loading falls back to it",
    "InstancePlaceholder": "scene loading", "ResourceImporter": "image and texture loaders",
    "ImageFormatLoader": "image loaders", "ImageFormatLoaderExtension": "image loaders",
    "TextServerExtension": "parent of the text server", "TextServerDummy": "text server fallback",
    "TextServerAdvanced": "Thai shaping and line breaks",
    "TextLine": "every label draws with it", "TextParagraph": "every label draws with it",
    # Sound: the playback objects behind AudioStreamPlayer.
    "AudioStreamPlaybackOggVorbis": "music", "OggPacketSequencePlayback": "music",
    "AudioStreamPlaybackResampled": "parent of the playbacks",
    "AudioStreamPolyphonic": "sound", "AudioStreamPlaybackPolyphonic": "sound", "AudioStreamRandomizer": "sound",
    "PhysicalBoneSimulator3D": "every Skeleton3D makes one",
    "MovieWriter": "its registration defines settings the engine reads at every start; without them it prints warnings",
    # Physics: what the servers hand to the bodies.
    "PhysicsDirectBodyState3D": "CharacterBody3D", "PhysicsTestMotionParameters3D": "CharacterBody3D",
    "PhysicsTestMotionResult3D": "CharacterBody3D",
    # Small and common: a later change of the game may well want them, and they cost next to nothing.
    "InputEventAction": "small", "InputEventShortcut": "small", "InputEventJoypadButton": "gamepads",
    "InputEventJoypadMotion": "gamepads", "AtlasTexture": "small", "StyleBoxTexture": "small", "StyleBoxLine": "small",
    "NinePatchRect": "small", "VSeparator": "small", "VSlider": "small", "CheckBox": "small", "VFlowContainer": "small",
    "AspectRatioContainer": "small", "TextureButton": "small", "TextureProgressBar": "small", "CanvasModulate": "small",
    "Marker3D": "small", "SpotLight3D": "small", "CurveTexture": "small", "GradientTexture1D": "small",
    "Texture2DArray": "small", "RayCast3D": "small", "Area3D": "small", "BitMap": "small", "Sprite2D": "small",
    "ConfigFile": "small", "Thread": "core", "Mutex": "core", "Semaphore": "core", "Expression": "core",
    "StreamPeerBuffer": "core", "HashingContext": "core", "AStar2D": "core", "AStar3D": "core", "XMLParser": "core",
    "UndoRedo": "text fields", "Translation": "core", "OptimizedTranslation": "core", "EncodedObjectAsID": "core",
    "ShaderInclude": "18 .gdshaderinc files", "ShaderGlobalsOverride": "small", "PlaceholderTexture2D": "small",
    "Texture3D": "small base class", "Cubemap": "small", "Popup": "OptionButton", "PopupMenu": "OptionButton",
    "PhysicsServer2DExtension": "small", "PhysicsServer3DExtension": "small", "Camera2D": "small", "Line2D": "small",
    "PlaceholderMaterial": "small", "PlaceholderMesh": "small", "ReferenceRect": "small", "ResourcePreloader": "small",
}

# Left out although a word in the scripts or an API mentions them.
DROP = {
    "Tree": "only the word in the World Tree skill", "TreeItem": "goes with it",
    "RenderingDevice": "the Vulkan side: get_rendering_device() is null in a browser (WebGL 2)",
    "RDTextureFormat": "", "RDTextureView": "", "RDAttachmentFormat": "", "RDFramebufferPass": "", "RDSamplerState": "",
    "RDVertexAttribute": "", "RDUniform": "", "RDPipelineRasterizationState": "", "RDPipelineMultisampleState": "",
    "RDPipelineDepthStencilState": "", "RDPipelineColorBlendStateAttachment": "", "RDPipelineColorBlendState": "",
    "RDShaderSource": "", "RDShaderSPIRV": "", "RDPipelineSpecializationConstant": "",
    "CompositorEffect": "needs a RenderingDevice", "RenderData": "", "RenderSceneData": "", "RenderSceneBuffers": "",
    "RenderSceneBuffersConfiguration": "",
}


def words(text):
    """Identifiers of a script outside its comments, strings included."""
    for token in TOKEN.findall(text):
        if token[0] == "#":
            continue
        yield from (WORD.findall(token) if token[0] in "\"'" else [token])


def load(api_path, resources_path):
    api = json.load(open(api_path))
    classes = {c["name"]: c for c in api["classes"]}
    singletons = {s["name"]: s["type"] for s in api["singletons"]}
    used, spoken = {}, set()
    for path in sorted(ROOT.rglob("*")):
        rel = path.relative_to(ROOT).as_posix()
        if rel.startswith(SKIP) or not path.is_file():
            continue
        if path.suffix in (".gd", ".tscn", ".tres") or path.name == "project.godot":
            text = path.read_text()
            if path.suffix != ".gd":
                text = text.replace("#", " ")
            for word in words(text):
                spoken.add(word)
                name = singletons.get(word, word)
                if name in classes:
                    used.setdefault(name, rel)
    for name, info in json.load(open(resources_path))["classes"].items():
        used.setdefault(name, "stored in " + info["first"])
    for name, cls in classes.items():
        if name in singletons.values() and cls["api_type"] == "core":
            used.setdefault(name, "engine singleton")
    for name, why in KEEP.items():
        used.setdefault(name, "KEEP: " + why)
    return classes, used, spoken


def mentions(cls, spoken):
    types = []
    for member in cls.get("methods", []) + cls.get("signals", []):
        if member["name"] in spoken:
            types += [a["type"] for a in member.get("arguments", [])]
            types.append(member.get("return_value", {}).get("type", ""))
    types += [p["type"] for p in cls.get("properties", []) if p["name"] in spoken]
    for t in types:
        yield from re.split(r"[,:\s*]+", t)


def close(classes, start, spoken):
    """class -> why it is kept. `wide`: a class the game names, or a parent of one."""
    everything = {m["name"] for c in classes.values() for k in ("methods", "signals", "properties") for m in c.get(k, [])}
    kept, queue = {}, []
    for name, why in start.items():
        narrow = why.startswith(("KEEP", "engine singleton"))
        queue.insert(0 if narrow else len(queue), (name, why, not narrow))
    while queue:
        name, why, wide = queue.pop()
        if name in kept or name in DROP or name not in classes:
            continue
        kept[name] = why
        if classes[name].get("inherits"):
            queue.append((classes[name]["inherits"], f"parent of {name}", wide))
        queue[:0] = [(t, f"API of {name}", False) for t in mentions(classes[name], everything if wide else spoken)]
    return kept


if __name__ == "__main__":
    classes, used, spoken = load(sys.argv[1], sys.argv[2])
    kept = close(classes, used, spoken)
    dropped = sorted(n for n, c in classes.items() if c["api_type"] == "core" and n not in kept)
    print(f"{len(kept)} engine classes kept, {len(dropped)} left out")
    if "--why" in sys.argv:
        for name in sorted(kept):
            print(f"  {name}: {kept[name]}")
    if "--write" in sys.argv:
        out = Path(sys.argv[sys.argv.index("--write") + 1])
        profile = json.loads(out.read_text()) if out.exists() else {"type": "build_profile"}
        profile["disabled_classes"] = dropped
        out.write_text(json.dumps(profile, indent="\t") + "\n")
