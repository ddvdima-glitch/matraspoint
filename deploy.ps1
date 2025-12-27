# Automatic deployment to Beget via SSH
# Usage: .\deploy.ps1

param(
    [string]$Server = "infoddta.beget.tech",
    [string]$User = "infoddta_ddv",
    [string]$RemotePath = "/home/infoddta_ddv/domains/matraspoint.ru/public_html"
)

$ErrorActionPreference = "Continue"

Write-Host "=== Deployment to Beget ===" -ForegroundColor Cyan
Write-Host "Server: $Server" -ForegroundColor Yellow
Write-Host "User: $User" -ForegroundColor Yellow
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

# Check SSH key
$sshKeyPath = "$env:USERPROFILE\.ssh\id_rsa"
$sshKeyExists = Test-Path $sshKeyPath

if (-not $sshKeyExists) {
    Write-Host ""
    Write-Host "WARNING: SSH key not found!" -ForegroundColor Yellow
    Write-Host "SSH key is needed for automatic deployment." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Create SSH key? (y/n): " -NoNewline -ForegroundColor Cyan
    $createKey = Read-Host
    
    if ($createKey -eq "y" -or $createKey -eq "Y") {
        Write-Host "Creating SSH key..." -ForegroundColor Yellow
        
        $sshDir = "$env:USERPROFILE\.ssh"
        if (-not (Test-Path $sshDir)) {
            New-Item -ItemType Directory -Path $sshDir -Force | Out-Null
        }
        
        $keyGenPath = "C:\Program Files\Git\usr\bin\ssh-keygen.exe"
        if (Test-Path $keyGenPath) {
            & $keyGenPath -t rsa -b 4096 -f $sshKeyPath -N '""' -q
        } else {
            Write-Host "ERROR: ssh-keygen not found. Install Git." -ForegroundColor Red
            exit 1
        }
        
        Write-Host "Key created: $sshKeyPath" -ForegroundColor Green
        Write-Host ""
        Write-Host "Now add public key to server:" -ForegroundColor Yellow
        Write-Host "1. Copy content of file: $sshKeyPath.pub" -ForegroundColor Cyan
        Write-Host "2. Run on server:" -ForegroundColor Cyan
        Write-Host "   mkdir -p ~/.ssh" -ForegroundColor White
        Write-Host "   echo 'KEY_CONTENT' >> ~/.ssh/authorized_keys" -ForegroundColor White
        Write-Host "   chmod 600 ~/.ssh/authorized_keys" -ForegroundColor White
        Write-Host "   chmod 700 ~/.ssh" -ForegroundColor White
        Write-Host ""
        Write-Host "After installing key, run script again." -ForegroundColor Yellow
        exit 0
    } else {
        Write-Host "Continuing without SSH key (password will be required)" -ForegroundColor Yellow
    }
}

# Upload files via SCP
Write-Host ""
Write-Host "Uploading files to server..." -ForegroundColor Cyan

$scpPath = "C:\Program Files\Git\usr\bin\scp.exe"
if (-not (Test-Path $scpPath)) {
    Write-Host "ERROR: Git not installed or scp not found" -ForegroundColor Red
    Write-Host "Install Git: https://git-scm.com/download/win" -ForegroundColor Yellow
    exit 1
}

$uploaded = 0
$failed = 0

foreach ($file in $files) {
    Write-Host "  Uploading $file..." -NoNewline
    
    try {
        $scpArgs = @(
            "-o", "StrictHostKeyChecking=no",
            $file,
            "${User}@${Server}:${RemotePath}/"
        )
        
        if ($sshKeyExists) {
            $scpArgs = @("-i", $sshKeyPath) + $scpArgs
        }
        
        # Try to upload
        $output = & $scpPath $scpArgs 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " OK" -ForegroundColor Green
            $uploaded++
        } else {
            # Check if it's just asking for password
            $outputStr = $output | Out-String
            if ($outputStr -match "password" -or $outputStr -match "Password") {
                Write-Host " (password required)" -ForegroundColor Yellow
                Write-Host "    Enter password when prompted: Ddvdima82+" -ForegroundColor Yellow
                # Try again with password prompt
                & $scpPath $scpArgs
                if ($LASTEXITCODE -eq 0) {
                    Write-Host "    Uploaded after password" -ForegroundColor Green
                    $uploaded++
                } else {
                    Write-Host "    Upload failed" -ForegroundColor Red
                    $failed++
                }
            } else {
                Write-Host " FAILED" -ForegroundColor Red
                Write-Host "    Upload error: $outputStr" -ForegroundColor Red
                $failed++
            }
        }
    }
    catch {
        Write-Host " FAILED" -ForegroundColor Red
        Write-Host "    Error: $_" -ForegroundColor Red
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
}

