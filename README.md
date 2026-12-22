# Shooter Lakehouse — архив исходников

Проект аналитики онлайн-шутера. Основан на https://github.com/Orlovia2005/shooter-lakehouse.
В репозитории код, конфигурации пяти дашбордов, SQL и контрольные CSV.
База создаётся локально на компьютере получателя. Скрипты запуска создают уникальные локальные пароли в игнорируемом Git файле .env.

## Первый запуск

Установите и запустите Docker Desktop (Linux containers), клонируйте репозиторий, откройте терминал в папке shooter-lakehouse.

Windows PowerShell:

    powershell -NoProfile -ExecutionPolicy Bypass -File .\prepare.ps1

macOS/Linux:

    bash prepare.sh

По умолчанию генератор использует 100 000 пользователей, 90 дней и seed=42, но сокращённый объём событий — около 0,15 ГБ. Формулы продуктовых метрик и исходная модель пользователей, сессий, матчей и платежей остаются прежними. Размер и производительность fact_events будут отличаться от экспериментов на 10 ГБ.

Если преподаватель требует полный объём, при первом запуске выберите режим full:
Windows: `powershell -NoProfile -ExecutionPolicy Bypass -File .\prepare.ps1 -Mode full`.
macOS/Linux: `bash prepare.sh full`.
Не смешивайте режимы в одной базе: генератор проверяет параметры уже записанных событий.

После завершения откройте http://127.0.0.1:13000/dashboards
Логин admin, локальный пароль записан в GRAFANA_PASSWORD в файле .env, который создаётся при первом запуске. Trino http://127.0.0.1:18080.

## Остановка и последующий запуск

    docker compose stop
    docker compose up -d --wait

Данные хранятся в именованных томах. Не используйте docker compose down -v.
Генерация выполняется только отдельным скриптом первого запуска.

Для проверки после запуска: docker compose exec trino trino --catalog lake --schema shooter
Затем SQL: SHOW TABLES; SELECT * FROM agg_metrics_daily ORDER BY dt DESC LIMIT 10;
На macOS/Linux можно выполнить bash defense.sh для проверок и плана SQL.

В каталоге results/ доступны измеренные планы и проверки полного набора. Для нового запуска результаты EXPLAIN ANALYZE можно получить заново.

## Реализованные компоненты

- Docker Compose: SILO (S3), Apache Iceberg REST, Trino 477, Prometheus, Grafana 11.6.0.
- Восемь таблиц Iceberg v2 в каталоге lake.shooter, Parquet/ZSTD.
- Python/PyIceberg-генератор воспроизводимых данных и Java/JDBC-расчёт двух витрин.
- Метрики аудитории, удержания, вовлечённости, монетизации, LTV, Conversion и ARPPU.
- Пять дашбордов Grafana (31 панель).
- Семь CSV в analytics-java/shooter-analytics/results.
- SQL-проверки, фактические планы запросов, эксперименты с partition pruning, compaction и time travel.

## Проверенный результат полного запуска

| Показатель | Значение |
|---|---:|
| Пользователи | 100 000 |
| Сессии | 1 155 854 |
| Игровые события | 186 469 126 |
| Строки agg_user_daily | 861 749 |
| Строки agg_metrics_daily | 90 |
| DAU за 29.10.2026 | 14 558 |
| Revenue за 29.10.2026 | 2 411,70 USD |

Все 7 тестов генератора и 12 проверок Java прошли. Проверены запросы 31 панели Grafana. Подробнее: [отчёт о проверке](results/verification.md).
