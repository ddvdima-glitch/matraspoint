# Add SSH public key to server
# Usage: .\add_ssh_key.ps1

$Server = "infoddta.beget.tech"
$User = "infoddta_ddv"
$sshKeyPath = "$env:USERPROFILE\.ssh\id_rsa.pub"

if (-not (Test-Path $sshKeyPath)) {
    Write-Host "ERROR: SSH public key not found: $sshKeyPath" -ForegroundColor Red
    exit 1
}

Write-Host "Reading public key..." -ForegroundColor Cyan
$pubKeyContent = Get-Content $sshKeyPath -Raw
$pubKeyContent = $pubKeyContent.Trim()

Write-Host ""
Write-Host "Adding key to server..." -ForegroundColor Yellow
Write-Host "You will be asked for password: Ddvdima82+" -ForegroundColor Yellow
Write-Host ""

$sshPath = "C:\Program Files\Git\usr\bin\ssh.exe"
if (-not (Test-Path $sshPath)) {
    Write-Host "ERROR: Git not installed or ssh not found" -ForegroundColor Red
    exit 1
}

# Create command to add key
$command = "mkdir -p ~/.ssh; echo '$pubKeyContent' >> ~/.ssh/authorized_keys; chmod 600 ~/.ssh/authorized_keys; chmod 700 ~/.ssh"

Write-Host "Executing on server..." -ForegroundColor Cyan
& $sshPath -o StrictHostKeyChecking=no "${User}@${Server}" $command

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "=== SSH key added successfully! ===" -ForegroundColor Green
    Write-Host "Now you can run .\deploy.ps1 without password" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "ERROR: Failed to add SSH key" -ForegroundColor Red
    Write-Host "Try adding manually:" -ForegroundColor Yellow
    Write-Host "1. Copy content of: $sshKeyPath" -ForegroundColor Cyan
    Write-Host "2. SSH to server and run:" -ForegroundColor Cyan
    Write-Host "   mkdir -p ~/.ssh" -ForegroundColor White
    Write-Host "   echo 'PUBLIC_KEY' >> ~/.ssh/authorized_keys" -ForegroundColor White
    Write-Host "   chmod 600 ~/.ssh/authorized_keys" -ForegroundColor White
    Write-Host "   chmod 700 ~/.ssh" -ForegroundColor White
}

