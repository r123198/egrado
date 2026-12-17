// node --test test/web
import assert from 'node:assert/strict';
import { test } from 'node:test';
import {
  ANSWER_KEY, HERO_SHEET, LETTERS, PRICES, QUIZ, checkSheet, daysLeft, perDay, perMonth, savingsPercent,
} from '../../web/landing/lib.js';

await import('../../web/landing/route.js');
const { egradoViewFor: viewFor } = globalThis;

test('only the bare root shows the landing page', () => {
  assert.equal(viewFor('/', ''), 'landing');
  assert.equal(viewFor('/index.html', ''), 'landing');
  for (const path of ['/app', '/app/', '/app/classes', '/anything']) {
    assert.equal(viewFor(path, ''), 'app');
  }
  // Older links into the app used hash routes on the root.
  assert.equal(viewFor('/', '#/home'), 'app');
});

test('the demo sheet is checked against the key', () => {
  const answers = ANSWER_KEY.map((letter, i) => (i < 3 ? 'X' : letter));
  const result = checkSheet(answers, ANSWER_KEY);
  assert.equal(result.total, ANSWER_KEY.length);
  assert.equal(result.score, ANSWER_KEY.length - 3);
  assert.deepEqual(result.items[0], { number: 1, given: 'X', correct: ANSWER_KEY[0], isRight: false });
  assert.equal(result.items[3].isRight, true);
});

test('blank items count as wrong and the input is not changed', () => {
  const answers = Object.freeze([null, 'B']);
  const result = checkSheet(answers, ['A', 'B']);
  assert.equal(result.score, 1);
  assert.equal(result.items[0].given, null);
  assert.equal(result.items[0].isRight, false);
});

test('prices are the ones in docs/pricing.md', () => {
  assert.deepEqual(PRICES, {
    founding: { yearly: 499, monthly: 79 },
    regular: { yearly: 799, monthly: 99 },
    foundingEnds: '2027-07-31',
  });
});

test('price anchors are worked out from the prices', () => {
  assert.equal(perMonth(499), 42);
  assert.equal(perDay(499), '1.37');
  assert.equal(savingsPercent(499, 79), 47);
  assert.equal(savingsPercent(799, 99), 33);
});

test('days left at the founding price', () => {
  assert.equal(daysLeft(new Date('2027-07-30T10:00:00+08:00'), '2027-07-31'), 2);
  assert.equal(daysLeft(new Date('2027-07-31T23:00:00+08:00'), '2027-07-31'), 1);
  assert.equal(daysLeft(new Date('2027-08-01T00:30:00+08:00'), '2027-07-31'), 0);
});

test('every quiz item has four choices and a valid answer', () => {
  for (const item of QUIZ) {
    assert.equal(item.choices.length, LETTERS.length);
    assert.ok(LETTERS.includes(item.answer));
  }
});

test('the hero paper scores the 8/10 shown on its stamp', () => {
  const result = checkSheet(HERO_SHEET.shaded, HERO_SHEET.key);
  assert.equal(`${result.score}/${result.total}`, '8/10');
});
