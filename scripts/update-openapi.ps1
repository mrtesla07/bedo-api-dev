param(
    [string]$Url = 'http://bot.it-cloud.online:8080/openapi.json',
    [string]$Output = (Join-Path $PSScriptRoot '..\openapi\bot-admin-openapi.json')
)

Write-Host "Скачиваю OpenAPI спецификацию из $Url ..."
Invoke-WebRequest -Uri $Url -OutFile $Output -UseBasicParsing
Write-Host "Файл обновлён: $Output"
