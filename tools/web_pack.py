"""The game pack (index.pck) as the web build publishes it: what tools/package_web.py does to
Godot's export before it cuts it into pieces. Nothing here changes what the game shows; the
same resources come out of smaller files.

- Files nothing loads any more stay out (tools/web/pack_skip.txt, kept true by pack_skip_test).
- Compiled scripts lose four bytes of chance content, so that only changed ones change.
- Scenes, resources and scripts are compressed again, stronger (tools/web_repack.mjs).
- Lossless WebP pictures (icons) are encoded again with more effort, still lossless.
- The files are put in an order that lets a page start with the first part of them (arrange).

The result is deterministic: the same export gives the same bytes, so that players keep the
pieces that did not change. Another zstd (node) or libwebp (Pillow) version may pack a few
files differently; those are then downloaded once more, nothing else happens."""
import bisect
import concurrent.futures
import gzip
import hashlib
import io
import json
import os
import re
import struct
import subprocess
import sys
import tempfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
SKIP_LIST = os.path.join(ROOT, "tools", "web", "pack_skip.txt")
OLD_LIST = os.path.join(ROOT, "tools", "web", "pack_old.json.gz")
LATER_LIST = os.path.join(ROOT, "tools", "web", "pack_later.txt")
ALIGN = 16
## A piece of the pack ends at a file whose path hashes to 0 of the odds once it holds the
## minimum, or at PIECE_MAX: the cuts follow the paths, so they stay where they are when a file
## somewhere else in the pack changes. A map waits for whole pieces: those of the later files
## are small.
PIECE_MAX = 8 * 1024 * 1024
PIECE_MIN, PIECE_ODDS = 1536 * 1024, 48
LATER_MIN, LATER_ODDS = 1024 * 1024, 6
HEADER = 4 + 5 * 4 + 8 + 16 * 4


class Entry:
    __slots__ = ("path", "data", "raw", "start")

    def __init__(self, path: str, data: bytes, start: int):
        self.path = path
        self.data = data
        self.start = start  # where it was in the pack it was read from
        self.raw = hashlib.sha1(data).hexdigest()[:16]  # of the file as Godot exported it


def read_list(path: str) -> list:
    with open(path, encoding="utf-8") as f:
        return [line.strip() for line in f if line.strip() and not line.startswith("#")]


def read_pack(data: bytes) -> tuple:
    """(header bytes, [Entry, ...]) of a Godot 4 pack, in the order of its directory."""
    magic, version, _major, _minor, _patch, _flags, base = struct.unpack_from("<4s5IQ", data, 0)
    if magic != b"GDPC" or version != 2:
        raise ValueError("Unknown Godot pack format %s %d" % (magic, version))
    count, = struct.unpack_from("<I", data, HEADER)
    at = HEADER + 4
    entries = []
    for _ in range(count):
        length, = struct.unpack_from("<I", data, at)
        path = data[at + 4:at + 4 + length].rstrip(b"\0").decode("utf-8")
        at += 4 + length
        offset, size = struct.unpack_from("<QQ", data, at)
        flags, = struct.unpack_from("<I", data, at + 32)
        if flags:
            raise ValueError("Encrypted files are not handled: " + path)
        at += 36
        entries.append(Entry(path, data[base + offset:base + offset + size], base + offset))
    return data[:HEADER], entries


def write_pack(header: bytes, entries: list) -> tuple:
    """(pack bytes, [(path, start, end), ...]): the directory first, then the files in order."""
    size = HEADER + 4
    names = []
    for entry in entries:
        name = entry.path.encode("utf-8")
        name += b"\0" * (-len(name) % 4)
        names.append(name)
        size += 4 + len(name) + 36
    base = size + (-size % ALIGN)
    directory = [header[:24], struct.pack("<Q", base), header[32:], struct.pack("<I", len(entries))]
    body, places, at = [], [], 0
    for entry, name in zip(entries, names):
        directory += [struct.pack("<I", len(name)), name, struct.pack("<QQ", at, len(entry.data)),
                      hashlib.md5(entry.data).digest(), struct.pack("<I", 0)]
        places.append((entry.path, base + at, base + at + len(entry.data)))
        padding = -len(entry.data) % ALIGN
        body += [entry.data, b"\0" * padding]
        at += len(entry.data) + padding
    head = b"".join(directory)
    return head + b"\0" * (base - len(head)) + b"".join(body), places


