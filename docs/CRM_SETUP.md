# Настройка отправки контактов в CRM

## Как работают формы на сайте

На сайте есть **6 форм** для сбора контактов:

1. **Hero форма** (вверху страницы) - `hero_form`
2. **CTA форма** (после товаров) - `cta_form`
3. **Форма в "О нас"** - `about_form`
4. **Форма контактов** - `contact_form`
5. **Модальное окно** (быстрый заказ) - `quick_order`
6. **Exit intent popup** (при уходе) - `exit_intent`

Все формы собирают:
- Имя
- Телефон
- Сообщение (опционально)
- Тип формы
- Источник (URL страницы)
- Временную метку

## Текущее состояние

Сейчас все данные **только логируются в консоль браузера** (F12 → Console).

Для отправки в реальную CRM нужно настроить функцию `sendToCRM()` в файле `script.js`.

## Варианты интеграции с CRM

### Вариант 1: AmoCRM (РЕКОМЕНДУЕТСЯ для России)

1. Получи API ключ в AmoCRM
2. Раскомментируй код в `script.js` и настрой:

```javascript
fetch('https://ваш_домен.amocrm.ru/api/v4/leads', {
    method: 'POST',
    headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer YOUR_AMO_TOKEN'
    },
    body: JSON.stringify({
        name: leadData.name,
        phone: leadData.phone,
        // другие поля
    })
})
```

### Вариант 2: Битрикс24

Используй вебхук:
```javascript
fetch('https://ваш_домен.bitrix24.ru/rest/1/WEBHOOK/crm.lead.add', {
    method: 'POST',
    body: JSON.stringify({
        fields: {
            TITLE: leadData.name,
            PHONE: [{VALUE: leadData.phone}],
            COMMENTS: leadData.message
        }
    })
})
```

### Вариант 3: Google Sheets (простой вариант)

1. Создай Google Таблицу
2. Настрой Google Apps Script
3. Отправляй данные через API

### Вариант 4: Email (самый простой)

Отправка на email через mailto или серверный скрипт.

### Вариант 5: Свой сервер/API

Создай endpoint на своем сервере и отправляй туда данные.

## Быстрая настройка

Открой файл `script.js`, найди функцию `sendToCRM()` (строка 35) и раскомментируй/настрой код под свою CRM.

## Проверка работы

1. Открой сайт
2. Нажми F12 → вкладка Console
3. Заполни любую форму
4. В консоли увидишь: "Отправка лида в CRM: {...}"
5. После настройки CRM данные будут отправляться туда

## Нужна помощь?

Скажи, какую CRM используешь - настрою интеграцию под нее.

