// n33 foes: pools gtai.foes-kinds/1 run files (res://dev/foes_n33/kind_probe) into one row per
// enemy kind: the share of alive ticks in each behaviour class (with the per-seed sd), the distance
// band to Rivet, first release, release and damage rates, lifetime and deaths. Pure: no I/O.

export const SCHEMA = 'gtai.foes-kinds/1';
export const CLASSES = ['flee', 'tell', 'fire', 'cover', 'flank', 'close', 'back', 'hold'];

const round = (x, d = 3) => (Number.isFinite(x) ? Math.round(x * 10 ** d) / 10 ** d : null);

/** Nearest-rank percentile of a list (null when empty). */
export function pct(list, q) {
  if (!list.length) return null;
  const s = [...list].sort((a, b) => a - b);
  return s[Math.min(s.length - 1, Math.max(0, Math.ceil(q * s.length) - 1))];
}

/** Percentile of a histogram of `bin`-wide bins, as the bin's centre. */
export function histPct(hist, bin, q) {
  const total = hist.reduce((a, b) => a + b, 0);
  if (!total) return null;
  let seen = 0;
  for (let i = 0; i < hist.length; i++) {
    seen += hist[i];
    if (seen >= q * total) return round((i + 0.5) * bin, 2);
  }
  return null;
}

/** Sample standard deviation (0 for fewer than two values). */
export function sd(xs) {
  if (xs.length < 2) return 0;
  const m = xs.reduce((a, b) => a + b, 0) / xs.length;
  return Math.sqrt(xs.reduce((a, x) => a + (x - m) ** 2, 0) / (xs.length - 1));
}

function emptyPool() {
  return { n: 0, alive_ticks: 0, stun_ticks: 0, side_ticks: 0, counts: Object.fromEntries(CLASSES.map((c) => [c, 0])),
    hist: [], bin: 0.5, first: [], never: 0, releases: 0, damage: 0, life: [], survived: 0, removed: 0, causes: {},
    deathM: [], perSeed: [], rush: 0, answered: 0, freeKills: 0, backNear: 0, closeStrikes: 0 };
}

function addKind(p, k, seed) {
  p.n += k.n; p.alive_ticks += k.alive_ticks; p.stun_ticks += k.stun_ticks ?? 0; p.side_ticks += k.side_ticks ?? 0;
  for (const c of CLASSES) p.counts[c] += k.counts[c] ?? 0;
  p.bin = k.dist_bin_m ?? p.bin;
  k.dist_hist.forEach((v, i) => { p.hist[i] = (p.hist[i] ?? 0) + v; });
  p.first.push(...k.first_release_s); p.never += k.never_released; p.releases += k.releases;
  p.damage += k.damage_to_rivet; p.life.push(...k.life_s); p.survived += k.survived; p.removed += k.removed ?? 0;
  for (const [c, v] of Object.entries(k.death_causes)) p.causes[c] = (p.causes[c] ?? 0) + v;
  p.deathM.push(...k.death_m);
  p.rush += k.rush_entries ?? 0; p.answered += k.rush_answered ?? 0; p.freeKills += k.rush_free_kills ?? 0;
  p.backNear += k.back_near_ticks ?? 0; p.closeStrikes += k.close_strikes ?? 0;
  if (k.alive_ticks > 0) p.perSeed.push({ seed, shares: Object.fromEntries(CLASSES.map((c) => [c, (k.counts[c] ?? 0) / k.alive_ticks])) });
}

function row(kind, p, hz) {
  const aliveS = p.alive_ticks / hz;
  const share = (c) => (p.alive_ticks ? p.counts[c] / p.alive_ticks : 0);
  return {
    kind, n: p.n, alive_s: round(aliveS, 1), seeds: p.perSeed.length,
    shares: Object.fromEntries(CLASSES.map((c) => [c, round(share(c), 4)])),
    share_sd: Object.fromEntries(CLASSES.map((c) => [c, round(sd(p.perSeed.map((s) => s.shares[c])), 4)])),
    side_share: round(p.alive_ticks ? p.side_ticks / p.alive_ticks : 0, 4),
    stun_share: round(p.alive_ticks ? p.stun_ticks / p.alive_ticks : 0, 4),
    dist_m: { p10: histPct(p.hist, p.bin, 0.1), p50: histPct(p.hist, p.bin, 0.5), p90: histPct(p.hist, p.bin, 0.9) },
    first_release_p50_s: pct(p.first, 0.5), released_any: p.first.length, never_released: p.never,
    releases_per_s: round(aliveS ? p.releases / aliveS : 0), damage_per_min: round(aliveS ? (p.damage * 60) / aliveS : 0),
    life_p50_s: pct(p.life, 0.5), deaths: p.life.length, survived: p.survived, removed: p.removed,
    death_causes: Object.fromEntries(Object.entries(p.causes).sort((a, b) => b[1] - a[1])),
    death_m_p50: pct(p.deathM, 0.5),
    ...rushCols(p),
    per_seed: p.perSeed,
  };
}