def sources(entries: list) -> dict:
    """Path in the pack -> the project file it was made from (an imported file's .import and a
    converted one's .remap say so), without "res://"."""
    owner = {}
    for entry in entries:
        stem, dot, kind = entry.path.rpartition(".")
        if dot and kind in ("import", "remap"):
            source = stem.removeprefix("res://")
            owner[entry.path] = source
            for path in re.findall(r'"(res://\.godot/[^"]+)"', entry.data.decode("utf-8")):
                owner[path] = source
    return {entry.path: owner.get(entry.path, entry.path.removeprefix("res://")) for entry in entries}


def without_skipped(entries: list) -> list:
    skip = set(read_list(SKIP_LIST))
    source = sources(entries)
    kept = [entry for entry in entries if source[entry.path] not in skip]
    gone = {source[entry.path] for entry in entries} & skip
    print("left out: %d of the %d files on the skip list, %.1f MB" % (
        len(gone), len(skip), (sum(len(e.data) for e in entries) - sum(len(e.data) for e in kept)) / 1048576))
    return kept


def _webp(data: bytes) -> bytes:
    """A .ctex whose pictures are lossless WebP, each encoded again with more effort."""
    from PIL import Image
    out, at = [data[:52]], 52
    count = struct.unpack_from("<I", data, 44)[0] + 1
    for _ in range(count):
        size, = struct.unpack_from("<I", data, at)
        old = data[at + 4:at + 4 + size]
        at += 4 + size
        if old[12:16] == b"VP8L":
            picture = Image.open(io.BytesIO(old))
            picture.load()
            buffer = io.BytesIO()
            picture.save(buffer, "WEBP", lossless=True, quality=90, method=5, exact=True)
            new = buffer.getvalue()
            again = Image.open(io.BytesIO(new))
            # The same pixels in the same format, or the old file.
            if len(new) < len(old) and new[12:16] == b"VP8L" and again.mode == picture.mode and again.tobytes() == picture.tobytes():
                old = new
        out += [struct.pack("<I", len(old)), old]
    if at != len(data):
        return data
    return b"".join(out)


def _tighter_pictures(entries: list) -> None:
    jobs = [e for e in entries if e.path.endswith(".ctex") and e.data[:4] == b"GST2" and struct.unpack_from("<I", e.data, 36)[0] == 2]
    with concurrent.futures.ProcessPoolExecutor() as pool:
        for entry, data in zip(jobs, pool.map(_webp, [e.data for e in jobs], chunksize=8)):
            entry.data = data


def _tighter_resources(entries: list) -> None:
    jobs = [e for e in entries if e.data[:4] in (b"RSCC", b"GDSC")]
    with tempfile.TemporaryDirectory() as folder:
        names = [os.path.join(folder, name) for name in ("jobs.json", "in.bin", "out.bin")]
        listed, at = [], 0
        with open(names[1], "wb") as f:
            for entry in jobs:
                listed.append([entry.data[:4].decode(), at, len(entry.data)])
                at += len(entry.data)
                f.write(entry.data)
        with open(names[0], "w", encoding="utf-8") as f:
            json.dump(listed, f)
        done = subprocess.run(["node", os.path.join(ROOT, "tools", "web_repack.mjs")] + names,
                              check=True, stdout=subprocess.PIPE, text=True)
        with open(names[2], "rb") as f:
            for entry, (size, name) in zip(jobs, json.loads(done.stdout)):
                entry.data = f.read(size)
                entry.raw = name or entry.raw


def slim(data: bytes) -> tuple:
    """(header, entries) of the export, without what nothing loads and packed tighter."""
    header, entries = read_pack(data)
    entries = without_skipped(entries)
    before = sum(len(e.data) for e in entries)
    _tighter_pictures(entries)
    _tighter_resources(entries)
    print("packed tighter: %.1f -> %.1f MB" % (before / 1048576, sum(len(e.data) for e in entries) / 1048576))
    return header, entries


def arrange(entries: list) -> list:
    """[(group, [Entry, ...]), ...]: the pack in the order it is downloaded.

    "start": the game, the village and the first field. "s3tc" and "etc2": the same textures
    for two kinds of graphics chip, a device takes one. "later": what single maps need, in the
    order of tools/web/pack_later.txt (MapFiles in the game; a file not on the list is simply
    in the start)."""
    order = {path: i for i, path in enumerate(read_list(LATER_LIST))}
    source = sources(entries)
    chips = {}
    for entry in entries:
        if entry.path.endswith(".import"):
            kinds = dict(re.findall(r'path\.(s3tc|etc2)="([^"]+)"', entry.data.decode("utf-8")))
            if len(kinds) == 2:
                chips.update({path: kind for kind, path in kinds.items()})
    groups = {"start": [], "s3tc": [], "etc2": [], "later": []}
    for entry in entries:
        small = entry.path.endswith((".import", ".remap"))  # the engine asks these whether a file exists
        group = chips.get(entry.path) or ("later" if source[entry.path] in order and not small else "start")
        groups[group].append(entry)
    groups["later"].sort(key=lambda entry: (order[source[entry.path]], entry.path))
    return list(groups.items())


