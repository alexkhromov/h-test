# h-test

Автотесты: Web UI (Playwright), API (Playwright + Postman/Newman), запросы в БД.

> **Новичку — начать с [ONBOARDING.md](ONBOARDING.md)**: установка, клонирование, создание своего проекта.

## Шаблон и проекты
Ветка **`main` — шаблон**. Каждый тестируемый проект — **своя ветка от `main` в своей папке**
(git worktree). У каждой папки свои секреты (`config/.env`), свои `node_modules`
и **свой контекст Claude** — история сессий и память проектов не смешиваются.

```
C:\QA\HES\
├─ h-test\                  ← шаблон, ветка main. Здесь же общий .claude\ (вход в Claude один на всё)
│  └─ .claude\projects\
│     ├─ C--QA-HES-h-test\                       ← контекст шаблона
│     ├─ C--QA-HES-h-test-projects-bank-x\       ← контекст проекта bank-x
│     └─ C--QA-HES-h-test-projects-crm-y\        ← контекст проекта crm-y
└─ h-test-projects\
   ├─ bank-x\               ← проект, ветка bank-x: свой config\.env, свои тесты
   └─ crm-y\                ← проект, ветка crm-y
```

| Задача | Где выполнять | Команда |
|---|---|---|
| Создать новый проект | папка шаблона `h-test` | `.\scripts\new-project.ps1 bank-x` |
| Создать проект в другой папке | папка шаблона | `.\scripts\new-project.ps1 bank-x -Path D:\work\bank-x` |
| Подключить проект, уже существующий на GitHub (другой ПК) | папка шаблона | `.\scripts\new-project.ps1 bank-x` (ветка подхватится сама) |
| Опубликовать ветку проекта | папка проекта | `git push -u origin bank-x` |
| Работать с Claude в проекте | папка проекта | `cd ..\h-test-projects\bank-x` → `.\scripts\claude.ps1` |
| Продолжить последнюю сессию Claude проекта | папка проекта | `.\scripts\claude.ps1 --continue` |
| Подтянуть в проект обновления шаблона | папка проекта | `git merge main` |
| Список проектов | любая | `git worktree list` |
| Удалить папку проекта (ветка останется) | папка шаблона | `git worktree remove ..\h-test-projects\bank-x` |

`new-project.ps1` создаёт ветку от `main`, папку проекта, копирует `config\env.example` → `config\.env`
и выполняет `npm ci`. После этого — заполнить `config\.env` проекта.

Правила:
- **Не переключать ветки в папке шаблона** (`git checkout bank-x` в `h-test`) — контекст Claude и
  `config\.env` станут общими с шаблоном. `claude.ps1` предупредит, если это случилось.
- Изменения, нужные всем проектам (скрипты, конфиги), делать в шаблоне (`main`), затем `git merge main` в проектах.
- Описание конкретного проекта (стенды, особенности, договорённости) — в `CLAUDE.md` ветки проекта:
  Claude прочитает его при запуске в папке проекта.
- Удаление папки проекта не удаляет его контекст Claude: он остаётся в `h-test\.claude\projects\<ключ>`;
  если не нужен — удалить эту папку вручную.

## Требования
- Node.js 20+ (LTS)
- PowerShell 5.1+ или Git Bash

## Первый запуск
```powershell
git clone https://github.com/alexkhromov/h-test.git
cd h-test
.\scripts\setup.ps1     # npm ci, браузер Playwright, config\.env и .claude\settings.json из шаблонов
```
Настройки Claude для проекта (запрет читать секреты) хранятся в git как шаблон `config/claude/settings.json`;
`setup.ps1` и `claude.ps1` копируют его в `.claude/settings.json`, если там его нет.

## Запуск тестов
Каждый тест — отдельная команда. Команда сама загружает `config/.env` в окружение и запускает тест —
ничего заранее запускать не нужно.

Имя команды = путь файла внутри папки набора без расширения, подпапки через `:`.

> ⚠️ Файлы `login`, `payments`, `main` и т.п. в таблице — **примеры** именования, в проекте их пока нет.
> Сейчас существуют только заглушки `test:web:smoke` и `test:api:health`. Актуальный список — `npm run`.

