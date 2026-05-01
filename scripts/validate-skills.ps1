param(
    [string]$RepoRoot = $(Split-Path -Path $PSScriptRoot -Parent)
)

$ErrorActionPreference = "Stop"

function Get-FrontmatterValue {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Frontmatter,

        [Parameter(Mandatory = $true)]
        [string]$Key
    )

    $match = [Regex]::Match($Frontmatter, "(?m)^$Key\s*:\s*(.+?)\s*$")
    if (-not $match.Success) {
        return $null
    }

    $value = $match.Groups[1].Value.Trim()

    if ($value.Length -ge 2) {
        if (($value.StartsWith('"') -and $value.EndsWith('"')) -or ($value.StartsWith("'") -and $value.EndsWith("'"))) {
            return $value.Substring(1, $value.Length - 2)
        }
    }

    return $value
}

function Get-SkillReferences {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Content
    )

    $matches = [Regex]::Matches($Content, '`((references|scripts|assets)/[^`]+)`')
    foreach ($match in $matches) {
        $match.Groups[1].Value
    }
}

$resolvedRepoRoot = (Resolve-Path $RepoRoot).Path
$skillsRoot = Join-Path $resolvedRepoRoot "skills"

if (-not (Test-Path -LiteralPath $skillsRoot -PathType Container)) {
    throw "Skills root not found: $skillsRoot"
}

$errors = New-Object System.Collections.Generic.List[string]
$skillDirs = Get-ChildItem -LiteralPath $skillsRoot -Directory | Sort-Object Name

foreach ($skillDir in $skillDirs) {
    $skillFile = Join-Path $skillDir.FullName "SKILL.md"
    if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
        $errors.Add("[$($skillDir.Name)] Missing SKILL.md")
        continue
    }

    $content = Get-Content -LiteralPath $skillFile -Raw
    $frontmatterMatch = [Regex]::Match($content, "(?s)^---\s*\r?\n(.*?)\r?\n---")
    if (-not $frontmatterMatch.Success) {
        $errors.Add("[$($skillDir.Name)] Missing frontmatter block")
        continue
    }

    $frontmatter = $frontmatterMatch.Groups[1].Value
    $name = Get-FrontmatterValue -Frontmatter $frontmatter -Key "name"
    $description = Get-FrontmatterValue -Frontmatter $frontmatter -Key "description"

    if ([string]::IsNullOrWhiteSpace($name)) {
        $errors.Add("[$($skillDir.Name)] Missing frontmatter name")
    }
    elseif ($name -ne $skillDir.Name) {
        $errors.Add("[$($skillDir.Name)] frontmatter name '$name' does not match directory '$($skillDir.Name)'")
    }

    if ([string]::IsNullOrWhiteSpace($description)) {
        $errors.Add("[$($skillDir.Name)] Missing frontmatter description")
    }

    foreach ($relativePath in (Get-SkillReferences -Content $content | Sort-Object -Unique)) {
        $targetPath = Join-Path $skillDir.FullName $relativePath
        if (-not (Test-Path -LiteralPath $targetPath)) {
            $errors.Add("[$($skillDir.Name)] Referenced file not found: $relativePath")
        }
    }
}

if ($errors.Count -gt 0) {
    foreach ($entry in $errors) {
        Write-Host $entry
    }
    exit 1
}

Write-Host "Validation passed."
