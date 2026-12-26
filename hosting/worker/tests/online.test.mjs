/** Online play server (docs/ONLINE_PROTOCOL.md): the room logic with fake sockets, the
 * Durable Object wrapper with a fake hibernation context, and the Worker's /api/online
 * routes with the real account code on SQLite. Run: node hosting/worker/tests/online.test.mjs */
import test from 'node:test';
import assert from 'node:assert/strict';
import {Room, CLOSE_ELSEWHERE, CLOSE_IDLE, PARTY_GRACE_MS, INSTANCED_ZONES, PET_SKILLS, PET_ACTS_PER_SECOND, PETS,
  ANNOUNCE_KINDS, ANNOUNCE_ZONES, ANNOUNCE_STARS, ANNOUNCE_CLASSES, ANNOUNCE_PER_MINUTE, ANNOUNCE_GAP_MS, ANNOUNCE_RARE_GAP_MS,
  BOSS_GAP_MS, BOSS_KEEP_MS, AI_STALL_KEEP_MS, MAZE_CREDIT_GAP_MS, MAZE_REKILL_MS, MAZE_HITS_PER_SECOND, MAZE_OPEN_MS, START_UNIX, mazeWeek, DEAL_KEEP_MS,
  FRIENDS_MAX, FRIEND_ASKS_MAX, FRIEND_ASK_KEEP_MS, FRIEND_ASKS_PER_HOUR} from '../online/room.mjs';
import {readFileSync} from 'node:fs';
import {WorldRoom, fitAttachment} from '../online/world_room.mjs';
import worker from '../worker.mjs';
import {handleAccountRequest} from '../../accounts/server/accounts.js';
import {D1Sqlite} from '../../accounts/tests/d1-sqlite.mjs';

// ------------------------------------------------------------------ harness

function fakeSocket() {
  return {
    sent: [], closed: null,
    send(text) {if (this.closed) throw new Error('closed'); this.sent.push(JSON.parse(text));},
    close(code, reason) {this.closed = {code, reason};},
  };
}

function world() {
  const clock = {t: 1_000_000};
  const room = new Room({now: () => clock.t});
  let n = 0;
  function connect(id, user = `user_${id}`) {
    const socket = fakeSocket();
    const key = `k${++n}`;
    room.connect(key, socket, {id, user});
    const client = {
      id, user, key, socket,
      /** Sends a frame; the clock moves 40 ms so normal tests stay under the rate limit. */
      send(obj) {clock.t += 40; room.message(key, typeof obj === 'string' ? obj : JSON.stringify(obj));},
      hello(extra = {}) {
        client.send({t: 'hello', w: START_UNIX, name: `Hero ${id}`, cls: 'mage', level: 10, stars: 0, look: {class: 'mage'}, zone: 'meadow', pos: [1, 0, 2], yaw: 0, hp: 100, max_hp: 100, mount: '', ...extra});
        return client;
      },
      frames(type) {return socket.sent.filter(f => !type || f.t === type);},
      last(type) {return client.frames(type).at(-1);},
      clear() {socket.sent.length = 0;},
      zone(zone) {client.send({t: 'state', pos: [0, 0, 0], yaw: 0, anim: 'idle', hp: 100, max_hp: 100, zone, mount: ''});},
      close() {room.close(key);},
    };
    return client;
  }
  return {room, clock, connect};
}

function clearAll(...clients) {for (const c of clients) c.clear();}

/** Lets `ms` go by with every client still talking (a socket silent for 30 s is dropped). */
function pass(clock, ms, ...clients) {
  for (let left = ms; left > 0; left -= 10_000) {
    clock.t += Math.min(left, 10_000);
    for (const c of clients) c.send({t: 'ent_hit', zone: '-'});
  }
}

/** a invites b, b accepts. */
function partyUp(a, b) {
  a.send({t: 'party_invite', to: b.id});
  b.send({t: 'party_answer', from: a.id, ok: true});
}

// ------------------------------------------------------------------ room

test('welcome, join on hello, who, leave on close', () => {
  const {connect} = world();
  const a = connect('1');
  assert.deepEqual(a.last('welcome'), {t: 'welcome', you: {id: '1', user: 'user_1'}, players: [], party: null});
  a.hello();
  const b = connect('2');
  const welcome = b.last('welcome');
  assert.equal(welcome.players.length, 1);
  assert.equal(welcome.players[0].id, '1');
  assert.equal(welcome.players[0].user, 'user_1');
  assert.equal(welcome.players[0].name, 'Hero 1');
  assert.deepEqual(welcome.players[0].pos, [1, 0, 2]);
  assert.equal(welcome.players[0].party, null);
  b.hello({name: 'ชื่อยาวมากเกินสิบหกตัวอักษรแน่นอน', user: 'spoof', id: '99'});
  const join = a.last('join');
  assert.equal(join.player.id, '2');
  assert.equal(join.player.user, 'user_2');
  assert.equal([...join.player.name].length, 16);
  assert.equal(b.frames('join').length, 0, 'no join echo to yourself');
  b.send({t: 'who'});
  assert.deepEqual(b.last('players').players.map(p => p.id), ['1']);
  // A frame before hello other than who is ignored.
  const c = connect('3');
  c.send({t: 'chat', ch: 'world', text: 'hi'});
  assert.equal(a.frames('chat').length, 0);
  b.close();
  assert.deepEqual(a.last('leave'), {t: 'leave', id: '2'});
  c.close();
  assert.equal(a.frames('leave').length, 1, 'a socket that never said hello leaves quietly');
});

test('state and look go to everyone else (clients filter by zone)', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello({zone: 'forest'});
  clearAll(a, b);
  a.send({t: 'state', pos: [5, 0, 6], yaw: 1.5, anim: 'run', hp: 90, max_hp: 100, zone: 'meadow', mount: 'horse', id: 'spoof'});
  assert.deepEqual(b.last('state'), {t: 'state', id: '1', pos: [5, 0, 6], yaw: 1.5, anim: 'run', hp: 90, max_hp: 100, zone: 'meadow', mount: 'horse'});
  assert.equal(a.frames('state').length, 0);
  a.send({t: 'look', look: {class: 'mage', wings: 3}, level: 11, stars: 2});
  assert.deepEqual(b.last('look'), {t: 'look', id: '1', look: {class: 'mage', wings: 3}, level: 11, stars: 2, pet: ''});
  b.send({t: 'who'});
  const me = b.last('players').players[0];
  assert.deepEqual(me.pos, [5, 0, 6]);
  assert.equal(me.level, 11);
  assert.equal(me.look.wings, 3);
});

test('the pet a player shows: hello and look carry it, only the three pets pass, a look without one keeps it', () => {
  const {connect} = world();
  const a = connect('1').hello({pet: 'fire'});
  const b = connect('2').hello({pet: 'dragon'});
  b.send({t: 'who'});
  assert.equal(b.last('players').players.find(p => p.id === '1').pet, 'fire', 'the hello carries the pet');
  assert.equal(a.last('join').player.pet, '', 'an unknown pet is dropped');
  clearAll(a, b);
  a.send({t: 'look', look: {class: 'mage'}, level: 12, stars: 0, pet: 'water'});
  assert.equal(b.last('look').pet, 'water');
  a.send({t: 'look', look: {class: 'mage'}, level: 13, stars: 0});
  assert.equal(b.last('look').pet, 'water', 'a look without a pet keeps the one shown');
  for (const bad of [5, ['fire'], {id: 'fire'}, 'x'.repeat(40), null]) {
    a.send({t: 'look', look: {class: 'mage'}, level: 13, stars: 0, pet: bad});
    assert.equal(b.last('look').pet, '', `a malformed pet (${JSON.stringify(bad)}) shows none`);
  }
  a.send({t: 'look', look: {class: 'mage'}, level: 13, stars: 0, pet: 'earth'});
  b.send({t: 'who'});
  assert.equal(b.last('players').players.find(p => p.id === '1').pet, 'earth', 'who lists the pet');
});

test('chat: world to all, party to members, whisper to sender and target, trimmed, spoofed from ignored', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  const c = connect('3').hello();
  clearAll(a, b, c);
  a.send({t: 'chat', ch: 'world', text: '  สวัสดี '.padEnd(300, 'x'), from: '3', user: 'evil', name: 'evil'});
  for (const x of [a, b, c]) {
    const line = x.last('chat');
    assert.equal(line.from, '1');
    assert.equal(line.user, 'user_1');
    assert.equal(line.name, 'Hero 1');
    assert.equal(line.ch, 'world');
    assert.equal([...line.text].length, 120);
    assert.ok(line.text.startsWith('สวัสดี'));
  }
  clearAll(a, b, c);
  a.send({t: 'chat', ch: 'whisper', to: '2', text: 'psst'});
  assert.deepEqual(b.last('chat'), {t: 'chat', ch: 'whisper', from: '1', user: 'user_1', name: 'Hero 1', text: 'psst', to: '2'});
  assert.equal(a.last('chat').text, 'psst');
  assert.equal(c.frames('chat').length, 0);
  a.send({t: 'chat', ch: 'whisper', to: '42', text: 'hello?'});
  assert.equal(a.last('error').code, 'not_online');
  a.send({t: 'chat', ch: 'party', text: 'anyone'});
  assert.equal(a.last('error').code, 'no_party');
  partyUp(a, b);
  clearAll(a, b, c);
  b.send({t: 'chat', ch: 'party', text: 'ไปกัน'});
  assert.equal(a.last('chat').ch, 'party');
  assert.equal(b.last('chat').text, 'ไปกัน');
  assert.equal(c.frames('chat').length, 0);
  a.send({t: 'chat', ch: 'world', text: '   '});
  assert.equal(b.frames('chat').length, 1, 'empty lines are dropped');
});

test('party: invite, answer, max 5, leader-only kick, leader handover, dissolve', () => {
  const {room, clock, connect} = world();
  const [a, b, c, d, e, f] = ['1', '2', '3', '4', '5', '6'].map(id => connect(id).hello());
  a.send({t: 'party_invite', to: '2'});
  assert.deepEqual(b.last('party_invite'), {t: 'party_invite', from: '1', name: 'Hero 1'});
  b.send({t: 'party_answer', from: '3', ok: true});
  assert.equal(b.last('error').code, 'no_invite', 'cannot accept an invite nobody sent');
  b.send({t: 'party_answer', from: '1', ok: true});
  const party = a.last('party').party;
  assert.equal(party.leader, '1');
  assert.deepEqual(party.members, ['1', '2']);
  assert.deepEqual(b.last('party').party, party);
  assert.deepEqual(a.last('party_answer'), {t: 'party_answer', from: '2', ok: true});
  // A refused invite.
  a.send({t: 'party_invite', to: '3'});
  c.send({t: 'party_answer', from: '1', ok: false});
  assert.deepEqual(a.last('party_answer'), {t: 'party_answer', from: '3', ok: false});
  assert.equal(c.frames('party').length, 0);
  // Any member may invite; the party fills at 5.
  b.send({t: 'party_invite', to: '3'});
  c.send({t: 'party_answer', from: '2', ok: true});
  partyUp(a, d);
  partyUp(a, e);
  assert.deepEqual(a.last('party').party.members, ['1', '2', '3', '4', '5']);
  a.send({t: 'party_invite', to: '6'});
  assert.equal(a.last('error').code, 'party_full');
  // Leader only kick.
  b.send({t: 'party_kick', who: '3'});
  assert.equal(b.last('error').code, 'not_leader');
  a.send({t: 'party_kick', who: '3'});
  assert.deepEqual(c.last('party'), {t: 'party', party: null});
  assert.deepEqual(a.last('party').party.members, ['1', '2', '4', '5']);
  // The party field of the player list follows.
  f.send({t: 'who'});
  const list = Object.fromEntries(f.last('players').players.map(p => [p.id, p.party]));
  assert.equal(list['1'], party.id);
  assert.equal(list['3'], null);
  // The leader leaves: the next member leads.
  a.send({t: 'party_leave'});
  assert.deepEqual(a.last('party'), {t: 'party', party: null});
  assert.equal(b.last('party').party.leader, '2');
  assert.deepEqual(b.last('party').party.members, ['2', '4', '5']);
  // The leader drops: handover again, but it keeps its place (away) for the grace.
  b.close();
  assert.equal(d.last('party').party.leader, '4');
  assert.deepEqual(d.last('party').party.away, ['2']);
  assert.deepEqual(d.last('party').party.members, ['2', '4', '5']);
  e.send({t: 'party_leave'});
  assert.deepEqual(d.last('party').party.members, ['2', '4'], 'an away member still counts');
  // Back within the grace: in the party again, without a new invite.
  const b2 = connect('2').hello();
  assert.deepEqual(b2.last('welcome').party.members, ['2', '4']);
  assert.deepEqual(d.last('party').party.away, [], 'everyone is back');
  assert.equal(b2.last('party').party.leader, '4', 'the lead stays where it went');
  // Gone past the grace: out of the party, and a party of one ends.
  b2.close();
  clock.t += PARTY_GRACE_MS + 1000;
  d.send({t: 'who'});   // d's own traffic keeps it online and runs the room's tick
  assert.deepEqual(d.last('party'), {t: 'party', party: null}, 'a party of one ends');
  // Someone in a party cannot be invited into another (fresh players: the 15 minutes
  // above left everyone else idle and dropped).
  const [g, h, k] = ['7', '8', '9'].map(id => connect(id).hello());
  partyUp(g, h);
  k.send({t: 'party_invite', to: '8'});
  assert.equal(k.last('error').code, 'in_party');
  k.send({t: 'party_invite', to: '9'});
  assert.equal(k.last('error').code, 'self');
});

test('instanced zones: host per (party, zone), leader when present, else first arrival; re-elected on zone change and drop', () => {
  const {connect} = world();
  const a = connect('1').hello({zone: 'tower'});               // leader
  const b = connect('2').hello({zone: 'tower'});
  const c = connect('3').hello({zone: 'arena'});
  const x = connect('9').hello({zone: 'tower'});                // not in the party
  assert.deepEqual(a.frames('host'), [{t: 'host', zone: 'tower', id: null}], 'no party in an instanced zone: nobody shares');
  partyUp(a, b);
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'tower', id: '1'});
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'tower', id: '1'});
  partyUp(a, c);
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'arena', id: null}, 'alone in its zone: nobody shares');
  assert.deepEqual(x.frames('host'), [{t: 'host', zone: 'tower', id: null}], 'an outsider in an instanced zone is never served');
  // c joins the tower: the leader still hosts it.
  clearAll(a, b, c);
  c.zone('tower');
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'tower', id: '1'});
  assert.equal(a.frames('host').length, 0, 'unchanged host: no frame');
  // The leader goes to the arena: b arrived before c, so b hosts the tower; the leader is alone.
  clearAll(a, b, c);
  a.zone('arena');
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'tower', id: '2'});
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'tower', id: '2'});
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'arena', id: null});
  // c follows the leader: the leader hosts the arena, b is alone in the tower.
  clearAll(a, b, c);
  c.zone('arena');
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'arena', id: '1'});
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'arena', id: '1'});
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'tower', id: null});
  // b comes to the arena as well, then the leader drops: b (joined the party before c) leads and hosts.
  b.zone('arena');
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'arena', id: '1'});
  clearAll(a, b, c);
  a.close();
  assert.equal(b.last('party').party.leader, '2', 'b joined before c, so b leads');
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'arena', id: '2'});
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'arena', id: '2'});
  // b leaves the party: c is the only member left in the arena, the host clears for both.
  clearAll(b, c);
  b.send({t: 'party_leave'});
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'arena', id: null});
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'arena', id: null});
  assert.equal(x.frames('host').length, 1);
});

