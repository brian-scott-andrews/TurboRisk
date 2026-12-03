param(
  [string]$DataDirectory = (Join-Path $PSScriptRoot 'data'),
  [string]$PlayersDirectory = (Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'players'),
  [string]$MatrixPath = (Join-Path $PSScriptRoot 'bot-matrix.html'),
  [string]$VersionCutoffsFile = (Join-Path $PSScriptRoot 'current-version-cutoffs.csv')
)

$ErrorActionPreference = 'Stop'
$rawPath = Join-Path $DataDirectory 'historical-master.sgl'
$ledgerPath = Join-Path $DataDirectory 'recovery-ledger.csv'
$excludedPath = Join-Path $DataDirectory 'excluded-recoveries.csv'
$counterVexerPath = Join-Path $DataDirectory 'countervexer-ledger.csv'
$raw = [IO.File]::ReadAllLines((Resolve-Path -LiteralPath $rawPath).Path)
$rawSet = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
$ordered = New-Object 'System.Collections.Generic.List[string]'
foreach ($line in $raw) {
  if ($rawSet.Add($line)) { $ordered.Add($line) }
}
$replacements = @{}
$identities = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
$seeds = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
$ledgerResults = New-Object 'System.Collections.Generic.HashSet[string]' ([StringComparer]::Ordinal)
$counts = @{ 'previous-replacement'=0; 'new-replacement'=0; 'independent-new-seed'=0 }

$entries = @(Import-Csv -LiteralPath $ledgerPath)
foreach ($entry in $entries) {
  if ($entry.kind -in @('previous-replacement','new-replacement')) {
    if ($replacements.ContainsKey($entry.original)) { throw "Duplicate original: $($entry.id)" }
    $replacements[$entry.original] = $entry.result
  }
}
foreach ($entry in $entries) {
  if (-not $counts.ContainsKey($entry.kind) -or
      $entry.id -notmatch '^[a-zA-Z0-9][a-zA-Z0-9-]*$' -or
      $entry.seed -notmatch '^[1-9]\d*$' -or -not $entry.map -or
      $entry.sha256 -notmatch '^[A-Fa-f0-9]{64}$' -or
      -not $identities.Add($entry.kind + '|' + $entry.id)) {
    throw "Invalid recovery ledger entry: $($entry.id)"
  }
  if (-not $rawSet.Contains($entry.result) -or -not $ledgerResults.Add($entry.result)) {
    throw "Missing or duplicate materialized result: $($entry.id)"
  }
  if ($entry.kind -eq 'independent-new-seed' -and
      -not $rawSet.Contains($entry.original) -and -not $replacements.ContainsKey($entry.original)) {
    throw "Original game missing: $($entry.id)"
  }
  $original = $entry.original.Split(',')
  $result = $entry.result.Split(',')
  $n = 0
  if ($original.Count -lt 6 -or $original[2] -ne '4' -or
      -not [int]::TryParse($original[5], [ref]$n) -or $n -lt 2 -or $n -gt 10 -or
      $original.Count -ne 6 + 4 * $n -or $result.Count -ne 6 + 4 * $n -or
      $result[5] -ne $original[5] -or $result[2] -notin @('1','4')) {
    throw "Invalid game shape or status: $($entry.id)"
  }
  $oldNames = @(for ($i=0; $i -lt $n; $i++) {
    $name = $original[6 + 4 * $i]
    if ($name -eq 'brainless V legacy') { 'brainless V' } else { $name }
  })
  $names = @(for ($i=0; $i -lt $n; $i++) { $result[6 + 4 * $i] })
  if ((($oldNames | Sort-Object) -join '|') -cne (($names | Sort-Object) -join '|')) {
    throw "Recovery roster mismatch: $($entry.id)"
  }
  if ($result[2] -eq '1') {
    $winners = @(for ($i=0; $i -lt $n; $i++) {
      if ([int]$result[9 + 4 * $i] -eq 42) { $names[$i] }
    })
    if ($winners.Count -ne 1 -or $winners[0] -cne $names[0]) {
      throw "Invalid winner: $($entry.id)"
    }
  }
  if ($entry.kind -eq 'independent-new-seed') {
    if (-not $seeds.Add($entry.seed + '|' + $entry.map + '|' + (($names | Sort-Object) -join '|'))) {
      throw "Duplicate independent game: $($entry.id)"
    }
  } else {
    if ($result[2] -ne '1' -or $rawSet.Contains($entry.original) -or
        ($original[0] -lt '20261023' -and ($oldNames -contains 'actuary' -or $oldNames -contains 'doomstack')) -or
        (($original[0] + $original[1]) -lt '20261027110000' -and $oldNames -contains 'brainless vi')) {
      throw "Invalid or strategy-ineligible replacement: $($entry.id)"
    }
  }
  $counts[$entry.kind]++
}

