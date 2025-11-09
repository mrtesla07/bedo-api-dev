# Remnawave Bot Admin API — практическое руководство

Этот документ входит в проект **bedo-api-dev** и предназначен для разработчиков, которые хотят быстро интегрировать магазины, административные панели или сторонние сервисы с Remnawave Bot. Внутри описаны базовые правила работы с API, группировка методов по доменам, а также сценарии интеграции.

---

## 1. Базовая информация

- **Базовый URL:** `http://bot.it-cloud.online:8080`
- **Версия спецификации:** OpenAPI 3.1.0 (`info.version = 1.0.0`)
- **Спецификация в репозитории:** `openapi/bot-admin-openapi.json`
- **Обновление спецификации:** `pwsh scripts/update-openapi.ps1`

---

## 2. Аутентификация

Все методы защищены схемой `APIKeyHeader`. Каждый запрос должен содержать заголовок:

```
X-API-Key: <секретный_ключ>
```

Рекомендуется:

1. Хранить ключи в безопасном хранилище (Vault, Kubernetes Secret, Azure KeyVault и т. д.).
2. Использовать отдельные ключи по окружениям (dev/stage/prod) и регулярно их ротировать.
3. Ограничивать доступ по IP/подписям на уровне Reverse-Proxy, если это возможно.

---

## 3. Формат запросов и ответов

- **Тело запросов/ответов:** JSON UTF-8.
- **Пагинация:** `limit` (по умолчанию 50, максимум 200) и `offset`.
- **Числовые денежные значения:** в копейках и рублях (см. пример `stats/overview`).
- **Ошибки валидации:** `422 Unprocessable Entity` c телом `HTTPValidationError`.
- **Общие ответы 401/403:** при отсутствии/некорректности ключа.
- **Rate Limit:** не описан в спецификации, но рекомендуется ограничить до 5–10 запросов/с для фоновых синхронизаций.

---

## 4. Основные домены API

| Домен | Назначение |
|-------|------------|
| Health/Stats | Мониторинг доступности и агрегированная статистика. |
| Auth | Управление токенами доступа. |
| Users & Subscriptions | Пользователи, балансы, статусы и трафик подписок. |
| Transactions & MiniApp | Платёжные операции мини-приложения. |
| Support & Logs | Тикеты поддержки, аудит и системные журналы. |
| Settings & Pages | Настройки бота, статические страницы (FAQ, оферта). |
| Promo & Campaigns | Промокоды, промо-группы, спецпредложения и кампании. |
| Broadcasts & Polls | Массовые рассылки и опросы. |
| Servers | Учёт серверов, их статусов и синхронизация с Remnawave. |
| Remnawave | Управление инфраструктурой (ноды, сквады, синхронизация). |
| Backups | Планирование и контроль резервных копий. |
| Main Menu | Основные кнопки меню бота. |

---

## 5. Каталог методов по доменам

### 5.1 Health & Stats

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/health` | Быстрая проверка состояния сервера; ответ `HealthCheckResponse`. |
| GET | `/health/database` | Контроль подключения к БД и времени ответа. |
| GET | `/health/unified` | Комплексный статус всех критичных сервисов (используйте на дашбордах). |
| GET | `/stats/overview` | Сводка по пользователям, подпискам, поддержке и оплатам (пример есть в спецификации). |
| GET | `/metrics/pool` | Детализированные метрики пула фоновых воркеров/очередей. |

### 5.2 Аутентификация и API-ключи

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/tokens` | Получить активные сервисные токены. |
| POST | `/tokens` | Создать новый токен (`TokenCreateRequest`). |
| DELETE | `/tokens/{token_id}` | Удалить токен. |
| POST | `/tokens/{token_id}/activate` | Разморозить токен после блокировки. |
| POST | `/tokens/{token_id}/revoke` | Ручная блокировка токена. |

