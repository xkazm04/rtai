// Whether this tools/ tree is a git checkout (09, 2026-12-02). The pre-commit hook lints an export of the
// index (tools/gate/staged_tree.mjs): no .git, no evidence/ (inert). A tool test that needs git history,
// git worktrees or evidence data skips there with this reason; full lint and the gates run it in the checkout.
import { existsSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from './repo.mjs';

export const IN_CHECKOUT = existsSync(join(ROOT, '.git'));
export const SNAPSHOT_SKIP = IN_CHECKOUT ? false : 'needs the git checkout (the pre-commit snapshot has no .git or evidence/)';
