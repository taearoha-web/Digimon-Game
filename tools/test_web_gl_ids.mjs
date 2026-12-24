// The engine's JavaScript (tools/engine/web_nothreads_release.zip) keeps its tables of GL
// objects short however many objects a session makes and deletes (tools/engine/patches/
// emscripten/gl_ids.patch). Emscripten's own never shrink: at the game's 376 objects a frame
// they took 80 MB more a minute in WebKit until the phone closed the page.
// And it lets go of a program's shaders once it is linked (shader_sources.patch): the page and
// the driver kept the source text of every one, 75 MB after a short tour of the maps.
//   node tools/test_web_gl_ids.mjs [another template.zip]
import {readFileSync} from 'node:fs';
import {inflateRawSync} from 'node:zlib';
import {fileURLToPath} from 'node:url';

let checks = 0;
const ok = (value, what) => { if (!value) throw new Error('FAILED: ' + what); checks++; };
function entry(zip, name) { // one file of a zip, from its central directory
  const end = zip.lastIndexOf(Buffer.from('504b0506', 'hex'));
  for (let at = zip.readUInt32LE(end + 16), n = zip.readUInt16LE(end + 10); n--;) {
    const length = zip.readUInt16LE(at + 28), size = zip.readUInt32LE(at + 20), from = zip.readUInt32LE(at + 42);
    if (zip.toString('utf8', at + 46, at + 46 + length) === name) {
      const start = from + 30 + zip.readUInt16LE(from + 26) + zip.readUInt16LE(from + 28), body = zip.subarray(start, start + size);
      return (zip.readUInt16LE(at + 10) ? inflateRawSync(body) : body).toString('utf8');
    }
    at += 46 + length + zip.readUInt16LE(at + 30) + zip.readUInt16LE(at + 32);
  }
  throw new Error(name + ' is not in the template');
}
const js = entry(readFileSync(process.argv[2] || fileURLToPath(new URL('engine/web_nothreads_release.zip', import.meta.url))), 'godot.js');
const source = js.match(/getNewId:[\s\S]*?(?=,genObject:)/);
ok(source, 'getNewId is in the engine\'s JavaScript');
const kinds = ['buffers', 'vaos', 'syncs', 'framebuffers', 'textures', 'programs', 'shaders', 'renderbuffers', 'queries'];
const GL = new Function('kinds', `const GL = {counter: 1, ${source[0]}}; for (const k of kinds) GL[k] = []; return GL;`)(kinds);
for (const kind of kinds) {
  ok(!js.includes(`GL.${kind}[id]=null`), `deleting ${kind} gives the id back`);
}

// As in play: some objects stay, many live for a frame or three.
const live = new Map(kinds.map(kind => [kind, new Map()])), freedAt = new Map();
let made = 0;
function make(kind) {
  const id = GL.getNewId(GL[kind]), object = {};
  if (!(id > 0) || live.get(kind).has(id)) throw new Error(`FAILED: ${kind} ${id} is given out while in use`);
  const freed = freedAt.get(kind + id);
  if (freed !== undefined && freedAt.get(kind) - freed < 800) throw new Error(`FAILED: ${kind} ${id} is used again after ${freedAt.get(kind) - freed} others`);
  GL[kind][id] = object; live.get(kind).set(id, object); made++;
  return id;
}
function free(kind, id) {
  if (GL[kind][id] !== live.get(kind).get(id)) throw new Error(`FAILED: ${kind} ${id} is another object now`);
  GL.freeId(GL[kind], id); live.get(kind).delete(id);
  const n = (freedAt.get(kind) || 0) + 1; freedAt.set(kind, n); freedAt.set(kind + id, n);
}
for (const [kind, n] of [['buffers', 6972], ['vaos', 930], ['textures', 351], ['programs', 848], ['queries', 768]]) for (let i = 0; i < n; i++) make(kind);
const later = [];
for (let frame = 0; frame < 20000; frame++) {
  const now = [];
  for (const [kind, n] of [['buffers', 224], ['vaos', 127], ['syncs', 24], ['framebuffers', 1]]) for (let i = 0; i < n; i++) now.push([kind, make(kind)]);
  later.push(now);
  if (later.length > 3) for (const [kind, id] of later.shift()) free(kind, id);
}
ok(true, 'no id is given out twice, none is used again before 800 others were freed (1024 a batch, less one frame\'s)');
ok(made > 7.5e6, 'more than seven million objects were made');
for (const kind of kinds) ok(GL[kind].length < live.get(kind).size + 5000, `${kind}: ${GL[kind].length} places for ${live.get(kind).size} objects`);