### 5.3 Пользователи

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/users` | Пагинируемый список пользователей. Фильтры: `status`, `promo_group_id`, `search`. |
| POST | `/users` | Создать пользователя. Обязателен `telegram_id`, остальное опционально. |
| GET | `/users/{user_id}` | Детальная карточка пользователя (`UserResponse`). |
| PATCH | `/users/{user_id}` | Частичное обновление пользователя (`UserUpdateRequest`). |
| POST | `/users/{user_id}/balance` | Пополнение/списание средств (`BalanceUpdateRequest`). |

### 5.4 Подписки

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/subscriptions` | Поиск подписок; поддерживаются фильтры по пользователю и статусу. |
| POST | `/subscriptions` | Создать подписку для пользователя (duration, трафик, устройства, squads). |
| GET | `/subscriptions/{subscription_id}` | Детали подписки, включая лимиты и привязки к нодам. |
| POST | `/subscriptions/{subscription_id}/devices` | Обновить список устройств, привязанных к подписке. |
| POST | `/subscriptions/{subscription_id}/extend` | Продлить срок действия (количество дней в теле). |
| POST | `/subscriptions/{subscription_id}/squads` | Привязать подписку к скваду. |
| DELETE | `/subscriptions/{subscription_id}/squads/{squad_uuid}` | Отвязать конкретный сквад. |
| POST | `/subscriptions/{subscription_id}/traffic` | Добавить трафик (в гигабайтах). |

### 5.5 Транзакции и платежи

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/transactions` | История транзакций с фильтрами по пользователю, статусу, периоду. |
| POST | `/miniapp/payments/create` | Создать ссылку/объект платежа внутри mini-app. |
| POST | `/miniapp/payments/methods` | Получить доступные платёжные методы для пользователя. |
| POST | `/miniapp/payments/status` | Узнать статус одной или нескольких оплат. |

### 5.6 Поддержка

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/tickets` | Список обращений поддержки; фильтры по статусу/приоритету. |
| GET | `/tickets/{ticket_id}` | Подробности тикета, включая историю сообщений. |
| POST | `/tickets/{ticket_id}/priority` | Обновить приоритет обращения. |
| POST | `/tickets/{ticket_id}/status` | Перевести тикет между статусами. |
| POST | `/tickets/{ticket_id}/reply-block` | Заблокировать автоответы пользователю. |
| DELETE | `/tickets/{ticket_id}/reply-block` | Снять ограничение на ответы. |

### 5.7 Промо и маркетинг

**Промокоды**

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/promo-codes` | Каталог промокодов с фильтрами по активности/типу. |
| POST | `/promo-codes` | Создать промокод (`PromoCodeCreateRequest`). |
| GET | `/promo-codes/{promocode_id}` | Детали промокода. |
| PATCH | `/promo-codes/{promocode_id}` | Обновление ограничений/дат. |
| DELETE | `/promo-codes/{promocode_id}` | Удаление промокода. |

**Промо-группы**

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/promo-groups` | Список групп (используются для сегментации). |
| POST | `/promo-groups` | Создать группу. |
| GET | `/promo-groups/{group_id}` | Детали группы. |
| PATCH | `/promo-groups/{group_id}` | Обновление атрибутов. |
| DELETE | `/promo-groups/{group_id}` | Удаление. |

**Промо-предложения**

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/promo-offers` | Каталог активных предложений. |
| POST | `/promo-offers` | Создать персональное предложение. |
| GET | `/promo-offers/logs` | Журнал выдачи/использования. |
| GET | `/promo-offers/templates` | Шаблоны предложений. |
| GET | `/promo-offers/templates/{template_id}` | Детали шаблона. |
| PATCH | `/promo-offers/templates/{template_id}` | Обновление шаблона. |
| GET | `/promo-offers/{offer_id}` | Детали конкретного предложения. |

**Кампании**

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/campaigns` | Список маркетинговых кампаний. |
| POST | `/campaigns` | Создать кампанию (таргетинг, даты, контент). |
| PATCH | `/campaigns/{campaign_id}` | Обновить кампанию. |
| DELETE | `/campaigns/{campaign_id}` | Удалить кампанию. |

