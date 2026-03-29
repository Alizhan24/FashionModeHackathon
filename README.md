AVISHU Superapp

MVP версия B2B2C платформы для автоматизации производства и продаж одежды. Система напрямую связывает клиентов, франчайзи и производственный цех.

Как запустить проект

Бэкенд (FastAPI):

Ставим зависимости из requirements.txt

Заходим в папку backend

В корень кидаем файл .env с ключами (Supabase URL, Anon Key, Service Role Key)

Поднимаем сервер командой: uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

Фронтенд (Flutter):

Заходим в папку flutter_app

Подтягиваем пакеты командой flutter pub get

В файле lib/core/constants/constants.dart прописываем доступы к Supabase и нашему API

Запускаем на устройстве через flutter run

Тестовые данные (Сидирование БД)

Для жюри и проверяющих предусмотрен готовый скрипт наполнения базы данных (товары + тестовые аккаунты).

1. Убедитесь, что в файле backend/.env прописаны Supabase URL и Service Role Key.
2. Из корня проекта выполните:
   python insert_products.py
3. Скрипт создаст каталог товаров и 3 тестовых аккаунта (пароль для всех: password123):
   - client@avishu.kz
   - franchisee@avishu.kz
   - production@avishu.kz

Ролевая модель и доступы

Доступ к экранам рулится на основе роли юзера (RBAC).

Клиент: витрина товаров, корзина, трекинг своих заказов.

Франчайзи: управленческий дашборд, метрики, очередь новых заказов и панель выдачи.

Цех (Производство): индустриальная канбан-доска швеи (Приемка -> В пошиве -> Готово).

Если кто-то лезет не туда, бэкенд откидывает 401/403 ошибку, а фронт (через app_router.dart) делает редирект на нужный экран.

Технический стек

Бэкенд: Python 3.10+, FastAPI, Supabase Python Client.
Фронтенд: Flutter 3.x, Riverpod для стейт-менеджмента, GoRouter для навигации.
База данных: Supabase (PostgreSQL). Реалтайм реализован через нативные вебсокеты (Supabase Stream).
Дизайн: жесткий брутализм. Никаких скруглений кнопок, чисто черно-бело-серая палитра, шрифты Space Grotesk и Inter.

Структура базы данных

Вся логика крутится вокруг 3 таблиц:

Таблица users
Поля: id, role, loyalty_points, created_at

Таблица orders
Поля: id, client_id, product_id, status, total_price, ready_date, created_at, is_urgent, selected_size

Таблица products
Поля: id, name, description, price, created_at, image_url, category, style, color, material, sizes, embedding, is_preorder

Связи в базе классические: orders.client_id смотрит на users.id, а orders.product_id ссылается на products.id. Вся магия с вебсокетами и обновлением экранов без перезагрузки висит на прослушивании изменений в таблице orders.