def remember_old(pages_dir: str) -> None:
    """Writes tools/web/pack_old.json.gz from a published site whose pack is still in Godot's
    own order: which file lies where in its pieces. Players who have those pieces go on using
    them (pack_store.js, lend). A site packed by this module is left alone.

        python3 tools/web_pack.py docs/play      (package_web.py --pages does it by itself)"""
    page = os.path.join(pages_dir, "index.html")
    if not os.path.isfile(page):
        return
    with open(page, encoding="utf-8") as f:
        found = re.search(r"window\.TOON_PACK = ", text := f.read())
    pack = found and json.JSONDecoder().raw_decode(text[found.end():])[0]
    if not pack or "later" in pack:
        return
    data = []
    for name, _ in pack["pieces"]:
        with open(os.path.join(pages_dir, name), "rb") as f:
            data.append(f.read())
    data = b"".join(data)
    starts = [0]
    for _, size in pack["pieces"]:
        starts.append(starts[-1] + size)
    files = {}
    entries = read_pack(data)[1]
    sizes = [len(entry.data) for entry in entries]
    _tighter_resources([entry for entry in entries if entry.data[:4] == b"GDSC"])  # names their content
    for entry, size in zip(entries, sizes):
        piece = bisect.bisect_right(starts, entry.start) - 1
        if size and entry.start + size <= starts[piece + 1]:
            files[entry.path] = [piece, entry.start - starts[piece], size, entry.raw]
    with open(OLD_LIST, "wb") as f:
        f.write(gzip.compress(json.dumps({"id": pack["id"], "pieces": pack["pieces"], "files": files}, separators=(",", ":")).encode(), 9, mtime=0))
    print("old pieces of build %s noted: %d files" % (pack["id"], len(files)))


def old_pieces() -> list:
    """The pieces of the pack as it was in Godot's order (remember_old)."""
    if not os.path.isfile(OLD_LIST):
        return []
    with gzip.open(OLD_LIST) as f:
        return [piece[0] for piece in json.load(f)["pieces"]]


def old_files(entries: list) -> bytes:
    """For pack_store.js: the files of this pack that lie unchanged in old pieces."""
    if not os.path.isfile(OLD_LIST):
        return b""
    with gzip.open(OLD_LIST) as f:
        old = json.load(f)
    files = []
    for number, entry in enumerate(entries):
        place = old["files"].get(entry.path)
        if place and place[3] == entry.raw:
            files.append([number] + place[:3])
    print("unchanged in the old pieces: %d of %d files" % (len(files), len(entries)))
    return json.dumps({"pieces": old["pieces"], "files": files}, separators=(",", ":")).encode()


def build(data: bytes) -> tuple:
    """(pack bytes, [(start, end), ...] of its pieces, what pack_store.js has to know of them,
    its list of old files) from Godot's export."""
    header, entries = slim(data)
    groups = arrange(entries)
    source = sources(entries)
    ordered = [entry for _, group in groups for entry in group]
    pack, places = write_pack(header, ordered)
    cuts, of_group, files = [0, places[0][1]], {}, {}
    at = 0
    for group, members in groups:
        smallest, odds = (LATER_MIN, LATER_ODDS) if group == "later" else (PIECE_MIN, PIECE_ODDS)
        previous = None
        of_group[group] = len(cuts) - 1
        for path, start, _end in places[at:at + len(members)]:
            held = start - cuts[-1]
            if previous is not None and held >= smallest and (held >= PIECE_MAX or
                    int.from_bytes(hashlib.sha1(previous.encode("utf-8")).digest()[:4], "big") % odds == 0):
                cuts.append(start)
            previous = path
        at += len(members)
        if cuts[-1] != (places[at][1] if at < len(places) else len(pack)):
            cuts.append(places[at][1] if at < len(places) else len(pack))
    pieces = list(zip(cuts, cuts[1:]))
    for path, start, end in places[len(places) - len(groups[-1][1]):]:
        files[source[path]] = sorted(set(files.get(source[path], [])) | {
            i for i, (first, last) in enumerate(pieces) if first < end and last > start})
    info = {"later": of_group["later"], "files": files,
            "chips": {"s3tc": list(range(of_group["s3tc"], of_group["etc2"])), "etc2": list(range(of_group["etc2"], of_group["later"]))}}
    return pack, pieces, info, old_files(ordered)


if __name__ == "__main__":
    remember_old(sys.argv[1])