### 5.8 Рассылки и опросы

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/broadcasts` | Рассылки по пользователям/сегментам. Поддерживает поиск по статусу. |
| POST | `/broadcasts` | Создать новую рассылку (`BroadcastCreateRequest`). |
| POST | `/broadcasts/{broadcast_id}/stop` | Прервать выполнение рассылки. |
| GET | `/polls` | Каталог опросов. |
| POST | `/polls` | Создать опрос. |
| GET | `/polls/{poll_id}` | Карточка опроса. |
| GET | `/polls/{poll_id}/responses` | Ответы пользователей. |
| GET | `/polls/{poll_id}/stats` | Аггрегированная статистика опроса. |
| DELETE | `/polls/{poll_id}` | Удалить опрос. |

### 5.9 Основное меню и статические страницы

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/main-menu/buttons` | Получить список кнопок меню. |
| POST | `/main-menu/buttons` | Создать кнопку (тип, ссылка, порядок). |
| PATCH | `/main-menu/buttons/{button_id}` | Изменить кнопку. |
| DELETE | `/main-menu/buttons/{button_id}` | Удалить кнопку. |

**FAQ / политики / правила**

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/pages/faq` | Все страницы FAQ. |
| POST | `/pages/faq` | Создать страницу FAQ. |
| PUT | `/pages/faq/{page_id}` | Обновить страницу. |
| GET | `/pages/faq/{page_id}` | Получить страницу. |
| DELETE | `/pages/faq/{page_id}` | Удалить. |
| POST | `/pages/faq/reorder` | Массовое изменение порядка. |
| GET/PUT | `/pages/faq/status` | Получить/обновить статус публикации FAQ. |
| GET/PUT | `/pages/privacy-policy` | Читать/обновлять политику конфиденциальности. |
| GET/PUT | `/pages/public-offer` | Публичная оферта. |
| GET/PUT/DELETE | `/pages/service-rules` | Текущие правила сервиса. |
| GET | `/pages/service-rules/history` | История версий правил. |
| POST | `/pages/service-rules/history/{rule_id}/restore` | Восстановить версию. |

### 5.10 Настройки

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/settings/categories` | Короткий список категорий настроек. |
| GET | `/settings` | Получить настройки по категории (`category_key`). |
| GET | `/settings/{key}` | Прочитать значение настройки. |
| PUT | `/settings/{key}` | Обновить настройку (`SettingUpdateRequest`). |
| DELETE | `/settings/{key}` | Сбросить настройку до значения по умолчанию. |

### 5.11 Логи и резервные копии

**Логи**

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/logs/monitoring` | Технический мониторинг событий. |
| GET | `/logs/monitoring/event-types` | Справочник типов событий. |
| GET | `/logs/support` | Аудит действий поддержки. |
| GET | `/logs/support/actions` | Справочник действий поддержки. |
| GET | `/logs/system` | Просмотр последних строк системного лога. |
| GET | `/logs/system/download` | Скачивание полного системного лога. |

**Резервные копии**

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/backups` | Список доступных резервных копий. |
| POST | `/backups` | Запустить создание бэкапа. |
| GET | `/backups/status/{task_id}` | Проверить статус задачи. |
| GET | `/backups/tasks` | История задач бэкапа. |

