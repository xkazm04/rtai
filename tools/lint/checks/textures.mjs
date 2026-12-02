// Lint plug-in (09 CH-05 contract): the `textures` check of PF-10. The rules and the frozen baseline
// live in tools/lint/textures.mjs; this file only registers it with the loader.
import { check as run } from '../textures.mjs';

export const name = 'textures';

export function check() {
  return run();
}
