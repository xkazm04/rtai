// The const-packed-read lint check (n45 crash-trace). Run: node --test tools/lint/checks/const-packed-read.test.mjs
import assert from 'node:assert/strict';
import test from 'node:test';
import { ROOT } from '../../lib/repo.mjs';
import { check, find } from './const-packed-read.mjs';

const lines = (files) => find(files).map((i) => /^(.*?:\d+): `(.*?)`: /.exec(i).slice(1).join(' '));
const FINE = 'class_name Views\nconst FINE: Dictionary[String, PackedInt32Array] = {"p70": [0, 1]}\n';

test('the read that brought the engine down is named, in its own file and through its class', () => {
  assert.deepEqual(lines({ 'a.gd': `${FINE}static func f(art: String) -> PackedInt32Array:\n\treturn FINE[art]\n`,
    'b.gd': 'func g(k: String) -> bool:\n\treturn Views.FINE[k].has(3)\n' }), ['a.gd:4 FINE[', 'b.gd:2 Views.FINE[']);
  assert.match(find({ 'a.gd': `${FINE}var x = FINE[k]\n` })[0], /reads foreign memory .* use `\.get\(key\)` or make it a `static var`/);
});

test('safe reads pass: .get, a literal key, has, the loop over keys, comments, strings, another name', () => {
  assert.deepEqual(lines({ 'a.gd': `${FINE}func f(k: String) -> void:\n\tvar a = FINE.get(k)\n\tvar b = FINE["p70"]\n\tvar c = FINE[&"p70"]\n\tif FINE.has(k):  # not FINE[k]\n`
    + '\t\tprint("FINE[k]", MY_FINE[k], other.FINE[k])\n\tfor key: String in FINE:\n\t\tpass\n' }), []);
});

test('an array of packed arrays: by index and in a loop; packed consts by name inside it are what they say', () => {
  const raw = 'const LOOKS: Array[PackedStringArray] = [\n\t["a", "b"],\n]\nfunc f(i: int) -> void:\n\tprint(LOOKS[i], LOOKS[0])\n\tfor l: PackedStringArray in LOOKS:\n\t\tpass\n';
  assert.deepEqual(lines({ 'a.gd': raw }), ['a.gd:5 LOOKS[', 'a.gd:6 for l: PackedStringArray in LOOKS:']);
  assert.deepEqual(lines({ 'a.gd': raw.replace('["a", "b"],', 'ONE, TWO,') }), []);
});

test('what converts well is left alone: floats, names, a static var, a const of plain arrays', () => {
  assert.deepEqual(lines({ 'a.gd': 'const A: Dictionary[String, float] = {"a": 3}\nconst B: Dictionary[String, Array] = {"a": [1]}\n'
    + 'static var C: Dictionary[String, PackedInt32Array] = {"a": [1]}\nconst D: PackedInt32Array = [1]\nvar x = [A[k], B[k], C[k], D[i]]\n' }), []);
});

test('the guard: no script of this tree reads one so', () => {
  assert.deepEqual(check({ scope: null, root: ROOT }).issues, []);
});
