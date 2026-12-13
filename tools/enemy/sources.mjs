// What the register reads, in two halves. loadTables() reads only code and data (project/, tools/):
// lint runs it on every commit. loadEvidence() reads the judged evidence the register's stages name
// (react matrix, judges' answers, tell stills, TTK): only `register.mjs` runs it, because evidence/**
// is inert for the evidence kinds (tools/evidence/scope.mjs) and lint is one of them.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { loadTypes } from './types.mjs';

export const REGISTER = 'project/data/tables/enemy_register.json';
export const ENEMIES = 'project/data/tables/enemies.json';
export const KILLS = 'project/data/tables/signature_kills.json';
export const ART = 'project/features/characters/art/view';
export const STAGE_AUDIO = 'project/features/audio/stage_audio.gd';
export const NEW_FOE_SOUND = 'project/features/combat/foes/new_foe_sound.gd';
export const PITCHES = ['p70', 'p55'];

const json = (root, path) => JSON.parse(readFileSync(join(root, path), 'utf8'));
const maybeJson = (root, path) => (existsSync(join(root, path)) ? json(root, path) : null);
const pngs = (dir) => (existsSync(dir) ? new Set(readdirSync(dir).filter((n) => n.endsWith('.png'))) : new Set());

/** The hostile weapons StageAudio.shot_cue gives a cue of their own (`not s.from_rivet and s.weapon == &"x"`). */
export function hostileCueWeapons(src) {
  const out = new Set();
  for (const m of src.matchAll(/not s\.from_rivet and s\.weapon == &"([\w-]+)"/g)) out.add(m[1]);
  return out;
}

/** The n39 street kinds' weapons with a strike cue of their own (NewFoeSound.WEAPON_CUES: `&"weapon": CUE`). */
export function ownCueWeapons(src) {
  const block = /WEAPON_CUES[^{]*\{([^}]*)\}/.exec(src)?.[1] ?? '';
  return new Set([...block.matchAll(/&"([\w-]+)":/g)].map((m) => m[1]));
}

/** Code and data only (lint-safe). `register` overrides the table (tests, the first build). */
export function loadTables(root, register = json(root, REGISTER)) {
  const enemies = json(root, ENEMIES);
  const audioPath = join(root, STAGE_AUDIO);
  return {
    root,
    register,
    enemies: enemies.archetypes,
    enemyWeapons: enemies.weapons,
    kills: json(root, KILLS).kills,
    art: Object.fromEntries(PITCHES.map((p) => [p, pngs(join(root, ART, p))])),
    audioWeapons: existsSync(audioPath) ? hostileCueWeapons(readFileSync(audioPath, 'utf8')) : new Set(),
    ownCueWeapons: existsSync(join(root, NEW_FOE_SOUND)) ? ownCueWeapons(readFileSync(join(root, NEW_FOE_SOUND), 'utf8')) : new Set(),
    types: loadTypes(root, register.route_types ?? {}),
    table: (name) => maybeJson(root, `project/data/tables/${name}.json`),
  };
}

/** answers_<form>*.json in `dir` -> [{img: kind}] (silhouette packs: n = flat black, g = grey). */
function answerFiles(root, dir, prefix) {
  const abs = join(root, dir);
  if (!existsSync(abs)) return null;
  const names = readdirSync(abs).filter((n) => n.startsWith(prefix) && n.endsWith('.json')).sort();
  return names.map((n) => ({ file: `${dir}/${n}`, answers: json(root, `${dir}/${n}`) }));
}

/** The judged evidence each evidence stage names in its `source` (null where the file is missing). */
export function loadEvidence(root, register) {
  const src = Object.fromEntries(register.stages.map((s) => [s.id, s.source]));
  const pack = (dir, prefix) => {
    const key = dir && maybeJson(root, `${dir}/key.json`);
    return key ? { dir, key, judges: answerFiles(root, dir, prefix) ?? [] } : null;
  };
  return {
    matrix: src.react_matrix ? maybeJson(root, src.react_matrix) : null,
    matrixPath: src.react_matrix,
    silhouette: pack(src.silhouette, 'answers_n'),
    dots: pack(src.dots, 'answers_'),
    tells: src.tells ? maybeJson(root, src.tells) : null,
    tellsPath: src.tells,
    ttk: src.ttk_band ? maybeJson(root, src.ttk_band) : null,
    ttkPath: src.ttk_band,
  };
}
