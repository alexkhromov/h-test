<#
.SYNOPSIS
  Записывает значение в config\.env (добавляет или заменяет), НЕ показывая содержимое файла.
  Имя переменной (без значения) добавляется в config\env.example, если его там нет.

  Нужен, чтобы Claude мог сохранить логин/пароль, которые пользователь дал в чате,
  не читая config\.env и не вписывая секреты в код тестов.

.EXAMPLE
  .\scripts\set-secret.ps1 USER_MANAGER_LOGIN 'manager01'
  .\scripts\set-secret.ps1 USER_MANAGER_PASSWORD 'P@ss''word'     # одинарная кавычка внутри — удваивается
#>
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Name,
    [Parameter(Mandatory = $true, Position = 1)]
    [AllowEmptyString()]
    [string]$Value,
    [string]$EnvFile,
    [string]$ExampleFile
)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
if (-not $EnvFile) { $EnvFile = Join-Path $root 'config\.env' }
if (-not $ExampleFile) { $ExampleFile = Join-Path $root 'config\env.example' }
$utf8 = New-Object Text.UTF8Encoding $false

if ($Name -cnotmatch '^[A-Z][A-Z0-9_]*$') { throw "Имя '$Name' недопустимо: только заглавные латинские буквы, цифры и _, например USER_MANAGER_LOGIN" }
if ($Value -match '[\r\n]') { throw 'Значение не может содержать перевод строки' }
# Пробелы по краям сохраняем кавычками (загрузчики снимают внешние кавычки)
$stored = if ($Value -ne $Value.Trim()) { "`"$Value`"" } else { $Value }

function Set-Line([string]$File, [string]$Line, [bool]$Replace) {
    $lines = New-Object System.Collections.Generic.List[string]
    if (Test-Path $File) { $lines.AddRange([string[]][IO.File]::ReadAllLines($File, $utf8)) }
    $idx = -1
    for ($i = 0; $i -lt $lines.Count; $i++) {
        if ($lines[$i] -match "^\s*$([regex]::Escape($Name))\s*=") { $idx = $i; break }
    }
    if ($idx -ge 0) {
        if (-not $Replace) { return $false }
        $lines[$idx] = $Line
    } else {
        $lines.Add($Line)
    }
    [IO.File]::WriteAllText($File, (($lines -join "`r`n") + "`r`n"), $utf8)
    return $true
}

if (-not (Test-Path $EnvFile) -and (Test-Path $ExampleFile)) { Copy-Item $ExampleFile $EnvFile }
Set-Line $EnvFile "$Name=$stored" $true | Out-Null
$addedToExample = Set-Line $ExampleFile "$Name=" $false

# Значение не выводим
Write-Host "Сохранено в config\.env: $Name (значение скрыто)"
if ($addedToExample) { Write-Host "Имя $Name добавлено в config\env.example (без значения)" }
