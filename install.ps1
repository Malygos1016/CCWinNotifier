# Claude Code Hooks 一键安装脚本
# 用法: 在 PowerShell 里运行 .\install.ps1
# 作用: 把 settings-snippet.json 里的 hooks 合并到 ~/.claude/settings.json

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$snippetPath = Join-Path $here 'settings-snippet.json'
$settingsPath = Join-Path $env:USERPROFILE '.claude\settings.json'

if (!(Test-Path $snippetPath)) {
    Write-Host "找不到 settings-snippet.json: $snippetPath" -ForegroundColor Red
    exit 1
}

$snippet = Get-Content $snippetPath -Raw -Encoding UTF8 | ConvertFrom-Json

if (Test-Path $settingsPath) {
    Write-Host "已发现现有 settings.json，备份到 settings.json.bak" -ForegroundColor Yellow
    Copy-Item $settingsPath "$settingsPath.bak" -Force
    $settings = Get-Content $settingsPath -Raw -Encoding UTF8 | ConvertFrom-Json
} else {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $settingsPath) | Out-Null
    $settings = [PSCustomObject]@{}
}

if (-not ($settings.PSObject.Properties.Name -contains 'hooks')) {
    $settings | Add-Member -NotePropertyName 'hooks' -NotePropertyValue ([PSCustomObject]@{})
}
foreach ($name in $snippet.hooks.PSObject.Properties.Name) {
    if ($settings.hooks.PSObject.Properties.Name -contains $name) {
        $settings.hooks.PSObject.Properties.Remove($name)
    }
    $settings.hooks | Add-Member -NotePropertyName $name -NotePropertyValue $snippet.hooks.$name
}

$settings | ConvertTo-Json -Depth 20 | Out-File $settingsPath -Encoding UTF8
Write-Host "[OK] 安装完成: $settingsPath" -ForegroundColor Green
Write-Host "重启 Claude Code 或在会话里运行 /hooks 让配置生效。" -ForegroundColor Cyan