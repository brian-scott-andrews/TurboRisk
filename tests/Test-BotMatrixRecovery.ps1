$ErrorActionPreference = 'Stop'
$root = Join-Path ([IO.Path]::GetTempPath()) ('matrix-recovery-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $root | Out-Null
try {
  $data = Join-Path $root 'data'
  New-Item -ItemType Directory -Path $data | Out-Null
  foreach ($bot in @('a','b','c','d','e','f','g','h','doomstack')) {
    [IO.File]::WriteAllText((Join-Path $root "$bot.trp"), '')
  }
  $matrix = Join-Path $root 'matrix.html'
  [IO.File]::WriteAllText($matrix, '<div class="note" id="replayRefreshNote">old</div><script>const D={};const sizes=[];</script>')
  $cutoffs = Join-Path $root 'cutoffs.csv'
  [IO.File]::WriteAllText($cutoffs, 'Bot,Cutoff')
  $original = '20261101,120000,4,181,20,2,a,20,0,20,b,20,0,22'
  $oldDoomstack = '20261020,120000,4,181,20,2,doomstack,20,0,20,b,20,0,22'
  $master = Join-Path $data 'historical-master.sgl'
  $winner = '20261113,120000,1,2,50,2,a,50,0,42,b,49,0,0'
  $timeout = '20261113,120001,4,181,30,2,a,30,0,10,b,30,0,32'
  $counterResult = '20261201,120000,1,10,20,8,a,20,0,42,b,19,0,0,c,18,0,0,d,17,0,0,e,16,0,0,f,15,0,0,g,14,0,0,h,13,0,0'
  [IO.File]::WriteAllLines($master, [string[]]@($winner,$winner,$timeout,$oldDoomstack,$counterResult))
  $before = (Get-FileHash -LiteralPath $master).Hash
  $hash = 'A' * 64
  $entries = @(
    [pscustomobject]@{kind='new-replacement';id='replace-1';original=$original;result=$winner;seed='123';map='std_map_small.trm';sha256=$hash},
    [pscustomobject]@{kind='independent-new-seed';id='new-1';original=$original;result=$timeout;seed='456';map='std_map_small.trm';sha256=$hash}
  )
  $ledger = Join-Path $data 'recovery-ledger.csv'
  $entries | Export-Csv -LiteralPath $ledger -NoTypeInformation
  $counterLedger = Join-Path $data 'countervexer-ledger.csv'
  @([pscustomobject]@{
    id='countervexer-01';seed='16120080';map='std_map_small.trm';sha256=$hash
    result=$counterResult;time_limit='120';watchdog='150'
  }) | Export-Csv -LiteralPath $counterLedger -NoTypeInformation
  [IO.File]::WriteAllText((Join-Path $data 'excluded-recoveries.csv'), 'id,reason,original')
  $rebuild = Join-Path $PSScriptRoot '..\Doc\Tournament\rebuild-bot-matrix.ps1'
  $firstOutput = ''
  foreach ($attempt in 1..2) {
    & $rebuild -DataDirectory $data -PlayersDirectory $root -MatrixPath $matrix -VersionCutoffsFile $cutoffs | Out-Null
    $html = [IO.File]::ReadAllText($matrix)
    $json = [regex]::Match($html, 'const D=(\{.*?\});const sizes=', [Text.RegularExpressions.RegexOptions]::Singleline).Groups[1].Value
    $stats = ($json | ConvertFrom-Json).'2'.playerStats.a
    if ($stats.wins -ne 1 -or $stats.completed -ne 1 -or $stats.timeouts -ne 1 -or
        $html -notmatch '1 eligible completed recorded-seed reruns' -or
        $html -notmatch '1 independent new-seed games and 1 CounterVexer sample games' -or
        (Get-FileHash -LiteralPath $master).Hash -ne $before) {
      throw 'Materialized replacement, independent game, master preservation or idempotency failed.'
    }
    if ($attempt -eq 1) { $firstOutput = $html }
    elseif ($html -cne $firstOutput) { throw 'Repeated generation changed the matrix bytes.' }
  }
  $entries[1].result = $winner
  $entries | Export-Csv -LiteralPath $ledger -NoTypeInformation
  $rejected = $false
  try { & $rebuild -DataDirectory $data -PlayersDirectory $root -MatrixPath $matrix -VersionCutoffsFile $cutoffs | Out-Null }
  catch { if ($_ -notmatch 'Missing or duplicate materialized result') { throw }; $rejected = $true }
  if (-not $rejected) { throw 'Duplicate result was not rejected.' }
  $entries = @([pscustomobject]@{
    kind='new-replacement';id='invalid-1';original=$oldDoomstack
    result='20261113,120000,1,2,50,2,doomstack,50,0,42,b,49,0,0';seed='789';map='std_map_small.trm';sha256=$hash
  })
  [IO.File]::WriteAllLines($master, [string[]]@($winner,$timeout,$entries[0].result,$counterResult))
  $entries | Export-Csv -LiteralPath $ledger -NoTypeInformation
  $rejected = $false
  try { & $rebuild -DataDirectory $data -PlayersDirectory $root -MatrixPath $matrix -VersionCutoffsFile $cutoffs | Out-Null }
  catch { if ($_ -notmatch 'strategy-ineligible') { throw }; $rejected = $true }
  if (-not $rejected) { throw 'Historical strategy boundary was not enforced.' }
  Write-Output 'PASS: materialized recovery and CounterVexer results, idempotency, duplicate rejection and strategy boundaries.'
} finally {
  Remove-Item -LiteralPath $root -Recurse -Force
}
