// The page students open from a results link. Everything shown comes from
// the teacher's app, so it is only ever put on the page as text.
import {
  VERSION, answersSummary, gradeText, linkIdFrom, normalize, number, readLink,
  readReport, resultsKey, scoreText,
} from './lib.js';

const $ = (id) => document.getElementById(id);
const OFFLINE = 'Could not connect. Check your internet and try again.';

/** A new element: el('p', 'note', 'text' or children…). */
function el(tag, className, ...children) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  node.append(...children.filter((c) => c !== null && c !== undefined).map(
    (c) => (c instanceof Node ? c : String(c)),
  ));
  return node;
}

function say(text) {
  $('status').textContent = text;
  $('status').hidden = false;
}

function showError(text) {
  $('error').textContent = text;
  $('error').hidden = !text;
}

function gradeBlock(grade) {
  if (!grade) return el('p', 'muted', 'Not final yet');
  const { big, small } = gradeText(grade);
  return el('p', `grade ${grade.passed ? 'good' : 'bad'}`, big, ' ',
    el('small', '', `(${small}) ${grade.passed ? 'Passed' : 'Failed'}`));
}

function section(label, hint, value, ...content) {
  return el('details', '',
    el('summary', '',
      el('span', 'label', label, hint ? el('small', '', hint) : null),
      el('span', '', value)),
    ...content);
}

function row(label, value, className) {
  return el('li', className, el('span', '', label), el('span', '', value));
}

function itemRows(item, counted) {
  return [
    row(item.title, scoreText(item, counted)),
    ...(item.ratings ?? []).map(
      (r) => row(r.label, number(r.score), 'subitem'),
    ),
    item.questions ? el('li', 'answers-row', answers(item.questions)) : null,
  ].filter(Boolean);
}

let answerLists = 0;

/**
 * How many were right and wrong, and a button that shows each question
 * only when the student asks for it.
 */
function answers(questions) {
  const list = el('ol', 'questions', ...questions.map(question));
  list.id = `answers-${++answerLists}`;
  const button = el('button', 'quiet small');
  button.type = 'button';
  button.setAttribute('aria-controls', list.id);
  const show = (open) => {
    list.hidden = !open;
    button.setAttribute('aria-expanded', String(open));
    button.textContent = open ? 'Hide answers' : 'Show answers';
  };
  button.addEventListener('click', () => show(list.hidden));
  show(false);
  return el('div', 'answers',
    el('div', 'answers-bar',
      el('span', 'muted', answersSummary(questions)), button),
    list);
}

function part(p) {
  const list = p.items.length
    ? el('ul', '', ...p.items.flatMap((i) => itemRows(i, true)))
    : el('p', 'muted', 'No scores yet.');
  return section(p.label, `${number(p.share)}% of the grade`,
    p.percent === null ? '–' : `${number(p.percent)}%`, list);
}

const STATUS = [
  ['present', 'Present'], ['late', 'Late'],
  ['absent', 'Absent'], ['excused', 'Excused'],
];

function attendance(a) {
  const labels = Object.fromEntries(STATUS);
  const counts = el('div', 'counts', ...STATUS.map(([key, label]) =>
    el('div', '', el('strong', '', a[key]), label)));
  const days = el('ul', '', ...a.days.map((d) =>
    row(dateText(new Date(`${d.date}T00:00`)), labels[d.status] ?? d.status)));
  return section('Attendance', `${a.days.length} class days`,
    a.percent === null ? '–' : `${number(a.percent)}%`, counts, days);
}

function dateText(date) {
  return date.toLocaleDateString('en-PH', {
    year: 'numeric', month: 'short', day: 'numeric',
  });
}

function term(t) {
  return el('section', 'slip',
    el('header', '', el('h2', '', t.name), gradeBlock(t.grade)),
    t.note ? el('p', 'note', t.note) : null,
    ...t.parts.map(part),
    t.attendance ? attendance(t.attendance) : null);
}

function test(t) {
  if (!t) return el('section', 'slip', el('p', '', 'No score yet.'));
  const scored = t.status === 'scored';
  const slip = el('section', 'slip',
    el('header', '', el('h2', '', t.title),
      el('p', scored ? 'grade' : 'muted', scoreText(t, false))));
  if (t.ratings?.length) {
    slip.append(el('ul', '', ...t.ratings.map(
      (r) => row(r.label, number(r.score)),
    )));
  }
  if (t.questions) slip.append(answers(t.questions));
  return slip;
}

function question(q, i) {
  const answer = q.answer === null ? 'No answer' : `You chose ${q.answer}`;
  const key = q.key ? `, correct is ${q.key}` : '';
  return el('li', '',
    el('span', '', `${i + 1}. ${answer}${key}`),
    el('span', q.right ? 'good' : 'bad', q.right ? '✓ Correct' : '✗ Wrong'));
}

function showReport(report) {
  const signOut = el('button', 'quiet', 'Close my results');
  signOut.type = 'button';
  signOut.addEventListener('click', showSignIn);
  const final = 'final' in report
    ? el('section', 'slip final',
      el('header', '', el('h2', '', 'Final grade'), gradeBlock(report.final)))
    : null;
  const name = el('h2', '', report.name);
  name.tabIndex = -1;
  $('results').replaceChildren(
    el('section', 'slip who', name, signOut),
    ...[final].filter(Boolean),
    ...(report.terms ?? []).map(term),
    ...('test' in report ? [test(report.test)] : []),
  );
  $('sign-in').hidden = true;
  $('results').hidden = false;
  name.focus();
  scrollTo(0, 0);
}

function showSignIn() {
  $('results').replaceChildren();
  $('results').hidden = true;
  $('sign-in').reset();
  showError('');
  $('sign-in').hidden = false;
  $('student-id').focus();
}

async function submit(event, linkId) {
  event.preventDefault();
  const id = $('student-id').value;
  const code = $('code').value;
  if (!normalize(id) || normalize(code).length !== 6) {
    showError('Type your Student ID and your 6-character code.');
    return;
  }
  showError('');
  $('submit').disabled = true;
  try {
    const report = await readReport(linkId, await resultsKey(linkId, id, code));
    if (!report) {
      showError('That Student ID and code do not match. Check both, or ask '
        + 'your teacher.');
    } else if (report.v !== VERSION) {
      showError('Reload this page to see your results.');
    } else {
      showReport(report);
    }
  } catch (error) {
    console.error(error);
    showError(OFFLINE);
  } finally {
    $('submit').disabled = false;
  }
}

async function start() {
  const linkId = linkIdFrom(location.pathname);
  if (!linkId) {
    say('This link is not complete. Copy all of it and try again.');
    return;
  }
  try {
    const link = await readLink(linkId);
    if (!link) {
      say('This link has stopped working. Ask your teacher for a new one.');
      return;
    }
    $('title').textContent = link.title;
    $('class-name').textContent = link.className;
    if (!Number.isNaN(link.updatedAt.getTime())) {
      $('as-of').textContent = `Scores as of ${dateText(link.updatedAt)}`;
    }
    $('status').hidden = true;
    $('sign-in').addEventListener('submit', (e) => submit(e, linkId));
    showSignIn();
  } catch (error) {
    console.error(error);
    say(OFFLINE);
  }
}

start();
