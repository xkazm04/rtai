// Table-stage integration fixture. These two generic human cards use the single-gait controller.
// Stage-specific damage tests use the original human/robot fixture in fixture.mjs.
import { inputs as baseInputs } from './fixture.mjs';
export { register } from './fixture.mjs';

export function inputs(over = {}) {
  const archetypes = {};
  for (const id of ['cop', 'bot']) {
    const pitch = { armed_walk: `${id}_walk.png`, attack: `${id}_attack.png`, hit: `${id}_hit.png`, fall: `${id}_fall.png` };
    archetypes[id] = { id, enabled: true, p70: pitch, p55: pitch };
  }
  const inp = baseInputs({ ...over, tables: {
    cast_cards: { archetypes }, enemies: { squad: { gait: 'legacy' } }, ...over.tables,
  } });
  inp.enemies[1].body = 'human';
  inp.art.p55.add('cop_hit.png').add('bot_hit.png');
  return inp;
}
