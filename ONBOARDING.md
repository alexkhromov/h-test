# Онбординг: как начать работать с h-test

Это шаблон для автотестов наших проектов: Web UI и API (Playwright), Postman-коллекции (Newman), SQL.
Ветка `main` — общий шаблон. **Каждый тестируемый проект — своя ветка от `main` в своей папке.**
Подробности по командам — в [README.md](README.md), правила для Claude — в [CLAUDE.md](CLAUDE.md).

> ⚠️ Репозиторий **публичный**. В git не должно попадать: пароли, токены, URL стендов,
> данные клиентов, выгрузки из БД. Всё секретное — только в `config/.env` (он в `.gitignore`).

---

## 1. Что установить (один раз)

| Что | Как | Проверка |
|---|---|---|
| Git for Windows | `winget install Git.Git` | `git --version` |
| Node.js LTS | `winget install OpenJS.NodeJS.LTS` | `node -v` |
| Claude Code | `irm https://claude.ai/install.ps1 \| iex` | `claude --version` |

После установки **перезапустите терминал**, чтобы обновился PATH.

## 2. Доступ к репозиторию

Чтобы пушить свои ветки, попросите владельца добавить вас в коллабораторы:
GitHub → репозиторий → Settings → Collaborators → Add people. Примите приглашение из почты.

Почта в коммитах будет видна всем — используйте noreply-адрес GitHub
(github.com → Settings → Emails, `…@users.noreply.github.com`).

## 3. Клонирование и настройка

```powershell
cd C:\QA\HES                      # любая удобная папка
git clone https://github.com/alexkhromov/h-test.git
cd h-test
git config user.name  "<ваше имя>"
git config user.email "<ваш noreply-адрес>"
.\scripts\setup.ps1
```

`setup.ps1` проверит инструменты, поставит зависимости и браузер, создаст `config\.env`
и настройки Claude (`.claude\settings.json` — запрет Claude читать файлы с секретами).

> Если PowerShell пишет «выполнение сценариев отключено»:
> `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` (один раз).

## 4. Создание своего проекта

```powershell
.\scripts\new-project.ps1 my-project        # в папке шаблона h-test
cd ..\h-test-projects\my-project
```

Получится ветка `my-project` и отдельная папка со своим `config\.env`, своими `node_modules`
и **своим контекстом Claude** (история и память не смешиваются с другими проектами).

Дальше в папке проекта:

1. **Заполнить `config\.env`** — адреса стендов, учётки, токены. Секреты передаются лично, не через git/чаты.
2. **Описать проект в `CLAUDE.md`**, раздел «Проект»: что за система, модули, стенды (без URL и паролей),
   договорённости. Claude читает этот файл при каждом запуске — это и есть «знания проекта»,
   которые сохраняются в git и доступны всем, кто работает с веткой.
3. **Опубликовать ветку:** `git push -u origin my-project`.

## 5. Ежедневная работа

```powershell
cd C:\QA\HES\h-test-projects\my-project
.\scripts\claude.ps1                   # Claude в контексте этого проекта (--continue — продолжить сессию)
```

| Задача | Команда |
|---|---|
| Добавили/переименовали тест или коллекцию | `npm run sync` |
| Запустить один тест | `npm run test:web:<имя>` / `test:api:<имя>` / `test:postman:<имя>` |
| Все тесты набора | `npm run test:web:all` |
| Всё | `npm run test:all` |
| С открытым браузером | `npm run test:web:<имя> -- --headed` |
| Отчёт Playwright | `npm run report` |
| Подтянуть обновления шаблона | `git fetch; git merge origin/main` |

Куда класть файлы:
- Web-тесты — `tests/web/specs/`, Page Objects — `tests/web/pages/`
- API-тесты — `tests/api/specs/`, клиенты — `tests/api/clients/`
- Postman-коллекции — `postman/collections/` (перед коммитом проверить, что в них нет токенов!)
- SQL — `db/queries/`

## 6. Что общее, а что личное

| Что | Где живёт | Видят другие? |
|---|---|---|
| Код тестов, скрипты, README | git | да |
| Описание проекта, правила для Claude | `CLAUDE.md` в ветке проекта (git) | да |
| Секреты | `config\.env` | нет — у каждого свой |
| Контекст и история Claude | `h-test\.claude\` | нет — у каждого свой |

**Важное, что Claude «узнал» в сессии и что пригодится коллегам, — переносите в `CLAUDE.md` проекта
и коммитьте.** Личная история Claude не передаётся.

## 7. Изменения в шаблоне

Улучшения, полезные всем проектам (скрипты, конфиги), делаются в `main`, а не в ветке проекта:
в папке `h-test` → новая ветка от `main` → Pull Request в `main`.
После мержа проекты подтягивают изменения через `git merge origin/main`.
