// po-lint (area 06 UX-12): our PO files against the code that names their keys (LOC-01..06).
// The rules live in tools/po_lint/po_lint.mjs; this file is the lint plug-in (09 CH-05).
import { poLintCheck } from '../../po_lint/po_lint.mjs';

export const name = 'po-lint';

export function check({ root }) {
  const r = poLintCheck(root);
  return { name, ok: r.ok, issues: r.issues, warnings: [] };
}
