# Test chat widget availability
Write-Host "Checking chat widget availability..." -ForegroundColor Cyan
Write-Host ""

$widgetUrl = "http://185.77.231.65:8000/widget.js"

try {
    Write-Host "Checking: $widgetUrl" -ForegroundColor Yellow
    $response = Invoke-WebRequest -Uri $widgetUrl -Method Get -TimeoutSec 10 -UseBasicParsing
    
    if ($response.StatusCode -eq 200) {
        Write-Host "OK: Widget server is available!" -ForegroundColor Green
        Write-Host "  Status: $($response.StatusCode)" -ForegroundColor Green
        Write-Host "  Response size: $($response.Content.Length) bytes" -ForegroundColor Green
        
        if ($response.Content -match "function|var|const|class") {
            Write-Host "OK: This is JavaScript code" -ForegroundColor Green
        }
    }
} catch {
    Write-Host "ERROR: Widget server is not available!" -ForegroundColor Red
    Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Possible reasons:" -ForegroundColor Yellow
    Write-Host "  1. Widget server is down" -ForegroundColor Yellow
    Write-Host "  2. Network or firewall issues" -ForegroundColor Yellow
    Write-Host "  3. Wrong URL" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Upload index.html and styles.css to server" -ForegroundColor White
Write-Host "  2. Open https://matraspoint.ru" -ForegroundColor White
Write-Host "  3. Open browser console (F12)" -ForegroundColor White
Write-Host "  4. Check for widget button in bottom-right corner" -ForegroundColor White
