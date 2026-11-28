# Postman

- `collections/` — экспортированные коллекции (Collection v2.1). **Перед коммитом проверьте, что в коллекции нет токенов/паролей** (вкладки Authorization, Pre-request scripts, сохранённые примеры ответов).
- `environments/` — окружения Postman. В git попадают только `*.example.json`, остальные игнорируются.

Секреты в Newman передаются из переменных окружения с префиксом `PM_` (см. `config/.env.example`):

```powershell
.\scripts\load-env.ps1
npm run postman
```
