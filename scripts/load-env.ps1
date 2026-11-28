<#
.SYNOPSIS
  Загружает секреты из config/.env во временные переменные окружения (только текущий процесс).

.EXAMPLE
  .\scripts\load-env.ps1                       # загрузить в текущую сессию PowerShell
  .\scripts\load-env.ps1 -Run npx playwright test   # загрузить, выполнить команду и очистить
  .\scripts\load-env.ps1 -Clear                # удалить переменные из сессии
  .\scripts\load-env.ps1 -EnvFile config\.env.stage
#>
param(
    [string]$EnvFile,
    [switch]$Clear,
    [Parameter(ValueFromRemainingArguments = $true)][string[]]$Run
)

$root = Split-Path $PSScriptRoot -Parent
if (-not $EnvFile) { $EnvFile = Join-Path $root 'config\.env' }

if (-not (Test-Path $EnvFile)) {
    Write-Error "Файл $EnvFile не найден. Скопируйте config\.env.example в config\.env и заполните."
    exit 1
}

$vars = [ordered]@{}
foreach ($line in Get-Content $EnvFile -Encoding UTF8) {
    $t = $line.Trim()
    if (-not $t -or $t.StartsWith('#')) { continue }
    $i = $t.IndexOf('=')
    if ($i -lt 1) { continue }
    $k = $t.Substring(0, $i).Trim()
    $v = $t.Substring($i + 1).Trim()
    if ($v.Length -ge 2 -and (($v[0] -eq '"' -and $v[-1] -eq '"') -or ($v[0] -eq "'" -and $v[-1] -eq "'"))) {
        $v = $v.Substring(1, $v.Length - 2)
    }
    $vars[$k] = $v
}

if ($Clear) {
    foreach ($k in $vars.Keys) { [Environment]::SetEnvironmentVariable($k, $null, 'Process') }
    Write-Host "Удалено переменных: $($vars.Count)"
    return
}

foreach ($k in $vars.Keys) { [Environment]::SetEnvironmentVariable($k, $vars[$k], 'Process') }
# Значения не выводим — только имена
Write-Host "Загружено переменных: $($vars.Count) ($($vars.Keys -join ', '))"

if ($Run) {
    try {
        $cmd = $Run[0]; $cmdArgs = @($Run | Select-Object -Skip 1)
        & $cmd @cmdArgs
        $code = $LASTEXITCODE
    } finally {
        foreach ($k in $vars.Keys) { [Environment]::SetEnvironmentVariable($k, $null, 'Process') }
    }
    exit $code
}
