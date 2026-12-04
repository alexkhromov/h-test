# h-test

Автотесты: Web UI (Playwright), API (Playwright + Postman/Newman), запросы в БД.

> **Новичку — начать с [ONBOARDING.md](ONBOARDING.md)**: установка, клонирование, создание своего проекта.

## Шаблон и проекты
Ветка **`main` — шаблон**. Каждый тестируемый проект — **своя ветка от `main` в своей папке**
(git worktree). У каждой папки свои секреты (`config/.env`), свои `node_modules`
и **свой контекст Claude** — история сессий и память проектов не смешиваются.

```
<путь к проекту>\
├─ h-test\                  ← шаблон, ветка main. Здесь же общий .claude\ (вход в Claude один на всё)
│  └─ .claude\projects\
│     ├─ <путь>-h-test\                       ← контекст шаблона
│     ├─ <путь>-h-test-projects-bank-x\       ← контекст проекта bank-x
│     └─ <путь>-h-test-projects-crm-y\        ← контекст проекта crm-y
└─ h-test-projects\
   ├─ bank-x\               ← проект, ветка bank-x: свой config\.env, свои тесты
   └─ crm-y\                ← проект, ветка crm-y
```

| Задача | Где выполнять | Команда |
|---|---|---|
| Создать новый проект | папка шаблона `h-test` | `.\scripts\new-project.ps1 bank-x` |
| Создать проект в другой папке | папка шаблона | `.\scripts\new-project.ps1 bank-x -Path D:\work\bank-x` |
| Восстановить проект из своего репозитория (новый ПК) | папка шаблона | `.\scripts\new-project.ps1 bank-x` (ветка подхватится сама) |
| Работать с Claude в проекте | папка проекта | `cd ..\h-test-projects\bank-x` → `.\scripts\claude.ps1` |
| Продолжить последнюю сессию Claude проекта | папка проекта | `.\scripts\claude.ps1 --continue` |
| Обновить `main` из шаблона | папка шаблона | `git pull template main` |
| Подтянуть в проект обновления шаблона | папка проекта | `git merge main` |
| Список проектов | любая | `git worktree list` |
| Удалить папку проекта (ветка останется) | папка шаблона | `git worktree remove ..\h-test-projects\bank-x` |

`new-project.ps1` создаёт ветку от `main`, папку проекта, копирует `config\env.example` → `config\.env`
и выполняет `npm ci`. После этого — заполнить `config\.env` проекта.

Правила:
- **Не переключать ветки в папке шаблона** (`git checkout bank-x` в `h-test`) — контекст Claude и
  `config\.env` станут общими с шаблоном. `claude.ps1` предупредит, если это случилось.
- Remotes: `origin` — свой репозиторий (форк шаблона), `template` — шаблон `alexkhromov/h-test`.
  В обычной работе ветки проектов не пушатся; свой репозиторий нужен для переезда на другой компьютер.
- Репозитории публичные — в git ничего секретного и ничего, что раскрывает внутренние системы и клиентов.
- Своё в `main` не коммитить. Обновления шаблона: `git pull template main` в папке шаблона, затем `git merge main` в проектах.
- Описание конкретного проекта (стенды, особенности, договорённости) — в `CLAUDE.md` ветки проекта:
  Claude прочитает его при запуске в папке проекта.
- Удаление папки проекта не удаляет его контекст Claude: он остаётся в `h-test\.claude\projects\<ключ>`;
  если не нужен — удалить эту папку вручную.

## Требования
- Node.js 20+ (LTS)
- PowerShell 5.1+ или Git Bash

## Первый запуск
Свой репозиторий: на GitHub `alexkhromov/h-test` → **Fork** → ✅ *Copy the main branch only*.
Подробно — [ONBOARDING.md](ONBOARDING.md).
```powershell
git clone https://github.com/<ваш-логин>/h-test.git
cd h-test
git remote add template https://github.com/alexkhromov/h-test.git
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
                   set-secret.ps1 (записать значение в config\.env, не показывая файл),
                   new-project.ps1 (новый проект из шаблона), setup.ps1 (настройка после clone), lib/common.ps1
config/claude/     settings.json — шаблон настроек Claude (копируется в .claude/)
tests/web/         pages/ (Page Objects), specs/
tests/api/         clients/, specs/
tests/fixtures/    общие хелперы
postman/           collections/, environments/
db/                queries/, results/ (игнор)
reports/           отчёты (игнор)
```

## Переезд на новый компьютер

| Что | Как переносится |
|---|---|
| Код проектов (тесты, `CLAUDE.md` проекта, коллекции, SQL) | через свой репозиторий: `git push` на старом → `clone` на новом |
| Секреты — `config\.env` **каждого** проекта | **лично**: менеджер паролей, зашифрованный архив, флешка. Не через git, почту, чаты |
| Контекст Claude (необязательно) | копией папки `h-test\.claude\projects\` |
| `node_modules`, браузеры, отчёты | не переносятся — ставятся заново |

### На старом компьютере

```powershell
# 1) каждый проект — зафиксировать и отправить в СВОЙ репозиторий (список проектов: git worktree list)
cd <путь к проекту>\h-test-projects\my-project
git status                                 # нет ли незакоммиченного
git add -A; git commit -m "..."            # если есть
git log --stat main..HEAD                  # проверить, что не уходит ничего секретного
git push -u origin my-project
# ...повторить для каждого проекта

# 2) main — если обновлялись из шаблона
cd <путь к проекту>\h-test
git push origin main
```

3. Скопировать `config\.env` из папки каждого проекта — безопасным способом (см. таблицу выше).
4. *(Необязательно)* скопировать папку `<путь к проекту>\h-test\.claude\projects\` — история и память Claude по проектам.
   Файл входа `.claude\.credentials.json` **не** переносить — на новом компьютере войти заново.

### На новом компьютере

1. Установить инструменты — [ONBOARDING.md](ONBOARDING.md), шаг 1.
2. Склонировать свой репозиторий **в ту же папку, что и на старом** (тот же `<путь к проекту>`), — иначе
   перенесённый контекст Claude не подхватится (он привязан к пути папки):
   ```powershell
   cd <путь к проекту>
   git clone https://github.com/<ваш-логин>/h-test.git
   cd h-test
   git remote add template https://github.com/alexkhromov/h-test.git
   .\scripts\setup.ps1
   ```
3. Восстановить каждый проект — `new-project.ps1` найдёт ветку в вашем репозитории и подключит её:
   ```powershell
   .\scripts\new-project.ps1 my-project       # "Ветка my-project уже существует — подключаю её..."
   ```
4. Положить сохранённый `config\.env` в папку каждого проекта (`..\h-test-projects\<проект>\config\.env`).
5. *(Необязательно)* скопировать сохранённую `projects\` в `<путь к проекту>\h-test\.claude\projects\`.
6. Запустить `.\scripts\claude.ps1` в папке проекта и войти в аккаунт Claude.
