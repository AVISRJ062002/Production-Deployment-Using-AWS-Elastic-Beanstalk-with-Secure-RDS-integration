$ErrorActionPreference = "Stop"

$applicationUrl = terraform output -raw application_url
$environmentName = terraform output -raw beanstalk_environment_name

Write-Host "Calling application root endpoint..."
Invoke-WebRequest -Uri $applicationUrl -UseBasicParsing | Select-Object -ExpandProperty Content

Write-Host "Calling application health endpoint..."
Invoke-WebRequest -Uri "$applicationUrl/health" -UseBasicParsing | Select-Object -ExpandProperty Content

Write-Host "Reading Elastic Beanstalk environment health..."
aws elasticbeanstalk describe-environment-health --environment-name $environmentName --attribute-names All
