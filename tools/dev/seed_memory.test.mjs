// node --test tools/dev/seed_memory.test.mjs
// A lab that plays several seeds in one engine must give each seed the same end alone and in a row. What a boss
// learned of the player (RunMemory, n43) lives as long as the process, so the lab has to clear it before each seed:
// krump_look did not, and from its second seed on it counted a fight nobody could play again (n45 krump-call).
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { test } from 'node:test';
import { PROJECT, walk } from '../lib/repo.mjs';

const OPENS = /\b(?:ArenaSession|GauntletSession|SurvivalSession)\.open\w*\(|\bWaveCase\.new\(/;
const CLEARS = /\bRunMemory\.(?:restore|play)\(/;
/** Labs that read a flag of seeds and meet no boss who remembers, or play one seed a process: the reason. */
const EXEMPT = {
};

const code = (text) => text.split(/\r?\n/).map((l) => l.replace(/(^|\s)#.*$/, '')).join('\n');

/** The labs of `files` ({path: text}) that take seeds, open a fight themselves or through a dev class they name
 *  (two steps deep), and clear nothing on the way. */
export function forgetful(raw) {
  const files = Object.fromEntries(Object.entries(raw).map(([path, text]) => [path, code(text)]));
  const byClass = new Map();
  for (const [path, text] of Object.entries(files)) {
    const name = /^class_name\s+(\w+)/m.exec(text)?.[1];
    if (name) byClass.set(name, path);
  }
  const near = (path) => {
    const seen = new Set([path]);
    let edge = [path];
    for (let step = 0; step < 2; step++) {
      edge = edge.flatMap((p) => [...new Set(files[p].match(/\b[A-Z]\w+\b/g) ?? [])].map((w) => byClass.get(w))
        .concat([...files[p].matchAll(/"res:\/\/(dev\/[^"]+\.gd)"/g)].map((m) => m[1])))
        .filter((p) => p && files[p] !== undefined && !seen.has(p));
      edge.forEach((p) => seen.add(p));
    }
    return [...seen];
  };
  return Object.keys(files).filter((path) => {
    if (!/"--[a-z-]*seeds"/.test(files[path])) return false;
    const all = near(path);
    return all.some((p) => OPENS.test(files[p])) && !all.some((p) => CLEARS.test(files[p]));
  }).sort();
}

test('a lab with a loop of seeds that clears nothing is named; one that clears, itself or in its class, is not', () => {
  const lab = 'class_name Lab\nvar s = args.text("--look-seeds")\nvar f = ArenaSession.open(bus, data, s)\n';
  assert.deepEqual(forgetful({ 'dev/a.gd': lab }), ['dev/a.gd']);
  assert.deepEqual(forgetful({ 'dev/a.gd': `${lab}# RunMemory.restore({})\n` }), ['dev/a.gd'], 'a comment clears nothing');
  assert.deepEqual(forgetful({ 'dev/a.gd': `${lab}RunMemory.restore({})\n` }), []);
  assert.deepEqual(forgetful({ 'dev/b.gd': 'args.text("--seeds")\nTrial.new()\n',
    'dev/c.gd': 'class_name Trial\nRunMemory.restore({})\nGauntletSession.open_street(a)\n' }), []);
});

test('every lab of project/dev that plays several seeds clears what a boss learned', () => {
  const files = Object.fromEntries(walk(join(PROJECT, 'dev'), (n) => n.endsWith('.gd'))
    .map((f) => [relative(PROJECT, f).replace(/\\/g, '/'), readFileSync(f, 'utf8')]));
  assert.ok(files['dev/krump_look/krump_look.gd'], 'the scan sees the labs');
  assert.deepEqual(forgetful(files).filter((p) => !EXEMPT[p]), []);
});
