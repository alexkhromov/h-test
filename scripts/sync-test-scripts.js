#!/usr/bin/env node
/**
 * Пересобирает в package.json команды test:<набор>:<тест> по файлам в папках тестов.
 * Запускать после добавления/удаления/переименования тестов:  npm run sync
 */
const fs = require('fs');
const path = require('path');
const { ROOT, SUITES, listTests } = require('./lib/suites');

const pkgPath = path.join(ROOT, 'package.json');
const pkg = JSON.parse(fs.readFileSync(pkgPath, 'utf8'));
const other = Object.fromEntries(Object.entries(pkg.scripts || {}).filter(([k]) => !/^test(:|$)/.test(k)));

const tests = { 'test:all': 'node scripts/run-tests.js all' };
for (const key of Object.keys(SUITES)) {
  tests[`test:${key}:all`] = `node scripts/run-tests.js ${key} all`;
  for (const t of listTests(key)) {
    if (t.name === 'all') {
      console.warn(`Пропущен ${t.file}: имя "all" зарезервировано`);
      continue;
    }
    tests[`test:${key}:${t.name}`] = `node scripts/run-tests.js ${key} ${t.name}`;
  }
}

pkg.scripts = { ...tests, ...other };
fs.writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + '\n');
console.log('Команды тестов:');
for (const k of Object.keys(tests)) console.log(`  npm run ${k}`);
