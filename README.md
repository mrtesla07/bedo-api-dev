# bedo-api-dev

Внутренний справочник по Remnawave Bot Admin API. Репозиторий содержит оригинальную OpenAPI-спецификацию и «живое» описание для разработчиков, чтобы быстрее собирать витрины, мини-приложения или административные панели.

## Структура

```
bedo-api-dev/
├─ README.md                — вы читаете этот файл
├─ docs/
│  └─ api-guide.md          — практическое руководство по API
├─ openapi/
│  └─ bot-admin-openapi.json — исходная OpenAPI 3.1 спецификация
└─ scripts/
   └─ update-openapi.ps1    — скачивание свежей спецификации
```

## Быстрый старт

1. **Обновите спецификацию**
   ```powershell
   # Windows PowerShell
   powershell -ExecutionPolicy Bypass -File scripts/update-openapi.ps1
   # PowerShell 7+ (любая ОС)
   pwsh scripts/update-openapi.ps1
   ```
2. **Прочитайте `docs/api-guide.md`** — там собраны ключевые сценарии интеграции (витрина/админка) и расшифрованы методы.
3. **Сгенерируйте SDK или клиент** (при необходимости) любым генератором, используя файл из каталога `openapi/`.

## Дополнительно

- Все запросы требуют заголовок `X-API-Key`.
- Рекомендуемый рабочий набор: Git + любой Markdown-просмотрщик + Swagger UI/Redoc, указывающий на `openapi/bot-admin-openapi.json`.
- Если из API появляются новые сущности, сначала обновите спецификацию, затем расширьте руководство.