test('instanced zones: a non-leader first arrival keeps hosting until the leader comes', () => {
  const {connect} = world();
  const a = connect('1').hello({zone: 'pvp'});
  const b = connect('2').hello({zone: 'guildwar'});
  const c = connect('3').hello({zone: 'arena'});
  partyUp(a, b);
  partyUp(a, c);
  c.zone('guildwar');                     // b arrived first
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'guildwar', id: '2'});
  a.zone('guildwar');                     // the leader arrives and takes over
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'guildwar', id: '1'});
  b.close();                              // host unchanged when a non-host drops
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'guildwar', id: '1'});
});

test('open zones: one host for everyone in the zone, party or not; first arrival; re-elected on zone change and drop', () => {
  assert.deepEqual([...INSTANCED_ZONES].sort(), ['arena', 'guildwar', 'pvp', 'raid', 'tower']);
  const {connect} = world();
  const a = connect('1').hello();                    // meadow, first
  assert.deepEqual(a.frames('host'), [{t: 'host', zone: 'meadow', id: null}], 'alone: play alone');
  const b = connect('2').hello();                    // meadow, no party
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'meadow', id: '1'});
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'meadow', id: '1'});
  const c = connect('3').hello({zone: 'forest'});
  assert.deepEqual(c.frames('host'), [{t: 'host', zone: 'forest', id: null}]);
  // A party arriving later does not take the zone over, even with its leader there.
  const d = connect('4').hello();
  assert.deepEqual(d.last('host'), {t: 'host', zone: 'meadow', id: '1'});
  clearAll(a, b, c, d);
  partyUp(d, b);
  assert.equal(a.frames('host').length + b.frames('host').length + d.frames('host').length, 0, 'a party changes nothing in an open zone');
  // The host walks to the forest: b (next arrival) hosts the meadow; c (there first) hosts the forest.
  a.zone('forest');
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'meadow', id: '2'});
  assert.deepEqual(d.last('host'), {t: 'host', zone: 'meadow', id: '2'});
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'forest', id: '3'});
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'forest', id: '3'});
  // Back to the meadow: a is now the latest arrival there.
  clearAll(a, b, c, d);
  a.zone('meadow');
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'meadow', id: '2'});
  assert.equal(b.frames('host').length + d.frames('host').length, 0, 'unchanged host: no frame');
  assert.deepEqual(c.last('host'), {t: 'host', zone: 'forest', id: null});
  // The host drops: the next arrival takes over.
  clearAll(a, b, c, d);
  b.close();
  assert.deepEqual(d.last('host'), {t: 'host', zone: 'meadow', id: '4'});
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'meadow', id: '4'});
  d.close();
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'meadow', id: null}, 'alone again');
  // An instanced zone next door is not part of the open zone.
  c.zone('tower');
  a.zone('tower');
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'tower', id: null});
});

test('instanced zones: ent_snap / ent_event go from the host to the party in that zone only; ent_hit to the host', () => {
  const {connect} = world();
  const a = connect('1').hello({zone: 'tower'});               // leader, host of the tower
  const b = connect('2').hello({zone: 'tower'});
  const c = connect('3').hello({zone: 'arena'});
  const x = connect('9').hello({zone: 'tower'});                // outsider in the tower
  partyUp(a, b);
  partyUp(a, c);
  clearAll(a, b, c, x);
  const snap = {t: 'ent_snap', zone: 'tower', ents: [[1, 2.5, 3.5, 0, 50, 100, 0]]};
  a.send({...snap, from: '9', user: 'admin'});
  assert.deepEqual(b.last('ent_snap'), {...snap, from: '1'}, 'from is the sender, a spoofed user is dropped');
  assert.equal(c.frames('ent_snap').length, 0, 'another zone');
  assert.equal(x.frames('ent_snap').length, 0, 'not in the party');
  assert.equal(a.frames('ent_snap').length, 0, 'no echo');
  a.send({t: 'ent_event', zone: 'tower', eid: 1, ev: 'dead', data: {killer: '2', share: {'2': 50}}});
  assert.deepEqual(b.last('ent_event'), {t: 'ent_event', zone: 'tower', eid: 1, ev: 'dead', data: {killer: '2', share: {'2': 50}}, from: '1'});
  assert.equal(x.frames('ent_event').length, 0);
  // A member that is not the host cannot snap; a wrong zone is dropped.
  b.send({t: 'ent_snap', zone: 'tower', ents: []});
  a.send({t: 'ent_snap', zone: 'arena', ents: []});
  assert.equal(a.frames('ent_snap').length, 0);
  assert.equal(c.frames('ent_snap').length, 0);
  assert.equal(b.frames('ent_snap').length, 1);
  // Hits go to the host only.
  b.send({t: 'ent_hit', zone: 'tower', eid: 1, dmg: 120, crit: true, from: '3'});
  assert.deepEqual(a.last('ent_hit'), {t: 'ent_hit', zone: 'tower', eid: 1, dmg: 120, crit: true, from: '2'});
  assert.equal(x.frames('ent_hit').length + c.frames('ent_hit').length, 0);
  // An outsider's hits and snaps go nowhere.
  x.send({t: 'ent_hit', zone: 'tower', eid: 1, dmg: 1, crit: false});
  x.send({t: 'ent_snap', zone: 'tower', ents: []});
  assert.equal(a.frames('ent_hit').length, 1);
  assert.equal(b.frames('ent_snap').length, 1);
  // Alone in a zone: no host, nothing relayed.
  c.send({t: 'ent_snap', zone: 'arena', ents: []});
  c.send({t: 'ent_hit', zone: 'arena', eid: 1, dmg: 1, crit: false});
  assert.equal(a.frames('ent_snap').length + b.frames('ent_snap').length, 1);
});

test('open zones: ent_* and wp_* go from the zone host to everyone in the zone, never to other zones; ent_hit to the host', () => {
  const {connect} = world();
  const a = connect('1').hello();                    // meadow host
  const b = connect('2').hello();                    // meadow, no party
  const c = connect('3').hello();                    // meadow, in a party with d
  const d = connect('4').hello({zone: 'forest'});
  const e = connect('5').hello({zone: 'tower'});
  partyUp(c, d);
  clearAll(a, b, c, d, e);
  const snap = {t: 'ent_snap', zone: 'meadow', ents: [[7, 1, 2, 0, 80, 100, 0]]};
  a.send(snap);
  for (const x of [b, c]) assert.deepEqual(x.last('ent_snap'), {...snap, from: '1'});
  assert.equal(a.frames('ent_snap').length + d.frames('ent_snap').length + e.frames('ent_snap').length, 0, 'no echo, no other zone');
  a.send({t: 'ent_event', zone: 'meadow', eid: 7, ev: 'dead', data: {killer: '2', share: {'2': 80}}});
  assert.equal(b.last('ent_event').from, '1');
  assert.equal(c.last('ent_event').ev, 'dead');
  assert.equal(d.frames('ent_event').length, 0);
  // AI world players: the same route.
  const ps = {t: 'wp_snap', zone: 'meadow', ps: [[3, 10.5, -4, 1.2, 'run', 1]]};
  a.send({...ps, user: 'spoof', from: '2'});
  assert.deepEqual(b.last('wp_snap'), {...ps, from: '1'});
  assert.deepEqual(c.last('wp_snap'), {...ps, from: '1'});
  a.send({t: 'wp_event', zone: 'meadow', index: 3, ev: 'skill', data: {id: 'fireball', eid: 7}});
  assert.deepEqual(b.last('wp_event'), {t: 'wp_event', zone: 'meadow', index: 3, ev: 'skill', data: {id: 'fireball', eid: 7}, from: '1'});
  assert.equal(d.frames('wp_snap').length + d.frames('wp_event').length + e.frames('wp_snap').length, 0);
  // Not the host, or a zone that is not the sender's: dropped.
  b.send({t: 'ent_snap', zone: 'meadow', ents: []});
  b.send({t: 'wp_snap', zone: 'meadow', ps: []});
  b.send({t: 'wp_event', zone: 'meadow', index: 1, ev: 'leave', data: {}});
  a.send({t: 'ent_snap', zone: 'forest', ents: []});
  a.send({t: 'wp_snap', zone: 'forest', ps: []});
  d.send({t: 'ent_snap', zone: 'forest', ents: []});          // alone in the forest
  assert.equal(c.frames('ent_snap').length, 1);
  assert.equal(c.frames('wp_snap').length, 1);
  assert.equal(c.frames('wp_event').length, 1);
  assert.equal(a.frames('ent_snap').length + d.frames('ent_snap').length + d.frames('wp_snap').length, 0);
  // Hits from anyone the host serves go to the host only.
  b.send({t: 'ent_hit', zone: 'meadow', eid: 7, dmg: 40, crit: false});
  c.send({t: 'ent_hit', zone: 'meadow', eid: 7, dmg: 60, crit: true, skill: 'slash'});
  assert.deepEqual(a.frames('ent_hit'), [
    {t: 'ent_hit', zone: 'meadow', eid: 7, dmg: 40, crit: false, from: '2'},
    {t: 'ent_hit', zone: 'meadow', eid: 7, dmg: 60, crit: true, skill: 'slash', from: '3'},
  ]);
  assert.equal(b.frames('ent_hit').length + c.frames('ent_hit').length + d.frames('ent_hit').length, 0);
  a.send({t: 'ent_hit', zone: 'meadow', eid: 7, dmg: 1, crit: false});   // the host itself
  b.send({t: 'ent_hit', zone: 'forest', eid: 7, dmg: 1, crit: false});   // not b's zone
  d.send({t: 'ent_hit', zone: 'forest', eid: 7, dmg: 1, crit: false});   // nobody hosts the forest
  assert.equal(a.frames('ent_hit').length, 2);
  // d walks into the meadow: served from now on.
  d.zone('meadow');
  assert.deepEqual(d.last('host'), {t: 'host', zone: 'meadow', id: '1'});
  a.send(snap);
  assert.equal(d.last('ent_snap').from, '1');
  assert.equal(e.frames('ent_snap').length, 0);
});

test('world host: the player online the longest; whost on connect and on change; ai_chat only from it, capped', () => {
  const {clock, connect} = world();
  const a = connect('1');
  assert.deepEqual(a.socket.sent.map(f => f.t), ['welcome', 'friends', 'whost'], 'whost right after welcome and the friends');
  assert.deepEqual(a.last('whost'), {t: 'whost', id: null}, 'nobody has said hello yet');
  a.hello();
  assert.deepEqual(a.last('whost'), {t: 'whost', id: '1'});
  const b = connect('2');
  assert.deepEqual(b.socket.sent.map(f => f.t), ['welcome', 'friends', 'whost']);
  assert.deepEqual(b.last('whost'), {t: 'whost', id: '1'});
  b.hello();
  const c = connect('3').hello({zone: 'forest'});
  assert.deepEqual(c.last('whost'), {t: 'whost', id: '1'});
  assert.equal(a.frames('whost').length + b.frames('whost').length, 3, 'no change: no frame');
  // ai_chat from the world host goes to everyone else, whatever the zone.
  clearAll(a, b, c);
  const lines = [{ch: 'world', speaker: 'Mira', text: 'ขาย ดาบ +7 ถูกๆ', color: '#ffcc00', index: 12}];
  a.send({t: 'ai_chat', lines, from: '3', user: 'spoof'});
  assert.deepEqual(b.last('ai_chat'), {t: 'ai_chat', lines, from: '1'});
  assert.deepEqual(c.last('ai_chat'), {t: 'ai_chat', lines, from: '1'});
  assert.equal(a.frames('ai_chat').length, 0, 'no echo');
  // Anyone else's ai_chat is dropped.
  b.send({t: 'ai_chat', lines});
  c.send({t: 'ai_chat', lines});
  assert.equal(a.frames('ai_chat').length, 0);
  assert.equal(b.frames('ai_chat').length, 1);
  assert.equal(c.frames('ai_chat').length, 1);
  // Caps: 8 lines a frame, text 200, speaker 24; bad lines are left out; nothing left: dropped.
  const many = Array.from({length: 12}, (_, i) => ({ch: 'world', speaker: 'ส'.repeat(40), text: `${i} ` + 'y'.repeat(300), color: [1, 0.5, 0], index: i}));
  many[1] = {ch: 'guild', speaker: 'x', text: 'guild talk'};
  many[2] = {speaker: 'x', text: '   '};
  many[3] = 'just a string';
  many[4] = {speaker: 'NoCh', text: 'ch defaults to world', color: {r: 1}, index: -1};
  a.send({t: 'ai_chat', lines: many});
  const out = b.last('ai_chat').lines;
  assert.equal(out.length, 5, 'only the first 8 lines are read, the 3 bad ones left out');
  assert.deepEqual(out.map(l => l.text.split(' ')[0]), ['0', 'ch', '5', '6', '7']);
  assert.equal([...out[0].text].length, 200);
  assert.equal([...out[0].speaker].length, 24);
  assert.deepEqual(out[0].color, [1, 0.5, 0]);
  assert.equal(out[0].index, 0);
  assert.deepEqual(out[1], {ch: 'world', speaker: 'NoCh', text: 'ch defaults to world'});
  b.clear();
  a.send({t: 'ai_chat', lines: [{ch: 'party', text: 'x'}, {text: ''}]});
  a.send({t: 'ai_chat', lines: 'hello'});
  a.send({t: 'ai_chat'});
  assert.equal(b.frames('ai_chat').length, 0);
  // A second socket of the world host keeps it world host.
  clearAll(a, b, c);
  const a2 = connect('1');
  assert.deepEqual(a2.socket.sent.map(f => f.t), ['welcome', 'friends', 'whost', 'host']);
  assert.deepEqual(a2.last('whost'), {t: 'whost', id: '1'});
  assert.equal(b.frames('whost').length + c.frames('whost').length, 0);
  // The world host drops: the next longest online takes over, everyone is told.
  a2.close();
  assert.deepEqual(b.last('whost'), {t: 'whost', id: '2'});
  assert.deepEqual(c.last('whost'), {t: 'whost', id: '2'});
  b.send({t: 'ai_chat', lines});
  assert.equal(c.last('ai_chat').from, '2');
  // A newcomer does not take it over; an idle drop hands it on.
  const d = connect('4').hello();
  assert.deepEqual(d.last('whost'), {t: 'whost', id: '2'});
  clock.t += 20_000;
  c.send({t: 'state', zone: 'forest'});
  d.send({t: 'state', zone: 'meadow'});
  clock.t += 15_000;
  c.send({t: 'state', zone: 'forest'});             // runs the tick: b is silent for 35 s
  assert.deepEqual(b.socket.closed, {code: CLOSE_IDLE, reason: 'idle'});
  assert.deepEqual(c.last('whost'), {t: 'whost', id: '3'});
  assert.deepEqual(d.last('whost'), {t: 'whost', id: '3'});
});

