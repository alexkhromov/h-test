<#
.SYNOPSIS
  Создаёт новый тестируемый проект на основе шаблона main:
  ветку + отдельную папку (git worktree) со своими секретами, зависимостями и своим контекстом Claude.

.DESCRIPTION
  По умолчанию папка проекта: <папка рядом с шаблоном>\h-test-projects\<имя>.
  Если ветка уже существует (локально или на GitHub) — она подключается, а не создаётся заново.

.EXAMPLE
  .\scripts\new-project.ps1 bank-x
  .\scripts\new-project.ps1 bank-x -Path D:\work\bank-x
  .\scripts\new-project.ps1 bank-x -SkipInstall
#>
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidatePattern('^[A-Za-z0-9][A-Za-z0-9._-]*$')]
    [string]$Name,
    [string]$Base = 'main',
    [string]$Path,
    [switch]$SkipInstall
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\common.ps1')

$main = Get-MainRoot $PSScriptRoot
if (-not $Path) { $Path = Join-Path (Split-Path $main -Parent) "h-test-projects\$Name" }
$Path = [IO.Path]::GetFullPath($Path)
if (Test-Path $Path) { throw "Папка $Path уже существует" }

try { Invoke-Git -C $main fetch --quiet origin | Out-Null } catch { Write-Warning 'Не удалось обновить ветки с GitHub (нет сети?) — проверяю только локальные' }
$branches = @(Invoke-Git -C $main for-each-ref --format='%(refname)' "refs/heads/$Name" "refs/remotes/origin/$Name")
$local = $branches -contains "refs/heads/$Name"
$remote = $branches -contains "refs/remotes/origin/$Name"

if ($local -or $remote) {
    Write-Host "Ветка $Name уже существует — подключаю её в папку $Path"
    Invoke-Git -C $main worktree add $Path $Name
} else {
    Write-Host "Создаю ветку $Name от $Base в папке $Path"
    Invoke-Git -C $main worktree add -b $Name $Path $Base
}

# Свой файл секретов для проекта
$envFile = Join-Path $Path 'config\.env'
if (-not (Test-Path $envFile)) { Copy-Item (Join-Path $Path 'config\env.example') $envFile }

if (-not $SkipInstall) {
    Push-Location $Path
    try { Invoke-Native npm @('ci') } finally { Pop-Location }
}

$key = Get-ClaudeProjectKey $Path
Write-Host ''
Write-Host "Готово. Проект: $Name"
Write-Host "  Папка:            $Path"
Write-Host "  Секреты:          $envFile  (заполнить)"
Write-Host "  Контекст Claude:  $main\.claude\projects\$key"
Write-Host ''
Write-Host 'Дальше:'
Write-Host "  cd `"$Path`""
Write-Host '  .\scripts\claude.ps1'
Write-Host "  git push -u origin $Name     # опубликовать ветку"
