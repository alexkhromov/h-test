# h-test — QA-автоматизация fintech-проекта

Публичный репозиторий. Никогда не коммитить и не выводить секреты, токены, персональные/финансовые данные клиентов, внутренние URL стендов.

## Структура
- `tests/web/` — UI-тесты Playwright (Page Object: `pages/`, тесты: `specs/`)
- `tests/api/` — API-тесты Playwright (клиенты: `clients/`, тесты: `specs/`)
- `tests/fixtures/` — общие хелперы и фикстуры
- `postman/collections/` — коллекции Postman (запуск через Newman)
- `db/queries/` — SQL-запросы
- `config/.env` — секреты (в .gitignore), шаблон — `config/.env.example`
- `scripts/run-tests.js` — единый запуск тестов, сам грузит `config/.env`; наборы описаны в `scripts/lib/suites.js`

## Запуск тестов
- Один тест: `npm run test:<web|api|postman>:<имя файла без расширения>`, набор: `test:<набор>:all`, всё: `test:all`.
- Команды в `package.json` генерируются — руками не править. После добавления/удаления/переименования
  теста или коллекции обязательно выполнить `npm run sync`.

## Правила
- Значения из окружения брать через `process.env` / `requireEnv()`; ничего не хардкодить.
- Новую переменную — сразу добавлять в `config/.env.example` с пустым значением.
- Не читать `config/.env` и окружения Postman.
- SQL на общих стендах — только SELECT, если явно не сказано иное.
