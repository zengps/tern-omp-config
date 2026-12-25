#requires -Version 7.5
[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$ConfigDir = $(if ($env:TERN_CONFIG_DIR) { $env:TERN_CONFIG_DIR } else { Join-Path $env:APPDATA 'Tern' }),
    [switch]$Shortcut,
    [string]$ShortcutDir = [Environment]::GetFolderPath('DesktopDirectory'),
    [string]$WorkDir = $HOME,
    [string]$TernExe = 'tern.exe',
    [string]$OmpExe = 'omp.exe'
)

$ErrorActionPreference = 'Stop'
if (-not $IsWindows) { throw '此脚本用于 Windows。' }

function Read-Settings([string]$Path) {
    $data = Get-Content -LiteralPath $Path -Raw -Encoding utf8 |
        ConvertFrom-Json -AsHashtable -DateKind String -NoEnumerate
    if ($data -isnot [hashtable]) { throw "配置必须是 JSON 对象：$Path" }
    return $data
}

function Merge-Settings([hashtable]$Current, [hashtable]$Preset) {
    foreach ($key in $Preset.Keys) {
        if ($Current[$key] -is [hashtable] -and $Preset[$key] -is [hashtable]) {
            Merge-Settings $Current[$key] $Preset[$key]
        } else {
            $Current[$key] = $Preset[$key]
        }
    }
}

$ConfigDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ConfigDir)
$settings = Join-Path $ConfigDir 'settings.json'
$theme = Join-Path $ConfigDir 'themes/omp-terminal.css'
$source = Join-Path $PSScriptRoot 'tern/themes/omp-terminal.css'
$preset = Read-Settings (Join-Path $PSScriptRoot 'tern/settings.json')
if (Test-Path -LiteralPath $settings) {
    $current = Read-Settings $settings
    $before = ConvertTo-Json -InputObject $current -Depth 100 -WarningAction Stop
    Merge-Settings $current $preset
} else {
    $current = $preset
    $before = $null
}
$after = ConvertTo-Json -InputObject $current -Depth 100 -WarningAction Stop
$installedHash = if (Test-Path -LiteralPath $theme) { (Get-FileHash -LiteralPath $theme).Hash }
$changeTheme = (Get-FileHash -LiteralPath $source).Hash -ne $installedHash

if ($Shortcut) {
    $link = Join-Path (Resolve-Path -LiteralPath $ShortcutDir).ProviderPath 'Tern OMP.lnk'
    if (Test-Path -LiteralPath $link) {
        Write-Warning "保留已有快捷方式：$link"
        $Shortcut = $false
    } else {
        $WorkDir = (Resolve-Path -LiteralPath $WorkDir).ProviderPath
        if (-not (Test-Path -LiteralPath $WorkDir -PathType Container)) { throw '工作目录必须是文件夹。' }
        $TernExe = (Get-Command -Name $TernExe -CommandType Application | Select-Object -First 1).Source
        $OmpExe = (Get-Command -Name $OmpExe -CommandType Application | Select-Object -First 1).Source
    }
}

if (($before -cne $after -or $changeTheme) -and $PSCmdlet.ShouldProcess($ConfigDir, '备份并应用 Tern 主题和设置')) {
    $backup = Join-Path $ConfigDir ('backups/omp-terminal-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
    foreach ($file in @($settings, $theme)) {
        if (Test-Path -LiteralPath $file -PathType Leaf) {
            $dest = Join-Path $backup ([IO.Path]::GetRelativePath($ConfigDir, $file))
            [void][IO.Directory]::CreateDirectory((Split-Path -Parent $dest))
            [IO.File]::Copy($file, $dest)
            Write-Host "已备份：$dest"
        }
    }
    [void][IO.Directory]::CreateDirectory((Split-Path -Parent $theme))
    if ($changeTheme) { [IO.File]::Copy($source, $theme, $true) }
    if ($before -cne $after) {
        $temp = Join-Path $ConfigDir ([IO.Path]::GetRandomFileName())
        try {
            [IO.File]::WriteAllText($temp, $after)
            [IO.File]::Move($temp, $settings, $true)
        } finally {
            [IO.File]::Delete($temp)
        }
    }
    Write-Host "已应用：$ConfigDir"
}

if ($Shortcut -and $PSCmdlet.ShouldProcess($link, '创建 Tern OMP 快捷方式')) {
    $item = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
    $item.TargetPath = $TernExe
    $item.WorkingDirectory = $WorkDir
    # Windows 命令行中，紧挨闭引号的反斜杠需要成对传入（例如盘符根目录）。
    $dirArg = $WorkDir -replace '\\$', '\\'
    $item.Arguments = '--dir "{0}" --exec="{1}"' -f $dirArg, $OmpExe
    $item.IconLocation = "$TernExe,0"
    $item.Save()
    Write-Host "已创建：$link"
}
