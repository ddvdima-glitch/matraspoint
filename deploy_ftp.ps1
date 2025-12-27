# Automatic deployment to Beget via FTP
# Usage: .\deploy_ftp.ps1

param(
    [string]$FtpServer = "infoddta.beget.tech",
    [string]$FtpUser = "infoddta_ddv",
    [string]$FtpPass = "Ddvdima82+",
    [string]$RemotePath = "domains/matraspoint.ru/public_html"
)

$ErrorActionPreference = "Continue"

Write-Host "=== Deployment to Beget via FTP ===" -ForegroundColor Cyan
Write-Host "Server: $FtpServer" -ForegroundColor Yellow
Write-Host "User: $FtpUser" -ForegroundColor Yellow
Write-Host ""

# Check files
$files = @("index.html", "styles.css", "script.js", ".htaccess")
$missingFiles = @()

foreach ($file in $files) {
    if (-not (Test-Path $file)) {
        $missingFiles += $file
    }
}

if ($missingFiles.Count -gt 0) {
    Write-Host "ERROR: Files not found:" -ForegroundColor Red
    $missingFiles | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    exit 1
}

Write-Host "All files found for upload" -ForegroundColor Green
Write-Host ""

# Upload files via FTP
Write-Host "Uploading files to server..." -ForegroundColor Cyan

$uploaded = 0
$failed = 0

foreach ($file in $files) {
    Write-Host "  Uploading $file..." -NoNewline
    
    try {
        $ftpUri = "ftp://${FtpServer}/${RemotePath}/${file}"
        
        $ftpRequest = [System.Net.FtpWebRequest]::Create($ftpUri)
        $ftpRequest.Credentials = New-Object System.Net.NetworkCredential($FtpUser, $FtpPass)
        $ftpRequest.Method = [System.Net.WebRequestMethods+Ftp]::UploadFile
        $ftpRequest.UseBinary = $true
        $ftpRequest.UsePassive = $true
        $ftpRequest.KeepAlive = $false
        
        $fileContent = [System.IO.File]::ReadAllBytes((Resolve-Path $file))
        $ftpRequest.ContentLength = $fileContent.Length
        
        $requestStream = $ftpRequest.GetRequestStream()
        $requestStream.Write($fileContent, 0, $fileContent.Length)
        $requestStream.Close()
        
        $response = $ftpRequest.GetResponse()
        $statusCode = $response.StatusCode
        
        if ($statusCode -eq [System.Net.FtpStatusCode]::ClosingData -or 
            $statusCode -eq [System.Net.FtpStatusCode]::CommandOK) {
            Write-Host " OK" -ForegroundColor Green
            $uploaded++
        } else {
            Write-Host " FAILED" -ForegroundColor Red
            Write-Host "    Status: $statusCode" -ForegroundColor Red
            $failed++
        }
        
        $response.Close()
    }
    catch {
        Write-Host " FAILED" -ForegroundColor Red
        Write-Host "    Error: $($_.Exception.Message)" -ForegroundColor Red
        $failed++
    }
}

Write-Host ""
if ($failed -eq 0) {
    Write-Host "=== Deployment completed successfully! ===" -ForegroundColor Green
    Write-Host "Files uploaded: $uploaded" -ForegroundColor Green
    Write-Host ""
    Write-Host "Check site: https://matraspoint.ru" -ForegroundColor Cyan
} else {
    Write-Host "=== Deployment completed with errors ===" -ForegroundColor Red
    Write-Host "Success: $uploaded, Failed: $failed" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "If FTP failed, try uploading manually through Beget file manager" -ForegroundColor Yellow
}

