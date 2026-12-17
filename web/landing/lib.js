// Pure helpers for the landing page; tested in test/web/landing.test.mjs.

/** Prices in pesos, VAT included. Keep in step with docs/pricing.md. */
export const PRICES = Object.freeze({
  founding: Object.freeze({ yearly: 499, monthly: 79 }),
  regular: Object.freeze({ yearly: 799, monthly: 99 }),
  foundingEnds: '2027-07-31',
});

export const LETTERS = Object.freeze(['A', 'B', 'C', 'D']);

/** The "Try it" quiz: choices are in A–D order. */
export const QUIZ = Object.freeze([
  { question: '7 × 8 =', choices: ['54', '56', '64', '48'], answer: 'B' },
  { question: 'Capital of the Philippines', choices: ['Cebu City', 'Davao City', 'Quezon City', 'Manila'], answer: 'D' },
  { question: 'H₂O is', choices: ['water', 'salt', 'oxygen', 'hydrogen'], answer: 'A' },
  { question: 'Plural of “child”', choices: ['childs', 'childes', 'children', 'childrens'], answer: 'C' },
  { question: 'Wrote Noli Me Tángere', choices: ['Bonifacio', 'Rizal', 'Mabini', 'Aguinaldo'], answer: 'B' },
  { question: '½ + ¼ =', choices: ['¾', '²⁄₆', '⅛', '²⁄₄'], answer: 'A' },
  { question: 'Largest planet', choices: ['Earth', 'Mars', 'Saturn', 'Jupiter'], answer: 'D' },
  { question: 'Opposite of “ancient”', choices: ['old', 'early', 'modern', 'past'], answer: 'C' },
].map((item) => Object.freeze({ ...item, choices: Object.freeze(item.choices) })));

/** Answer key of the "Try it" quiz. */
export const ANSWER_KEY = Object.freeze(QUIZ.map((item) => item.answer));

/** The paper checked in the hero: what the student shaded, and the key. */
export const HERO_SHEET = Object.freeze({
  shaded: Object.freeze(['A', 'C', 'B', 'D', 'B', 'A', 'C', 'D', 'A', 'B']),
  key: Object.freeze(['A', 'C', 'B', 'D', 'C', 'A', 'C', 'D', 'B', 'B']),
});

const DAY_MS = 24 * 60 * 60 * 1000;
const MANILA_OFFSET = '+08:00';

/** Checks answers (letters, or null when blank) against the key. */
export function checkSheet(answers, key) {
  const items = key.map((correct, i) => {
    const given = answers[i] ?? null;
    return { number: i + 1, given, correct, isRight: given === correct };
  });
  const score = items.filter((item) => item.isRight).length;
  return { score, total: key.length, items };
}

/** Yearly price spread over 12 months, rounded to the peso. */
export function perMonth(yearly) {
  return Math.round(yearly / 12);
}

/** Yearly price per day, as text with centavos. */
export function perDay(yearly) {
  return (yearly / 365).toFixed(2);
}

/** How much cheaper yearly is than 12 monthly payments, in percent. */
export function savingsPercent(yearly, monthly) {
  return Math.round((1 - yearly / (monthly * 12)) * 100);
}

/** Days left until the end of `deadline` (YYYY-MM-DD, Manila), today included. */
export function daysLeft(now, deadline) {
  const end = new Date(`${deadline}T00:00:00${MANILA_OFFSET}`).getTime() + DAY_MS;
  return Math.max(0, Math.ceil((end - now.getTime()) / DAY_MS));
}
