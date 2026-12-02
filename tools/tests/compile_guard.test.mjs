import assert from 'node:assert/strict';
import test from 'node:test';
import { guardList } from './compile_guard.mjs';

test('the guard lists dev scripts naming a changed class or res:// path, and changed dev scripts', () => {
  const dev = {
    'res://dev/a/probe.gd': 'func f():\n\tvar x = ShotFx.SPEED\n',
    'res://dev/b/film.tscn': '[ext_resource path="res://features/combat/fx.gd"]\n',
    'res://dev/c/other.gd': 'func g(): pass\n',
    'res://dev/c/own.gd': 'extends Node\n',
  };
  const classOf = (p) => (p === 'features/combat/fx.gd' ? ['ShotFx'] : []);
  assert.deepEqual(guardList(['project/features/combat/fx.gd', 'project/dev/c/own.gd', 'tools/x.mjs'], dev, classOf),
    ['res://dev/a/probe.gd', 'res://dev/b/film.tscn', 'res://dev/c/own.gd']);
  assert.deepEqual(guardList(['docs/x.md'], dev, classOf), []);
});
