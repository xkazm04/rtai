'use strict';
const byId = id => document.getElementById(id);
const film = byId('film');
const toggle = byId('play');
const answers = byId('answers');
const state = byId('state');
const session = [...crypto.getRandomValues(new Uint8Array(12))]
  .map(b => b.toString(16).padStart(2, '0')).join('');

function randomIndex(max) {
  const values = new Uint32Array(1);
  const ceiling = Math.floor(4294967296 / max) * max;
  do crypto.getRandomValues(values); while (values[0] >= ceiling);
  return values[0] % max;
}

const deck = PACK.decks[randomIndex(PACK.decks.length)].slice();
for (let remaining = deck.length; remaining > 1; --remaining) {
  const j = randomIndex(remaining);
  [deck[remaining - 1], deck[j]] = [deck[j], deck[remaining - 1]];
}
const replies = [];
let plays = 0;
let ready = false;
let generation = 0;

async function resume() {
  const mine = generation;
  try {
    await film.play();
  } catch {
    if (mine === generation && film.paused) toggle.textContent = 'Play';
  }
}

function next() {
  generation++;
  answers.disabled = true;
  ready = false;
  byId('progress').value = replies.length;
  if (replies.length === deck.length) {
    film.pause();
    byId('count').textContent = '12 of 12';
    byId('study').hidden = true;
    byId('done').hidden = false;
    byId('save').focus();
    return;
  }
  const id = deck[replies.length];
  const clip = PACK.media[id];
  plays = 0;
  byId('count').textContent = 'Clip ' + (replies.length + 1) + ' of ' + deck.length;
  byId('guide').textContent = clip.mode === 'path'
    ? 'Follow yellow. White is the player. Blue is a partner.'
    : 'Watch the actor in the center.';
  state.textContent = 'Choices unlock at the end of the clip.';
  film.src = 'data:video/mp4;base64,' + clip.video;
  film.playbackRate = 1;
  toggle.textContent = 'Play';
  byId('question').focus({ preventScroll: true });
  window.scrollTo(0, 0);
  resume();
}

byId('start').onclick = () => {
  byId('intro').hidden = true;
  byId('study').hidden = false;
  next();
};

film.onplaying = () => { toggle.textContent = 'Pause'; };
film.onpause = () => { toggle.textContent = film.ended ? 'Replay' : 'Resume'; };
film.onerror = () => { byId('trouble').hidden = false; };
film.onended = () => {
  plays++;
  ready = true;
  answers.disabled = false;
  toggle.textContent = 'Replay';
  state.textContent = 'Choose the closest match, or replay the clip.';
};
toggle.onclick = () => {
  if (!film.paused) film.pause();
  else {
    if (film.ended) film.currentTime = 0;
    resume();
  }
};
document.addEventListener('visibilitychange', () => {
  if (document.hidden && !film.paused) film.pause();
});
answers.addEventListener('click', event => {
  const choice = event.target.dataset.choice;
  if (!ready || !choice) return;
  film.pause();
  const scale = Math.min(film.clientWidth / film.videoWidth, film.clientHeight / film.videoHeight);
  replies.push({ id: deck[replies.length], answer: choice, plays, scale: Math.round(scale * 100) });
  next();
});
byId('save').onclick = () => {
  const result = { schema: 'rtai.cast-review/1', panel: PACK.panel, session, replies };
  const blob = new Blob([JSON.stringify(result, null, 2)], { type: 'application/json' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob);
  a.download = 'cast-' + session + '.json';
  a.click();
  setTimeout(() => URL.revokeObjectURL(a.href), 60000);
  byId('saved').textContent = 'Keep the file for the reviewer. You can save it again if needed.';
};
