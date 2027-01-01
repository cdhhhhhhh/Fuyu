param(
    [Parameter(Mandatory = $true)]
    [string]$Destination
)

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot '..\..')).Path
$target = Join-Path $root 'src\desktop\tauri\target'
$release = Join-Path $target 'release'
$out = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Destination)
if (Test-Path -LiteralPath $out) {
    throw 'Choose a new directory. The existing build will be left untouched.'
}
$files = @(
    'fuyu.exe',
    'fuyu-cli.exe',
    'plugins-v3\host\main.mjs',
    'plugins-v3\builtins\builtins.json'
)
foreach ($file in $files) {
    if (-not (Test-Path -LiteralPath (Join-Path $release $file) -PathType Leaf)) {
        throw "Missing release file: $file"
    }
}
$revision = git -C $root rev-parse --verify HEAD
if ($LASTEXITCODE -ne 0) { throw 'Cannot identify the source commit.' }
New-Item -ItemType Directory -Path $out | Out-Null
New-Item -ItemType Directory -Path (Join-Path $out 'bin') | Out-Null
Copy-Item -LiteralPath (Join-Path $release 'fuyu.exe') -Destination $out
Copy-Item -LiteralPath (Join-Path $release 'fuyu-cli.exe') -Destination (Join-Path $out 'bin\fuyu.exe')
Copy-Item -LiteralPath (Join-Path $release 'plugins-v3') -Destination $out -Recurse
Copy-Item -LiteralPath (Join-Path $root 'LICENSE') -Destination $out
Copy-Item -LiteralPath (Join-Path $root 'docs\THIRD_PARTY_NOTICES.md') -Destination $out
Copy-Item -LiteralPath (Join-Path $root 'docs\features\codex-desktop-fork.md') -Destination (Join-Path $out 'README.md')
@(
    'Fuyu for Codex Desktop / Windows x64',
    "https://github.com/cdhhhhhhh/Fuyu/tree/$revision",
    'Keep this file beside fuyu.exe to disable official in-app updates.'
) | Set-Content -LiteralPath (Join-Path $out 'fuyu-personal.txt') -Encoding ascii
Write-Output (Join-Path $out 'fuyu.exe')
