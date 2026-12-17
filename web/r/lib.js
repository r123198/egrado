// The parts of the results page that don't touch the page itself.
// Kept in step with lib/domain/results_link.dart.

const PROJECT = 'egrado-dddb4';
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents/shares/`;

/** The report format this page understands. */
export const VERSION = 1;

/** The link id in the address, or null. */
export function linkIdFrom(path) {
  return /^\/r\/([A-Za-z0-9]{24})\/?$/.exec(path)?.[1] ?? null;
}

/** Capitals, without spaces or dashes: "k7p-4qm" and "K7P4QM" match. */
export function normalize(text) {
  return text.toUpperCase().replace(/[\s-]/g, '');
}

/** Where one student's results are stored under a link. */
export async function resultsKey(linkId, studentId, code) {
  const text = `${linkId}|${normalize(studentId)}|${normalize(code)}`;
  const hash = await crypto.subtle.digest(
    'SHA-256',
    new TextEncoder().encode(text),
  );
  return [...new Uint8Array(hash)]
    .map((b) => b.toString(16).padStart(2, '0'))
    .join('');
}

/** A document's fields, or null when there is none or it is closed. */
async function readDocument(path) {
  const response = await fetch(BASE + path, { cache: 'no-store' });
  if (response.status === 404 || response.status === 403) return null;
  if (!response.ok) throw new Error(`HTTP ${response.status}`);
  return (await response.json()).fields ?? null;
}

export async function readLink(linkId) {
  const fields = await readDocument(linkId);
  return fields && {
    title: fields.title?.stringValue ?? 'My results',
    className: fields.className?.stringValue ?? '',
    updatedAt: new Date(fields.updatedAt?.timestampValue ?? NaN),
  };
}

export async function readReport(linkId, key) {
  const fields = await readDocument(`${linkId}/students/${key}`);
  const report = fields?.report?.stringValue;
  return report === undefined ? null : JSON.parse(report);
}

/** "18", "17.5": no trailing zeros. */
export function number(value) {
  return String(Math.round(value * 100) / 100);
}

/** "2.25 (84)", or "88 (Advancing)" when the number comes first. */
export function gradeText(grade) {
  return grade.marksFirst
    ? { big: grade.mark, small: grade.number }
    : { big: grade.number, small: grade.mark };
}

/** An item's score in words. [counted]: whether a missing one costs. */
export function scoreText(item, counted) {
  switch (item.status) {
    case 'excused':
      return 'Excused';
    case 'missing':
      return counted ? 'No score (counts as 0)' : 'No score';
    default:
      return `${number(item.score)} / ${number(item.total)}`;
  }
}

/** "3 right · 2 wrong", or "All right" when nothing was missed. */
export function answersSummary(questions) {
  const wrong = questions.filter((q) => !q.right).length;
  if (wrong === 0) return 'All right';
  return `${questions.length - wrong} right · ${wrong} wrong`;
}
