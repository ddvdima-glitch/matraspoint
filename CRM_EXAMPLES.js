// Примеры интеграции с популярными CRM системами
// Скопируй нужный код в функцию sendToCRM() в script.js

// ===========================================
// ПРИМЕР 1: AmoCRM
// ===========================================
function sendToCRM_AmoCRM(formData, formType) {
    const leadData = {
        name: formData.name,
        phone: formData.phone,
        message: formData.message || '',
        source: window.location.href,
        formType: formType
    };
    
    fetch('https://ваш_домен.amocrm.ru/api/v4/leads', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer YOUR_AMO_TOKEN'
        },
        body: JSON.stringify([{
            name: `Лид: ${leadData.name}`,
            price: 0,
            custom_fields_values: [
                {
                    field_id: 123456, // ID поля телефона
                    values: [{value: leadData.phone}]
                },
                {
                    field_id: 123457, // ID поля сообщения
                    values: [{value: leadData.message}]
                }
            ]
        }])
    })
    .then(response => response.json())
    .then(data => console.log('Отправлено в AmoCRM:', data))
    .catch(error => console.error('Ошибка AmoCRM:', error));
}

// ===========================================
// ПРИМЕР 2: Битрикс24 (через вебхук)
// ===========================================
function sendToCRM_Bitrix24(formData, formType) {
    const webhookUrl = 'https://ваш_домен.bitrix24.ru/rest/1/WEBHOOK/crm.lead.add';
    
    fetch(webhookUrl, {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({
            fields: {
                TITLE: `Лид с сайта: ${formData.name}`,
                NAME: formData.name,
                PHONE: [{VALUE: formData.phone, VALUE_TYPE: 'WORK'}],
                COMMENTS: formData.message || `Форма: ${formType}`,
                SOURCE_ID: 'WEB', // Источник: сайт
                UTM_SOURCE: window.location.href
            }
        })
    })
    .then(response => response.json())
    .then(data => console.log('Отправлено в Битрикс24:', data))
    .catch(error => console.error('Ошибка Битрикс24:', error));
}

// ===========================================
// ПРИМЕР 3: RetailCRM
// ===========================================
function sendToCRM_RetailCRM(formData, formType) {
    const apiKey = 'YOUR_API_KEY';
    const apiUrl = 'https://ваш_домен.retailcrm.ru/api/v5/orders/create';
    
    fetch(apiUrl, {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            'X-API-KEY': apiKey
        },
        body: JSON.stringify({
            order: {
                firstName: formData.name,
                phone: formData.phone,
                customerComment: formData.message || `Форма: ${formType}`,
                orderMethod: 'site',
                site: 'matraspoint.ru'
            }
        })
    })
    .then(response => response.json())
    .then(data => console.log('Отправлено в RetailCRM:', data))
    .catch(error => console.error('Ошибка RetailCRM:', error));
}

// ===========================================
// ПРИМЕР 4: Отправка на Email (через сервер)
// ===========================================
function sendToCRM_Email(formData, formType) {
    // Нужен серверный endpoint (PHP, Node.js и т.д.)
    fetch('/api/send-email', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({
            to: 'info-textile@list.ru',
            subject: `Новая заявка с сайта: ${formType}`,
            name: formData.name,
            phone: formData.phone,
            message: formData.message
        })
    })
    .then(response => response.json())
    .then(data => console.log('Email отправлен:', data))
    .catch(error => console.error('Ошибка отправки email:', error));
}

// ===========================================
// ПРИМЕР 5: Google Sheets (через Apps Script)
// ===========================================
function sendToCRM_GoogleSheets(formData, formType) {
    const scriptUrl = 'https://script.google.com/macros/s/YOUR_SCRIPT_ID/exec';
    
    fetch(scriptUrl, {
        method: 'POST',
        mode: 'no-cors',
        body: JSON.stringify({
            name: formData.name,
            phone: formData.phone,
            message: formData.message,
            formType: formType,
            timestamp: new Date().toISOString()
        })
    })
    .then(() => console.log('Отправлено в Google Sheets'))
    .catch(error => console.error('Ошибка Google Sheets:', error));
}

// ===========================================
// ПРИМЕР 6: Telegram Bot (простой вариант)
// ===========================================
function sendToCRM_Telegram(formData, formType) {
    const botToken = 'YOUR_BOT_TOKEN';
    const chatId = 'YOUR_CHAT_ID';
    const message = `Новая заявка с сайта!\n\nИмя: ${formData.name}\nТелефон: ${formData.phone}\nФорма: ${formType}\nСообщение: ${formData.message || 'Нет'}`;
    
    fetch(`https://api.telegram.org/bot${botToken}/sendMessage`, {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify({
            chat_id: chatId,
            text: message,
            parse_mode: 'HTML'
        })
    })
    .then(response => response.json())
    .then(data => console.log('Отправлено в Telegram:', data))
    .catch(error => console.error('Ошибка Telegram:', error));
}

