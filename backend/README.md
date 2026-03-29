AVISHU Superapp MVP - Бэкенд

REST API + BaaS для фэшн-супераппа.
API крутится на FastAPI (Python 3.11+), отвечает за валидацию, бизнес-логику и проверку JWT.
BaaS - это Supabase (PostgreSQL, авторизация, вебсокеты и RLS-политики).

Архитектура (коротко):
app/main.py - точка входа, CORS, хэндлеры ошибок
app/core/ - конфиги, проверка JWT, секьюрити и подключение к базе
app/schemas/ - Pydantic схемы (товары, заказы, дашборд)
app/services/ - вся бизнес-логика (каталог, статусы заказов, аналитика)
app/api/v1/ - роутеры, разбитые по ролям (client.py, franchisee.py, production.py)

Быстрый старт:

Что нужно: Python 3.11+ и пустой проект в Supabase.

Окружение: копируем .env.example в .env и забиваем ключи:
SUPABASE_URL="ваша-ссылка"
SUPABASE_ANON_KEY="анон-ключ"
SUPABASE_SERVICE_ROLE_KEY="сервисный-ключ"
SUPABASE_JWT_SECRET="jwt-секрет"
(Секрет лежит в Supabase -> Settings -> API -> JWT Settings).

Накатываем базу: открываем SQL Editor в Supabase и полностью копипастим туда скрипт sql/001_schema_and_rls.sql. Он сам создаст таблицы, настроит RLS и зальет стартовые товары.

Запуск локально:
py -3.12 -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload

Доки: Swagger будет висеть на http://localhost:8000/docs

Основные эндпоинты:

Клиент (/api/v1/client):
GET /products - каталог
POST /orders - создать заказ (триггерит сокеты для франчайзи)
GET /orders - история своих заказов

Франчайзи (/api/v1/franchisee):
GET /dashboard/metrics - KPI за сегодня
GET /orders - все заказы для канбан-доски
PATCH /orders/{id}/status - принять заказ в работу

Цех (/api/v1/production):
GET /orders - очередь пошива
PATCH /orders/{id}/status - перевести заказ в статус "готово"

Ролевая модель:

client: смотрит каталог, заказывает, видит свое.

franchisee: видит дашборд и рулит всеми заказами.

production: видит только то, что отдано в пошив, и меняет статус на готовность.
Роли лежат в app_metadata.role в JWT-токене (проставляются триггером в БД при регистрации юзера).

Жизненный цикл заказа (State Machine):
created (создан клиентом) -> accepted_by_franchisee (взят франчайзи) -> in_production (шьется в цеху) -> completed (готов к выдаче).

Как работает Realtime (вебсокеты):
Клиент делает заказ -> статус created -> Supabase пушит ивент -> у Франчайзи обновляется доска.
Франчайзи берет в работу -> статус accepted_by_franchisee -> Supabase пушит ивент -> заказ падает на планшет в Цех.
Швея жмет готово -> статус completed -> Supabase пушит ивент -> у Клиента обновляется экран.

Важно: бэкенд на FastAPI вообще не занимается рассылкой вебсокетов. Flutter слушает изменения таблицы напрямую через Supabase Stream.