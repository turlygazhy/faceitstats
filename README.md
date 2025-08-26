# FACEIT Stats — веб-витрина на Flutter Web с Supabase и GitHub Actions

Ниже — пошаговая инструкция, как запустить весь стек: Supabase (БД), GitHub Actions (деплой и почасовой сбор данных), и Flutter Web (витрина на GitHub Pages).

## 1) Подготовка Supabase

1. Создайте проект на Supabase (`https://app.supabase.com`).
2. В SQL Editor выполните миграцию для таблицы игроков:

```sql
create table if not exists public.players (
  player_id text primary key,
  nickname text not null,
  country text,
  updated_at timestamptz default now()
);

alter table public.players enable row level security;
create policy "Public read players" on public.players for select using (true);
```

3. Сохраните URL и ключи:
- SUPABASE_URL — Project settings → API → Project URL
- SUPABASE_ANON_KEY — Project settings → API → anon public
- SUPABASE_SERVICE_ROLE_KEY — Project settings → API → service_role (используется только на backend/в GitHub Action)

## 2) Настройка GitHub Secrets

В репозитории GitHub откройте Settings → Secrets and variables → Actions → New repository secret и добавьте:
- SUPABASE_URL
- SUPABASE_ANON_KEY
- SUPABASE_SERVICE_ROLE_KEY
- FACEIT_API_KEY (ваш ключ FACEIT Open API)

## 3) Почасовой импорт данных (GitHub Actions)

Уже добавлен workflow: `.github/workflows/hourly_ingest.yml` — он:
- запускается раз в час
- дергает `scripts/ingest.js`
- забирает друзей указанного ника из FACEIT API и делает upsert в таблицу `players`

Что изменить:
- В `scripts/ingest.js` замените массив `seedNicknames` на ваш(и) ник(и):
```js
const seedNicknames = ['your_nickname_here'];
```
- При необходимости расширьте сбор данных (например, статистика по картам), и добавьте колонки в таблицу.

Локальный запуск инжеста (по желанию):
```bash
cd scripts
npm install
FACEIT_API_KEY=... SUPABASE_URL=... SUPABASE_SERVICE_ROLE_KEY=... node ingest.js
```

## 4) Деплой Flutter Web на GitHub Pages

Уже добавлен workflow: `.github/workflows/deploy_web.yml` — он:
- собирает Flutter Web на пуш в ветку `friends-web`
- публикует содержимое `build/web` на GitHub Pages

Что нужно сделать в GitHub:
1. Settings → Pages → Source: установите «Deploy from a branch», Branch: `gh-pages` (или «GitHub Actions», если включено). Workflow сам создаст/обновит ветку `gh-pages`.
2. Убедитесь, что ваша основная ветка называется `friends-web` (workflow настроен на эту ветку).
2. Убедитесь, что в секции Pages отображается адрес вашего сайта.

Локальная сборка Web (проверка перед пушем):
```bash
flutter pub get
flutter build web --release \
  --dart-define=SUPABASE_URL=ВАШ_URL \
  --dart-define=SUPABASE_ANON_KEY=ВАШ_ANON_KEY
```
Локальный запуск (быстрая проверка):
```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=ВАШ_URL \
  --dart-define=SUPABASE_ANON_KEY=ВАШ_ANON_KEY
```

## 5) Инициализация Supabase в приложении

В `lib/main.dart` Supabase инициализируется значениями из `--dart-define`:
- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

Ничего править не нужно, просто передавайте значения при сборке/запуске (см. команды выше). Для чтения игроков используйте `SupabaseService`:
- `lib/controller/service/supabase_service.dart`

Пример (виджет):
```dart
final rows = await SupabaseService.instance.fetchPlayers(limit: 50);
```

## 6) Что показывать на витрине

- Вы можете сделать страницу списка игроков (таблица/карточки), используя `SupabaseService.instance.fetchPlayers()`.
- Дальше — фильтры, поиск, детальные страницы и т.д.

## 7) Структура важных файлов

- `lib/main.dart` — инициализация темы, роутера и Supabase
- `lib/controller/service/supabase_service.dart` — обращения к Supabase
- `.github/workflows/deploy_web.yml` — деплой на GitHub Pages
- `.github/workflows/hourly_ingest.yml` — почасовой импорт из FACEIT
- `scripts/ingest.js` — логика опроса FACEIT API и upsert в Supabase
- `scripts/package.json` — зависимости для ingest-скрипта

## 8) Частые вопросы / ошибки

- «Сайт не обновляется после пуша»: проверьте вкладку Actions на ошибки. Убедитесь, что Pages включены для ветки `gh-pages` или для GitHub Actions.
- «Нет данных в Supabase»: проверьте логи job `Hourly FACEIT ingest to Supabase` и корректность секретов. Убедитесь, что ник в `seedNicknames` существует и у ключа FACEIT есть права.
- CORS для Supabase: по умолчанию публичное чтение разрешено политикой RLS. Если используете приватные эндпоинты — настройте политики отдельно.

## 9) Дальнейшие шаги

- Добавить страницы/виджеты для отображения данных игроков
- Расширить схему БД (командные/картовые метрики, матчи)
- Усовершенствовать ingest-скрипт (батчи, ретраи, лимиты API)
- Добавить кэширование и пагинацию на стороне витрины

Удачи! Если нужно — помогу дописать UI и запросы к Supabase.