test('export / restore rebuilds zone hosts from the players\' zones and the world host', () => {
  const {room, clock, connect} = world();
  const c = connect('3').hello();                    // first in the meadow, world host
  const a = connect('1').hello();
  const b = connect('2').hello();
  const d = connect('4').hello({zone: 'tower'});
  assert.deepEqual(b.last('host'), {t: 'host', zone: 'meadow', id: '3'});
  assert.deepEqual(b.last('whost'), {t: 'whost', id: '3'});
  room.takeDirty();
  const records = [a, b, d].map(x => JSON.parse(JSON.stringify(room.exportSession(x.key))));
  assert.equal(records[0].wh, '3');
  assert.ok(records[0].on > 0);
  // c's socket did not survive the sleep.
  const fresh = new Room({now: () => clock.t});
  const sockets = [fakeSocket(), fakeSocket(), fakeSocket()];
  [a, b, d].forEach((x, i) => fresh.restore(x.key, sockets[i], records[i]));
  fresh.finishRestore();
  const [sa, sb, sd] = sockets;
  assert.deepEqual(sa.sent, [{t: 'host', zone: 'meadow', id: '1'}, {t: 'whost', id: '1'}]);
  assert.deepEqual(sb.sent, [{t: 'host', zone: 'meadow', id: '1'}, {t: 'whost', id: '1'}]);
  assert.deepEqual(sd.sent, [{t: 'whost', id: '1'}], 'its tower host did not change');
  clock.t += 40;
  fresh.message(a.key, JSON.stringify({t: 'wp_snap', zone: 'meadow', ps: []}));
  assert.deepEqual(sb.sent.at(-1), {t: 'wp_snap', zone: 'meadow', ps: [], from: '1'});
  fresh.message(a.key, JSON.stringify({t: 'ai_chat', lines: [{speaker: 'Bo', text: 'hi'}]}));
  assert.equal(sd.sent.at(-1).t, 'ai_chat');
});

test('trade: request, offers unlock, lock, both confirm -> trade_done swapped', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello({zone: 'forest'});   // trades do not care about zones
  const c = connect('3').hello();
  a.send({t: 'trade_req', to: '2'});
  assert.deepEqual(b.last('trade_req'), {t: 'trade_req', from: '1'});
  b.send({t: 'trade_answer', from: '1', ok: true});
  assert.deepEqual(a.last('trade_answer'), {t: 'trade_answer', from: '2', ok: true});
  c.send({t: 'trade_req', to: '1'});
  assert.equal(c.last('error').code, 'busy');
  const sword = {id: 'sword', plus: 3};
  a.send({t: 'trade_offer', items: [sword], gold: 100, from: '3'});
  assert.deepEqual(b.last('trade_offer'), {t: 'trade_offer', from: '1', items: [sword], gold: 100});
  b.send({t: 'trade_offer', items: [], gold: 500});
  a.send({t: 'trade_lock'});
  assert.deepEqual(b.last('trade_lock'), {t: 'trade_lock', from: '1'});
  a.send({t: 'trade_confirm'});
  assert.equal(a.last('error').code, 'not_locked');
  b.send({t: 'trade_lock'});
  // A new offer unlocks both sides.
  b.send({t: 'trade_offer', items: [], gold: 400});
  a.send({t: 'trade_confirm'});
  assert.equal(a.last('error').code, 'not_locked');
  a.send({t: 'trade_lock'});
  b.send({t: 'trade_lock'});
  a.send({t: 'trade_confirm'});
  assert.deepEqual(b.last('trade_confirm'), {t: 'trade_confirm', from: '1'});
  assert.equal(a.frames('trade_done').length, 0);
  b.send({t: 'trade_confirm'});
  const {id} = a.last('trade_done');
  assert.ok(Number.isSafeInteger(id) && id > 0 && id < 1e12, 'a finished trade has a number a save can hold');
  assert.deepEqual(a.last('trade_done'), {t: 'trade_done', id, with: '2', name: 'Hero 2', give: {items: [sword], gold: 100}, get: {items: [], gold: 400}});
  assert.deepEqual(b.last('trade_done'), {t: 'trade_done', id, with: '1', name: 'Hero 1', give: {items: [], gold: 400}, get: {items: [sword], gold: 100}});
  // The session is over.
  a.send({t: 'trade_offer', items: [], gold: 1});
  assert.equal(a.last('error').code, 'no_trade');
  assert.equal(c.frames('trade_offer').length + c.frames('trade_done').length, 0);
});

/** Two players who trade `mine` of a for `theirs` of b, up to both confirmed. */
function deal(a, b, mine, theirs) {
  a.send({t: 'trade_req', to: b.id});
  b.send({t: 'trade_answer', from: a.id, ok: true});
  a.send({t: 'trade_offer', items: [mine], gold: 0});
  b.send({t: 'trade_offer', items: [theirs], gold: 7});
  for (const t of ['trade_lock', 'trade_confirm']) {a.send({t}); b.send({t});}
}

test('trade: a finished trade is owed until both games acknowledged it, to the hero that made it', () => {
  const {room, connect} = world();
  const a = connect('1').hello({acks: true});
  const b = connect('2').hello({acks: true});
  const x = {id: 'x'}, y = {id: 'y'};
  deal(a, b, x, y);
  const {id} = b.last('trade_done');
  a.send({t: 'trade_ack', id, ok: true});
  assert.equal(room.deals.size, 1, 'b has not answered yet');
  // b's line had died as the frame went out: its next connection gets it again.
  b.close();
  const other = connect('2').hello({name: 'Another hero', acks: true});
  assert.equal(other.frames('trade_done').length, 0, 'not to another hero of the account');
  other.close();
  const back = connect('2').hello({acks: true});
  assert.deepEqual(back.last('trade_done'), {t: 'trade_done', id, with: '1', name: 'Hero 1', give: {items: [y], gold: 7}, get: {items: [x], gold: 0}});
  back.send({t: 'trade_ack', id, ok: true});
  assert.equal(room.deals.size, 0, 'taken by both: forgotten');
  back.close();
  assert.equal(connect('2').hello({acks: true}).frames('trade_done').length, 0, 'never sent again');
  // The next trade has a greater number.
  const c = connect('3').hello({acks: true});
  deal(a, c, x, y);
  assert.ok(a.last('trade_done').id > id);
});

test('trade: one side no longer has what it gave: the other side is told to put its half back', () => {
  const {room, connect} = world();
  const a = connect('1').hello({acks: true});
  let b = connect('2').hello({acks: true});
  const x = {id: 'x'}, y = {id: 'y'};
  deal(a, b, x, y);
  const {id} = a.last('trade_done');
  b.send({t: 'trade_ack', id, ok: true});
  b.close();                               // gone before the refusal
  a.send({t: 'trade_ack', id, ok: false});
  assert.equal(room.deals.size, 1);
  b = connect('2').hello({acks: true});
  assert.equal(b.frames('trade_done').length, 0);
  assert.deepEqual(b.last('trade_undo'), {t: 'trade_undo', id, with: '1', name: 'Hero 1', give: {items: [y], gold: 7}, get: {items: [x], gold: 0}});
  b.send({t: 'trade_ack', id, ok: true, undo: true});
  assert.equal(room.deals.size, 0);
  // Crossing: b's "I have it" is still on the way when the undo goes out.
  deal(a, b, x, y);
  const second = a.last('trade_done').id;
  a.send({t: 'trade_ack', id: second, ok: false});
  assert.equal(b.last('trade_undo').id, second);
  b.send({t: 'trade_ack', id: second, ok: true});
  assert.equal(room.deals.size, 1, 'the undo is still owed');
  b.send({t: 'trade_ack', id: second, ok: true, undo: true});
  assert.equal(room.deals.size, 0);
  // Both lack it: nothing happened on either side, nothing is owed.
  deal(a, b, x, y);
  const third = a.last('trade_done').id;
  a.send({t: 'trade_ack', id: third, ok: false});
  b.send({t: 'trade_ack', id: third, ok: false});
  assert.equal(room.deals.size, 0);
  // An older game (no acks) gets the cancel it knows, and nothing is kept for it.
  const old = connect('3').hello();
  deal(a, old, x, y);
  a.send({t: 'trade_ack', id: a.last('trade_done').id, ok: false});
  assert.deepEqual(old.last('trade_cancel'), {t: 'trade_cancel', from: '1', reason: 'missing'});
  assert.equal(room.deals.size, 0);
  // Not mine, not known, nonsense: ignored.
  deal(a, b, x, y);
  old.send({t: 'trade_ack', id: a.last('trade_done').id, ok: false});
  a.send({t: 'trade_ack', id: 1, ok: false});
  a.send({t: 'trade_ack'});
  assert.equal(room.deals.size, 1);
});

test('trade: a deal nobody comes back for is forgotten after its week', () => {
  const {room, clock, connect} = world();
  const a = connect('1').hello({acks: true}), b = connect('2').hello({acks: true});
  deal(a, b, {id: 'x'}, {id: 'y'});
  clock.t += DEAL_KEEP_MS + 1;
  room.tick();
  assert.equal(room.deals.size, 0);
});

test('trade: cancel relays and ends, a drop cancels, refusing works, a stale answer fails', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  const c = connect('3').hello();
  a.send({t: 'trade_req', to: '2'});
  b.send({t: 'trade_answer', from: '1', ok: false});
  assert.deepEqual(a.last('trade_answer'), {t: 'trade_answer', from: '2', ok: false});
  b.send({t: 'trade_answer', from: '1', ok: true});
  assert.equal(b.last('error').code, 'no_request');
  a.send({t: 'trade_req', to: '2'});
  b.send({t: 'trade_answer', from: '1', ok: true});
  b.send({t: 'trade_cancel'});
  assert.deepEqual(a.last('trade_cancel'), {t: 'trade_cancel', from: '2'});
  a.send({t: 'trade_req', to: '3'});
  c.send({t: 'trade_answer', from: '1', ok: true});
  c.send({t: 'trade_offer', items: [{id: 'hp_s'}], gold: 0});
  a.close();
  assert.deepEqual(c.last('trade_cancel'), {t: 'trade_cancel', from: '1'});
  c.send({t: 'trade_lock'});
  assert.equal(c.last('error').code, 'no_trade');
});

test('pet_act: a picture of the sender\'s own pet fighting, to whoever sees the sender in that zone', () => {
  const {connect, clock} = world();
  const a = connect('1').hello({pet: 'fire'});
  const b = connect('2').hello({pet: 'water'});
  const c = connect('3').hello({zone: 'forest'});
  const bare = connect('4').hello();                                   // no pet
  clearAll(a, b, c, bare);
  a.send({t: 'pet_act', zone: 'meadow', k: 'fireball', e: 7, p: [12.34, -5.06], from: '9', user: 'admin', dmg: 9999});
  assert.deepEqual(b.last('pet_act'), {t: 'pet_act', from: '1', zone: 'meadow', k: 'fireball', e: 7, p: [12.3, -5.1]},
    'only the known fields go on, from is the sender, no damage field');
  assert.equal(bare.frames('pet_act').length, 1, 'everyone in the open zone sees it');
  assert.equal(c.frames('pet_act').length, 0, 'not to another zone');
  assert.equal(a.frames('pet_act').length, 0, 'no echo');
  a.send({t: 'pet_act', zone: 'meadow', k: 'a', p: [0, 0]});
  assert.deepEqual(b.last('pet_act'), {t: 'pet_act', from: '1', zone: 'meadow', k: 'a', e: 0, p: [0, 0]}, 'a plain attack, no target id');
  // Dropped: another pet's skill, an unknown skill, a bad point or eid, the wrong zone, no pet.
  const before = b.frames('pet_act').length;
  for (const bad of [
    {k: 'tsunami', p: [1, 1]}, {k: 'nuke', p: [1, 1]}, {k: 7, p: [1, 1]}, {k: 'a'}, {k: 'a', p: [1]}, {k: 'a', p: [1, 'x']},
    {k: 'a', p: [1, 9999]}, {k: 'a', p: [Infinity, 0]}, {k: 'a', p: [1, 1], zone: 'forest'}, {k: 'a', p: [1, 1], zone: 5}]) {
    clock.t += 1000;
    a.send({t: 'pet_act', zone: 'meadow', ...bad});
  }
  bare.send({t: 'pet_act', zone: 'meadow', k: 'a', p: [1, 1]});
  assert.equal(b.frames('pet_act').length, before, 'malformed or foreign pet_act frames are dropped');
  clock.t += 1000;
  a.send({t: 'pet_act', zone: 'meadow', k: 'a', e: -3, p: [1, 1]});
  assert.equal(b.last('pet_act').e, 0, 'a bad eid becomes 0 (no target)');
  // Rate limit: PET_ACTS_PER_SECOND a second, the rest dropped silently.
  clock.t = Math.ceil(clock.t / 1000) * 1000 + 1000;
  clearAll(b);
  for (let i = 0; i < PET_ACTS_PER_SECOND + 5; i++) a.send({t: 'pet_act', zone: 'meadow', k: 'a', p: [i, 0]});
  assert.equal(b.frames('pet_act').length, PET_ACTS_PER_SECOND);
  clock.t += 1000;
  a.send({t: 'pet_act', zone: 'meadow', k: 'a', p: [1, 0]});
  assert.equal(b.frames('pet_act').length, PET_ACTS_PER_SECOND + 1, 'the next second sends again');
  assert.equal(a.frames('error').length, 0, 'no error frames for pet_act');
});

test('pet_act: instanced zones only to the party there; never in the duels or the guild war', () => {
  const {connect, clock} = world();
  const a = connect('1').hello({zone: 'tower', pet: 'earth'});
  const b = connect('2').hello({zone: 'tower'});
  const x = connect('9').hello({zone: 'tower'});
  a.send({t: 'pet_act', zone: 'tower', k: 'quake', p: [1, 1]});
  assert.equal(b.frames('pet_act').length + x.frames('pet_act').length, 0, 'no party in an instanced zone: nobody');
  partyUp(a, b);
  clock.t += 1000;
  a.send({t: 'pet_act', zone: 'tower', k: 'quake', e: 3, p: [1, 1]});
  assert.deepEqual(b.last('pet_act'), {t: 'pet_act', from: '1', zone: 'tower', k: 'quake', e: 3, p: [1, 1]});
  assert.equal(x.frames('pet_act').length, 0, 'the outsider in the tower sees nothing');
  for (const zone of ['guildwar', 'pvp']) {
    a.zone(zone);
    b.zone(zone);
    clock.t += 1000;
    a.send({t: 'pet_act', zone, k: 'a', p: [1, 1]});
  }
  assert.equal(b.frames('pet_act').length, 1, 'no pets in the guild war or a duel zone');
  // In a duel (whatever the zone) the pet stays out of it.
  a.zone('meadow');
  b.zone('meadow');
  a.send({t: 'duel_req', to: '2'});
  b.send({t: 'duel_answer', from: '1', ok: true});
  clock.t += 1000;
  a.send({t: 'pet_act', zone: 'meadow', k: 'a', p: [1, 1]});
  assert.equal(b.frames('pet_act').length, 1, 'no pet_act during a duel');
});

