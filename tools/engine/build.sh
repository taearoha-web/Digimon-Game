#!/usr/bin/env bash
# Builds the game's own web engine: Godot 4.3-stable, export template "release, no threads",
# without the parts the game never uses, plus our patches. Result:
#   tools/engine/web_nothreads_release.zip   (the "Web" preset in export_presets.cfg points at it)
#
#   tools/engine/build.sh [WORK_DIR]         needs python3, node, curl, tar, patch and about 6 GB
#
# WORK_DIR (default build/engine) keeps the sources, the compiler and the object files: running
# it again only compiles what changed. JOBS=4 sets the number of compilers.
# PROFILE=1 makes a second, bigger engine for measuring instead (function names, and malloc's
# own numbers for the page: _mallinfo); it lands in WORK_DIR and is never shipped.
#
# What is left out and why: build_options.py (modules) and build_profile.json (classes; made by
# class_use.py from the project itself). After the game starts to use a new engine class:
#   Godot --headless --dump-extension-api                                    -> extension_api.json
#   Godot --headless --path . -s res://tools/engine/list_resource_classes.gd -- resources.json
#   python3 tools/engine/class_use.py extension_api.json resources.json --write tools/engine/build_profile.json
# and build again. CI and the export itself need none of this: they use the committed zip.
set -euo pipefail

GODOT_TAG=4.3-stable
GODOT_SHA256=6a441d02957432d76343052296dc514b1b6bd72af920c9f2518b1ec3cb534874
EMSDK_TAG=3.1.64            # what Godot 4.3's own web builds use (.github/workflows/web_builds.yml)
EMSDK_SHA256=d4bdce9752e7e81b3e9ced64c020516065eb14a1d192df6360a02b329b033f36
SCONS=4.8.1

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="${1:-$HERE/../../build/engine}"
mkdir -p "$WORK"
WORK="$(cd "$WORK" && pwd)"
cd "$WORK"

fetch() { # url sha256 file
	[ -f "$3" ] || curl --fail --location --silent --show-error --retry 8 "$1" -o "$3"
	echo "$2  $3" | sha256sum --check --quiet
}

if [ ! -d emsdk ]; then
	fetch "https://codeload.github.com/emscripten-core/emsdk/tar.gz/refs/tags/$EMSDK_TAG" "$EMSDK_SHA256" emsdk.tar.gz
	mkdir emsdk
	tar xzf emsdk.tar.gz -C emsdk --strip-components=1
fi
[ -f emsdk/.emscripten ] || (cd emsdk && ./emsdk install "$EMSDK_TAG" && ./emsdk activate "$EMSDK_TAG")
[ -x venv/bin/scons ] || { python3 -m venv venv && venv/bin/pip install --quiet "scons==$SCONS"; }

if [ ! -d src ]; then
	fetch "https://codeload.github.com/godotengine/godot/tar.gz/refs/tags/$GODOT_TAG" "$GODOT_SHA256" godot.tar.gz
	mkdir src
	tar xzf godot.tar.gz -C src --strip-components=1
fi
# Our own changes: to the engine, and to emscripten's library, whose JavaScript ends up in the
# page. They go in by name, one on top of the other; when one changed, all come out first.
apply() { # patches directory
	mkdir -p "$2/.applied"
	diff <(cd "$1" && cat ./*.patch) <(cd "$2/.applied" && cat ./*.patch 2> /dev/null) > /dev/null && return
	for change in $(ls -r "$2/.applied"/*.patch 2> /dev/null); do
		patch --directory="$2" --strip=1 --reverse --batch < "$change"
		rm "$change"
	done
	for change in "$1"/*.patch; do
		patch --directory="$2" --strip=1 --forward --batch < "$change"
		cp "$change" "$2/.applied/"
	done
}
apply "$HERE/patches" src
apply "$HERE/patches/emscripten" emsdk/upstream/emscripten

# shellcheck disable=SC1091
source emsdk/emsdk_env.sh > /dev/null 2>&1
cd src
# scu_build compiles many files as one, which takes half the time.
# target has to be named here: the web platform sets its own default over a profile file.
OPTIONS=(platform=web target=template_release "profile=$HERE/build_options.py" "build_profile=$HERE/build_profile.json" scu_build=yes progress=no -j"${JOBS:-$(nproc)}")
if [ -n "${PROFILE:-}" ]; then
	# --profiling-funcs keeps the names; _mallinfo(ptr) fills malloc's struct of ten ints
	# (8th: bytes in use, 9th: free bytes).
	../venv/bin/scons "${OPTIONS[@]}" extra_suffix=profile \
		"linkflags=--profiling-funcs -sEXPORTED_FUNCTIONS=_main,_malloc,_free,_mallinfo"
	cp bin/godot.web.template_release.wasm32.nothreads.profile.zip ../web_nothreads_profile.zip
	ls -l ../web_nothreads_profile.zip
else
	# The linker (link-time optimisation of the whole engine, 7 minutes and up to 8 GB of memory)
	# has to know these four small libc functions from the start: only emscripten's own socket
	# code asks for them, after the optimiser is done, and by then it is too late to add them.
	../venv/bin/scons "${OPTIONS[@]}" production=yes "linkflags=-Wl,-u,htonl,-u,htons,-u,ntohl,-u,ntohs"
	cp bin/godot.web.template_release.wasm32.nothreads.zip "$HERE/web_nothreads_release.zip"
	ls -l "$HERE/web_nothreads_release.zip"
fi