// What the engine may do by mistake stays harmless, as with emscripten's own.
const before = GL.vaos.freed.length;
GL.freeId(GL.vaos, 0);
const twice = make('vaos'); free('vaos', twice); GL.freeId(GL.vaos, twice); GL.freeId(GL.vaos, 987654321);
ok(GL.vaos.freed.length === before + 1 && !GL.vaos.freed.includes(0), 'the id 0, an id freed twice and an unknown one are not given out again');
// Shaders: created, linked, let go of; the engine deletes them itself much later, or never.
const fn = name => { const m = js.match(new RegExp(`var ${name}=([\\s\\S]*?);var _`)); ok(m, name + ' is in the engine\'s JavaScript'); return m[1]; };
const gl = {made: 0, deleted: new Set(), sources: new Map(), errors: 0, linked: true,
  createShader() { this.made++; const shader = {}; this.sources.set(shader, 40000); return shader; },
  deleteShader(shader) { if (!this.sources.has(shader)) throw new TypeError('not a shader'); this.deleted.add(shader); },
  createProgram: () => ({shaders: []}),
  getAttachedShaders: program => program.shaders.slice(),
  detachShader(program, shader) { program.shaders = program.shaders.filter(s => s !== shader); if (this.deleted.has(shader)) this.errors++; },
  getProgramParameter(program, what) { return what === 0x8B82 ? this.linked : 7; }};
const heap = new Int32Array(4);
globalThis.GLctx = gl; // the engine's own name for it
GL.recordError = () => { gl.errors++; };
const api = new Function('GL', 'GLctx', 'HEAP32', `return {create: ${fn('_glCreateShader')}, remove: ${fn('_glDeleteShader')}, status: ${fn('_glGetProgramiv')}};`)(GL, gl, heap);
function program() { // as ShaderGLES3::_compile_specialization
  const id = GL.getNewId(GL.programs), shaders = [api.create(1), api.create(2)];
  GL.programs[id] = gl.createProgram(); GL.programs[id].shaders = shaders.map(s => GL.shaders[s]);
  return {id, shaders, held: () => shaders.filter(s => gl.sources.has(GL.shaders[s]) && !gl.deleted.has(GL.shaders[s])).length};
}
const one = program();
api.status(one.id, 0x8B86, 4);
ok(heap[1] === 7 && one.held() === 2 && GL.programs[one.id].shaders.length === 2, 'asking for anything else than the link lets go of nothing');
api.status(one.id, 0x8B82, 8);
ok(heap[2] === 1 && gl.deleted.size === 2 && GL.programs[one.id].shaders.length === 0, 'linked: both shaders are detached and deleted');
ok(one.shaders.every(s => GL.shaders[s]) && one.shaders.every(s => GL.getNewId(GL.shaders) !== s), 'their ids stay taken');
api.status(one.id, 0x8B82, 8);
ok(gl.deleted.size === 2 && gl.errors === 0, 'asking again changes nothing');
one.shaders.forEach(api.remove);
ok(gl.errors === 0 && gl.deleted.size === 2 && one.shaders.every(s => GL.shaders[s] === null), 'the engine deletes them itself later: no error, the ids are free');
gl.linked = false;
const bad = program();
api.status(bad.id, 0x8B82, 8);
ok(heap[2] === 0 && bad.held() === 2, 'not linked: nothing is let go of, the engine deletes them itself');
bad.shaders.forEach(api.remove);
ok(gl.deleted.size === 4 && gl.errors === 0, 'as it always did');
gl.linked = true;
for (let i = 0; i < 3000; i++) { const p = program(); api.status(p.id, 0x8B82, 8); if (i % 3 === 0) p.shaders.forEach(api.remove); }
ok(gl.made === gl.deleted.size && gl.errors === 0, 'three thousand programs hold the source of no shader');
console.log(`Web GL ids and shaders: ${checks} checks passed (${(made / 1e6).toFixed(1)} million objects, ${GL.buffers.length} places for buffers)`);
