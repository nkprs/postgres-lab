# Подключение

Откройте http://localhost:5050 после запуска веб-сервера. Вход `user@sql.ru` / `123456`. В Servers выберите Practice, пароль БД localpractice. В Databases → practice откройте Query Tool. Проверьте current_database(), current_user и pg_backend_pid() через SELECT. Для конкуренции откройте второй Query Tool с другим PID. Выделяйте по одному шагу, оставьте Auto commit включённым и управляйте длинной транзакцией явным BEGIN. После ошибки внутри неё выполните ROLLBACK.

Регистрация импортируется при первом запуске. Для ручной настройки используйте db, порт 5432, базу practice и роль student. Внутри сети Compose localhost указывает на сам pgAdmin.
