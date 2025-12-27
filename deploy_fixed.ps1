# Автоматический деплой на Beget через SSH
# Использование: .\deploy.ps1

param(
    [string]$Server = "infoddta.beget.tech",
    [string]$User = "infoddta_ddv",
    [string]$RemotePath = "/home/infoddta_ddv/domains/matraspoint.ru/public_html"
)

$ErrorActionPreference = "Continue"

Write-Host "=== Деплой на Beget ===" -ForegroundColor Cyan
Write-Host "Сервер: $Server" -ForegroundColor Yellow
Write-Host "Пользователь: $User" -ForegroundColor Yellow
Write-Host ""

# Проверка файлов
$files = @("index.html", "styles.css", "script.js", ".htaccess")
$missingFiles = @()

foreach ($file in $files) {
    if (-not (Test-Path $file)) {
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0) {
    Write-Host "ОШИБКА: Не найдены файлы:" -ForegroundColor Red
    $missingFiles | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}

Write-Host "Найдены все файлы для загрузки" -ForegroundColor Green

# Проверка SSH ключа
$sshKeyPath = "$env:USERPROFILE\.ssh\id_rsa"
$sshKeyExists = Test-Path $sshKeyPath

if (-not $sshKeyExists) {
    Write-Host ""
    Write-Host "ВНИМАНИЕ: SSH ключ не найден!" -ForegroundColor Yellow
    Write-Host "Для автоматического деплоя нужно настроить SSH ключ." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Создать SSH ключ? (y/n): " -NoNewline -ForegroundColor Cyan
    $createKey = Read-Host
    
    if ($createKey -eq "y" -or $createKey -eq "Y") {
        Write-Host "Создаю SSH ключ..." -ForegroundColor Yellow
        
        $sshDir = "$env:USERPROFILE\.ssh"
        if (-not (Test-Path $sshDir)) {
            New-Item -ItemType Directory -Path $sshDir -Force | Out-Null
        }
        
        $keyGenPath = "C:\Program Files\Git\usr\bin\ssh-keygen.exe"
        if (Test-Path $keyGenPath) {
            & $keyGenPath -t rsa -b 4096 -f $sshKeyPath -N '""' -q
        } else {
            Write-Host "ОШИБКА: ssh-keygen не найден. Установи Git." -ForegroundColor Red
            exit 1
        }
        
        Write-Host "Ключ создан: $sshKeyPath" -ForegroundColor Green
        Write-Host ""
        Write-Host "Теперь нужно добавить публичный ключ на сервер:" -ForegroundColor Yellow
        Write-Host "1. Скопируй содержимое файла: $sshKeyPath.pub" -ForegroundColor Cyan
        Write-Host "2. Выполни на сервере:" -ForegroundColor Cyan
        Write-Host "   mkdir -p ~/.ssh" -ForegroundColor White
        Write-Host "   echo 'СОДЕРЖИМОЕ_КЛЮЧА' >> ~/.ssh/authorized_keys" -ForegroundColor White
        Write-Host "   chmod 600 ~/.ssh/authorized_keys" -ForegroundColor White
        Write-Host "   chmod 700 ~/.ssh" -ForegroundColor White
        Write-Host ""
        Write-Host "Или выполни команду для автоматической установки:" -ForegroundColor Yellow
        $pubKeyContent = Get-Content "$sshKeyPath.pub" -Raw
        Write-Host "ssh $User@$Server `"mkdir -p ~/.ssh; echo '$pubKeyContent' >> ~/.ssh/authorized_keys; chmod 600 ~/.ssh/authorized_keys; chmod 700 ~/.ssh`"" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "После установки ключа запусти скрипт снова." -ForegroundColor Yellow
        exit 0
    } else {
        Write-Host "Продолжаю без SSH ключа (потребуется пароль)" -ForegroundColor Yellow
    }
}

# Загрузка файлов через SCP
Write-Host ""
Write-Host "Загружаю файлы на сервер..." -ForegroundColor Cyan

$scpPath = "C:\Program Files\Git\usr\bin\scp.exe"
if (-not (Test-Path $scpPath)) {
    Write-Host "ОШИБКА: Git не установлен или scp не найден" -ForegroundColor Red
    Write-Host "Установи Git: https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

$uploaded = 0
$failed = 0

foreach ($file in $files) {
    Write-Host "  Загрузка $file..." -NoNewline
    
    try {
        $scpArgs = @(
            "-o", "StrictHostKeyChecking=no",
            $file,
            "${User}@${Server}:${RemotePath}/"
        )
        
        if ($sshKeyExists) {
            $scpArgs = @("-i", $sshKeyPath) + $scpArgs
        }
        
        $result = & $scpPath $scpArgs 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " ✓" -ForegroundColor Green
            $uploaded++
        } else {
            Write-Host " ✗" -ForegroundColor Red
            Write-Host "    Ошибка при загрузке" -ForegroundColor Red
            $failed++
        }
    }
    catch {
        Write-Host " ✗" -ForegroundColor Red
        Write-Host "    Ошибка: $_" -ForegroundColor Red
        $failed++
    }
}

Write-Host ""
if ($failed -eq 0) {
    Write-Host "=== Деплой завершен успешно! ===" -ForegroundColor Green
    Write-Host "Загружено файлов: $uploaded" -ForegroundColor Green
    Write-Host ""
    Write-Host "Проверь сайт: https://matraspoint.ru" -ForegroundColor Cyan
} else {
    Write-Host "=== Деплой завершен с ошибками ===" -ForegroundColor Red
    Write-Host "Успешно: $uploaded, Ошибок: $failed" -ForegroundColor Yellow
}

