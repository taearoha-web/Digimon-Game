/** Packs resources tighter without changing a byte of what the engine gets to see
 * (tools/web_pack.py calls it). Godot writes its compressed files with a quick setting and in
 * blocks of 4 KB; the engine reads any block size, so the same content is written again with
 * zstd's strongest level in blocks of 256 KB. Every result is unpacked again and compared.
 *
 *   node tools/web_repack.mjs jobs.json in.bin out.bin
 * jobs.json: [[kind, offset, bytes], ...] in in.bin; prints [[bytes, name of a script's
 * content], ...] of out.bin, in order.
 *   RSCC  a compressed resource (.scn, .res)       GDSC  compiled GDScript
 * (Uncompressed resources, RSRC, hold positions that count their first four letters, which a
 * compressed one leaves out: they cannot simply be packed.) */
import assert from 'node:assert/strict';
import crypto from 'node:crypto';
import fs from 'node:fs';
import os from 'node:os';
import {Worker, isMainThread, parentPort, workerData} from 'node:worker_threads';
import zlib from 'node:zlib';

const ZSTD = 2; // Compression::MODE_ZSTD
const BLOCK = Number(process.env.REPACK_BLOCK) || 262144;
const pack = data => zlib.zstdCompressSync(data, {params: {[zlib.constants.ZSTD_c_compressionLevel]: 22}});
const unpack = data => zlib.zstdDecompressSync(data);

// FileAccessCompressed: magic, mode, block size, total, the blocks' sizes, the blocks, magic.
// A total that is a whole number of blocks ends with an empty block, as the engine writes it.
function readBlocks(file) {
  assert.equal(file.readUInt32LE(4), ZSTD);
  const block = file.readUInt32LE(8), total = file.readUInt32LE(12), count = Math.floor(total / block) + 1, out = [];
  let at = 16 + count * 4;
  for (let i = 0; i < count; i++) {
    const size = file.readUInt32LE(16 + i * 4);
    if (i < count - 1 || total % block) out.push(unpack(file.subarray(at, at + size)));
    at += size;
  }
  const data = Buffer.concat(out);
  assert.equal(data.length, total);
  return data;
}
function writeBlocks(data) {
  // Small files get a block no larger than they need: it is the buffer the engine sets aside.
  let block = 4096;
  while (block < BLOCK && block <= data.length) block *= 2;
  const count = Math.floor(data.length / block) + 1, head = Buffer.alloc(16 + count * 4), blocks = [];
  head.write('RSCC', 0, 'latin1');
  head.writeUInt32LE(ZSTD, 4);
  head.writeUInt32LE(block, 8);
  head.writeUInt32LE(data.length, 12);
  for (let i = 0; i < count; i++) {
    blocks.push(pack(data.subarray(i * block, Math.min(data.length, (i + 1) * block))));
    head.writeUInt32LE(blocks[i].length, 16 + i * 4);
  }
  return Buffer.concat([head, ...blocks, Buffer.from('RSCC')]);
}
function repack(kind, file) {
  let out = file, name = '';
  if (kind === 'RSCC') {
    const data = readBlocks(file);
    out = writeBlocks(data);
    assert.ok(readBlocks(out).equals(data));
  } else if (kind === 'GDSC' && file.readUInt32LE(8)) {
    // GDScriptTokenizerBuffer: magic, version, size of the content, the content as one frame.
    // The head of the content is five numbers; Godot writes the first three and the fifth and
    // leaves in the fourth what was in its memory (the engine does not read it). Left so, each
    // export gave every script new bytes, and players all scripts to download again.
    const data = unpack(file.subarray(12));
    data.fill(0, 12, 16);
    name = crypto.createHash('sha1').update(data).digest('hex').slice(0, 16);
    assert.equal(data.length, file.readUInt32LE(8));
    out = Buffer.concat([file.subarray(0, 12), pack(data)]);
    assert.ok(unpack(out.subarray(12)).equals(data));
  }
  return [out.length < file.length || name ? out : file, name];
}

if (isMainThread) {
  const [jobsFile, inFile, outFile] = process.argv.slice(2);
  const jobs = JSON.parse(fs.readFileSync(jobsFile, 'utf8')), results = new Array(jobs.length);
  // The longest first, so that no worker is left with one at the end.
  const queue = jobs.map((_, i) => i).sort((a, b) => jobs[b][2] - jobs[a][2]);
  await Promise.all(Array.from({length: Number(process.env.JOBS) || os.availableParallelism()}, () => new Promise((resolve, reject) => {
    const worker = new Worker(new URL(import.meta.url), {workerData: inFile});
    const next = () => { if (queue.length) { const i = queue.shift(); worker.postMessage([i, ...jobs[i]]); } else { resolve(); worker.terminate(); } };
    worker.on('message', ([i, result]) => { results[i] = result; next(); });
    worker.on('error', reject);
    next();
  })));
  const out = fs.openSync(outFile, 'w');
  for (const [bytes] of results) fs.writeSync(out, bytes);
  fs.closeSync(out);
  console.log(JSON.stringify(results.map(([bytes, name]) => [bytes.length, name])));
} else {
  const fd = fs.openSync(workerData, 'r');
  parentPort.on('message', ([i, kind, offset, size]) => {
    const file = Buffer.alloc(size);
    fs.readSync(fd, file, 0, size, offset);
    parentPort.postMessage([i, repack(kind, file)]);
  });
}
