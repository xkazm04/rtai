#!/usr/bin/env node
// Working renders live under build. A checked-in manifest can republish the
// identical local collection without another generation request.
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';

export const sets = [
  { id: 'M', name: 'Shift Change', label: 'The syndicate', code: '01', color: '#e5afff',
    question: 'Where does Rivet accept his first contract?', prior: '26.png' },
  { id: 'F', name: 'Switchyard', label: 'Factory sabotage', code: '07', color: '#ffac79',
    question: 'What does Rivet see when the plant goes up?', prior: '32.png' },
  { id: 'A', name: 'Air Mail', label: 'Air war', code: '10', color: '#8de8ff',
    question: 'What kind of airspace should the military control?', prior: '2730.png' },
  { id: 'L', name: 'Last Exit', label: 'City rampage', code: '04', color: '#d8ed75',
    question: 'What makes a city race feel out of control?', prior: '405.png' },
];
const build = join(ROOT, 'build/after');
const manifest = 'art_src/after_hours.manifest.json';

export function artPath(id) {
  if (!/^[MFAL](0[1-9]|10)$/.test(id)) throw Error('Invalid brief ID');
  return 'build/after/art/' + id + '.png';
}

export function scan(bytes) {
  if (bytes.length < 24 || bytes.toString('hex', 0, 8) !== '89504e470d0a1a0a' ||
      bytes.toString('ascii', 12, 16) !== 'IHDR') throw Error('Expected PNG artwork');
  const width = bytes.readUInt32BE(16);
  const height = bytes.readUInt32BE(20);
  if (width <= height || height < 600) throw Error('Expected a wide game frame');
  return { width, height, sha256: createHash('sha256').update(bytes).digest('hex') };
}

export function collect(briefs, read, partial = false) {
  const ids = new Set();
  const hashes = new Set();
  const images = [];
  for (const { id, name, approach, prompt, sha256 } of briefs) {
    const file = artPath(id);
    if (ids.has(id) || !name || !approach || !prompt) throw Error('Invalid concept ' + id);
    ids.add(id);
    const bytes = read(file);
    if (partial && !bytes) continue;
    if (!bytes) throw Error('Restore ' + file + ' from the local art collection');
    const info = scan(bytes);
    if (sha256 && info.sha256 !== sha256) throw Error('Changed artwork ' + id);
    if (hashes.has(info.sha256)) throw Error('Duplicate artwork ' + id);
    hashes.add(info.sha256);
    images.push({ id, name, approach, prompt, file, ...info });
  }
  if (ids.size !== 40 || !images.length) throw Error('Expected ten briefs per setting and at least one render');
  return images;
}

export function publish(mode = '') {
  if (!['', '--draft'].includes(mode)) throw Error('Unknown art mode');
  const briefs = mode ? sets.flatMap(s => readJson(join(build, s.id + '.json'))) : readJson(join(ROOT, manifest)).images;
  const images = collect(briefs, file => existsSync(join(ROOT, file)) && readFileSync(join(ROOT, file)), mode === '--draft');
  const groups = sets.map(s => {
    const old = '../studio/cuts/02/' + s.code + '/' + s.prior;
    return { ...s, prior: existsSync(join(build, old)) ? old : null };
  });
  const data = { groups, images: images.map(({ id, name, approach, width, height }) =>
    ({ id, name, approach, width, height, file: 'art/' + id + '.png' })) };
  const src = readFileSync(new URL('./after_art.html', import.meta.url), 'utf8');
  const html = src.replace('/* ART_DATA */', () => JSON.stringify(data).replaceAll('<', '\\u003c'));
  mkdirSync(build, { recursive: true });
  const target = join(build, 'index.html');
  writeFileSync(join(build, 'prompts.json'), JSON.stringify(images, null, 2) + '\n');
  writeFileSync(target, html);
  console.log(target, images.length + ' concepts');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) publish(process.argv[2]);
