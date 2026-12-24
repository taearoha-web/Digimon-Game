/** Two real games on the real room: the Worker + WorldRoom under `wrangler dev` (local, as
 * online_e2e.mjs) and two headless games (tests/tools/online_pair.gd) signed in to two fresh
 * accounts, playing through the same steps: meeting, chat, party, trade, shared monsters, a
 * duel, a dropped line and the return, the host leaving the field.
 *
 *   cd hosting/worker && npm install && GODOT=/path/to/godot node tests/online_pair.mjs
 *
 * GODOT is the Godot 4.3 binary, GAME another project folder than this one; needs node >= 22. */
import assert from 'node:assert/strict';
import {spawn, spawnSync} from 'node:child_process';
import {mkdtempSync, writeFileSync, readFileSync, mkdirSync, rmSync} from 'node:fs';
import {tmpdir} from 'node:os';
import {join, dirname, resolve} from 'node:path';
import {fileURLToPath} from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const workerDir = resolve(here, '..');
const project = process.env.GAME || resolve(workerDir, '..', '..');
const wrangler = join(workerDir, 'node_modules', '.bin', 'wrangler');
const godot = process.env.GODOT || 'godot';
const PORT = 8900 + Math.floor(Math.random() * 90);
const BASE = `http://127.0.0.1:${PORT}`;

const temp = mkdtempSync(join(tmpdir(), 'toon-online-pair-'));
const assets = join(temp, 'assets');
const steps = join(temp, 'steps');
mkdirSync(assets);
mkdirSync(steps);
writeFileSync(join(assets, 'index.html'), '<!doctype html><title>Toon Tale</title>');
const config = JSON.parse(readFileSync(join(workerDir, 'wrangler.example.jsonc'), 'utf8'));
config.main = join(workerDir, 'worker.mjs');
config.assets.directory = assets;
config.d1_databases[0].database_id = '00000000-0000-0000-0000-000000000000';
config.d1_databases[0].migrations_dir = resolve(workerDir, '..', 'accounts', 'drizzle');
delete config.$schema;
const configPath = join(temp, 'wrangler.json');
writeFileSync(configPath, JSON.stringify(config, null, 2));
const persist = join(temp, 'state');
const env = {...process.env, WRANGLER_SEND_METRICS: 'false', CI: '1'};
const running = [];

async function register(username) {
  const response = await fetch(`${BASE}/api/account/register`, {
    method: 'POST', headers: {'content-type': 'application/json', origin: BASE}, body: JSON.stringify({username, password: 'CuteDragonPass2026!'}),
  });
  assert.equal(response.status, 201, await response.clone().text());
  return response.headers.get('set-cookie').split(';')[0];
}

function game(role, cookie) {
  const child = spawn(godot, ['--headless', '--audio-driver', 'Dummy', '--path', project, 'res://tests/tools/online_pair.tscn', '--',
    `role=${role}`, `url=${BASE.replace('http', 'ws')}/api/online/ws`, `cookie=${cookie}`, `dir=${steps}`, ...process.argv.slice(2)],
  {env: {...process.env, XDG_DATA_HOME: join(temp, role)}});
  running.push(child);
  for (const out of [child.stdout, child.stderr]) out.on('data', d => process.stdout.write(d));
  return new Promise(done => child.on('exit', code => done(code)));
}

let failed = 1;
try {
  const migrate = spawnSync(wrangler, ['d1', 'migrations', 'apply', 'DB', '--local', '--config', configPath, '--persist-to', persist], {env, encoding: 'utf8', input: 'y\n'});
  assert.equal(migrate.status, 0, migrate.stdout + migrate.stderr);
  const dev = spawn(wrangler, ['dev', '--config', configPath, '--persist-to', persist, '--port', String(PORT), '--ip', '127.0.0.1', '--local', '--show-interactive-dev-session=false'], {env});
  running.push(dev);
  let log = '';
  dev.stdout.on('data', d => {log += d;});
  dev.stderr.on('data', d => {log += d;});
  const end = Date.now() + 90_000;
  for (;;) {
    try {if ((await fetch(`${BASE}/api/online/status`)).ok) break;} catch {}
    assert.ok(Date.now() < end, `wrangler dev did not start\n${log}`);
    await new Promise(r => setTimeout(r, 300));
  }
  const codes = await Promise.all([game('a', await register('pair_luna')), game('b', await register('pair_titan'))]);
  failed = codes.every(c => c === 0) ? 0 : 1;
  console.log(`online_pair: ${failed ? 'FAIL' : 'ok'} (${codes.join(', ')})`);
} finally {
  for (const p of running) if (p.exitCode === null) p.kill('SIGINT');
  await new Promise(r => setTimeout(r, 1500));
  rmSync(temp, {recursive: true, force: true});
}
process.exit(failed);