| Что запустить | Файл теста | Команда |
|---|---|---|
| Один web-тест | `tests/web/specs/login.spec.ts` | `npm run test:web:login` |
| Web-тест в подпапке | `tests/web/specs/payments/create.spec.ts` | `npm run test:web:payments:create` |
| Все web-тесты | `tests/web/specs/**` | `npm run test:web:all` |
| Один API-тест | `tests/api/specs/payments.spec.ts` | `npm run test:api:payments` |
| API-тест в подпапке | `tests/api/specs/clients/get.spec.ts` | `npm run test:api:clients:get` |
| Все API-тесты | `tests/api/specs/**` | `npm run test:api:all` |
| Одна Postman-коллекция | `postman/collections/main.postman_collection.json` | `npm run test:postman:main` |
| Все Postman-коллекции | `postman/collections/**` | `npm run test:postman:all` |
| Вообще всё (web → api → postman) | — | `npm run test:all` |
| Web-тест с открытым браузером | `tests/web/specs/login.spec.ts` | `npm run test:web:login -- --headed` |
| Web-тест в пошаговой отладке | `tests/web/specs/login.spec.ts` | `npm run test:web:login -- --debug` |
| Только тесты с «оплата» в названии | `tests/web/specs/**` | `npm run test:web:all -- -g "оплата"` |
| Тесты на другом стенде | `config/.env.stage` | `$env:ENV_FILE='config/.env.stage'; npm run test:web:all` |
| Из Claude Code | — | `! npm run test:web:login` |
| Обновить список команд после добавления/удаления тестов | — | `npm run sync` |
| Открыть HTML-отчёт Playwright | `reports/playwright` | `npm run report` |

**После добавления, удаления или переименования теста:** `npm run sync` — команды в `package.json` пересоберутся.
Дополнительные аргументы Playwright/Newman передаются после `--`.
Переменная, уже заданная в окружении, важнее значения из файла.

Новый набор тестов (например, `tests/db/specs`) — добавить строку в `scripts/lib/suites.js` и выполнить `npm run sync`.

### Запуск напрямую через `npx playwright`
Playwright можно запускать и без `npm run`: `playwright.config.ts` сам подгружает `config/.env`
(уже заданные переменные окружения не перезаписываются). Выполнять из корня папки проекта.

| Что запустить | Команда |
|---|---|
| Один файл | `npx playwright test tests/web/specs/login.spec.ts` |
| Все web-тесты | `npx playwright test --project=web` |
| Все API-тесты | `npx playwright test --project=api` |
| Все тесты Playwright (web + api) | `npx playwright test` |
| Тест по названию | `npx playwright test -g "успешный вход"` |
| Тест по номеру строки | `npx playwright test tests/web/specs/login.spec.ts:8` |
| С открытым браузером | `npx playwright test tests/web/specs/login.spec.ts --headed` |
| Пошаговая отладка (Inspector) | `npx playwright test tests/web/specs/login.spec.ts --debug` |
| UI-режим (выбор и перезапуск тестов, trace) | `npx playwright test --ui` |
| Повторить N раз (проверка стабильности) | `npx playwright test tests/web/specs/login.spec.ts --repeat-each=5` |
| В один поток | `npx playwright test --workers=1` |
| Только список тестов, без запуска | `npx playwright test --list` |
| Открыть HTML-отчёт | `npx playwright show-report reports/playwright` |
| Открыть trace упавшего теста | `npx playwright show-trace test-results/<папка теста>/trace.zip` |
| Записать действия в браузере в код (codegen) | `npx playwright codegen <адрес стенда>` |
| Установить/обновить браузер | `npx playwright install chromium` |

Другой файл конфига: `$env:ENV_FILE` здесь **не работает** (его читает только `run-tests.js`) —
загрузите нужный файл в сессию: `.\scripts\load-env.ps1 -EnvFile config\.env.stage`, затем `npx playwright test ...`
(переменные из сессии важнее `config/.env`).
`npx` не запускает Postman-коллекции — для них только `npm run test:postman:*`.

## Секреты
Все секреты — в `config/.env` (в git не попадает). Команды `npm run test:*` загружают его сами
(в Newman переменные `PM_xxx` попадают как `{{xxx}}`).
`load-env.ps1` нужен только для ручных команд (curl, SQL-клиент и т.п.):

```powershell
.\scripts\load-env.ps1                          # загрузить в текущую сессию
.\scripts\load-env.ps1 <команда> <аргументы>    # загрузить только на время команды
.\scripts\load-env.ps1 -Clear                   # очистить
```
```bash
source scripts/load-env.sh
```
Переменные живут только в текущем процессе — в систему/профиль не пишутся.

## Claude Code
Запускать **только через скрипт** из папки шаблона или проекта:
```powershell
.\scripts\claude.ps1
```
Скрипт покажет, какой проект (ветка) и какой контекст используется. Все данные Claude (история, память,
настройки, вход) хранятся в `h-test\.claude\` шаблона, контекст разделяется по папкам проектов
(см. «Шаблон и проекты»). Папка `.claude/` в `.gitignore`.

## Структура
```
config/            env.example (шаблон), .env (секреты, игнор)
scripts/           run-tests.js (запуск тестов + загрузка env), sync-test-scripts.js (npm run sync),
                   lib/suites.js (наборы тестов), load-env.ps1/.sh, claude.ps1/.sh,
                   new-project.ps1 (новый проект из шаблона), setup.ps1 (настройка после clone), lib/common.ps1
config/claude/     settings.json — шаблон настроек Claude (копируется в .claude/)
tests/web/         pages/ (Page Objects), specs/
tests/api/         clients/, specs/
tests/fixtures/    общие хелперы
postman/           collections/, environments/
db/                queries/, results/ (игнор)
reports/           отчёты (игнор)
```
