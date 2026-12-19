// Relais des signalements de questions envoyés par l'app GoCitCan.
//
// POST /report avec un JSON (voir validateReport) : crée une issue dans le
// dépôt privé GITHUB_REPO, ou ajoute un commentaire à l'issue ouverte qui
// porte déjà le label de la question (`q-<id>`), pour garder un fil par question.
//
// Le token GitHub ne quitte jamais le Worker (secret GITHUB_TOKEN).

export const CATEGORIES = {
  wrong_answer: 'réponse-incorrecte',
  wrong_explanation: 'explication-erronée',
  typo_translation: 'faute-traduction',
  outdated: 'info-périmée',
  other: 'autre',
};

const CATEGORY_TITLES = {
  wrong_answer: 'Réponse incorrecte',
  wrong_explanation: 'Explication erronée',
  typo_translation: 'Faute / traduction',
  outdated: 'Information périmée',
  other: 'Autre',
};

const LIMITS = {
  comment: 1000,
  questionText: 800,
  answer: 400,
  province: 60,
  appVersion: 32,
  reportId: 64,
};

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname !== '/report') return json({ error: 'not_found' }, 404);
    if (request.method !== 'POST') return json({ error: 'method_not_allowed' }, 405);

    const ip = request.headers.get('cf-connecting-ip') ?? 'unknown';
    if (env.REPORT_LIMITER) {
      const { success } = await env.REPORT_LIMITER.limit({ key: ip });
      if (!success) return json({ error: 'rate_limited' }, 429);
    }

    let payload;
    try {
      payload = await request.json();
    } catch {
      return json({ error: 'invalid_json' }, 400);
    }

    const { report, error } = validateReport(payload);
    if (error) return json({ error }, 400);

    try {
      const result = await fileReport(report, env);
      return json({ ok: true, ...result }, result.created ? 201 : 200);
    } catch (e) {
      console.error('GitHub error', e?.message ?? e);
      return json({ error: 'upstream_error' }, 502);
    }
  },
};

/** Valide et normalise le JSON reçu de l'app. */
export function validateReport(p) {
  if (p === null || typeof p !== 'object' || Array.isArray(p)) {
    return { error: 'invalid_body' };
  }
  const id = p.questionId;
  if (!Number.isInteger(id) || id < 1 || id > 1000000) return { error: 'invalid_question_id' };
  if (!Object.hasOwn(CATEGORIES, p.category)) return { error: 'invalid_category' };
  if (p.language !== 'fr' && p.language !== 'en') return { error: 'invalid_language' };
  if (typeof p.reportId !== 'string' || !/^[A-Za-z0-9_-]{8,64}$/.test(p.reportId)) {
    return { error: 'invalid_report_id' };
  }

  const str = (value, max) =>
    typeof value === 'string' && value.trim() !== '' ? value.trim().slice(0, max) : null;

  return {
    report: {
      reportId: p.reportId,
      questionId: id,
      category: p.category,
      language: p.language,
      comment: str(p.comment, LIMITS.comment),
      questionText: str(p.questionText, LIMITS.questionText),
      selectedAnswer: str(p.selectedAnswer, LIMITS.answer),
      correctAnswer: str(p.correctAnswer, LIMITS.answer),
      province: str(p.province, LIMITS.province),
      appVersion: str(p.appVersion, LIMITS.appVersion),
      platform: ['android', 'ios', 'other'].includes(p.platform) ? p.platform : 'other',
    },
  };
}

/** Neutralise les mentions et références GitHub dans le texte utilisateur. */
export function sanitize(text) {
  return text
    .replace(/@/g, '@\u200b')
    .replace(/#(\d)/g, '#\u200b$1')
    .replace(/\r/g, '');
}

function quote(text) {
  return sanitize(text)
    .split('\n')
    .map((line) => `> ${line}`)
    .join('\n');
}

/** Corps markdown d'un signalement (issue ou commentaire). */
export function formatReport(r) {
  const lines = [
    `**${CATEGORY_TITLES[r.category]}** · question **${r.questionId}** · ${r.language.toUpperCase()}`,
    '',
  ];
  if (r.questionText) lines.push(`**Question :**`, quote(r.questionText), '');
  if (r.correctAnswer) lines.push(`**Réponse attendue par l'app :** ${sanitize(r.correctAnswer)}`);
  if (r.selectedAnswer) lines.push(`**Réponse choisie :** ${sanitize(r.selectedAnswer)}`);
  if (r.correctAnswer || r.selectedAnswer) lines.push('');
  lines.push(r.comment ? `**Commentaire :**\n${quote(r.comment)}` : '_Pas de commentaire._', '');
  const meta = [
    r.province ? `province : ${sanitize(r.province)}` : null,
    r.appVersion ? `version : ${sanitize(r.appVersion)}` : null,
    `plateforme : ${r.platform}`,
  ].filter(Boolean);
  lines.push(`<sub>${meta.join(' · ')}</sub>`, '', `<!-- report:${r.reportId} -->`);
  return lines.join('\n');
}

async function fileReport(report, env, fetchImpl = fetch) {
  const repo = env.GITHUB_REPO;
  const gh = (path, init = {}) =>
    fetchImpl(`https://api.github.com/repos/${repo}${path}`, {
      ...init,
      headers: {
        Authorization: `Bearer ${env.GITHUB_TOKEN}`,
        Accept: 'application/vnd.github+json',
        'X-GitHub-Api-Version': '2022-11-28',
        'User-Agent': 'gocitcan-feedback-worker',
        ...(init.body ? { 'Content-Type': 'application/json' } : {}),
      },
    });
  const ok = async (res) => {
    if (!res.ok) throw new Error(`${res.status} ${await res.text()}`);
    return res.json();
  };

  const questionLabel = `q-${report.questionId}`;
  const marker = `<!-- report:${report.reportId} -->`;
  const body = formatReport(report);

  const open = await ok(
    await gh(`/issues?state=open&labels=${encodeURIComponent(questionLabel)}&per_page=1`),
  );
  const existing = open.find((issue) => !issue.pull_request);

  if (existing) {
    // Renvoi du même signalement (nouvelle tentative de l'app) : déjà enregistré.
    if (existing.body?.includes(marker)) return { created: false, issue: existing.number };
    const comments = await ok(await gh(`/issues/${existing.number}/comments?per_page=100`));
    if (comments.some((c) => c.body?.includes(marker))) {
      return { created: false, issue: existing.number };
    }
    await ok(
      await gh(`/issues/${existing.number}/comments`, {
        method: 'POST',
        body: JSON.stringify({ body }),
      }),
    );
    await gh(`/issues/${existing.number}/labels`, {
      method: 'POST',
      body: JSON.stringify({ labels: [CATEGORIES[report.category], report.language] }),
    });
    return { created: false, issue: existing.number };
  }

  const issue = await ok(
    await gh('/issues', {
      method: 'POST',
      body: JSON.stringify({
        title: `Question ${report.questionId} : ${CATEGORY_TITLES[report.category].toLowerCase()}`,
        body,
        labels: ['signalement', questionLabel, CATEGORIES[report.category], report.language],
      }),
    }),
  );
  return { created: true, issue: issue.number };
}

export { fileReport };

function json(data, status = 200) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}
