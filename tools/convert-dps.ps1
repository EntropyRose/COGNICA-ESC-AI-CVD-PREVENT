param(
    [Parameter(Mandatory)] [string]$InFile,
    [Parameter(Mandatory)] [string]$OutFile,
    [Parameter(Mandatory)] [string]$AdviceOutFile
)
# Converts a "cognica-dps" export into the medai2 decision-problem store format
# (same shape as clinical-decision-problems.json).
#
# Arguments with no conditions ("IF (always) THEN ...") are NOT sent to COGNICA.
# They are written to $AdviceOutFile and shown on the page under
# "General advice (applies to everyone)". Options left with no conditional
# argument are dropped from their DP, and a DP left with no rules is dropped.
#
# Usage (from the repo root):
#   .\tools\convert-dps.ps1 -InFile <export>_dps.json `
#       -OutFile Backend\src\main\resources\data\medai2-decision-problems.json `
#       -AdviceOutFile Backend\src\main\resources\static\medai2-general-advice.json
$ErrorActionPreference = 'Stop'
$src = Get-Content -Raw -Encoding UTF8 $InFile | ConvertFrom-Json
if ($src.format -ne 'cognica-dps') { throw "Not a cognica-dps file: $($src.format)" }

$recById = @{}
foreach ($r in $src.recommendations) { $recById[$r.id] = $r }
$advice = New-Object System.Collections.Generic.List[object]

function Get-FactName([string]$factor) {
    # "DP2 = very_high_risk" -> "very_high_risk"
    if ($factor -match '^\s*DP\d+\s*=\s*(.+)$') { return $Matches[1].Trim() }
    return $factor.Trim()
}

# DP16 has no arguments in the DPS (BP thresholds not in the rec text). Used only
# while that stays true: rules from ESC 2021 Table 12 (office BP categories).
# The category is set by the HIGHER of SBP/DBP (Table 12 footnote a), so each rule
# rules out the next threshold up. Isolated systolic hypertension is graded by SBP
# (footnote b), which this already does. Facts: "reading >= threshold", set by the page.
$dp16Facts = @('SBP_ge_120','SBP_ge_130','SBP_ge_140','SBP_ge_160','SBP_ge_180',
               'DBP_ge_80','DBP_ge_85','DBP_ge_90','DBP_ge_100','DBP_ge_110')
# Each entry: option, OR-group that puts BP at/above the category, facts that must be false.
$dp16Rules = @(
    @{ opt = 'grade_3_hypertension'; any = @('SBP_ge_180','DBP_ge_110'); none = @() },
    @{ opt = 'grade_2_hypertension'; any = @('SBP_ge_160','DBP_ge_100'); none = @('SBP_ge_180','DBP_ge_110') },
    @{ opt = 'grade_1_hypertension'; any = @('SBP_ge_140','DBP_ge_90');  none = @('SBP_ge_160','DBP_ge_100') },
    @{ opt = 'high_normal_BP';       any = @('SBP_ge_130','DBP_ge_85');  none = @('SBP_ge_140','DBP_ge_90') },
    @{ opt = 'normal_BP';            any = @('SBP_ge_120','DBP_ge_80');  none = @('SBP_ge_130','DBP_ge_85') },
    @{ opt = 'optimal_BP';           any = @();                          none = @('SBP_ge_120','DBP_ge_80') }
)

$out = New-Object System.Collections.Generic.List[object]
$report = New-Object System.Collections.Generic.List[string]

