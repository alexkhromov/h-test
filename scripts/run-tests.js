#!/usr/bin/env node
/**
 * Единая точка запуска тестов. Загружает секреты/конфиг из config/.env в окружение
 * процесса и запускает тест(ы). Обычно вызывается через npm:
 *
 *   npm run test:web:login               -> node scripts/run-tests.js web login
 *   npm run test:web:all                 -> node scripts/run-tests.js web all
 *   npm run test:all                     -> node scripts/run-tests.js all
 *   npm run test:web:login -- --headed   (доп. аргументы уходят в Playwright/Newman)
 *
 * Другой файл конфига:  $env:ENV_FILE='config/.env.stage'; npm run test:web:all
 * Переменные, уже заданные в окружении, имеют приоритет над файлом.
 */
const fs = require('fs');
const os = require('os');
const path = require('path');
const { spawnSync } = require('child_process');
const { ROOT, SUITES, listTests } = require('./lib/suites');

function loadEnv() {
  const file = path.resolve(ROOT, process.env.ENV_FILE || 'config/.env');
  const shown = path.isAbsolute(process.env.ENV_FILE || '') ? file : path.relative(ROOT, file);
  if (!fs.existsSync(file)) {
    console.warn(`[env] ${shown} не найден — используются только переменные окружения`);
    return;
  }
  const loaded = [];
  for (const raw of fs.readFileSync(file, 'utf8').replace(/^﻿/, '').split(/\r?\n/)) {
    const line = raw.trim();
    if (!line || line.startsWith('#')) continue;
    const i = line.indexOf('=');
    if (i < 1) continue;
    const key = line.slice(0, i).trim();
    let val = line.slice(i + 1).trim();
    if (val.length >= 2 && /^(['"]).*\1$/.test(val)) val = val.slice(1, -1);
    if (process.env[key] === undefined) {
      process.env[key] = val;
      loaded.push(key);
    }
  }
  // Только имена, без значений
  console.log(`[env] ${shown}: загружено ${loaded.length} (${loaded.join(', ')})`);
}

function bin(rel) {
  const p = path.join(ROOT, 'node_modules', rel);
  if (!fs.existsSync(p)) {
    console.error(`Не найден ${rel}. Выполните npm install`);
    process.exit(1);
  }
  return p;
}

function run(args) {
  const r = spawnSync(process.execPath, args, { cwd: ROOT, stdio: 'inherit', env: process.env });
  return r.status ?? 1;
}

function runPlaywright(project, files, extra) {
  const args = [bin('@playwright/test/cli.js'), 'test'];
  // именно --project=x: флаг вариативный и иначе «съест» пути к файлам
  if (project) args.push(`--project=${project}`);
  return run([...args, ...files, ...extra]);
}

function runNewman(tests, extra) {
  if (!tests.length) {
    console.error('В postman/collections нет коллекций');
    return 1;
  }
  // Переменные PM_xxx -> {{xxx}}. Передаём через временный файл окружения,
  // а не через командную строку, чтобы секреты не светились в списке процессов.
  const values = Object.keys(process.env)
    .filter((k) => k.startsWith('PM_'))
    .map((k) => ({ key: k.slice(3), value: process.env[k], enabled: true }));
  const envFile = path.join(os.tmpdir(), `newman-env-${process.pid}-${Date.now()}.json`);
  fs.writeFileSync(envFile, JSON.stringify({ name: 'runtime', values }), { mode: 0o600 });
  let code = 0;
  try {
    for (const t of tests) {
      console.log(`\n[newman] ${t.name}`);
      const junit = path.join('reports', 'newman', `${t.name.replace(/:/g, '_')}.xml`);
      code = run([bin('newman/bin/newman.js'), 'run', t.file, '-e', envFile,
        '--reporters', 'cli,junit', '--reporter-junit-export', junit, ...extra]) || code;
    }
  } finally {
    fs.rmSync(envFile, { force: true });
  }
  return code;
}

function runSuite(key, name, extra) {
  const s = SUITES[key];
  const all = listTests(key);
  const single = name && name !== 'all';
  const tests = single ? all.filter((t) => t.name === name) : all;
  if (single && !tests.length) {
    console.error(`Тест "${key}:${name}" не найден. Доступные: ${all.map((t) => t.name).join(', ') || '(нет)'}`);
    return 1;
  }
  if (s.runner === 'playwright') return runPlaywright(s.project, single ? tests.map((t) => t.file) : [], extra);
  return runNewman(tests, extra);
}

function main() {
  const [suite, name, ...rest] = process.argv.slice(2);
  const extra = rest[0] === '--' ? rest.slice(1) : rest;
  if (!suite || (suite !== 'all' && !SUITES[suite])) {
    console.error(`Использование: node scripts/run-tests.js <${Object.keys(SUITES).join('|')}|all> [имя|all] [доп. аргументы]`);
    process.exit(2);
  }
  loadEnv();
  if (suite !== 'all') process.exit(runSuite(suite, name, extra));

  // all: все наборы подряд, падение одного не останавливает остальные
  let code = 0;
  for (const key of Object.keys(SUITES)) {
    if (!listTests(key).length) {
      console.log(`\n[${key}] тестов нет — пропуск`);
      continue;
    }
    console.log(`\n========== ${key} ==========`);
    code = runSuite(key, 'all', []) || code;
  }
  process.exit(code);
}

main();
