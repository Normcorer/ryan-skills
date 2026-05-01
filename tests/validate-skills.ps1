$ErrorActionPreference = "Stop"

function Invoke-ValidationScenario {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Name,

        [Parameter(Mandatory = $true)]
        [string]$FixturePath,

        [Parameter(Mandatory = $true)]
        [int]$ExpectedExitCode,

        [string[]]$ExpectedOutput = @()
    )

    $repoRoot = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
    $validator = Join-Path $repoRoot "scripts/validate-skills.ps1"

    $previousErrorActionPreference = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $captured = & powershell -NoProfile -ExecutionPolicy Bypass -File $validator -RepoRoot $FixturePath 2>&1
    $ErrorActionPreference = $previousErrorActionPreference
    $actualExitCode = $LASTEXITCODE
    $outputText = ($captured | Out-String).Trim()
    $normalizedOutput = $outputText -replace "\s+", ""

    if ($actualExitCode -ne $ExpectedExitCode) {
        throw "[$Name] 期望退出码 $ExpectedExitCode，实际为 $actualExitCode。输出: $outputText"
    }

    foreach ($expected in $ExpectedOutput) {
        $normalizedExpected = $expected -replace "\s+", ""
        if (-not $normalizedOutput.Contains($normalizedExpected)) {
            throw "[$Name] 输出未包含预期文本 '$expected'。实际输出: $outputText"
        }
    }
}

$fixturesRoot = Join-Path $PSScriptRoot "fixtures"

Invoke-ValidationScenario `
    -Name "valid-repo" `
    -FixturePath (Join-Path $fixturesRoot "valid-repo") `
    -ExpectedExitCode 0 `
    -ExpectedOutput @("Validation passed")

Invoke-ValidationScenario `
    -Name "missing-skill-file" `
    -FixturePath (Join-Path $fixturesRoot "missing-skill-file") `
    -ExpectedExitCode 1 `
    -ExpectedOutput @("SKILL.md")

Invoke-ValidationScenario `
    -Name "name-mismatch" `
    -FixturePath (Join-Path $fixturesRoot "name-mismatch") `
    -ExpectedExitCode 1 `
    -ExpectedOutput @("frontmatter name")

Invoke-ValidationScenario `
    -Name "missing-reference" `
    -FixturePath (Join-Path $fixturesRoot "missing-reference") `
    -ExpectedExitCode 1 `
    -ExpectedOutput @("references/api.md")

Write-Host "All validation scenarios passed."
