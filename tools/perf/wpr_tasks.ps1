# PF-07 / PF-08, owner call OC-4 option B: two scheduled tasks with highest privileges and fixed
# command lines, so a builder can start and stop one elevated WPR trace with `schtasks /run` and
# nothing else runs elevated. The OWNER runs this script once, in an elevated PowerShell:
#   powershell -ExecutionPolicy Bypass -File tools\perf\wpr_tasks.ps1            (create)
#   powershell -ExecutionPolicy Bypass -File tools\perf\wpr_tasks.ps1 -Remove    (delete both)
# Builders then run:  schtasks /run /tn gtai-wpr-start   ...launch the game 3 times...   schtasks /run /tn gtai-wpr-stop
# The trace lands in C:\Users\<owner>\kiro\gtai-traces\gtai-<stamp>.etl (CPU sampling + context
# switches + GPU, WPR's built-in GeneralProfile and CPU profiles), read with WPA or wpaexporter.
# Nothing here changes power, clocks or any other setting.
param([switch]$Remove)
$ErrorActionPreference = 'Stop'
$wpr = 'C:\Program Files (x86)\Windows Kits\10\Windows Performance Toolkit\wpr.exe'
$out = Join-Path $env:USERPROFILE 'kiro\gtai-traces'
if ($Remove) {
  foreach ($t in 'gtai-wpr-start', 'gtai-wpr-stop') { schtasks /delete /tn $t /f | Out-Null }
  Write-Output 'wpr_tasks: removed gtai-wpr-start and gtai-wpr-stop'
  exit 0
}
if (-not (Test-Path $wpr)) { throw "wpr_tasks: $wpr not found (Windows Performance Toolkit)" }
New-Item -ItemType Directory -Force $out | Out-Null
$start = "`"$wpr`" -start CPU -start GeneralProfile -filemode"
$stop = "cmd /c `"`"$wpr`" -stop `"$out\gtai-%date:~-4%%date:~3,2%%date:~0,2%-%time:~0,2%%time:~3,2%.etl`"`""
schtasks /create /tn gtai-wpr-start /tr $start /sc once /st 00:00 /sd 01/01/2030 /rl highest /f | Out-Null
schtasks /create /tn gtai-wpr-stop /tr $stop /sc once /st 00:00 /sd 01/01/2030 /rl highest /f | Out-Null
Write-Output "wpr_tasks: created gtai-wpr-start and gtai-wpr-stop (traces to $out); remove with -Remove"
