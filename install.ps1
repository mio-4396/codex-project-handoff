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
$files = @(
    'skills/handoff/SKILL.md'
    'skills/handoff/agents/openai.yaml'
    'skills/resume-project/SKILL.md'
    'skills/resume-project/agents/openai.yaml'
    'prompts/项目交接.md'
    'prompts/项目接续.md'
)

# 先检查全部文件及父目录，发现冲突时不写入任何文件。
$pending = foreach ($name in $files) {
    $source = Join-Path $PSScriptRoot $name
    $target = Join-Path $root $name
    if (-not [IO.File]::Exists($source)) { throw "缺少安装源文件 $source" }

    if ([IO.File]::Exists($target)) {
        $expected = [IO.File]::ReadAllBytes($source)
        if ([IO.FileInfo]::new($target).Length -ne $expected.Length -or
            -not [Collections.StructuralComparisons]::StructuralEqualityComparer.Equals(
                $expected, [IO.File]::ReadAllBytes($target))) {
            throw "文件内容冲突，已停止安装并保留原文件 $target"
        }
        Write-Host "内容相同，跳过 $target"
        continue
    }
    if ([IO.Directory]::Exists($target)) { throw "目标文件名已被目录占用 $target" }
    $dir = [IO.Path]::GetDirectoryName($target)
    while ($dir -and -not [IO.Directory]::Exists($dir)) {
        if ([IO.File]::Exists($dir)) { throw "目标目录名已被文件占用 $dir" }
        $dir = [IO.Path]::GetDirectoryName($dir)
    }
    [pscustomobject]@{ Source = $source; Target = $target }
}

foreach ($file in $pending) {
    if ($PSCmdlet.ShouldProcess($file.Target, '安装')) {
        [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($file.Target))
        [IO.File]::Copy($file.Source, $file.Target, $false)
        Write-Host "已安装 $($file.Target)"
    }
}
