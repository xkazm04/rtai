# Lint plug-ins (09 CH-05)

A new lint check is a file here, not a line in `tools/lint/lint.mjs`. `lint.mjs` imports every
`tools/lint/checks/<name>.mjs` (not `*.test.mjs`) once at load, in file-name order, and runs each after
its built-in checks, in the full lint, the scoped pre-commit lint and `tools/evidence/run.mjs` alike.

## Contract

```js
// tools/lint/checks/textures.mjs
export const name = 'textures';

/** scope: null for the full lint, or the pre-commit scope ({gd, line, toolTests, ...} from
 *  tools/lint/scope.mjs); root: the repo root. Synchronous. */
export function check({ scope, root }) {
  const issues = [];
  // ... push one line per problem: `<repo-relative path>: <what is wrong>`
  return { name, ok: !issues.length, issues, warnings: [] };
}
```

- `name` is the check's name in lint's output and in `--json`. Use the area's word (`po-lint`,
  `audio-assets`), unique across lint.
- `check()` is synchronous and returns `{name, ok, issues, warnings?}`. `issues` are strings; lint prints
  the first 40 and spills the rest to `build/lint/<name>.txt`.
- A plug-in that fails to import, throws, returns a promise or returns a malformed value becomes a
  FAILING check (`plugin:<file>` when it has no name). It never crashes lint.
- Keep it fast: it runs in the commit hook. Under a scope, skip work the staged paths cannot affect.
- Reuse `tools/lib/repo.mjs` (`ROOT`, `PROJECT`, `walk`, `rel`, `readJson`, `ownGdFiles`).

## Tests

Put the plug-in's tests beside it as `tools/lint/checks/<name>.test.mjs`. The loader skips them, and
`tools/lint/plugins.test.mjs` checks the loader itself and that every plug-in here loads.