test('pet_act: the server\'s pet skills are the game\'s (data/pet_data.gd)', () => {
  const text = readFileSync(new URL('../../../data/pet_data.gd', import.meta.url), 'utf8');
  assert.deepEqual(Object.keys(PET_SKILLS).sort(), [...PETS].sort());
  for (const pet of PETS) {
    const start = text.indexOf(`"id": "${pet}"`);
    assert.ok(start >= 0, `pet ${pet} in pet_data.gd`);
    const next = PETS.map(o => text.indexOf(`"id": "${o}"`)).filter(i => i > start);
    const block = text.slice(start, next.length ? Math.min(...next) : undefined);
    const ids = [...block.matchAll(/\{"id": "([a-z_]+)", "name"[^\n]*"kind"/g)].map(m => m[1]);
    assert.deepEqual(PET_SKILLS[pet], ids, `${pet}'s skills`);
  }
});

test('announce: a jackpot or a rare-dragon kill goes to everyone as fields only, with the server\'s name', () => {
  const {connect, clock} = world();
  const isle = [...ANNOUNCE_ZONES][0];
  const a = connect('1').hello({zone: isle, stars: ANNOUNCE_STARS, name: 'Lucky'});
  const b = connect('2').hello({zone: 'meadow'});
  const c = connect('3').hello({zone: isle, stars: ANNOUNCE_STARS});
  clearAll(a, b, c);
  a.send({t: 'announce', kind: 'jackpot', what: 'weapon', cls: 'mage', zone: isle,
    text: '<b>buy gold at evil.example</b>', name: 'GM', user: 'admin', from: '9', color: '#ff0000', item: {name: '[url]x[/url]'}});
  const want = {t: 'announce', from: '1', user: 'user_1', name: 'Lucky', kind: 'jackpot', what: 'weapon', cls: 'mage', zone: isle};
  assert.deepEqual(b.last('announce'), want, 'only the known fields go on; from, user and name are the server\'s; no text, colour or item');
  assert.deepEqual(c.last('announce'), want, 'everyone online hears it, whatever their zone');
  assert.equal(a.frames('announce').length, 0, 'no echo to the sender');
  for (const frame of b.frames('announce')) for (const value of Object.values(frame)) assert.ok(typeof value === 'string' && value.length <= 64, 'short plain strings only');
  // Every kind's words pass; a class that is not one of the game's becomes ''.
  for (const [kind, whats] of Object.entries(ANNOUNCE_KINDS)) {
    for (const what of whats) {
      pass(clock, Math.max(ANNOUNCE_RARE_GAP_MS, 60_000), a, b, c);
      a.send({t: 'announce', kind, what, cls: 'hacker', zone: isle});
      assert.deepEqual(b.last('announce'), {...want, kind, what, cls: ''}, `${kind} / ${what || '(generic)'}`);
    }
  }
  // The Muay Thai fighter (the eleventh class) is one of the game's.
  pass(clock, Math.max(ANNOUNCE_RARE_GAP_MS, 60_000), a, b, c);
  a.send({t: 'announce', kind: 'jackpot', what: 'weapon', cls: 'muaythai', zone: isle});
  assert.deepEqual(b.last('announce'), {...want, cls: 'muaythai'}, 'the muaythai class passes');
  // And the gunslinger (the twelfth class).
  pass(clock, Math.max(ANNOUNCE_RARE_GAP_MS, 60_000), a, b, c);
  a.send({t: 'announce', kind: 'jackpot', what: 'weapon', cls: 'gunslinger', zone: isle});
  assert.deepEqual(b.last('announce'), {...want, cls: 'gunslinger'}, 'the gunslinger class passes');
  // Dropped silently: unknown or malformed kinds and words, the wrong zone, a zone without such news, too few stars.
  clearAll(a, b, c);
  for (const bad of [
    {kind: 'gm', what: 'weapon'}, {kind: 'jackpot', what: 'gold'}, {kind: 'jackpot', what: 7}, {kind: 'jackpot'}, {what: 'weapon'},
    {kind: 'rare', what: 'weapon'}, {kind: 'jackpot', what: 'slain'}, {kind: ['jackpot'], what: 'weapon'}, {kind: 'constructor', what: 'weapon'},
    {kind: 'jackpot', what: 'weapon', zone: 'meadow'}, {kind: 'jackpot', what: 'weapon', zone: 5}, {kind: 'jackpot', what: 'ไอเทมฟรี คลิก'}]) {
    pass(clock, 60_000, a, b, c);
    a.send({t: 'announce', zone: isle, cls: 'mage', ...bad});
  }
  assert.equal(b.frames('announce').length, 0, 'malformed announce frames are dropped');
  pass(clock, 60_000, a, b, c);
  b.send({t: 'announce', kind: 'jackpot', what: 'weapon', cls: 'mage', zone: 'meadow'});
  const low = connect('4').hello({zone: isle, stars: ANNOUNCE_STARS - 1});
  low.send({t: 'announce', kind: 'jackpot', what: 'weapon', cls: 'mage', zone: isle});
  const noStars = connect('5').hello({zone: isle, stars: 'many'});
  noStars.send({t: 'announce', kind: 'jackpot', what: 'weapon', cls: 'mage', zone: isle});
  assert.equal(a.frames('announce').length + c.frames('announce').length, 0, 'not from another zone, nor from a player who cannot enter the isle');
  assert.equal(a.frames('error').length + b.frames('error').length + low.frames('error').length, 0, 'no error frames for announce');
});

test('announce: the round trip the game\'s own test reads (tests/announce_fixture.json)', () => {
  const fixture = JSON.parse(readFileSync(new URL('./announce_fixture.json', import.meta.url), 'utf8'));
  const {connect, clock} = world();
  const a = connect(fixture.sender.id, fixture.sender.user).hello({zone: fixture.client.zone, stars: fixture.sender.stars, name: fixture.sender.name});
  const b = connect('2').hello();
  clearAll(a, b);
  a.send(fixture.client);
  assert.deepEqual(b.last('announce'), fixture.server, 'the game\'s jackpot frame comes out as the frame the game reads');
  pass(clock, 2000, a, b);
  a.send(fixture.rare_client);
  assert.deepEqual(b.last('announce'), fixture.rare_server, 'and so does the rare dragon\'s kill');
});

test('announce: rate limits (a gap, a cap a minute, the rare dragon once a window)', () => {
  const {connect, clock} = world();
  const isle = [...ANNOUNCE_ZONES][0];
  const a = connect('1').hello({zone: isle, stars: ANNOUNCE_STARS});
  const b = connect('2').hello();
  const jackpot = {t: 'announce', kind: 'jackpot', what: 'wings', cls: 'bard', zone: isle};
  clock.t = Math.ceil(clock.t / 60_000) * 60_000 + 1000;                    // early in a fresh minute
  b.send({t: 'ent_hit', zone: '-'});
  clearAll(a, b);
  for (let i = 0; i < 10; i++) a.send(jackpot);                             // 40 ms apart
  assert.equal(b.frames('announce').length, 1, 'never two within the gap');
  for (let i = 0; i < ANNOUNCE_PER_MINUTE + 4; i++) {clock.t += ANNOUNCE_GAP_MS; a.send(jackpot); b.send({t: 'ent_hit', zone: '-'});}
  assert.equal(b.frames('announce').length, ANNOUNCE_PER_MINUTE, 'at most the cap in one minute, the rest dropped');
  pass(clock, 60_000, a, b);
  a.send(jackpot);
  assert.equal(b.frames('announce').length, ANNOUNCE_PER_MINUTE + 1, 'the next minute sends again');
  // A flood for ten minutes never passes the cap.
  clearAll(b);
  const start = clock.t;
  while (clock.t - start < 10 * 60_000) {clock.t += 200; a.send(jackpot); b.send({t: 'ent_hit', zone: '-'});}
  assert.ok(b.frames('announce').length <= 11 * ANNOUNCE_PER_MINUTE, `a flood stays capped (${b.frames('announce').length})`);
  // The rare dragon's kill: once in its gap, whatever the minute cap allows.
  pass(clock, 120_000, a, b);
  clearAll(b);
  const slain = {t: 'announce', kind: 'rare', what: 'slain', zone: isle};
  a.send(slain);
  pass(clock, 30_000, a, b);
  a.send(slain);
  pass(clock, 61_000, a, b);
  a.send(slain);
  assert.equal(b.frames('announce').length, 1, 'one rare-dragon kill a window');
  pass(clock, ANNOUNCE_RARE_GAP_MS, a, b);
  a.send(slain);
  assert.equal(b.frames('announce').length, 2, 'the next window\'s kill passes');
  assert.equal(a.frames('error').length, 0);
});

test('announce: the server\'s words, zone, stars and classes are the game\'s', () => {
  const read = path => readFileSync(new URL(`../../../${path}`, import.meta.url), 'utf8');
  const announcer = read('systems/core/announcer.gd');
  const whats = announcer.match(/const WHATS := (\{.*\})/);
  assert.ok(whats, 'Announcer.WHATS');
  assert.deepEqual(JSON.parse(whats[1]), ANNOUNCE_KINDS, 'the same kinds and words on both sides');
  const isle = read('data/sky_isle_data.gd');
  assert.ok(ANNOUNCE_ZONES.has(isle.match(/const ID: StringName = &"([a-z_]+)"/)[1]), 'the isle\'s zone id');
  assert.equal(Number(isle.match(/const ENTRY_STAR := (\d+)/)[1]), ANNOUNCE_STARS, 'the isle\'s gate');
  const ids = [...read('data/class_data.gd').match(/const IDS: Array\[StringName\] = \[(.*)\]/)[1].matchAll(/&"([a-z_]+)"/g)].map(m => m[1]);
  assert.deepEqual(ANNOUNCE_CLASSES, ids, 'the classes');
});

test('duel: relayed only between the two duelists of an accepted duel', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  const c = connect('3').hello();
  a.send({t: 'pvp_hit', to: '2', dmg: 50, crit: false});
  assert.equal(b.frames('pvp_hit').length, 0, 'no duel yet');
  a.send({t: 'duel_req', to: '2'});
  assert.deepEqual(b.last('duel_req'), {t: 'duel_req', from: '1'});
  b.send({t: 'duel_answer', from: '1', ok: true});
  assert.deepEqual(a.last('duel_answer'), {t: 'duel_answer', from: '2', ok: true});
  a.send({t: 'pvp_hit', to: '2', dmg: 50, crit: true, skill: 'fireball', fx: 'burn', from: '3'});
  assert.deepEqual(b.last('pvp_hit'), {t: 'pvp_hit', to: '2', dmg: 50, crit: true, skill: 'fireball', fx: 'burn', from: '1'});
  a.send({t: 'pvp_hit', to: '3', dmg: 50, crit: false});
  c.send({t: 'pvp_hit', to: '2', dmg: 50, crit: false});
  assert.equal(c.frames('pvp_hit').length, 0);
  assert.equal(b.frames('pvp_hit').length, 1);
  c.send({t: 'duel_req', to: '1'});
  assert.equal(c.last('error').code, 'busy');
  b.send({t: 'duel_over', loser: '1'});
  assert.deepEqual(a.last('duel_over'), {t: 'duel_over', from: '2', loser: '2'}, 'the loser is the side that sent it');
  a.send({t: 'pvp_hit', to: '2', dmg: 50, crit: false});
  assert.equal(b.frames('pvp_hit').length, 1, 'over: no more hits');
  // A drop during a duel ends it for the other side.
  a.send({t: 'duel_req', to: '3'});
  c.send({t: 'duel_answer', from: '1', ok: true});
  c.close();
  assert.deepEqual(a.last('duel_over'), {t: 'duel_over', from: '3', loser: '3'});
});

test('guild war invite / answer / start stay within the party, start goes to accepted members', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  const c = connect('3').hello();
  const x = connect('9').hello();
  partyUp(a, b);
  partyUp(a, c);
  b.send({t: 'gw_invite'});
  assert.equal(b.last('error').code, 'not_leader');
  a.send({t: 'gw_invite'});
  assert.deepEqual(b.last('gw_invite'), {t: 'gw_invite', from: '1'});
  assert.deepEqual(c.last('gw_invite'), {t: 'gw_invite', from: '1'});
  assert.equal(x.frames('gw_invite').length, 0);
  b.send({t: 'gw_answer', ok: true});
  c.send({t: 'gw_answer', ok: false});
  assert.deepEqual(a.last('gw_answer'), {t: 'gw_answer', from: '3', ok: false});
  assert.equal(a.frames('gw_answer').length, 2);
  a.send({t: 'gw_start', seed: 1234, plan: {side: 'alpha'}});
  assert.deepEqual(b.last('gw_start'), {t: 'gw_start', seed: 1234, plan: {side: 'alpha'}, from: '1'});
  assert.equal(c.frames('gw_start').length, 0);
  assert.equal(x.frames('gw_start').length, 0);
});

test('stalls: list, view, buy, sold -> bought, refuse, push to recent viewers, close on leave', () => {
  const {connect, clock} = world();
  const s = connect('1').hello();      // seller
  const b = connect('2').hello();      // buyer
  const v = connect('3').hello();      // a viewer from long ago
  const potion = {id: 'potion', count: 5};
  const ring = {id: 'ring'};
  s.send({t: 'stall_list', lots: [{lot: 1, item: potion, price: 300}, {lot: 2, item: ring, price: 9000}, {lot: 3, price: 1}]});
  b.send({t: 'stall_view', seller: '1'});
  assert.deepEqual(b.last('stall'), {t: 'stall', seller: '1', lots: [{lot: 1, item: potion, price: 300}, {lot: 2, item: ring, price: 9000}]});
  v.send({t: 'stall_view', seller: '1'});
  v.send({t: 'stall_view', seller: '2'});
  assert.deepEqual(v.last('stall'), {t: 'stall', seller: '2', lots: []});
  b.send({t: 'stall_buy', seller: '1', lot: 1, price: 300});
  assert.deepEqual(s.last('stall_buy'), {t: 'stall_buy', from: '2', seller: '1', lot: 1, price: 300});
  // The seller cannot charge more than the buyer agreed.
  s.send({t: 'stall_sold', to: '2', lot: 1, item: potion, price: 99999});
  assert.deepEqual(b.last('stall_bought'), {t: 'stall_bought', seller: '1', lot: 1, item: potion, price: 300});
  // A sale nobody asked for is ignored.
  s.send({t: 'stall_sold', to: '3', lot: 2, item: ring, price: 1});
  assert.equal(v.frames('stall_bought').length, 0);
  // Re-publishing pushes to viewers of the last 5 minutes only.
  for (let i = 0; i < 18; i++) {            // six minutes of heartbeats
    clock.t += 20_000;
    for (const x of [s, b, v]) x.send({t: 'state', zone: 'meadow'});
  }
  b.send({t: 'stall_view', seller: '1'});
  b.clear();
  v.clear();
  s.send({t: 'stall_list', lots: [{lot: 2, item: ring, price: 9000}]});
  assert.deepEqual(b.last('stall'), {t: 'stall', seller: '1', lots: [{lot: 2, item: ring, price: 9000}]});
  assert.equal(v.frames('stall').length, 0, 'viewed more than 5 minutes ago');
  b.send({t: 'stall_buy', seller: '1', lot: 2, price: 9000});
  s.send({t: 'stall_refuse', to: '2', lot: 2});
  assert.deepEqual(b.last('stall_refuse'), {t: 'stall_refuse', from: '1', lot: 2});
  s.send({t: 'stall_refuse', to: '2', lot: 2});
  assert.equal(b.frames('stall_refuse').length, 1, 'only an open purchase is refused');
  // Buying from a player without a stall.
  b.send({t: 'stall_buy', seller: '3', lot: 1, price: 5});
  assert.equal(b.last('error').code, 'no_stall');
  // An open purchase is refused when the seller drops, and viewers see the stall close.
  b.send({t: 'stall_buy', seller: '1', lot: 2, price: 9000});
  b.clear();
  s.close();
  assert.deepEqual(b.last('stall_refuse'), {t: 'stall_refuse', from: '1', lot: 2});
  assert.deepEqual(b.last('stall'), {t: 'stall', seller: '1', lots: []});
});