### 5.12 Remnawave (инфраструктура)

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/remnawave/system` | Глобальная статистика панели. |
| GET | `/remnawave/status` | Состояние сервиса в целом. |
| GET | `/remnawave/nodes` | Все ноды, статусы и загрузка. |
| GET | `/remnawave/nodes/realtime` | Текущая утилизация по нодам. |
| GET | `/remnawave/nodes/{node_uuid}` | Детали ноды. |
| GET | `/remnawave/nodes/{node_uuid}/statistics` | История метрик. |
| GET | `/remnawave/nodes/{node_uuid}/usage` | Диапазон использования. |
| POST | `/remnawave/nodes/{node_uuid}/actions` | Управление (перезапуск, выключение). |
| POST | `/remnawave/nodes/restart` | Перезапуск всех нод. |
| GET | `/remnawave/inbounds` | Конфигурация inbound-каналов. |
| GET | `/remnawave/squads` | Список squad групп. |
| POST | `/remnawave/squads` | Создать squad. |
| PATCH | `/remnawave/squads/{squad_uuid}` | Обновить squad. |
| GET | `/remnawave/squads/{squad_uuid}` | Детали squad. |
| POST | `/remnawave/squads/{squad_uuid}/actions` | Управление squad (активация, выключение). |
| POST | `/remnawave/squads/migrate` | Массовая миграция. |
| GET | `/remnawave/squads/{squad_uuid}/migration-preview` | Предпросмотр миграции. |
| GET | `/remnawave/users/{telegram_id}/traffic` | Фактическое использование трафика пользователем. |
| POST | `/remnawave/sync/to-panel` | Отправить данные в Remnawave Panel. |
| POST | `/remnawave/sync/from-panel` | Получить свежие данные из панели. |
| POST | `/remnawave/sync/subscriptions/statuses` | Синхронизация статусов подписок. |
| POST | `/remnawave/sync/subscriptions/cleanup` | Чистка потерянных подписок. |
| POST | `/remnawave/sync/subscriptions/validate` | Валидация и восстановление подписок. |
| GET | `/remnawave/sync/recommendations` | Рекомендации по синхронизации. |

### 5.13 Mini App (клиентские операции)

| Метод | Путь | Назначение |
|-------|------|-----------|
| POST | `/miniapp/devices/remove` | Отвязать устройство пользователя. |
| POST | `/miniapp/promo-codes/activate` | Активировать промокод из мини-приложения. |
| POST | `/miniapp/promo-offers/{offer_id}/claim` | Забрать персональное предложение. |
| POST | `/miniapp/subscription` | Получить текущую подписку пользователя. |
| POST | `/miniapp/subscription/settings` | Получить пользовательские настройки подписки. |
| POST | `/miniapp/subscription/devices` | Изменить устройства в рамках подписки. |
| POST | `/miniapp/subscription/servers` | Обновить серверы подключения. |
| POST | `/miniapp/subscription/autopay` | Включить/выключить автопродление. |
| POST | `/miniapp/subscription/traffic` | Запросить актуальный остаток трафика. |
| POST | `/miniapp/subscription/trial` | Активировать пробный период. |
| POST | `/miniapp/subscription/purchase/options` | Запросить доступные планы покупки. |
| POST | `/miniapp/subscription/purchase/preview` | Предпросмотр заказа перед оплатой. |
| POST | `/miniapp/subscription/purchase` | Завершить покупку. |
| POST | `/miniapp/subscription/renewal/options` | Опции продления. |
| POST | `/miniapp/subscription/renewal` | Оформить продление. |

### 5.14 Серверы

| Метод | Путь | Назначение |
|-------|------|-----------|
| GET | `/servers` | Список серверов с краткими статусами и лимитами подключений. |
| POST | `/servers` | Создать запись о сервере (используется для ручного добавления вне Remnawave). |
| GET | `/servers/stats` | Агрегированная статистика по всем серверам (онлайн/нагрузка). |
| POST | `/servers/sync` | Синхронизировать конфигурацию серверов с Remnawave Panel. |
| POST | `/servers/sync-counts` | Обновить счётчики подключённых пользователей на основе фактических данных. |
| GET | `/servers/{server_id}` | Полная карточка конкретного сервера. |
| PATCH | `/servers/{server_id}` | Обновить параметры сервера (имя, лимиты, статус). |
| DELETE | `/servers/{server_id}` | Удалить сервер из списка управляемых. |
| GET | `/servers/{server_id}/users` | Получить пользователей/подписки, прикреплённые к серверу. |

---

## 6. Примеры запросов

```bash
curl -X GET "http://bot.it-cloud.online:8080/users?limit=20&status=active" ^
  -H "X-API-Key: <ваш ключ>" ^
  -H "Content-Type: application/json"
