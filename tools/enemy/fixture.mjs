// Test fixture for the enemy register: a two-kind world (a human cop, a robot) built in memory.
import { STAGE_IDS, judgeOf } from './merge.mjs';

export const TYPES = {
  all: ['pierce', 'slash', 'rend', 'blunt', 'electric', 'plasma', 'fire', 'blast'],
  map: { pistol: 'pierce', katana: 'slash', burn: 'fire', electric_shutdown: 'electric' },
};

export function types() {
  const typeOf = (id) => TYPES.map[id] ?? '';
  return { all: TYPES.all, typeOf, dealt: new Set(Object.values(TYPES.map)) };
}

export const allPass = () => Object.fromEntries(STAGE_IDS.map((s) => [s, { state: 'pass', ...(judgeOf(s) === 'hand' ? { evidence: 'x.md' } : {}) }]));

export function register(over = {}) {
  return {
    kinds: [
      { art: 'cop', id: 'cop', stages: allPass(), status: 'deployed' },
      { art: 'bot', id: 'bot', stages: allPass(), status: 'deployed' },
    ],
    schema: 'gtai.enemy_register/1',
    spawners: [{ id: 'g', rule: 'roster', table: 'gauntlet' }],
    stages: STAGE_IDS.map((id) => ({ how: 'h', id, judge: judgeOf(id), title: id })),
    ...over,
  };
}

export function inputs(over = {}) {
  const tables = {
    gauntlet: { roster_exclude: [], tier_map: {}, tier_unlock_wave: [1, 3] },
    enemies: { squad: { signature: 'none' } },
    ...(over.tables ?? {}),
  };
  return {
    register: register(),
    enemies: [
      { body: 'human', doc: 'd', hit_fx: 'blood', hp: 1, id: 'cop', signature: { kind: 'peek' }, speed_mps: 3, tier: 1, weapon: 'pistol' },
      { body: 'robot', doc: 'd', hit_fx: 'sparks', hp: 6, id: 'bot', signature: { kind: 'charge' }, speed_mps: 0, tier: 2, weapon: 'claw' },
    ],
    enemyWeapons: { claw: {}, pistol: {} },
    kills: [
      { id: 'pistol_snap', style: 'snap', variants: { cop: {} }, weapon: 'pistol' },
      { id: 'burn_char', style: 'burn', weapon: 'burn' },
      { id: 'electric_shutdown', style: 'shutdown', variants: { bot: {} }, weapon: 'electric_shutdown' },
    ],
    art: {
      p70: new Set(['cop_walk.png', 'cop_run.png', 'cop_attack.png', 'cop_hit.png', 'cop_fall.png', 'bot_attack.png', 'bot_hit.png', 'bot_fall.png']),
      p55: new Set(['cop_walk.png', 'cop_run.png', 'cop_attack.png', 'cop_fall.png', 'bot_attack.png', 'bot_fall.png']),
    },
    audioWeapons: new Set(['pistol', 'claw']),
    types: types(),
    table: (name) => tables[name] ?? null,
    ...over,
  };
}
