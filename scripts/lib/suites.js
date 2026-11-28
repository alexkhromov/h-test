// Описание наборов тестов: папка -> чем запускать.
// Чтобы добавить новый набор — добавьте запись и выполните `npm run sync`.
const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '..', '..');

const SUITES = {
  web:     { runner: 'playwright', project: 'web', dir: 'tests/web/specs', ext: '.spec.ts' },
  api:     { runner: 'playwright', project: 'api', dir: 'tests/api/specs', ext: '.spec.ts' },
  postman: { runner: 'newman', dir: 'postman/collections', ext: '.json', strip: '.postman_collection' },
};

/** Список тестов набора: [{ name: 'payments:create', file: 'tests/web/specs/payments/create.spec.ts' }] */
function listTests(suiteKey) {
  const s = SUITES[suiteKey];
  const base = path.join(ROOT, s.dir);
  const out = [];
  const walk = (dir) => {
    if (!fs.existsSync(dir)) return;
    for (const e of fs.readdirSync(dir, { withFileTypes: true })) {
      const full = path.join(dir, e.name);
      if (e.isDirectory()) walk(full);
      else if (e.name.endsWith(s.ext)) {
        let rel = path.relative(base, full).split(path.sep).join('/');
        rel = rel.slice(0, -s.ext.length);
        if (s.strip && rel.endsWith(s.strip)) rel = rel.slice(0, -s.strip.length);
        out.push({ name: rel.split('/').join(':'), file: path.relative(ROOT, full).split(path.sep).join('/') });
      }
    }
  };
  walk(base);
  return out.sort((a, b) => a.name.localeCompare(b.name));
}

module.exports = { ROOT, SUITES, listTests };
