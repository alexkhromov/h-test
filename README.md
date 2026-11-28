# h-test

Автотесты: Web UI (Playwright), API (Playwright + Postman/Newman), запросы в БД.

## Требования
- Node.js 20+ (LTS)
- PowerShell 5.1+ или Git Bash

## Первый запуск
```powershell
npm install
npx playwright install chromium
Copy-Item config\.env.example config\.env   # заполнить значения
```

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
Запускать через скрипт, чтобы вся история, контекст, память и настройки хранились в `.claude/` проекта:
```powershell
.\scripts\claude.ps1
```
Папка `.claude/` в `.gitignore`.

## Структура
```
config/            .env.example (шаблон), .env (секреты, игнор)
scripts/           run-tests.js (запуск тестов + загрузка env), sync-test-scripts.js (npm run sync),
                   lib/suites.js (наборы тестов), load-env.ps1/.sh, claude.ps1/.sh
tests/web/         pages/ (Page Objects), specs/
tests/api/         clients/, specs/
tests/fixtures/    общие хелперы
postman/           collections/, environments/
db/                queries/, results/ (игнор)
reports/           отчёты (игнор)
```