foreach ($dp in $src.dps) {
    $num = [int]($dp.id -replace '^DP', '')
    $lines = New-Object System.Collections.Generic.List[string]
    $facts = [ordered]@{}

    foreach ($f in $dp.factors) {
        $name = Get-FactName $f.name
        if ($facts.Contains($name)) { continue }
        $isInternal = $f.kind -eq 'internal' -and $f.source
        $facts[$name] = [ordered]@{
            fact             = $name
            factHold         = $false
            factType         = $(if ($isInternal) { 'internal' } else { 'external' })
            rpSource         = $null
            factStatus       = 'unknown'
            internalSourceDp = $(if ($isInternal) { 'dp-' + ($f.source.dp -replace '^DP', '') } else { $null })
        }
    }

    $dpAdvice = New-Object System.Collections.Generic.List[object]
    $optionsWithRules = New-Object System.Collections.Generic.HashSet[string]
    foreach ($a in $dp.arguments) {
        if ($a.if.Count -eq 0) {
            $dpAdvice.Add([ordered]@{
                argument = $a.id
                option   = $a.then.option
                stance   = $a.then.stance
                recs     = @($a.recs | ForEach-Object {
                    $r = $recById[$_]
                    [ordered]@{ id = $_; text = $r.text; class = $r.class; level = $r.level }
                })
            })
            continue
        }
        [void]$optionsWithRules.Add($a.then.option)
        $conds = @()
        foreach ($grp in $a.if) {
            $lits = @($grp.any | ForEach-Object { $(if ($_.not) { 'NOT ' } else { '' }) + (Get-FactName $_.factor) })
            $conds += $(if ($lits.Count -gt 1) { '( ' + ($lits -join ' OR ') + ' )' } else { $lits[0] })
        }
        $opt = $a.then.option
        $concl = switch ($a.then.stance) {
            'for'      { $opt }
            'normally' { $opt }
            'maybe'    { "MAYBE $opt" }
            'against'  { "NOT $opt" }
            default    { throw "$($dp.id) $($a.id): unknown stance '$($a.then.stance)'" }
        }
        $line = "IF $($conds -join ' AND ') THEN $concl"
        if (-not $lines.Contains($line)) { $lines.Add($line) }
    }

    if ($dpAdvice.Count -gt 0) {
        $advice.Add([ordered]@{ dp = $dp.id; name = $dp.name; items = $dpAdvice.ToArray() })
        $report.Add("$($dp.id): $($dpAdvice.Count) unconditional argument(s) moved to general advice")
    }

    # Original rule text -> its OR-expanded form (one rule per OR branch, as RuleTransformer does).
    $expansions = @{}
    if ($dp.id -eq 'DP16' -and $lines.Count -eq 0) {
        foreach ($r in $dp16Rules) {
            [void]$optionsWithRules.Add($r.opt)
            $nots = @($r.none | ForEach-Object { "NOT $_" })
            $group = if ($r.any.Count -gt 1) { '( ' + ($r.any -join ' OR ') + ' )' } elseif ($r.any.Count -eq 1) { $r.any[0] } else { $null }
            $line = 'IF ' + ((@($group) + $nots | Where-Object { $_ }) -join ' AND ') + " THEN $($r.opt)"
            $lines.Add($line)
            $expanded = New-Object System.Collections.Generic.List[string]
            if ($r.any.Count -eq 0) {
                $expanded.Add('IF ' + ($nots -join ' AND ') + " THEN $($r.opt)")
            } else {
                foreach ($a in $r.any) { $expanded.Add('IF ' + ((@($a) + $nots) -join ' AND ') + " THEN $($r.opt)") }
            }
            $expansions[$line] = $expanded.ToArray()
        }
        foreach ($f in $dp16Facts) {
            $facts[$f] = [ordered]@{ fact = $f; factHold = $false; factType = 'external'; rpSource = $null; factStatus = 'unknown'; internalSourceDp = $null }
        }
        $report.Add("DP16: no arguments in DPS - added 6 rules from ESC 2021 Table 12 (office BP categories)")
    }
    if ($dp.priorities.Count -gt 0) {
        $report.Add("$($dp.id): priorities not encoded in policy: " + (($dp.priorities | ForEach-Object { $_.rule }) -join '; '))
    }

    if ($lines.Count -eq 0) {
        $report.Add("$($dp.id) ($($dp.name)): no conditional rules left - not added to the store")
        continue
    }
    # Drop only options whose every argument was unconditional (now general advice).
    # Options with no argument at all in the DPS are kept as they are.
    $adviceOnly = @($dpAdvice | ForEach-Object { $_.option } | Where-Object { -not $optionsWithRules.Contains($_) })
    $options = @($dp.options | Where-Object { $adviceOnly -notcontains $_ })
    $dropped = @($dp.options | Where-Object { $adviceOnly -contains $_ })
    if ($dropped.Count -gt 0) { $report.Add("$($dp.id): options with no conditional rule dropped: $($dropped -join ', ')") }

    $original = $lines -join "`n"
    $transformed = New-Object System.Collections.Generic.List[string]
    foreach ($l in $lines) {
        if ($expansions.ContainsKey($l)) { $expansions[$l] | ForEach-Object { $transformed.Add($_) }; continue }
        if ($l -match '\(') { throw "$($dp.id): OR-groups present; expand via RuleTransformer before use: $l" }
        $transformed.Add($l)
    }

    $out.Add([ordered]@{
        id                           = $num
        name                         = $dp.name
        naturalLanguage              = $dp.question
        actionType                   = 'getPrediction'
        dpVersion                    = 'default'
        dpsId                        = $dp.id
        dpsType                      = $dp.type
        inContention                 = $dp.in_contention
        query                        = ''
        policyInCognicaDpCnl         = ($transformed -join "`n")
        originalPolicyInCognicaDpCnl = $original
        complementaryOptionsJson     = $options
        factsJson                    = @($facts.Values)
    })
}

$json = ConvertTo-Json -InputObject $out.ToArray() -Depth 10
[System.IO.File]::WriteAllText($OutFile, $json, (New-Object System.Text.UTF8Encoding($false)))
"Wrote $($out.Count) DPs to $OutFile"

$adviceDoc = [ordered]@{ guideline = $src.guideline.name; groups = $advice.ToArray() }
[System.IO.File]::WriteAllText($AdviceOutFile, (ConvertTo-Json -InputObject $adviceDoc -Depth 10), (New-Object System.Text.UTF8Encoding($false)))
"Wrote $(($advice | ForEach-Object { $_.items.Count } | Measure-Object -Sum).Sum) general-advice items to $AdviceOutFile"
$report | ForEach-Object { "NOTE: $_" }
