# PF-13, owner call OC-5 option A: the Deck CPU model's clock cap. Lowers the active power plan's
# maximum processor state (AC) for the length of ONE command, then restores it in `finally`.
# Only inside a perf-window reservation (tools/perf/reserve.mjs); never run it without the owner's
# OC-5 answer. Changing a power-plan value needs no elevation, but it is machine-wide.
#   powershell -ExecutionPolicy Bypass -File tools\handheld\cpu_clock.ps1 -Percent 54 -- node tools/handheld/sim.mjs ...
#   powershell -ExecutionPolicy Bypass -File tools\handheld\cpu_clock.ps1 -Check      (prints the current value; exit 1 if not 100)
# -Percent: pick it with a single-thread microbench so one host thread runs at about 0.54 of now
# (docs/handheld/LEDGER.md: one Zen 2 Deck thread ~ 0.54 of this host's). A crashed run is caught
# by -Check, which every PF-13 tool start calls.
param([int]$Percent = 0, [switch]$Check, [Parameter(ValueFromRemainingArguments = $true)][string[]]$Command)
$ErrorActionPreference = 'Stop'
$sub = 'SUB_PROCESSOR'
$key = 'PROCTHROTTLEMAX'
function Get-MaxState {
  $q = powercfg /query SCHEME_CURRENT $sub $key | Select-String 'Current AC Power Setting Index'
  return [Convert]::ToInt32(($q -split ':')[-1].Trim(), 16)
}
if ($Check) {
  $v = Get-MaxState
  Write-Output "cpu_clock: maximum processor state (AC) = $v %"
  if ($v -ne 100) { Write-Output 'cpu_clock: NOT 100: restore with powercfg /setacvalueindex SCHEME_CURRENT SUB_PROCESSOR PROCTHROTTLEMAX 100; powercfg /setactive SCHEME_CURRENT'; exit 1 }
  exit 0
}
if ($Percent -lt 20 -or $Percent -gt 99 -or -not $Command) { Write-Output 'usage: cpu_clock.ps1 -Percent <20-99> -- <command...> | -Check'; exit 2 }
$before = Get-MaxState
try {
  powercfg /setacvalueindex SCHEME_CURRENT $sub $key $Percent
  powercfg /setactive SCHEME_CURRENT
  Write-Output "cpu_clock: maximum processor state $before -> $Percent % for: $($Command -join ' ')"
  $args0 = if ($Command.Count -gt 1) { $Command[1..($Command.Count - 1)] } else { @() }
  & $Command[0] @args0
  $code = $LASTEXITCODE
} finally {
  powercfg /setacvalueindex SCHEME_CURRENT $sub $key $before
  powercfg /setactive SCHEME_CURRENT
  Write-Output "cpu_clock: restored to $before %"
}
exit $code
