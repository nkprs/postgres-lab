# Практикум PostgreSQL 17 для Go

Понадобятся Docker Compose v2 с --wait, Make, Python 3 и для этапа 11 Go 1.25. Образы без принудительного выбора платформы для arm64 и amd64.

1. В корне выполните `make up`, затем `make status` и `make verify`. Первый запуск создаёт Small. Для других портов заранее скопируйте .env.example в .env и измените DB_PORT и ADMIN_PORT.
2. [Откройте pgAdmin](docs/pgadmin.md) или выполните `make psql`. Локальная строка подключения postgres://student:localpractice@127.0.0.1:5433/practice?sslmode=disable. Пароли публичные, пользователь суперпользователь. Используйте только на личном стенде с доверенными файлами.
3. Изучите [модель](docs/database.md) и [правила](docs/business-rules.md). Условное сейчас всегда **2026-01-01 00:00 UTC**.
4. Начните с [диагностики](tasks/00-diagnostic/README.md). Пишите в одноимённый файл solutions, затем `make check TASK=SQL-00-001`. [Порядок проверки](checks/README.md). Для ревью напишите «Проверь SQL-00-001» и укажите путь, если файл перенесён.
5. [Маршрут](ROADMAP.md) · [Прогресс](PROGRESS.md) · [Навыки](SKILLS.md) · [Заметки](notes/reminders.md).

Команды `make seed-small`, `make seed-medium`, `make seed-large` **заменяют данные** пяти таблиц. `make reset` возвращает Small, сохраняет lab и изменения DDL. Свои индексы убирайте после опыта. [Генератор](docs/data-generation.md).

`make analyze` обновляет статистику, `make stats` показывает дорогие запросы, `make logs` выводит журнал, `make down` останавливает проект с сохранением томов. [Планы](docs/explain.md) · [Ошибки](docs/troubleshooting.md).

## Настройки

В infrastructure/postgres/practice.conf shared_buffers 128 МБ выделены под общий кеш. work_mem 4 МБ служит ориентиром для одной операции сортировки, хеширование может использовать множитель, параллельные процессы расходуют память отдельно. maintenance_work_mem 64 МБ ограничивает память операций обслуживания вроде построения индекса. effective_cache_size 512 МБ даёт планировщику оценку доступного кеша без выделения памяти. max_connections 40 оставляет место для нескольких клиентов и ограничивает число процессов. shared_preload_libraries загружает pg_stat_statements при старте. Долговечность остаётся штатной.