```

```bash
curl -X POST "http://bot.it-cloud.online:8080/subscriptions" ^
  -H "X-API-Key: <ваш ключ>" ^
  -H "Content-Type: application/json" ^
  -d "{\"user_id\":12345,\"duration_days\":30,\"traffic_limit_gb\":100}"
```

---

## 7. Типовые сценарии интеграции

### 7.1 Интернет-магазин подписок

1. **Получить текущий каталог** — `GET /settings` (категории тарифов) + `GET /promo-offers/templates`.
2. **Показать пользователю доступные опции** — `POST /miniapp/subscription/purchase/options`.
3. **Зарезервировать заказ** — `POST /miniapp/subscription/purchase/preview`.
4. **Создать платеж** — `POST /miniapp/payments/create`, затем отобразить ссылку/кнопку.
5. **Проверить оплату** — периодически дергать `POST /miniapp/payments/status`.
6. **Активировать подписку** — `POST /subscriptions` или `POST /miniapp/subscription/purchase`.
7. **Начислить бонусы** — `POST /promo-codes` или `POST /promo-offers`.
8. **Отправить подтверждение** — `POST /broadcasts` (сегмент «оплатившие заказ») либо внутренним сервисом уведомлений бота.

### 7.2 Административная панель

1. **Мониторинг** — блоки виджетов, питающихся от `GET /health`, `/health/database`, `/health/unified`, `/metrics/pool`, `/stats/overview`, `/remnawave/status`.
2. **Поиск пользователя** — `GET /users?search=<telegram|username>` и `GET /users/{id}`.
3. **Управление балансом и подписками** — `POST /users/{id}/balance`, `POST /subscriptions/{id}/extend`, `POST /subscriptions/{id}/traffic`.
4. **Решение инцидентов** — `GET /tickets`, `POST /tickets/{ticket_id}/status`, просмотр логов через `/logs/support` и `/logs/system`.
5. **Контент и настройки** — редакторы на основе `/pages/*` и `/settings/*`.
6. **Промо и маркетинг** — CRUD-интерфейсы поверх `/promo-*` и `/campaigns`.
7. **Инфраструктура** — панели для операторов: `/servers`, `/servers/stats`, `/remnawave/nodes`, `/remnawave/squads`, действия `/remnawave/nodes/{uuid}/actions`.

---

## 8. Работа со спецификацией

1. **Обновление файла**
   ```powershell
   # Windows PowerShell 5.x
   powershell -ExecutionPolicy Bypass -File scripts/update-openapi.ps1
   # PowerShell 7+ (Linux/macOS/Windows)
   pwsh scripts/update-openapi.ps1
   ```
2. **Генерация клиента (пример на TypeScript)**
   ```bash
   openapi-generator-cli generate \
     -i openapi/bot-admin-openapi.json \
     -g typescript-axios \
     -o clients/typescript
   ```
3. **Документация** — можно подключить `Stoplight`, `Redoc` или `Swagger UI`, используя файл из `openapi/`.

---

## 9. Чек-лист перед интеграцией

- [ ] Получен отдельный `X-API-Key` для окружения.
- [ ] Настроены таймауты и ретраи HTTP-клиента.
- [ ] Реализовано логирование `request_id`/`operationId` для ускорения отладки.
- [ ] Покрыты сценарии ошибок 401/403/422 и временных 5xx.
- [ ] Периодический мониторинг `GET /health` интегрирован в систему алертов.

---

Вся детальная типизация тел запроса и ответа доступна в `openapi/bot-admin-openapi.json`. Этот документ фиксирует бизнесовый смысл методов и рекомендуемые сценарии использования.
