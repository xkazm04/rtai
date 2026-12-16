import test from 'node:test';
import assert from 'node:assert/strict';
import { render } from './finale_review.mjs';

const file = 'impact-moving-55.mp4';
const sample = {
  case_id: 'N42-001', isolated: 'isolated/' + file, composite: 'composite/' + file,
  anchor_x_px: 280, anchor_y_px: 218, title: '<' + '/script> & $&',
};

test('a contact sheet carries local data including filenames and literal markup safely', () => {
  const page = render([sample]);
  assert.ok(!page.includes(sample.title));
  const embedded = page.match(/id="data">(.+?)<\/script>/)[1];
  assert.deepEqual(JSON.parse(embedded), [{ ...sample, movie: 'films/' + file }]);
  assert.doesNotMatch(page, /https?:\/\//);
});

test('both exposures must be the same take, with the whole crop in frame', () => {
  assert.throws(() => render([{ ...sample, composite: 'impact-moving-70.mp4' }]), /unpaired/);
  assert.throws(() => render([{ ...sample, anchor_y_px: 50 }]), /outside/);
});