$counterCount = 0
foreach ($entry in Import-Csv -LiteralPath $counterVexerPath) {
  if ($entry.id -notmatch '^countervexer-[0-9]{2}$' -or
      $entry.seed -notmatch '^[1-9]\d*$' -or -not $entry.map -or
      $entry.sha256 -notmatch '^[A-Fa-f0-9]{64}$' -or
      $entry.time_limit -ne '120' -or $entry.watchdog -ne '150' -or
      -not $identities.Add($entry.id) -or -not $rawSet.Contains($entry.result) -or
      -not $ledgerResults.Add($entry.result)) {
    throw "Invalid or duplicate CounterVexer result: $($entry.id)"
  }
  $result = $entry.result.Split(',')
  $n = 0
  if ($result.Count -lt 6 -or $result[2] -notin @('1','4') -or
      -not [int]::TryParse($result[5], [ref]$n) -or $n -notin @(8,10) -or
      $result.Count -ne 6 + 4 * $n) {
    throw "Invalid CounterVexer game shape or status: $($entry.id)"
  }
  $counterCount++
}

$matrix = (Resolve-Path -LiteralPath $MatrixPath).Path
$initialHash = (Get-FileHash -LiteralPath $matrix).Hash
$temporaryMaster = [IO.Path]::GetTempFileName()
$temporaryMatrix = [IO.Path]::GetTempFileName()
$publish = Join-Path (Split-Path -Parent $matrix) ('.matrix-publish-' + [guid]::NewGuid().ToString('N'))
$backup = Join-Path (Split-Path -Parent $matrix) ('.matrix-backup-' + [guid]::NewGuid().ToString('N'))
try {
  [IO.File]::WriteAllLines($temporaryMaster, $ordered, [Text.Encoding]::ASCII)
  Copy-Item -LiteralPath $matrix -Destination $temporaryMatrix -Force
  & (Join-Path $PSScriptRoot 'update-bot-matrix.ps1') -MasterResults $temporaryMaster `
    -PlayersDirectory $PlayersDirectory -MatrixPath $temporaryMatrix -VersionCutoffsFile $VersionCutoffsFile
  $html = [IO.File]::ReadAllText($temporaryMatrix)
  $replacementCount = $counts['previous-replacement'] + $counts['new-replacement']
  $note = "Materialized master: $replacementCount eligible completed recorded-seed reruns replace " +
    "their original timeouts once; $($counts['independent-new-seed']) independent new-seed games and " +
    "$counterCount CounterVexer sample games are included once. The recovery ledger retains original " +
    'outcomes and provenance. Historical strategy boundaries are preserved; recovered seeds alone ' +
    'do not establish identical historical rules or bot versions.'
  $element = '<div class="note" id="replayRefreshNote">' + [Net.WebUtility]::HtmlEncode($note) + '</div>'
  $pattern = '<div class="note" id="replayRefreshNote">.*?</div>'
  $matches = [regex]::Matches($html, $pattern)
  if ($matches.Count -ne 1) { throw 'Expected exactly one recovery note in the matrix' }
  $html = $html.Substring(0,$matches[0].Index) + $element + $html.Substring($matches[0].Index + $matches[0].Length)
  if ((Get-FileHash -LiteralPath $matrix).Hash -ne $initialHash) {
    throw 'Matrix changed during regeneration; refusing to overwrite'
  }
  [IO.File]::WriteAllText($publish, $html, (New-Object Text.UTF8Encoding($false)))
  [IO.File]::Replace($publish, $matrix, $backup)
  [pscustomobject]@{
    MasterGames=$ordered.Count
    Replacements=$replacementCount; IndependentGames=$counts['independent-new-seed']
    CounterVexerGames=$counterCount
    ExcludedRecoveries=@(Import-Csv -LiteralPath $excludedPath).Count
    Matrix=$matrix
  } | ConvertTo-Json
} finally {
  Remove-Item -LiteralPath $temporaryMaster,$temporaryMatrix,$publish,$backup -Force -ErrorAction SilentlyContinue
}
