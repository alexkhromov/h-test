<#
.SYNOPSIS
  Запуск Claude Code для текущего проекта.

  - Все данные Claude (история, транскрипты, память, настройки, вход) хранятся в .claude
    ОСНОВНОЙ папки репозитория (шаблона main) — вход в Claude один на все проекты.
  - Контекст разделяется по папкам: у каждого проекта (worktree) своя папка, значит
    своя история и память в .claude\projects\<ключ-папки>. Мешанины нет.

.EXAMPLE
  .\scripts\claude.ps1
  .\scripts\claude.ps1 --continue
#>
. (Join-Path $PSScriptRoot 'lib\common.ps1')

$root = Split-Path $PSScriptRoot -Parent
try { $main = Get-MainRoot $root } catch { $main = $root }
try { $branch = Invoke-Git -C $root branch --show-current } catch { $branch = '?' }

$configDir = Join-Path $main '.claude'
Install-ClaudeSettings $main
$key = Get-ClaudeProjectKey $root
Write-Host "Проект (ветка): $branch"
Write-Host "Папка:          $root"
Write-Host "Контекст:       $configDir\projects\$key"

if ($root -eq $main -and $branch -ne 'main') {
    Write-Warning ("В папке шаблона открыта ветка '$branch'. Контекст смешается с контекстом шаблона, " +
        "а config\.env общий. Для проекта используйте отдельную папку: .\scripts\new-project.ps1 $branch")
}

$prev = $env:CLAUDE_CONFIG_DIR
$env:CLAUDE_CONFIG_DIR = $configDir
Push-Location $root
try {
    & claude @args
} finally {
    Pop-Location
    $env:CLAUDE_CONFIG_DIR = $prev
}
