import assert from 'node:assert/strict';
import test from 'node:test';
import { lint, parsePo, placeholders, poLintCheck, sortPo, staticKeys, weaponKeys } from './po_lint.mjs';

const HEAD = 'msgid ""\nmsgstr ""\n"Language: en\\n"\n"Plural-Forms: nplurals=2; plural=(n != 1);\\n"\n';
const po = (body, head = HEAD) => `${head}\n${body}`;
const en = (body, head) => ({ locale: 'en', path: 'en.po', text: po(body, head) });
const code = (src) => [{ path: 'project/boot/x.gd', src }];
const none = { codeFiles: [], tables: [] };
const classes = (issues) => issues.map((i) => i.cls);

test('parsePo reads the header and multi-line entries with escapes', () => {
  const p = parsePo(po('# note\nmsgid "A__B"\nmsgstr ""\n"one\\n"\n"two \\"q\\""\n'));
  assert.equal(p.header['Plural-Forms'], 'nplurals=2; plural=(n != 1);');
  assert.deepEqual(p.entries.map((e) => [e.id, e.str]), [['A__B', 'one\ntwo "q"']]);
});

test('missing: a static key the code names and en.po lacks; prefixes and comments are skipped', () => {
  const src = 'var a = tr(&"MENU__BACK")\nvar b = "RANGE__KIND__" + k\n# tr("NOTE__IN_COMMENT")\nvar c = _t(&"SLICE__GONE", "x")\n';
  const issues = lint({ pos: [en('msgid "MENU__BACK"\nmsgstr "Back"\n')], codeFiles: code(src), tables: [] });
  assert.deepEqual(issues.map((i) => [i.cls, i.key, i.line]), [['missing', 'SLICE__GONE', 4]]);
});

test('weapon: each weapons.json and melee row needs WEAPON__<ID>', () => {
  const tables = [{ weapons: { pistol: {}, 'hand-cannon': {} } }, { weapons: [{ id: 'katana' }] }];
  assert.deepEqual(weaponKeys(tables), ['WEAPON__PISTOL', 'WEAPON__HAND_CANNON', 'WEAPON__KATANA']);
  const issues = lint({ pos: [en('msgid "WEAPON__PISTOL"\nmsgstr "Pistol"\n')], codeFiles: [], tables });
  assert.deepEqual(issues.map((i) => i.key), ['WEAPON__HAND_CANNON', 'WEAPON__KATANA']);
});

test('placeholder: sets compared across locales and between KEY and KEY@joke', () => {
  assert.equal(placeholders('{a} and %d of %.1f, 100%%'), '%.1f %d {a}');
  const cs = { locale: 'cs', path: 'cs.po', text: po('msgid "K__A"\nmsgstr "{wave} vln"\n', HEAD.replace('en', 'cs')) };
  const base = en('msgid "K__A"\nmsgstr "Wave {n}"\n\nmsgid "K__A@joke"\nmsgstr "Damn wave {m}"\n');
  assert.deepEqual(classes(lint({ pos: [base, cs], ...none })), ['placeholder', 'placeholder']);
  const ok = en('msgid "K__A"\nmsgstr "Wave {n}"\n\nmsgid "K__A@joke"\nmsgstr "Damn wave {n}"\n');
  assert.deepEqual(lint({ pos: [ok], ...none }), []);
});

test('plural: only the whitelisted exact GNU strings pass (LOC-03)', () => {
  const bad = HEAD.replace('plural=(n != 1);', 'plural=(n!=1);');
  assert.deepEqual(classes(lint({ pos: [en('msgid "A__B"\nmsgstr "x"\n', bad)], ...none })), ['plural']);
  const missing = 'msgid ""\nmsgstr ""\n"Language: en\\n"\n';
  assert.deepEqual(classes(lint({ pos: [en('msgid "A__B"\nmsgstr "x"\n', missing)], ...none })), ['plural']);
});

test('joke-base: a KEY@joke with no KEY', () => {
  assert.deepEqual(classes(lint({ pos: [en('msgid "A__B@joke"\nmsgstr "x"\n')], ...none })), ['joke-base']);
});

test('duplicate: one msgid twice', () => {
  assert.deepEqual(classes(lint({ pos: [en('msgid "A__B"\nmsgstr "x"\n\nmsgid "A__B"\nmsgstr "y"\n')], ...none })), ['duplicate']);
});

test('--fix sorts the entries by msgid, header first, comments travel with their entry', () => {
  const text = po('# z note\nmsgid "Z__Z"\nmsgstr "z"\n\nmsgid "A__A"\nmsgstr "a"\n');
  const sorted = sortPo(text);
  assert.ok(sorted.startsWith('msgid ""'));
  assert.ok(sorted.indexOf('A__A') < sorted.indexOf('# z note'));
  assert.equal(sortPo(sorted), sorted);
});

test('staticKeys groups every site of a key', () => {
  const keys = staticKeys([{ path: 'a.gd', src: 'x(&"A__B")\ny("A__B")\n' }]);
  assert.deepEqual(keys.get('A__B'), ['a.gd:1', 'a.gd:2']);
});

test('drift: a code fallback that differs from en.po; a ternary pair is not a fallback', () => {
  const src = 'a = resolve(&"K__A", "Hello")\nb = resolve(&"K__B" if on else &"K__C", "x" if on else "y")\n';
  const issues = lint({ pos: [en('msgid "K__A"\nmsgstr "Hi"\n\nmsgid "K__B"\nmsgstr "x"\n\nmsgid "K__C"\nmsgstr "y"\n')], codeFiles: code(src), tables: [] });
  assert.deepEqual(issues.map((i) => [i.cls, i.key, i.line]), [['drift', 'K__A', 1]]);
});

test('the real tree is clean (the plug-in check)', () => {
  const r = poLintCheck();
  assert.deepEqual(r.issues, []);
  assert.equal(r.name, 'po-lint');
});
