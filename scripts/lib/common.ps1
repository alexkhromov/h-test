# Общие функции для PowerShell-скриптов проекта. Подключение: . (Join-Path $PSScriptRoot 'lib\common.ps1')

function Get-GitExe {
    $cmd = Get-Command git -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    foreach ($p in @("$env:ProgramFiles\Git\cmd\git.exe", "${env:ProgramFiles(x86)}\Git\cmd\git.exe", "$env:LOCALAPPDATA\Programs\Git\cmd\git.exe")) {
        if ($p -and (Test-Path $p)) { return $p }
    }
    throw 'git не найден. Установите Git for Windows или добавьте его в PATH.'
}

function Invoke-Git {
    $git = Get-GitExe
    # git пишет информационные сообщения в stderr; в PowerShell 5.1 при ErrorActionPreference=Stop
    # это превращается в исключение. Поэтому stderr выводим как обычный текст, а ошибку определяем по коду выхода.
    $prevEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & $git @args 2>&1 | ForEach-Object {
            if ($_ -is [System.Management.Automation.ErrorRecord]) { Write-Host $_.Exception.Message } else { $_ }
        }
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prevEap
    }
    if ($code -ne 0) { throw "git $($args -join ' ') завершился с кодом $code" }
    $out
}

# Корень основной папки репозитория (где лежит шаблон main и общий .claude).
# Для worktree-папки проекта возвращает основную папку, а не саму worktree.
function Get-MainRoot([string]$From) {
    $common = Invoke-Git -C $From rev-parse --path-format=absolute --git-common-dir
    return (Split-Path ($common -replace '/', '\') -Parent)
}

# Так Claude Code называет папку контекста проекта: C:\QA\HES\h-test -> C--QA-HES-h-test
function Get-ClaudeProjectKey([string]$Path) {
    return ($Path -replace '[^A-Za-z0-9]', '-')
}
