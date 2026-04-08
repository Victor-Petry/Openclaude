# Cria o atalho na area de trabalho
$desktop = [System.Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktop "OpenClaude.lnk"
$scriptPath = Join-Path $PSScriptRoot "start-openclaude.ps1"

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = "powershell.exe"
$shortcut.Arguments = "-ExecutionPolicy Bypass -NoExit -File `"$scriptPath`""
$shortcut.WorkingDirectory = $desktop
$shortcut.Description = "OpenClaude - Qwen AI (OpenRouter Free)"
$shortcut.WindowStyle = 1

# Icone do Claude mascot
$claudeIcon = Join-Path $PSScriptRoot "claude-icon.ico"
$shortcut.IconLocation = "$claudeIcon,0"

$shortcut.Save()

Write-Host ""
Write-Host "  Atalho 'OpenClaude' criado na area de trabalho!" -ForegroundColor Green
Write-Host "  Local: $shortcutPath" -ForegroundColor DarkGray
Write-Host ""
