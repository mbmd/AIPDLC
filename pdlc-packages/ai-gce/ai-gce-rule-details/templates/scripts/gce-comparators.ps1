<#
Copyright (c) 2026 Mohammad Maheri. Licensed under Apache 2.0. See LICENSE. Attribution required - see NOTICE.

AI-GCE scripted comparators — computes the deterministic half of the drift scan.

Emits one `gce-comparator/1` JSON Lines envelope per governed element on stdout.
Contract, statuses and determinism rules: ai-gce-rule-details/drift/comparator-execution.md
Per-type `check:` declarations: ./README.md

Guarantees (all enforced by the golden-workspace harness):
  * READ-ONLY  — never writes into the workspace; output goes to stdout.
  * OFFLINE    — never opens a network connection.
  * DETERMINISTIC — no timestamps, no absolute paths, everything ordinally sorted.

Requires: Windows PowerShell 5.1+ or PowerShell 7+. No modules.
Sibling: gce-comparators.sh (feature-equivalent — mirror every change).
Output is byte-identical to the bash sibling; the harness diffs the two.
#>

[CmdletBinding()]
param(
    [string]$Root = ".",
    [Parameter(Mandatory = $true)][string]$Baseline,
    [string]$Manifest = "",
    [string]$Type = "all",
    [string]$Element = "",
    [string]$AsOf = "",
    [switch]$ListTypes
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = "Stop"

$SCHEMA = "gce-comparator/1"
$SCRIPTED_TYPES = @(
    "component-boundary", "technology-choice", "api-contract", "data-model",
    "data-ownership", "design-token", "naming-convention", "infrastructure",
    "GOV-TT-008", "GOV-TT-009", "GOV-TT-010"
)
$SCAN_EXTENSIONS = @("ts", "tsx", "js", "jsx", "mjs", "cjs", "py", "java", "cs", "go", "rb", "php", "kt", "swift", "rs")

if ($ListTypes) { $SCRIPTED_TYPES | ForEach-Object { [Console]::Out.Write($_ + "`n") }; exit 0 }

function Die([string]$msg) { [Console]::Error.Write("gce-comparators: $msg`n"); exit 2 }
function Warn([string]$msg) { [Console]::Error.Write("gce-comparators: $msg`n") }

# The comparison date for time-dependent verdicts (today only GOV-TT-010). Defaults
# to today; the golden-workspace harness pins it so a fixture's frozen expectation
# never rots as the calendar passes a seeded date. See drift/comparator-execution.md
# §Determinism rule 1 — an injected date is an input, not a clock read.
if ($AsOf -eq "") { $AsOf = (Get-Date).ToString("yyyy-MM-dd") }
if ($AsOf -notmatch '^\d{4}-\d{2}-\d{2}$') { Die "--as-of must be a YYYY-MM-DD date, got: $AsOf" }

if (-not (Test-Path -LiteralPath $Baseline -PathType Leaf)) { Die "baseline not readable: $Baseline" }
if (-not (Test-Path -LiteralPath $Root -PathType Container)) { Die "workspace root not a directory: $Root" }

$RootFull = (Resolve-Path -LiteralPath $Root).Path.TrimEnd('\', '/')

# ─────────────────────────────────────────────────────────────────────────────
# Deterministic primitives
# ─────────────────────────────────────────────────────────────────────────────

function Sort-Ordinal([string[]]$items) {
    if ($null -eq $items -or $items.Count -eq 0) { return @() }
    $copy = [string[]]@($items)
    [Array]::Sort($copy, [System.StringComparer]::Ordinal)
    return $copy
}

function ConvertTo-JsonEscaped([string]$s) {
    if ($null -eq $s) { return "" }
    $s = $s.Replace("\", "\\").Replace('"', '\"')
    $s = $s.Replace("`t", "\t").Replace("`r", "\r").Replace("`n", "\n")
    return $s
}

function ConvertTo-JsonArray($items) {
    $list = @()
    foreach ($i in @($items)) { if ($null -ne $i -and "$i" -ne "") { $list += "$i" } }
    if ($list.Count -eq 0) { return "[]" }
    $sorted = @(Sort-Ordinal $list)
    $parts = @()
    foreach ($s in $sorted) { $parts += ('"' + (ConvertTo-JsonEscaped $s) + '"') }
    return "[" + ($parts -join ",") + "]"
}

function Write-Envelope([string]$type, [string]$id, [string]$status, [string]$facts, [string]$reason) {
    $line = '{"schema":"' + $SCHEMA + '","type":"' + (ConvertTo-JsonEscaped $type) +
            '","elementId":"' + (ConvertTo-JsonEscaped $id) +
            '","status":"' + $status + '","facts":' + $facts
    if ($status -ne "pass") { $line += ',"reason":"' + (ConvertTo-JsonEscaped $reason) + '"' }
    $line += "}"
    [Console]::Out.Write($line + "`n")
}

function Write-Unmeasurable([string]$type, [string]$id, [string]$reason) {
    Write-Envelope $type $id "unmeasurable" "{}" $reason
}

# Workspace-relative, forward-slashed path — determinism rule 2, and the ordering
# key that keeps this sibling's output identical to the bash one.
function Get-RelPath([string]$full) {
    $p = $full.Replace('\', '/')
    $r = $RootFull.Replace('\', '/')
    if ($p.StartsWith($r + "/")) { return $p.Substring($r.Length + 1) }
    return $p
}

function Join-Ws([string]$relative) { return (Join-Path $RootFull $relative) }

function Test-WsFile([string]$relative) { return (Test-Path -LiteralPath (Join-Ws $relative) -PathType Leaf) }
function Test-WsDir([string]$relative) { return (Test-Path -LiteralPath (Join-Ws $relative) -PathType Container) }

function Get-WsLines([string]$relative) {
    try { return @([System.IO.File]::ReadAllLines((Join-Ws $relative))) } catch { return @() }
}

function Get-ScanFiles([string]$dirFull) {
    if (-not (Test-Path -LiteralPath $dirFull -PathType Container)) { return @() }
    $files = @(Get-ChildItem -LiteralPath $dirFull -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $SCAN_EXTENSIONS -contains ($_.Extension.TrimStart('.').ToLowerInvariant()) })
    $paths = @($files | ForEach-Object { $_.FullName.Replace('\', '/') })
    return Sort-Ordinal $paths
}

function Get-UnscannedCount([string]$dirFull) {
    if (-not (Test-Path -LiteralPath $dirFull -PathType Container)) { return 0 }
    $all = @(Get-ChildItem -LiteralPath $dirFull -Recurse -File -ErrorAction SilentlyContinue).Count
    $known = @(Get-ScanFiles $dirFull).Count
    return ($all - $known)
}

# ─────────────────────────────────────────────────────────────────────────────
# Baseline parsing — the same constrained YAML subset the bash sibling supports.
# ─────────────────────────────────────────────────────────────────────────────

function Remove-YamlQuotes([string]$s) {
    $s = $s.Trim()
    if ($s.Length -ge 2) {
        if ($s.StartsWith('"') -and $s.EndsWith('"')) { return $s.Substring(1, $s.Length - 2) }
        if ($s.StartsWith("'") -and $s.EndsWith("'")) { return $s.Substring(1, $s.Length - 2) }
    }
    return $s
}

function Expand-YamlList([string]$s) {
    $s = $s.Trim()
    if ($s.StartsWith("[") -and $s.EndsWith("]")) { $s = $s.Substring(1, $s.Length - 2) }
    $out = @()
    foreach ($part in $s.Split(",")) {
        $p = Remove-YamlQuotes $part
        if ($p -ne "") { $out += $p }
    }
    return $out
}

function Read-Baseline([string]$path) {
    $elements = New-Object System.Collections.ArrayList
    $cur = $null
    $inCheck = $false
    $checkIndent = -1
    $checkKey = ""
    $checkVals = @()

    foreach ($raw in [System.IO.File]::ReadAllLines($path)) {
        $line = $raw.TrimEnd([char]13)
        if ($line.Trim() -eq "" -or $line.Trim().StartsWith("#")) { continue }
        $indent = $line.Length - $line.TrimStart(' ').Length
        $body = $line.Trim()

        if ($body -match '^-\s+elementId:\s*(.*)$') {
            if ($null -ne $cur -and $checkKey -ne "") { $cur.check[$checkKey] = @($checkVals) }
            $checkKey = ""; $checkVals = @()
            if ($null -ne $cur) { [void]$elements.Add($cur) }
            $cur = @{
                elementId  = (Remove-YamlQuotes $Matches[1])
                type       = ""
                locked     = "true"
                provenance = ""
                check      = @{}
            }
            $inCheck = $false; $checkIndent = -1
            continue
        }
        if ($null -eq $cur) { continue }

        if ($inCheck) {
            if ($indent -le $checkIndent) {
                if ($checkKey -ne "") { $cur.check[$checkKey] = @($checkVals); $checkKey = ""; $checkVals = @() }
                $inCheck = $false
            }
            else {
                if ($body -match '^-\s+(.*)$') {
                    $v = Remove-YamlQuotes $Matches[1]
                    if ($v -ne "") { $checkVals += $v }
                    continue
                }
                if ($body -match '^([A-Za-z_][A-Za-z0-9_]*):\s*(.*)$') {
                    if ($checkKey -ne "") { $cur.check[$checkKey] = @($checkVals) }
                    $checkKey = $Matches[1]
                    $checkVals = @(Expand-YamlList $Matches[2])
                    continue
                }
                continue
            }
        }

        if ($body -match '^check:\s*$') { $inCheck = $true; $checkIndent = $indent; $checkKey = ""; $checkVals = @(); continue }
        if ($body -match '^type:\s*(.*)$')       { $cur.type       = Remove-YamlQuotes $Matches[1]; continue }
        if ($body -match '^locked:\s*(.*)$')     { $cur.locked     = Remove-YamlQuotes $Matches[1]; continue }
        if ($body -match '^provenance:\s*(.*)$') { $cur.provenance = Remove-YamlQuotes $Matches[1]; continue }
    }

    if ($null -ne $cur) {
        if ($checkKey -ne "") { $cur.check[$checkKey] = @($checkVals) }
        [void]$elements.Add($cur)
    }
    return $elements
}

try { $ELEMENTS = Read-Baseline $Baseline } catch { Die "baseline parse failed: $Baseline" }

# paths.src from the workspace manifest (shallow lookup; default "src")
$SRC_DIR = "src"
if ($Manifest -ne "") {
    if (Test-Path -LiteralPath $Manifest -PathType Leaf) {
        foreach ($l in [System.IO.File]::ReadAllLines($Manifest)) {
            if ($l -match '^\s*src:\s*(.+?)\s*$') {
                $v = (Remove-YamlQuotes $Matches[1]).TrimEnd('/')
                if ($v -ne "") { $SRC_DIR = $v; break }
            }
        }
    }
    else { Warn "manifest not readable, using default paths.src=${SRC_DIR}: $Manifest" }
}

function Get-Check($el, [string]$key) {
    if ($el.check.ContainsKey($key)) { return @($el.check[$key]) }
    return @()
}
function Get-CheckOne($el, [string]$key) {
    $v = @(Get-Check $el $key)
    if ($v.Count -gt 0) { return "$($v[0])" }
    return ""
}

# ─────────────────────────────────────────────────────────────────────────────
# Comparators
# ─────────────────────────────────────────────────────────────────────────────

function Compare-ComponentBoundary($el) {
    $id = $el.elementId
    $modules = @(Sort-Ordinal (Get-Check $el "modules"))
    if ($modules.Count -eq 0) {
        Write-Unmeasurable "component-boundary" $id "no-check-declaration: the element declares no modules to compare"
        return
    }
    $allowed = @(Get-Check $el "allowedEdges")
    $srcRoot = Join-Ws $SRC_DIR

    $missing = @(); $present = @()
    foreach ($m in $modules) {
        if (Test-Path -LiteralPath (Join-Path $srcRoot $m) -PathType Container) { $present += $m } else { $missing += $m }
    }
    if ($missing.Count -gt 0) {
        $facts = '{"declaredModules":' + $modules.Count + ',"missingModules":' + (ConvertTo-JsonArray $missing) + '}'
        Write-Envelope "component-boundary" $id "fail" $facts `
            ("artifact-absent: " + ((Sort-Ordinal $missing) -join " ") + " declared but not present under $SRC_DIR/")
        return
    }

    $edges = @(); $unscanned = 0
    foreach ($m in (Sort-Ordinal $present)) {
        $unscanned += Get-UnscannedCount (Join-Path $srcRoot $m)
        foreach ($other in (Sort-Ordinal $present)) {
            if ($m -eq $other) { continue }
            if ($allowed -contains "$m->$other") { continue }
            $pat = '(^|[^A-Za-z0-9_])' + [regex]::Escape($other) + '([^A-Za-z0-9_]|$)'
            foreach ($f in (Get-ScanFiles (Join-Path $srcRoot $m))) {
                $n = 0
                foreach ($line in @([System.IO.File]::ReadAllLines($f))) {
                    $n++
                    if ($line -match '^\s*(import|from|require|using|include|use)[\s(]' -and $line -match $pat) {
                        $edges += ("$m -> $other at " + (Get-RelPath $f) + ":$n")
                    }
                }
            }
        }
    }

    $facts = '{"declaredModules":' + $modules.Count + ',"modulesFound":' + $modules.Count +
             ',"unscannedFiles":' + $unscanned + ',"crossBoundaryEdges":' + (ConvertTo-JsonArray $edges) + '}'
    if ($edges.Count -gt 0) {
        Write-Envelope "component-boundary" $id "fail" $facts ("$($edges.Count) import(s) cross a declared module boundary")
    }
    else { Write-Envelope "component-boundary" $id "pass" $facts "" }
}

function Find-DependencyManifest() {
    foreach ($c in @("package.json", "pyproject.toml", "requirements.txt", "pom.xml", "Cargo.toml", "go.mod", "build.gradle")) {
        if (Test-WsFile $c) { return $c }
    }
    return ""
}

function Get-DeclaredDependencies([string]$rel) {
    $lines = Get-WsLines $rel
    $deps = @()
    $leaf = $rel.Replace('\', '/').Split('/')[-1]
    switch -Wildcard ($leaf) {
        "package.json" {
            $inBlock = $false
            foreach ($l in $lines) {
                if ($l -match '"(dependencies|devDependencies|peerDependencies)"\s*:') { $inBlock = $true; continue }
                if ($inBlock) {
                    if ($l -match '\}') { $inBlock = $false; continue }
                    if ($l -match '"([^"]+)"\s*:\s*"') { $deps += $Matches[1] }
                }
            }
        }
        "pyproject.toml" { foreach ($l in $lines) { if ($l -match '^\s*([A-Za-z0-9_.-]+)\s*=') { $deps += $Matches[1] } } }
        "requirements.txt" {
            foreach ($l in $lines) {
                if ($l -match '^\s*(#|$)') { continue }
                $deps += ($l -replace '[<>=!~;].*$', '').Trim()
            }
        }
        "pom.xml"      { foreach ($l in $lines) { foreach ($m in [regex]::Matches($l, '<artifactId>([^<]+)</artifactId>')) { $deps += $m.Groups[1].Value } } }
        "Cargo.toml"   {
            $inBlock = $false
            foreach ($l in $lines) {
                if ($l -match '^\[dependencies\]') { $inBlock = $true; continue }
                if ($inBlock -and $l -match '^\[') { $inBlock = $false; continue }
                if ($inBlock -and $l -match '^([A-Za-z0-9_-]+)') { $deps += $Matches[1] }
            }
        }
        "go.mod"       { foreach ($l in $lines) { if ($l -match '^\s+([a-z0-9./-]+) v') { $deps += $Matches[1] } } }
        "build.gradle" { foreach ($l in $lines) { foreach ($m in [regex]::Matches($l, "['`"]([A-Za-z0-9_.:-]+)['`"]")) { $deps += $m.Groups[1].Value } } }
        default        { return $null }
    }
    return @($deps | Where-Object { $_ -ne "" } | Sort-Object -Unique)
}

function Compare-TechnologyChoice($el) {
    $id = $el.elementId
    $declared = Get-CheckOne $el "manifest"
    $required = @(Get-Check $el "required")
    $forbidden = @(Get-Check $el "forbidden")

    if ($required.Count -eq 0 -and $forbidden.Count -eq 0) {
        Write-Unmeasurable "technology-choice" $id "no-check-declaration: the element declares neither required nor forbidden dependencies"
        return
    }
    if ($declared -ne "") {
        if (-not (Test-WsFile $declared)) {
            Write-Envelope "technology-choice" $id "fail" ('{"manifest":"' + (ConvertTo-JsonEscaped $declared) + '"}') `
                "artifact-absent: the declared dependency manifest $declared is not present"
            return
        }
        $mf = $declared
    }
    else {
        $mf = Find-DependencyManifest
        if ($mf -eq "") {
            Write-Unmeasurable "technology-choice" $id "unsupported-stack: no recognised dependency manifest found at the workspace root"
            return
        }
    }

    $deps = Get-DeclaredDependencies $mf
    if ($null -eq $deps) {
        Write-Unmeasurable "technology-choice" $id "unsupported-stack: no dependency extraction rule for $mf"
        return
    }
    $deps = @($deps)
    if ($deps.Count -eq 0) {
        Write-Unmeasurable "technology-choice" $id "parse-failed: $mf yielded no readable dependency names"
        return
    }

    $missing = @(); $present = @()
    foreach ($r in (Sort-Ordinal $required))  { if ($deps -notcontains $r) { $missing += $r } }
    foreach ($f in (Sort-Ordinal $forbidden)) { if ($deps -contains $f) { $present += $f } }

    $facts = '{"manifest":"' + (ConvertTo-JsonEscaped $mf) + '","dependenciesRead":' + $deps.Count +
             ',"missingRequired":' + (ConvertTo-JsonArray $missing) +
             ',"forbiddenPresent":' + (ConvertTo-JsonArray $present) + '}'
    if ($missing.Count -gt 0 -or $present.Count -gt 0) {
        $mtxt = if ($missing.Count -gt 0) { ((Sort-Ordinal $missing) -join " ") } else { "none" }
        $ftxt = if ($present.Count -gt 0) { ((Sort-Ordinal $present) -join " ") } else { "none" }
        Write-Envelope "technology-choice" $id "fail" $facts `
            "declared stack not honoured in $mf (missing: $mtxt; undeclared present: $ftxt)"
    }
    else { Write-Envelope "technology-choice" $id "pass" $facts "" }
}

function Compare-ApiContract($el) {
    $id = $el.elementId
    $spec = Get-CheckOne $el "spec"
    $versioning = Get-CheckOne $el "versioning"
    $endpoints = @(Get-Check $el "endpoints")

    if ($spec -eq "") {
        Write-Unmeasurable "api-contract" $id "no-check-declaration: the element names no API specification to compare against"
        return
    }
    if (-not (Test-WsFile $spec)) {
        Write-Envelope "api-contract" $id "fail" ('{"spec":"' + (ConvertTo-JsonEscaped $spec) + '"}') `
            "artifact-absent: the declared API specification $spec is not present"
        return
    }

    $paths = @(); $inPaths = $false
    foreach ($l in (Get-WsLines $spec)) {
        if ($l -match '^\s*paths:\s*$') { $inPaths = $true; continue }
        if ($inPaths -and $l -match '^[^ \t#]') { $inPaths = $false }
        if ($inPaths -and $l -match '^ +(/[^:]*):\s*$') { $paths += $Matches[1] }
    }
    $paths = @($paths | Sort-Object -Unique)
    if ($paths.Count -eq 0) {
        Write-Unmeasurable "api-contract" $id "parse-failed: no OpenAPI paths could be read from $spec"
        return
    }

    $missing = @()
    foreach ($e in (Sort-Ordinal $endpoints)) { if ($paths -notcontains $e) { $missing += $e } }

    $vmismatch = ""
    if ($versioning -ne "") {
        $uriVersioned = @($paths | Where-Object { $_ -match '^/v[0-9]+' }).Count
        if ($versioning -eq "uri-path") {
            if ($uriVersioned -ne $paths.Count) {
                $vmismatch = "declared uri-path versioning, $($paths.Count - $uriVersioned) of $($paths.Count) paths are unversioned"
            }
        }
        elseif ($versioning -eq "header" -or $versioning -eq "none") {
            if ($uriVersioned -ne 0) {
                $vmismatch = "declared $versioning versioning, $uriVersioned path(s) carry a URI version segment"
            }
        }
    }

    $vDeclared = if ($versioning -ne "") { $versioning } else { "unstated" }
    $facts = '{"spec":"' + (ConvertTo-JsonEscaped $spec) + '","pathsFound":' + $paths.Count +
             ',"missingEndpoints":' + (ConvertTo-JsonArray $missing) +
             ',"versioningDeclared":"' + (ConvertTo-JsonEscaped $vDeclared) + '"}'
    if ($missing.Count -gt 0 -or $vmismatch -ne "") {
        $r = "contract mismatch in $spec"
        if ($missing.Count -gt 0) { $r += "; missing endpoint(s): " + ((Sort-Ordinal $missing) -join " ") }
        if ($vmismatch -ne "") { $r += "; $vmismatch" }
        Write-Envelope "api-contract" $id "fail" $facts $r
    }
    else { Write-Envelope "api-contract" $id "pass" $facts "" }
}

function Compare-DataModel($el) {
    $id = $el.elementId
    $globs = @(Get-Check $el "schemaPaths")
    $entities = @(Get-Check $el "entities")
    $forbidden = @(Get-Check $el "forbiddenFields")

    if ($globs.Count -eq 0) {
        Write-Unmeasurable "data-model" $id "no-check-declaration: the element names no schema location to read"
        return
    }

    $absent = @(); $files = @()
    foreach ($g in (Sort-Ordinal $globs)) {
        if (Test-WsDir $g) {
            $files += @(Get-ChildItem -LiteralPath (Join-Ws $g) -Recurse -File -ErrorAction SilentlyContinue |
                ForEach-Object { $_.FullName.Replace('\', '/') })
        }
        elseif (Test-WsFile $g) { $files += (Join-Ws $g).Replace('\', '/') }
        else { $absent += $g }
    }
    if ($absent.Count -gt 0) {
        Write-Envelope "data-model" $id "fail" ('{"missingSchemaPaths":' + (ConvertTo-JsonArray $absent) + '}') `
            ("artifact-absent: declared schema location(s) not present: " + ((Sort-Ordinal $absent) -join " "))
        return
    }
    $files = @(Sort-Ordinal $files)
    if ($files.Count -eq 0) {
        Write-Unmeasurable "data-model" $id "parse-failed: the declared schema location(s) contain no files"
        return
    }

    $content = @()
    foreach ($f in $files) { $content += @([System.IO.File]::ReadAllLines($f)) }

    $missing = @(); $found = @()
    foreach ($e in (Sort-Ordinal $entities)) {
        $pat = '(?i)(create\s+table|entity|model|collection|schema)[^A-Za-z0-9_]+"?`?' + [regex]::Escape($e) + '\b'
        $hit = $false
        foreach ($l in $content) { if ($l -match $pat) { $hit = $true; break } }
        if (-not $hit) { $missing += $e }
    }
    foreach ($f in (Sort-Ordinal $forbidden)) {
        $fname = $f.Split('.')[-1]
        $pat = '(?i)\b' + [regex]::Escape($fname) + '\b'
        foreach ($l in $content) { if ($l -match $pat) { $found += $f; break } }
    }

    $facts = '{"schemaFilesRead":' + $files.Count + ',"missingEntities":' + (ConvertTo-JsonArray $missing) +
             ',"forbiddenFieldsPresent":' + (ConvertTo-JsonArray $found) + '}'
    if ($missing.Count -gt 0 -or $found.Count -gt 0) {
        $mtxt = if ($missing.Count -gt 0) { ((Sort-Ordinal $missing) -join " ") } else { "none" }
        $ftxt = if ($found.Count -gt 0) { ((Sort-Ordinal $found) -join " ") } else { "none" }
        Write-Envelope "data-model" $id "fail" $facts `
            "schema diverges from the declared model (missing: $mtxt; undeclared: $ftxt)"
    }
    else { Write-Envelope "data-model" $id "pass" $facts "" }
}

# Get-ModuleOf — the owning module of a relative path, or "" when it sits outside
# paths.src. Mirrors component-boundary's attribution: first segment under paths.src.
function Get-ModuleOf([string]$rel) {
    $prefix = $SRC_DIR.TrimEnd('/') + "/"
    if (-not $rel.StartsWith($prefix)) { return "" }
    $rest = $rel.Substring($prefix.Length)
    $i = $rest.IndexOf('/')
    if ($i -lt 0) { return "" }
    return $rest.Substring(0, $i)
}

function Compare-DataOwnership($el) {
    $id = $el.elementId
    $entity = Get-CheckOne $el "entity"
    $owner = Get-CheckOne $el "ownedBy"
    $writers = @(Get-Check $el "writersAllowed")
    $globs = @(Get-Check $el "schemaPaths")

    if ($entity -eq "" -or $owner -eq "") {
        Write-Unmeasurable "data-ownership" $id "no-check-declaration: the element names no entity and owning context to compare"
        return
    }
    if ($writers.Count -eq 0) { $writers = @($owner) }
    if ($globs.Count -eq 0) { $globs = @($SRC_DIR) }

    $absent = @(); $files = @()
    foreach ($g in (Sort-Ordinal $globs)) {
        if (Test-WsDir $g) {
            $files += @(Get-ScanFiles (Join-Ws $g))
            $files += @(Get-ChildItem -LiteralPath (Join-Ws $g) -Recurse -File -Filter "*.sql" -ErrorAction SilentlyContinue |
                ForEach-Object { $_.FullName.Replace('\', '/') })
        }
        elseif (Test-WsFile $g) { $files += (Join-Ws $g).Replace('\', '/') }
        else { $absent += $g }
    }
    if ($absent.Count -gt 0) {
        Write-Envelope "data-ownership" $id "fail" ('{"missingSchemaPaths":' + (ConvertTo-JsonArray $absent) + '}') `
            ("artifact-absent: declared write-scope location(s) not present: " + ((Sort-Ordinal $absent) -join " "))
        return
    }
    # sorted + adjacent-dedupe == `sort -u` in the bash sibling (byte parity)
    $sorted = @(Sort-Ordinal $files); $files = @(); $prev = $null
    foreach ($f in $sorted) { if ($f -cne $prev) { $files += $f }; $prev = $f }
    if ($files.Count -eq 0) {
        Write-Unmeasurable "data-ownership" $id "parse-failed: the declared write-scope location(s) contain no readable files"
        return
    }

    # A write is a SQL DML/DDL statement naming the entity, or an ORM active-record
    # write on it. Reads are deliberately not matched - a reader is never a violation.
    $e = [regex]::Escape($entity)
    $wre = '(?i)(insert\s+into|update|delete\s+from|create\s+table(\s+if\s+not\s+exists)?|alter\s+table|drop\s+table)\s+["`' + "'" + ']?' + $e + '\b'
    $ore = '\b' + $e + '\.(create|insert|update|save|upsert|destroy|delete|bulkCreate)\('

    $offenders = @(); $unattributed = @(); $hits = 0
    foreach ($f in $files) {
        $lines = @()
        try { $lines = @([System.IO.File]::ReadAllLines($f)) } catch { $lines = @() }
        $isWrite = $false
        foreach ($l in $lines) { if ($l -match $wre -or $l -cmatch $ore) { $isWrite = $true; break } }
        if (-not $isWrite) { continue }
        $hits++
        $relf = Get-RelPath $f
        $mod = Get-ModuleOf $relf
        if ($mod -eq "") { $unattributed += $relf }
        elseif ($writers -notcontains $mod) { $offenders += ("$relf ($mod)") }
    }

    if ($hits -eq 0) {
        Write-Unmeasurable "data-ownership" $id "unsupported-stack: no write to '$entity' recognised anywhere in the declared scope"
        return
    }

    $facts = '{"entity":"' + (ConvertTo-JsonEscaped $entity) + '","ownedBy":"' + (ConvertTo-JsonEscaped $owner) +
             '","writersAllowed":' + (ConvertTo-JsonArray $writers) + ',"writeSitesFound":' + $hits +
             ',"foreignWriters":' + (ConvertTo-JsonArray $offenders) +
             ',"unattributedWriteSites":' + (ConvertTo-JsonArray $unattributed) + '}'
    if ($offenders.Count -gt 0) {
        Write-Envelope "data-ownership" $id "fail" $facts `
            ("$($offenders.Count) write site(s) to '$entity' outside its owning context '$owner'")
    }
    else { Write-Envelope "data-ownership" $id "pass" $facts "" }
}

function Compare-DesignToken($el) {
    $id = $el.elementId
    $tokenFiles = @(Get-Check $el "tokenFiles")
    $prefix = Get-CheckOne $el "prefix"
    $allowed = @(Get-Check $el "allowed")

    if ($tokenFiles.Count -eq 0) {
        Write-Unmeasurable "design-token" $id "no-check-declaration: the element names no token file to read"
        return
    }

    $absent = @(); $tokens = @()
    foreach ($f in (Sort-Ordinal $tokenFiles)) {
        if (Test-WsFile $f) {
            foreach ($l in (Get-WsLines $f)) {
                foreach ($m in [regex]::Matches($l, '--[A-Za-z0-9_-]+')) { $tokens += $m.Value }
                foreach ($m in [regex]::Matches($l, '"([A-Za-z0-9_-]+)"\s*:')) { $tokens += $m.Groups[1].Value }
            }
        }
        else { $absent += $f }
    }
    if ($absent.Count -gt 0) {
        Write-Envelope "design-token" $id "fail" ('{"missingTokenFiles":' + (ConvertTo-JsonArray $absent) + '}') `
            ("artifact-absent: declared token file(s) not present: " + ((Sort-Ordinal $absent) -join " "))
        return
    }
    $tokens = @($tokens | Sort-Object -Unique)
    if ($tokens.Count -eq 0) {
        Write-Unmeasurable "design-token" $id "parse-failed: no token identifiers could be read from the declared file(s)"
        return
    }

    $off = @(); $missing = @()
    if ($allowed.Count -gt 0) {
        foreach ($t in (Sort-Ordinal $tokens)) {
            if ($prefix -ne "" -and -not $t.StartsWith($prefix)) { continue }
            if ($allowed -notcontains $t) { $off += $t }
        }
        foreach ($a in (Sort-Ordinal $allowed)) { if ($tokens -notcontains $a) { $missing += $a } }
    }

    $facts = '{"tokensRead":' + $tokens.Count + ',"offTaxonomyTokens":' + (ConvertTo-JsonArray $off) +
             ',"missingTokens":' + (ConvertTo-JsonArray $missing) + '}'
    if ($off.Count -gt 0 -or $missing.Count -gt 0) {
        $otxt = if ($off.Count -gt 0) { ((Sort-Ordinal $off) -join " ") } else { "none" }
        $mtxt = if ($missing.Count -gt 0) { ((Sort-Ordinal $missing) -join " ") } else { "none" }
        Write-Envelope "design-token" $id "fail" $facts `
            "token set diverges from the declared taxonomy (off-taxonomy: $otxt; missing: $mtxt)"
    }
    else { Write-Envelope "design-token" $id "pass" $facts "" }
}

function Get-ConventionRegex([string]$c) {
    switch ($c) {
        "camelCase"  { return '^[a-z][A-Za-z0-9]*$' }
        "PascalCase" { return '^[A-Z][A-Za-z0-9]*$' }
        "snake_case" { return '^[a-z][a-z0-9_]*$' }
        "kebab-case" { return '^[a-z][a-z0-9-]*$' }
        default      { return "" }
    }
}

# Get-GlossaryTerms - the single-word terms in the first column of a glossary's term
# table, lowercased. Multi-word terms are skipped on purpose: they cannot appear as one
# identifier word, so matching them would need a phrase model the scan does not have.
function Get-GlossaryTerms([string]$fullPath) {
    $out = @()
    $lines = @()
    try { $lines = @([System.IO.File]::ReadAllLines($fullPath)) } catch { return @() }
    foreach ($l in $lines) {
        if ($l -notmatch '^\s*\|') { continue }
        $cells = $l.Split('|')
        if ($cells.Count -lt 2) { continue }
        $t = $cells[1].Trim() -replace '[`*_]', ''
        if ($t -eq "" -or $t -match '^-+$' -or $t.ToLowerInvariant() -eq "term") { continue }
        if ($t -match '\s') { continue }
        $out += $t.ToLowerInvariant()
    }
    return $out
}

function Compare-NamingConvention($el) {
    $id = $el.elementId
    $conv = Get-CheckOne $el "convention"
    $applies = @(Get-Check $el "appliesTo")

    if ($conv -eq "") {
        Write-Unmeasurable "naming-convention" $id "no-check-declaration: the element names no convention to test against"
        return
    }
    $re = Get-ConventionRegex $conv
    if ($re -eq "") {
        Write-Unmeasurable "naming-convention" $id `
            "schema-unrecognised: '$conv' is not a supported convention (camelCase, PascalCase, snake_case, kebab-case)"
        return
    }
    if ($applies.Count -eq 0) { $applies = @($SRC_DIR) }

    $absent = @(); $idents = @()
    $declRe = '(^|\s)(function|def|const|let|var)\s+([A-Za-z_][A-Za-z0-9_]*)'
    foreach ($p in (Sort-Ordinal $applies)) {
        if (Test-WsDir $p) {
            foreach ($f in (Get-ScanFiles (Join-Ws $p))) {
                foreach ($l in @([System.IO.File]::ReadAllLines($f))) {
                    foreach ($m in [regex]::Matches($l, $declRe)) {
                        $idents += ((Get-RelPath $f) + ":" + $m.Groups[3].Value)
                    }
                }
            }
        }
        elseif (Test-WsFile $p) {
            foreach ($l in (Get-WsLines $p)) {
                foreach ($m in [regex]::Matches($l, $declRe)) { $idents += ($p + ":" + $m.Groups[3].Value) }
            }
        }
        else { $absent += $p }
    }
    if ($absent.Count -gt 0) {
        Write-Envelope "naming-convention" $id "fail" ('{"missingPaths":' + (ConvertTo-JsonArray $absent) + '}') `
            ("artifact-absent: declared scope not present: " + ((Sort-Ordinal $absent) -join " "))
        return
    }
    $idents = @($idents | Sort-Object -Unique)
    if ($idents.Count -eq 0) {
        Write-Unmeasurable "naming-convention" $id "unsupported-stack: no identifier declarations recognised in the declared scope"
        return
    }

    $violations = @()
    foreach ($row in $idents) {
        $name = $row.Split(':')[-1]
        if ($name -cnotmatch $re) { $violations += $row }
    }

    # -- Ubiquitous-language half (C7) - runs ONLY when the element declares both a
    #    context and a glossary root. Without them the facts below are byte-identical
    #    to the pre-C7 output, so an element that never opted in sees no change at all.
    $ctx = Get-CheckOne $el "context"
    $gloss = Get-CheckOne $el "glossary"
    $glossFacts = ""; $conflicts = @()
    if ($ctx -ne "" -and $gloss -ne "") {
        if (-not (Test-WsDir $gloss)) {
            Write-Envelope "naming-convention" $id "fail" `
                ('{"missingGlossaryRoot":"' + (ConvertTo-JsonEscaped $gloss) + '"}') `
                "artifact-absent: declared glossary root not present: $gloss"
            return
        }
        $ownRel = $gloss.TrimEnd('/') + "/" + $ctx + ".md"
        if (-not (Test-WsFile $ownRel)) {
            # The root resolved but this context has no glossary of its own. Every term
            # would read as foreign, so the language half is NOT measured - and says so
            # rather than emitting a wall of false conflicts.
            $glossFacts = ',"glossaryStatus":"own-glossary-absent","glossaryConflicts":[]'
        }
        else {
            $ownFull = (Join-Ws $ownRel).Replace('\', '/')
            $own = @{}
            foreach ($t in (Get-GlossaryTerms $ownFull)) { $own[$t] = $true }
            $foreign = @{}
            $glossFiles = @(Get-ChildItem -LiteralPath (Join-Ws $gloss) -Recurse -File -Filter "*.md" -ErrorAction SilentlyContinue |
                ForEach-Object { $_.FullName.Replace('\', '/') })
            foreach ($gf in (Sort-Ordinal $glossFiles)) {
                if ($gf -ceq $ownFull) { continue }
                foreach ($t in (Get-GlossaryTerms $gf)) { if (-not $own.ContainsKey($t)) { $foreign[$t] = $true } }
            }
            if ($foreign.Count -gt 0) {
                foreach ($row in $idents) {
                    $name = $row.Split(':')[-1]
                    $spaced = (($name -creplace '([A-Z])', ' $1') -replace '[_-]', ' ').ToLowerInvariant()
                    foreach ($w in $spaced.Split(' ')) {
                        if ($w -eq "") { continue }
                        if ($foreign.ContainsKey($w)) { $conflicts += ("$row ($w)"); break }
                    }
                }
            }
            $glossFacts = ',"glossaryStatus":"measured","context":"' + (ConvertTo-JsonEscaped $ctx) +
                          '","foreignTermsRead":' + $foreign.Count +
                          ',"glossaryConflicts":' + (ConvertTo-JsonArray $conflicts)
        }
    }

    $facts = '{"convention":"' + (ConvertTo-JsonEscaped $conv) + '","identifiersRead":' + $idents.Count +
             ',"violations":' + (ConvertTo-JsonArray $violations) + $glossFacts + '}'
    if ($violations.Count -gt 0 -and $conflicts.Count -gt 0) {
        Write-Envelope "naming-convention" $id "fail" $facts `
            "$($violations.Count) identifier(s) do not follow $conv; $($conflicts.Count) identifier(s) use a term from another context's glossary"
    }
    elseif ($violations.Count -gt 0) {
        Write-Envelope "naming-convention" $id "fail" $facts "$($violations.Count) identifier(s) do not follow $conv"
    }
    elseif ($conflicts.Count -gt 0) {
        Write-Envelope "naming-convention" $id "fail" $facts `
            "$($conflicts.Count) identifier(s) use a term from another context's glossary"
    }
    else { Write-Envelope "naming-convention" $id "pass" $facts "" }
}

function Compare-Infrastructure($el) {
    $id = $el.elementId
    $files = @(Get-Check $el "pipelineFiles")
    $stages = @(Get-Check $el "requiredStages")

    if ($files.Count -eq 0 -or $stages.Count -eq 0) {
        Write-Unmeasurable "infrastructure" $id "no-check-declaration: the element names no pipeline file or required stage set"
        return
    }

    $absent = @(); $content = @()
    foreach ($f in (Sort-Ordinal $files)) {
        if (Test-WsFile $f) { $content += (Get-WsLines $f) } else { $absent += $f }
    }
    if ($absent.Count -gt 0) {
        Write-Envelope "infrastructure" $id "fail" ('{"missingPipelineFiles":' + (ConvertTo-JsonArray $absent) + '}') `
            ("artifact-absent: declared pipeline file(s) not present: " + ((Sort-Ordinal $absent) -join " "))
        return
    }

    $joined = ($content -join "`n").ToLowerInvariant()
    $missing = @()
    foreach ($s in (Sort-Ordinal $stages)) { if (-not $joined.Contains($s.ToLowerInvariant())) { $missing += $s } }

    $facts = '{"stagesDeclared":' + $stages.Count + ',"missingStages":' + (ConvertTo-JsonArray $missing) + '}'
    if ($missing.Count -gt 0) {
        Write-Envelope "infrastructure" $id "fail" $facts `
            ("pipeline is missing declared stage(s): " + ((Sort-Ordinal $missing) -join " "))
    }
    else { Write-Envelope "infrastructure" $id "pass" $facts "" }
}

function Compare-GovTt008($el) {
    $id = $el.elementId
    $registry = Get-CheckOne $el "registry"
    if ($registry -eq "") { $registry = "contracts/registry.yaml" }

    if (-not (Test-WsFile $registry)) {
        Write-Unmeasurable "GOV-TT-008" $id `
            "set-manifest-absent: no Layer-2 contract registry at $registry (single-workspace projects have none)"
        return
    }

    $contracts = @(); $cur = $null
    foreach ($l in (Get-WsLines $registry)) {
        if ($l -match '^\s*-\s+contract:\s*(.*)$') {
            if ($null -ne $cur) { $contracts += $cur }
            $cur = @{ name = (Remove-YamlQuotes $Matches[1]); version = ""; policy = ""; pins = @() }
            continue
        }
        if ($null -eq $cur) { continue }
        if ($l -match '^\s*version:\s*(.*)$')             { $cur.version = Remove-YamlQuotes $Matches[1]; continue }
        if ($l -match '^\s*compatibilityPolicy:\s*(.*)$') { $cur.policy  = Remove-YamlQuotes $Matches[1]; continue }
        if ($l -match '^\s*consumerPins:\s*(.*)$')        { $cur.pins    = @(Expand-YamlList $Matches[1]); continue }
    }
    if ($null -ne $cur) { $contracts += $cur }

    if ($contracts.Count -eq 0) {
        Write-Unmeasurable "GOV-TT-008" $id "parse-failed: no contract entries could be read from $registry"
        return
    }

    $breaches = @()
    foreach ($c in ($contracts | Sort-Object { $_.name })) {
        if ($c.version -eq "") { continue }
        if ($c.policy -ne "backward" -and $c.policy -ne "full") { continue }
        $major = 0; [void][int]::TryParse($c.version.Split('.')[0], [ref]$major)
        foreach ($p in (Sort-Ordinal $c.pins)) {
            $pmajor = 0; [void][int]::TryParse($p.Split('.')[0], [ref]$pmajor)
            if ($pmajor -lt $major) {
                $breaches += ("$($c.name) published v$($c.version) under $($c.policy) policy with a consumer pinned to v$p")
            }
        }
    }

    $facts = '{"registry":"' + (ConvertTo-JsonEscaped $registry) + '","contractsRead":' + $contracts.Count +
             ',"compatibilityBreaches":' + (ConvertTo-JsonArray $breaches) + '}'
    if ($breaches.Count -gt 0) {
        Write-Envelope "GOV-TT-008" $id "fail" $facts "$($breaches.Count) contract(s) breach the declared compatibility policy"
    }
    else { Write-Envelope "GOV-TT-008" $id "pass" $facts "" }
}

function Compare-GovTt009($el) {
    $id = $el.elementId
    $setManifest = Get-CheckOne $el "setManifest"
    if ($setManifest -eq "") { $setManifest = "workspace-set-manifest.yaml" }

    if (-not (Test-WsFile $setManifest)) {
        Write-Unmeasurable "GOV-TT-009" $id `
            "set-manifest-absent: no Layer-2 set manifest at $setManifest (single-workspace projects have none)"
        return
    }

    $members = @(); $team = ""
    foreach ($l in (Get-WsLines $setManifest)) {
        if ($l -match '^\s*-\s+team:\s*(.*)$') { $team = Remove-YamlQuotes $Matches[1]; continue }
        if ($team -ne "" -and $l -match '^\s*mirrorPath:\s*(.*)$') {
            $members += @{ team = $team; mirrorPath = (Remove-YamlQuotes $Matches[1]) }
            $team = ""
            continue
        }
    }
    if ($members.Count -eq 0) {
        Write-Unmeasurable "GOV-TT-009" $id "parse-failed: no set members with a mirrorPath could be read from $setManifest"
        return
    }
    $members = @($members | Sort-Object { $_.team })

    $edges = @()
    foreach ($m in $members) {
        if (-not (Test-WsDir $m.mirrorPath)) { continue }
        foreach ($o in $members) {
            if ($m.team -eq $o.team) { continue }
            foreach ($f in (Get-ScanFiles (Join-Ws $m.mirrorPath))) {
                $n = 0
                foreach ($line in @([System.IO.File]::ReadAllLines($f))) {
                    $n++
                    if ($line -match '^\s*(import|from|require|using|include|use)[\s(]' -and $line.Contains($o.mirrorPath)) {
                        $edges += ("$($m.team) imports $($o.team) source at " + (Get-RelPath $f) + ":$n")
                    }
                }
            }
        }
    }
    $edges = @($edges | Sort-Object -Unique)

    $facts = '{"setManifest":"' + (ConvertTo-JsonEscaped $setManifest) + '","membersRead":' + $members.Count +
             ',"crossWorkspaceImports":' + (ConvertTo-JsonArray $edges) + '}'
    if ($edges.Count -gt 0) {
        Write-Envelope "GOV-TT-009" $id "fail" $facts `
            "$($edges.Count) cross-workspace source import(s) - members may couple only through published contracts"
    }
    else { Write-Envelope "GOV-TT-009" $id "pass" $facts "" }
}

function Test-IsoDate([string]$s) { return ($s -match '^\d{4}-\d{2}-\d{2}$') }

function Compare-GovTt010($el) {
    $id = $el.elementId
    $setManifest = Get-CheckOne $el "setManifest"
    if ($setManifest -eq "") { $setManifest = "workspace-set-manifest.yaml" }

    if (-not (Test-WsFile $setManifest)) {
        Write-Unmeasurable "GOV-TT-010" $id `
            "set-manifest-absent: no Layer-2 set manifest at $setManifest (single-workspace projects have none)"
        return
    }

    # Line-oriented parse, matching the other set-level comparators. Tracks three
    # nesting contexts: a member, its interactions[], and the top-level
    # enablingEngagements[]. Keys are matched exactly, so a member-level key never
    # lands on an interaction.
    $modes = @(); $engagements = @()
    $curMode = $null; $curEng = $null
    $inInteractions = $false; $section = ""

    foreach ($l in (Get-WsLines $setManifest)) {
        if ($l -match '^enablingEngagements:\s*$') {
            if ($null -ne $curMode) { $modes += $curMode; $curMode = $null }
            if ($null -ne $curEng)  { $engagements += $curEng; $curEng = $null }
            $section = "engagements"; $inInteractions = $false; continue
        }
        if ($l -match '^members:\s*$') {
            if ($null -ne $curMode) { $modes += $curMode; $curMode = $null }
            if ($null -ne $curEng)  { $engagements += $curEng; $curEng = $null }
            $section = "members"; $inInteractions = $false; continue
        }

        if ($section -eq "members") {
            if ($l -match '^\s*-\s+team:\s*(.*)$') {
                if ($null -ne $curMode) { $modes += $curMode; $curMode = $null }
                $inInteractions = $false; continue
            }
            if ($l -match '^\s*interactions:\s*$') {
                if ($null -ne $curMode) { $modes += $curMode; $curMode = $null }
                $inInteractions = $true; continue
            }
            if ($inInteractions -and $l -match '^\s*-\s+with:\s*(.*)$') {
                if ($null -ne $curMode) { $modes += $curMode }
                $curMode = @{ with = (Remove-YamlQuotes $Matches[1]); mode = ""; owner = ""; expiry = ""; endState = "" }
                continue
            }
            if ($null -ne $curMode) {
                if ($l -match '^\s*mode:\s*(.*)$')             { $curMode.mode     = Remove-YamlQuotes $Matches[1]; continue }
                if ($l -match '^\s*modeOwner:\s*(.*)$')        { $curMode.owner    = Remove-YamlQuotes $Matches[1]; continue }
                if ($l -match '^\s*modeExpiry:\s*(.*)$')       { $curMode.expiry   = Remove-YamlQuotes $Matches[1]; continue }
                if ($l -match '^\s*intendedEndState:\s*(.*)$') { $curMode.endState = Remove-YamlQuotes $Matches[1]; continue }
            }
            continue
        }

        if ($section -eq "engagements") {
            if ($l -match '^\s*-\s+enablingTeam:\s*(.*)$') {
                if ($null -ne $curEng) { $engagements += $curEng }
                $curEng = @{ team = (Remove-YamlQuotes $Matches[1]); receiving = ""; reviewDate = ""; owner = ""; status = "" }
                continue
            }
            if ($null -ne $curEng) {
                if ($l -match '^\s*receivingTeam:\s*(.*)$') { $curEng.receiving  = Remove-YamlQuotes $Matches[1]; continue }
                if ($l -match '^\s*reviewDate:\s*(.*)$')    { $curEng.reviewDate = Remove-YamlQuotes $Matches[1]; continue }
                if ($l -match '^\s*owner:\s*(.*)$')         { $curEng.owner      = Remove-YamlQuotes $Matches[1]; continue }
                if ($l -match '^\s*status:\s*(.*)$')        { $curEng.status     = Remove-YamlQuotes $Matches[1]; continue }
            }
        }
    }
    if ($null -ne $curMode) { $modes += $curMode }
    if ($null -ne $curEng)  { $engagements += $curEng }

    # Only collaboration/facilitating are time-boxed. x-as-a-service points at a
    # published contract and is meant to be permanent — it carries none of the three
    # fields and is not a finding.
    $timeBoxed = @($modes | Where-Object { $_.mode -eq "collaboration" -or $_.mode -eq "facilitating" })
    $openEng   = @($engagements | Where-Object { $_.status -eq "open" })

    $lapsed = @(); $incomplete = @()

    foreach ($m in $timeBoxed) {
        $label = "$($m.mode) with $($m.with)"
        if ($m.owner -eq "" -or $m.expiry -eq "") {
            $miss = @()
            if ($m.owner -eq "")  { $miss += "modeOwner" }
            if ($m.expiry -eq "") { $miss += "modeExpiry" }
            $incomplete += ("$label - missing " + ($miss -join "+"))
            continue
        }
        if (-not (Test-IsoDate $m.expiry)) { $incomplete += "$label - modeExpiry not a YYYY-MM-DD date: $($m.expiry)"; continue }
        # ISO-8601 dates order lexicographically, so a string comparison is a date
        # comparison — and is identical in both siblings without a date library.
        if ($AsOf -gt $m.expiry) { $lapsed += "$label - expired $($m.expiry), owner $($m.owner)" }
    }

    foreach ($e in $openEng) {
        $label = "engagement $($e.team) -> $($e.receiving)"
        if ($e.owner -eq "" -or $e.reviewDate -eq "") {
            $miss = @()
            if ($e.owner -eq "")      { $miss += "owner" }
            if ($e.reviewDate -eq "") { $miss += "reviewDate" }
            $incomplete += ("$label - missing " + ($miss -join "+"))
            continue
        }
        if (-not (Test-IsoDate $e.reviewDate)) { $incomplete += "$label - reviewDate not a YYYY-MM-DD date: $($e.reviewDate)"; continue }
        if ($AsOf -gt $e.reviewDate) { $lapsed += "$label - review due $($e.reviewDate), owner $($e.owner)" }
    }

    $facts = '{"asOf":"' + (ConvertTo-JsonEscaped $AsOf) + '"' +
             ',"timeBoxedModes":' + $timeBoxed.Count +
             ',"openEngagements":' + $openEng.Count +
             ',"lapsed":' + (ConvertTo-JsonArray $lapsed) +
             ',"incomplete":' + (ConvertTo-JsonArray $incomplete) + '}'

    if ($lapsed.Count -gt 0) {
        Write-Envelope "GOV-TT-010" $id "fail" $facts `
            ("$($lapsed.Count) time box(es) lapsed as of ${AsOf}: " + ((Sort-Ordinal $lapsed) -join " | "))
        return
    }
    if ($incomplete.Count -gt 0) {
        # Never a pass: a mode with no expiry is unbounded, and an unbounded
        # collaboration must not be indistinguishable from a governed one.
        Write-Unmeasurable "GOV-TT-010" $id `
            ("incomplete-timebox: " + ((Sort-Ordinal $incomplete) -join " | "))
        return
    }
    Write-Envelope "GOV-TT-010" $id "pass" $facts ""
}

# ─────────────────────────────────────────────────────────────────────────────
# Dispatch
# ─────────────────────────────────────────────────────────────────────────────

$emitted = 0
foreach ($el in $ELEMENTS) {
    if ($el.type -eq "") { continue }
    if ($SCRIPTED_TYPES -notcontains $el.type) { continue }
    if ($Type -ne "all" -and $Type -ne $el.type) { continue }
    if ($Element -ne "" -and $Element -ne $el.elementId) { continue }

    switch ($el.type) {
        "component-boundary" { Compare-ComponentBoundary $el }
        "technology-choice"  { Compare-TechnologyChoice $el }
        "api-contract"       { Compare-ApiContract $el }
        "data-model"         { Compare-DataModel $el }
        "data-ownership"     { Compare-DataOwnership $el }
        "design-token"       { Compare-DesignToken $el }
        "naming-convention"  { Compare-NamingConvention $el }
        "infrastructure"     { Compare-Infrastructure $el }
        "GOV-TT-008"         { Compare-GovTt008 $el }
        "GOV-TT-009"         { Compare-GovTt009 $el }
        "GOV-TT-010"         { Compare-GovTt010 $el }
        default              { Write-Unmeasurable $el.type $el.elementId "schema-unrecognised: no scripted comparator for type '$($el.type)'" }
    }
    $emitted++
}

if ($emitted -eq 0) {
    Warn "no scripted governed elements matched the selection (baseline: $Baseline, type: $Type)"
}

exit 0
