// node --test test/web
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { gradeText, linkIdFrom, resultsKey, scoreText } from '../../web/r/lib.js';

// The app works out the same value: test/unit/links/results_link_test.dart.
test('the results key matches the app', async () => {
  const expected = 'a70e01c713c0651db1543b29ec97af990992265f1e0ab43ff3e57d8caa50c53a';
  assert.equal(await resultsKey('A'.repeat(24), '20-1234', 'K7P4QM'), expected);
  assert.equal(await resultsKey('A'.repeat(24), ' 20 1234', 'k7p-4qm'), expected);
});

test('only a whole link id is accepted', () => {
  const id = 'Ab3'.repeat(8);
  assert.equal(linkIdFrom(`/r/${id}`), id);
  assert.equal(linkIdFrom(`/r/${id}/`), id);
  for (const bad of ['/r/', '/r/abc', `/r/${id}x`, `/r/${id}/../x`, `/${id}`]) {
    assert.equal(linkIdFrom(bad), null);
  }
});

test('scores and grades are worded for students', () => {
  assert.equal(scoreText({ status: 'scored', score: 17.5, total: 20 }), '17.5 / 20');
  assert.equal(scoreText({ status: 'missing' }, true), 'No score (counts as 0)');
  assert.equal(scoreText({ status: 'missing' }, false), 'No score');
  assert.equal(scoreText({ status: 'excused' }, true), 'Excused');
  assert.deepEqual(gradeText({ number: 84, mark: '2.25', marksFirst: true }), { big: '2.25', small: 84 });
  assert.deepEqual(gradeText({ number: 88, mark: 'Advancing', marksFirst: false }), { big: 88, small: 'Advancing' });
});
