// Sheet census core (05 GA-11): which PNGs the game draws for a kind, and from where.
// Pure functions over a file map ({relPath: text}) and a PNG path list, so tests use fixtures.
import { basename } from 'node:path';

// Kind id -> the filename stems its art uses (from data/tables/enemies.json ids and the art names).
export const KINDS = {
  patrol_cop: ['cop_patrol'],
  riot_cop: ['cop_riot', 'riot_shield'],
  swat: ['swat'],
  robot_thug: ['robot_thug'],
  robot_gunner: ['robot_gunner'],
  contractor: ['contractor'],
  rocket_trooper: ['rocket_trooper'],
  sentry_turret: ['sentry_turret'],
  shield_robot: ['shield_robot'],
  war_machine: ['war_machine'],
  sergeant_mulroney: ['sergeant_mulroney'],
  appliance_warden: ['appliance_warden'],
  rivet: ['rivet'],
};

const ALIASES = { patrol: 'patrol_cop', riot: 'riot_cop', thug: 'robot_thug', gunner: 'robot_gunner',
  rocket: 'rocket_trooper', turret: 'sentry_turret', shield: 'shield_robot', war: 'war_machine',
  mulroney: 'sergeant_mulroney', warden: 'appliance_warden' };

export function kindOf(name) {
  const id = ALIASES[name] ?? name;
  return KINDS[id] ? id : null;
}

// True when a PNG basename belongs to the kind: `<stem>_...`, `<stem>.png` or the plan corpse `dead_<stem>`.
export function ownsFile(kind, file) {
  const name = basename(file);
  return KINDS[kind].some((stem) => name.startsWith(`${stem}_`) || name === `${stem}.png`
    || name.startsWith(`dead_${stem}.`) || name.startsWith(`dead_${stem}_`));
}

export function pitchOf(file) {
  const m = /(?:^|\/)(p70|p55|plan|held_55)\//.exec(file);
  return m ? m[1].replace('held_55', 'p55') : 'any';
}

const LITERAL = /"([^"\n]*\.png)"/g;
const CONST_DEF = /^(?:const|static var|var)\s+(\w+)\s*(?::\s*String)?\s*:?=\s*"([^"\n]*)"/;
const CLASS_NAME = /^class_name\s+(\w+)/m;
// `HEAD + "x.png"` or `HEAD + expr + "x.png"` (the expr becomes a %s).
const CONCAT = /([A-Za-z_][\w.]*)\s*\+\s*(?:[^"+\n]+?\s*\+\s*)?"([^"\n]*\.png)"/g;

// String constants per script: `NAME` (file-local) and `ClassName.NAME` (global).
export function constTable(files) {
  const table = { global: {}, local: {} };
  for (const [path, text] of Object.entries(files)) {
    if (!path.endsWith('.gd')) continue;
    const cls = CLASS_NAME.exec(text)?.[1];
    const local = {};
    for (const line of text.split('\n')) {
      const m = CONST_DEF.exec(line);
      if (!m) continue;
      local[m[1]] = m[2];
      if (cls) table.global[`${cls}.${m[1]}`] = m[2];
    }
    table.local[path] = local;
  }
  return table;
}

// Every .png string a script names, with constant prefixes resolved: [{src, line, text}].
export function scriptRefs(path, text, consts) {
  const refs = [];
  text.split('\n').forEach((line, i) => {
    const seen = new Set();
    for (const m of line.matchAll(CONCAT)) {
      const head = consts.local[path]?.[m[1]] ?? consts.global[m[1]];
      if (head === undefined) continue;
      const middle = /\+[^"+]+\+/.test(m[0]) ? '%s' : '';
      refs.push({ src: `${path}:${i + 1}`, text: head + middle + m[2] });
      seen.add(m.index + m[0].length - m[2].length - 2);
    }
    for (const m of line.matchAll(LITERAL)) {
      if (seen.has(m.index)) continue;
      // A bare suffix (`"_flail_burn_hit.png"` in a .replace) selects every sheet ending with it.
      const text = /^_[a-z0-9_]{3,}\.png$/.test(m[1]) ? `%s${m[1]}` : m[1];
      refs.push({ src: `${path}:${i + 1}`, text });
    }
  });
  return refs;
}

// Every .png string value in a JSON table, with its key path: [{src, line: keyPath, text}].
export function tableRefs(path, data) {
  const refs = [];
  const walk = (node, keys) => {
    if (typeof node === 'string') {
      if (node.endsWith('.png')) refs.push({ src: `${path}:${keys.join('.')}`, text: node, keys });
    } else if (Array.isArray(node)) {
      node.forEach((v, i) => walk(v, [...keys, typeof v === 'object' && v?.id ? v.id : String(i)]));
    } else if (node && typeof node === 'object') {
      for (const [k, v] of Object.entries(node)) walk(v, [...keys, k]);
    }
  };
  walk(data, []);
  return refs;
}

function escapeRe(s) {
  return s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

// How a reference string selects a PNG: 'exact' (names it), 'template' (%s/%d) or null.
export function matchKind(ref, file) {
  const name = basename(file);
  const text = ref.replace(/^res:\/\//, '');
  if (text.includes('/') ? text === file || file.endsWith(`/${text}`) : text === name) return 'exact';
  if (!/%[sd]/.test(text)) return null;
  const stem = basename(text);
  if (stem.replace(/%[sd]/g, '').replace(/[_.]|png/g, '').length < 3) return null;
  const re = new RegExp(`^${escapeRe(stem).replace(/%[sd]/g, '[a-z0-9_]+')}$`);
  return re.test(name) ? 'template' : null;
}

// The role a reference gives a sheet: the table key path without pitch keys, or the script name.
export function roleOf(ref) {
  if (ref.keys) {
    const keys = ref.keys.filter((k) => !/^(p70|p55|\*|grids|cells|\d+)$/.test(k));
    return `${basename(ref.src.split(':')[0], '.json')}:${keys.join('.')}`;
  }
  return basename(ref.src.split(':')[0], '.gd');
}

// The census: every PNG of the kind with the references that select it.
export function census(kind, pngs, refs, pitch = null) {
  const rows = [];
  for (const file of pngs.filter((f) => ownsFile(kind, f)).sort()) {
    const p = pitchOf(file);
    if (pitch && p !== `p${pitch}` && p !== 'any' && p !== 'plan') continue;
    const by = [];
    for (const ref of refs) {
      const keyPitch = ref.keys?.find((k) => k === 'p70' || k === 'p55');
      if (keyPitch && p !== 'any' && keyPitch !== p) continue;
      const how = matchKind(ref.text, file);
      if (how) by.push({ how, role: roleOf(ref), src: ref.src });
    }
    by.sort((a, b) => (a.how === b.how ? a.src.localeCompare(b.src) : a.how === 'exact' ? -1 : 1));
    rows.push({ file, pitch: p, reached: by.length > 0, by });
  }
  return rows;
}
