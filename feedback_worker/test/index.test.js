import { test } from 'node:test';
import assert from 'node:assert/strict';
import worker, { validateReport, formatReport, sanitize, fileReport } from '../src/index.js';

const valid = {
  reportId: 'abc12345',
  questionId: 42,
  category: 'wrong_answer',
  language: 'fr',
  comment: 'La réponse est 1867, pas 1876. @someone #12',
  questionText: 'En quelle année ?',
  selectedAnswer: '1867',
  correctAnswer: '1876',
  province: 'Quebec',
  appVersion: '1.1.0+2',
  platform: 'android',
};

test('validateReport accepte un signalement valide et tronque les textes', () => {
  const { report, error } = validateReport({ ...valid, comment: 'x'.repeat(5000) });
  assert.equal(error, undefined);
  assert.equal(report.comment.length, 1000);
  assert.equal(report.platform, 'android');
});

test('validateReport rejette les champs invalides', () => {
  assert.equal(validateReport(null).error, 'invalid_body');
  assert.equal(validateReport({ ...valid, questionId: '42' }).error, 'invalid_question_id');
  assert.equal(validateReport({ ...valid, category: 'spam' }).error, 'invalid_category');
  assert.equal(validateReport({ ...valid, language: 'de' }).error, 'invalid_language');
  assert.equal(validateReport({ ...valid, reportId: 'x' }).error, 'invalid_report_id');
});

test('sanitize neutralise mentions et références', () => {
  assert.equal(sanitize('@bob #12'), '@\u200bbob #\u200b12');
});

test('formatReport contient le marqueur et le commentaire cité', () => {
  const body = formatReport(validateReport(valid).report);
  assert.match(body, /<!-- report:abc12345 -->/);
  assert.match(body, /> La réponse est 1867/);
  assert.doesNotMatch(body, /@someone/);
});

function fakeGitHub(openIssues = [], comments = []) {
  const calls = [];
  const fetchImpl = async (url, init = {}) => {
    calls.push({ url, method: init.method ?? 'GET', body: init.body && JSON.parse(init.body) });
    if (url.includes('/issues?state=open')) return Response.json(openIssues);
    if (url.endsWith('/comments?per_page=100')) return Response.json(comments);
    if (url.endsWith('/issues')) return Response.json({ number: 7 }, { status: 201 });
    return Response.json({}, { status: 201 });
  };
  return { calls, fetchImpl };
}

const env = { GITHUB_REPO: 'o/r', GITHUB_TOKEN: 't' };

test('crée une issue quand la question n\'a pas de fil ouvert', async () => {
  const { calls, fetchImpl } = fakeGitHub();
  const res = await fileReport(validateReport(valid).report, env, fetchImpl);
  assert.deepEqual(res, { created: true, issue: 7 });
  const create = calls.find((c) => c.method === 'POST');
  assert.deepEqual(create.body.labels, ['signalement', 'q-42', 'réponse-incorrecte', 'fr']);
});

test('commente l\'issue existante de la question', async () => {
  const { calls, fetchImpl } = fakeGitHub([{ number: 3, body: 'autre' }]);
  const res = await fileReport(validateReport(valid).report, env, fetchImpl);
  assert.deepEqual(res, { created: false, issue: 3 });
  assert.ok(calls.some((c) => c.method === 'POST' && c.url.endsWith('/issues/3/comments')));
});

test('ignore un renvoi du même signalement', async () => {
  const { calls, fetchImpl } = fakeGitHub(
    [{ number: 3, body: 'x' }],
    [{ body: '... <!-- report:abc12345 -->' }],
  );
  await fileReport(validateReport(valid).report, env, fetchImpl);
  assert.ok(!calls.some((c) => c.method === 'POST'));
});

test('fetch : 404, 405 et 400', async () => {
  assert.equal((await worker.fetch(new Request('https://x/autre'), env)).status, 404);
  assert.equal((await worker.fetch(new Request('https://x/report'), env)).status, 405);
  const bad = new Request('https://x/report', { method: 'POST', body: '{}' });
  assert.equal((await worker.fetch(bad, env)).status, 400);
});

test('fetch : 429 quand la limite est atteinte', async () => {
  const limited = { ...env, REPORT_LIMITER: { limit: async () => ({ success: false }) } };
  const req = new Request('https://x/report', { method: 'POST', body: JSON.stringify(valid) });
  assert.equal((await worker.fetch(req, limited)).status, 429);
});
