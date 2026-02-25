<?php
// Скрипт для отправки заявок на email
// Разместите этот файл в public_html

header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: https://matraspoint.ru');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

// Обработка preflight-запросов
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(204);
    exit;
}

// Email получателя
$to = 'info-textile@list.ru';

// Получаем данные из POST запроса
$data = json_decode(file_get_contents('php://input'), true);

if (!$data) {
    $data = $_POST;
}

$name = isset($data['name']) ? htmlspecialchars(trim($data['name'])) : '';
$phone = isset($data['phone']) ? htmlspecialchars(trim($data['phone'])) : '';
$message = isset($data['message']) ? htmlspecialchars(trim($data['message'])) : '';
$formType = isset($data['formType']) ? htmlspecialchars(trim($data['formType'])) : 'unknown';
$source = isset($data['source']) ? htmlspecialchars(trim($data['source'])) : '';

// Валидация
if (empty($name) || empty($phone)) {
    http_response_code(400);
    echo json_encode(['success' => false, 'error' => 'Имя и телефон обязательны']);
    exit;
}

// Формируем тему письма
$subject = "Новая заявка с сайта matraspoint.ru - " . $formType;

// Формируем тело письма
$emailBody = "
<html>
<head>
    <meta charset='UTF-8'>
    <style>
        body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #1a4d7a; color: white; padding: 20px; text-align: center; }
        .content { background: #f9f9f9; padding: 20px; margin-top: 20px; }
        .field { margin-bottom: 15px; }
        .label { font-weight: bold; color: #1a4d7a; }
        .value { margin-top: 5px; padding: 10px; background: white; border-left: 3px solid #ff6b35; }
        .footer { margin-top: 20px; padding: 15px; background: #e9e9e9; font-size: 12px; color: #666; text-align: center; }
    </style>
</head>
<body>
    <div class='container'>
        <div class='header'>
            <h2>Новая заявка с сайта</h2>
        </div>
        <div class='content'>
            <div class='field'>
                <div class='label'>Тип формы:</div>
                <div class='value'>" . $formType . "</div>
            </div>
            <div class='field'>
                <div class='label'>Имя:</div>
                <div class='value'>" . $name . "</div>
            </div>
            <div class='field'>
                <div class='label'>Телефон:</div>
                <div class='value'><a href='tel:" . $phone . "'>" . $phone . "</a></div>
            </div>
";

if (!empty($message)) {
    $emailBody .= "
            <div class='field'>
                <div class='label'>Сообщение:</div>
                <div class='value'>" . nl2br($message) . "</div>
            </div>
    ";
}

$emailBody .= "
            <div class='field'>
                <div class='label'>Источник:</div>
                <div class='value'><a href='" . $source . "'>" . $source . "</a></div>
            </div>
            <div class='field'>
                <div class='label'>Время заявки:</div>
                <div class='value'>" . date('d.m.Y H:i:s') . "</div>
            </div>
        </div>
        <div class='footer'>
            <p>Это автоматическое письмо с сайта matraspoint.ru</p>
            <p>Не отвечайте на это письмо</p>
        </div>
    </div>
</body>
</html>
";

// Заголовки для HTML письма
$headers = "MIME-Version: 1.0\r\n";
$headers .= "Content-type: text/html; charset=UTF-8\r\n";
$headers .= "From: МатрасПоинт <noreply@matraspoint.ru>\r\n";
$headers .= "Reply-To: " . $name . " <noreply@matraspoint.ru>\r\n";
$headers .= "X-Mailer: PHP/" . phpversion();

// Отправляем email
$mailSent = mail($to, $subject, $emailBody, $headers);

if ($mailSent) {
    // Логируем в файл (опционально)
    $logEntry = date('Y-m-d H:i:s') . " | Форма: $formType | Имя: $name | Телефон: $phone\n";
    @file_put_contents('leads.log', $logEntry, FILE_APPEND);
    
    echo json_encode([
        'success' => true,
        'message' => 'Заявка успешно отправлена'
    ]);
} else {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'error' => 'Ошибка отправки письма'
    ]);
}
?>

