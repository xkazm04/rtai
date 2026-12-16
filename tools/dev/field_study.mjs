import { mkdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, readJson } from '../lib/repo.mjs';
import { runGodot } from '../lib/godot.mjs';

export function summarize(rows) {
  const wins = rows.filter(r => r.outcome === 'win').length;
  const locks = rows.filter(r => r.vault >= 3).length;
  const pairs = rows.filter(r => r.removed.length).map(r => {
    const base = rows.find(b => b.offer === r.offer && b.night === r.night &&
      b.timing === r.timing && b.trade === -1);
    if (!base) throw Error('Missing matching control');
    return [base.outcome, r.outcome].join('/');
  });
  const count = key => pairs.filter(v => v === key).length;
  return { runs: rows.length, wins, locks, traded: pairs.length,
    saved: count('loss/win'), lost: count('win/loss') };
}

export async function study(id) {
  if (id !== '09') throw Error('Available rule study is 09');
  const dir = join(ROOT, 'build/field/09');
  mkdirSync(dir, { recursive: true });
  const file = join(dir, 'study.json');
  const start = Date.now() - 1000;
  const out = await runGodot(['res://dev/field/rewire/study.tscn'], {
    name: 'field-study-09', stopOn: /^(?:SCRIPT |SHADER )?ERROR:/, timeoutMs: 120000,
  });
  if (out.status || out.status == null || statSync(file).mtimeMs < start) throw Error(out.out.slice(-1300));
  const result = readJson(file);
  if (result.schema !== 'gtai.rewire_study/1' || result.rows.length !== 150 ||
    result.rows.some(r => !['win', 'loss'].includes(r.outcome))) throw Error('Incomplete rules matrix');
  const bank = result.rows.filter(r => r.offer === -2);
  const attack = result.rows.filter(r => r.offer !== -2);
  console.table({ attack: summarize(attack), bank: summarize(bank) });
  console.log(file);
}
