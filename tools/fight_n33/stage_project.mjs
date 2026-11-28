// A scratch project for 1920x1080 Movie Maker takes: Movie Maker takes its size from the project viewport, so
// junctions mount every project dir and project.godot is a copy with the 1080p viewport (as film/cast_contractor_films.mjs).
import { copyFileSync, existsSync, lstatSync, mkdirSync, readFileSync, readdirSync, symlinkSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

export function viewportConfig(text) {
  return text.replace(/viewport_width=\d+/, 'viewport_width=1920').replace(/viewport_height=\d+/, 'viewport_height=1080')
    + '\n[threading]\nworker_pool/max_threads=4\n';
}

/** Stages `<dir>/project` (re-usable: existing links are kept). Returns `dir`. */
export function stageProject(root, dir) {
  const source = join(root, 'project'), dst = join(dir, 'project');
  mkdirSync(dst, { recursive: true });
  for (const f of readdirSync(source, { withFileTypes: true })) {
    const a = join(source, f.name), b = join(dst, f.name);
    if (f.name === 'project.godot') continue;
    if (f.isDirectory()) {
      let linked = false;
      try { linked = lstatSync(b).isSymbolicLink(); } catch { /* absent */ }
      if (!linked && !existsSync(b)) symlinkSync(a, b, process.platform === 'win32' ? 'junction' : 'dir');
    } else copyFileSync(a, b);
  }
  writeFileSync(join(dst, 'project.godot'), viewportConfig(readFileSync(join(source, 'project.godot'), 'utf8')));
  return dir;
}
