# Upload files to server via FTP
$ftpServer = "infoddta.beget.tech"
$ftpUser = "infoddta_ddv"
$ftpPass = "Ddvdima82+"
$remotePath = "/domains/matraspoint.ru/public_html/"

$files = @("index.html", "styles.css")

foreach ($file in $files) {
    $localFile = Join-Path $PSScriptRoot $file
    $remoteFile = $remotePath + $file
    $ftpUri = "ftp://$ftpServer$remoteFile"
    
    Write-Host "Uploading $file..." -ForegroundColor Yellow
    
    try {
        $ftpRequest = [System.Net.FtpWebRequest]::Create($ftpUri)
        $ftpRequest.Credentials = New-Object System.Net.NetworkCredential($ftpUser, $ftpPass)
        $ftpRequest.Method = [System.Net.WebRequestMethods+Ftp]::UploadFile
        $ftpRequest.UseBinary = $true
        $ftpRequest.UsePassive = $true
        
        $fileContent = [System.IO.File]::ReadAllBytes($localFile)
        $ftpRequest.ContentLength = $fileContent.Length
        
        $requestStream = $ftpRequest.GetRequestStream()
        $requestStream.Write($fileContent, 0, $fileContent.Length)
        $requestStream.Close()
        
        $response = $ftpRequest.GetResponse()
        Write-Host "Success: $file uploaded!" -ForegroundColor Green
        $response.Close()
    }
    catch {
        Write-Host "Error uploading $file : $_" -ForegroundColor Red
    }
}

Write-Host "Done! Check site: https://matraspoint.ru" -ForegroundColor Cyan