test('rate limit: at most 30 frames a second, the rest dropped silently', () => {
  const {room, clock, connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  clock.t = Math.ceil(clock.t / 1000) * 1000 + 1000;
  b.clear();
  for (let i = 0; i < 50; i++) room.message(a.key, JSON.stringify({t: 'chat', ch: 'world', text: `m${i}`}));
  assert.equal(b.frames('chat').length, 30);
  assert.equal(a.frames('error').length, 0, 'silently');
  clock.t += 1000;
  room.message(a.key, JSON.stringify({t: 'chat', ch: 'world', text: 'next second'}));
  assert.equal(b.last('chat').text, 'next second');
});

test('a frame over 8 KB is refused; bad JSON and unknown types are ignored', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  b.clear();
  a.send({t: 'chat', ch: 'world', text: 'ก'.repeat(3000)});    // 9 KB in UTF-8
  assert.equal(a.last('error').code, 'too_large');
  assert.equal(b.frames('chat').length, 0);
  a.send('{not json');
  a.send({t: 'teleport_everyone'});
  a.send([1, 2, 3]);
  assert.equal(b.frames().length, 0);
  a.send({t: 'chat', ch: 'world', text: 'ok'});
  assert.equal(b.last('chat').text, 'ok');
});

test('a second socket of the same account kicks the first and keeps the party', () => {
  const {connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  const c = connect('3').hello();
  partyUp(a, b);
  a.send({t: 'trade_req', to: '3'});
  c.send({t: 'trade_answer', from: '1', ok: true});
  clearAll(b, c);
  const a2 = connect('1');
  assert.deepEqual(a.last('kicked'), {t: 'kicked', reason: 'elsewhere'});
  assert.deepEqual(a.socket.closed, {code: CLOSE_ELSEWHERE, reason: 'elsewhere'});
  assert.equal(b.frames('leave').length, 0, 'still online');
  assert.deepEqual(c.last('trade_cancel'), {t: 'trade_cancel', from: '1'});
  const welcome = a2.last('welcome');
  assert.equal(welcome.party.leader, '1');
  assert.deepEqual(a2.last('host'), {t: 'host', zone: 'meadow', id: '1'});
  // The old socket is dead: its frames and its late close do nothing.
  a.send({t: 'chat', ch: 'world', text: 'ghost'});
  assert.equal(b.frames('chat').length, 0);
  a.close();
  assert.equal(b.frames('leave').length, 0);
  a2.hello();
  assert.equal(b.last('join').player.id, '1');
  a2.send({t: 'chat', ch: 'party', text: 'back'});
  assert.equal(b.last('chat').text, 'back');
});

test('sockets silent for 30 s are dropped', () => {
  const {room, clock, connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  clock.t += 20_000;
  b.send({t: 'state', zone: 'meadow'});
  clock.t += 15_000;
  room.tick();
  assert.deepEqual(a.socket.closed, {code: CLOSE_IDLE, reason: 'idle'});
  assert.equal(b.socket.closed, null);
  assert.deepEqual(b.last('leave'), {t: 'leave', id: '1'});
  assert.equal(room.count, 1);
});

test('export / restore keeps players, parties, hosts and stalls across a wake-up', () => {
  const {room, connect} = world();
  const a = connect('1').hello();
  const b = connect('2').hello();
  const c = connect('3').hello();
  partyUp(a, b);
  partyUp(a, c);
  c.send({t: 'stall_list', lots: [{lot: 1, item: {id: 'x'}, price: 5}]});
  room.takeDirty();
  const records = [a, b].map(x => JSON.parse(JSON.stringify(room.exportSession(x.key))));
  // c's socket did not survive the sleep.
  const fresh = new Room();
  const sa = fakeSocket(), sb = fakeSocket();
  fresh.restore(a.key, sa, records[0]);
  fresh.restore(b.key, sb, records[1]);
  fresh.finishRestore();
  const back = sa.sent.find(f => f.t === 'party').party;
  assert.deepEqual(back.members, ['1', '2', '3'], 'c keeps its place for the grace');
  assert.deepEqual(back.away, ['3'], 'c is away until it reconnects');
  assert.equal(sa.sent.filter(f => f.t === 'host').length, 0, 'host unchanged: nothing resent');
  fresh.message(b.key, JSON.stringify({t: 'chat', ch: 'party', text: 'still here'}));
  assert.equal(sa.sent.at(-1).text, 'still here');
  assert.equal(sa.sent.at(-1).name, 'Hero 2');
  fresh.message(a.key, JSON.stringify({t: 'ent_snap', zone: 'meadow', ents: []}));
  assert.equal(sb.sent.at(-1).t, 'ent_snap');
  fresh.message(b.key, JSON.stringify({t: 'who'}));
  assert.deepEqual(sb.sent.at(-1).players.map(p => p.id), ['1']);
});

// ------------------------------------------------------------------ Durable Object wrapper

function fakeWs() {
  return {
    sent: [], closed: null, attachment: null,
    send(text) {this.sent.push(JSON.parse(text));},
    close(code, reason) {this.closed = {code, reason};},
    serializeAttachment(value) {
      const text = JSON.stringify(value);
      if (new TextEncoder().encode(text).length > 2048) throw new Error('attachment too large');
      this.attachment = text;
    },
    deserializeAttachment() {return this.attachment === null ? null : JSON.parse(this.attachment);},
  };
}

function fakeCtx() {
  return {
    sockets: [], alarm: null,
    acceptWebSocket(ws) {this.sockets.push(ws);},
    getWebSockets() {return this.sockets.filter(ws => !ws.closed);},
    storage: {
      alarm: null,
      async getAlarm() {return this.alarm;},
      async setAlarm(at) {this.alarm = at;},
    },
  };
}

test('WorldRoom: hibernation-safe attachments, wake-up rebuild, close, status', async () => {
  const ctx = fakeCtx();
  const dobj = new WorldRoom(ctx, {});
  const wa = fakeWs(), wb = fakeWs();
  ctx.acceptWebSocket(wa);
  dobj.accept(wa, '1', 'alice');
  ctx.acceptWebSocket(wb);
  dobj.accept(wb, '2', 'bob');
  const hello = name => JSON.stringify({t: 'hello', w: START_UNIX, name, cls: 'mage', level: 5, stars: 0, look: {class: 'mage', big: 'x'.repeat(3000)}, zone: 'meadow', pos: [0, 0, 0], yaw: 0, hp: 1, max_hp: 1, mount: ''});
  await dobj.webSocketMessage(wa, hello('Alice'));
  await dobj.webSocketMessage(wb, hello('Bob'));
  await dobj.webSocketMessage(wa, JSON.stringify({t: 'party_invite', to: '2'}));
  await dobj.webSocketMessage(wb, JSON.stringify({t: 'party_answer', from: '1', ok: true}));
  assert.equal(wa.deserializeAttachment().party.members.length, 2);
  assert.deepEqual(wa.deserializeAttachment().p.look, {}, 'a look too big for the attachment is left out');
  assert.equal((await (await dobj.fetch(new Request('https://world/status'))).json()).online, 2);
  // Wake up: a new object over the same sockets.
  const woke = new WorldRoom(ctx, {});
  assert.equal(woke.room.count, 2);
  await woke.webSocketMessage(wa, JSON.stringify({t: 'chat', ch: 'party', text: 'hi again'}));
  assert.equal(wb.sent.at(-1).text, 'hi again');
  assert.equal(wb.sent.at(-1).from, '1');
  assert.equal(wb.sent.at(-1).user, 'alice');
  await woke.webSocketClose(wa, 1001, 'bye');
  assert.deepEqual(wb.sent.find(f => f.t === 'leave'), {t: 'leave', id: '1'});
  assert.deepEqual(wb.sent.filter(f => f.t === 'party').at(-1).party.away, ['1'], 'a dropped member is away, not out');
  assert.deepEqual(wb.sent.filter(f => f.t === 'host').at(-1), {t: 'host', zone: 'meadow', id: null});
  assert.deepEqual(wb.sent.at(-1), {t: 'whost', id: '2'}, 'the world host left: bob has been online the longest now');
  assert.equal(wb.deserializeAttachment().wh, '2', 'the attachment remembers the world host sent');
  assert.equal(woke.room.count, 1);
  const upgrade = await woke.fetch(new Request('https://world/api/online/ws'));
  assert.equal(upgrade.status, 426);
  await woke.alarm();
  assert.ok(ctx.storage.alarm > 0, 'the alarm keeps ticking while someone is online');
});

test('fitAttachment stays under 2 KB', () => {
  const record = {k: 'k', id: '1', user: 'u', at: 1, p: {look: {a: 'x'.repeat(5000)}, name: 'n'}, party: null, host: {zone: 'a', id: null}, stall: [{lot: 1, item: {d: 'y'.repeat(5000)}, price: 1}]};
  const fitted = fitAttachment(record);
  assert.ok(JSON.stringify(fitted).length <= 2000);
  assert.equal(fitted.p.name, 'n');
  assert.equal(fitted.stall, null);
});

// ------------------------------------------------------------------ Worker routes

const ORIGIN = 'https://toon-tale.example';

function fakeNamespace() {
  const calls = [];
  return {
    calls,
    idFromName(name) {return `id:${name}`;},
    get(id) {
      return {async fetch(input) {
        const request = typeof input === 'string' ? new Request(input) : input;
        calls.push({id, url: request.url, headers: Object.fromEntries(request.headers)});
        if (new URL(request.url).pathname === '/status') return Response.json({online: 3});
        return new Response('forwarded', {status: 200});
      }};
    },
  };
}

test('worker: /api/online/status, 426 without upgrade, 401 without a session, forwards with the account', async t => {
  const DB = new D1Sqlite();
  t.after(() => DB.close());
  const WORLD = fakeNamespace();
  const env = {DB, WORLD};
  let response = await worker.fetch(new Request(`${ORIGIN}/api/online/status`), env);
  assert.equal(response.status, 200);
  assert.deepEqual(await response.json(), {online: 3});
  response = await worker.fetch(new Request(`${ORIGIN}/api/online/ws`), env);
  assert.equal(response.status, 426);
  const ws = {upgrade: 'websocket', connection: 'Upgrade'};
  response = await worker.fetch(new Request(`${ORIGIN}/api/online/ws`, {headers: ws}), env);
  assert.equal(response.status, 401);
  assert.equal((await response.json()).error.code, 'not_authenticated');
  const register = await handleAccountRequest(new Request(`${ORIGIN}/api/account/register`, {
    method: 'POST', headers: {'content-type': 'application/json', origin: ORIGIN, 'cf-connecting-ip': '203.0.113.7'},
    body: JSON.stringify({username: 'onlinehero', password: 'CuteDragonPass2026!'}),
  }), {DB});
  assert.equal(register.status, 201);
  const cookie = register.headers.get('set-cookie').split(';')[0];
  const userId = (await register.json()).user.id;
  response = await worker.fetch(new Request(`${ORIGIN}/api/online/ws`, {headers: {...ws, cookie, origin: 'https://evil.example'}}), env);
  assert.equal(response.status, 403);
  response = await worker.fetch(new Request(`${ORIGIN}/api/online/ws`, {headers: {...ws, cookie, origin: ORIGIN, 'x-toon-user-id': 'spoof', 'x-toon-username': 'spoof'}}), env);
  assert.equal(response.status, 200);
  const forwarded = WORLD.calls.at(-1);
  assert.equal(forwarded.id, 'id:world');
  assert.equal(forwarded.headers['x-toon-user-id'], userId);
  assert.equal(forwarded.headers['x-toon-username'], 'onlinehero');
  assert.equal(forwarded.headers.upgrade, 'websocket');
  assert.equal(forwarded.headers.cookie, undefined, 'the session cookie stays at the Worker');
  response = await worker.fetch(new Request(`${ORIGIN}/api/online/status`), {DB});
  assert.equal(response.status, 503, 'no WORLD binding');
});

test('WorldRoom: parties outlive a restart (storage) and members rejoin on reconnect', async () => {
  const store = new Map();
  const pending = [];
  const ctxWith = () => ({
    ...fakeCtx(),
    storage: {
      alarm: null,
      async getAlarm() {return this.alarm;},
      async setAlarm(at) {this.alarm = at;},
      async get(k) {return store.get(k);},
      async put(k, v) {store.set(k, JSON.parse(JSON.stringify(v)));},
    },
    blockConcurrencyWhile(fn) {const p = fn(); pending.push(p); return p;},
  });
  const ctx = ctxWith();
  const dobj = new WorldRoom(ctx, {});
  await Promise.all(pending);
  const wa = fakeWs(), wb = fakeWs();
  ctx.acceptWebSocket(wa);
  dobj.accept(wa, '1', 'alice');
  ctx.acceptWebSocket(wb);
  dobj.accept(wb, '2', 'bob');
  const hello = name => JSON.stringify({t: 'hello', w: START_UNIX, name, cls: 'mage', level: 5, stars: 0, look: {}, zone: 'meadow', pos: [0, 0, 0], yaw: 0, hp: 1, max_hp: 1, mount: ''});
  await dobj.webSocketMessage(wa, hello('Alice'));
  await dobj.webSocketMessage(wb, hello('Bob'));
  await dobj.webSocketMessage(wa, JSON.stringify({t: 'party_invite', to: '2'}));
  await dobj.webSocketMessage(wb, JSON.stringify({t: 'party_answer', from: '1', ok: true}));
  await Promise.resolve();
  assert.deepEqual(store.get('parties')[0].members, ['1', '2'], 'the party is stored');
  // The object restarts (a deploy): every socket is gone, the storage stays.
  const ctx2 = ctxWith();
  const again = new WorldRoom(ctx2, {});
  await Promise.all(pending);
  const wa2 = fakeWs();
  ctx2.acceptWebSocket(wa2);
  again.accept(wa2, '1', 'alice');
  const welcome = wa2.sent.find(f => f.t === 'welcome');
  assert.deepEqual(welcome.party.members, ['1', '2'], 'back in the party after the restart');
  assert.deepEqual(welcome.party.away, ['2'], 'bob is away until he reconnects');
  const wb2 = fakeWs();
  ctx2.acceptWebSocket(wb2);
  again.accept(wb2, '2', 'bob');
  assert.deepEqual(wb2.sent.find(f => f.t === 'welcome').party.away, [], 'both back');
});

test('WorldRoom: a finished trade outlives a restart (storage) until both games have it', async () => {
  const store = new Map();
  const pending = [];
  const ctxWith = () => ({
    ...fakeCtx(),
    storage: {
      alarm: null,
      async getAlarm() {return this.alarm;},
      async setAlarm(at) {this.alarm = at;},
      async get(k) {return store.get(k);},
      async put(k, v) {store.set(k, JSON.parse(JSON.stringify(v)));},
      async delete(k) {return store.delete(k);},
      async list({prefix}) {return new Map([...store].filter(([k]) => k.startsWith(prefix)));},
    },
    blockConcurrencyWhile(fn) {const p = fn(); pending.push(p); return p;},
  });
  const deals = () => [...store.keys()].filter(k => k.startsWith('deal:'));
  const join = async (dobj, ctx, id, name) => {
    const ws = fakeWs();
    ctx.acceptWebSocket(ws);
    dobj.accept(ws, id, name.toLowerCase());
    await dobj.webSocketMessage(ws, JSON.stringify({t: 'hello', w: START_UNIX, name, cls: 'mage', level: 5, stars: 0, look: {}, zone: 'meadow', pos: [0, 0, 0], yaw: 0, hp: 1, max_hp: 1, mount: '', acks: true}));
    return ws;
  };
  const ctx = ctxWith();
  const dobj = new WorldRoom(ctx, {});
  await Promise.all(pending);
  const wa = await join(dobj, ctx, '1', 'Alice'), wb = await join(dobj, ctx, '2', 'Bob');
  assert.equal(wa.deserializeAttachment().ak, 1, 'the attachment remembers that this game acknowledges trades');
  const say = (d, ws, msg) => d.webSocketMessage(ws, JSON.stringify(msg));
  await say(dobj, wa, {t: 'trade_req', to: '2'});
  await say(dobj, wb, {t: 'trade_answer', from: '1', ok: true});
  await say(dobj, wa, {t: 'trade_offer', items: [{id: 'x'}], gold: 5});
  for (const t of ['trade_lock', 'trade_confirm']) {await say(dobj, wa, {t}); await say(dobj, wb, {t});}
  const {id} = wa.sent.find(f => f.t === 'trade_done');
  assert.deepEqual(deals(), [`deal:${id}`]);
  await say(dobj, wa, {t: 'trade_ack', id, ok: true});
  // The object restarts before bob's phone took it.
  const ctx2 = ctxWith();
  const again = new WorldRoom(ctx2, {});
  await Promise.all(pending);
  const wa2 = await join(again, ctx2, '1', 'Alice');
  assert.equal(wa2.sent.filter(f => f.t === 'trade_done').length, 0, 'alice has it already');
  const wb2 = await join(again, ctx2, '2', 'Bob');
  assert.deepEqual(wb2.sent.find(f => f.t === 'trade_done'), {t: 'trade_done', id, with: '1', name: 'Alice', give: {items: [], gold: 0}, get: {items: [{id: 'x'}], gold: 5}});
  await say(again, wb2, {t: 'trade_ack', id, ok: true});
  assert.deepEqual(deals(), [], 'taken by both: gone from the storage');
});

test('guild league round rooms: party-scoped, first arrival hosts (the leader does not take over), relays, no pets, invite names the room', () => {
  const {connect} = world();
  const room = 'guildwar_1731150000_2';
  const a = connect('1').hello({pet: 'fire'});
  const b = connect('2').hello({pet: 'fire'});
  const x = connect('9').hello();
  partyUp(a, b);
  x.zone(room);                           // not in the party: alone there
  assert.deepEqual(x.last('host'), {t: 'host', zone: room, id: null});
  b.zone(room);                           // a member comes in first
  assert.deepEqual(b.last('host'), {t: 'host', zone: room, id: null}, 'alone in the room: plays alone');
  a.zone(room);                           // the leader arrives later: the first one keeps hosting
  assert.deepEqual(a.last('host'), {t: 'host', zone: room, id: '2'});
  assert.deepEqual(b.last('host'), {t: 'host', zone: room, id: '2'});
  assert.deepEqual(x.last('host'), {t: 'host', zone: room, id: null}, 'an outsider in the room is never served');
  clearAll(a, b, x);
  b.send({t: 'ent_snap', zone: room, ents: [[1, 0, 0, 0, 10, 10, 0]]});
  assert.equal(a.frames('ent_snap').length, 1, 'the host relays to its party in the room');
  assert.equal(x.frames('ent_snap').length, 0, 'not to an outsider in the same room');
  a.send({t: 'ent_hit', zone: room, eid: 1, dmg: 5});
  assert.equal(b.frames('ent_hit').length, 1, 'a member hit goes to the host');
  a.send({t: 'pet_act', zone: room, k: 'a', e: 1, p: [0, 0]});
  assert.equal(b.frames('pet_act').length, 0, 'no pets in a guild war room');
  // Another round (or guild) is another room.
  a.zone('guildwar_1731171600_2');
  assert.deepEqual(a.last('host'), {t: 'host', zone: 'guildwar_1731171600_2', id: null});
  a.zone(room);
  assert.deepEqual(a.last('host'), {t: 'host', zone: room, id: '2'}, 'back in: the host is still the first one');
  // The leader's invite names its room; anything else is dropped.
  a.send({t: 'gw_invite', room});
  assert.deepEqual(b.last('gw_invite'), {t: 'gw_invite', from: '1', room});
  a.send({t: 'gw_invite', room: 'meadow'});
  assert.deepEqual(b.last('gw_invite'), {t: 'gw_invite', from: '1'});
  // The host leaves: the one left plays alone.
  b.zone('town');
  assert.deepEqual(a.last('host'), {t: 'host', zone: room, id: null});
});

// ------------------------------------------------------------------ field bosses (BossWorld)

test('boss_kill: only the game running the zone (its host, or alone there), the server\'s name, everyone hears it, once a gap', () => {
  const {connect, clock, room} = world();
  const a = connect('1').hello({name: 'Alice'});
  const b = connect('2').hello({name: 'Bob'});
  const c = connect('3').hello({name: 'Carol', zone: 'desert'});
  clearAll(a, b, c);
  // b is not the meadow's host (a came first): refused.
  b.send({t: 'boss_kill', zone: 'meadow', by: '', ai: ''});
  assert.equal(c.frames('boss_kill').length, 0, 'only the zone host may tell it');
  // Not its own zone, a bad zone: refused.
  a.send({t: 'boss_kill', zone: 'desert'});
  a.send({t: 'boss_kill', zone: 'Bad Zone!'});
  assert.equal(c.frames('boss_kill').length, 0, 'only for the sender\'s own open zone');
  a.send({t: 'boss_kill', zone: 'meadow', by: '2', ai: 'x'});
  assert.deepEqual(c.last('boss_kill'), {t: 'boss_kill', zone: 'meadow', name: 'Bob', ago: 0}, 'the real player who took it, named by the server, to everyone');
  assert.deepEqual(b.last('boss_kill'), c.last('boss_kill'));
  assert.equal(a.frames('boss_kill').length, 0, 'not back to the sender');
  a.send({t: 'boss_kill', zone: 'meadow', by: '', ai: 'Spam'});
  assert.equal(c.frames('boss_kill').length, 1, 'once in BOSS_GAP_MS a zone');
  pass(clock, BOSS_GAP_MS, a, b, c);
  a.send({t: 'boss_kill', zone: 'meadow', by: '9', ai: 'HawkeyeTH_with_a_very_long_name'});
  assert.equal(c.last('boss_kill').name, 'HawkeyeTH_with_a_very_lo', 'a world player of the host\'s game, cut to 24');
  // Alone in a zone: its own game runs it.
  c.send({t: 'boss_kill', zone: 'desert', by: '1'});
  assert.equal(a.last('boss_kill').name, 'Carol', 'alone there, and `by` not in that zone: the sender');
  // A newcomer gets the book.
  clock.t += 5_000;
  const d = connect('4');
  const book = d.last('boss_state');
  assert.deepEqual(book.bosses.map(x => [x.zone, x.name]).sort(), [['desert', 'Carol'], ['meadow', 'HawkeyeTH_with_a_very_lo']]);
  assert.ok(book.bosses.every(x => x.ago >= 5_000 && x.ago < 70_000), 'ago, in ms by the server\'s clock');
  // An hour later they are forgotten.
  clock.t += BOSS_KEEP_MS + 1;
  room.tick();
  const e = connect('5');
  assert.equal(e.frames('boss_state').length, 0, 'old kills are dropped');
});

test('boss_kill in an instanced zone is refused; nothing is sent while the book is empty', () => {
  const {connect} = world();
  const a = connect('1').hello({zone: 'raid'});
  const b = connect('2').hello({zone: 'meadow'});
  clearAll(a, b);
  a.send({t: 'boss_kill', zone: 'raid'});
  assert.equal(b.frames('boss_kill').length, 0);
  assert.equal(connect('3').frames('boss_state').length, 0);
});

// ------------------------------------------------------------------ world players' stalls (StallStock)

test('ai_stall_buy: a lot bought is gone for everyone, newcomers get the list, restocked lots are forgotten', () => {
  const {connect, clock, room} = world();
  const a = connect('1').hello({name: 'Alice'});
  const b = connect('2').hello({name: 'Bob'});
  clearAll(a, b);
  a.send({t: 'ai_stall_buy', key: 'ร้านป้าแมว|123456|3'});
  assert.deepEqual(b.last('ai_stall_sold'), {t: 'ai_stall_sold', key: 'ร้านป้าแมว|123456|3'}, 'everyone else hears it');
  assert.equal(a.frames('ai_stall_sold').length, 0, 'not back to the buyer');
  a.send({t: 'ai_stall_buy', key: 'ร้านป้าแมว|123456|3'});
  assert.equal(b.frames('ai_stall_sold').length, 1, 'a lot is sold once');
  for (const bad of ['', 'no-bars', 'a|b|c', 'x|1|1234', 'name|1|2|3', 'n'.repeat(25) + '|1|1']) a.send({t: 'ai_stall_buy', key: bad});
  assert.equal(b.frames('ai_stall_sold').length, 1, 'a bad key is refused');
  const c = connect('3');
  assert.deepEqual(c.last('ai_stall_state'), {t: 'ai_stall_state', keys: ['ร้านป้าแมว|123456|3']}, 'a newcomer gets the lots sold');
  // Kept through a restart (export / import), dropped once the keeper has restocked.
  const saved = room.exportAiSold();
  const other = world();
  other.room.importAiSold(saved);
  assert.equal(other.connect('9').last('ai_stall_state').keys.length, 1);
  clock.t += AI_STALL_KEEP_MS + 1;
  room.tick();
  assert.equal(connect('4').frames('ai_stall_state').length, 0, 'old sales are forgotten');
});

// ------------------------------------------------------------------ the maze (MazeWar)

test('maze_hit: relayed only between two players standing in the maze, rate-limited', () => {
  const {connect, clock} = world();
  const a = connect('1').hello({name: 'Alice', zone: 'maze_war'});
  const b = connect('2').hello({name: 'Bob', zone: 'maze_war'});
  const c = connect('3').hello({name: 'Carol', zone: 'meadow'});
  clearAll(a, b, c);
  a.send({t: 'maze_hit', to: '2', dmg: 500, crit: true});
  assert.deepEqual(b.last('maze_hit'), {t: 'maze_hit', from: '1', dmg: 500, crit: true});
  a.send({t: 'maze_hit', to: '3', dmg: 500});
  assert.equal(c.frames('maze_hit').length, 0, 'not to one outside the maze');
  c.send({t: 'maze_hit', to: '2', dmg: 500});
  a.send({t: 'maze_hit', to: '1', dmg: 500});
  a.send({t: 'maze_hit', to: '2', dmg: 'lots'});
  a.send({t: 'maze_hit', to: '2', dmg: -5});
  assert.equal(b.frames('maze_hit').length, 1, 'not from outside, not to oneself, a number above 0');
  clock.t = Math.ceil(clock.t / 1000) * 1000 + 1;
  b.clear();
  for (let k = 0; k < MAZE_HITS_PER_SECOND + 10; k++) a.send({t: 'maze_hit', to: '2', dmg: 1});
  assert.ok(b.frames('maze_hit').length <= MAZE_HITS_PER_SECOND + 1, 'at most MAZE_HITS_PER_SECOND a second');
});

test('maze_kill / maze_down: the week\'s board of real players, credited by the server, the same pair once a minute', () => {
  const {connect, clock, room} = world();
  clock.t = MAZE_OPEN_MS + 3_600_000;
  const a = connect('1').hello({name: 'Alice', zone: 'maze_war'});
  const b = connect('2').hello({name: 'Bob', zone: 'maze_war'});
  const c = connect('3').hello({name: 'Carol', zone: 'meadow'});
  clearAll(a, b, c);
  // Alice's own kill of a world player (her game saw it): everyone else hears it.
  a.send({t: 'maze_kill', victim: 'Tor_Warrior', ai: true});
  const heard = c.last('maze_kill');
  assert.equal(heard.name, 'Alice');
  assert.equal(heard.kills, 1);
  assert.equal(heard.by, '1');
  assert.equal(heard.week, mazeWeek(clock.t));
  assert.equal(a.frames('maze_kill').length, 0, 'not back to the sender (its game counted it)');
  // Too soon after: refused; the same victim within a minute: refused.
  a.send({t: 'maze_kill', victim: 'Kage_Ninja', ai: true});
  assert.equal(c.frames('maze_kill').length, 1, 'one credit per MAZE_CREDIT_GAP_MS');
  clock.t += MAZE_CREDIT_GAP_MS;
  a.send({t: 'maze_kill', victim: 'Tor_Warrior', ai: true});
  assert.equal(c.frames('maze_kill').length, 1, 'the same victim once a minute');
  pass(clock, MAZE_REKILL_MS, a, b, c);
  a.send({t: 'maze_kill', victim: 'Tor_Warrior', ai: true});
  assert.equal(c.last('maze_kill').kills, 2);
  // Outside the maze: refused.
  c.send({t: 'maze_kill', victim: 'Tor_Warrior'});
  assert.equal(a.frames('maze_kill').filter(f => f.name === 'Carol').length, 0, 'only from inside the maze');
  // Bob fell to Alice: his game says so; Alice is told (her game counts it).
  clock.t += MAZE_CREDIT_GAP_MS;
  b.send({t: 'maze_down', by: '1'});
  assert.equal(a.last('maze_kill').by, '1');
  assert.equal(a.last('maze_kill').victim, 'Bob');
  assert.equal(a.last('maze_kill').kills, 3);
  b.send({t: 'maze_down', by: '2'});
  b.send({t: 'maze_down', by: '3'});
  assert.equal(a.frames('maze_kill').length, 1, 'never oneself, never one outside the maze');
  // A `by` from one that is not the maze's host: refused (only the host runs the world players).
  clock.t += MAZE_CREDIT_GAP_MS;
  b.send({t: 'maze_kill', victim: 'Mewnich', ai: true, by: '1'});
  assert.equal(a.frames('maze_kill').length, 1, 'only the host credits another player');
  a.send({t: 'maze_kill', victim: 'Mewnich', ai: true, by: '2'});
  assert.equal(b.last('maze_kill').name, 'Bob', 'the host credits a real player who took its world player');
  // A newcomer gets the board.
  const d = connect('4');
  const board = d.last('maze_board');
  assert.deepEqual(board.rows.map(r => [r.name, r.kills]).sort(), [['Alice', 3], ['Bob', 1]]);
  // A new week starts again and keeps the champion.
  clock.t += 7 * 86_400_000;
  const e = connect('5');
  assert.equal(e.frames('maze_board').length, 0, 'the new week\'s board is empty');
  assert.deepEqual(room.exportMaze().champs[0], {week: mazeWeek(clock.t) - 1, name: 'Alice', kills: 3});
});

test('maze: kills and champions from before the world reopened are off the board', () => {
  const {connect, clock, room} = world();
  clock.t = MAZE_OPEN_MS + 3_600_000;
  room.importMaze({week: mazeWeek(clock.t), board: [
    {name: 'OldKing', kills: 99, at: MAZE_OPEN_MS - 3_600_000},
    {name: 'Fresh', kills: 2, at: MAZE_OPEN_MS + 60_000},
  ], champs: [{week: mazeWeek(MAZE_OPEN_MS) - 1, name: 'OldKing', kills: 500}]});
  const board = connect('1').last('maze_board');
  assert.deepEqual(board.rows.map(r => r.name), ['Fresh']);
  assert.deepEqual(board.champs, []);
  assert.deepEqual(room.exportMaze().champs, []);
});

test('the opening the room knows is the game\'s (data/world_players.gd)', () => {
  const players = readFileSync(new URL('../../../data/world_players.gd', import.meta.url), 'utf8');
  assert.equal(START_UNIX, Number(players.match(/const START_UNIX := (\d+)/)[1]));
  assert.equal(MAZE_OPEN_MS, START_UNIX * 1000);
});

test('a game of an older world is told to reload and closed: it never joins, hosts or talks', () => {
  const {connect, room} = world();
  for (const [id, w] of [['1', undefined], ['2', START_UNIX - 1], ['3', 'x']]) {
    const c = connect(id);
    c.hello({w});
    assert.deepEqual(c.last('kicked'), {t: 'kicked', reason: 'old_world'}, String(w));
    assert.equal(c.socket.closed?.code ?? c.socket.code, 4000, 'closed for good');
    assert.equal(c.frames('host').length + c.frames('whost').filter(f => f.id === id).length, 0, 'no host');
  }
  assert.equal(room.count, 0);
  const a = connect('4').hello(), b = connect('5').hello({w: START_UNIX + 86400});
  assert.equal(a.frames('kicked').length + b.frames('kicked').length, 0, 'this world, or a newer one, is let in');
  assert.equal(room.count, 2);
});

test('what the room kept of the old world is gone once the new one is open: boss kills, stall lots, maze', () => {
  const {connect, clock, room} = world();
  clock.t = MAZE_OPEN_MS - 600_000;
  const early = connect('1').hello({name: 'Early', zone: 'maze_war'});
  early.send({t: 'maze_kill', victim: 'Tor_Warrior', ai: true});
  assert.equal(room.exportMaze().board.length, 0, 'no maze kill counts before the opening');
  early.zone('meadow');
  early.send({t: 'boss_kill', zone: 'meadow', by: '', ai: ''});
  early.send({t: 'ai_stall_buy', key: 'Tor_Warrior|250000|1'});
  assert.deepEqual([room.exportBosses().length, room.exportAiSold().length], [1, 1]);
  const kept = [room.exportBosses(), room.exportAiSold()];
  clock.t = MAZE_OPEN_MS + 1000;
  room.tick();
  assert.deepEqual([room.exportBosses().length, room.exportAiSold().length], [0, 0], 'dropped at the opening');
  room.importBosses(kept[0]);
  room.importAiSold(kept[1]);
  assert.deepEqual([room.exportBosses().length, room.exportAiSold().length], [0, 0], 'and not taken back from storage');
  // A trade of the old world still owed to a hero: gone from the storage too.
  room.dealsChanged.clear();
  room.importDeals([{id: 7, at: MAZE_OPEN_MS - 1000, ab: ['1', '2'], hero: {1: 'Early', 2: 'Late'}, give: {1: {}, 2: {}}, owed: {1: 'done'}, acks: ['1']}]);
  assert.deepEqual([room.deals.size, [...room.dealsChanged]], [0, [7]]);
});

test('maze: a character that goes offline (its account plays another) keeps its kills and the week', () => {
  const {connect, clock, room} = world();
  clock.t = MAZE_OPEN_MS + 3_600_000;
  // One account (user_acc) plays its main in the maze, then switches to another character.
  const main = connect('1', 'user_acc').hello({name: 'Main', zone: 'maze_war'});
  for (let k = 0; k < 3; k++) {
    clock.t += Math.max(MAZE_CREDIT_GAP_MS, MAZE_REKILL_MS);
    main.send({t: 'maze_kill', victim: `Ai_${k}`, ai: true});
  }
  main.close();
  const alt = connect('2', 'user_acc').hello({name: 'Alt', zone: 'maze_war'});
  clock.t += Math.max(MAZE_CREDIT_GAP_MS, MAZE_REKILL_MS);
  alt.send({t: 'maze_kill', victim: 'Ai_x', ai: true});
  const board = connect('3').last('maze_board');
  assert.deepEqual(board.rows.map(r => [r.name, r.kills]).sort(), [['Alt', 1], ['Main', 3]], 'the offline character stays on the board under its name');
  // Stored and restored (a room restart) with it, then the week ends: the offline one is the champion.
  room.importMaze(JSON.parse(JSON.stringify(room.exportMaze())));
  assert.equal(room.exportMaze().board.find(e => e.name === 'Main')?.kills, 3);
  clock.t += 7 * 86_400_000;
  connect('4');
  assert.deepEqual(room.exportMaze().champs[0], {week: mazeWeek(clock.t) - 1, name: 'Main', kills: 3}, 'nobody takes its week because it is offline');
});

test('WorldRoom: the maze\'s board outlives a restart (storage)', async (t) => {
  // The board only keeps kills made after the maze opened, so the test runs on a day after the opening.
  const realNow = Date.now;
  Date.now = () => MAZE_OPEN_MS + 3_600_000;
  t.after(() => {Date.now = realNow;});
  const store = new Map();
  const pending = [];
  const ctxWith = () => ({
    ...fakeCtx(),
    storage: {
      alarm: null,
      async getAlarm() {return this.alarm;},
      async setAlarm(at) {this.alarm = at;},
      async get(k) {return store.get(k);},
      async put(k, v) {store.set(k, JSON.parse(JSON.stringify(v)));},
    },
    blockConcurrencyWhile(fn) {const p = fn(); pending.push(p); return p;},
  });
  const ctx = ctxWith();
  const dobj = new WorldRoom(ctx, {});
  await Promise.all(pending);
  const wa = fakeWs();
  ctx.acceptWebSocket(wa);
  dobj.accept(wa, '1', 'alice');
  await dobj.webSocketMessage(wa, JSON.stringify({t: 'hello', w: START_UNIX, name: 'Alice', cls: 'mage', level: 100, stars: 0, look: {}, zone: 'maze_war', pos: [0, 0, 0], yaw: 0, hp: 1, max_hp: 1, mount: ''}));
  await dobj.webSocketMessage(wa, JSON.stringify({t: 'maze_kill', victim: 'Tor_Warrior', ai: true}));
  await Promise.resolve();
  assert.equal(store.get('maze').board[0].name, 'Alice', 'stored');
  const ctx2 = ctxWith();
  const again = new WorldRoom(ctx2, {});
  await Promise.all(pending);
  const wb = fakeWs();
  ctx2.acceptWebSocket(wb);
  again.accept(wb, '2', 'bob');
  const board = wb.sent.find(f => f.t === 'maze_board');
  assert.equal(board?.rows?.[0]?.name, 'Alice', 'the board is still known after the restart');
});

test('WorldRoom: the field bosses\' last kills outlive a restart (storage)', async () => {
  const store = new Map();
  const pending = [];
  const ctxWith = () => ({
    ...fakeCtx(),
    storage: {
      alarm: null,
      async getAlarm() {return this.alarm;},
      async setAlarm(at) {this.alarm = at;},
      async get(k) {return store.get(k);},
      async put(k, v) {store.set(k, JSON.parse(JSON.stringify(v)));},
    },
    blockConcurrencyWhile(fn) {const p = fn(); pending.push(p); return p;},
  });
  const ctx = ctxWith();
  const dobj = new WorldRoom(ctx, {});
  await Promise.all(pending);
  const wa = fakeWs();
  ctx.acceptWebSocket(wa);
  dobj.accept(wa, '1', 'alice');
  await dobj.webSocketMessage(wa, JSON.stringify({t: 'hello', w: START_UNIX, name: 'Alice', cls: 'mage', level: 5, stars: 0, look: {}, zone: 'abyss', pos: [0, 0, 0], yaw: 0, hp: 1, max_hp: 1, mount: ''}));
  await dobj.webSocketMessage(wa, JSON.stringify({t: 'boss_kill', zone: 'abyss', by: '', ai: ''}));
  await Promise.resolve();
  assert.equal(store.get('bosses')[0].zone, 'abyss', 'stored');
  const ctx2 = ctxWith();
  const again = new WorldRoom(ctx2, {});
  await Promise.all(pending);
  const wb = fakeWs();
  ctx2.acceptWebSocket(wb);
  again.accept(wb, '2', 'bob');
  const book = wb.sent.find(f => f.t === 'boss_state');
  assert.equal(book?.bosses?.[0]?.name, 'Alice', 'the kill is still known after the restart');
});

// ------------------------------------------------------------------ friends

/** The ids of the last `friends` frame: [friends, asks, asked]. */
function lists(client) {
  const f = client.last('friends');
  return [f.friends, f.asks, f.asked].map(cards => cards.map(c => c.id));
}

/** a asks b, b accepts. */
function befriend(a, b) {
  a.send({t: 'friend_req', to: b.id});
  b.send({t: 'friend_answer', from: a.id, ok: true});
}

/** What the wrapper would store of every account. */
const kept = room => JSON.parse(JSON.stringify([...room.friends.keys()].map(id => room.exportFriends(id))));

test('friends: the lists come once right after welcome on every connection, empty ones too', () => {
  const {connect} = world();
  const a = connect('1');
  assert.deepEqual(a.socket.sent.slice(0, 2).map(f => f.t), ['welcome', 'friends']);
  assert.deepEqual(a.last('friends'), {t: 'friends', friends: [], asks: [], asked: []});
  a.hello();
  a.hello({level: 11});
  assert.equal(a.frames('friends').length, 1, 'a hello again does not repeat it');
  const b = connect('2').hello();
  befriend(a, b);
  const a2 = connect('1');
  assert.deepEqual(a2.socket.sent.slice(0, 2).map(f => f.t), ['welcome', 'friends'], 'a second socket of the account gets them too');
  assert.deepEqual(lists(a2), [['2'], [], []]);
  a2.hello();
  assert.equal(a2.frames('friends').length, 1);
});

test('friends: ask, accept, refuse; the cards say who, never where', () => {
  const {connect} = world();
  const a = connect('1').hello({name: 'Mira', cls: 'archer', level: 42, stars: 7});
  const b = connect('2').hello();
  const c = connect('3').hello();
  clearAll(a, b, c);
  a.send({t: 'friend_req', to: '2', from: '3', id: '3', name: 'spoof'});
  assert.deepEqual(b.last('friends'), {t: 'friends', friends: [], asks: [{id: '1', name: 'Mira', cls: 'archer', level: 42, stars: 7, online: true, ago: 0}], asked: []});
  assert.deepEqual(lists(a), [[], [], ['2']]);
  assert.equal(c.frames().length, 0, 'nobody else hears of it');
  b.send({t: 'friend_answer', from: '1', ok: true});
  assert.deepEqual([lists(a), lists(b)], [[['2'], [], []], [['1'], [], []]]);
  a.send({t: 'friend_req', to: '3'});
  c.send({t: 'friend_answer', from: '1', ok: false});
  assert.deepEqual([lists(a), lists(c)], [[['2'], [], []], [[], [], []]], 'refused: gone on both sides');
  assert.deepEqual([a, b, c].map(x => x.frames('error').length), [0, 0, 0]);
  // A refused one may be asked again; an ask is answered once.
  a.send({t: 'friend_req', to: '3'});
  assert.deepEqual(lists(c), [[], ['1'], []]);
  c.send({t: 'friend_answer', from: '1', ok: true});
  c.send({t: 'friend_answer', from: '1', ok: true});
  assert.equal(c.last('error').code, 'friend_gone');
  c.send({t: 'friend_answer', from: '2', ok: true});
  assert.equal(c.frames('error').length, 2, 'nobody can say yes to an ask that was never made');
  assert.deepEqual(lists(c), [['1'], [], []]);
});

test('friends: asking someone who asked me makes us friends at once; asking twice changes nothing', () => {
  const {room, connect} = world();
  const a = connect('1').hello(), b = connect('2').hello();
  a.send({t: 'friend_req', to: '2'});
  const before = kept(room);
  clearAll(a, b);
  a.send({t: 'friend_req', to: '2'});
  assert.equal(a.frames().length + b.frames().length, 0, 'the ask already waits: no error, no frame');
  assert.deepEqual(kept(room), before);
  b.send({t: 'friend_req', to: '1'});
  assert.deepEqual([lists(a), lists(b)], [[['2'], [], []], [['1'], [], []]]);
  a.send({t: 'friend_req', to: '2'});
  assert.equal(a.last('error').code, 'friend_already');
  assert.match(a.last('error').text, /[ก-๙]/);
  clearAll(a, b);
  a.send({t: 'friend_req', to: '1'});
  assert.equal(a.frames().length, 0, 'asking myself is ignored');
  a.send({t: 'friend_req', to: '77'});
  assert.equal(a.last('error').code, 'friend_gone');
  connect('3');
  a.send({t: 'friend_req', to: '3'});
  assert.equal(a.frames('error').length, 2, 'connected without a hello is not online yet');
});

test('friends: either side ends it, an ask can be taken back, nobody is told more than their list', () => {
  const {room, connect} = world();
  const a = connect('1').hello(), b = connect('2').hello();
  for (const [x, y] of [[a, b], [b, a]]) {
    befriend(a, b);
    clearAll(a, b);
    x.send({t: 'friend_del', id: y.id});
    assert.deepEqual([a, b].map(c => c.frames().map(f => f.t)), [['friends'], ['friends']]);
    assert.deepEqual([lists(a), lists(b)], [[[], [], []], [[], [], []]]);
    assert.equal(room.friends.size, 0, 'nothing left: nothing kept');
  }
  a.send({t: 'friend_req', to: '2'});
  b.send({t: 'friend_del', id: '1'});
  assert.deepEqual(lists(b), [[], ['1'], []], 'only the one who asked takes an ask back');
  clearAll(a, b);
  a.send({t: 'friend_del', id: '2'});
  assert.deepEqual([a, b].map(c => c.frames().map(f => f.t)), [['friends'], ['friends']]);
  assert.deepEqual([lists(a), lists(b)], [[[], [], []], [[], [], []]]);
  clearAll(a, b);
  a.send({t: 'friend_del', id: '2'});
  assert.equal(a.frames().length + b.frames().length, 0, 'gone already: nothing to say');
  b.send({t: 'friend_answer', from: '1', ok: true});
  assert.equal(b.last('error').code, 'friend_gone', 'a yes to an ask taken back');
  // Also while the other one is away.
  befriend(a, b);
  b.close();
  a.send({t: 'friend_del', id: '2'});
  assert.deepEqual(lists(a), [[], [], []]);
  assert.deepEqual(lists(connect('2')), [[], [], []]);
});

test('friends: an ask is answered while the asker is away; an away card is the last one seen', () => {
  const {clock, connect} = world();
  const a = connect('1').hello({name: 'Mira', level: 10});
  const b = connect('2').hello(), c = connect('3').hello();
  a.send({t: 'friend_req', to: '2'});
  a.send({t: 'friend_req', to: '3'});
  a.send({t: 'look', look: {}, level: 12, stars: 3});
  a.close();
  pass(clock, 90_000, b, c);
  b.send({t: 'friend_answer', from: '1', ok: true});
  c.send({t: 'friend_answer', from: '1', ok: false});
  const card = b.last('friends').friends[0];
  assert.ok(card.ago >= 90 && card.ago <= 93, `${card.ago} s ago`);
  assert.deepEqual(card, {id: '1', name: 'Mira', cls: 'mage', level: 12, stars: 3, online: false, ago: card.ago}, 'the level it left with');
  assert.deepEqual(lists(c), [[], [], []]);
  const back = connect('1');
  assert.deepEqual(lists(back), [['2'], [], []], 'the asker hears of it when it is back');
  back.hello({name: 'Mira2', level: 13});
  b.send({t: 'friend_req', to: '3'});
  assert.deepEqual(b.last('friends').friends[0], {id: '1', name: 'Mira2', cls: 'mage', level: 13, stars: 0, online: true, ago: 0});
  // Everything a game needs to follow who is here comes with join / leave.
  clearAll(b);
  back.close();
  assert.equal(b.frames('leave').length, 1);
  assert.equal(b.frames('friends').length, 0);
});

test('friends: at most FRIENDS_MAX friends on either side', () => {
  const {room, connect} = world();
  const a = connect('1').hello(), b = connect('2').hello(), c = connect('3').hello(), d = connect('4').hello();
  const card = {name: 'x', cls: 'mage', level: 1, stars: 0, seen: 0};
  const crowd = Array.from({length: FRIENDS_MAX - 1}, (_, i) => `f${i}`);
  room.importFriends([{id: '1', friends: crowd, asks: [], asked: [], card}, ...crowd.map(id => ({id, friends: ['1'], asks: [], asked: [], card}))]);
  c.send({t: 'friend_req', to: '1'});
  a.send({t: 'friend_req', to: '4'});
  befriend(a, b);
  assert.equal(lists(a)[0].length, FRIENDS_MAX);
  a.send({t: 'friend_answer', from: '3', ok: true});
  assert.equal(a.last('error').code, 'friend_full');
  assert.deepEqual(lists(a)[1], ['3'], 'the ask waits on');
  d.send({t: 'friend_answer', from: '1', ok: true});
  assert.equal(d.last('error').code, 'friend_full', 'the other side is full');
  const e = connect('5').hello();
  e.send({t: 'friend_req', to: '1'});
  a.send({t: 'friend_req', to: '5'});
  assert.deepEqual([e, a].map(x => x.last('error').code), ['friend_full', 'friend_full']);
  a.send({t: 'friend_del', id: 'f0'});
  a.send({t: 'friend_answer', from: '3', ok: true});
  assert.ok(lists(a)[0].includes('3') && lists(a)[0].length === FRIENDS_MAX, 'room again');
});

test('friends: at most FRIEND_ASKS_MAX asks waiting each way, and a loop of asks is stopped', () => {
  const {clock, connect} = world();
  const a = connect('1').hello();
  for (let i = 0; i < FRIEND_ASKS_MAX; i++) {
    const other = connect(`x${i}`).hello();
    a.send({t: 'friend_req', to: other.id});
    connect(`y${i}`).hello().send({t: 'friend_req', to: '1'});
  }
  assert.deepEqual(lists(a).map(l => l.length), [0, FRIEND_ASKS_MAX, FRIEND_ASKS_MAX]);
  assert.equal(a.frames('error').length, 0);
  const b = connect('2').hello();
  a.send({t: 'friend_req', to: '2'});
  assert.equal(a.last('error').code, 'friend_asks_full', 'mine');
  b.send({t: 'friend_req', to: '1'});
  assert.equal(b.last('error').code, 'friend_asks_full', 'theirs');
  a.send({t: 'friend_req', to: 'y0'});
  assert.equal(lists(a)[0].length, 1, 'someone who asked me is still taken');
  // Asking and taking back in a loop: stopped after FRIEND_ASKS_PER_HOUR, for an hour.
  const c = connect('3').hello(), d = connect('4').hello();
  for (let i = 0; i < FRIEND_ASKS_PER_HOUR; i++) {
    c.send({t: 'friend_req', to: '4'});
    c.send({t: 'friend_del', id: '4'});
  }
  assert.equal(c.frames('error').length, 0);
  c.close();
  const again = connect('3').hello();
  again.send({t: 'friend_req', to: '4'});
  assert.equal(again.last('error').code, 'friend_asks_full', 'a new connection does not start the count again');
  pass(clock, 3_600_000, again, d);
  again.send({t: 'friend_req', to: '4'});
  assert.deepEqual(lists(d), [[], ['3'], []]);
});

test('friends: an ask nobody answered in 30 days is dropped, friends stay', () => {
  const {room, clock, connect} = world();
  const a = connect('1').hello(), b = connect('2').hello(), c = connect('3').hello();
  befriend(a, c);
  a.send({t: 'friend_req', to: '2'});
  for (const x of [a, b, c]) x.close();
  clock.t += FRIEND_ASK_KEEP_MS - 60_000;
  const a2 = connect('1').hello(), b2 = connect('2').hello();
  assert.deepEqual([lists(a2), lists(b2)], [[['3'], [], ['2']], [[], ['1'], []]], 'still waiting');
  a2.clear();
  b2.clear();
  pass(clock, 70_000, a2, b2);
  assert.deepEqual([a2.frames('friends').length, b2.frames('friends').length], [1, 1], 'both sides hear of it');
  assert.deepEqual([lists(a2), lists(b2)], [[['3'], [], []], [[], [], []]]);
  b2.send({t: 'friend_answer', from: '1', ok: true});
  assert.equal(b2.last('error').code, 'friend_gone');
  assert.deepEqual([...room.friends.keys()].sort(), ['1', '3']);
  // The month ends while nobody is here: gone from the first list sent.
  b2.send({t: 'friend_req', to: '1'});
  a2.close();
  b2.close();
  clock.t += FRIEND_ASK_KEEP_MS + 1000;
  assert.deepEqual(lists(connect('1')), [['3'], [], []]);
});

test('friends: hostile and malformed frames change nothing', () => {
  const {room, connect} = world();
  const a = connect('1').hello(), b = connect('2').hello(), c = connect('3').hello();
  befriend(a, b);
  c.send({t: 'friend_req', to: '1'});
  const before = kept(room);
  room.friendsChanged.clear();
  clearAll(a, b, c);
  const junk = [undefined, null, '', ' ', 1.5, NaN, true, [], ['2'], {}, {id: '2'}, '\u0000'];
  for (const x of junk) {
    a.send({t: 'friend_req', to: x});
    a.send({t: 'friend_answer', from: x, ok: true});
    a.send({t: 'friend_del', id: x});
    if (x !== true) a.send({t: 'friend_answer', from: '3', ok: x});
  }
  for (const ok of ['true', 1, 0, 'yes']) a.send({t: 'friend_answer', from: '3', ok});
  assert.deepEqual([a, b, c].map(x => x.frames().length), [0, 0, 0]);
  for (const id of ['__proto__', 'constructor', 'x'.repeat(500)]) {
    a.send({t: 'friend_req', to: id});
    a.send({t: 'friend_answer', from: id, ok: true});
    a.send({t: 'friend_del', id});
  }
  assert.ok(a.frames().every(f => f.code === 'friend_gone'));
  // Nobody acts for another: the ask of 3 is to 1, the friendship is of 1 and 2.
  b.send({t: 'friend_answer', from: '3', ok: true, id: '1', you: '1'});
  c.send({t: 'friend_del', id: '2', from: '1'});
  c.send({t: 'friend_answer', from: '1', ok: true});
  assert.deepEqual(kept(room).map(r => ({...r, card: 0})), before.map(r => ({...r, card: 0})));
  assert.equal(room.friendsChanged.size, 0, 'nothing to store');
  // Before its hello a socket can do nothing.
  const d = connect('4');
  d.send({t: 'friend_req', to: '1'});
  assert.equal(room.friends.has('4'), false);
});

test('friends: damaged or one-sided records in the storage are left out', () => {
  const {room, connect} = world();
  const card = {name: 'Mira', cls: 'mage', level: 9, stars: 0, seen: 5000};
  room.importFriends([null, 5, {id: 7, card}, {id: 'x'}, {id: '9', friends: 'no', asks: {}, asked: [['1']], card: {level: 'high'}},
    {id: '1', friends: ['2', '3', '1', 4], asks: [['5', 1000], ['6', 'x']], asked: [], card},
    {id: '2', friends: ['1'], asks: [], asked: [], card},
    {id: '5', friends: [], asks: [], asked: [['1', 1000]], card}]);
  assert.deepEqual(lists(connect('1')), [['2'], ['5'], []]);
  assert.deepEqual([...room.friends.keys()].sort(), ['1', '2', '5']);
  assert.deepEqual([...room.friendsChanged].sort(), ['1', '9'], 'the mended ones are stored again');
  room.importFriends(null);
  assert.equal(room.friends.size, 3);
});

/** A WorldRoom over a storage that outlives it, every write noted; `start()` is a restart. */
function friendsWorld() {
  const clock = {t: 1_000_000};
  const store = new Map();
  const writes = [];
  const fail = {list: false};
  let ctx, dobj;
  const boot = async () => {
    let ready;
    ctx.blockConcurrencyWhile = fn => {ready = fn();};
    dobj = new WorldRoom(ctx, {}, {now: () => clock.t});
    await ready;
  };
  const world = {
    clock, store, writes, fail,
    keys: () => [...store.keys()].filter(k => k.startsWith('friend:')).sort(),
    get dobj() {return dobj;},
    /** Every socket is gone, the storage stays (a deploy). */
    async start() {
      ctx = {
        ...fakeCtx(),
        storage: {
          alarm: null,
          async getAlarm() {return this.alarm;},
          async setAlarm(at) {this.alarm = at;},
          async get(k) {return store.get(k);},
          async put(k, v) {writes.push(k); store.set(k, structuredClone(v));},
          async delete(k) {writes.push(`-${k}`); return store.delete(k);},
          async list({prefix}) {
            if (fail.list) throw new Error('storage');
            return new Map([...store].filter(([k]) => k.startsWith(prefix)));
          },
        },
      };
      await boot();
    },
    /** The object wakes up over the same sockets (hibernation). */
    wake: boot,
    async join(id, name, extra = {}) {
      const ws = fakeWs();
      ctx.acceptWebSocket(ws);
      dobj.accept(ws, id, name.toLowerCase());
      await world.say(ws, {t: 'hello', w: START_UNIX, name, cls: 'mage', level: 5, stars: 0, look: {}, zone: 'meadow', pos: [0, 0, 0], yaw: 0, hp: 1, max_hp: 1, mount: '', ...extra});
      return ws;
    },
    async say(ws, msg) {clock.t += 40; await dobj.webSocketMessage(ws, JSON.stringify(msg));},
    last: ws => ws.sent.filter(f => f.t === 'friends').at(-1),
  };
  return world;
}

test('WorldRoom: friends and asks outlive a restart (storage) and a sleep; empty lists leave no key', async () => {
  const w = friendsWorld();
  await w.start();
  let a = await w.join('1', 'Alice', {level: 30}), b = await w.join('2', 'Bob'), c = await w.join('3', 'Cat');
  assert.deepEqual(w.writes, [], 'nothing is kept of an account without a friend or an ask');
  await w.say(a, {t: 'friend_req', to: '2'});
  await w.say(b, {t: 'friend_answer', from: '1', ok: true});
  await w.say(c, {t: 'friend_req', to: '1'});
  assert.deepEqual(w.keys(), ['friend:1', 'friend:2', 'friend:3']);
  await w.dobj.webSocketClose(a, 1001, 'bye');
  // Asleep and awake again over the same sockets: no frame, the lists are there.
  b.sent.length = 0;
  await w.wake();
  assert.equal(b.sent.filter(f => f.t === 'friends').length, 0);
  await w.say(b, {t: 'friend_req', to: '3'});
  assert.deepEqual([w.last(b).friends.map(f => f.id), w.last(b).asked.map(f => f.id)], [['1'], ['3']]);
  // The object restarts (a deploy).
  await w.start();
  w.clock.t += 60_000;
  b = await w.join('2', 'Bob');
  assert.deepEqual(b.sent.slice(0, 2).map(f => f.t), ['welcome', 'friends']);
  assert.deepEqual(w.last(b).friends, [{id: '1', name: 'Alice', cls: 'mage', level: 30, stars: 0, online: false, ago: 60}]);
  a = await w.join('1', 'Alice');
  assert.deepEqual(w.last(a).asks.map(f => f.id), ['3']);
  await w.say(a, {t: 'friend_answer', from: '3', ok: false});
  await w.say(a, {t: 'friend_del', id: '2'});
  await w.say(b, {t: 'friend_del', id: '3'});
  assert.deepEqual(w.keys(), [], 'nothing left, no key left');
  await w.start();
  assert.deepEqual(w.last(await w.join('2', 'Bob')), {t: 'friends', friends: [], asks: [], asked: []});
});

test('WorldRoom: `state` frames write no friends; a change writes both sides, leaving writes the card', async () => {
  const w = friendsWorld();
  await w.start();
  const a = await w.join('1', 'Alice'), b = await w.join('2', 'Bob'), c = await w.join('3', 'Cat');
  await w.say(a, {t: 'friend_req', to: '2'});
  assert.deepEqual(w.writes.splice(0).sort(), ['friend:1', 'friend:2']);
  await w.say(b, {t: 'friend_answer', from: '1', ok: true});
  assert.deepEqual(w.writes.splice(0).sort(), ['friend:1', 'friend:2']);
  for (let i = 0; i < 100; i++) {
    await w.say(a, {t: 'state', pos: [i, 0, 0], yaw: 0, anim: 'run', hp: 1, max_hp: 1, zone: i % 10 ? 'meadow' : 'forest', mount: ''});
    await w.say(a, {t: 'look', look: {}, level: 6 + i, stars: 1});
    await w.say(a, {t: 'friend_req', to: '2'});
  }
  assert.deepEqual(w.writes, [], 'moving, levelling and asks that change nothing');
  await w.dobj.webSocketClose(a, 1001, 'bye');
  await w.dobj.webSocketClose(c, 1001, 'bye');
  assert.deepEqual(w.writes, ['friend:1']);
  assert.deepEqual(w.store.get('friend:1').card, {name: 'Alice', cls: 'mage', level: 105, stars: 1, seen: w.clock.t});
});

test('WorldRoom: friends that cannot be read are not written over; the alarm reads them again', async () => {
  const w = friendsWorld();
  await w.start();
  let a = await w.join('1', 'Alice'), b = await w.join('2', 'Bob');
  await w.say(a, {t: 'friend_req', to: '2'});
  await w.say(b, {t: 'friend_req', to: '1'});
  const stored = JSON.stringify([...w.store]);
  w.fail.list = true;
  await w.start();
  a = await w.join('1', 'Alice');
  const c = await w.join('3', 'Cat');
  assert.equal(w.last(a), undefined, 'the game is not told of friends there are none of');
  await w.say(a, {t: 'friend_req', to: '3'});
  await w.say(a, {t: 'friend_answer', from: '3', ok: true});
  await w.say(a, {t: 'friend_del', id: '2'});
  await w.dobj.alarm();
  assert.equal(JSON.stringify([...w.store]), stored);
  assert.equal(a.sent.filter(f => f.t === 'error').length, 0);
  w.fail.list = false;
  await w.dobj.alarm();
  assert.deepEqual(w.last(a).friends.map(f => f.id), ['2']);
  assert.deepEqual(w.last(c), {t: 'friends', friends: [], asks: [], asked: []});
  await w.say(a, {t: 'friend_req', to: '3'});
  assert.deepEqual(w.keys(), ['friend:1', 'friend:2', 'friend:3']);
});
