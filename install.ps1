[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateScript({ -not [string]::IsNullOrWhiteSpace($_) })]
    [string]$Destination = $env:CODEX_HOME
)

$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($Destination)) {
    $Destination = Join-Path $HOME '.codex'
}
$root = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
# 路径与已发布的 v1.0 安装包逐一对应。只允许自动升级与旧版完全一致的文件。
$v10 = [ordered]@{
    'skills/handoff/SKILL.md'                = '67a2ff9887af2a2f02f6c7122ff5884d972f8fc80ddbe32d0daa12fa6f9a2199'
    'skills/handoff/agents/openai.yaml'      = '7e2503689bb0a2e339259684ae71698c8285bba171a20edbb5c69c521def4365'
    'skills/resume-project/SKILL.md'         = '980ecaddab0c80b6951fcec7f38cf5ec4a7e01ff3b4d1f7da0794c63abb5b21b'
    'skills/resume-project/agents/openai.yaml' = '38744aa401e63a4159802ca31ae817c6a5b783f189c93780eee832ce66e5fe8d'
    'prompts/项目交接.md'                     = '7b0f1cbd3df7c27c8c9182ce3e834d889e619fd2becceffab9cf914a483a1f1a'
    'prompts/项目接续.md'                     = '978c211d8d162de44036bf8b21564c42a679b478738ef836855f130998a17e8e'
}

function Get-HandoffDigest([string]$Path) {
    $sha = [Security.Cryptography.SHA256]::Create()
    try {
        $bytes = $sha.ComputeHash([IO.File]::ReadAllBytes($Path))
        return [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
    } finally {
        $sha.Dispose()
    }
}

# 先检查全部文件及父目录，发现冲突时不写入任何文件。
$pending = foreach ($name in $v10.Keys) {
    $source = Join-Path $PSScriptRoot $name
    $target = Join-Path $root $name
    if (-not [IO.File]::Exists($source)) { throw "缺少安装源文件 $source" }

    $upgrade = [IO.File]::Exists($target)
    if ($upgrade) {
        $current = Get-HandoffDigest $target
        if ($current -eq (Get-HandoffDigest $source)) {
            Write-Host "内容相同，跳过 $target"
            continue
        }
        if ($current -ne $v10[$name] -or
            [IO.File]::GetAttributes($target).HasFlag([IO.FileAttributes]::ReparsePoint)) {
            throw "文件内容冲突，已停止安装并保留原文件 $target"
        }
    }
    if ([IO.Directory]::Exists($target)) { throw "目标文件名已被目录占用 $target" }
    $dir = [IO.Path]::GetDirectoryName($target)
    while ($dir -and -not [IO.Directory]::Exists($dir)) {
        if ([IO.File]::Exists($dir)) { throw "目标目录名已被文件占用 $dir" }
        $dir = [IO.Path]::GetDirectoryName($dir)
    }
    [pscustomobject]@{ Name = $name; Source = $source; Target = $target; Upgrade = $upgrade }
}

$runId = [Guid]::NewGuid().ToString('N')
$backupRoot = Join-Path $root "backups/codex-project-handoff/v1.0-$runId"
foreach ($file in $pending) {
    if (-not $file.Upgrade) {
        if (-not $PSCmdlet.ShouldProcess($file.Target, '安装')) { continue }
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($file.Target))
        [IO.File]::Copy($file.Source, $file.Target, $false)
        Write-Host "已安装 $($file.Target)"
        continue
    }

    if (-not $PSCmdlet.ShouldProcess($file.Target, '备份并升级 v1.0')) { continue }
    $backup = Join-Path $backupRoot $file.Name
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($backup))
    $temp = "$($file.Target).$runId.tmp"
    [IO.File]::Copy($file.Source, $temp, $false)
    try {
        if ((Get-HandoffDigest $file.Target) -ne $v10[$file.Name]) {
            throw "安装期间文件已变更，保留原文件 $($file.Target)"
        }
        [IO.File]::Replace($temp, $file.Target, $backup)
        Write-Host "已升级 $($file.Target)，原文件备份到 $backup"
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}
