#!/usr/bin/env node
// Developer side missions. Capture and live pacing are intentionally separate runs.
import { mkdirSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { prepareFilmProject } from '../art/prologue_yard_film.mjs';
import { runGodot } from '../lib/godot.mjs';
import { ROOT, readJson } from '../lib/repo.mjs';
import { encode } from './boss3d_movie.mjs';
import { pacing } from './boss3d.mjs';

export const directions = { '01': 'M09', '07': 'F10', '10': 'A02', '04': 'L05' };
export const jobs = [["01","shift","Shift Change","Party cRPG","night_shift","Win a mob contract and decide who takes the fall for Theo’s sale."],
  ["02","relay","Relay Run","First-person chase","relay_run","Recover the stolen relay on a speeding cargo train."],
  ["03","cloud","Cloudbreak","Command JRPG","cloudbreak","Defend the mail carrier from a solar manta."],
  ["04","exit","Last Exit","Arcade driving","last_exit","Beat both rivals or buy the result with 24 crowns."],
  ["05","minutes","Missing Minutes","Point-and-click mystery","missing_minutes","Find out how a suitcase left before it arrived."],
  ["06","silent","Silent Manifest","Turn-based tactics","silent_manifest","Steal the records and escape the yard before the alarm closes the way out."],
  ["07","switchyard","Switchyard","Precision platformer","switchyard","Escape the sabotaged factory with a detonator and six possible witnesses."],
  ["08","dock","Dockstrike","Combat RTS","dockstrike","Lead the barricade robots and break the military radio blockade."],
  ["09","rewire","Rewire","Tactical deck-builder","ghost_circuit","Cross the hexes to break the dealer or open the vault."],
  ["10","mail","Blackout Overpass","Air combat","air_mail","Fight the interceptors and shoot down their ace over the expressway."]];
// The December 16 captures and their original 60 s cut predate playable Dockstrike.
export const firstBoard = jobs.filter(([id]) => id !== '08');
const usage = 'node tools/dev/field.mjs [play [id] | walk | tour | check id | bench id | bench-board id | bench-120 id | study id | review id | play-stills id | film id | clean-review id | clean-film id | clean-4k id | page [hour]]';
const root = join(ROOT, 'build/field');

export function live(log) {
  const { intervals, px } = log;
  const sample = { schema: 'gtai.boss3d_intervals/1', usec: { 'field-run': intervals }, px };
  return pacing(sample, [{ id: 'field' }], ['run'])['field-run'];
}

export function valid(log) {
  return log?.schema === 'gtai.field_run/1' && log.outcome === 'win' &&
    Number.isInteger(log.ticks) && log.ticks >= 3600 && log.ticks <= 10800;
}

export function cleanCapture(mode, id) {
  const clean = ['clean-review', 'clean-film', 'clean-4k'].includes(mode);
  if (clean && !['01', '02', '04', '06', '10'].includes(id)) throw Error('No HUD-free camera for ' + id);
  return clean;
}

async function main([mode = 'play', id = '', ...extra]) {
  if (extra.length) throw Error(usage);
  if (mode === 'study') {
    const { study } = await import('./field_study.mjs');
    return study(id);
  }
  if (mode === 'page') {
    const { publish } = await import('./field_page.mjs');
    return console.log(publish(root, id));
  }
  const clean = cleanCapture(mode, id);
  const poster = mode === 'clean-4k';
  const liveStills = mode === 'play-stills';
  if (clean) mode = poster ? 'review' : mode.slice(6);
  const highRate = mode === 'bench-120';
  const fromBoard = highRate || mode === 'bench-board';
  const walking = ['walk', 'tour'].includes(mode) && !id;
  const manual = mode === 'play' || walking;
  if (!manual && !fromBoard && !['check', 'review', 'play-stills', 'bench', 'film'].includes(mode)) throw Error(usage);
  if ((!manual || id) && !jobs.some(row => row[0] === id)) throw Error(usage);
  const dir = join(root, liveStills ? 'live' : poster ? 'uhd' : clean ? 'clean' : highRate ? 'fast' : fromBoard ? 'warm' : '', id);
  mkdirSync(dir, { recursive: true });
  const master = join(dir, 'play.avi');
  const bench = fromBoard || mode === 'bench';
  const args = [(manual && !walking) || bench ? '--max-fps' : '--fixed-fps', highRate ? '120' : '60'];
  if (clean) {
    // Movie Maker reads the startup viewport before applying --resolution.
    const folder = poster ? 'field-stills-' : 'field-film-';
    const path = prepareFilmProject(ROOT, folder + id, 0.81, poster ? 2 : 1);
    args.push('--path', path, '--resolution', poster ? '3840x2160' : '1920x1080', '--windowed');
  }
  if (bench) args.push('--windowed', '--disable-vsync');
  if (mode === 'check') args.push('--resolution', '1280x800');
  if (mode === 'film') args.push('--write-movie', master);
  args.push(walking ? 'res://dev/field/' + mode + '.tscn' : 'res://dev/field/host.tscn');
  const start = Date.now();
  const result = await runGodot(args, {
    headless: mode === 'check', place: walking || !manual, name: 'field-' + (id || 'board'),
    env: { ...process.env, RTAI_FIELD_ID: id, RTAI_FIELD_MODE: mode, RTAI_FIELD_CLEAN: poster ? 'uhd' : clean ? '1' : '' },
    stopOn: /^(?:SCRIPT |SHADER )?ERROR:/, stopGraceMs: 200,
    timeoutMs: walking ? 300000 : manual ? 86400000 : 900000, onLine: line => console.log(line),
  });
  const failed = /^(?:SCRIPT |SHADER )?ERROR:/m.test(result.out) || result.status !== 0;
  if (!manual) {
    const path = join(dir, (fromBoard ? 'bench' : liveStills ? 'review' : mode) + '.json');
    if ((statSync(path, { throwIfNoEntry: false })?.mtimeMs ?? 0) < start - 1000) {
      throw Error('No current run record\n' + result.out.slice(-1300));
    }
    const log = readJson(path);
    const pixels = poster ? '(3840, 2160)' : '(1920, 1080)';
    const logical = poster ? '(3840.0, 2160.0)' : '(1920.0, 1080.0)';
    if (clean && (!log.clean || log.pixels !== pixels || log.px !== logical)) {
      throw Error('Expected native capture at ' + pixels);
    }
    console.log(id, mode, log.outcome, (log.ticks / 60).toFixed(2) + 's', log.mission ?? '');
    if (failed || !valid(log)) throw Error('Expected at least 60 seconds of play and a win');
    if (bench) {
      const stats = live(log);
      if (fromBoard) {
        const board = readJson(join(dir, 'board.json'));
        console.table({ board: live({ px: log.px, intervals: board }), game: stats });
      } else console.table(stats);
      writeFileSync(join(dir, 'pacing.json'), JSON.stringify(stats, null, 2) + '\n');
    }
    if (mode === 'film') {
      if (statSync(master).mtimeMs < start - 1000) throw Error('Missing capture');
      encode(master, true);
      if (clean) {
        const { probe } = await import('./studio_reel.mjs');
        const file = join(dir, 'play.mp4');
        if (statSync(file).mtimeMs < start - 1000 || Number(probe(file, [1920, 1080]).nb_frames) !== log.ticks + 91) {
          throw Error('Check the clean capture');
        }
      }
    }
  }
  if (failed) throw Error(result.out.slice(-1300));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main(process.argv.slice(2)).catch(error => {
    console.error(error.message);
    process.exitCode = 1;
  });
}
