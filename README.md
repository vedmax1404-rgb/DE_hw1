ДЗ-1. Загрузка отчётных курсов валют в PostgreSQL

Источник данных

Источник - набор Treasury Reporting Rates of Exchange из публичного REST API Казначейства США. Он содержит курсы валют для финансовой отчётности.

Объём - 718 записей. Выборка включает квартальные отчёты с датой в 2025 году.

Я выбрал этот источник, поскольку работаю в банке и уже использовал эту выборку валютных курсов при решении рабочих задач. Эта выборка показалась мне удобной и подходящей для этого задания.

https://api.fiscaldata.treasury.gov/services/api/fiscal_service/v1/accounting/od/rates_of_exchange

Схема данных

Целевая таблица PostgreSQL - market_data.treasury_exchange_rates.

| Поле API | Тип в JSON | Тип в PostgreSQL | Значение |
|---|---|---|---|
| record_date | Строка YYYY-MM-DD | DATE | Дата квартального отчёта |
| effective_date | Строка YYYY-MM-DD | DATE | Дата начала действия курса |
| country | Строка | TEXT | Страна или территория |
| currency | Строка | TEXT | Название валюты |
| country_currency_desc | Строка | Только в API | Подпись, объединяющая страну и валюту |
| exchange_rate | Строка с десятичным числом | NUMERIC | Единиц иностранной валюты за 1 доллар США |
| src_line_nbr | Строка с целым числом | INTEGER | Номер строки внутри квартального отчёта |

Если курс обновили в течение квартала, record_date указывает дату исходного отчёта, а effective_date показывает, с какого дня действует новый курс.

Первичный ключ - (record_date, src_line_nbr). Нумерация строк в каждом отчёте начинается заново.

Пример ответа API

```
{
  "data": [
    {
      "record_date": "2025-03-31",
      "effective_date": "2025-04-15",
      "country": "Argentina",
      "currency": "Peso",
      "country_currency_desc": "Argentina-Peso",
      "exchange_rate": "1230.0",
      "src_line_nbr": "7"
    }
  ]
}
```

Схема загрузки

REST API Казначейства США → notebooks/etl.ipynb → PostgreSQL

Порядок запуска

Запустите Docker Desktop. В первой команде укажите HTTPS-адрес репозитория вместо URL. Выполните команды в PowerShell.

```
git clone "URL" hw-1
cd hw-1
Copy-Item .env.example .env
docker compose up -d
docker compose ps
```

После того как docker compose ps покажет статус healthy, создайте виртуальное окружение, установите зависимости и запустите JupyterLab.

```
py -3 -m venv .venv
.\.venv\Scripts\python.exe -m pip install -r requirements.txt
.\.venv\Scripts\python.exe -m jupyterlab
```

В JupyterLab откройте notebooks/etl.ipynb и выполните все ячейки через меню Run > Run All Cells.

После выполнения ноутбука проверьте количество записей в целевой таблице. Выполните запрос в отдельном окне PowerShell из каталога hw-1.

```
docker compose exec -T postgres psql -U treasury_user -d treasury -c "SELECT COUNT(*) FROM market_data.treasury_exchange_rates;"
```

Вывод последней ячейки при повторном запуске

![Вывод последней ячейки](result.png)

Что можно улучшить

Вынести год отчётов в .env, чтобы менять период загрузки без правок ноутбука.
