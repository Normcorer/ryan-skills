param(
    [string]$RepoRoot = $(Split-Path -Path $PSScriptRoot -Parent),
    [string]$TargetRoot = (Join-Path $HOME ".agents/skills"),
    [ValidateSet("Copy", "Link")]
    [string]$Mode = "Copy",
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$resolvedRepoRoot = (Resolve-Path $RepoRoot).Path
$skillsRoot = Join-Path $resolvedRepoRoot "skills"

if (-not (Test-Path -LiteralPath $skillsRoot -PathType Container)) {
    throw "Skills root not found: $skillsRoot"
}

if (-not (Test-Path -LiteralPath $TargetRoot)) {
    New-Item -ItemType Directory -Path $TargetRoot -Force | Out-Null
}

$skillDirs = Get-ChildItem -LiteralPath $skillsRoot -Directory | Sort-Object Name
if ($skillDirs.Count -eq 0) {
    throw "No skills found under: $skillsRoot"
}

foreach ($skillDir in $skillDirs) {
    $targetPath = Join-Path $TargetRoot $skillDir.Name

    if (Test-Path -LiteralPath $targetPath) {
        if (-not $Force) {
            throw "Target already exists: $targetPath. Re-run with -Force to replace it."
        }

        Remove-Item -LiteralPath $targetPath -Recurse -Force
    }

    if ($Mode -eq "Link") {
        New-Item -ItemType SymbolicLink -Path $targetPath -Target $skillDir.FullName | Out-Null
    }
    else {
        Copy-Item -LiteralPath $skillDir.FullName -Destination $targetPath -Recurse
    }

    Write-Host "Installed $($skillDir.Name) -> $targetPath"
}

Write-Host "Codex skills install completed."