/** wk 04 AI-01: rush entries and what came of them (shares of entries), back-turned share of alive ticks. */
export function rushCols(p) {
  const of = (x) => (p.rush ? round(x / p.rush, 4) : null);
  return { rush_n: p.rush, rush_answered: of(p.answered), rush_free_kill: of(p.freeKills),
    back_near: round(p.alive_ticks ? p.backNear / p.alive_ticks : 0, 4), close_strikes: p.closeStrikes };
}

/** Pools run files into { kinds: [...], waves: {reached, seeds}, runs: [...] }. */
export function aggregate(runs) {
  const pools = new Map();
  let hz = 60;
  let unattributed = 0;
  for (const r of runs) {
    hz = r.tick_hz ?? hz;
    unattributed += r.unattributed_damage ?? 0;
    for (const [kind, k] of Object.entries(r.kinds)) {
      if (!pools.has(kind)) pools.set(kind, emptyPool());
      addKind(pools.get(kind), k, r.seed);
    }
  }
  const kinds = [...pools].map(([kind, p]) => row(kind, p, hz)).sort((a, b) => b.alive_s - a.alive_s);
  const top = Math.max(0, ...runs.map((r) => r.wave_reached));
  const reached = {};
  for (let w = 1; w <= top; w++) reached[w] = runs.filter((r) => r.wave_reached >= w).length;
  return {
    schema: 'gtai.foes-kinds-pool/1', runs: runs.length, unattributed_damage: round(unattributed),
    waves: { reached, died: runs.filter((r) => !r.alive).map((r) => ({ seed: r.seed, wave: r.death_wave })) },
    per_run: runs.map((r) => ({ seed: r.seed, profile: r.profile, wave_reached: r.wave_reached, alive: r.alive, ticks: r.ticks })),
    kinds,
  };
}

const pc = (x) => (x == null ? '-' : `${Math.round(x * 100)}`);
const num = (x, d = 1) => (x == null ? '-' : Number(x).toFixed(d));

/** The kinds.md body: method paragraph (meta.method), waves reached, one row per kind. */
export function markdown(sum, meta = {}) {
  const head = `| kind | n | alive s | ${CLASSES.join(' | ')} | side | dist p10/p50/p90 m | first rel p50 s | rel/s | dmg/min | life p50 s | deaths by cause | death m p50 | rush n | answered % | free kill % | back near % |`;
  const sep = '|' + ' --- |'.repeat(head.split('|').length - 2);
  const lines = [`# Foe kinds: what each kind does (${meta.title ?? 'base'})`, '', ...(meta.method ? [meta.method, ''] : [])];
  lines.push(`Runs: ${sum.runs}. Waves reached (seeds reaching wave n): ` +
    Object.entries(sum.waves.reached).map(([w, c]) => `${w}: ${c}`).join(', ') + '.', '');
  lines.push('Class cells are % of alive ticks, then the per-seed sd in points (`share ±sd`).', '', head, sep);
  for (const k of sum.kinds) {
    const shares = CLASSES.map((c) => `${pc(k.shares[c])} ±${pc(k.share_sd[c])}`).join(' | ');
    const causes = Object.entries(k.death_causes).map(([c, v]) => `${c} ${v}`).join(', ') || '-';
    lines.push(`| ${k.kind} | ${k.n} | ${num(k.alive_s, 0)} | ${shares} | ${pc(k.side_share)} | ${num(k.dist_m.p10)}/${num(k.dist_m.p50)}/${num(k.dist_m.p90)} | ` +
      `${num(k.first_release_p50_s, 2)} (${k.released_any} of ${k.released_any + k.never_released}) | ${num(k.releases_per_s, 2)} | ${num(k.damage_per_min, 2)} | ` +
      `${num(k.life_p50_s)} | ${causes} | ${num(k.death_m_p50)} | ${k.rush_n} | ${pc(k.rush_answered)} | ${pc(k.rush_free_kill)} | ${pc(k.back_near)} |`);
  }
  lines.push('', `Unattributed damage to Rivet (no foe kind could be named): ${sum.unattributed_damage}.`);
  return lines.join('\n') + '\n';
}
