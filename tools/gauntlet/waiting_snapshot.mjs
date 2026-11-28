// Run the idle observer and game from the same commit, inside this lane's build directory.
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, realpathSync, rmSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { ROOT } from '../lib/repo.mjs';
import { copyRuntime } from '../mutate/worktree.mjs';
import { seedImportCache } from './prepare_worktree.mjs';

export function withWaitingSnapshot(rev, action, root = ROOT) {
  const base = join(realpathSync.native(root), 'build', 'waiting');
  mkdirSync(base, { recursive: true });
  if (realpathSync.native(base) !== base) throw new Error('waiting snapshot parent is a link: ' + base);
  const tree = mkdtempSync(join(base, 'snapshot-'));
  const env = { ...process.env, GIT_INDEX_FILE: join(tree, 'snapshot.index') };
  const git = (args, input) => execFileSync('git', args, { cwd: root, env, input, windowsHide: true, maxBuffer: 32 << 20 });
  try {
    const sha = git(['rev-parse', '--verify', '--end-of-options', rev + '^{commit}']).toString().trim();
    git(['read-tree', sha]);
    const inputs = ['project', 'tools', 'versions.toml'];
    const files = git(['ls-files', '-z', '--', ...inputs]);
    git(['checkout-index', '-z', '--stdin', '--prefix=' + tree.replaceAll('\\', '/') + '/'], files);
    copyRuntime(root, tree);
    seedImportCache(root, tree);
    git(['--work-tree=' + tree, 'diff', '--quiet', sha, '--', ...inputs]);
    return action(tree, sha);
  } finally {
    if (dirname(tree) !== base || realpathSync.native(tree) !== tree) throw new Error('unsafe snapshot: ' + tree);
    rmSync(tree, { recursive: true, force: true });
  }
}
