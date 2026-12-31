param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$Project,
    [string]$LintScope,
    [switch]$Private
)

$ErrorActionPreference = 'Stop'

$startMarker = '<!-- agent-standards:start -->'
$endMarker = '<!-- agent-standards:end -->'
$importLine = '@AGENTS.md'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$utf8Bom = New-Object System.Text.UTF8Encoding($true)

function Get-FileEncoding([string]$path) {
    $bytes = [System.IO.File]::ReadAllBytes($path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return $utf8Bom
    }
    return $utf8
}

function Copy-KitFolder([string]$source, [string]$target) {
    if (Test-Path -LiteralPath $target) {
        Remove-Item -LiteralPath $target -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $target) | Out-Null
    Copy-Item -LiteralPath $source -Destination $target -Recurse -Force
}

function Set-StandardsBlock([string]$path, [string]$body) {
    $exists = Test-Path -LiteralPath $path
    $text = ''
    $encoding = $utf8
    if ($exists) {
        $encoding = Get-FileEncoding $path
        $text = [System.IO.File]::ReadAllText($path)
    }

    $newline = "`n"
    if ($text.Contains("`r`n")) {
        $newline = "`r`n"
    }

    $block = "$startMarker`n$($body.Trim())`n$endMarker" -replace "`r?`n", $newline
    $start = $text.IndexOf($startMarker)
    $end = $text.IndexOf($endMarker)

    if ($start -ge 0 -and $end -gt $start) {
        $text = $text.Substring(0, $start) + $block + $text.Substring($end + $endMarker.Length)
    }
    elseif ($start -ge 0 -or $end -ge 0) {
        throw "$path has only one of the two agent-standards markers. Fix it and run again."
    }
    elseif ($text.Trim().Length -eq 0) {
        $text = $block + $newline
    }
    else {
        $text = $text.TrimEnd() + $newline + $newline + $block + $newline
    }

    [System.IO.File]::WriteAllText($path, $text, $encoding)
}

function Add-Import([string]$path, [string]$line) {
    $encoding = Get-FileEncoding $path
    $text = [System.IO.File]::ReadAllText($path)
    if ($text -match "(?m)^$([regex]::Escape($line))[ \t]*\r?$") {
        return
    }

    $newline = "`n"
    if ($text.Contains("`r`n")) {
        $newline = "`r`n"
    }

    $text = $text.TrimEnd() + $newline + $newline + $line + $newline
    [System.IO.File]::WriteAllText($path, $text, $encoding)
    $script:addedImport = $true
    Write-Host "Added $line to $path"
}

$script:addedImport = $false

$kit = $PSScriptRoot
$root = (Resolve-Path -LiteralPath $Project).ProviderPath

if (-not (Test-Path -LiteralPath $root -PathType Container)) {
    throw "Not a folder: $root"
}
if ($root.TrimEnd('\', '/') -eq $kit.TrimEnd('\', '/')) {
    throw 'Point the script at a project, not at the kit.'
}

$agentsFile = Join-Path $root 'AGENTS.md'
$createdAgentsFile = -not (Test-Path -LiteralPath $agentsFile)

Copy-KitFolder (Join-Path $kit 'standards') (Join-Path $root '.agents/standards')
Copy-Item -LiteralPath (Join-Path $kit 'VERSION') -Destination (Join-Path $root '.agents/standards/VERSION') -Force
Copy-Item -LiteralPath (Join-Path $kit 'LICENSE') -Destination (Join-Path $root '.agents/standards/LICENSE') -Force

$skill = Join-Path $kit 'skills/standards-review'
Copy-KitFolder $skill (Join-Path $root '.agents/skills/standards-review')
Copy-KitFolder $skill (Join-Path $root '.claude/skills/standards-review')

$core = [System.IO.File]::ReadAllText((Join-Path $kit 'standards/core.md'))
$pointer = 'For C#, prefabs and scenes, also read `.agents/standards/unity-csharp.md`.'
Set-StandardsBlock $agentsFile ($core.TrimEnd() + "`n`n" + $pointer)

$claudeFiles = @{
    'CLAUDE.md'         = $importLine
    'CLAUDE.local.md'   = $importLine
    '.claude/CLAUDE.md' = '@../AGENTS.md'
}
foreach ($entry in $claudeFiles.GetEnumerator()) {
    $path = Join-Path $root $entry.Key
    if (Test-Path -LiteralPath $path) {
        Add-Import $path $entry.Value
    }
}

$scopeFile = Join-Path $root '.agents/lint-scope'
if ($LintScope -or -not (Test-Path -LiteralPath $scopeFile)) {
    $folder = $LintScope
    if (-not $folder) {
        $folder = @('Assets/_Project/Scripts', 'Assets/_Game/Scripts', 'Assets/Scripts', 'src') |
            Where-Object { Test-Path -LiteralPath (Join-Path $root $_) } |
            Select-Object -First 1
    }
    if (-not $folder) {
        $folder = 'Assets/Scripts'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $root $folder))) {
        Write-Warning "$folder does not exist. Edit .agents/lint-scope to name the folder that holds your code."
    }
    [System.IO.File]::WriteAllText($scopeFile, "$folder`n", $utf8)
}

$installed = @('.agents/standards', '.agents/lint-scope', '.agents/skills/standards-review', '.claude/skills/standards-review', 'AGENTS.md')
$isRepository = $false
if (Get-Command git -ErrorAction SilentlyContinue) {
    $isRepository = Test-Path -LiteralPath (Join-Path $root '.git')
    if (-not $isRepository) {
        $ErrorActionPreference = 'Continue'
        $isRepository = (git -C $root rev-parse --is-inside-work-tree 2>$null) -eq 'true'
        $ErrorActionPreference = 'Stop'
    }
}

if ($Private) {
    if (-not $isRepository) {
        Write-Warning '-Private does nothing here: the project is not a git repository.'
    }
    else {
        $prefix = git -C $root rev-parse --show-prefix
        $exclude = git -C $root rev-parse --git-path info/exclude
        if (-not [System.IO.Path]::IsPathRooted($exclude)) {
            $exclude = Join-Path $root $exclude
        }
        New-Item -ItemType Directory -Force -Path (Split-Path -Parent $exclude) | Out-Null

        $known = @()
        if (Test-Path -LiteralPath $exclude) {
            $known = [System.IO.File]::ReadAllLines($exclude)
        }

        $hidden = $installed
        if (-not $createdAgentsFile -and $known -notcontains "/${prefix}AGENTS.md") {
            $hidden = $installed | Where-Object { $_ -ne 'AGENTS.md' }
            Write-Warning 'AGENTS.md was already there, so git will show the block added to it. Leave that change out of your commits.'
        }
        if ($script:addedImport) {
            Write-Warning "git will show the $importLine line added to your CLAUDE file. Leave that change out of your commits."
        }

        $missing = $hidden | ForEach-Object { "/$prefix$_" } | Where-Object { $known -notcontains $_ }
        if ($missing) {
            [System.IO.File]::AppendAllText($exclude, "`n" + ($missing -join "`n") + "`n", $utf8)
        }
    }
}
elseif ($isRepository) {
    $ignored = git -C $root check-ignore $installed
    if ($ignored) {
        Write-Warning "This project's ignore rules skip these, so a commit will leave them out: $($ignored -join ', ')"
    }
}

$version = [System.IO.File]::ReadAllText((Join-Path $kit 'VERSION')).Trim()
Write-Host "Installed coding standards $version in $root. Start a new agent session there."
