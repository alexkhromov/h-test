<#
.SYNOPSIS
  Первичная настройка после git clone (выполнять в папке шаблона). Повторный запуск безопасен.

  - проверяет Node.js, git, Claude Code
  - ставит зависимости (npm ci) и браузер Playwright (chromium)
  - создаёт config\.env из шаблона (если его нет)
  - создаёт .claude\settings.json из config\claude\settings.json (если его нет)

.EXAMPLE
  .\scripts\setup.ps1
  .\scripts\setup.ps1 -Reinstall    # переустановить node_modules
#>
param([switch]$Reinstall)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\common.ps1')
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
function Write-Step([string]$Text) { Write-Host "`n== $Text" -ForegroundColor Cyan }

Write-Step 'Проверка инструментов'
if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    throw 'Node.js не найден. Установите: winget install OpenJS.NodeJS.LTS — затем перезапустите терминал.'
}
Write-Host "Node.js $(node -v), npm $(npm -v)"
$git = Get-GitExe
Write-Host "git: $git"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Warning "git не в PATH. Добавьте $(Split-Path $git -Parent) в PATH, чтобы команды git работали в терминале."
}
if (Get-Command claude -ErrorAction SilentlyContinue) {
    Write-Host 'Claude Code: найден'
} else {
    Write-Warning 'Claude Code не найден. Установка: irm https://claude.ai/install.ps1 | iex'
}

Write-Step 'Зависимости npm'
if ($Reinstall -or -not (Test-Path (Join-Path $root 'node_modules'))) { Invoke-Native npm @('ci') } else { Write-Host 'node_modules уже есть (для переустановки: -Reinstall)' }

Write-Step 'Браузер Playwright (chromium)'
Invoke-Native npx @('playwright', 'install', 'chromium')

Write-Step 'Конфиги'
$envFile = Join-Path $root 'config\.env'
if (Test-Path $envFile) { Write-Host 'config\.env уже есть' } else {
    Copy-Item (Join-Path $root 'config\env.example') $envFile
    Write-Host 'Создан config\.env из шаблона'
}
Install-ClaudeSettings $root

Write-Host "`nГотово. Дальше:" -ForegroundColor Green
Write-Host '  .\scripts\claude.ps1                  # первый запуск Claude: вход в аккаунт'
Write-Host '  .\scripts\new-project.ps1 <имя>       # создать свой проект'
