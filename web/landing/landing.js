// Landing page behaviour: the hero paper being checked, the "Try it" quiz,
// and prices worked out from lib.js. Does nothing when the app is starting.
import {
  HERO_SHEET, LETTERS, PRICES, QUIZ, checkSheet,
} from './lib.js';

const HERO_LOOP_MS = 7000;

/** @param {string} tag @param {string} [className] @param {string} [text] */
function el(tag, className, text) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  if (text !== undefined) node.textContent = text;
  return node;
}

function bubbleRow(number, shaded, mark) {
  const row = el('li', `sheet-row ${mark}`);
  row.style.setProperty('--i', String(number - 1));
  row.append(el('span', 'sheet-num', String(number)));
  for (const letter of LETTERS) {
    row.append(el('span', letter === shaded ? 'bubble filled' : 'bubble', letter));
  }
  row.append(el('span', 'mark', mark === 'right' ? '✓' : '✗'));
  return row;
}

function renderHero(prefersReducedMotion) {
  const rows = document.getElementById('hero-rows');
  const sheet = document.querySelector('.hero-visual');
  if (!rows || !sheet) return;
  const result = checkSheet(HERO_SHEET.shaded, HERO_SHEET.key);
  rows.append(...result.items.map((item) =>
    bubbleRow(item.number, item.given, item.isRight ? 'right' : 'wrong')));

  if (prefersReducedMotion) {
    sheet.classList.add('is-checked', 'is-still');
    return;
  }
  const play = () => {
    sheet.classList.remove('is-checked');
    void sheet.offsetWidth; // Restart the CSS animations.
    sheet.classList.add('is-checked');
  };
  play();
  setInterval(() => { if (!document.hidden) play(); }, HERO_LOOP_MS);
}

/** Starts a section's drawings when it scrolls into view. */
function revealOnScroll(id) {
  const node = document.getElementById(id);
  if (node) observeOnce(node, () => node.classList.add('is-visible'));
}

function observeOnce(node, onVisible) {
  if (!('IntersectionObserver' in window)) {
    onVisible();
    return;
  }
  const observer = new IntersectionObserver((entries) => {
    if (entries.some((entry) => entry.isIntersecting)) {
      onVisible();
      observer.disconnect();
    }
  }, { threshold: 0.2 });
  observer.observe(node);
}

function quizItem(item, index) {
  const number = index + 1;
  const li = el('li', 'quiz-item');
  const fieldset = el('fieldset');
  const legend = el('legend');
  legend.append(el('span', 'q-num', `${number}.`), el('span', 'q-text', item.question));
  const choices = el('div', 'q-choices');
  LETTERS.forEach((letter, i) => {
    const label = el('label', 'q-choice');
    const input = el('input');
    input.type = 'radio';
    input.name = `q${number}`;
    input.value = letter;
    label.append(input, el('span', 'bubble', letter), el('span', 'q-choice-text', item.choices[i]));
    choices.append(label);
  });
  fieldset.append(legend, choices);
  li.append(fieldset, el('p', 'q-feedback'));
  return li;
}

function renderQuiz() {
  const form = document.getElementById('quiz');
  const list = document.getElementById('quiz-items');
  const scoreText = document.getElementById('quiz-score');
  const hint = document.getElementById('quiz-hint');
  if (!form || !list || !scoreText || !hint) return;
  list.append(...QUIZ.map(quizItem));
  const defaultHint = hint.textContent;

  form.addEventListener('submit', (event) => {
    event.preventDefault();
    const data = new FormData(form);
    const answers = QUIZ.map((_, i) => data.get(`q${i + 1}`));
    const result = checkSheet(answers, QUIZ.map((item) => item.answer));
    showResult(list, result);
    const percent = Math.round((result.score / result.total) * 100);
    scoreText.textContent = `Score: ${result.score} / ${result.total} (${percent}%)`;
    form.classList.add('is-checked');
    hint.textContent = 'Checked in under a second. Now picture 45 papers, and the scores already in your class record.';
  });

  form.addEventListener('reset', () => {
    form.classList.remove('is-checked');
    for (const li of list.children) {
      li.classList.remove('right', 'wrong');
      li.querySelector('.q-feedback').textContent = '';
    }
    scoreText.textContent = 'Score: ____';
    hint.textContent = defaultHint;
  });
}

function showResult(list, result) {
  result.items.forEach((item, i) => {
    const li = list.children[i];
    li.classList.toggle('right', item.isRight);
    li.classList.toggle('wrong', !item.isRight);
    const feedback = li.querySelector('.q-feedback');
    if (item.isRight) feedback.textContent = '✓ Correct';
    else if (item.given === null) feedback.textContent = `✗ Blank. Answer: ${item.correct}`;
    else feedback.textContent = `✗ Answer: ${item.correct}`;
  });
}

function fillPrices() {
  const { founding, regular } = PRICES;
  const values = {
    foundingYearly: founding.yearly,
    foundingMonthly: founding.monthly,
    regularYearly: regular.yearly,
    regularMonthly: regular.monthly,
  };
  for (const node of document.querySelectorAll('[data-price]')) {
    const value = values[node.dataset.price];
    if (value !== undefined) node.textContent = String(value);
  }
}

/** Every "Get the app" and Pro button scrolls to the store buttons; they
 * nod once so the eye finds them, even on a repeat click. */
function callStoresOnClick() {
  const stores = document.querySelector('.stores');
  if (!stores) return;
  const call = () => {
    stores.classList.remove('is-called');
    void stores.offsetWidth; // Restart the animation.
    stores.classList.add('is-called');
  };
  for (const link of document.querySelectorAll('a[href="#get-app"]')) {
    link.addEventListener('click', call);
  }
  if (location.hash === '#get-app') call();
}

function start() {
  if (document.documentElement.dataset.view !== 'landing') return;
  const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;
  renderHero(prefersReducedMotion);
  revealOnScroll('steps');
  revealOnScroll('feats');
  renderQuiz();
  fillPrices();
  callStoresOnClick();
}

start();
