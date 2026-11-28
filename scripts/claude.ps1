<#
.SYNOPSIS
  Запуск Claude Code так, чтобы ВСЕ его данные (история промптов, транскрипты сессий,
  память, настройки, авторизация) хранились в <проект>\.claude, а не в %USERPROFILE%\.claude.

.EXAMPLE
  .\scripts\claude.ps1
  .\scripts\claude.ps1 --continue
#>
$root = Split-Path $PSScriptRoot -Parent
$prev = $env:CLAUDE_CONFIG_DIR
$env:CLAUDE_CONFIG_DIR = Join-Path $root '.claude'
Push-Location $root
try {
    & claude @args
} finally {
    Pop-Location
    $env:CLAUDE_CONFIG_DIR = $prev
}
